module Main where

import qualified Data.Map.Strict as M
import MiniDataInfra.MiniLakebase.ReadPath (readPage)
import MiniDataInfra.MiniLakebase.Types
  ( Branch(..)
  , BranchName(..)
  , PageVersion(..)
  )
import MiniDataInfra.MiniLakebase.WritePath
  ( Safekeeper(..)
  , appendWal
  , commit
  , materialize
  )
import MiniDataInfra.MiniPostgres.Types (Lsn(..), PageId(..))

main :: IO ()
main = do
  readDemo
  writeDemo

readDemo :: IO ()
readDemo = do
  let store = M.fromList
        [ ((PageId 7, Lsn 100), PageVersion (PageId 7) (Lsn 100) "10 orders")
        , ((PageId 7, Lsn 120), PageVersion (PageId 7) (Lsn 120) "11 orders")
        ]
      production = Branch (BranchName "production") (Lsn 120)
      oldBranch  = Branch (BranchName "branch-at-100") (Lsn 100)
      tooEarly   = Branch (BranchName "too-early") (Lsn 90)

  putStrLn "== read at different branches =="
  print (readPage store production (PageId 7))
  print (readPage store oldBranch (PageId 7))
  print (readPage store tooEarly (PageId 7))

  putStrLn "== zero-copy check =="
  let before = M.size store
      dev = Branch (BranchName "dev") (Lsn 100)
      after = M.size store
  print (before, after, branchName dev, visibleLsn dev)

writeDemo :: IO ()
writeDemo = do
  let startLsn = Lsn 100
      (record, nextLsn) = appendWal startLsn (PageId 7) "11 orders"

      oneAck =
        [ Safekeeper "sk1" True
        , Safekeeper "sk2" False
        , Safekeeper "sk3" False
        ]
      twoAcks =
        [ Safekeeper "sk1" True
        , Safekeeper "sk2" True
        , Safekeeper "sk3" False
        ]

      before = M.fromList
        [ ((PageId 7, Lsn 90), PageVersion (PageId 7) (Lsn 90) "10 orders")
        ]

      branch99  = Branch (BranchName "branch-at-99") (Lsn 99)
      branch100 = Branch (BranchName "branch-at-100") (Lsn 100)

  putStrLn "== WAL append =="
  print record
  print nextLsn

  putStrLn "== commit with 1/3 acks =="
  print (commit oneAck record)

  putStrLn "== commit with 2/3 acks =="
  print (commit twoAcks record)

  putStrLn "== materialize =="
  let after = materialize record before
  print (M.size before, M.size after)

  putStrLn "== read after materialize =="
  print (readPage after branch100 (PageId 7))
  print (readPage after branch99 (PageId 7))
