#!/usr/bin/perl

use strict;
use warnings;
use Math::Trig;
use List::Util qw(uniq);
use Parallel::ForkManager;

mkdir("output");

my @seed = (0..99);
my @beta  = (0.596061, 0.951651, 0.995420, 0.999388, 0.999807);
my @ffrac = (0.000948, 0.420152, 0.815637, 0.928493, 0.961702);
my @mult = (1.1, 2, 5, 10, 20);

my $rho = 1e3;
my $E = 1791690;
my $en = 1;
my $eta = 2432.9;

my $Nmax = 10000;
my $Nframes = 10000;
my $Nsteps_base = 20;

my $Amax_mu = 2 * pi;
my $Amax_CV = 0.2;
my $growth = pi / 5;

my $pm = Parallel::ForkManager->new(32);

for (my $i0 = 0; $i0 < scalar(@seed); ++$i0)
{
  for (my $i1 = 0; $i1 < scalar(@beta); ++$i1)
  {
    my $name = "beta$beta[$i1]_ffrac0_s$seed[$i0]";
    $pm->start and next;
    print("$name\n");
    my $Nsteps = $mult[$i1] * $Nsteps_base;
    my $s = scalar(@beta) * $seed[$i0] + $i1;
    system("./tinydem '' initial.csv data/$name $rho $E $en $eta $Nmax $Nframes $Nsteps $Amax_mu $Amax_CV $growth $beta[$i1] 0 $s > output/$name.txt");
    $pm->finish;
  }

  for (my $i2 = 0; $i2 < scalar(@ffrac); ++$i2)
  {
    my $name = "beta0_ffrac$ffrac[$i2]_s$seed[$i0]";
    $pm->start and next;
    print("$name\n");
    my $Nsteps = $mult[$i2] * $Nsteps_base;
    my $s = scalar(@ffrac) * $seed[$i0] + $i2;
    system("./tinydem '' initial.csv data/$name $rho $E $en $eta $Nmax $Nframes $Nsteps $Amax_mu $Amax_CV $growth 0 $ffrac[$i2] $s > output/$name.txt");
    $pm->finish;
  }
}

$pm->wait_all_children();
