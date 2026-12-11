#!/usr/bin/perl

use strict;
use warnings;
use Math::Trig;
use List::Util qw(uniq);

mkdir("data");
mkdir("output");

my @seed = (0);
my @beta = sort { $a <=> $b } uniq ((map { $_ / 100 } 0 .. 99), (map { $_ / 1000 } 991 .. 999), (map { $_ / 10000 } 9991 .. 9999));
my @ffrac = sort { $a <=> $b } uniq ((map { $_ / 100 } 0 .. 99), (map { $_ / 1000 } 901 .. 970));

my $nthreads = 4;

my $h = 0.05; # [L] edge thickness
my $lmin = $h; # [L] minimum edge length
my $lmax = 4 * $h; # [L] maximum edge length
my $alpha_mu = pi / 5; # [L^2/T] mean area growth rate
my $alpha_CV = 0; # [-] coefficient of variation of area growth rate
my $Amax_mu = 2 * pi; # [L^2] mean maximum area
my $Amax_CV = 0.2; # [-] coefficient of variation of maximum area
my $gam = 87.46837875077440572; # [L/T^2] line tension per vertex mass
my $ka = 1856.56675860902078057; # [1/(L^2*T^2)] area stiffness per vertex mass
my $kl = 114.68410642286458767; # [L/T^2] edge contractility stiffness per vertex mass
my $kr = 1e5; # [1/T^2] repulsion stiffness per vertex mass
my $cv = 2.44432256770277023; # [1/T] viscous damping rate
my $cc = 10 * $cv; # [1/T] collision damping rate
my $dt = 1e-3; # [T] time step

my $Nmax = 10000; # maximum number of polygons
my $Njump = 10000; # number of time steps between frames

for (my $i0 = 0; $i0 < scalar(@seed); ++$i0)
{
  for (my $i1 = 0; $i1 < scalar(@beta); ++$i1)
  {
    my $name = "beta$beta[$i1]_ffrac0_s$seed[$i0]";
    if (! -e "data/$name/frame000001.vtp") # if end file doesn't exist; allows repetition of failed or aborted simulations
    {
      print("$name\n");
      my $s = scalar(@beta) * $seed[$i0] + $i1;
      my $options = "ensemble.off data/$name $h $lmin $lmax 1 $alpha_mu $alpha_CV $beta[$i1] 0 $Amax_mu $Amax_CV $gam $ka $kl 0 $kr 0 0 0 0 0 0 0 0 $cv 0 $cc $dt 0 0 0 0 $s $Nmax $Njump";
      system("sbatch -J $name -t 5-00 --ntasks=1 --cpus-per-task=$nthreads -o output/$name.txt --wrap=\"OMP_NUM_THREADS=$nthreads ./polyhoop $options\"");
    }
  }

  for (my $i2 = 0; $i2 < scalar(@ffrac); ++$i2)
  {
    my $name = "beta0_ffrac$ffrac[$i2]_s$seed[$i0]";
    if (! -e "data/$name/frame000001.vtp") # if end file doesn't exist; allows repetition of failed or aborted simulations
    {
      print("$name\n");
      my $s = scalar(@ffrac) * $seed[$i0] + $i2;
      my $options = "ensemble.off data/$name $h $lmin $lmax 1 $alpha_mu $alpha_CV 0 0 $Amax_mu $Amax_CV $gam $ka $kl 0 $kr 0 0 0 0 0 0 0 0 $cv 0 $cc $dt 0 0 0 $ffrac[$i2] $s $Nmax $Njump";
      system("sbatch -J $name -t 5-00 --ntasks=1 --cpus-per-task=$nthreads -o output/$name.txt --wrap=\"OMP_NUM_THREADS=$nthreads ./polyhoop $options\"");
    }
  }
}
