use strict;
use warnings;

use Test::More;
use Digest::SHA qw(sha256_hex);
use File::Copy qw(copy);
use File::Spec;
use File::Temp qw(tempdir);
use FindBin;

my $root = "$FindBin::Bin/..";
my $dir = tempdir(CLEANUP => 1);
mkdir "$dir/docs" or die $!;
copy("$root/docs/index.html", "$dir/docs/index.html") or die $!;
copy("$root/monarchs.csv", "$dir/monarchs.csv") or die $!;
chdir $dir or die $!;

sub read_file {
  my ($path) = @_;
  open my $fh, '<:raw', $path or die $!;
  local $/;
  return <$fh>;
}

sub generate {
  my ($seed) = @_;
  my $pid = fork;
  die $! unless defined $pid;
  if (!$pid) {
    $ENV{PERL_HASH_SEED} = $seed;
    $ENV{PERL_PERTURB_KEYS} = 2;
    open STDERR, '>', File::Spec->devnull or die $!;
    exec $^X, "$root/rels", 'monarchs.csv' or die $!;
  }
  waitpid $pid, 0;
  is($?, 0, "generation succeeds with hash seed $seed");
}

sub version {
  my $html = read_file('docs/index.html');
  my ($version) = $html =~ /<script src="data\.js\?v=([0-9a-f]{64})"><\/script>/;
  return $version;
}

generate(1);
my $original = read_file('docs/data.js');
my $original_version = version();
is($original_version, sha256_hex($original), 'URL contains the generated data hash');

generate(2);
is(read_file('docs/data.js'), $original, 'identical input produces identical data across hash seeds');
is(version(), $original_version, 'identical data preserves the URL');

my $csv = read_file('monarchs.csv');
$csv =~ s/Alfred the Great/Alfred the Great Updated/ or die 'Fixture not found';
open my $csv_fh, '>:raw', 'monarchs.csv' or die $!;
print {$csv_fh} $csv or die $!;
close $csv_fh or die $!;

generate(3);
my $updated = read_file('docs/data.js');
isnt($updated, $original, 'changed input changes generated data');
isnt(version(), $original_version, 'changed data produces a new URL');
is(version(), sha256_hex($updated), 'new URL contains the updated data hash');

done_testing;
