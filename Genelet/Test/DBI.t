#!/usr/bin/perl

use lib '.';
use lib '../..';

use strict;
use warnings;
use Genelet::DBI;
use Genelet::Test::DBUtil qw(test_db create_test_table drop_test_table);

use Test::More tests=>12;

BEGIN { use_ok('Genelet::DBI'); }

my ($dbh, $connect_error) = test_db();
BAIL_OUT($connect_error) unless $dbh;
my $table = 'testing_' . $$;
create_test_table($dbh, $table) || die $dbh->errstr;
END { drop_test_table($dbh, $table); $dbh->disconnect if $dbh; }

my $dbi = Genelet::DBI->new(dbh=>$dbh);

my $err = $dbi->do_sql("INSERT INTO $table (x,y) VALUES (?,?)", 'a', 'b');
ok(!$err, "no error found for insert");
$err = $dbi->do_sql("INSERT INTO $table (id,x,y) VALUES (?,?,?)", 2, 'c', 'd');
ok(!$err, "no error found for insert");

my $lists = [];
$err = $dbi->select_sql($lists, "SELECT id, x, y FROM $table");
ok(!$err, "no error found for edit hash");
is(@$lists, 2, "edit returns 2 row");
is($lists->[0]->{x}, 'a', "X is 'a'");
is($lists->[0]->{y}, 'b', "Y is 'b'");

$err = $dbi->do_sql("DELETE FROM $table WHERE id=1");
ok(!$err, "no error found for delete the first row");

$lists = [];
$err = $dbi->select_sql($lists, "SELECT id, x, y FROM $table");
ok(!$err, "no error found for edit hash");
is(@$lists, 1, "edit returns 1 row");
is($lists->[0]->{x}, 'c', "X is 'c'");
is($lists->[0]->{y}, 'd', "Y is 'd'");
exit;
