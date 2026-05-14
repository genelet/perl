requires 'perl', '5.010';

requires 'CGI';
requires 'CGI::Fast';
requires 'DBI';
requires 'Digest::HMAC_SHA1';
requires 'HTTP::Request::Common';
requires 'HTTP::Response';
requires 'JSON';
requires 'LWP::UserAgent';
requires 'MIME::Base64';
requires 'MIME::Lite';
requires 'Net::SMTP';
requires 'Net::SSLeay';
requires 'Template';
requires 'URI';
requires 'XML::LibXML';

on 'test' => sub {
  requires 'DBD::SQLite';
  requires 'Test::Class';
  requires 'Test::More';
};

recommends 'DBD::SQLite';
recommends 'DBD::Pg';
recommends 'DBD::mysql';
