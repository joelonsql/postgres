-- A stale relhassubclass hint must not reject an inherited parent after its
-- last child has been dropped.  The primary key then covers every row again.
CREATE TABLE key_join_v17_7_parent (k int PRIMARY KEY);
CREATE TABLE key_join_v17_7_ref (k int NOT NULL REFERENCES key_join_v17_7_parent);
INSERT INTO key_join_v17_7_parent VALUES (1);
INSERT INTO key_join_v17_7_ref VALUES (1);
CREATE TABLE key_join_v17_7_child () INHERITS (key_join_v17_7_parent);
DROP TABLE key_join_v17_7_child;
SELECT 1 AS accepted WHERE EXISTS (
    SELECT FROM key_join_v17_7_ref r
    JOIN key_join_v17_7_parent p FOR KEY r (k) -> p (k));
DROP TABLE key_join_v17_7_ref;
DROP TABLE key_join_v17_7_parent;
