{- |
Identifier types shared by the engine.

Abbreviations used in this package:

* WAL  = write-ahead log
* LSM  = log-structured merge-tree
* MVCC = multi-version concurrency control
* CoW  = copy-on-write
* LSN  = log sequence number

When an abbreviation appears in an identifier, either spell it out
(e.g. @WriteAheadLog@) or add a Haddock comment naming the full term.
-}
module MiniDataInfra.MiniPostgres.Types
  ( PageId(..)
  , FrameId(..)
  , TxnId(..)
  , Lsn(..)
  , SlotNum(..)
  , PageSize(..)
  , pageSize
  ) where

import Data.Int (Int32, Int64)
import Data.Word (Word32, Word64)

-- | Database page number: one 8 KB page.
newtype PageId = PageId Int32
  deriving (Eq, Ord, Show)

-- | Buffer-pool frame number.
newtype FrameId = FrameId Int32
  deriving (Eq, Ord, Show)

-- | Transaction identifier.
newtype TxnId = TxnId Int64
  deriving (Eq, Ord, Show)

-- | Log sequence number (LSN): byte offset of a record in the write-ahead log.
newtype Lsn = Lsn Word64
  deriving (Eq, Ord, Show)

-- | Slot number inside a slotted page.
newtype SlotNum = SlotNum Word32
  deriving (Eq, Ord, Show)

newtype PageSize = PageSize Int
  deriving (Eq, Show)

pageSize :: PageSize
pageSize = PageSize 8192
