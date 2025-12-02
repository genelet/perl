package Genelet::Utils;

use strict;
use Data::Dumper;
use File::Basename;
use Time::Local;
use vars qw(@ISA @EXPORT);

use Digest::SHA qw(sha256);
use MIME::Base64 qw(encode_base64url decode_base64url);

use Exporter;
@ISA = qw(Exporter);

@EXPORT = qw(token get_tokentime check_token ipint ipstr randompw randomhex unix_from_now now_from_unix day_from_unix usday_from_unix day_for_tomorrow rfc822_time upload_field bits2total total2bits bits2filters);

sub token {
  # stamp, secret, rest...
  my @all = @_;
  my $data = join('', @all);

  return MIME::Base64::encode_base64url(pack("La*", $all[0], sha256($data)));
}

sub get_tokentime {
  my $str = shift;

  my @all = unpack("La*", MIME::Base64::decode_base64url($str));
  return $all[0];
}

sub check_token {
  my $tk = shift;
  # secret, rest...
  my $stamp = get_tokentime($tk);
  return ($tk eq token($stamp, @_)) ? 1 : 0;
}

my $quick2 = sub { # 2^n - 1
  my $bit = shift or return 0;

  my $p=1;
  $p = 1 + ($p<<1) while (--$bit);
  return $p;
};

sub bits2total {
  my ($values, $bits) = @_;
  my $n = scalar(@$bits);

  my $total = 0;
  for (my $i=$n-1; $i>=0; $i--) {
    $total += $values->[$i] & $quick2->($bits->[$i]);
    $total <<= $bits->[$i-1] if ($i!=0);
  }
  return $total;
}

sub total2bits {
  my ($total, $bits) = @_;
  my $n = scalar(@$bits);

  my $values;
  for (my $i=0; $i<$n; $i++) {
    $values->[$i] = $total & $quick2->($bits->[$i]);
    $total >>= $bits->[$i] if ($i!=($n-1));
  }
  return $values;
}

sub bits2filters {
  my ($bits) = @_;
  my $n = scalar(@$bits);

  my $filters;
  my $end = 0;
  for (my $i=0; $i<$n; $i++) {
    $filters->[$i]->[0] = $end; 
    $filters->[$i]->[1] = $quick2->($bits->[$i]);
    $end += $bits->[$i];
  } 

  return $filters;
}

sub ipint {
  return unpack("N", pack("C4", split(/\./, shift)));
}
sub ipstr {
  return sprintf("%d.%d.%d.%d", unpack("C4", pack("N", shift)));
}

sub _random {
  my $len = shift;
  my @chars = @_;
  my $num = scalar @chars;
  return join('', map {$chars[$num * rand()]} (1..$len));
}

sub randompw {
  my $len = shift || 8;
  return _random($len, 'A'..'Z', 'a'..'z', '.',':','_','(',')','[',']','{','}','*','<','>','?','&','$','#','~','!','@','%','^', '0'..'9');
}

sub randomhex {
  my $len = shift || 128;
  return _random($len, 'a'..'f', '0'..'9');
}

sub unix_from_now {
  my $gmt = shift;

  return unless ($gmt =~ /^(\d{1,4})-(\d\d?)-(\d\d?) (\d\d?):(\d\d?):(\d\d?)$/);
  my $year   = $1;
  my $month  = $2;
  my $day    = $3;
  my $hour   = $4;
  my $minute = $5;
  my $second = $6;
  substr($month,0,1)  = '' if (substr($month,0,1)  eq '0');
  substr($day  ,0,1)  = '' if (substr($day  ,0,1)  eq '0');
  substr($hour, 0,1)  = '' if (substr($hour, 0,1)  eq '0');
  substr($minute,0,1) = '' if (substr($minute,0,1) eq '0');
  substr($second,0,1) = '' if (substr($second,0,1) eq '0');

  return timelocal($second,$minute,$hour,$day,$month-1,$year);
}

sub now_from_unix {
  my $t = shift || time();
  my ($s,$m,$h,$da,$mo,$ye) = localtime($t);
  return sprintf("%04d-%02d-%02d %02d:%02d:%02d", $ye+1900, $mo+1, $da, $h, $m, $s);
}

sub day_from_unix {
  my $t = shift || time();
  my ($da,$mo,$ye) = (localtime($t))[3..5];
  return sprintf("%04d-%02d-%02d", $ye+1900, $mo+1, $da);
}

sub usday_from_unix {
  my $t = shift || time();
  my ($da,$mo,$ye) = (localtime($t))[3..5];
  my @m = qw(January February March April May June July August September October November December);
  return $m[$mo]." $da, ".($ye+1900);
}

sub day_for_tomorrow {
  my $t = shift || day_from_unix();

  my ($ye,$mo,$da) = split '-', $t, 3;
  substr($mo,0,1) = '' if (substr($mo,0,1) eq '0'); 
  substr($da,0,1) = '' if (substr($da,0,1) eq '0'); 
  ($da,$mo,$ye) = (localtime(timelocal(1,0,0,$da,$mo-1,$ye)+24*3600))[3..5];
  $mo++;
  $ye+=1900;
  $mo = "0$mo" if ($mo<10);
  $da = "0$da" if ($da<10);
  return $ye."-".$mo."-$da";
}
    
sub rfc822_time {
  my $t = shift || time();

  my @weeks = ('Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat');
  my @months = ('Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec');

  my ($sec, $min, $hour, $d, $m, $y, $w) = localtime($t);
  return sprintf("%s, %02d %s %04d %02d:%02d:%02d PST", $weeks[$w], $d, $months[$m], $y+1900, $hour, $min, $sec);
}

sub upload_field {
  my $ARGS = shift;
  my $r = shift;
  my ($field_new, $field, $dir, $name, $ext_guess) = @_;

  my $upload_fh = $r->upload($field);
#{'Content-Disposition' => 'form-data; name="dbfilename"; filename="Book1.csv"',
# 'Content-Type' => 'application/vnd.ms-excel'}
  my $info = $r->uploadInfo($upload_fh);
  my $upload;
  my @a = split /;\s/, $info->{'Content-Disposition'}, -1;
  for my $item (@a) {
    my @b = split /=/, $item;
    if ($b[0] eq 'filename') {
      $upload = $b[1];
      $upload =~ s/^"//;
      $upload =~ s/"$//;
      last;
    }
  }
  return 1048 unless $upload_fh;
  return 1049 unless $upload;
  return 1050 unless $dir;

  if (!$name or $ext_guess) {
    my ($orig, $pre, $ext);
    File::Basename::fileparse_set_fstype(
      ($ENV{HTTP_USER_AGENT} =~ /(bsd)|(inux)|(nix)/)?"Unix":"MSWin32");
    ($orig, $pre, $ext) = File::Basename::fileparse($upload, '\.\w+');
    $orig =~ s/\s+//g;
    return unless $orig;
    $name ||= $orig;
    if ($ext_guess) {
      $name .= $ext;
    } else {
      $name = $orig.$ext;
    }
  }

  open(my $fh, '>', "$dir/$name") or return $!;

  my ($bytesread, $buffer);
  while ($bytesread = read($upload_fh, $buffer, 1024)) {
    print $fh $buffer;
  }
  close($fh);

  $ARGS->{$field_new} = $name;
  $ARGS->{"dir_" . $field_new} = $dir;
  return;
}

1;
