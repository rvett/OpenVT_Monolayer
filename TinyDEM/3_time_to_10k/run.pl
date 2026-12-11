#!/usr/bin/perl

use strict;
use warnings;
use Math::Trig;
use List::Util qw(uniq);
use Parallel::ForkManager;

mkdir("output");

my @seed = (0);
my @beta = sort ((map { $_ / 10 } 0 .. 9), (map { $_ / 100 } 91 .. 99), (map { $_ / 1000 } 991 .. 999), (map { $_ / 10000 } 9991 .. 9999), (map { $_ / 100000 } 99991 .. 99999));
my @ffrac = sort uniq ((map { $_ / 100 } 0 .. 99), (map { $_ / 1000 } 901 .. 989));

my $rho = 1e3;
my $E = 1791690;
my $en = 1;
my $eta = 2432.9;

my $Nmax = 10000;
my $Nframes = 500;
my $Nsteps = 20;

my $Amax_mu = 2 * pi;
my $Amax_CV = 0.2;
my $growth = pi / 5;

my $Njump = 10000; # number of time steps between frames

my $nthreads = 4;

my $pm = Parallel::ForkManager->new(8);

for (my $i0 = 0; $i0 < scalar(@seed); ++$i0)
{
  for (my $i1 = 0; $i1 < scalar(@beta); ++$i1)
  {
    my $name = "beta$beta[$i1]_ffrac0_s$seed[$i0]";
    if (! -e "data/$name/particles000001.csv")
    {
      $pm->start and next;
      print("$name\n");
      my $s = scalar(@beta) * $seed[$i0] + $i1;
      system("OMP_NUM_THREADS=$nthreads ./tinydem '' initial.csv data/$name $rho $E $en $eta $Nmax $Nframes $Nsteps $Amax_mu $Amax_CV $growth $beta[$i1] 0 $s $Njump > output/$name.txt");
      $pm->finish;
    }
  }

  for (my $i2 = 0; $i2 < scalar(@ffrac); ++$i2)
  {
    my $name = "beta0_ffrac$ffrac[$i2]_s$seed[$i0]";
    if (! -e "data/$name/particles000001.csv")
    {
      $pm->start and next;
      print("$name\n");
      my $s = scalar(@ffrac) * $seed[$i0] + $i2;
      system("OMP_NUM_THREADS=$nthreads ./tinydem '' initial.csv data/$name $rho $E $en $eta $Nmax $Nframes $Nsteps $Amax_mu $Amax_CV $growth 0 $ffrac[$i2] $s $Njump > output/$name.txt");
      $pm->finish;
    }
  }
}

$pm->wait_all_children();
