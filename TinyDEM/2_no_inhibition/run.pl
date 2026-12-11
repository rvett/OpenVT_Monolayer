#!/usr/bin/perl

use strict;
use warnings;
use Math::Trig;
use Parallel::ForkManager;

my $rho = 1e3;
my $E = 1791690;
my $en = 1;
my $eta = 2432.9;

my $Nmax = 1000;
my $Nframes = 500;
my $Nsteps = 20;

my $Amax_mu = 2 * pi;
my $growth = pi / 5;
my $beta = 0;
my $gamma = 0;

my $Nruns = 100;
my @mode = ("stochastic", "deterministic");
my @Amax_CV = (0.2, 0);

mkdir("data");

my $pm = Parallel::ForkManager->new(16);

for (my $i = 1; $i <= $Nruns; ++$i)
{
  for (my $j = 0; $j < scalar(@mode); ++$j)
  {
    $pm->start and next;
    my $name = "$mode[$j]$i";
    print "$name\n";
    mkdir("data/$name");
    system("./tinydem '' initial.csv data/$name $rho $E $en $eta $Nmax $Nframes $Nsteps $Amax_mu $Amax_CV[$j] $growth $beta $gamma $i > data/$name/output.txt");
    $pm->finish;
  }
}

$pm->wait_all_children();
