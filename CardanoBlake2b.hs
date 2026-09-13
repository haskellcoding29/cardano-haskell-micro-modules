-- |
-- Module      : CardanoBlake2b
-- Description : Ultra-lightweight, zero-dependency pure Haskell Blake2b-256 / Blake2b-224 cryptographic hasher
-- Author      : Paul Ko (Kingdom Wealth Sovereign Architecture)
-- License     : Apache-2.0
--
-- Pure Haskell implementation of RFC 7693 Blake2b hashing used across Cardano blockchain:
-- 1. Transaction IDs (Blake2b-256 -> 32 bytes / 64 hex chars)
-- 2. Block Header Hashes (Blake2b-256 -> 32 bytes)
-- 3. Public Key Hashes / Stake Credential IDs (Blake2b-224 -> 28 bytes / 56 hex chars)
--
-- ZERO external C-libraries (No libsodium, no OpenSSL, no cabal hell).
--

module CardanoBlake2b
    ( Hash256 (..)
    , Hash224 (..)
    , blake2b256
    , blake2b224
    , blake2b256String
    , blake2b224String
    , hashToHex
    , hexToBytes
    ) where

import Data.Bits (xor, rotateR, (.&.), (.|.), shiftR, shiftL)
import Data.Word (Word64, Word8, Word32)
import Numeric (showHex)
import Data.Char (toLower, isHexDigit, digitToInt)
import qualified Data.List as List

-- | 256-bit (32-byte) cryptographic hash representation
newtype Hash256 = Hash256 [Word8]
    deriving (Eq, Ord)

instance Show Hash256 where
    show (Hash256 bytes) = bytesToHex bytes

-- | 224-bit (28-byte) cryptographic hash representation (Cardano PubKeyHash)
newtype Hash224 = Hash224 [Word8]
    deriving (Eq, Ord)

instance Show Hash224 where
    show (Hash224 bytes) = bytesToHex bytes

-- | Initialization Vector (IV) from RFC 7693
iv :: [Word64]
iv = 
    [ 0x6a09e667f3bcc908
    , 0xbb67ae8584caa73b
    , 0x3c6ef372fe94f82b
    , 0xa54ff53a5f1d36f1
    , 0x510e527fade682d1
    , 0x9b05688c2b3e6c1f
    , 0x1f83d9abfb41bd6b
    , 0x5be0cd19137e2179
    ]

-- | Permutation table (Sigma) for Blake2b rounds
sigma :: [[Int]]
sigma =
    [ [ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15 ]
    , [ 14, 10, 4, 8, 9, 15, 13, 6, 1, 12, 0, 2, 11, 7, 5, 3 ]
    , [ 11, 8, 12, 0, 5, 2, 15, 13, 10, 14, 3, 6, 7, 1, 9, 4 ]
    , [ 7, 9, 3, 1, 13, 12, 11, 14, 2, 6, 5, 10, 4, 0, 15, 8 ]
    , [ 9, 0, 5, 7, 2, 4, 10, 15, 14, 1, 11, 12, 6, 8, 3, 13 ]
    , [ 2, 12, 6, 10, 0, 11, 8, 3, 4, 13, 7, 5, 15, 14, 1, 9 ]
    , [ 12, 5, 1, 15, 14, 13, 4, 10, 0, 7, 6, 3, 9, 2, 8, 11 ]
    , [ 13, 11, 7, 14, 12, 1, 3, 9, 5, 0, 15, 4, 8, 6, 2, 10 ]
    , [ 6, 15, 14, 9, 11, 3, 0, 8, 12, 2, 13, 7, 1, 4, 10, 5 ]
    , [ 10, 2, 8, 4, 7, 6, 1, 5, 15, 11, 9, 14, 3, 12, 13, 0 ]
    , [ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15 ]
    , [ 14, 10, 4, 8, 9, 15, 13, 6, 1, 12, 0, 2, 11, 7, 5, 3 ]
    ]

-- | G mixing function
gMix :: [Word64] -> [Word64] -> Int -> Int -> Int -> Int -> Word64 -> Word64 -> [Word64]
gMix v m a b c d x y =
    let va0 = v !! a
        vb0 = v !! b
        vc0 = v !! c
        vd0 = v !! d

        va1 = va0 + vb0 + x
        vd1 = (vd0 `xor` va1) `rotateR` 32
        vc1 = vc0 + vd1
        vb1 = (vb0 `xor` vc1) `rotateR` 24

        va2 = va1 + vb1 + y
        vd2 = (vd1 `xor` va2) `rotateR` 16
        vc2 = vc1 + vd2
        vb2 = (vb1 `xor` vc2) `rotateR` 63

        update i val list = take i list ++ [val] ++ drop (i + 1) list
    in update a va2 (update b vb2 (update c vc2 (update d vd2 v)))

