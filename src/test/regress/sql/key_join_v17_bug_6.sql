-- A view's key join proof uses membership in a btree operator family.
-- That membership must not be dropped while the view depends on it.
CREATE SCHEMA kjv17_6;
SET search_path = kjv17_6, public;
CREATE TABLE p (k int PRIMARY KEY);
CREATE TABLE c (k int NOT NULL REFERENCES p);
INSERT INTO p VALUES (1);
INSERT INTO c VALUES (1);
CREATE OPERATOR =## (LEFTARG = int, RIGHTARG = bigint, FUNCTION = int48eq);
CREATE OPERATOR FAMILY ff USING btree;
ALTER OPERATOR FAMILY ff USING btree ADD
  OPERATOR 3 = (int, int), OPERATOR 3 =## (int, bigint);
CREATE VIEW filtered AS
  SELECT a.k
  FROM (SELECT * FROM c WHERE k =## 1::bigint) a
  JOIN (SELECT * FROM p WHERE k =## 1::bigint) b
    FOR KEY a(k) -> b(k);
SELECT * FROM filtered;
DO $$
BEGIN
  ALTER OPERATOR FAMILY ff USING btree DROP OPERATOR 3 (int, bigint);
EXCEPTION WHEN dependent_objects_still_exist THEN
  RAISE NOTICE 'key join view depends on operator family membership';
END
$$;
SELECT * FROM filtered;
SELECT a.k
FROM (SELECT * FROM c WHERE k =## 1::bigint) a
JOIN (SELECT * FROM p WHERE k =## 1::bigint) b
  FOR KEY a(k) -> b(k);
RESET search_path;
DROP SCHEMA kjv17_6 CASCADE;
