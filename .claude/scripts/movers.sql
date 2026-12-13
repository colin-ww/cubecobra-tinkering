-- Drafted by LLM (2026-Dec): which older cards gained or lost the most share of cubes between two exports?
-- Results + reading: .claude/core-cubes.md ("Movers").
--
--   cd <repo with processed/ = the new export>
--   gh api repos/colin-ww/cubecobra-tinkering/actions/artifacts/12152370192/zip > old.zip && unzip -q old.zip -d old
--       # the Oct 18 run's cubecobra-parquet = the 2026-07-20 export; the artifact expires 2027-01-16
--   duckdb -c ".read .claude/scripts/movers.sql"
--
-- Panel = cubes in both exports that were core cubes (150-1,000 cards, >= 1 follower) in the OLD one, so a cube that
-- gains its first follower can't move a card. Cards: vintage legal or restricted, first printed up to 2024.
-- "adj_pp" = change in percentage points minus the median change of cards printed the same year.
SET threads TO 4;
CREATE OR REPLACE TABLE panel AS
SELECT j.id FROM 'old/cubes.parquet' j JOIN 'processed/cubes.parquet' n USING (id)
WHERE j.card_count BETWEEN 150 AND 1000 AND len(j.following) >= 1;

CREATE OR REPLACE TABLE sj AS
SELECT m.value AS oracle_id, count(*) AS n
FROM (SELECT id, unnest(list_distinct(list_filter(cards, lambda x: x >= 2))) AS idx FROM 'old/cubes.parquet') u
JOIN panel USING (id) JOIN 'old/export_index_to_oracle.parquet' m ON m.index::integer = u.idx GROUP BY 1;
CREATE OR REPLACE TABLE sn AS
SELECT m.value AS oracle_id, count(*) AS n
FROM (SELECT id, unnest(list_distinct(list_filter(cards, lambda x: x >= 2))) AS idx FROM 'processed/cubes.parquet') u
JOIN panel USING (id) JOIN 'processed/export_index_to_oracle.parquet' m ON m.index::integer = u.idx GROUP BY 1;

CREATE OR REPLACE TABLE mv AS
SELECT k.name, year(k.first_printed) AS yr, coalesce(sj.n, 0) / p.n AS pj, coalesce(sn.n, 0) / p.n AS pn
FROM (SELECT count(*)::double AS n FROM panel) p, 'processed/cards.parquet' k
LEFT JOIN sj ON sj.oracle_id = k.oracle_id::varchar LEFT JOIN sn ON sn.oracle_id = k.oracle_id::varchar
WHERE k.legal_vintage IN ('legal','restricted') AND k.first_printed <= DATE '2024-12-31';
SELECT (SELECT count(*) FROM panel) AS panel_cubes;
-- year effect: median abs change (pp) by publication year, cards in >=1% of panel cubes either time
SELECT yr, count(*) cards, round(median((pn-pj)*100),3) AS med_change_pp FROM mv WHERE greatest(pj,pn) >= 0.01 AND yr >= 2015 GROUP BY 1 ORDER BY 1;
-- risers: change minus the median change of the same publication year (pp), cards >= 1% in July
WITH y AS (SELECT yr, median(pn - pj) AS ymed FROM mv WHERE greatest(pj,pn) >= 0.01 GROUP BY 1)
SELECT mv.name, mv.yr, round(pj*100,2) pct_jul, round(pn*100,2) pct_nov, round((pn-pj)*100,2) chg_pp, round((pn-pj-ymed)*100,2) adj_pp, round((pn/pj-1)*100,1) rel_pct
FROM mv JOIN y USING (yr) WHERE pj >= 0.01 ORDER BY pn-pj-ymed DESC LIMIT 12;
WITH y AS (SELECT yr, median(pn - pj) AS ymed FROM mv WHERE greatest(pj,pn) >= 0.01 GROUP BY 1)
SELECT mv.name, mv.yr, round(pj*100,2) pct_jul, round(pn*100,2) pct_nov, round((pn-pj)*100,2) chg_pp, round((pn-pj-ymed)*100,2) adj_pp, round((pn/pj-1)*100,1) rel_pct
FROM mv JOIN y USING (yr) WHERE pj >= 0.01 ORDER BY pn-pj-ymed ASC LIMIT 6;
