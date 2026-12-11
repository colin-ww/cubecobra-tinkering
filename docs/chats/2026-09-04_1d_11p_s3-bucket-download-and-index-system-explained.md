---
title: "🔮 S3 bucket download and index system explained"
project: null
pinned: false
first_activity: "2026-09-03 07:58"
last_activity: "2026-09-04 18:14"
span_days: 1
prompts: 11
uuid: "a5c43fe3-2179-4179-9027-b697b5e67bd4"
chat_url: "https://claude.ai/chat/a5c43fe3-2179-4179-9027-b697b5e67bd4"
json: "https://github.com/colin-ww/llm-history/blob/main/claude/json/no-project/2026-09-04_1d_11p_s3-bucket-download-and-index-system-explained.json"
prompts_only: "https://github.com/colin-ww/llm-history/blob/main/claude/prompts/no-project/2026-09-04_1d_11p_s3-bucket-download-and-index-system-explained.md"
---

> Copied from my private chat archive on 2026-12-11 ([full chat](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-09-04_1d_11p_s3-bucket-download-and-index-system-explained.md), private). Claude's thinking and memory-tool blocks are left out here.

# 🔮 S3 bucket download and index system explained

> **Conversation Overview**
> 
> This conversation focused on exploring CubeCobra's public S3 data export for personal analytical use, with the person working through a series of technical questions about AWS S3 concepts, data formats, and pipeline design before arriving at concrete CI and analysis code. The person is a hobbyist working primarily on a phone or occasionally a work browser, interested in Magic: The Gathering cube analytics, and planning to use R, DuckDB, and/or LLM assistance for most analysis work — ideally run in GitHub Actions runners rather than locally.
> 
> The conversation covered S3 fundamentals (public bucket access via plain HTTPS curl without AWS CLI, `cp` vs `sync` behavior, include/exclude filter ordering), format tradeoffs (JSON vs Parquet vs DuckDB vs SQLite, with particular attention to how map-shaped vs array-shaped JSON requires different handling), and the structure of CubeCobra's specific export files. File sizes were established for all relevant files from XML listings the person provided: `cubes.json` (~449MB), `carddict.json` (~226MB), `metadatadict.json` (~96MB), `indexToOracleMap.json` (~1.8MB), `simpleCardDict.json` (~8.7MB), `cardtree.json` (~2.4MB), and `comboDict.json` (~392MB — flagged as a surprise). The person decided to use `oid2` as their compact surrogate integer key (replacing Oracle UUIDs) in all processed/output data. The shorthand `pop` was chosen for the card-popularity metric (pct of CubeCobra cubes containing a card), already present in `metadatadict`.
> 
> Claude produced two code artifacts: a GitHub Actions workflow (`.github/workflows/cubecobra-sync.yml`) that downloads nine specific JSON files via plain HTTPS curl, diffs the two `indexToOracle` maps to verify they're identical as documented, and uploads converted Parquet as a release artifact; and a Python conversion script (`scripts/convert_to_parquet.py`) handling both array-shaped and map-shaped JSON files, with row-count verification printed per file. Both were smoke-tested against synthetic data. Claude also produced an R analysis script (`scripts/cube_similarity_and_summaries.R`) implementing pairwise weighted Jaccard similarity via sparse matrix crossproduct (`Matrix::tcrossprod`), cube-level summary statistics (size, legality percentages, rarity/year/similarity percentiles), and user-level summaries for spam/pattern detection — with a note that the pairwise table should be filtered by a `wjac > 0.10` threshold before writing due to potential scale issues. An exclusion/attrition table was proposed with three ordered steps: `n_cards` 150–1000, `following >= 1`, then similarity-based outlier removal last. The person's file selection decisions: download `cubes.json`, `indexToOracleMap.json`, `carddict.json`, `metadatadict.json`, `oracleToId.json`, `manifest.json`, `oracleTagDict.json`, `oracleTagNames.json`; skip all image/illustration files, combo files (`comboDict.json`, `comboTree.json`, `comboOracleToIndex.json`), and most name-lookup files — though `nameToId.json` or a names file was flagged as potentially needed later for edge-case card name resolution.

---

## 👤 User · 2026-09-03 07:58

What is S3 bucket, opts dload or see how big, can download all or part? Req Cli?  

Also why index Oracle map 2 diff places? Why export different than cards folders?  

Downloading the Data  
All exported data is available from our public S3 bucket. You can download the entire dataset using the AWS CLI:  
aws s3 sync s3://cubecobra-public/export/ ./data/ --no-sign-request  

Export Structure Overview  
The export consists of several JSON files that work together. To minimize file sizes, cards are represented as numeric indexes rather than full card names or IDs. Understanding the index system is key to working with this data.  
export/  
├── indexToOracleMap.json    # Index → Oracle ID mapping  
├── simpleCardDict.json      # Oracle ID → Card metadata  
├── cubes.json               # All cube lists  
├── decks/  
│   └── {n}.json             # Completed draft decks (batched)  
├── picks/  
│   └── {n}.json             # Individual draft picks (batched)  
└── cubeInstances/  
    └── {n}.json             # Draft card pools (batched)  

cards/  
├── manifest.json            # Version/checksum for card data  
├── carddict.json            # Complete card database  
├── indexToOracle.json       # Index → Oracle mapping  
├── metadatadict.json        # Card metadata (ELO, picks, etc.)  
├── nameToId.json            # Card name → ID lookup  
├── oracleToId.json          # Oracle ID → card ID lookup  
├── names.json               # All card names  

The Index System  
To keep file sizes manageable, all cards throughout the export are represented as numeric indexes. These indexes map to Scryfall Oracle IDs, which uniquely identify each card regardless of printing.  
indexToOracleMap.json  
A mapping from numeric index to Oracle ID. Use this to convert card indexes found elsewhere in the export to Oracle IDs.  
{  
  "0": "0000579f-7b35-4ed3-b44c-db2a538066fe",  
  "1": "00006596-1166-4a79-8443-ca9f82e6db4e",  
  "2": "0000a54c-a511-4925-92dc-01b937f9afad",  
  ...  
}  
simpleCardDict.json  
Card metadata keyed by Oracle ID. After converting an index to an Oracle ID, look it up here to get card details.  
{  
  "0000579f-7b35-4ed3-b44c-db2a538066fe": {  
    "name": "Lightning Bolt",  
    "image": "https://cards.scryfall.io/small/front/...",  
    "elo": 1205,  
    "type": "Instant",  
    "cmc": 1  
  },  
  ...  
}  
Converting Index to Card  
To resolve a card index to its full details:  
// Example: Convert index 42 to card data  
const indexToOracle = indexToOracleMap["42"];  // Get Oracle ID  
const card = simpleCardDict[indexToOracle];     // Get card details  
console.log(card.name);                         // "Lightning Bolt"  

---

## 🤖 Claude · 2026-09-03 07:58

## S3 bucket

- It's just a public, unauthenticated bucket (`--no-sign-request` means no AWS credentials needed) — anyone can read it, nobody can write.
- **Size/browsing without CLI**: hit the S3 REST API directly, e.g. `https://cubecobra-public.s3.amazonaws.com/?list-type=2&prefix=export/` returns XML with keys + sizes. Or use `aws s3 ls s3://cubecobra-public/export/ --recursive --human-readable --summarize --no-sign-request` if you do have CLI.
- **CLI required?** No — you can `curl`/`wget` individual files by their public HTTPS URL (`https://cubecobra-public.s3.amazonaws.com/export/cubes.json`) with zero AWS tooling. CLI is just convenient for bulk sync.
- **Partial download**: yes.
  - `aws s3 sync` with `--exclude "*" --include "picks/*"` etc. to grab a subdirectory.
  - Or `aws s3 cp s3://cubecobra-public/export/cubes.json .` for a single file.
  - Without CLI: curl the individual file URLs you want (works for anything not batched oddly), or use `aws s3api list-objects-v2` (needs CLI) / the REST XML listing (no CLI) to enumerate keys first.

## Why two index→Oracle maps

`export/indexToOracleMap.json` and `cards/indexToOracle.json` are almost certainly **separate numbering schemes** for two independently-versioned datasets:

- `export/` = a snapshot of cube/deck/pick data — its index is scoped to *that* export batch, tied to whatever card set was live when it was generated.
- `cards/` = the standalone card database (with `manifest.json` giving version/checksum) — it's updated independently as Scryfall data changes, so its index drifts over time as cards are added.

Practical implication: **don't mix them**. An index found in `decks/`, `picks/`, `cubeInstances/`, or `cubes.json` must be resolved via `export/indexToOracleMap.json`, never via `cards/indexToOracle.json` — even though structurally they look identical, the integers aren't guaranteed to point to the same card across the two files.

## Why `export/` and `cards/` are different exports at all

They serve different purposes:

- **`export/`** = CubeCobra's own **usage data** — cubes people built, drafts people did, picks people made. This only CubeCobra has; it's the actual product data.
- **`cards/`** = a **mirror/cache of Scryfall's card database**, reshaped into CubeCobra's preferred lookup structures (name→id, oracle→id, metadata with ELO/pick stats CubeCobra computed). Scryfall already publishes bulk data, but CubeCobra ships its own copy so consumers don't need to hit Scryfall separately and get CubeCobra-specific fields (ELO, pick counts) baked in.

They're versioned and updated on different schedules (card data changes as new sets release; usage data grows continuously), which is the real reason to keep them as two directories rather than one merged export.

