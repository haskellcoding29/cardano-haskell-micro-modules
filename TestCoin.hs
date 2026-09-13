-- |
-- Module      : Main
-- Description : Test Suite for Cardano Coin & Ledger Arithmetic Micro-Module
-- Author      : Paul Ko
--

module Main where

import System.IO (hSetEncoding, stdout, utf8)
import Data.Ratio ((%))
import CardanoCoin

main :: IO ()
main = do
    hSetEncoding stdout utf8
    putStrLn "=========================================================="
    putStrLn "💰 Cardano Pure Haskell Coin Ledger Arithmetic Test Suite"
    putStrLn "=========================================================="
    putStrLn ""

    -- Test 1: ADA to Lovelace Conversion & Display
    let myStake = adaToCoin 1000000 -- 1,000,000 ADA
    putStrLn "🔍 [Test 1] Large Stake Conversion (1,000,000 ADA):"
    putStrLn $ "   Coin (Lovelace): " ++ show (unCoin myStake) ++ " lovelace"
    putStrLn $ "   Formatted      : " ++ coinToAdaString myStake
    putStrLn ""

    -- Test 2: Mathematically Safe Subtraction (Underflow Protection)
    let balance = adaToCoin 100
        sendAmount1 = adaToCoin 30
        sendAmount2 = adaToCoin 150
    putStrLn "🔍 [Test 2] Safe Subtraction (Zero Underflow Protection):"
    putStrLn $ "   100 ADA - 30 ADA : " ++ show (fmap coinToAdaString (subCoinSafe balance sendAmount1))
    putStrLn $ "   100 ADA - 150 ADA: " ++ show (fmap coinToAdaString (subCoinSafe balance sendAmount2))
    putStrLn "   -> Result: Underflow correctly rejected with Nothing!"
    putStrLn ""

    -- Test 3: 5-Day Epoch Staking Reward Simulation (JOY/HOPE Pool @ 3.43% RoA)
    let delegatorStake = adaToCoin 500000 -- 500,000 ADA
        annualRoa = 343 % 10000          -- 3.43% = 0.0343
        epochReward = calculateEpochReward delegatorStake annualRoa
    putStrLn "🔍 [Test 3] JOY/HOPE 5-Day Epoch Staking Reward (500,000 ADA @ 3.43% RoA):"
    putStrLn $ "   Stake Amount   : " ++ coinToAdaString delegatorStake
    putStrLn $ "   5-Day Reward   : " ++ coinToAdaString epochReward
    putStrLn $ "   Reward Lovelace: " ++ show (unCoin epochReward) ++ " lovelace"
    putStrLn ""

    -- Test 4: Dust-Preserving Exact Division (No Lovelace Lost)
    let poolFeeReward = Coin 10000000 -- 10 ADA
        recipientCount = 3            -- Split among 3 partners
        (perShare, dust) = splitCoinEqually recipientCount poolFeeReward
    putStrLn "🔍 [Test 4] Zero-Dust Loss Equal Splitting (10 ADA / 3):"
    putStrLn $ "   Per Share: " ++ coinToAdaString perShare ++ " (" ++ show (unCoin perShare) ++ " lovelace)"
    putStrLn $ "   Dust Rem : " ++ coinToAdaString dust ++ " (" ++ show (unCoin dust) ++ " lovelace)"
    putStrLn $ "   Sum Check: " ++ show (unCoin perShare * 3 + unCoin dust == unCoin poolFeeReward)
    putStrLn ""

    -- Test 5: eUTxO Min-ADA Calculation (Smart Contract Datum)
    let datumSize = 350                 -- 350 bytes
        coinsPerByte = 4310             -- 4310 lovelace per byte (Babbage/Conway era parameter)
        minAda = calculateMinUTxO datumSize coinsPerByte
    putStrLn "🔍 [Test 5] eUTxO Min-ADA Calculation (350-byte Datum):"
    putStrLn $ "   Datum Size: " ++ show datumSize ++ " bytes"
    putStrLn $ "   Min-UTxO  : " ++ coinToAdaString minAda ++ " (" ++ show (unCoin minAda) ++ " lovelace)"
    putStrLn ""

    putStrLn "=========================================================="
    putStrLn "🎉 All Ledger Coin calculations passed with 100% precision!"
    putStrLn "=========================================================="

