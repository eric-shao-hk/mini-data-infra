module MiniDataInfra.Types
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

newtype PageId = PageId Int32
  deriving (Eq, Ord, Show)

newtype FrameId = FrameId Int32
  deriving (Eq, Ord, Show)

newtype TxnId = TxnId Int64
  deriving (Eq, Ord, Show)

newtype Lsn = Lsn Word64
  deriving (Eq, Ord, Show)

newtype SlotNum = SlotNum Word32
  deriving (Eq, Ord, Show)

newtype PageSize = PageSize Int
  deriving (Eq, Show)

pageSize :: PageSize
pageSize = PageSize 8192
