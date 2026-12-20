# A row-lock recheck must not silently break a FOR KEY guarantee.  A
# concurrent ON UPDATE CASCADE moves both ends of a valid foreign key;
# READ COMMITTED's recheck can see the new referencing row with the old
# referenced-row snapshot.

setup
{
	CREATE SCHEMA key_join_epq;
	CREATE TABLE key_join_epq.p (k int PRIMARY KEY);
	CREATE TABLE key_join_epq.f (
		id int PRIMARY KEY,
		k int NOT NULL REFERENCES key_join_epq.p(k) ON UPDATE CASCADE);
	INSERT INTO key_join_epq.p VALUES (1);
	INSERT INTO key_join_epq.f VALUES (10, 1);
}

teardown
{
	DROP SCHEMA key_join_epq CASCADE;
}

session updater
step updater_begin	{ BEGIN; }
step updater_cascade	{ UPDATE key_join_epq.p SET k = 2 WHERE k = 1; }
step updater_commit	{ COMMIT; }

session reader
step reader_key_join
{
	SELECT f.id, f.k, p.k
	FROM key_join_epq.f f LEFT JOIN key_join_epq.p p
		FOR KEY f(k) -> p(k)
	FOR UPDATE OF f;
}
step reader_inner
{
	SELECT f.id, f.k, p.k
	FROM key_join_epq.f f JOIN key_join_epq.p p
		FOR KEY f(k) -> p(k)
	FOR UPDATE OF f;
}
step reader_locked_subquery
{
	SELECT f.id, f.k, p.k
	FROM (SELECT id, k FROM key_join_epq.f FOR UPDATE) f
	LEFT JOIN key_join_epq.p p FOR KEY f(k) -> p(k);
}
step reader_create_locked_view
{
	CREATE VIEW key_join_epq.locked_join AS
		SELECT f.id, f.k, p.k AS parent_k
		FROM key_join_epq.f f JOIN key_join_epq.p p
			FOR KEY f(k) -> p(k)
		FOR UPDATE OF f;
}
step reader_check
{
	SELECT f.id, f.k, p.k
	FROM key_join_epq.f f JOIN key_join_epq.p p ON f.k = p.k;
}

permutation updater_begin updater_cascade reader_key_join updater_commit reader_check
permutation updater_begin updater_cascade reader_inner updater_commit reader_check
permutation updater_begin updater_cascade reader_locked_subquery updater_commit reader_check
permutation reader_create_locked_view
