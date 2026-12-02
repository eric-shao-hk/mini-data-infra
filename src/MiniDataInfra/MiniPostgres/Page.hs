{-|
Module      : MiniDataInfra.MiniPostgres.Page
Description : Pages and record identifiers.

The storage hierarchy:

> DISK
> ┌──────────────┐ ┌──────────────┐
> │  PageId 0    │ │  PageId 1    │
> └──────────────┘ └──────────────┘
>         │ read / write one whole page
>         ▼
> RAM
> ┌────────────────────────────────┐
> │ Page { pageId, pageData, ... } │
> └────────────────────────────────┘


> Analogy:
> - page = a shelf,
> - slot entry = a label saying “item at position 8096, 64 cm long”,
> - tuple bytes = the item,
> - Rid = shelf number + label number.


> Page (the shelf)
> ┌──────────────────────────┐
> │ pageId       :: PageId   │
> │ pageData     :: 8 KB     │
> │ pagePinCount :: Int      │
> │ pageDirty    :: Bool     │
> └──────────────────────────┘


> Page.pageData
> ┌────────┬──────────────────┬──────────────┐
> │ header │ slots array ───► │ ◄── tuples   │
> └────────┴──────────────────┴──────────────┘
>
> slots:
> slot entry = shelf-local label (offset + length)
> | slot entry | (offset, length) descriptor         | slot array of the page          |
>
> tuples:
> A tuple is an ordered list of values: (42, "snake", true)
> At the storage layer, a tuple is not just the values. It is the row plus its header:
> Tuple
> ├── header: visibility/version info, NULL bitmap, flags
> └── data:   attribute values, in schema order
> | Tuple      | the row’s data: header + attributes | tuple area of the page          |

> Rid (call number: shelf + label)
> ┌──────────────────┐
> │ ridPageId  :: PageId
> │ ridSlotNum :: SlotNum
> └──────────────────┘
> Rid        = database-wide call number (PageId, SlotNum)
> | Rid        | (PageId, SlotNum) address           | outside the page; passed around |

> One item, two kinds of references.
> ┌─────────────────────────────────────┐
> │ slot 0  →  tuple A   ←  Rid (7, 0)  │
> │ slot 1  →  tuple B   ←  Rid (7, 1)  │
> │ slot 2  →  tuple C   ←  Rid (7, 2)  │
> └─────────────────────────────────────┘


-}
module MiniDataInfra.MiniPostgres.Page where
import Data.ByteString (ByteString)
import MiniDataInfra.MiniPostgres.Types (PageId, SlotNum)

{-|
A record identifier (RID): a tuple's physical address, @(PageId, SlotNum)@.

> Rid (PageId 1, SlotNum 1) ──► the tuple at offset 8096

This is not a primary key. The application must not rely on it.
-}
-- BusTub: RID = (page_id,slot_num). slot_num is a logical index.
-- “Creates a new Record Identifier for the given page identifier and slot number.”
-- “The DBMS assigns each logical tuple a unique record identifier that represents its physical location in the database (e.g., file id, page id, slot number).”
data Rid = Rid
  { ridPageId  :: PageId   -- ^ which page on disk
  , ridSlotNum :: SlotNum  -- ^ which slot inside that page
  } deriving (Eq, Ord, Show)

{-|
One 8 KB block, cached in RAM.
-}
-- BusTub: Page wraps raw data plus buffer-pool bookkeeping.
data Page = Page
  { pageId       :: PageId      -- ^ disk address of this page
  , pageData     :: ByteString  -- ^ exactly 8192 bytes
  , pagePinCount :: Int         -- ^ pins preventing eviction
  , pageDirty    :: Bool        -- ^ differs from the disk copy
  } deriving (Eq, Show)
