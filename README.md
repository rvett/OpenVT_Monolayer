# OpenVT_Monolayer

Source code for [PolyHoop](https://github.com/rvett/PolyHoop) & [TinyDEM](https://github.com/rvett/TinyDEM) for the monolayer growth reference model of [OpenVT](https://openvt.org)

<kbd><img src="PolyHoop/image.jpg" alt="PolyHoop" height="200"></kbd> <kbd><img src="TinyDEM/image.jpg" alt="TinyDEM" border="1" height="200"></kbd>

## Contents

* [**PolyHoop**](#PolyHoop)
* [**TinyDEM**](#TinyDEM)

## Software license

See [LICENSE](LICENSE).

## Installation & system requirements

Both programs require a C++ compiler compatible with the C++11 standard and the OpenMP 3.1 specification (such as GCC 4.8.1 or newer) on a Unix-like system. No further dependencies apply. Consult the respective publications for instructions on compilation, usage, and postprocessing/visualization.

Perl and shell scripts to reproduce the simulations are provided for each framework in their respective subfolders. While TinyDEM batch simulations are fast enough to run on a local multicore machine, PolyHoop batch simulations are computationally more demanding and are therefore launched on a cluster computer managed by [Slurm](https://slurm.schedmd.com).

Parameter optimization in the 1D relaxation scenario was performed using [MATLAB](https://mathworks.com/products/matlab.html) 2025b. Corresponding `*.m` files are provided in the respective subfolders.

## PolyHoop

This source code is based on a standalone C++ implementation of soft cellular dynamics as detailed in:

**PolyHoop: Soft particle and tissue dynamics with topological transitions**  
Roman Vetter, Steve V. M. Runser, Dagmar Iber  
*Computer Physics Communications* 299, 109128 (2024)  
<https://doi.org/10.1016/j.cpc.2024.109128>

The source code was modified from the original version essentially in the following ways:
* The cell division axis was changed from the longest principal axis to a randomly oriented axis.
* The reference cell area of daughter cells was set to exactly half their mother's.
* The distribution of the area at which cells divide was changed from lognormal to normal.
* Free-surface-based growth inhibition was added.
* Each cell's reference area $A^\ast_i$ was extended by an additive term $(\Gamma/k_\text{a})\sqrt{\pi/A^\ast_i}$ to eliminate compression from membrane tension (which would alter compression-based growth inhibition). $\Gamma$ is the cell boundary tension (called $\gamma$ in the original paper).
* Command-line arguments were added to override simulation parameters.
* Output was extended to include the cell centroids, the relative compressed area $a_i$, and the free surface fraction $f_i$.
* For the 1D relaxation scenario, a bit of machinery was added to print the tissue width, control initial compression and equilibration, release, confinement to a horizontal channel, termination etc.

## TinyDEM

This source code is based on a standalone C++ implementation of the discrete element method in:

**TinyDEM: Minimal open granular DEM code with sliding, rolling and twisting friction**  
Roman Vetter  
*Computer Physics Communications* 320, 109942 (2026)  
<https://doi.org/10.1016/j.cpc.2025.109942>

The source code was modified from the original version essentially in the following ways:
* Cell radius growth to a maximum value of $R_\text{div} = \sqrt{A_\text{max}/\pi}$ with normally distributed $A_\text{max}$ was added.
* The two modes of growth inhibition were added.
* Cell division was implemented: As $R_i\geq R_{\text{div},i}$, cells are divided with a random axis perpendicular to $z$, which restricts the monolayer simulation to the $xy$ plane. The radius of the two daughters is set to the mother's radius divided by $\sqrt{2}$ to preserve the area, and they are placed such that they just touch each other but possibly overlap with other nearby cells.
* Command-line arguments were added to override simulation parameters.
* Output was extended to also print $R_{\text{div},i}$, $a_i$, $f_i$, and the number of neighbors for each cell.
* For the 1D relaxation scenario, a bit of machinery was added to print the tissue width etc.