package Genelet::Test::DBUtil;

use strict;
use warnings;
use DBI;
use Exporter 'import';

our @EXPORT_OK = qw(test_db create_test_table drop_test_table db_module db_name);

sub db_name {
  my $dsn = $ENV{GENELET_TEST_DSN} || '';
  return 'Pg'     if $dsn =~ /^dbi:Pg:/i;
  return 'Mysql'  if $dsn =~ /^dbi:mysql:/i;
  return 'SQLite';
}

sub db_module {
  return 'Genelet::' . db_name();
}

sub test_db {
  my $name = db_name();
  my ($dsn, $user, $pass);

  if ($name eq 'Pg') {
    eval { require DBD::Pg; 1 } or return (undef, "DBD::Pg is not installed");
    $dsn  = $ENV{GENELET_TEST_DSN};
    $user = $ENV{GENELET_TEST_USER} || 'genelet';
    $pass = $ENV{GENELET_TEST_PASS} || 'genelet';
  } elsif ($name eq 'Mysql') {
    eval { require DBD::mysql; 1 } or return (undef, "DBD::mysql is not installed");
    $dsn  = $ENV{GENELET_TEST_DSN};
    $user = $ENV{GENELET_TEST_USER} || 'genelet';
    $pass = $ENV{GENELET_TEST_PASS} || 'genelet';
  } else {
    eval { require DBD::SQLite; 1 } or return (undef, "DBD::SQLite is not installed");
    my $dbfile = "lite_$$.db";
    unlink $dbfile if -e $dbfile;
    $dsn = "dbi:SQLite:dbname=$dbfile";
    $ENV{GENELET_TEST_SQLITE_FILE} = $dbfile;
    $user = '';
    $pass = '';
  }

  my $dbh = DBI->connect($dsn, $user, $pass, {RaiseError => 0, PrintError => 0, AutoCommit => 1});
  return ($dbh, $DBI::errstr) unless $dbh;
  return ($dbh);
}

sub create_test_table {
  my ($dbh, $table) = @_;
  my $name = db_name();
  my $id = $name eq 'Pg' ? 'serial primary key'
    : $name eq 'Mysql' ? 'integer primary key auto_increment'
    : 'integer primary key asc';

  $dbh->do("DROP TABLE IF EXISTS $table");
  return $dbh->do("CREATE TABLE $table (id $id, x varchar(255), y varchar(255))");
}

sub drop_test_table {
  my ($dbh, $table) = @_;
  $dbh->do("DROP TABLE IF EXISTS $table") if $dbh;
  if (my $dbfile = delete $ENV{GENELET_TEST_SQLITE_FILE}) {
    unlink $dbfile if -e $dbfile;
  }
}

1;
