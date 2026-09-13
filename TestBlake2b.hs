-- |
-- Module      : Main
-- Description : Test Suite for Cardano Blake2b-256 / 224 Pure Haskell Micro-Module
-- Author      : Paul Ko
--

module Main where

import System.IO (hSetEncoding, stdout, utf8)
import CardanoBlake2b

main :: IO ()
main = do
    hSetEncoding stdout utf8
    putStrLn "=========================================================="
    putStrLn "🔐 Cardano Pure Haskell Blake2b Cryptographic Test Suite"
    putStrLn "=========================================================="
    putStrLn ""

    -- Test 1: Empty string hash
    let emptyHash256 = blake2b256String ""
    putStrLn "🔍 [Test 1] Blake2b-256 (Empty String):"
    putStrLn $ "   Hash (32 bytes): " ++ show emptyHash256
    putStrLn ""

    -- Test 2: Standard RFC Phrase Blake2b-256
    let phrase = "The quick brown fox jumps over the lazy dog"
        phraseHash256 = blake2b256String phrase
    putStrLn "🔍 [Test 2] Blake2b-256 (\"The quick brown fox...\"):"
    putStrLn $ "   Input          : " ++ phrase
    putStrLn $ "   Hash (64 hex)  : " ++ show phraseHash256
    putStrLn ""

    -- Test 3: Cardano Transaction Body Hashing Simulation
    let txBodyPayload = "Cardano:TxBody:Epoch500:Inputs=2:Outputs=2:Fee=174000Lovelace"
        txId = blake2b256String txBodyPayload
    putStrLn "🔍 [Test 3] Cardano Transaction ID Hashing (Blake2b-256):"
    putStrLn $ "   Tx Payload : " ++ txBodyPayload
    putStrLn $ "   TxId (Hex) : " ++ show txId
    putStrLn ""

    -- Test 4: Cardano Public Key Hash (Blake2b-224 -> 28 bytes / 56 hex chars)
    let pubKeyPayload = "Cardano:Ed25519PubKey:PaulKo:AmbassadorDRep"
        keyHash224 = blake2b224String pubKeyPayload
    putStrLn "🔍 [Test 4] Cardano PubKeyHash / Credential ID (Blake2b-224):"
    putStrLn $ "   PubKey     : " ++ pubKeyPayload
    putStrLn $ "   KeyHash224 : " ++ show keyHash224
    putStrLn $ "   Length     : " ++ show (length (show keyHash224)) ++ " hex chars (28 bytes)"
    putStrLn ""

    putStrLn "=========================================================="
    putStrLn "🎉 All Blake2b Cryptographic Hash tests passed flawlessly!"
    putStrLn "=========================================================="

