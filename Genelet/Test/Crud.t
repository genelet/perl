#!/usr/bin/perl

use lib '.';
use lib '../..';

package Crud;
use Genelet::Model;
use Genelet::Crud;
use Genelet::SQLite;
use Genelet::Mysql;
use Genelet::Pg;
our @ISA = qw(Genelet::Model Genelet::Crud Genelet::SQLite);

sub new {
  my ($class, %args) = @_;
  my $self = {};

  $self->{CURRENT_TABLE} = $args{current_table};
  $self->{DBH}           = $args{dbh};
  $self->{LOGGER}        = $args{logger};

  bless $self, $class;
  return $self;
}


package main;

use strict;
use warnings;
use Genelet::Logger;
use Genelet::Test::DBUtil qw(test_db create_test_table drop_test_table db_module);
use Test::More tests=>24;

use constant TMP => '/tmp/genelet_logger_test';

BEGIN { use_ok('Genelet::Crud'); }

my $logger = Genelet::Logger->new(
  minlevel=>'emergency',
  maxlevel=>'debug',
  filename=>TMP(),
);

@Crud::ISA = ('Genelet::Model', 'Genelet::Crud', db_module());

my ($dbh, $connect_error) = test_db();
BAIL_OUT($connect_error) unless $dbh;
my $table = 'testing_' . $$;
create_test_table($dbh, $table) || die $dbh->errstr;
END { drop_test_table($dbh, $table); $dbh->disconnect if $dbh; }

my $crud = Crud->new(dbh=>$dbh, current_table=>$table, logger=>$logger);
$crud->current_key('id') if $crud->can('current_key');
my $err = $crud->guess_fields();
ok(!$err, "no error found in guessing fields");
my $cols = $crud->guessed();
ok($cols->[0] eq 'id' && $cols->[1] eq 'x' && $cols->[2] eq 'y', "get columns");

my $hash = {x=>'a',y=>'b'};
$err = $crud->insert_hash($hash);
ok(!$err, "no error found for insert");
my $id = $crud->last_insertid();
is($id, 1, "id is 1");

$hash = {x=>'c',y=>'d'};
$err = $crud->insert_hash($hash);
ok(!$err, "no error found for 2nd insert");
$id = $crud->last_insertid();
is($id, 2, "id is 2");

$err = $crud->update_hash({y=>'z'}, 'id', $id);
ok(!$err, "no error found for update");

my $lists = [];
$err = $crud->edit_hash($lists, ['x','y'], 'id', $id);
ok(!$err, "no error found for edit hash");
is(@$lists, 1, "edit returns 1 row");
is($lists->[0]->{x}, 'c', "X is 'c'");
is($lists->[0]->{y}, 'z', "Y is 'z'");

$lists = [];
$err = $crud->topics_hash($lists, ['x','y']);
ok(!$err, "no error found for topics");
is(@$lists, 2, "topics returns 2 rows");
is($lists->[0]->{x}, 'a', "first row X is 'a'");
is($lists->[0]->{y}, 'b', "first row Y is 'b'");

$err = $crud->delete_hash('id',1);
ok(!$err, "no error found for delete the first row");

$lists = [];
$err = $crud->topics_hash($lists, ['id','x','y']);
ok(!$err, "no error found for topics after deleting the first row");
is(@$lists, 1, "topics returns 1 row");
is($lists->[0]->{id}, '2', "first row id is 2");
is($lists->[0]->{x}, 'c', "first row X is 'c'");
is($lists->[0]->{y}, 'z', "first row Y is 'z'");

$hash = {id=>2,x=>'a',y=>'b'};
$err = $crud->insert_hash($hash);
is($err, 1171, "catch error 1171: execute failed in inserted, see logger.");

$err = $crud->update_hash({z=>'zz'}, 'id', 3);
ok($err == 1074 || $err == 1173, "catch update failure, see logger.");

exit;
