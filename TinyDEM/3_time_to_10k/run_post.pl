#!/usr/bin/perl

use strict;
use warnings;
use List::Util qw(uniq);

my @seed = (0);
my @beta = sort { $a <=> $b } uniq ((map { $_ / 10 } 0 .. 9), (map { $_ / 100 } 91 .. 99), (map { $_ / 1000 } 991 .. 999), (map { $_ / 10000 } 9991 .. 9999), (map { $_ / 100000 } 99991 .. 99999));
my @ffrac = sort { $a <=> $b } uniq ((map { $_ / 100 } 0 .. 99), (map { $_ / 1000 } 901 .. 989));

my $out_beta = "time_to_10k_beta.csv";
my $out_gamma = "time_to_10k_gamma.csv";

system("echo 'beta t' > $out_beta");
system("echo 'gamma t' > $out_gamma");

for (my $i0 = 0; $i0 < scalar(@seed); ++$i0)
{
  for (my $i1 = 0; $i1 < scalar(@beta); ++$i1)
  {
    my $name = "beta$beta[$i1]_ffrac0_s$seed[$i0]";
    if (-e "output/$name.txt")
    {
      system("grep 'frame 1' output/$name.txt | awk -F[=,] '{print $beta[$i1],\$3}' >> $out_beta");
    }
  }

  for (my $i2 = 0; $i2 < scalar(@ffrac); ++$i2)
  {
    my $name = "beta0_ffrac$ffrac[$i2]_s$seed[$i0]";
    if (-e "output/$name.txt")
    {
      system("grep 'frame 1' output/$name.txt | awk -F[=,] '{print $ffrac[$i2],\$3}' >> $out_gamma");
    }
  }
}
