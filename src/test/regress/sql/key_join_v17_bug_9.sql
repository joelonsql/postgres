-- Two output aliases of the same grouped key must carry the same uniqueness
-- evidence.  A fanout join makes GROUP BY the source of that evidence.
CREATE TABLE key_join_v17_9_parent (k int PRIMARY KEY);
CREATE TABLE key_join_v17_9_ref (k int NOT NULL REFERENCES key_join_v17_9_parent);
INSERT INTO key_join_v17_9_parent VALUES (1), (2);
INSERT INTO key_join_v17_9_ref VALUES (1), (1), (2);
SELECT 1 AS accepted WHERE EXISTS (
    SELECT FROM key_join_v17_9_ref r
    JOIN (SELECT p.k AS a, p.k AS b
          FROM key_join_v17_9_parent p
          LEFT JOIN key_join_v17_9_ref fanout FOR KEY p (k) <- fanout (k)
          GROUP BY p.k) grouped
      FOR KEY r (k) -> grouped (a));
SELECT 1 AS accepted WHERE EXISTS (
    SELECT FROM key_join_v17_9_ref r
    JOIN (SELECT p.k AS a, p.k AS b
          FROM key_join_v17_9_parent p
          LEFT JOIN key_join_v17_9_ref fanout FOR KEY p (k) <- fanout (k)
          GROUP BY p.k) grouped
      FOR KEY r (k) -> grouped (b));
DROP TABLE key_join_v17_9_ref;
DROP TABLE key_join_v17_9_parent;
