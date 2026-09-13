-- |
-- Module      : CardanoMerkleTree
-- Description : Ultra-lightweight, zero-dependency pure Haskell Merkle Tree & Cryptographic Proof Engine
-- Author      : Paul Ko (Kingdom Wealth Sovereign Architecture)
-- License     : Apache-2.0
--
-- Pure Haskell Merkle Tree implementation matching Cardano Layer-2 Hydra and Midnight ZK-Rollup specifications.
-- Uses Blake2b-256 for root hashing and O(log N) inclusion proofs.
--
-- ZERO external heavy dependencies.
--

module CardanoMerkleTree
    ( MerkleTree (..)
    , MerkleProof (..)
    , Side (..)
    , mkMerkleTree
    , rootHash
    , mkProof
    , verifyProof
    , hashLeaf
    , combineHashes
    ) where

import CardanoBlake2b (Hash256 (..), blake2b256, hashToHex)
import Data.Word (Word8)
import qualified Data.List as List

-- | Tree Branch Direction for Merkle Path Traversal
data Side = LeftNode | RightNode
    deriving (Show, Eq)

-- | Immutable Binary Merkle Tree
data MerkleTree a
    = Empty
    | Leaf Hash256 a
    | Node Hash256 (MerkleTree a) (MerkleTree a)
    deriving (Show, Eq)

-- | Merkle Membership Proof (O(log N) siblings)
data MerkleProof a = MerkleProof
    { proofItem :: a
    , proofPath :: [(Side, Hash256)]
    } deriving (Show, Eq)

-- | Hash an individual leaf element with a domain separation prefix 0x00 (prevents second-preimage attacks)
hashLeaf :: (a -> [Word8]) -> a -> Hash256
hashLeaf serializer item = blake2b256 (0x00 : serializer item)

-- | Combine two child hashes with domain separation prefix 0x01
combineHashes :: Hash256 -> Hash256 -> Hash256
combineHashes (Hash256 leftBytes) (Hash256 rightBytes) =
    blake2b256 (0x01 : (leftBytes ++ rightBytes))

-- | Retrieve the root hash of any Merkle Tree
rootHash :: MerkleTree a -> Hash256
rootHash Empty = blake2b256 []
rootHash (Leaf h _) = h
rootHash (Node h _ _) = h

-- | Construct a balanced Merkle Tree from a list of items
mkMerkleTree :: (a -> [Word8]) -> [a] -> MerkleTree a
mkMerkleTree _ [] = Empty
mkMerkleTree serializer items = buildLevel (map (\x -> Leaf (hashLeaf serializer x) x) items)
  where
    buildLevel [] = Empty
    buildLevel [single] = single
    buildLevel nodes = buildLevel (pairUp nodes)

    pairUp [] = []
    pairUp [oddOne] = [oddOne]
    pairUp (left:right:rest) =
        let parentHash = combineHashes (rootHash left) (rootHash right)
        in Node parentHash left right : pairUp rest

-- | Generate a Merkle Inclusion Proof for a specific item in the tree
mkProof :: (Eq a) => (a -> [Word8]) -> a -> MerkleTree a -> Maybe (MerkleProof a)
mkProof serializer target tree = do
    path <- findPath tree
    Just (MerkleProof target path)
  where
    targetLeafHash = hashLeaf serializer target

    findPath Empty = Nothing
    findPath (Leaf h item)
        | item == target = Just []
        | otherwise      = Nothing
    findPath (Node _ left right) =
        case findPath left of
            Just leftPath -> Just (leftPath ++ [(RightNode, rootHash right)])
            Nothing ->
                case findPath right of
                    Just rightPath -> Just (rightPath ++ [(LeftNode, rootHash left)])
                    Nothing        -> Nothing

-- | Cryptographically verify whether a Merkle Proof is valid against an expected Root Hash
verifyProof :: (a -> [Word8]) -> Hash256 -> MerkleProof a -> Bool
verifyProof serializer expectedRoot (MerkleProof item path) =
    let startHash = hashLeaf serializer item
        accumulateHash currHash (side, siblingHash) =
            case side of
                RightNode -> combineHashes currHash siblingHash
                LeftNode  -> combineHashes siblingHash currHash
        calculatedRoot = foldl accumulateHash startHash path
    in calculatedRoot == expectedRoot

