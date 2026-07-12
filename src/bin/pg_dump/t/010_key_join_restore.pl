# Copyright (c) 2026, PostgreSQL Global Development Group

use strict;
use warnings FATAL => 'all';

use PostgreSQL::Test::Cluster;
use PostgreSQL::Test::Utils;
use Test::More;

my $node = PostgreSQL::Test::Cluster->new('main');
$node->init;
$node->start;

$node->safe_psql('postgres', 'CREATE DATABASE key_join_source');
$node->safe_psql('postgres', 'CREATE DATABASE key_join_restored');

$node->safe_psql('key_join_source', q{
CREATE TABLE parent (id int PRIMARY KEY);
CREATE TABLE child (parent_id int NOT NULL REFERENCES parent);
CREATE FUNCTION key_join_default() RETURNS int
BEGIN ATOMIC
  SELECT parent.id FROM child JOIN parent
    FOR KEY child(parent_id) -> parent(id) LIMIT 1;
END;
CREATE TABLE with_default (id int DEFAULT key_join_default());
});

my $dumpfile = PostgreSQL::Test::Utils::tempdir . '/key_join.dump';
$node->command_ok(
	[ 'pg_dump', '-Fc', '-f', $dumpfile, 'key_join_source' ],
	'dump SQL function containing a FOR KEY join');

$node->command_ok(
	[
		'pg_restore', '--exit-on-error', '--jobs=2',
		'--dbname=key_join_restored', $dumpfile
	],
	'parallel restore creates the function before its column default');

is(
	$node->safe_psql('key_join_restored', q{
SELECT pg_get_expr(adbin, adrelid)
FROM pg_attrdef
WHERE adrelid = 'with_default'::regclass;
}),
	'key_join_default()',
	'parallel restore retains the column default');

done_testing();
