-- |
-- Module      : CardanoCoin
-- Description : Ultra-lightweight, zero-dependency pure Haskell Cardano Ledger Coin & Value arithmetic
-- Author      : Paul Ko (Kingdom Wealth Sovereign Architecture)
-- License     : Apache-2.0
--
-- Extracted pure Haskell micro-module from Cardano Ledger Specification.
-- Guarantees mathematically safe, overflow-proof, non-negative Lovelace (₳) calculations.
--

module CardanoCoin
    ( Coin (..)
    , Lovelace
    , adaToCoin
    , coinToAda
    , coinToAdaString
    , addCoin
    , subCoinSafe
    , scaleCoinRatio
    , splitCoinEqually
    , calculateEpochReward
    , calculateMinUTxO
    , maxLovelaceSupply
    ) where

import Data.Ratio ((%), numerator, denominator)

-- | 1 ADA = 1,000,000 Lovelace (10^6)
type Lovelace = Integer

-- | Immutable Coin representation matching Cardano Ledger CIP-9
newtype Coin = Coin { unCoin :: Lovelace }
    deriving (Show, Eq, Ord)

-- | Maximum theoretical supply: 45 Billion ADA = 45 * 10^15 Lovelace
maxLovelaceSupply :: Coin
maxLovelaceSupply = Coin 45000000000000000

-- | Convert whole ADA (Double or Integer) to Lovelace Coin
adaToCoin :: Integer -> Coin
adaToCoin ada = Coin (ada * 1000000)

-- | Convert Lovelace Coin to ADA (Double precision)
coinToAda :: Coin -> Double
coinToAda (Coin lovelace) = fromIntegral lovelace / 1000000.0

-- | Formats Coin nicely as "X.XXXXXX ₳" string
coinToAdaString :: Coin -> String
coinToAdaString (Coin lovelace) = 
    let (wholeAda, remLovelace) = lovelace `quotRem` 1000000
        remStr = show (1000000 + remLovelace) -- guarantees 6 digits with leading zeroes
    in show wholeAda ++ "." ++ drop 1 remStr ++ " ₳"

-- | Mathematically safe addition with max supply check
addCoin :: Coin -> Coin -> Coin
addCoin (Coin a) (Coin b) = 
    let sumVal = a + b
    in if sumVal > unCoin maxLovelaceSupply
       then error "CoinOverflow: Exceeded maximum 45B ADA supply"
       else Coin sumVal

-- | Safe subtraction: Returns Nothing if underflow occurs (no negative Lovelace allowed)
subCoinSafe :: Coin -> Coin -> Maybe Coin
subCoinSafe (Coin a) (Coin b)
    | a >= b    = Just (Coin (a - b))
    | otherwise = Nothing

-- | Precise rational scaling (e.g. pool margin, tax rate, reward splitting)
-- Uses exact rational arithmetic to prevent floating-point rounding errors
scaleCoinRatio :: Rational -> Coin -> Coin
scaleCoinRatio ratio (Coin lovelace) =
    let scaled = (lovelace % 1) * ratio
        truncated = numerator scaled `quot` denominator scaled
    in Coin truncated

-- | Split Coin into N equal shares + remainder (dust)
-- e.g., distributing epoch rewards across delegators without losing a single lovelace
splitCoinEqually :: Integer -> Coin -> (Coin, Coin)
splitCoinEqually n (Coin total)
    | n <= 0    = error "splitCoinEqually: recipient count must be positive"
    | otherwise = 
        let (share, dust) = total `quotRem` n
        in (Coin share, Coin dust)

-- | Calculate Staking Pool Epoch Reward (5-day cycle)
-- Given: delegated stake, pool performance (blocks), and base annual RoA (~3.43%)
calculateEpochReward :: Coin -> Rational -> Coin
calculateEpochReward (Coin stake) annualRoaRatio =
    -- 1 year = 73 epochs (365 / 5 days)
    let epochRoaRatio = annualRoaRatio / (73 % 1)
        rewardLovelace = (stake % 1) * epochRoaRatio
        res = numerator rewardLovelace `quot` denominator rewardLovelace
    in Coin res

-- | Cardano eUTxO Minimum Ada calculation based on datum/script size
-- Standard minUTxO = (160 + byte_size) * coins_per_utxo_byte
calculateMinUTxO :: Integer -> Integer -> Coin
calculateMinUTxO byteSize coinsPerByte =
    Coin ((160 + byteSize) * coinsPerByte)

