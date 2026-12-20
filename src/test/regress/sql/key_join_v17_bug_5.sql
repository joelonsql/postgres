-- A prepared key join must recheck the volatility of a function reached
-- through a default argument when that function is replaced.
CREATE TABLE kjv17_5_part (id int PRIMARY KEY);
CREATE TABLE kjv17_5_line (pid int NOT NULL REFERENCES kjv17_5_part);
INSERT INTO kjv17_5_part VALUES (1);
INSERT INTO kjv17_5_line VALUES (1);
CREATE SEQUENCE kjv17_5_ticks;
CREATE FUNCTION kjv17_5_val() RETURNS int STABLE LANGUAGE SQL
  AS 'SELECT 1';
CREATE FUNCTION kjv17_5_pick(n int DEFAULT kjv17_5_val()) RETURNS int
  IMMUTABLE LANGUAGE SQL AS 'SELECT n';
PREPARE kjv17_5_query AS
  SELECT a.pid, b.id
  FROM (SELECT * FROM kjv17_5_line WHERE pid = kjv17_5_pick()) a
  LEFT JOIN (SELECT * FROM kjv17_5_part WHERE id = kjv17_5_pick()) b
    FOR KEY a(pid) -> b(id);
EXECUTE kjv17_5_query;
CREATE OR REPLACE FUNCTION kjv17_5_val() RETURNS int VOLATILE LANGUAGE SQL
  AS $$SELECT nextval('kjv17_5_ticks')::int$$;
-- The earlier proof is invalid now, even if a cached plan still exists.
\set VERBOSITY terse
EXECUTE kjv17_5_query;
\set VERBOSITY default
SELECT a.pid, b.id
FROM (SELECT * FROM kjv17_5_line WHERE pid = kjv17_5_pick()) a
LEFT JOIN (SELECT * FROM kjv17_5_part WHERE id = kjv17_5_pick()) b
  FOR KEY a(pid) -> b(id);
DEALLOCATE kjv17_5_query;
DROP TABLE kjv17_5_line, kjv17_5_part;
DROP FUNCTION kjv17_5_pick(int), kjv17_5_val();
DROP SEQUENCE kjv17_5_ticks;
