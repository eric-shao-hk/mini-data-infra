{- |
Core types for the miniLakebase read-path experiment.

These are deliberately small: a branch selects a visible log sequence
number (LSN), and a page version is the content of one page at one LSN.
-}
module MiniDataInfra.MiniLakebase.Types
  ( BranchName(..)
  , Branch(..)
  , PageVersion(..)
  , PageStore
  , ReadError(..)
  ) where

import Data.Map.Strict (Map)
import MiniDataInfra.MiniPostgres.Types (Lsn, PageId)

-- | Human-readable branch name, for example @production@ or @dev@.
newtype BranchName = BranchName String
  deriving (Eq, Ord, Show)

-- | A branch is a view: it selects the newest version at or before
-- 'visibleLsn'. It does not own page data.
data Branch = Branch
  { branchName :: BranchName
  , visibleLsn :: Lsn
  } deriving (Eq, Show)

-- | The content of one page at one LSN.
data PageVersion = PageVersion
  { versionPageId :: PageId
  , versionLsn   :: Lsn
  , versionValue :: String
  } deriving (Eq, Show)

-- | Versions are keyed by page and LSN. A real store would use a
-- manifest or a version map; this map is the smallest useful model.
type PageStore = Map (PageId, Lsn) PageVersion

-- | Why a page could not be read at a branch's visible LSN.
data ReadError
  = NoVersionAtOrBefore PageId Lsn
  deriving (Eq, Show)
