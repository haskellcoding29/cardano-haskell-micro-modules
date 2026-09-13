-- |
-- Module      : Cardano.Address.Validator
-- Description : Ultra-lightweight, zero-dependency pure Haskell Cardano CIP-19 Bech32 Address Validator
-- Author      : Paul Ko (Kingdom Wealth Sovereign Architecture)
-- License     : Apache-2.0
--
-- This module is an independently extracted micro-library from the Cardano codebase.
-- It requires ZERO heavy external dependencies (no Nix, no C-libraries, no cabal hell).
-- It runs in pure Haskell standard prelude.
--

module CardanoAddressValidator 
    ( AddressType (..)
    , ValidationResult (..)
    , validateCardanoAddress
    , isMainnetAddress
    , isTestnetAddress
    , isDRepAddress
    , isStakeAddress
    ) where

import Data.Char (toLower)
import Data.Bits (xor, shiftL, shiftR, (.&.))
import Data.Word (Word32, Word8)
import qualified Data.List as List

-- | Classification of Cardano on-chain address types
data AddressType 
    = MainnetPayment     -- ^ addr1... (Mainnet Enterprise/Base Payment Address)
    | MainnetStake       -- ^ stake1... (Mainnet Staking / Reward Account)
    | MainnetDRep        -- ^ drep1... (CIP-1694 Voltaire Governance DRep ID)
    | TestnetPayment     -- ^ addr_test1... (Preview/Preprod Testnet Payment)
    | TestnetStake       -- ^ stake_test1... (Testnet Staking Account)
    | UnknownAddress String
    deriving (Show, Eq)

-- | Detailed result of address validation
data ValidationResult 
    = ValidAddress AddressType
    | InvalidFormat String
    | InvalidChecksum
    | InvalidCharset Char
    deriving (Show, Eq)

-- | Bech32 32-character alphabet
bech32Charset :: String
bech32Charset = "qpzry9x8gf2tvdw0s3jn54khce6mua7l"

-- | Map a Bech32 character to its 5-bit integer value
charTo5Bit :: Char -> Maybe Word8
charTo5Bit c = case List.elemIndex (toLower c) bech32Charset of
    Just idx -> Just (fromIntegral idx)
    Nothing  -> Nothing

-- | BCH Generator polynomial coefficients for 32-bit checksum
generatorCoeffs :: [Word32]
generatorCoeffs = 
    [ 0x3b6a57b2
    , 0x26508e6d
    , 0x1ea119fa
    , 0x3d4233dd
    , 0x2a1462b3
    ]

-- | Update the BCH polymod checksum accumulator with a 5-bit value
polymodStep :: Word32 -> Word8 -> Word32
polymodStep chk val =
    let top = chk `shiftR` 25
        chk' = ((chk .&. 0x1ffffff) `shiftL` 5) `xor` (fromIntegral val)
        foldGen acc (bit, gen) = if (top `shiftR` bit) .&. 1 == 1
                                 then acc `xor` gen
                                 else acc
    in foldl foldGen chk' (zip [0..4] generatorCoeffs)

-- | Expand Human-Readable Part (HRP) into high and low 3-bit values for checksum
expandHrp :: String -> [Word8]
expandHrp hrp = 
    let highBits = map (\c -> fromIntegral (fromEnum c `shiftR` 5)) hrp
        lowBits  = map (\c -> fromIntegral (fromEnum c .&. 31)) hrp
    in highBits ++ [0] ++ lowBits

-- | Verify the Bech32 checksum of an HRP and data payload
verifyChecksum :: String -> [Word8] -> Bool
verifyChecksum hrp values =
    let allValues = expandHrp hrp ++ values
        finalPolymod = foldl polymodStep 1 allValues
    in finalPolymod == 1

-- | Main Pure Validation Function for any Cardano Address string
validateCardanoAddress :: String -> ValidationResult
validateCardanoAddress rawAddr =
    let addr = map toLower (List.dropWhile (== ' ') (List.dropWhileEnd (== ' ') rawAddr))
    in case break (== '1') (reverse addr) of
        (_, "") -> InvalidFormat "Missing '1' separator between HRP and data payload"
        (revData, '1':revHrp) ->
            let hrp = reverse revHrp
                dataPart = reverse revData
            in if null hrp
               then InvalidFormat "HRP (Human Readable Part) cannot be empty"
               else if length dataPart < 6
               then InvalidFormat "Data payload is too short (must contain at least 6-char checksum)"
               else case mapM charTo5Bit dataPart of
                   Nothing -> 
                       case List.find (\c -> charTo5Bit c == Nothing) dataPart of
                           Just badChar -> InvalidCharset badChar
                           Nothing -> InvalidFormat "Invalid Bech32 characters detected"
                   Just fiveBitValues ->
                       if not (verifyChecksum hrp fiveBitValues)
                       then InvalidChecksum
                       else ValidAddress (identifyAddressType hrp)
        _ -> InvalidFormat "Malformed address structure"

-- | Identify the Cardano Address category from its HRP prefix
identifyAddressType :: String -> AddressType
identifyAddressType hrp = case hrp of
    "addr"       -> MainnetPayment
    "stake"      -> MainnetStake
    "drep"       -> MainnetDRep
    "addr_test"  -> TestnetPayment
    "stake_test" -> TestnetStake
    other        -> UnknownAddress other

-- | Convenience helper: Is this a valid mainnet payment address?
isMainnetAddress :: String -> Bool
isMainnetAddress addr = case validateCardanoAddress addr of
    ValidAddress MainnetPayment -> True
    _ -> False

-- | Convenience helper: Is this a valid testnet address?
isTestnetAddress :: String -> Bool
isTestnetAddress addr = case validateCardanoAddress addr of
    ValidAddress TestnetPayment -> True
    _ -> False

-- | Convenience helper: Is this a valid DRep governance ID?
isDRepAddress :: String -> Bool
isDRepAddress addr = case validateCardanoAddress addr of
    ValidAddress MainnetDRep -> True
    _ -> False

-- | Convenience helper: Is this a valid staking reward account?
isStakeAddress :: String -> Bool
isStakeAddress addr = case validateCardanoAddress addr of
    ValidAddress MainnetStake -> True
    _ -> False
