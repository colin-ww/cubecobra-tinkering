-- Drafted by LLM (2026-Dec): which cubes should `pop` count? Features per cube, six definitions side by side,
-- the exclusion funnel, and how much the card ranking moves. Results + reading: .claude/core-cubes.md
--
--   cd <repo with processed/>   # scripts/convert_to_parquet.R and scripts/cards.R have run
--   duckdb -c ".read .claude/scripts/core_defs.sql"        # ~1 min, prints the tables
--
-- Everything is derived from processed/cubes.parquet, export_index_to_oracle.parquet and cards.parquet.
-- The export has no description, short id, edit count, draft count or user profile: only the signals below.

SET threads TO 4;
-- Run from /home/user/cct-cards:  duckdb -c ".read <this file>"

CREATE OR REPLACE TABLE cb AS
SELECT id, name, owner_id, card_count AS n, len(following) AS nf, following,
       to_timestamp(date_last_updated / 1000) AS upd, image_uri, cards,
       list_distinct(list_filter(cards, lambda x: x >= 2)) AS dc
FROM 'processed/cubes.parquet';

-- card side: export index -> oracle id -> type / colour class / popularity tier
CREATE OR REPLACE TABLE cf AS
WITH c AS (
  SELECT m.index::integer AS idx, k.oracle_id, k.type_line, k.colors, k.n_cubes_all
  FROM 'processed/export_index_to_oracle.parquet' m
  JOIN 'processed/cards.parquet' k ON k.oracle_id::varchar = m.value
  WHERE m.index::integer >= 2
), q AS (SELECT quantile_cont(n_cubes_all, 0.9) AS p90 FROM c WHERE n_cubes_all > 0)
SELECT idx,
       type_line LIKE '%Land%' AS is_land,
       CASE WHEN type_line LIKE '%Land%' THEN 'L'
            WHEN len(colors) = 0 THEN 'C'
            WHEN len(colors) > 1 THEN 'M'
            ELSE colors[1] END AS cls,
       n_cubes_all >= p90 AS top10
FROM c, q;

CREATE OR REPLACE TABLE cfeat AS
SELECT id,
       count(*) AS nd2,
       avg(is_land::int) AS land,
       avg((cls = 'W')::int) AS w, avg((cls = 'U')::int) AS u, avg((cls = 'B')::int) AS b,
       avg((cls = 'R')::int) AS r, avg((cls = 'G')::int) AS g,
       avg((cls = 'C')::int) AS colourless, avg((cls = 'M')::int) AS gold,
       avg(top10::int) AS top10
FROM (SELECT id, unnest(dc) AS idx FROM cb) u
JOIN cf USING (idx)
GROUP BY id;

