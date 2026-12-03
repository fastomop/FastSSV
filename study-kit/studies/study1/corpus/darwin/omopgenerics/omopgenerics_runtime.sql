-- omopgenerics runtime SQL (5 unique statements captured from a duckdb Eunomia CDM via capture_runtime_sql.R; duckdb dialect)

-- ---- statement 1 ----
SELECT table_name FROM information_schema.tables WHERE table_schema = 'main';

-- ---- statement 2 ----
SELECT * FROM og_probe WHERE FALSE;

-- ---- statement 3 ----
CREATE  TABLE og_probe AS SELECT #1,#2 FROM _duckdb_write_view_csiwbcmtuo;

-- ---- statement 4 ----
SELECT *
FROM og_probe q01
WHERE (0 = 1);

-- ---- statement 5 ----
DROP TABLE og_probe;
