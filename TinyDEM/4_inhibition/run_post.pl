#!/usr/bin/perl

use strict;
use warnings;
use File::Spec;
use Parallel::ForkManager;

mkdir("output");

my @seed = (0);
my @beta  = (0.596061, 0.951651, 0.995420, 0.999388, 0.999807);
my @ffrac = (0.000948, 0.420152, 0.815637, 0.928493, 0.961702);
my @mult = (1.1, 2, 5, 10, 20);

my $pm = Parallel::ForkManager->new(32);

for (my $i0 = 0; $i0 < scalar(@seed); ++$i0)
{
  for (my $i1 = 0; $i1 < scalar(@beta); ++$i1)
  {
    my $name = "beta$beta[$i1]_ffrac0_s$seed[$i0]";
    my $dir = "data/$name";
    my $outdir = "data/beta$mult[$i1]";
    mkdir $outdir;
    system("echo id,t > $outdir.txt; awk -F'[= ,]' '{print \$2\",\"\$5}' output/$name.txt >> $outdir.txt");
    opendir(my $dh, $dir) or die "Cannot open directory '$dir': $!\n";
    while (my $file = readdir($dh))
    {
      next unless $file =~ /\.csv$/i;
      my $in = File::Spec->catfile($dir, $file);
      my $out = File::Spec->catfile($outdir, $file);
      $pm->start and next;
      print("$in\n");
      system("awk -F, '{print tolower(\$1)\",\"tolower(\$2)\",\"tolower(\$4)\",\"tolower(\$6)\",\"tolower(\$7)}' $in > $out");
      $pm->finish;
    }
    closedir($dh);
  }

  for (my $i2 = 0; $i2 < scalar(@ffrac); ++$i2)
  {
    my $name = "beta0_ffrac$ffrac[$i2]_s$seed[$i0]";
    my $dir = "data/$name";
    my $outdir = "data/gamma$mult[$i2]";
    mkdir $outdir;
    system("echo id,t > $outdir.txt; awk -F'[= ,]' '{print \$2\",\"\$5}' output/$name.txt >> $outdir.txt");
    opendir(my $dh, $dir) or die "Cannot open directory '$dir': $!\n";
    while (my $file = readdir($dh))
    {
      next unless $file =~ /\.csv$/i;
      my $in = File::Spec->catfile($dir, $file);
      my $out = File::Spec->catfile($outdir, $file);
      $pm->start and next;
      print("$in\n");
      system("awk -F, '{print tolower(\$1)\",\"tolower(\$2)\",\"tolower(\$4)\",\"tolower(\$6)\",\"tolower(\$7)}' $in > $out");
      $pm->finish;
    }
    closedir($dh);
  }
}

$pm->wait_all_children();
