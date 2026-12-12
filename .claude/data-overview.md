# Data overview (reference)

How the data works. Look things up here before re-deriving them; fix this file when the data says
otherwise. Every number has its date. Checked against the data or CubeCobra's source unless marked
*unverified*.

**Sections:** [1 Sources](#s1) · [2 Our outputs](#s2) · [3 Coverage](#s3) · [4 Time zone](#s4)


## <a name="s1"></a>1. Sources

### CubeCobra public export (S3)
- Bucket `cubecobra-public`: <https://cubecobra-public.s3.amazonaws.com>, anonymous HTTPS, no AWS CLI needed.
  `?list-type=2&prefix=export/` lists the keys with size and `LastModified`.
- **Cadence:** CubeCobra's monitor rebuilds the export once the last one is older than 90 days
  (`packages/cardUpdateMonitorLambda/src/exportTasks.ts`). Seen: 2026-07-20, then 2026-11-10 (113 days),
  so 90 days is a floor, not a schedule. `cards/*` lag behind: last changed 2026-05-20.
- **What we download** (9 files, ~780 MB): `export/cubes.json` (490 MB on 2026-11-10),
  `export/indexToOracleMap.json`, and `cards/` `indexToOracle`, `carddict`, `metadatadict`, `oracleToId`,
  `manifest`, `oracleTagDict`, `oracleTagNames`.
  **Not downloaded:** `decks/`, `picks/`, `cubeInstances/` (draft data, 2+ GB per 1000 files),
  `comboDict.json` (392 MB), `cardtree.json`, `names.json`, `nameToId.json` (kept in reserve for odd card names).
- **`cubes.json` = public cubes only, mainboard only.** No maybeboard; unlisted and private cubes are
  absent. So it can't feed the dupes report, which needs the maybeboard (use the API).
- **Card numbers are positions, not ids.** Each card in `cubes.json` is an index into
  `export/indexToOracleMap.json`; -1 = unknown or custom card (~0.08 % of slots). The export code does
  `index || -1`, which also turns index 0 into -1. `cards/*` use another list, `cards/indexToOracle.json`,
  built months earlier: it diverges from index 55. **Never mix the two index spaces.** The workflow's
  "MISMATCH" line is this.
- **Mislabelled keys** (inherited from the Python script): `metadatadict`'s key column `id` holds oracle
  ids; `oracleTagDict`'s key column `oracle_id` holds card indices (into `cards/indexToOracle.json`), and
  its values are tag indices into `oracleTagNames`.
- **Quirks we hit:** one Mongo ObjectID leaked into a cube's `following` list as an object, not a
  string (`oid_to_hex()` turns it into the 24-character hex id).
- `carddict` = Scryfall-derived card data per printing; `metadatadict` = CubeCobra's own stats per card
  (ELO, picks, cube count, ...).

### CubeCobra API (for "my cubes")
- `https://cubecobra.com/cube/api/cubejson/<id or shortId>`: 100 requests/min per IP. Public and
  unlisted cubes are visible; private ones answer 404 "Cube not found.". Includes the maybeboard.
- `?date=<unix ms>` returns the cube as it was then (checked: 180 days back differed by 76 cards), so
  week-over-week diffs need no stored snapshots.
- Source: `packages/server/src/router/routes/cube/api/cubeJSON.ts`; who can read what:
  `packages/server/src/serverutils/cubefn.ts`, `isCubeViewable`.

### Scryfall bulk data
- `https://api.scryfall.com/bulk-data/<type>` describes the current file. **The bulk files are now
  gzipped JSON Lines:** the field is `jsonl_download_uri`, with `compressed_size`; there is no
  `download_uri` or `size` (as of 2026-12-10). API calls need a User-Agent and `Accept: application/json`.
- `oracle_cards`: one object per oracle id, 39,412 on 2026-12-10 (25.6 MB gzipped, 202 MB unpacked),
  refreshed daily. Every object has a top-level `oracle_id`. `legalities.vintage` is one of legal,
  restricted, banned, not_legal. Its `released_at` belongs to the printing Scryfall chose, not the first
  printing: for "first printed", take the earliest `released_at` per oracle id in `default_cards`.
- DuckDB reads the `.jsonl.gz` directly: `read_json(path, format = 'newline_delimited')`.


## <a name="s2"></a>2. Our outputs

Artifact `cubecobra-parquet` (90 days), from the 2026-12-10 run on the 2026-11-10 export: 223 MB zipped.

| table | rows | size | key column | from |
|---|--:|--:|---|---|
| `cubes` | 234,998 | 167 MB | `key` (cube id) | `export/cubes.json` |
| `carddict` | 115,308 | 45 MB | `id` (Scryfall printing id) | `cards/carddict.json` |
| `metadatadict` | 37,474 | 30 MB | `id` (really: oracle id) | `cards/metadatadict.json` |
| `oracle_to_id` | 37,474 | 5.3 MB | `oracle_id` | `cards/oracleToId.json` |
| `export_index_to_oracle` | 39,290 | 1.7 MB | `index` (as text) | `export/indexToOracleMap.json` |
| `oracle_tag_dict` | 34,766 | 1.1 MB | `oracle_id` (really: card index) | `cards/oracleTagDict.json` |
| `oracle_tag_names` | 5,190 | 84 KB | `tag_id` (0-based position) | `cards/oracleTagNames.json` |

Types: R writes `string` (not `large_string`) and keeps integers as int32 where pandas made doubles
(`mtgo_id`, `tcgplayer_id`, `firstPrintYear`). `cubes.cards` is a list of int32 (indices, see §1).


## <a name="s3"></a>3. Coverage

Vintage legal + restricted cards on Scryfall (2026-12-10) vs CubeCobra's data
(`.claude/scripts/coverage.R`):

| | cards |
|---|--:|
| Scryfall `oracle_cards` | 39,412 |
| … vintage legal / restricted / banned | 32,452 / 52 / 101 |
| CubeCobra export's card list (2026-11-10) | 39,290 |
| CubeCobra card details (`cards/*`, 2026-05-20) | 37,474 |
| vintage legal + restricted **in the export's card list** | **32,495 of 32,504**: the 9 missing are Secret Lair cards from 2026-11-30 |
| vintage legal + restricted **with card details** | 30,918 of 32,504: the 1,586 missing all came out after the card files' 2026-05-20 update (2026-06-26 to Jan 2027 previews; Jun 628, Aug 198, Oct 283, Nov 475, ...), incl. 1 restricted card (The Fantasticar, `msc`). 1,577 of them are in the export's card list |

So for "all cards", the export's card list is nearly complete, but card details should come from Scryfall,
not from CubeCobra's `cards/*`.


## <a name="s4"></a>4. Time zone

GitHub cron runs in UTC. The tz database in the cloud sandbox (tzdata 2026c) has Alberta on UTC-6 for good
from 2026-11-01, with no more clock changes. Then Mon/Wed 16:00 and Sat 08:00 local are 22:00 and 14:00 UTC
all year. *Unverified by the user, who lives there.*