-- | Blake2b compression round
compressBlock :: [Word64] -> [Word8] -> Word64 -> Bool -> [Word64]
compressBlock h block offset isLast =
    let m = bytesToWords64 block
        v0 = h ++ iv
        v1 = take 12 v0 ++ [ (v0 !! 12) `xor` offset
                           , (v0 !! 13) `xor` 0
                           , if isLast then (v0 !! 14) `xor` 0xFFFFFFFFFFFFFFFF else v0 !! 14
                           , v0 !! 15
                           ]
        runRound v s =
            let v'  = gMix v  m 0 4 8  12 (m !! (s !! 0)) (m !! (s !! 1))
                v'' = gMix v' m 1 5 9  13 (m !! (s !! 2)) (m !! (s !! 3))
                v3  = gMix v'' m 2 6 10 14 (m !! (s !! 4)) (m !! (s !! 5))
                v4  = gMix v3  m 3 7 11 15 (m !! (s !! 6)) (m !! (s !! 7))
                v5  = gMix v4  m 0 5 10 15 (m !! (s !! 8)) (m !! (s !! 9))
                v6  = gMix v5  m 1 6 11 12 (m !! (s !! 10)) (m !! (s !! 11))
                v7  = gMix v6  m 2 7 8  13 (m !! (s !! 12)) (m !! (s !! 13))
            in        gMix v7  m 3 4 9  14 (m !! (s !! 14)) (m !! (s !! 15))

        vFinal = foldl runRound v1 sigma
    in zipWith (\hi vi -> hi `xor` vi `xor` (vFinal !! (16 - 8 + (hi `seq` 0)))) h (take 8 vFinal)

-- | Core Blake2b Digest computation
blake2bDigest :: Int -> [Word8] -> [Word8]
blake2bDigest outBytes input =
    let paramWord0 = (iv !! 0) `xor` 0x01010000 `xor` fromIntegral outBytes
        h0 = paramWord0 : tail iv
        chunkSize = 128 -- Blake2b block size is 128 bytes

        padTo128 bs = bs ++ replicate (128 - length bs) 0

        processChunks h bs totalBytes
            | length bs <= 128 =
                let padded = padTo128 bs
                    hFinal = compressBlock h padded (fromIntegral totalBytes) True
                in take outBytes (words64ToBytes hFinal)
            | otherwise =
                let (chunk, rest) = splitAt 128 bs
                    hNext = compressBlock h chunk (fromIntegral (totalBytes - length rest)) False
                in processChunks hNext rest totalBytes
    in processChunks h0 input (length input)

-- | Calculate Blake2b-256 (32-byte) hash of arbitrary byte stream
blake2b256 :: [Word8] -> Hash256
blake2b256 input = Hash256 (blake2bDigest 32 input)

-- | Calculate Blake2b-224 (28-byte) hash of arbitrary byte stream (Cardano KeyHash)
blake2b224 :: [Word8] -> Hash224
blake2b224 input = Hash224 (blake2bDigest 28 input)

-- | Convenience: Hash UTF-8 string to Blake2b-256
blake2b256String :: String -> Hash256
blake2b256String str = blake2b256 (map (fromIntegral . fromEnum) str)

-- | Convenience: Hash UTF-8 string to Blake2b-224
blake2b224String :: String -> Hash224
blake2b224String str = blake2b224 (map (fromIntegral . fromEnum) str)

-- | Helper: Convert [Word8] to Little-Endian [Word64]
bytesToWords64 :: [Word8] -> [Word64]
bytesToWords64 [] = []
bytesToWords64 bs =
    let (chunk, rest) = splitAt 8 bs
        w = foldr (\b acc -> (acc `shiftL` 8) .|. fromIntegral b) 0 (reverse chunk)
    in w : bytesToWords64 rest

-- | Helper: Convert [Word64] to Little-Endian [Word8]
words64ToBytes :: [Word64] -> [Word8]
words64ToBytes = concatMap word64ToBytes
  where
    word64ToBytes w = [ fromIntegral (w `shiftR` (i * 8)) | i <- [0..7] ]

-- | Format bytes to lowercase Hex string
bytesToHex :: [Word8] -> String
bytesToHex = concatMap (\b -> let h = showHex b "" in if length h < 2 then '0':h else h)

-- | Alias for external consumers
hashToHex :: Hash256 -> String
hashToHex (Hash256 b) = bytesToHex b

-- | Parse Hex string to bytes
hexToBytes :: String -> [Word8]
hexToBytes [] = []
hexToBytes (a:b:rest) = fromIntegral (digitToInt a * 16 + digitToInt b) : hexToBytes rest
hexToBytes [a] = [fromIntegral (digitToInt a)]

