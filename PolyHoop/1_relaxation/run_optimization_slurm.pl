#!/usr/bin/perl

use strict;
use warnings;

mkdir("output");

my $gam = 86.08342250072718116;
my $ka = 1856.66183677668277596;
my $kl = 112.04969761972813558;
my $cv = 2.45817960197931207;

my @range0 = (-0.4, -0.2, 0, 0.2, 0.4);
my @range1 = (-0.4, -0.2, 0, 0.2, 0.4);
my @range2 = (-0.4, -0.2, 0, 0.2, 0.4);
my @range3 = (-0.1, 0, 0.1);

for (my $i0 = 0; $i0 < scalar(@range0); ++$i0)
{
  for (my $i1 = 0; $i1 < scalar(@range1); ++$i1)
  {
    for (my $i2 = 0; $i2 < scalar(@range2); ++$i2)
    {
      for (my $i3 = 0; $i3 < scalar(@range3); ++$i3)
      {
        my $name = "${i0}_${i1}_${i2}_${i3}";
        print("$name\n");
        system("sbatch -J $name -t 02:00:00 --mem-per-cpu 4G -o output/$name.txt --wrap=\"matlab -batch \\\"optimize_parameters_slurm([$gam*10^$range0[$i0], $ka*10^$range1[$i1], $kl*10^$range2[$i2], $cv*10^$range3[$i3]])\\\"\"");
      }
    }
  }
}