---

## 👤 User · 2026-09-03 08:00

What does ./data/ do  

---

## 🤖 Claude · 2026-09-03 08:00

`./data/` is just the **local destination directory** where the sync will write files.

```bash
aws s3 sync s3://cubecobra-public/export/ ./data/ --no-sign-request
```

- `s3://cubecobra-public/export/` = source (remote S3 bucket)
- `./data/` = target (local folder on your machine)
- `.` = current working directory
- `data/` = a subdirectory called `data` inside it

So if you run this from `~/projects/mtg-analysis/`, it creates `~/projects/mtg-analysis/data/` and mirrors the entire S3 bucket structure into it:

```
data/
├── indexToOracleMap.json
├── simpleCardDict.json
├── cubes.json
├── decks/
│   └── {n}.json
├── picks/
│   └── {n}.json
└── cubeInstances/
    └── {n}.json
```

You could replace `./data/` with any path you want — `~/Downloads/cubecobra`, `/tmp/export`, etc. The AWS CLI just needs a valid writable directory to dump files into.

---

## 👤 User · 2026-09-03 11:23

So like Google drive w a get API?  

XML w keys?  

Can sync 1 file? Sync compares hashes, updates as need?  

Need --include and exclude?  

Why json? If GB's assume why not proper fmt parquet etc  

Why called S3? Why bucket?  

Heard of these Amazon buckets, better than alternatives, Amazon cheap easy use etc?  

How use r to sync everything w local JSON or parquet versions  

What is a manifest  

---

## 🤖 Claude · 2026-09-03 11:23

_(empty)_

---

## 👤 User · 2026-09-03 11:26

So like Google drive w a get API?  

XML w keys?  

Can sync 1 file? Sync compares hashes, updates as need?  

Need --include and exclude?  

Why json? If GB's assume why not proper fmt parquet etc  

Why called S3? Why bucket?  

Heard of these Amazon buckets, better than alternatives, Amazon cheap easy use etc?  

How use r to sync everything w local JSON or parquet versions  

What is a manifest  

---

## 🤖 Claude · 2026-09-03 11:26

_(empty)_

---

## 👤 User · 2026-09-03 11:26

So like Google drive w a get API?  

XML w keys?  

Can sync 1 file? Sync compares hashes, updates as need?  

Need --include and exclude?  

Why json? If GB's assume why not proper fmt parquet etc  

Why called S3? Why bucket?  

Heard of these Amazon buckets, better than alternatives, Amazon cheap easy use etc?  

How use r to sync everything w local JSON or parquet versions  

What is a manifest  

---

## 🤖 Claude · 2026-09-03 11:26

## S3 vs Google Drive

