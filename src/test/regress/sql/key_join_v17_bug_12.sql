-- A custom varchar equality opclass on the last referenced table can give
-- the intermediate join proof a different equality type.  Chaining another
-- FOR KEY join must not assert while carrying that proof forward.
CREATE SCHEMA kjv17_12;
SET search_path = kjv17_12, public;
CREATE FUNCTION vc_eq(varchar, varchar) RETURNS boolean
  LANGUAGE SQL IMMUTABLE STRICT AS 'SELECT $1::text = $2::text';
CREATE FUNCTION vc_cmp(varchar, varchar) RETURNS int
  LANGUAGE SQL IMMUTABLE STRICT
  AS 'SELECT pg_catalog.bttextcmp($1::text, $2::text)';
CREATE OPERATOR ~# (LEFTARG = varchar, RIGHTARG = varchar,
  FUNCTION = vc_eq, COMMUTATOR = OPERATOR(~#), MERGES);
CREATE OPERATOR CLASS vc_ops FOR TYPE varchar USING btree AS
  OPERATOR 3 ~# (varchar, varchar), FUNCTION 1 vc_cmp(varchar, varchar);
CREATE TABLE pp (v varchar(20));
CREATE UNIQUE INDEX pp_v_custom ON pp USING btree (v vc_ops);
CREATE TABLE bb (v varchar(20) PRIMARY KEY REFERENCES pp(v));
CREATE TABLE aa (v varchar(20) NOT NULL REFERENCES bb(v));
INSERT INTO pp VALUES ('x');
INSERT INTO bb VALUES ('x');
INSERT INTO aa VALUES ('x');
SELECT a.v, b.v, c.v
FROM (SELECT * FROM aa WHERE v = 'x') a
JOIN (SELECT * FROM bb WHERE v = 'x') b FOR KEY a(v) -> b(v)
JOIN pp c FOR KEY b(v) -> c(v);
RESET search_path;
SET client_min_messages = warning;
DROP SCHEMA kjv17_12 CASCADE;
RESET client_min_messages;
