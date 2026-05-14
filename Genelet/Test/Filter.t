#!/usr/bin/perl

use lib '.';
use lib '../..';

use strict;
use warnings;
use CGI;
use Data::Dumper;
use Genelet::Filter;
use Test::More tests=>17;

BEGIN { use_ok('Genelet::Filter'); }

my $ARGS = {};
my %actions = (
  insert    => {groups=>['p'], validate=>['company','email','passwd']},
  edit      => {groups=>['a'], validate=>['memberid']},
  update    => {groups=>['a'], validate=>['memberid']},
  'delete'  => {validate => ['memberid']},
  topics    => {aliases=>['Lists']},
);

my $r = CGI->new();
$r->param(-name=>'action', -value=>'insert');

my $filter = Genelet::Filter->new(
  r=>$r,
  args=>$ARGS,
  default_actions => {
    "GET"=>"topics",
    "GET_item"=>"edit",
    "PUT"=>"update",
    "POST"=>"insert",
    "DELETE"=>"delete",
    "PATCH"=>"insupd",
  },
);

ok($filter->can('preset'), "Preset ok");
ok($filter->can('before'), "Before ok");
ok($filter->can('after'), "After ok");

$filter->actions(\%actions);

$ARGS->{memberid} = 0;
$filter->args($ARGS);
$ENV{REQUEST_METHOD} = 'GET';
ok(!$filter->validate('edit'), "validate edit");
$ENV{REQUEST_METHOD} = 'PUT';
ok(!$filter->validate('update'), "validate update");
is($filter->validate('topics'), 1038, "PUT topics is rejected");
$ENV{REQUEST_METHOD} = 'POST';
is_deeply($filter->validate('insert'), [1035, 'company'], "company is missing");
$ENV{REQUEST_METHOD} = 'GET';
is($filter->validate('delete'), 1038, "GET delete is rejected");
$ENV{REQUEST_METHOD} = 'POST';
ok(!$filter->validate('delete'), "POST delete is allowed by legacy browser default");

my ($action, $hash) = $filter->get_action('action');
ok($action eq 'insert', "action is insert");
ok($hash->{groups}->[0] eq 'p', "group is p");
ok($hash->{validate}->[0] eq 'company', "validate 0 is company");
ok($hash->{validate}->[1] eq 'email', "validate 1 is email");

$r->param(-name=>'action', -value=>'Lists');
($action, $hash) = $filter->get_action('action');
ok($action eq 'topics', "action is topics, alias Lists");

$ARGS = {
  _gwho => 'a',
  _gaction => 'delete',
  _gidname => 'adminid',
  _gwhen => time(),
  adminid => 'ROOT',
};
$filter->args($ARGS);
$filter->pubrole('p');
$filter->secret('test-secret');
$ENV{REQUEST_METHOD} = 'POST';
is($filter->preset(), 1046, "POST delete without CSRF is rejected");
$ARGS->{csrf} = $filter->sign('adminid', 'ROOT');
ok(!$filter->preset(), "POST delete with CSRF is accepted");

exit;