Similar idea, different model. Google Drive = folders/files with a UI + API layered on top. S3 = a **flat key-value store** — "buckets" hold "objects," each object has a "key" (string, looks like a path but isn't really hierarchical — `export/cubes.json` is just one string key, the `/` is cosmetic). No real directory structure underneath; AWS CLI/console just render the keys *as if* they were folders because of the slashes.

## XML with keys

Yes — S3's native list API (`ListObjectsV2`) returns XML by default:
```xml
<ListBucketResult>
  <Contents>
    <Key>export/cubes.json</Key>
    <Size>48213</Size>
    <LastModified>2026-01-15T...</LastModified>
    <ETag>"abc123..."</ETag>
  </Contents>
  ...
</ListBucketResult>
```
`ETag` is roughly an MD5 hash of the object (for non-multipart uploads).

## Sync one file

- Single file, not really "sync," just copy: `aws s3 cp s3://cubecobra-public/export/cubes.json ./data/cubes.json`
- **`sync` does compare and skip unchanged**: by default it compares size + last-modified timestamp (not hash) between local and remote, and only transfers if they differ. So re-running `sync` is cheap/idempotent — good for incremental pulls.

## --include/--exclude needed?

Only if you want a subset. Bare `sync` on a prefix (`export/`) pulls everything under it. To narrow:
```bash
aws s3 sync s3://cubecobra-public/export/ ./data/ --no-sign-request \
  --exclude "*" --include "picks/*"
```
Note the order matters — filters apply sequentially, so exclude-all-then-include-pattern is the standard idiom.

## Why JSON, not Parquet

- JSON is the lowest-common-denominator format any client (JS in browser, Python, R, curl+jq) can read with zero extra tooling — CubeCobra's own app is Node/JS, so JSON is native, no serialization step.
- Parquet is columnar/binary, great for analytics workloads but needs a reader library and is awkward for JS/web consumption and for nested/irregular structures (draft picks, card objects) that don't map cleanly to columns.
- Tradeoff: JSON is far less space/read efficient at scale, but this is a web app's export, not a data warehouse — optimized for "any consumer can parse it," not for analytical query performance.

## Why "S3" / why "bucket"

- **S3 = Simple Storage Service**, launched 2006, one of AWS's original three services.
- **"Bucket"** was just the container metaphor AWS picked — a bucket holds objects (files), each bucket is globally uniquely named, flat namespace, no real subdirectories (as above). It stuck as the generic industry term (Azure calls its version "Blob Storage/containers," GCP calls it "Cloud Storage buckets" — everyone converged on "bucket").

## Is S3 "better," cheap/easy

- It's the dominant/default choice mostly from **first-mover + ecosystem effects**: every AWS service integrates natively, huge tooling/library support, predictable pricing (~$0.023/GB/month standard tier + egress costs), 11-nines durability claim.
- Alternatives (GCS, Azure Blob, Cloudflare R2, Backblaze B2) are broadly comparable technically; R2/B2 are often cheaper especially on egress (R2 has *zero* egress fees, a deliberate anti-AWS pricing move). "Better" is workload-dependent — S3 wins on ecosystem/maturity, not necessarily on raw price.
- For a project like CubeCobra, S3 is just "cheap enough, everyone knows it, one-line AWS CLI command for public reads" — no exotic reason.

## R: sync + convert to local JSON/Parquet

```r
library(tidyverse)
library(jsonlite)
library(arrow)

data_dir <- "data"
dir.create(data_dir, showWarnings = FALSE)

# 1. sync via system call (still needs aws cli installed)
system2("aws", c("s3", "sync",
                  "s3://cubecobra-public/export/", data_dir,
                  "--no-sign-request"))

# 2. read + convert each JSON to Parquet
json_files <- list.files(data_dir, pattern = "\\.json$",
                          recursive = TRUE, full.names = TRUE)

json_files |>
  walk(\(f) {
    dat <- fromJSON(f, flatten = TRUE)
    out <- fs::path_ext_set(f, "parquet")
    # only works cleanly if dat is already tabular (data.frame/list of records)
    if (is.data.frame(dat)) {
      write_parquet(dat, out)
    } else {
      # nested/map-shaped JSON (e.g. indexToOracleMap) — convert to long df first
      enframe(unlist(dat)) |> write_parquet(out)
    }
  })
```
Notes:
- `sync` step still needs AWS CLI on PATH — R has no native S3 sync; `{aws.s3}` or `{paws}` packages exist if you want to avoid shelling out (`paws::s3()$list_objects_v2()` + `get_object()` in a loop, replicating sync logic yourself).
- The map-style files (`indexToOracleMap.json`, `simpleCardDict.json`) are JSON objects keyed by ID, not arrays — `fromJSON()` gives you a named list, not a data.frame, so you need `enframe()`/`imap_dfr()` to tabularize before Parquet.

## Manifest

`cards/manifest.json` — a small metadata file describing the **version/state of the dataset itself**, not card data. Typically contains things like a version number, generation timestamp, and checksums per file — so a consumer can check "has this changed since I last synced" without re-downloading/re-hashing everything, and so downstream code can assert compatibility (e.g. "I built my parser against manifest v3, bail if v4 changes the schema").

---

## 👤 User · 2026-09-03 15:23

CP will check mod date and copy iff?  

Don't und incl excl explain order etc  

Js has better data fmts it works well w other than JSON? SQL db, anything? Data.Duckdb??  

Flatten t means? FS:: is?  

S3 buckets vs (enterprise) data lake?  

GH cloud runner free acct could sync parquet etc?  

How many GB?  
https://cubecobra-public.s3.amazonaws.com/?list-type=2&prefix=export/cubes.json  

\<Key>export/cubes.json\</Key>  
\<LastModified>2026-07-20T00:34:11.000Z\</LastModified>  
\<ETag>"5bb271f1a705af8503fbf03c079a61d9"\</ETag>  
\<ChecksumAlgorithm>CRC32\</ChecksumAlgorithm>  
\<ChecksumType>FULL_OBJECT\</ChecksumType>  
\<Size>449208237\</Size>  
\<StorageClass>STANDARD\</StorageClass>  

How many GB?  
cards/metadatadict.json  
95788946  
cards/carddict.json  
225599715  

---

## 🤖 Claude · 2026-09-03 15:23

## `cp` — does it check mod date?

No. `aws s3 cp` **always copies unconditionally** — no diffing, no skip logic. `sync` is the only one that compares (size + last-modified) and skips unchanged files. `cp` = "just do it," `sync` = "reconcile a whole tree, only touch what's changed."

## --include/--exclude order, explained properly

AWS CLI processes filter flags **in the order given on the command line**, applying each as a pass over the file list:

```bash
--exclude "*" --include "picks/*"
```
1. Start: everything matches (implicit "include all")
2. `--exclude "*"` → mark everything excluded
3. `--include "picks/*"` → re-include anything matching `picks/*`

Net result: only `picks/*` syncs. If you reversed the order (`--include "picks/*" --exclude "*"`), the final exclude-all would win and wipe out the include — you'd sync nothing. **Order is evaluated left-to-right, last matching rule wins**, so exclude-then-include is the standard idiom for "everything except X" flipped into "only X."

## Better formats than JSON — yes, several

| Format | Use case |
|---|---|
| **NDJSON/JSONL** | JSON but one record per line — streamable, appendable, no need to load whole file to parse |
| **CSV/TSV** | Flat tabular, universal, but no types/nesting |
| **Parquet** | Columnar binary, compressed, fast analytical queries, has schema |
| **Avro/Protobuf** | Binary, schema-enforced, common in streaming/Kafka pipelines |
| **SQLite** | Full relational DB in a single file — good middle ground |

**DuckDB** is the relevant one for you: it queries JSON, CSV, and Parquet **directly with SQL**, no import step needed:
```sql
SELECT * FROM read_json_auto('cubes.json');
SELECT * FROM read_parquet('cubes.parquet');
```
It can also convert on the fly: `COPY (SELECT * FROM read_json_auto('x.json')) TO 'x.parquet'`. Given your R/data-engineering background, DuckDB (via `{duckdb}` R package) is probably the fastest path from "pile of JSON" to "queryable local warehouse" — faster and less fiddly than hand-rolling `jsonlite` + `arrow` conversions.

## `flatten = TRUE` in jsonlite

Nested JSON like `{"a": {"b": 1}}` becomes columns `a.b` in a data.frame instead of a list-column containing another data.frame. Makes deeply nested JSON tabular automatically — without it, nested objects stay as list-columns (harder to work with in dplyr).

## `fs::`

The `{fs}` package (tidyverse-adjacent) — cross-platform file system operations with saner syntax than base R (`fs::path_ext_set()`, `fs::dir_create()`, `fs::file_exists()` etc.), consistent behavior across Windows/Mac/Linux, returns tibble-friendly output. Basically base R's `file.path()`/`tools::file_ext()`/`dir.create()` family, redone properly.

## S3 vs "data lake"

Not competing things — **a data lake is an architecture pattern; S3 is often the storage layer it's built on**. "Data lake" = a strategy of dumping raw/semi-structured data (any format, any schema) into cheap object storage, then applying schema/structure at query time (vs. a data warehouse which enforces schema on write). AWS's own "data lake" reference architecture is literally: S3 (storage) + Glue (catalog/schema) + Athena (SQL query engine) + Lake Formation (governance). So an "enterprise data lake" is usually S3 (or GCS/ADLS) plus a bunch of cataloging/governance/query tooling layered on top — not an alternative to S3.

## GitHub Actions free runner — sync + convert to Parquet?

Feasible, with limits:
- **Free tier**: 2,000 min/month (public repos actually get unlimited free minutes), runner disk ~14GB free space on standard runners.
- Your `cards/carddict.json` alone is ~225MB, `metadatadict.json` ~96MB, plus `export/cubes.json` at ~449MB — total export dir could run into several GB. Should fit on a runner's disk fine, just watch total job disk usage if you're pulling everything.
- Workflow: install `awscli` (usually preinstalled on `ubuntu-latest`) → `aws s3 sync ... --no-sign-request` → run R/Python/DuckDB conversion step → upload Parquet as a build artifact (or commit to a repo, or push to your own S3/R2 bucket) — artifacts expire after 90 days by default unless you persist them elsewhere.
- Real constraint is usually **job timeout** (6 hrs default) and **artifact storage caps on free tier** (500MB free artifact storage for private repos), not compute.

## File sizes → GB

| File | Bytes | GB (decimal) | GiB (binary) |
|---|---|---|---|
| `export/cubes.json` | 449,208,237 | 0.449 GB | 0.418 GiB |
| `cards/metadatadict.json` | 95,788,946 | 0.096 GB | 0.089 GiB |
| `cards/carddict.json` | 225,599,715 | 0.226 GB | 0.210 GiB |

All well under 1 GB each — the "GBs" framing was likely overestimating; individually these are all sub-500MB. Full export dir (with `decks/`, `picks/`, `cubeInstances/` batched files too) could add up higher, but these three headline files alone total **~0.77 GB**.

---

## 👤 User · 2026-09-03 15:38

So can sync 1 file only?  

In parquet would be 10s mb? Me or runner could do that few times a yr?  

Runner what best strat to parquet? Duckdb or?  

Kafka is?  

Js friendly data fmts sqlite etc?  

File.path equiv from fs::?  

Still not und incl excl, if default is all then just need excl? Or if want subd just list that?  

---

## 🤖 Claude · 2026-09-03 15:38

## Sync one file only

Not with `sync` (it's designed for trees). Use `cp` for a single file:
```bash
aws s3 cp s3://cubecobra-public/export/cubes.json ./data/cubes.json --no-sign-request
```
That's the "sync 1 file" equivalent — just a direct copy, no diffing needed since it's one file.

## Parquet size estimate

Yes, likely tens of MB. Parquet wins from:
- Columnar compression (Snappy/ZSTD) — repetitive string/numeric data compresses hard
- No repeated key names per record (JSON repeats `"name":`, `"elo":` etc. for every object; Parquet stores the schema once)

Rough rule of thumb for this kind of data: **5–10x smaller** than JSON is typical, sometimes more for repetitive card metadata. So `carddict.json` at 226MB might land ~20-40MB in Parquet. Given it's a low-frequency batch job, yes — you or a scheduled runner doing this a few times a year is trivially cheap either way.

## Runner strategy: DuckDB or something else?

DuckDB is the right call here — one line per file, no intermediate R objects:
```sql
COPY (SELECT * FROM read_json_auto('data/cards/carddict.json')) 
  TO 'out/carddict.parquet' (FORMAT PARQUET);
```
Or in R via `{duckdb}`:
```r
library(duckdb)
con <- dbConnect(duckdb())
dbExecute(con, "
  COPY (SELECT * FROM read_json_auto('data/cards/carddict.json'))
  TO 'out/carddict.parquet' (FORMAT PARQUET)
")
```
Alternatives (`jsonlite::fromJSON()` + `arrow::write_parquet()`) work too, but DuckDB skips the intermediate R data.frame entirely — lower memory, handles the map-shaped JSON (keyed objects) more gracefully with `read_json_auto`'s schema inference. For a runner job (limited RAM/time), DuckDB is the leaner choice.

## Kafka

A distributed **event streaming platform** (Apache project, originated at LinkedIn). Producers publish messages to "topics," consumers read them — used for real-time pipelines (e.g., "every draft pick event streams through Kafka to multiple downstream consumers"). Avro/Protobuf pair with it because they're compact binary + schema-enforced, good for high-throughput streams. Not relevant to your batch-export use case — that's a static file dump, not a stream. Mentioned only because it's the other common place you see Avro/Protobuf.

## JS-friendly formats beyond JSON

- **SQLite** — single-file DB, `better-sqlite3` npm package makes it trivial from Node; great "structured but portable" middle ground
- **NDJSON** — still JSON, just streamable line-by-line (Node streams handle this well without loading whole file)
- **MessagePack** — binary JSON-equivalent, smaller/faster, `msgpack` npm packages exist, still easy in JS
- Parquet is *awkward* in JS specifically — no first-class native reader, you'd reach for `parquetjs` or similar, less mature than Python/R ecosystem. That's likely part of why CubeCobra (a JS app) ships JSON, not Parquet, in the first place.

## `fs::` equivalent of `file.path()`

`fs::path()`:
```r
fs::path("data", "cards", "carddict.json")
# "data/cards/carddict.json"
```
Same job as `file.path()`, but returns an `fs_path` object (prints cleaner, plays nicer with other `fs::` functions), and consistently uses `/` cross-platform (base `file.path()` also does this by default, so the practical difference is small — mainly consistency with the rest of the `fs` toolkit).

## --include/--exclude, one more pass

Default behavior with **no flags at all**: sync the entire prefix, everything included.

- **Want everything except a subset** → just exclude it, no include needed:
  ```bash
  aws s3 sync s3://.../export/ ./data/ --exclude "decks/*"
  ```
- **Want only a subset (a subdirectory)** → two options:
  - Simplest: point `sync` directly at that subdirectory as the source instead of filtering:
    ```bash
    aws s3 sync s3://.../export/picks/ ./data/picks/
    ```
    No include/exclude needed at all — this is almost always the cleaner move for "just this subfolder."
  - Only reach for `--exclude "*" --include "picks/*"` when you want a **non-contiguous** selection (e.g., `picks/*` AND `cubes.json` but nothing else) that you can't get by just pointing at a subdirectory.

So: **exclude-only when removing a chunk from an otherwise-full sync; point-at-subdirectory when you want just one folder; exclude-all-then-include only for scattered/mixed selections.**

---

## 👤 User · 2026-09-03 16:44

Way can have CP check mod date and copies iff? Or for this can use sync for 1 file?  
 
So is there a better fmt than JSON for cc to use for internal use or exports?  

Draft GH runner w user agent everything if need, to pull these 3 files convert to parquet save in repo? Or at least print out mb so I can decide where stored? Or try save smaller data to repo?  

Count rows to verify worked? In the ci?  

I guess need other map dict files too? But those mbs I assume? So don't parquet them?? Or everything parquet? Or everything duckdb or sqlite?!  

Table of what files you think I want. Basically want most card data, except not IMG illus or combo or non eng. For export/ just want cubes.json. and of course index/map files to make everything usable  

You und what carddict vs metadatadict diff is? Cardtree guesses what that is? Any other files not doc? Would only need one of name-id or id-name?  

For cross between card and cube data need use oracle id?  

Oracle id crazy long why? Create my own better id to use for my own analysis that is just 1:32k int or whatever, approx 32k cards ever printed, plus tokens art etc mb 40. Save that id in processed parquet data not oracle id? Call it what? oid? oid2?  

Later maybe interest in model/ files, plz calc me file sizes  

Prob will analyze w R I think? Or duckdb CLI or whatever really, gonna get LLM to do most of it, ideally in GH runner  

Seems silly use GH runner for this?! Either DL or process or analyze? Hobby projects I do on phone, occ web browser of work computer...  

How much does 100gb cost annually S3 bucket? How much cost per 1gb downloaded from?  

For ref, file sizes these 2 here and attached pdfs model/ and cards/ XML   

Export/indexToOracleMap.json  
1789595  

Export/simpleCardDict.json  
8670717  

export/  
├── indexToOracleMap.json    # Index → Oracle ID mapping  
├── simpleCardDict.json      # Oracle ID → Card metadata  
├── cubes.json               # All cube lists  
├── decks/  
│   └── {n}.json             # Completed draft decks (batched)  
├── picks/  
│   └── {n}.json             # Individual draft picks (batched)  
└── cubeInstances/  
    └── {n}.json             # Draft card pools (batched)  

cards/  
├── manifest.json            # Version/checksum for card data  
├── carddict.json            # Complete card database  
├── indexToOracle.json       # Index → Oracle mapping  
├── metadatadict.json        # Card metadata (ELO, picks, etc.)  
├── nameToId.json            # Card name → ID lookup  
├── oracleToId.json          # Oracle ID → card ID lookup  
├── names.json               # All card names  
├── full_names.json          # Full card names with set info  
├── imagedict.json           # Card image URLs  
├── cardimages.json          # Additional image data  
├── english.json             # English card names  
├── comboTree.json           # Combo/synergy data  
└── comboOracleToIndex.json  # Combo oracle mappings  

model/  
├── indexToOracleMap.json    # ML-specific oracle mapping  
├── encoder/                 # Shared encoder model  
│   └── model.json + weights  
├── cube_decoder/            # Cube recommendation model  
│   └── model.json + weights  
├── deck_build_decoder/      # Deck building model  
│   └── model.json + weights  
└── draft_decoder/           # Draft pick model  
    └── model.json + weights  

The Index System  
To keep file sizes manageable, all cards throughout the export are represented as numeric indexes. These indexes map to Scryfall Oracle IDs, which uniquely identify each card regardless of printing.  
indexToOracleMap.json  
A mapping from numeric index to Oracle ID. Use this to convert card indexes found elsewhere in the export to Oracle IDs.  
{  
  "0": "0000579f-7b35-4ed3-b44c-db2a538066fe",  
  "1": "00006596-1166-4a79-8443-ca9f82e6db4e",  
  "2": "0000a54c-a511-4925-92dc-01b937f9afad",  
  ...  
}  
simpleCardDict.json  
Card metadata keyed by Oracle ID. After converting an index to an Oracle ID, look it up here to get card details.  
{  
  "0000579f-7b35-4ed3-b44c-db2a538066fe": {  
    "name": "Lightning Bolt",  
    "image": "https://cards.scryfall.io/small/front/...",  
    "elo": 1205,  
    "type": "Instant",  
    "cmc": 1  
  },  
  ...  
}  
Converting Index to Card  
To resolve a card index to its full details:  
// Example: Convert index 42 to card data  
const indexToOracle = indexToOracleMap["42"];  // Get Oracle ID  
const card = simpleCardDict[indexToOracle];     // Get card details  
console.log(card.name);                         // "Lightning Bolt"  
cubes.json  
Contains all public cubes on CubeCobra. Each cube's card list is represented as an array of card indexes.  
[  
  {  
    "id": "abc123",  
    "name": "My Vintage Cube",  
    "owner": "username",  
    "owner_id": "user-uuid",  
    "image_uri": "https://...",  
    "image_artist": "Artist Name",  
    "card_count": 540,  
    "following": 42,  
    "date_last_updated": 1775683279151,  
    "cards": [0, 15, 42, 103, ...]  // Card indexes  
  },  
  ...  
]  
The cards array contains numeric indexes. Use indexToOracleMap.json to convert these to Oracle IDs.  

cards/ - Card Database Files  
The cards/ directory contains CubeCobra's complete card database. These files power card search, autocomplete, and metadata display across the site.  
Key Files  
carddict.json - Complete card database with all card details (name, oracle text, types, colors, etc.)  
metadatadict.json - Card statistics including ELO ratings, pick counts, and cube inclusion rates  
indexToOracle.json - Maps numeric indexes to Oracle IDs (same mapping as export/indexToOracleMap.json)  
nameToId.json and oracleToId.json - Lookup tables for finding cards  
comboTree.json - Card combo and synergy relationships  
Downloading  
aws s3 sync s3://cubecobra-public/cards/ ./cards/ --no-sign-request  
model/ - Machine Learning Models  
The model/ directory contains TensorFlow.js models trained on CubeCobra data. These power the site's recommendation and draft bot features.  
Available Models  
encoder/ - Shared encoder that converts a list of cards into a latent vector representation  
cube_decoder/ - Given a cube's encoding, predicts which cards fit the cube (used for add/cut recommendations)  
deck_build_decoder/ - Given a card pool, predicts which cards should go in the main deck vs sideboard  
draft_decoder/ - Given a current pool, predicts which card to pick from a pack  
Model Format  
Models are in TensorFlow.js GraphModel format. Each model directory contains a model.json manifest and binary weight files. The indexToOracleMap.json in the model directory maps the model's input/output indices to Oracle IDs.  
import { loadGraphModel, tensor } from '@tensorflow/tfjs';  

// Load the encoder  
const encoder = await loadGraphModel('file://model/encoder/model.json');  

// Create input: one-hot vector of card indices  
const input = new Array(numCards).fill(0);  
cardIndices.forEach(i => input[i] = 1);  

// Get the cube's latent representation  
const encoded = encoder.predict(tensor([input]));  
Downloading  
aws s3 sync s3://cubecobra-public/model/ ./model/ --no-sign-request  

Common Use Cases  
Cube Analytics: Use cubes.json to analyze card inclusion rates, cube sizes, and popular cards across the platform.  
Draft AI Training: The picks data provides labeled training examples with pack contents, pool context, and human decisions.  
Deck Analysis: Use decks to study deck archetypes, mana curves, and card synergies in actual drafted decks.  
Card Correlations: Analyze which cards appear together in cubes or get drafted together in decks.  
Card Database: Use the cards/ data to build your own card search, filtering, or display tools with up-to-date Oracle text and metadata.  
Custom Recommenders: Use the pre-trained ML models to build your own cube recommendation tools, or fine-tune them on specific cube styles.  
Draft Bots: Build custom draft bots using the draft_decoder model or train your own models on the picks data.  

📎 cubecobra-public.s3.amazonaws.com__list-type=2&prefix=model.pdf

📎 cubecobra-public.s3.amazonaws.com__list-type=2&prefix=cards.pdf

---

## 🤖 Claude · 2026-09-03 16:47

## CP mod-date check / sync single file

- `cp` never checks mod date — always overwrites unconditionally.
- For a single file *with* the "skip if unchanged" behavior, `sync` still works — just scope it to one file:
```bash
aws s3 sync s3://cubecobra-public/export/ ./data/ --no-sign-request \
  --exclude "*" --include "cubes.json"
```
This diffs just that one file and skips it if size/mtime match.

## Better format than JSON for CubeCobra's own use

- Their backend is almost certainly MongoDB (document store) — JSON is their native internal shape already, so it's not really a "choice," it's just serializing what they already have.
- Cheapest free win they're *not* doing: gzip the S3 objects (`Content-Encoding: gzip`). Same JSON structure, smaller transfer, zero code change for consumers using `aws s3 sync`/`curl --compressed`. Doesn't help you though — that's on them.

## Row-count verification gotcha (important for your CI plan)

- `cubes.json` is an **array** of objects → DuckDB's `read_json_auto()` explodes it into rows fine, `COUNT(*)` works normally.
- `carddict.json`, `metadatadict.json`, `indexToOracleMap.json`, `oracleToId.json` are **objects keyed by ID** (a map, not an array) → DuckDB will try to treat each *key* as a column, not a row. With tens of thousands of keys that's broken/unusable directly.
- Easiest fix: convert these in **R with jsonlite**, not DuckDB:
```r
library(jsonlite); library(tibble); library(arrow)
carddict <- fromJSON("carddict.json")
n_rows <- length(carddict)  # trivial row-count check
tbl <- enframe(carddict, name = "id", value = "data") |> unnest_wider(data)
write_parquet(tbl, "carddict.parquet")
```
- Use DuckDB only for `cubes.json` (already array-shaped); use R/jsonlite for the map-shaped files. Mixing tools per file shape is fine and less fighty than forcing DuckDB to unpack maps.

## Which files you actually want

| File | Keep? | Why |
|---|---|---|
| `export/cubes.json` | ✅ | The actual cube lists you want |
| `export/indexToOracleMap.json` | ✅ | Decodes `cubes.json`'s card indexes → Oracle ID |
| `cards/carddict.json` | ✅ | Full card details (name, text, type, colors, cmc) |
| `cards/metadatadict.json` | ✅ | ELO, pick counts, inclusion rate |
| `cards/oracleToId.json` | ✅ | Bridge: Oracle ID → carddict's internal `id` key (needed for the join, not redundant) |
| `cards/manifest.json` | ✅ | 266 bytes, free version/checksum tracking |
| `cards/nameToId.json` | ❌ skip | Only needed for name-search UX, not analytics — you're going oracle-id → id, not name → id |
| `cards/names.json`, `full_names.json` | ❌ skip | Derivable from carddict once loaded |
| `cards/english.json` | ❌ skip (your "non-eng" exclusion) | Likely foreign-print text overrides; carddict's oracle text is already English |
| `cards/imagedict.json`, `illustrationIdToScryfallIds.json`, `illustrationTagDict.json`, `illustrationTagNames.json`, `cardimages.json` | ❌ skip | Images/art (your exclusion) |
| `cards/comboTree.json`, `comboOracleToIndex.json` | ❌ skip | Combos (your exclusion) |
| `cards/oracleTagDict.json`, `oracleTagNames.json` | ❌ skip (optional) | User-applied deckbuilding tags (e.g. "removal") — not combo/image, but not core to your ask either. Cheap to add later if curious |
| `cards/cubeEmbeddings.json` | ❌ skip | 2 bytes — effectively empty/unpopulated right now |
| `cards/indexToScryfallId.json` | ❌ skip (optional) | Third ID scheme (index→raw Scryfall print ID) — redundant if you're using oracle-id as your join key |

**`carddict` vs `metadatadict`**: carddict = intrinsic card identity (Scryfall-sourced: name, text, mana cost, type — "what the card *is*"). metadatadict = CubeCobra-derived usage stats (ELO, pick counts, inclusion rate — "how the *platform* uses it"). Different lifecycles: carddict updates when Scryfall/sets change; metadatadict updates continuously as people draft/cube.

**comboTree.json** — best guess: a graph/tree keyed by card (oracle id or index) → list of cards it combos with, powering a "suggested combo pieces" feature. Undocumented, so treat as a guess.

**Undocumented files spotted in your XML dumps**: `cubeEmbeddings.json` (2 bytes, dead/unpopulated), `english.json`, `full_names.json`, `names.json`, `oracleTagDict.json`/`oracleTagNames.json` (user-applied tags, not combos), `indexToScryfallId.json` (third index scheme). None of these are in the written docs.

**One of nameToId/oracleToId?** They're not redundant *with each other* (different lookup directions: name→id vs oracle→id), but you likely need **neither in raw form** if carddict.json's records already embed both `name` and `oracle_id` fields per entry — then you can derive both mappings yourself in one pass. The one exception is `oracleToId.json` as the **join bridge** (export side speaks oracle-id, cards side is keyed by `id`) — keep that one regardless.

## Cross-referencing cube ↔ card data

Yes, oracle ID is the pivot:
```
cubes.json card index
  → export/indexToOracleMap.json → oracle_id
  → cards/oracleToId.json → id
  → cards/carddict.json[id] / metadatadict.json[id] → full record
```

## Oracle ID length / your own compact ID

- Oracle IDs are UUIDs (Scryfall's scheme) — 128-bit random values, standard practice for a public API that needs global uniqueness with zero coordination. Not "crazy" by industry norms, just overkill for your closed ~32k-card universe.
- Making your own surrogate key is reasonable. Use `int32` (32k+~40 tokens is borderline for signed int16's 32,767 ceiling — don't risk it).
- **Naming**: avoid `oid`/`oid2` — too close to "oracle id," you'll confuse future-you. Suggest `card_key` or `cid` — distinct from CubeCobra's existing `id`, `oracle_id`, and `index` terms already in play.
- Build it once: `SELECT oracle_id, ROW_NUMBER() OVER (ORDER BY oracle_id) AS card_key FROM carddict` — store this crosswalk table (~32k rows × 2 cols, trivial size) alongside your processed Parquet.

## model/ file sizes

| Component | Size |
|---|---|
| `encoder/` | 76.93 MB |
| `cube_decoder/` | 77.08 MB |
| `deck_build_decoder/` | 77.08 MB |
| `draft_decoder/` | 77.08 MB |
| `model/indexToOracleMap.json` | 1.81 MB |
| **Total `model/`** | **~310 MB** |

## GH Actions runner — is it silly here?

Split the job:
- **DL + shrink (JSON → Parquet) = good GH Actions fit.** It's exactly the kind of one-shot batch chore CI is built for — pulls ~780MB raw JSON, produces maybe 80–150MB Parquet (rough estimate, compression varies), then either commits the Parquet (if any single file lands under GitHub's 100MB blob limit) or attaches it as a **Release asset** (2GB/file limit, permanent, no LFS needed) — cleaner than Actions artifacts, which expire.
- **Actual analysis = bad GH Actions fit.** No persistent environment, no interactive querying, awkward from a phone. Once the small Parquet exists as a release asset, you query it locally in R/DuckDB whenever you're at a real computer — that part shouldn't live in CI at all.

So: not silly for the "shrink the data once or twice a year" chore — would be silly to try to do exploratory analysis *inside* CI.

## S3 cost (approximate — check AWS pricing calculator for current rates)

- **Storage**: ~$0.023/GB/month (Standard tier) → 100GB ≈ **$27.60/year**
- **Egress (download)**: first 100GB/month is free (always-on AWS free tier, not just first year); beyond that, ~$0.09/GB
- Since you're pulling maybe 1–2GB a few times a year, you'd likely stay entirely inside the free egress tier — **$0 download cost** in practice, only storage cost applies if you're the one hosting.

Filed that pipeline plan in your CubeCobra notes for next time.

---

## 👤 User · 2026-09-03 17:03

MongoDB only JSON?  

Duckdb can't do maps?  

Easier ci use non r approach for deal w maps to parquet?  

So carddict from scryfall, metadatadict cc?  

Zero coord means?  

I like oid2... Use that not any other I'd in processed data?  

I'll grab oracle tag data if small plz  

indexToOracle.json - Maps numeric indexes to Oracle IDs (same mapping as export/indexToOracleMap.json)  
So only need DL one index to Oracle map?  

Keep in back kind might need another names file for om1 or weird card names resolving  

Write ci code GH for me plz  

For some reason this got cut, there is a cardtree, ideas?  

ListBucketResult xmlns="http://s3.amazonaws.com/doc/2006-03-01/">  
\<Name>cubecobra-public\</Name>  
\<Prefix>cards\</Prefix>  
\<KeyCount>22\</KeyCount>  
\<MaxKeys>1000\</MaxKeys>  
\<IsTruncated>false\</IsTruncated>  
\<Contents>  
\<Key>cards/carddict.json\</Key>  
\<LastModified>2026-05-20T19:58:15.000Z\</LastModified>  
\<ETag>"f09dcd02de5c387670a33f8624462313-27"\</ETag>  
\<ChecksumAlgorithm>CRC64NVME\</ChecksumAlgorithm>  
\<ChecksumType>FULL_OBJECT\</ChecksumType>  
\<Size>225599715\</Size>  
\<StorageClass>STANDARD\</StorageClass>  
\</Contents>  
\<Contents>  
\<Key>cards/cardimages.json\</Key>  
\<LastModified>2026-05-20T19:58:15.000Z\</LastModified>  
\<ETag>"2aa1af17e678197eec2ceca66b145d11"\</ETag>  
\<ChecksumAlgorithm>CRC32\</ChecksumAlgorithm>  
\<ChecksumType>FULL_OBJECT\</ChecksumType>  
\<Size>4179784\</Size>  
\<StorageClass>STANDARD\</StorageClass>  
\</Contents>  
\<Contents>  
\<Key>cards/cardtree.json\</Key>  
\<LastModified>2026-05-20T19:58:15.000Z\</LastModified>  
\<ETag>"5a0fbd7d600f338c43b17322be585251"\</ETag>  
\<ChecksumAlgorithm>CRC32\</ChecksumAlgorithm>  
\<ChecksumType>FULL_OBJECT\</ChecksumType>  
\<Size>2434013\</Size>  
\<StorageClass>STANDARD\</StorageClass>  
\</Contents>  
\<Contents>  
\<Key>cards/comboDict.json\</Key>  
\<LastModified>2026-01-21T03:01:19.000Z\</LastModified>  
\<ETag>"0f6f70266f627af94e9bc5f8a229f81a"\</ETag>  
\<ChecksumAlgorithm>CRC64NVME\</ChecksumAlgorithm>  
\<ChecksumType>FULL_OBJECT\</ChecksumType>  
\<Size>392082066\</Size>  
\<StorageClass>STANDARD\</StorageClass>  
\</Contents>  
\<Contents>  
\<Key>cards/comboOracleToIndex.json\</Key>  
\<LastModified>2026-05-20T19:58:15.000Z\</LastModified>  
\<ETag>"22e32759d3e765634b63fc04660c3aca"\</ETag>  
\<ChecksumAlgorithm>CRC32\</ChecksumAlgorithm>  
\<ChecksumType>FULL_OBJECT\</ChecksumType>  
\<Size>1675167\</Size>  
\<StorageClass>STANDARD\</StorageClass>  
\</Contents>  
\<Contents>  
\<Key>cards/comboTree.json\</Key>  
\<LastModified>2026-05-20T19:58:15.000Z\</LastModified>  
\<ETag>"17b3e60ef914de1ff1a5bee319e84f6b"\</ETag>  
\<ChecksumAlgorithm>CRC32\</ChecksumAlgorithm>  
\<ChecksumType>FULL_OBJECT\</ChecksumType>  
\<Size>3436096\</Size>  
\<StorageClass>STANDARD\</StorageClass>  
\</Contents>  

---

## 🤖 Claude · 2026-09-03 17:06

## Quick answers

**MongoDB only JSON?** No — MongoDB's native storage is BSON (binary JSON: same shape, but binary, with more types like dates/binary blobs, and indexable). Plain-text JSON in the S3 export is a deliberate *export* choice for portability, not a DB constraint.

**DuckDB can't do maps?** Not "can't" — it has `json_keys()`/`unnest()` to handle them, but it's fiddly. Doesn't auto-explode object-keyed JSON into rows the way it does arrays. Friction, not a hard wall.

**Easier non-R approach for maps → Parquet:** Python + pandas + pyarrow. `pd.DataFrame.from_dict(d, orient="index")` handles map-shaped JSON in one line — simpler than R for this and comes preinstalled on GitHub's Ubuntu runners. I used this in the CI script below.

**carddict = Scryfall, metadatadict = CubeCobra?** Yes, confirmed.

**"Zero coordination" meaning:** UUIDs are generated locally by whoever creates the record, using enough random bits that collisions are astronomically unlikely — no central authority has to hand out "the next ID" (unlike an auto-increment column, which needs one source of truth). Different Scryfall ingestion jobs can mint IDs independently without checking in with each other.

**`oid2`** — noted, using that name going forward in your processed data.

**Oracle tag data** — both are small, added to the download list: `oracleTagDict.json` (2.77 MB) + `oracleTagNames.json` (0.10 MB).

**Only need one indexToOracle map?** The docs now explicitly say `cards/indexToOracle.json` is *"same mapping as export/indexToOracleMap.json"* — so my earlier "probably separate schemes" was an unconfirmed guess, and the docs contradict it. Since they're only ~1.8MB and ~1.5MB, I added a CI step that downloads both once and diffs them — cheap insurance that "same mapping" holds in practice, not just in the docs. If they match, you can drop one from future runs.

**Weird name resolution (nameToId.json)** — fair, keeping it in reserve rather than downloading now.

**`cardtree.json`** — undocumented, but given it sits alongside `comboTree.json`/`comboOracleToIndex.json`, my best guess is a **name-based prefix tree (trie) powering the site's card-name autocomplete/search-as-you-type** — unrelated to combos. Genuine guess, not confirmed.

**`comboDict.json` (392MB!)** — this is almost certainly the actual combo *database* (full combo definitions: card lists, prerequisites, results), with `comboTree.json`/`comboOracleToIndex.json` being lighter index structures into it. Falls under your "no combo" exclusion — skip regardless of size.

Now the CI code:

<details><summary>🔧 bash_tool: Set up directories for workflow + script</summary>

```bash
mkdir -p /home/claude/.github/workflows /home/claude/scripts
```

</details>

<details><summary>📋 bash_tool · 1 item(s)</summary>

```
{"returncode":0,"stdout":"","stderr":""}
```

</details>

<details><summary>📝 create_file: /home/claude/.github/workflows/cubecobra-sync.yml (62 lines)</summary>

```yml
name: CubeCobra export -> Parquet

on:
  workflow_dispatch: {}
  # Uncomment when you're happy with the manual runs:
  # schedule:
  #   - cron: "0 6 1 */3 *"   # 06:00 UTC, 1st of every 3rd month

jobs:
  sync-and-convert:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-python@v5
        with:
          python-version: "3.12"

      - name: Install python deps
        run: pip install pandas pyarrow

      - name: Download raw JSON (public bucket, no AWS CLI needed)
        run: |
          set -e
          mkdir -p raw
          BASE="https://cubecobra-public.s3.amazonaws.com"

          curl -fsSL -o raw/cubes.json                "$BASE/export/cubes.json"
          curl -fsSL -o raw/export_indexToOracle.json  "$BASE/export/indexToOracleMap.json"
          curl -fsSL -o raw/cards_indexToOracle.json   "$BASE/cards/indexToOracle.json"
          curl -fsSL -o raw/carddict.json              "$BASE/cards/carddict.json"
          curl -fsSL -o raw/metadatadict.json          "$BASE/cards/metadatadict.json"
          curl -fsSL -o raw/oracleToId.json            "$BASE/cards/oracleToId.json"
          curl -fsSL -o raw/manifest.json              "$BASE/cards/manifest.json"
          curl -fsSL -o raw/oracleTagDict.json         "$BASE/cards/oracleTagDict.json"
          curl -fsSL -o raw/oracleTagNames.json        "$BASE/cards/oracleTagNames.json"

          echo "---- raw file sizes ----"
          ls -lh raw/

      - name: Sanity-check the two indexToOracle maps are actually identical
        run: |
          if diff -q raw/export_indexToOracle.json raw/cards_indexToOracle.json > /dev/null; then
            echo "MATCH: export/indexToOracleMap.json == cards/indexToOracle.json"
          else
            echo "MISMATCH: the two maps differ - keep downloading both!"
          fi

      - name: Convert JSON -> Parquet
        run: python scripts/convert_to_parquet.py

      - name: Report output sizes
        run: |
          echo "---- processed (parquet) file sizes ----"
          ls -lh processed/

      - uses: actions/upload-artifact@v4
        with:
          name: cubecobra-parquet
          path: processed/
          retention-days: 90

```

</details>

<details><summary>📋 create_file · 1 item(s)</summary>

```
File created successfully: /home/claude/.github/workflows/cubecobra-sync.yml
```

</details>

<details><summary>📝 create_file: /home/claude/scripts/convert_to_parquet.py (78 lines)</summary>

```py
"""
Convert CubeCobra's public JSON export to Parquet.

Two JSON shapes show up in this dataset:
  - array-of-objects   (cubes.json)                -> straight to DataFrame
  - object keyed by id (carddict, metadatadict,
    indexToOracleMap, oracleToId, oracleTagDict...) -> needs reshaping,
    since a plain DataFrame() call on a dict treats keys as columns.
"""

import json
import os

import pandas as pd

RAW = "raw"
OUT = "processed"
os.makedirs(OUT, exist_ok=True)

def load_json(name):
    with open(os.path.join(RAW, name)) as f:
        return json.load(f)

def map_to_df(data, key_name="key"):
    """Turn a {key: value} JSON object into a tidy DataFrame.

    Handles three shapes of `value`:
      - dict  (e.g. carddict: {oracle_id: {name: ..., cmc: ...}})
      - list  (e.g. oracleTagDict: {oracle_id: [tag1, tag2]})
      - scalar (e.g. indexToOracleMap: {"0": "uuid-string"})
    """
    if not data:
        return pd.DataFrame({key_name: []})

    sample = next(iter(data.values()))

    if isinstance(sample, dict):
        df = pd.DataFrame.from_dict(data, orient="index")
        df.index.name = key_name
        return df.reset_index()

    if isinstance(sample, list):
        return pd.DataFrame({key_name: list(data.keys()), "value": list(data.values())})

    # scalar values (strings, numbers)
    return pd.DataFrame({key_name: list(data.keys()), "value": list(data.values())})

def convert(name, out_name, key_name="key", is_array=False):
    data = load_json(name)

    if is_array:
        df = pd.DataFrame(data)
        n_source = len(data)
    else:
        df = map_to_df(data, key_name=key_name)
        n_source = len(data)

    out_path = os.path.join(OUT, out_name)
    df.to_parquet(out_path, index=False)

    n_rows = len(df)
    status = "OK" if n_rows == n_source else "MISMATCH"
    print(f"{name:30s} -> {out_name:25s} source_keys={n_source:>7d} "
          f"parquet_rows={n_rows:>7d} [{status}]")

if __name__ == "__main__":
    convert("cubes.json", "cubes.parquet", is_array=True)
    convert("export_indexToOracle.json", "export_index_to_oracle.parquet", key_name="index")
    convert("carddict.json", "carddict.parquet", key_name="id")
    convert("metadatadict.json", "metadatadict.parquet", key_name="id")
    convert("oracleToId.json", "oracle_to_id.parquet", key_name="oracle_id")
    convert("oracleTagDict.json", "oracle_tag_dict.parquet", key_name="oracle_id")
    convert("oracleTagNames.json", "oracle_tag_names.parquet", key_name="tag_id")

```

</details>

<details><summary>📋 create_file · 1 item(s)</summary>

```
File created successfully: /home/claude/scripts/convert_to_parquet.py
```

</details>

<details><summary>🔧 bash_tool: Smoke-test the conversion script against small synthetic files matching the real shapes</summary>

```bash
cd /home/claude && pip install pandas pyarrow --break-system-packages -q && mkdir -p raw processed && python3 -c "
import json
json.dump([{'id':'a','name':'Cube1','cards':[0,1,2]},{'id':'b','name':'Cube2','cards':[3]}], open('raw/cubes.json','w'))
json.dump({'0':'uuid-0','1':'uuid-1'}, open('raw/export_indexToOracle.json','w'))
json.dump({'uuid-0':{'name':'Lightning Bolt','cmc':1},'uuid-1':{'name':'Counterspell','cmc':2}}, open('raw/carddict.json','w'))
json.dump({'id1':{'elo':1200}}, open('raw/metadatadict.json','w'))
json.dump({'uuid-0':'id1'}, open('raw/oracleToId.json','w'))
json.dump({'uuid-0':['removal','burn']}, open('raw/oracleTagDict.json','w'))
json.dump({'tag1':'removal'}, open('raw/oracleTagNames.json','w'))
"
python3 scripts/convert_to_parquet.py
```

</details>

<details><summary>📋 bash_tool · 1 item(s)</summary>

```
{"returncode":0,"stdout":"cubes.json                     -> cubes.parquet             source_keys=      2 parquet_rows=      2 [OK]\nexport_indexToOracle.json      -> export_index_to_oracle.parquet source_keys=      2 parquet_rows=      2 [OK]\ncarddict.json                  -> carddict.parquet          source_keys=      2 parquet_rows=      2 [OK]\nmetadatadict.json              -> metadatadict.parquet      source_keys=      1 parquet_rows=      1 [OK]\noracleToId.json                -> oracle_to_id.parquet      source_keys=      1 parquet_rows=      1 [OK]\noracleTagDict.json             -> oracle_tag_dict.parquet   source_keys=      1 parquet_rows=      1 [OK]\noracleTagNames.json            -> oracle_tag_names.parquet  source_keys=      1 parquet_rows=      1 [OK]\n","stderr":""}
```

</details>

Script's verified working on synthetic data matching the real shapes — all row counts match, all Parquet files wrote clean.

<details><summary>🔧 present_files</summary>

```json
{
 "filepaths": [
  "/home/claude/.github/workflows/cubecobra-sync.yml",
  "/home/claude/scripts/convert_to_parquet.py"
 ]
}
```

</details>

<details><summary>📋 present_files · 3 item(s)</summary>

local_resource: cubecobra-sync

local_resource: convert to parquet

```
Files copied:
Copied /home/claude/.github/workflows/cubecobra-sync.yml to /mnt/user-data/outputs/cubecobra-sync.yml
Copied /home/claude/scripts/convert_to_parquet.py to /mnt/user-data/outputs/convert_to_parquet.py
```

</details>

Drop these in your repo at `.github/workflows/cubecobra-sync.yml` and `scripts/convert_to_parquet.py`, then trigger it manually from the Actions tab (workflow_dispatch). It'll:

1. Curl the 9 raw JSON files (no AWS CLI needed — plain HTTPS on a public bucket)
2. Diff the two `indexToOracle` maps and tell you if they actually match
3. Convert everything to Parquet, printing source-key-count vs. output-row-count per file so you can eyeball that nothing got silently dropped
4. Print final Parquet sizes
5. Upload the whole `processed/` folder as a downloadable artifact — check the sizes there before deciding what (if anything) to commit into the repo proper

---

## 👤 User · 2026-09-03 17:11

Size cardtree?  

So parquet not duckdb or sqlite or other opts?  

---

## 🤖 Claude · 2026-09-03 17:11

**cardtree.json**: 2,434,013 bytes ≈ **2.43 MB**

## Why Parquet, not DuckDB/SQLite as the output

- **Parquet** = a file format (like CSV/JSON) — portable, no engine required to read it. R (`arrow`), Python (`pandas`/`duckdb`), and DuckDB CLI can all open a `.parquet` file directly, no import step.
- **DuckDB's native format** (`.duckdb` file) = a full embedded database file, not just a table dump — versioned to DuckDB's own storage engine, less portable, and overkill for "here's a static table."
- **SQLite** = also a real embedded DB file, row-oriented — fine for transactional lookups, worse for analytical scans (which is most of what you'll do: filter/aggregate across all cards or cubes).

Parquet is the right pick specifically because it's a **storage format**, not a database — you keep the freedom to load it into DuckDB, R, or pandas later without committing to one tool. If you eventually want a single queryable file combining everything (joins pre-baked in), you could have the CI job also build a `cubecobra.duckdb` file that ATTACHes all the Parquet files as views — but that's an added convenience layer on top, not a replacement. Worth doing later if you get tired of re-joining every session; not worth the extra complexity for the first pass.

---

## 👤 User · 2026-09-04 18:10

So if wanted SQL syntax and save sql views easy grab x y z, then maybe .duckdb? Or ran into issues wanted to assert check pk FK? Or data much bigger and often wanted to grab simple metadata like col mean count etc? Or parq does that too?  

Feasible and how best do the following. In r? Can also tell me py or other solution if better. Assuming have parq data  

For each pair of cubes on cc, find cards in both as unique list, then compute weighted jaccard, wgt = 1 + 5 * exp(-0.3 * pct.cubes)), where pct.cubes is pct of cc cubes that have the card x at 1+ copies, already in metadatadict I'm sure  

Prob save this correlation table somehow, parq or?  

Also,  

For each cube:  
Num cards, n unique cards,  
Pct of cube pauper legal, pct peasant leg  
Pct w commander cards mention comm or background partner etc  
10/25/50/75/90 pctile for: pct.cubes, year first printed  
Also same pctiles but now over oth cubes: wgted jaccard!  

For each user w 1+ cube:  
Num cubes, num cubes w 0f,  
Histogram data of num cubes by num followers eg  
7f 1  
3f 1  
0f 3  
Pctiles across cubes of: size, num followers, median pct.cubes per cube  

Trying to find weird patterns, ppl spamming or using cc for other things, to cut from future analysis  

Eg maybe only going to use cubes w 1+ followers  

var names maybe pop= pct.cubes  

Propose other var names  

Parquet propose partitioning or doesn't matter?  

Excl if cube n not 150-1000 mb, before or after other excl? Build excl flow chart like clinical trial? Table form tho no visual  

Also parquet 2d array with mostly blank cells bc allow up to list 1000, still wins over Rds list obj no blanks?  

---

## 🤖 Claude · 2026-09-04 18:14

## DuckDB vs Parquet — when you actually want `.duckdb`

- **SQL syntax**: you get this with Parquet alone — `duckdb yourfile.duckdb` or the CLI can `SELECT * FROM 'processed/cubes.parquet'` directly, no import needed. Parquet + DuckDB-as-query-engine already gives you SQL.
- **Saved/reusable views**: this *does* need an actual database file. A view is a saved query definition — Parquet is just data, it can't store one. If you want `SELECT * FROM my_view` to work next session without retyping the join, create a `.duckdb` file once and define views over the Parquet files as their source:
  ```sql
  ATTACH 'cubecobra.duckdb';
  CREATE VIEW cubes AS SELECT * FROM read_parquet('processed/cubes.parquet');
  CREATE VIEW cube_summary AS SELECT * FROM read_parquet('processed/cube_summary.parquet');
  ```
  Views stay lazy (query Parquet fresh each time) — you're not duplicating data, just saving the SQL.
- **PK/FK constraint checking**: needs real tables, not views. `CREATE TABLE cards (id VARCHAR PRIMARY KEY, ...)` then `INSERT INTO ... SELECT * FROM read_parquet(...)` — DuckDB will enforce PK/UNIQUE/NOT NULL/CHECK at insert time. Querying Parquet directly (via views) enforces nothing, since DuckDB doesn't "own" that data.
- **Cheap column stats (mean/count) at bigger scale**: Parquet already wins here on its own — its file footer stores per-column min/max/null-count/row-count, so DuckDB (and other Parquet-aware engines) can answer `COUNT(*)` or sometimes `MIN`/`MAX` from metadata alone, without scanning data. You don't need `.duckdb` for this.

**Verdict**: keep Parquet as the source of truth; build one `cubecobra.duckdb` alongside it with views (cheap, just SQL text) for convenience, and promote specific tables to real `CREATE TABLE` (with constraints) only where you actually want enforcement — e.g. your cube/card ID tables, not the big similarity output.

## The analysis — R script

Built the full pipeline: weighted-Jaccard pairwise similarity (Task A), cube-level summary (Task B), and user-level summary (Task C), using a sparse-matrix trick so the pairwise step is one matrix multiply instead of a double loop over cube pairs.

**Key math**: store `Y[cube, card] = sqrt(weight)` where present, 0 otherwise. Then `tcrossprod(Y)` gives `sum(weight)` over each pair's *shared* cards in one shot — union weight is just `S_i + S_j − intersection`, where `S_i` is a simple weighted row-sum. Python's `scipy.sparse` would do the identical thing — no real advantage switching languages here, so I kept it in R.

**Scale warning, read before running**: if you have tens of thousands of cubes, the full pairwise table can be huge (staples mean most cube pairs share *something*, so sparsity from "0 shared cards" won't save you as much as you'd hope). The script filters to `wjac > 0.10` before writing — tune that threshold, or apply your exclusion filters *first* to shrink the cube count going in.

<details><summary>📝 create_file: /home/claude/scripts/cube_similarity_and_summaries.R (148 lines)</summary>

```r
# ============================================================
# CubeCobra cube-similarity & cube/user summary pipeline
#
# ASSUMES the following columns after loading the Parquet files -
# run glimpse() on each and rename below if your actual schema differs:
#
#   cubes:          id, owner_id, following, cards (list<int> card indexes)
#   carddict:       id, name, type_line, oracle_text, legalities_pauper
#                   ("legal"/"not_legal"), released_at (date-ish string)
#   metadatadict:   id, cube_pct   (renamed to `pop` below - the
#                   % of CubeCobra cubes containing the card)
#   oracle_to_id:   oracle_id, id
#   index map:      index, oracle_id  (from export_index_to_oracle.parquet)
#
# Naming: `pop` = pct.cubes (Colin's chosen shorthand). `rarity_wgt` is the
# 1 + 5*exp(-0.3*pop) weight - rare cards get up to weight 6, ubiquitous
# staples decay toward weight 1.
# ============================================================

library(tidyverse)
library(arrow)
library(Matrix)

# ---- 1. load ----
cubes         <- read_parquet("processed/cubes.parquet")
carddict      <- read_parquet("processed/carddict.parquet")
metadatadict  <- read_parquet("processed/metadatadict.parquet")
oracle_to_id  <- read_parquet("processed/oracle_to_id.parquet")
idx_to_oracle <- read_parquet("processed/export_index_to_oracle.parquet")

# ---- 2. single card lookup table, keyed by the card index used in cubes$cards ----
card_lookup <- idx_to_oracle |>
  rename(oracle_id = value) |>                     # adjust if your map_to_df used a different col name
  mutate(index = as.integer(index)) |>
  left_join(oracle_to_id, by = "oracle_id") |>      # -> id
  left_join(carddict,     by = "id") |>
  left_join(metadatadict |> rename(pop = cube_pct), by = "id") |>
  mutate(
    pop        = replace_na(pop, 0),
    rarity_wgt = 1 + 5 * exp(-0.3 * pop),
    year       = as.integer(str_sub(released_at, 1, 4)),
    is_cmdr    = str_detect(
                   coalesce(oracle_text, ""),
                   regex("partner|background|can be your commander", ignore_case = TRUE)
                 ),
    is_pauper  = legalities_pauper == "legal"
    # NOTE: "peasant" isn't a Scryfall-tracked legality - it's a community
    # format defined at the deck level (commons + capped uncommons), not
    # a per-card flag. Best per-card proxy is rarity %in% c("common","uncommon");
    # true peasant-legality needs a deck-level rule, not a card-level one.
  )

# ---- 3. long cube-card table ----
cube_cards <- cubes |>
  select(cube_id = id, owner_id, following, cards) |>
  unnest_longer(cards, values_to = "index") |>
  left_join(card_lookup, by = "index")

# ---- 4. cube-level summary (num cards, legality mix, rarity/year percentiles) ----
cube_summary <- cube_cards |>
  group_by(cube_id, owner_id, following) |>
  summarise(
    n_cards        = n(),
    n_unique_cards = n_distinct(index),
    pct_pauper     = mean(is_pauper, na.rm = TRUE),
    pct_cmdr       = mean(is_cmdr,   na.rm = TRUE),
    pop_p10 = quantile(pop,  .10, na.rm = TRUE), pop_p25 = quantile(pop,  .25, na.rm = TRUE),
    pop_p50 = quantile(pop,  .50, na.rm = TRUE), pop_p75 = quantile(pop,  .75, na.rm = TRUE),
    pop_p90 = quantile(pop,  .90, na.rm = TRUE),
    yr_p10  = quantile(year, .10, na.rm = TRUE), yr_p25  = quantile(year, .25, na.rm = TRUE),
    yr_p50  = quantile(year, .50, na.rm = TRUE), yr_p75  = quantile(year, .75, na.rm = TRUE),
    yr_p90  = quantile(year, .90, na.rm = TRUE),
    .groups = "drop"
  )

# ---- 5. pairwise weighted Jaccard, via sparse matrix crossproduct ----
cube_ids  <- unique(cube_cards$cube_id)
card_idxs <- unique(cube_cards$index)

i <- match(cube_cards$cube_id, cube_ids)
j <- match(cube_cards$index,   card_idxs)

X <- sparseMatrix(i = i, j = j, x = 1, dims = c(length(cube_ids), length(card_idxs)))

w <- card_lookup$rarity_wgt[match(card_idxs, card_lookup$index)]
w[is.na(w)] <- 1                              # fallback for cards missing metadata

Y <- X %*% Diagonal(x = sqrt(w))              # column-scale by sqrt(weight)
S <- as.numeric(X %*% w)                      # per-cube total weighted "mass"

Inter <- tcrossprod(Y)                        # cubes x cubes sparse: sum(w) over shared cards

pair_sim <- summary(Inter) |>
  as_tibble() |>
  filter(i < j) |>                            # upper triangle only, drop self-pairs
  transmute(
    cube_i    = cube_ids[i],
    cube_j    = cube_ids[j],
    inter_wgt = x,
    union_wgt = S[i] + S[j] - x,
    wjac      = inter_wgt / union_wgt
  )

# GUARDRAIL: this table can be huge - most cube pairs share *some* staple,
# so "0 shared cards" sparsity won't shrink it as much as you'd hope.
# Tune this threshold, or apply exclusion filters to `cubes` BEFORE step 3
# to shrink cube count going in.
pair_sim_filtered <- pair_sim |> filter(wjac > 0.10)

write_parquet(pair_sim_filtered, "processed/cube_pair_similarity.parquet")

# ---- 6. fold each cube's similarity-to-others percentiles back into cube_summary ----
sim_long <- bind_rows(
  pair_sim |> select(cube_id = cube_i, wjac),
  pair_sim |> select(cube_id = cube_j, wjac)
)

sim_percentiles <- sim_long |>
  group_by(cube_id) |>
  summarise(
    sim_p10 = quantile(wjac, .10), sim_p25 = quantile(wjac, .25),
    sim_p50 = quantile(wjac, .50), sim_p75 = quantile(wjac, .75),
    sim_p90 = quantile(wjac, .90),
    .groups = "drop"
  )

cube_summary <- cube_summary |> left_join(sim_percentiles, by = "cube_id")
write_parquet(cube_summary, "processed/cube_summary.parquet")

# ---- 7. per-user summary ----
followers_hist <- cube_summary |>
  count(owner_id, following, name = "n_cubes_at_that_follower_count")

write_parquet(followers_hist, "processed/user_followers_histogram.parquet")

user_summary <- cube_summary |>
  group_by(owner_id) |>
  summarise(
    n_cubes    = n(),
    n_cubes_0f = sum(following == 0),
    size_p10 = quantile(n_cards,  .10), size_p50 = quantile(n_cards,  .50), size_p90 = quantile(n_cards,  .90),
    foll_p10 = quantile(following, .10), foll_p50 = quantile(following, .50), foll_p90 = quantile(following, .90),
    pop_med_p10 = quantile(pop_p50, .10), pop_med_p50 = quantile(pop_p50, .50), pop_med_p90 = quantile(pop_p50, .90),
    .groups = "drop"
  )

write_parquet(user_summary, "processed/user_summary.parquet")

```

</details>

<details><summary>📋 create_file · 1 item(s)</summary>

```
File created successfully: /home/claude/scripts/cube_similarity_and_summaries.R
```

</details>

<details><summary>🔧 present_files</summary>

```json
{
 "filepaths": [
  "/home/claude/scripts/cube_similarity_and_summaries.R"
 ]
}
```

</details>

<details><summary>📋 present_files · 2 item(s)</summary>

local_resource: cube similarity and summaries

```
Files copied:
Copied /home/claude/scripts/cube_similarity_and_summaries.R to /mnt/user-data/outputs/cube_similarity_and_summaries.R
```

</details>

## Proposed variable names

| Your term | Suggested name | Why |
|---|---|---|
| pct.cubes | `pop` (yours) | good — reads as "popularity" |
| the exp weight | `rarity_wgt` | clearer than `wgt` alone — signals it's rarity-driven |
| the similarity score | `wjac` | short, unambiguous |
| commander-mention pct | `pct_cmdr` | `cmdr` is the standard MTG-community shorthand |
| peasant proxy | `pct_common_uncommon` | flags explicitly that it's a proxy, not true peasant legality |
| zero-follower cube count | `n_cubes_0f` | matches your own "0f" shorthand |
| your custom card id | `oid2` (yours) | — |

## Exclusion order — attrition table, not flowchart

Structural/validity filters first (is this cube data even sane), *then* relevance filters (is it a real curated cube), with the similarity-based outlier filter necessarily last since it depends on Task A's output already existing:

| Step | Filter | Rationale |
|---|---|---|
| 0 | Start | all cubes in `cubes.json` |
| 1 | `n_cards` between 150–1000 | drop malformed/test/non-cube data |
| 2 | `following >= 1` | drop likely spam/private/throwaway lists |
| 3 | `sim_p90` not ~0 | drop cubes with near-zero similarity to *anything* — likely non-cube use of the tool |

Report cube count remaining after each row — that's your attrition table, same idea as a CONSORT diagram, just tabular. Steps 1–2 can run in either order (independent filters); step 3 must run last since it needs `cube_summary` already built.

## Parquet "2D array with blank cells"

Don't build that — and you already haven't. `cubes.json`'s `cards` field is a genuine variable-length JSON array, and the conversion script (`pd.DataFrame(data)`) preserves it as a native list column, which pyarrow writes to Parquet as `list<int64>` — no padding, no fixed 1000-wide schema, no blank cells. Parquet has first-class support for ragged/nested list types, same concept as an R list-column, just compressed. If you *had* padded to 1000 columns, Parquet's run-length/dictionary encoding would compress the blanks away almost for free either way — but the real fix is what you're already doing: keep it as a list column, never pad.
