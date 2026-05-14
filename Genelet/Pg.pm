package Genelet::Pg;
#interface 

use strict;

sub last_insertid {
  my $self = shift;

  my $hash;
  my $err = $self->select_sql($hash,
	"SELECT CURRVAL(pg_get_serial_sequence('".$self->{CURRENT_TABLE}."', '".$self->{CURRENT_KEY}."')) AS auto_id");
  die $err if $err;
  
  return $hash->{auto_id};
}

sub guess_fields {
  my $self = shift;

  my $lists = [];
  my $err = $self->select_sql_label(
    $lists,
    "SELECT column_name FROM information_schema.columns WHERE table_name = ? ORDER BY ordinal_position",
    ['Field'],
    $self->{CURRENT_TABLE}
  );
  return $err if $err;

  $self->{GUESSED} = [map {$_->{Field}} @$lists];

  return;
}

1;