-- users who follow at least one cube (can't be told apart from "never clicked follow", just a signal)
CREATE OR REPLACE TABLE followers AS
SELECT DISTINCT unnest(following) AS user_id FROM cb;

-- owner ranks: cubes of one owner by followers, random-but-reproducible tie-break
CREATE OR REPLACE TABLE feat AS
SELECT b.id, b.name, b.owner_id, b.n, b.nf, b.upd::date AS upd, b.image_uri,
       coalesce(f.nd2, 0) AS nd2, coalesce(f.nd2, 0) / nullif(b.n, 0)::double AS dratio,
       f.land, f.w, f.u, f.b, f.r, f.g, f.colourless, f.gold, f.top10,
       b.name ILIKE '%clone%' AS clone_name,
       b.owner_id IN (SELECT user_id FROM followers) AS owner_follows,
       length(b.id) = 24 AS objid,
       CASE WHEN length(b.id) = 24 THEN to_timestamp(('0x' || substr(b.id, 1, 8))::bigint) END AS created,
       CASE WHEN length(b.owner_id) = 24 THEN to_timestamp(('0x' || substr(b.owner_id, 1, 8))::bigint) END AS owner_created,
       row_number() OVER (PARTITION BY b.owner_id ORDER BY b.nf DESC, hash(b.id)) AS owner_rank,
       count(*) OVER (PARTITION BY b.owner_id) AS owner_cubes
FROM cb b LEFT JOIN cfeat f USING (id);


CREATE OR REPLACE VIEW f AS SELECT * FROM feat;

-- owner ranks among size-eligible cubes (150-800), most followed first, reproducible random tie-break
CREATE OR REPLACE TABLE rk AS
SELECT id, row_number() OVER (PARTITION BY owner_id ORDER BY nf DESC, hash(id)) AS r
FROM f WHERE n BETWEEN 150 AND 800;

CREATE OR REPLACE TABLE defs AS
SELECT f.id, f.nf, f.n,
  (f.n BETWEEN 150 AND 1000 AND f.nf >= 1)                                           AS d0_current,
  (f.n BETWEEN 150 AND 800  AND f.nf >= 1)                                           AS d1_800,
  (f.n BETWEEN 150 AND 800  AND f.nf >= 1 AND NOT f.clone_name AND f.dratio >= 0.4)  AS d2_800_clean,
  (f.n BETWEEN 150 AND 800  AND NOT f.clone_name AND f.dratio >= 0.4
     AND coalesce(f.land, 0) <= 0.2 AND coalesce(f.top10, 0) >= 0.1)                 AS d3_no_followers,
  (f.n BETWEEN 150 AND 800  AND 2 * f.nf >= rk.r)                                    AS d4_half_h,
  (f.n BETWEEN 150 AND 800  AND f.nf >= rk.r - 1 AND NOT f.clone_name AND f.dratio >= 0.4) AS d5_first_free
FROM f LEFT JOIN rk USING (id);

-- d0 = today's `pop` core; d1 = 150-800; d2 = d1 + no clone name + distinct >= 40 %; d3 = no follower rule, quality filters only;
-- d4 = per owner, cube of rank r (by followers) counts if 2 * followers >= r; d5 = the owner's best cube always counts, rank r needs r - 1 followers

-- cards per definition
CREATE OR REPLACE TABLE cc AS
SELECT m.value AS oracle_id,
       count(*) FILTER (d0_current) AS n0, count(*) FILTER (d1_800) AS n1, count(*) FILTER (d2_800_clean) AS n2,
       count(*) FILTER (d3_no_followers) AS n3, count(*) FILTER (d4_half_h) AS n4, count(*) FILTER (d5_first_free) AS n5
FROM (SELECT id, unnest(list_distinct(list_filter(cards, lambda x: x >= 2))) AS idx FROM 'processed/cubes.parquet') u
JOIN defs USING (id)
JOIN 'processed/export_index_to_oracle.parquet' m ON m.index::integer = u.idx
GROUP BY m.value;

CREATE OR REPLACE TABLE tot AS
SELECT sum(d0_current::int) t0, sum(d1_800::int) t1, sum(d2_800_clean::int) t2, sum(d3_no_followers::int) t3,
       sum(d4_half_h::int) t4, sum(d5_first_free::int) t5 FROM defs;

-- overlap of each definition with the current one
SELECT 'cubes' AS what, t0, t1, t2, t3, t4, t5 FROM tot;
SELECT 'kept from d0' AS what,
  sum((d0_current AND d1_800)::int) AS d1, sum((d0_current AND d2_800_clean)::int) AS d2,
  sum((d0_current AND d3_no_followers)::int) AS d3, sum((d0_current AND d4_half_h)::int) AS d4,
  sum((d0_current AND d5_first_free)::int) AS d5, sum(d0_current::int) AS d0 FROM defs;
SELECT 'in def but not in d0' AS what,
  sum((NOT d0_current AND d1_800)::int) AS d1, sum((NOT d0_current AND d2_800_clean)::int) AS d2,
  sum((NOT d0_current AND d3_no_followers)::int) AS d3, sum((NOT d0_current AND d4_half_h)::int) AS d4,
  sum((NOT d0_current AND d5_first_free)::int) AS d5 FROM defs;

-- sensitivity of pop, vintage legal + restricted cards only
CREATE OR REPLACE TABLE pv AS
SELECT k.oid2, k.name, cc.n0 / t0 AS p0, cc.n1 / t1 AS p1, cc.n2 / t2 AS p2, cc.n3 / t3 AS p3, cc.n4 / t4 AS p4, cc.n5 / t5 AS p5
FROM cc JOIN 'processed/cards.parquet' k ON k.oracle_id::varchar = cc.oracle_id, tot
WHERE k.legal_vintage IN ('legal', 'restricted');


-- ---- reading the definitions ------------------------------------------------------------------------------------
SELECT 'cubes' AS what, t0, t1, t2, t3, t4, t5 FROM tot;

WITH r AS (
  SELECT *, rank() OVER (ORDER BY p0) r0, rank() OVER (ORDER BY p1) r1, rank() OVER (ORDER BY p2) r2,
         rank() OVER (ORDER BY p3) r3, rank() OVER (ORDER BY p4) r4, rank() OVER (ORDER BY p5) r5,
         rank() OVER (ORDER BY p0 DESC) t0, rank() OVER (ORDER BY p1 DESC) t1, rank() OVER (ORDER BY p2 DESC) t2,
         rank() OVER (ORDER BY p3 DESC) t3, rank() OVER (ORDER BY p4 DESC) t4, rank() OVER (ORDER BY p5 DESC) t5
  FROM pv WHERE p0 > 0)
SELECT 'spearman_vs_d0' AS m, round(corr(r0, r1), 4) d1, round(corr(r0, r2), 4) d2, round(corr(r0, r3), 4) d3, round(corr(r0, r4), 4) d4, round(corr(r0, r5), 4) d5 FROM r
UNION ALL SELECT 'top100_overlap_vs_d0', count(*) FILTER (t0<=100 AND t1<=100), count(*) FILTER (t0<=100 AND t2<=100), count(*) FILTER (t0<=100 AND t3<=100), count(*) FILTER (t0<=100 AND t4<=100), count(*) FILTER (t0<=100 AND t5<=100) FROM r
UNION ALL SELECT 'median_abs_diff_pp_top360', 0, round(median(abs(p2-p0)) FILTER (t0<=360)*100,2), round(median(abs(p3-p0)) FILTER (t0<=360)*100,2), round(median(abs(p4-p0)) FILTER (t0<=360)*100,2), round(median(abs(p5-p0)) FILTER (t0<=360)*100,2) FROM r;

SELECT 'd0' d, name, round(p0*100,1) pct FROM (SELECT * FROM pv ORDER BY p0 DESC LIMIT 3)
UNION ALL SELECT 'd3', name, round(p3*100,1) FROM (SELECT * FROM pv ORDER BY p3 DESC LIMIT 3)
UNION ALL SELECT 'd5', name, round(p5*100,1) FROM (SELECT * FROM pv ORDER BY p5 DESC LIMIT 3);

-- ---- the exclusion funnel + the "red flag" check (how many top-1000 cubes by followers each rule would cut) --------
CREATE OR REPLACE TABLE rules AS
SELECT f.*,
  (n = 0) AS r_empty, (n BETWEEN 1 AND 149) AS r_small, (n > 800) AS r_big, coalesce(clone_name, false) AS r_clone,
  (dratio < 0.4) AS r_dup, (coalesce(land, 0) > 0.2) AS r_lands, (coalesce(top10, 0) < 0.1 AND n > 0) AS r_top10,
  (image_uri IN (SELECT image_uri FROM f GROUP BY 1 ORDER BY count(*) DESC LIMIT 2)) AS r_defimg,
  (nf = 0) AS r_nofollow,
  row_number() OVER (ORDER BY nf DESC, hash(id)) AS rk_nf
FROM f;

WITH long AS (
  SELECT 'empty' rule, 1 o, nf, rk_nf, r_empty hit FROM rules UNION ALL
  SELECT 'size 1-149', 2, nf, rk_nf, r_small FROM rules UNION ALL
  SELECT 'size >800', 3, nf, rk_nf, r_big FROM rules UNION ALL
  SELECT 'name has clone', 4, nf, rk_nf, r_clone FROM rules UNION ALL
  SELECT 'distinct/cards <0.4', 5, nf, rk_nf, r_dup FROM rules UNION ALL
  SELECT 'lands >20%', 6, nf, rk_nf, r_lands FROM rules UNION ALL
  SELECT 'top-10% cards <10% of cube', 7, nf, rk_nf, r_top10 FROM rules UNION ALL
  SELECT 'default cube image (top 2)', 8, nf, rk_nf, r_defimg FROM rules UNION ALL
  SELECT '0 followers', 9, nf, rk_nf, r_nofollow FROM rules)
SELECT rule, count(*) FILTER (hit) AS cut_alone, count(*) FILTER (hit AND rk_nf<=1000) AS of_top1000,
       count(*) FILTER (hit AND nf>=10) AS of_10plus_followers, count(*) FILTER (hit AND nf>=1) AS of_any_follower
FROM long GROUP BY rule, o ORDER BY o;

SELECT 'all public cubes' AS step, count(*) AS left_after, 0 AS removed FROM rules
UNION ALL SELECT '- empty', count(*) FILTER (NOT r_empty), count(*) FILTER (r_empty) FROM rules
UNION ALL SELECT '- 1-149 cards', count(*) FILTER (NOT r_empty AND NOT r_small), count(*) FILTER (NOT r_empty AND r_small) FROM rules
UNION ALL SELECT '- >800 cards', count(*) FILTER (NOT (r_empty OR r_small OR r_big)), count(*) FILTER (NOT (r_empty OR r_small) AND r_big) FROM rules
UNION ALL SELECT '- clone in name', count(*) FILTER (NOT (r_empty OR r_small OR r_big OR r_clone)), count(*) FILTER (NOT (r_empty OR r_small OR r_big) AND r_clone) FROM rules
UNION ALL SELECT '- distinct <0.4', count(*) FILTER (NOT (r_empty OR r_small OR r_big OR r_clone OR r_dup)), count(*) FILTER (NOT (r_empty OR r_small OR r_big OR r_clone) AND r_dup) FROM rules
UNION ALL SELECT '- lands >20% or top10 <10%', count(*) FILTER (NOT (r_empty OR r_small OR r_big OR r_clone OR r_dup OR r_lands OR r_top10)), count(*) FILTER (NOT (r_empty OR r_small OR r_big OR r_clone OR r_dup) AND (r_lands OR r_top10)) FROM rules
UNION ALL SELECT '- 0 followers', count(*) FILTER (NOT (r_empty OR r_small OR r_big OR r_clone OR r_dup OR r_lands OR r_top10 OR r_nofollow)), count(*) FILTER (NOT (r_empty OR r_small OR r_big OR r_clone OR r_dup OR r_lands OR r_top10) AND r_nofollow) FROM rules;

-- follow rate by signal, cubes with 150-1000 cards (does the signal say anything about "real"?)
SELECT 'clone in name' AS signal, clone_name::varchar AS value, count(*) n, round(avg((nf>=1)::int)*100,1) pct_followed FROM f WHERE n BETWEEN 150 AND 1000 GROUP BY 2
UNION ALL SELECT 'old-style id (created before ~2023)', objid::varchar, count(*), round(avg((nf>=1)::int)*100,1) FROM f WHERE n BETWEEN 150 AND 1000 GROUP BY 2
UNION ALL SELECT 'owner follows a cube', owner_follows::varchar, count(*), round(avg((nf>=1)::int)*100,1) FROM f WHERE n BETWEEN 150 AND 1000 GROUP BY 2
UNION ALL SELECT 'edited after day 1 (old ids only)', ((upd - created::date) > 1)::varchar, count(*), round(avg((nf>=1)::int)*100,1) FROM f WHERE n BETWEEN 150 AND 1000 AND created IS NOT NULL GROUP BY 2
UNION ALL SELECT 'owner older than 1 day at creation (old ids only)', ((created - owner_created) > INTERVAL 1 DAY)::varchar, count(*), round(avg((nf>=1)::int)*100,1) FROM f WHERE n BETWEEN 150 AND 1000 AND created IS NOT NULL AND owner_created IS NOT NULL GROUP BY 2;
