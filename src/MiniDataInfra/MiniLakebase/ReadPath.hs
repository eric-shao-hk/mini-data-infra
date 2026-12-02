{- |
Read path: which page version does a branch see?

@readPage store branch pageId@ returns the newest version of the same
page at or before the branch's 'visibleLsn'. It never reads the future.
-}
module MiniDataInfra.MiniLakebase.ReadPath
  ( readPage
  ) where

import qualified Data.Map.Strict as M
import MiniDataInfra.MiniLakebase.Types
  ( Branch(..)
  , PageStore
  , PageVersion
  , ReadError(..)
  )
import MiniDataInfra.MiniPostgres.Types (PageId)

-- | Return the latest version of @pageId@ at or before the branch's
-- visible LSN.
readPage :: PageStore -> Branch -> PageId -> Either ReadError PageVersion
readPage store branch pageId =
  case M.lookupLE (pageId, visibleLsn branch) store of
    Just ((storedPageId, _), version)
      | storedPageId == pageId -> Right version
    _ -> Left (NoVersionAtOrBefore pageId (visibleLsn branch))
