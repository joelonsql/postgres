-- GROUP BY restores uniqueness after a fanout join.  DISTINCT on top of the
-- grouped output is redundant and must preserve that proof.
CREATE TABLE key_join_v17_8_parent (k int PRIMARY KEY);
CREATE TABLE key_join_v17_8_ref (k int NOT NULL REFERENCES key_join_v17_8_parent);
INSERT INTO key_join_v17_8_parent VALUES (1), (2);
INSERT INTO key_join_v17_8_ref VALUES (1), (1), (2);
SELECT 1 AS accepted WHERE EXISTS (
    SELECT FROM key_join_v17_8_ref r
    JOIN (SELECT p.k, count(*) AS n
          FROM key_join_v17_8_parent p
          LEFT JOIN key_join_v17_8_ref fanout FOR KEY p (k) <- fanout (k)
          GROUP BY p.k) grouped
      FOR KEY r (k) -> grouped (k));
SELECT 1 AS accepted WHERE EXISTS (
    SELECT FROM key_join_v17_8_ref r
    JOIN (SELECT DISTINCT p.k, count(*) AS n
          FROM key_join_v17_8_parent p
          LEFT JOIN key_join_v17_8_ref fanout FOR KEY p (k) <- fanout (k)
          GROUP BY p.k) grouped
      FOR KEY r (k) -> grouped (k));
DROP TABLE key_join_v17_8_ref;
DROP TABLE key_join_v17_8_parent;
