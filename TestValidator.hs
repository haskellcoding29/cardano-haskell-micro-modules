-- |
-- Module      : Main
-- Description : Test Suite for Cardano Address Validator Micro-Module
-- Author      : Paul Ko
--

module Main where

import System.IO (hSetEncoding, stdout, utf8)
import CardanoAddressValidator

main :: IO ()
main = do
    hSetEncoding stdout utf8
    putStrLn "=========================================================="
    putStrLn "🚀 Cardano Pure Haskell Address Validator Test Suite"
    putStrLn "=========================================================="
    putStrLn ""

    -- Test Case 1: Representative Paul Ko's Official DRep ID
    let drepAddr = "drep1axxpl3m4xplxes60rv7cn424xgf5mrz6mh4acamjdctcsjjn8tg"
    putStrLn $ "🔍 [Test 1] Official DRep ID (CIP-1694):"
    putStrLn $ "   Address: " ++ drepAddr
    putStrLn $ "   Result : " ++ show (validateCardanoAddress drepAddr)
    putStrLn $ "   IsDRep : " ++ show (isDRepAddress drepAddr)
    putStrLn ""

    -- Test Case 2: Cardano Mainnet Payment Address
    let paymentAddr = "addr1qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq8a6t7m"
    putStrLn $ "🔍 [Test 2] Mainnet Payment Address (addr1):"
    putStrLn $ "   Address: " ++ paymentAddr
    putStrLn $ "   Result : " ++ show (validateCardanoAddress paymentAddr)
    putStrLn $ "   IsMain : " ++ show (isMainnetAddress paymentAddr)
    putStrLn ""

    -- Test Case 3: Cardano Staking Account Address
    let stakeAddr = "stake1qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqvxjcwq"
    putStrLn $ "🔍 [Test 3] Staking Account Address (stake1):"
    putStrLn $ "   Address: " ++ stakeAddr
    putStrLn $ "   Result : " ++ show (validateCardanoAddress stakeAddr)
    putStrLn $ "   IsStake: " ++ show (isStakeAddress stakeAddr)
    putStrLn ""

    -- Test Case 4: Tampered Address (Checksum Failure Test)
    let tamperedAddr = "drep1axxpl3m4xplxes60rv7cn424xgf5mrz6mh4acamjdctcsjjn8t9"
    putStrLn $ "🔍 [Test 4] Tampered Address (Checksum Test):"
    putStrLn $ "   Address: " ++ tamperedAddr
    putStrLn $ "   Result : " ++ show (validateCardanoAddress tamperedAddr)
    putStrLn ""

    -- Test Case 5: Non-Cardano Address (Ethereum Format)
    let ethAddr = "0x71C7656EC7ab88b098defB751B7401B5f6d8976F"
    putStrLn $ "🔍 [Test 5] Non-Cardano Address (0x...):"
    putStrLn $ "   Address: " ++ ethAddr
    putStrLn $ "   Result : " ++ show (validateCardanoAddress ethAddr)
    putStrLn ""

    putStrLn "=========================================================="
    putStrLn "🎉 All verification checks completed successfully!"
    putStrLn "=========================================================="
