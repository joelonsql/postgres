-- A filter through a second alias of the referenced key must remain visible
-- when that alias is omitted from the subquery output.
CREATE TABLE key_join_v17_10_parent (k int PRIMARY KEY);
CREATE TABLE key_join_v17_10_ref (k int NOT NULL REFERENCES key_join_v17_10_parent);
INSERT INTO key_join_v17_10_parent VALUES (1), (2);
INSERT INTO key_join_v17_10_ref VALUES (1), (1), (2);
SELECT 1 AS accepted WHERE EXISTS (
    SELECT FROM (SELECT * FROM key_join_v17_10_ref WHERE k = 1) r
    JOIN (SELECT a, b FROM (SELECT k AS a, k AS b
                            FROM key_join_v17_10_parent) aliases
          WHERE b = 1) filtered
      FOR KEY r (k) -> filtered (a));
SELECT 1 AS accepted WHERE EXISTS (
    SELECT FROM (SELECT * FROM key_join_v17_10_ref WHERE k = 1) r
    JOIN (SELECT a FROM (SELECT k AS a, k AS b
                         FROM key_join_v17_10_parent) aliases
          WHERE b = 1) filtered
      FOR KEY r (k) -> filtered (a));
DROP TABLE key_join_v17_10_ref;
DROP TABLE key_join_v17_10_parent;
