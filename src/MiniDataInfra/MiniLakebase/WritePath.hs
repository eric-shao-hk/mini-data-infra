{- |
Write path: WAL append, safekeeper quorum, and page materialization.

This module models one invariant: commit waits for the write-ahead log
(WAL) quorum, not for the page object to be materialized.
-}
module MiniDataInfra.MiniLakebase.WritePath
  ( WalRecord(..)
  , Safekeeper(..)
  , CommitError(..)
  , appendWal
  , quorum
  , commit
  , materialize
  ) where

import qualified Data.Map.Strict as M
import MiniDataInfra.MiniLakebase.Types
  ( PageStore
  , PageVersion(..)
  )
import MiniDataInfra.MiniPostgres.Types (Lsn(..), PageId)

-- | One WAL record. The LSN is the record's position in the log.
data WalRecord = WalRecord
  { walLsn   :: Lsn
  , walPageId :: PageId
  , walValue :: String
  } deriving (Eq, Show)

-- | One replica of the WAL. A quorum is at least two of three.
data Safekeeper = Safekeeper
  { safekeeperName      :: String
  , safekeeperHasRecord :: Bool
  } deriving (Eq, Show)

data CommitError
  = NoQuorum
  deriving (Eq, Show)

-- | Append a WAL record at the next LSN.
appendWal :: Lsn -> PageId -> String -> (WalRecord, Lsn)
appendWal (Lsn next) pageId value =
  (WalRecord (Lsn next) pageId value, Lsn (next + 1))

-- | At least two of three safekeepers have the record.
quorum :: [Safekeeper] -> Bool
quorum acks = length (filter safekeeperHasRecord acks) >= 2

-- | Commit only needs the quorum. It does not wait for materialization.
commit :: [Safekeeper] -> WalRecord -> Either CommitError Lsn
commit acks record
  | quorum acks = Right (walLsn record)
  | otherwise   = Left NoQuorum

-- | Pageserver: turn a committed WAL record into a page version.
materialize :: WalRecord -> PageStore -> PageStore
materialize record store =
  M.insert
    (walPageId record, walLsn record)
    (PageVersion (walPageId record) (walLsn record) (walValue record))
    store
