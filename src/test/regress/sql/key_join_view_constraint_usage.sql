-- GROUP BY's functional dependency on a primary key records a normal
-- dependency on the constraint.  It should appear in this information schema
-- view just like a FOR KEY proof dependency.
CREATE TABLE key_join_vcu_base (id int PRIMARY KEY, label text);
CREATE VIEW key_join_vcu_grouped AS
  SELECT id, label FROM key_join_vcu_base GROUP BY id;

SELECT EXISTS (
  SELECT FROM information_schema.view_constraint_usage
  WHERE view_name = 'key_join_vcu_grouped'
    AND constraint_name = 'key_join_vcu_base_pkey'
) AS reports_primary_key;

DROP VIEW key_join_vcu_grouped;
DROP TABLE key_join_vcu_base;
