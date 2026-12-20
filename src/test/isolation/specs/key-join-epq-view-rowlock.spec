# Row locking can recheck an updated referencing tuple against an older
# referenced-side snapshot.  Both key values exist throughout this test,
# and a plain view can hide the key join from a parse-time locking check.

setup
{
	CREATE SCHEMA key_join_epq_view;
	CREATE TABLE key_join_epq_view.p (k int PRIMARY KEY);
	CREATE TABLE key_join_epq_view.f (
		id int PRIMARY KEY,
		k int NOT NULL REFERENCES key_join_epq_view.p(k));
	INSERT INTO key_join_epq_view.p VALUES (1), (2);
	INSERT INTO key_join_epq_view.f VALUES (10, 1);
	CREATE VIEW key_join_epq_view.v AS
		SELECT f.id, f.k, p.k AS parent_k
		FROM key_join_epq_view.f f JOIN key_join_epq_view.p p
			FOR KEY f(k) -> p(k);
}

teardown
{
	DROP SCHEMA key_join_epq_view CASCADE;
}

session updater
step updater_begin	{ BEGIN; }
step updater_move	{ UPDATE key_join_epq_view.f SET k = 2 WHERE id = 10; }
step updater_commit	{ COMMIT; }

session reader
step reader_direct
{
	SELECT f.id, f.k, p.k
	FROM key_join_epq_view.f f JOIN key_join_epq_view.p p
		FOR KEY f(k) -> p(k)
	FOR UPDATE;
}
step reader_view
{
	SELECT id, k, parent_k FROM key_join_epq_view.v FOR UPDATE;
}
step reader_check
{
	SELECT f.id, f.k, p.k
	FROM key_join_epq_view.f f JOIN key_join_epq_view.p p ON f.k = p.k;
}

permutation updater_begin updater_move reader_direct updater_commit reader_check
permutation updater_begin updater_move reader_view updater_commit reader_check
