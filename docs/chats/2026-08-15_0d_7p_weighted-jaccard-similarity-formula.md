---
title: "Weighted Jaccard similarity formula"
project: null
pinned: false
first_activity: "2026-08-15 11:25"
last_activity: "2026-08-15 16:41"
span_days: 0
prompts: 7
uuid: "f0670522-e582-47cd-97ed-c2eab9d6d3b0"
chat_url: "https://claude.ai/chat/f0670522-e582-47cd-97ed-c2eab9d6d3b0"
json: "https://github.com/colin-ww/llm-history/blob/main/claude/json/no-project/2026-08-15_0d_7p_weighted-jaccard-similarity-formula.json"
prompts_only: "https://github.com/colin-ww/llm-history/blob/main/claude/prompts/no-project/2026-08-15_0d_7p_weighted-jaccard-similarity-formula.md"
---

> Copied from my private chat archive on 2026-12-11 ([full chat](https://github.com/colin-ww/llm-history/blob/main/claude/md/no-project/2026-08-15_0d_7p_weighted-jaccard-similarity-formula.md), private). Claude's thinking and memory-tool blocks are left out here.

# Weighted Jaccard similarity formula

> **Conversation Overview**
> 
> The person worked through a complex Google Sheets formula involving Jaccard similarity scoring and sought help decoding, simplifying, and extending it. The formula compares two lists extracted from a wide lookup table (`M:T`) by matching column headers, then computes intersection and union metrics to produce a similarity percentage. The person wanted the cleaned-up version to also support an optional weighting mechanism using a `v2:v` → `w2:w` lookup (extended to row 3000), separate from the existing `T:U`-based weight logic.
> 
> Claude decoded the original `LET` formula step by step, renamed variables for clarity, eliminated redundant computation (replacing the `COUNTA(listA)+COUNTA(listB)-interCount` union count with the simpler `COUNTA(unionList)` derived directly from `unionList`), and added a `weighted` toggle parameter with a `getW` lambda for the new lookup. Claude also explained the Jaccard formula conceptually — similarity as overlap divided by everything — and its weighted generalization. Several quick follow-up questions arose: the difference between `SUMPRODUCT` and element-wise array multiplication, the role of `ARRAYFORMULA` in Google Sheets for broadcasting `IF` logic, the distinction between `VSTACK` (vertical concatenation preserving shape) and `TOCOL` (flattening to 1D), and how to correctly test for blank values returned by `IF(x,,y)` formulas — specifically that Sheets returns `""` rather than a true blank, making `cell=""` or `LEN(cell)=0` the correct test rather than `ISBLANK()`. A key correction emerged mid-conversation: the person clarified they are working in Google Sheets, not Excel, which affected the broadcasting advice (`ARRAYFORMULA` required in Sheets).

---

## 👤 User · 2026-08-15 11:25

Only half understand this. Please decode, simplify/clean up, and also add an option to weight sums by w2:w, looked up via v2:v. If need vnum try v3000  

=LET(  
  list1, FILTER(INDEX($M$2:$T$1000,0,MATCH(D$1,$M$1:$T$1,0)), INDEX($M$2:$T$1000,0,MATCH(D$1,$M$1:$T$1,0))\<>""),  
  list2, FILTER(INDEX($M$2:$T$1000,0,MATCH($B25,$M$1:$T$1,0)), INDEX($M$2:$T$1000,0,MATCH($B25,$M$1:$T$1,0))\<>""),  
  mylist, $T$2:$T$1000,  
  wlist, $U$2:$U$1000,  
  ilist, filter(list2,countif(list1,list2)),  
  ulist, UNIQUE(VSTACK(list1, list2)),  
  iwlist, MAP(ilist, LAMBDA(val,   
    IFNA(XLOOKUP(val, mylist, wlist), 1)  
  )),  
  uwlist, MAP(ulist, LAMBDA(val,   
    IFNA(XLOOKUP(val, mylist, wlist), 1)  
  )),  
inter, SUMPRODUCT(--COUNTIF(list2,list1)),  
  uni, COUNTA(list1)+COUNTA(list2)-inter,  
  test, IF(D$14=$B25,,100*if(or(D$14="c_gc",$B25="c_gc-ma"),  
sum(iwlist)/sum(uwlist),  
inter/uni)),  
test   
)  

---

## 🤖 Claude · 2026-08-15 11:26

## What it does

Computes a **Jaccard-style similarity** (as a %) between two "lists" pulled from a wide table (`M:T`), where the lists are chosen by matching column headers (`D$1` and `$B25`) to row `M1:T1`.

- `list1`/`list2` — non-blank values from the two matched columns
- `mylist`/`wlist` — a key→weight lookup table (`T2:T1000` → `U2:U1000`)
- `ilist` — items in `list2` that also appear in `list1` (intersection)
- `ulist` — unique combined items (union)
- `inter`/`uni` — **unweighted** intersection/union counts
- `test` — if `D$14 = $B25` return blank (comparing category to itself); otherwise `100 ×` similarity — using **weighted** sums when either side is `"c_gc"`/`"c_gc-ma"`, else plain unweighted count ratio

## Issues / redundancy

- `inter` is recomputed with `SUMPRODUCT(COUNTIF(...))` when `COUNTA(ilist)` would do the same, since `ilist` is already the intersection.
- Weight lookup table hardcoded to `T:U`, range only to row 1000.
- Weighting is baked into one special-case condition — not a general toggle.

## Cleaned version, with weighted option (`v2:v` → `w2:w`, extended to 3000)

```excel
=LET(
    a,        D$1,
    b,        $B25,
    tbl,      $M$2:$T$1000,
    hdr,      $M$1:$T$1,
    weighted, TRUE,                          \\ <-- master switch; point at a cell instead if you want a toggle
    keys,     $V$2:$V$3000,
    wts,      $W$2:$W$3000,
    getW,     LAMBDA(v, IFNA(XLOOKUP(v, keys, wts), 1)),

    colA,   INDEX(tbl, 0, MATCH(a, hdr, 0)),
    colB,   INDEX(tbl, 0, MATCH(b, hdr, 0)),
    listA,  FILTER(colA, colA<>""),
    listB,  FILTER(colB, colB<>""),

    interList,  FILTER(listB, COUNTIF(listA, listB)>0),
    unionList,  UNIQUE(VSTACK(listA, listB)),
    interCount, COUNTA(interList),
    unionCount, COUNTA(listA)+COUNTA(listB)-interCount,

    jaccard, IF(weighted,
        SUM(MAP(interList, getW)) / SUM(MAP(unionList, getW)),
        interCount/unionCount
    ),

    IF(D$14=b, "", 100*jaccard)
)
```

## Notes

- `weighted` is a literal `TRUE` right now — swap it for a cell ref (e.g. `$X$1`) to make it a real toggle, or reinstate your original condition (`OR(a="c_gc", b="c_gc-ma")`) if you want weighting to stay conditional rather than global.
- If your `v`/`w` keys/values aren't actually populated to row 3000, `IFNA(...,1)` still no-ops safely (missing key → weight of 1), so padding the range costs nothing.
- `XLOOKUP` needs `keys` sorted or exact match — `IFNA` handles no-match, fine either way.

---

## 👤 User · 2026-08-15 11:41

Quickly how product sum or something multiply 2 arrays together  

---

## 🤖 Claude · 2026-08-15 11:42

# Array multiply (element-wise)

**SUMPRODUCT**
```excel
=SUMPRODUCT(array1, array2)
```
→ multiply each pair, sum result

**Element-wise (into a column)**
```excel
=array1 * array2
```
or
```excel
=MAP(array1, array2, LAMBDA(a, b, a*b))
```

**Just the products (no sum)**
```excel
=array1 * array2
```
in modern Excel (spill), or `MAP` if you need a formula

---

**Example:** weights `{1, 2, 3}` × values `{10, 20, 30}`
- `SUMPRODUCT` → `1×10 + 2×20 + 3×30 = 140`
- `array1 * array2` → `{10, 40, 90}`

Which do you need?

---

## 👤 User · 2026-08-15 15:42

Array1 * if(x, y, z), what put for z if want 1s same len  

---

## 🤖 Claude · 2026-08-15 15:42

```excel
=array1 * IF(x, y, 1)
```

`IF` broadcasts to match array length automatically in modern Excel. Missing the `z` arg defaults to `FALSE` (0), but explicit `1` is clearer.

Or if you need it spelled out:
```excel
=array1 * IF(condition_array, y_array, SEQUENCE(ROWS(array1)))
```

but the first one is simpler — just use `1`.

---

## 👤 User · 2026-08-15 15:43

No Google sheets  

---

## 🤖 Claude · 2026-08-15 15:43

# Google Sheets version

```
=ARRAYFORMULA(array1 * IF(x, y, 1))
```

Sheets doesn't auto-spill/broadcast like modern Excel — wrap in `ARRAYFORMULA` or the `IF` and `*` will only evaluate the first row.

If `y` is a single scalar and `x`/`array1` are ranges, this works fine. If `y` is also a range, all three (`array1`, `x`, `y`) need matching dimensions.

---

## 👤 User · 2026-08-15 16:06

Unioncount derive from Union list?  

Or if what is JACC form and why  

---

## 🤖 Claude · 2026-08-15 16:06

## unionCount from unionList

Yes, simpler and more robust:

```excel
unionCount, COUNTA(unionList),
```

Drop the `COUNTA(listA)+COUNTA(listB)-interCount` line entirely — same result, one less place to break. `UNIQUE(VSTACK(...))` already dedupes, so counting it directly *is* the union count.

## Jaccard, form and why

**Formula:**
$$J = \frac{|A \cap B|}{|A \cup B|}$$

**Why:** measures set similarity as "overlap ÷ everything" — bounded 0 to 1 (or 0–100%). 1 = identical sets, 0 = no overlap. Naturally penalizes size mismatches (a 2-item list fully contained in a 500-item list still scores low), unlike raw intersection count.

**Weighted version** (what you're doing with `w`) generalizes it — instead of counting members, you sum their weights:

$$J_w = \frac{\sum_{i \in A \cap B} w_i}{\sum_{i \in A \cup B} w_i}$$

Same shape, but lets high-weight items dominate the similarity score instead of every item counting equally.

---

## 👤 User · 2026-08-15 16:09

Vstack vs tocol?  

---

## 🤖 Claude · 2026-08-15 16:09

# VSTACK vs TOCOL (Sheets)

**VSTACK**
- Stacks arrays vertically (row on top of row)
- Preserves shape; both inputs stay columnar
- `VSTACK(listA, listB)` → one column, all rows from A then all from B

**TOCOL**
- Flattens everything to a single column (linearizes)
- Converts 2D → 1D or reorders by column
- Overkill if inputs are already single columns

## For your case

```excel
UNIQUE(VSTACK(listA, listB))
```

Both work fine since `FILTER` already outputs single columns. **VSTACK is clearer** about intent — you're just concatenating two lists. TOCOL would flatten things unnecessarily.

Swap only if you had 2D ranges and *needed* them linearized.

---

## 👤 User · 2026-08-15 16:41

How test cell blank from if(x,,y) formula  

---

## 🤖 Claude · 2026-08-15 16:41

# Test for blank from IF(x, , y)

In Sheets, `IF(x, , y)` returns empty string `""`, not true blank.

**To test result:**
```
=IF(cell="", "is blank", "not blank")
```

or

```
=IF(LEN(cell)=0, "is blank", "not blank")
```

`ISBLANK()` won't work — it only detects truly empty cells, not formula-returned `""`.

**In context** (e.g., your weighted array multiply):
```
=array1 * IF(condition, y, IF(x="", 1, x))
```

or simpler — just:
```
=array1 * IF(condition, y, 1)
```

If you want to test whether *another* cell's formula returned blank, use `cell=""`.
