-- ROLLUP(k + 1) changes the other grouping columns, but every grouping set
-- still includes k.  Grouping must therefore preserve k's NOT NULL proof.
CREATE TABLE key_join_v17_11_parent (k int PRIMARY KEY);
CREATE TABLE key_join_v17_11_ref (k int NOT NULL REFERENCES key_join_v17_11_parent);
INSERT INTO key_join_v17_11_parent VALUES (1), (2);
INSERT INTO key_join_v17_11_ref VALUES (1), (1), (2);
SELECT 1 AS accepted WHERE EXISTS (
    SELECT FROM (SELECT k FROM key_join_v17_11_ref GROUP BY k) grouped
    JOIN key_join_v17_11_parent p FOR KEY grouped (k) -> p (k));
SELECT 1 AS accepted WHERE EXISTS (
    SELECT FROM (SELECT k FROM key_join_v17_11_ref
                 GROUP BY k, ROLLUP(k + 1)) grouped
    JOIN key_join_v17_11_parent p FOR KEY grouped (k) -> p (k));
DROP TABLE key_join_v17_11_ref;
DROP TABLE key_join_v17_11_parent;
