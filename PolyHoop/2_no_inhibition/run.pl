#!/usr/bin/perl

use strict;
use warnings;

my $Nruns = 120;
my @mode = ("stochastic", "deterministic");
my @alpha_CV = (0.2, 0);

mkdir("data");

for (my $i = 1; $i <= $Nruns; ++$i)
{
  for (my $j = 0; $j < scalar(@mode); ++$j)
  {
    my $name = "$mode[$j]$i";
    mkdir("data/$name");
    system("sbatch -J $name -o data/$name/output.txt --wrap=\"./polyhoop ensemble.off data/$name $alpha_CV[$j] $i\"");
  }
}
