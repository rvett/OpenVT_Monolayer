// TinyDEM extended for tissue growth
// Copyright (c) 2025-2026 Roman Vetter
// vetterro@ethz.ch
// ETH Zurich

#include "tinydem.hpp"

constexpr real Rmin = 1; // [L] minimum particle radius
constexpr real Rmesh [] = {0}; // [L] list of mesh radii (length must match number of indices in mesh file)

real rho = 1e3; // [M/L^3] mass density
real E = 1791690; // [M/LT^2] Young's modulus
constexpr real nu = 0.5; // [-] Poisson's ratio
real en = 1; // [-] coefficient of normal restitution
constexpr real mus = 0; // [-] Coulomb friction coefficient for sliding
constexpr real mur = 0; // [-] Coulomb friction coefficient for rolling
constexpr real mut = 0; // [-] Coulomb friction coefficient for twisting
real eta = 2432.9; // [M/LT] dynamic viscosity for drag

constexpr Point v0 = {0,0,0}; // [L/T] initial linear velocity
constexpr Point w0 = {0,0,0}; // [1/T] initial angular velocity
constexpr Point g = {0,0,0}; // [L/T^2] external acceleration (gravity etc.)

real dt = Rmin * std::sqrt(rho * (1 - nu*nu) / E); // [T] time step
std::size_t Nmax = 10000; // [-] maximum number of particles
std::size_t Nframes = 1000; // [-] number of output frames
std::size_t Nsteps = 1; // [-] number of time steps between frames

// monolayer parameters
real Amax_mu = 2 * M_PI; // [L^2] mean division area
real Amax_CV = 0.2; // [-] coefficient of variation of division area
real growth = 0; // [L^2/T] linear area growth rate
real beta = 0; // [-] minimum area fraction for growth
real ffrac = 0; // [-] minimum free surface fraction for growth
unsigned int seed = 0; // random seed

std::normal_distribution<> Amax_dist(Amax_mu, Amax_CV * Amax_mu); // division area distribution

// add linear and angular accelerations from collisions
void collision(const Point& xi, const Point& xj, const Point& vi, const Point& vj, const Point& wi, const Point& wj, const real Ri, real Rj,
               Point& ai, Point& aj, Point& alphai, Point& alphaj, std::list<Contact>& contacts, const std::size_t j, const bool is_mesh)
{
  const Point x = xi - xj; // distance vector from center to center
  const real x2 = x * x; // squared distance
  const real Rsum = Ri + Rj;
  if (x2 < Rsum * Rsum) // do the objects overlap?
  {
    const real d = std::sqrt(x2); // distance from center to center
    const Point n = 1 / d * x; // normal vector
    const real depth = Rsum - d; // depth of overlap

    // mesh elements are treated as flat walls
    if (is_mesh)
      Rj = std::numeric_limits<real>::infinity();

    // radii, masses, moments of inertia
    const real ri = Ri - depth / 2; // radius of object i to contact point
    const real rj = Rj - depth / 2; // radius of object j to contact point
    const real R  = 1 / (1 / Ri + 1 / Rj); // effective radius
    const real mi = 4 * M_PI / 3 * rho * Ri * Ri * Ri; // mass of object i
    const real mj = 4 * M_PI / 3 * rho * Rj * Rj * Rj; // mass of object j
    const real m  = 1 / (1 / mi + 1 / mj); // effective mass
    const real Ii = 2 * mi * Ri * Ri / 5; // moment of inertia of object i
    const real Ij = 2 * mj * Rj * Rj / 5; // moment of inertia of object j

    // stiffness, damping and friction coefficients
    const real a  = std::sqrt(R * depth); // contact radius
    const real kn = 4 * E / (6 * (1 - nu*nu)) * (1 + is_mesh) * a; // normal spring coefficient
    const real ks = 2 * E / ((2 - nu) * (1 + nu)) * (1 + is_mesh) * a; // shearing spring coefficient
    const real kr = kn; // rolling spring coefficient
    const real kt = ks; // twisting spring coefficient
    const real cn = std::sqrt(5 * m * kn) / std::sqrt(1 + std::pow(M_PI / std::log(en), 2)); // normal damping coefficient
    const real cs = std::sqrt((1 - nu) / (10 * (2 - nu))) * cn; // shearing damping coefficient
    const real cr = cn; // rolling damping coefficient
    const real ct = cs; // twisting damping coefficient

    // relative linear and angular velocity
    const Point v  = vi - vj + n.cross(ri * wi + (is_mesh ? 0 : rj) * wj); // relative velocity at contact point
    const Point vn = (v * n) * n; // normal velocity
    const Point vs = v - vn; // sliding velocity
    const Point w  = wi - wj; // relative angular velocity
    const Point vr = 1 / (1 / ri + 1 / rj) * w.cross(n); // rolling velocity
    const real  vt = R * (w * n); // twisting velocity

    // determine the contact data to use
    const auto cend = contacts.end();
    const auto it = std::find_if(contacts.begin(), cend, [j](const Contact& c){ return c.j == j; }); // locate existing contact entry
    Contact& c = it == cend ? *contacts.insert(cend, {j, {0,0,0}, {0,0,0}, 0, true}) : *it; // add a new one if none was found, otherwise use existing entry
    c.psi = true; // flag it as active so it won't be removed

    // project sliding and rolling friction springs onto current tangent plane
    const real us_before = c.us.length();
    const real ur_before = c.ur.length();
    c.us.add(-(c.us * n), n); // subtract normal component from shear displacement
    c.ur.add(-(c.ur * n), n); // subtract normal component from rolling displacement
    const real us_after = c.us.length();
    const real ur_after = c.ur.length();
    if (us_after > 0) c.us = us_before / us_after * c.us; // rescale shear displacement to the previous length
    if (ur_after > 0) c.ur = ur_before / ur_after * c.ur; // rescale rolling displacement to the previous length

    // forces
    const Point fn = kn * depth * n - cn * vn; // normal force
    Point fs = -ks * c.us - cs * vs; // shear/sliding resistance
    Point fr = -kr * c.ur - cr * vr; // rolling resistance
    real  ft = -kt * c.ut - ct * vt; // twisting resistance

    // forward Euler step for static friction springs
    c.us.add(dt, vs);
    c.ur.add(dt, vr);
    c.ut += dt * vt;

    // Coulomb's law
    const real fn_norm = fn.length();
    const real fs_norm = fs.length();
    const real fr_norm = fr.length();
    const real ft_norm = std::abs(ft);
    if (fs_norm > mus * fn_norm) // dynamic sliding?
    {
      fs = mus * fn_norm / fs_norm * fs; // clip sliding force
      c.us = -1 / ks * (fs + cs * vs); // set shear displacement to match sliding resistance
    }
    if (fr_norm > mur * fn_norm) // dynamic rolling?
    {
      fr = mur * fn_norm / fr_norm * fr; // clip rolling force
      c.ur = -1 / kr * (fr + cr * vr); // set rolling displacement to match rolling resistance
    }
    if (ft_norm > mut * fn_norm) // dynamic twisting?
    {
      ft = mut * fn_norm / ft_norm * ft; // clip twisting force
      c.ut = -1 / kt * (ft + ct * vt); // set twisting displacement to match twisting resistance
    }

    // sliding, rolling and twisting torques
    const Point taus = ri * fs.cross(n);
    const Point taur = R * n.cross(fr);
    const Point taut = ft * R * n;

    // apply the forces and torques to both objects except static mesh elements
    ai.add(1 / mi, fn + fs);
    alphai.add(1 / Ii, taus + taur + taut);
    if (!is_mesh)
    {
      aj.add(-1 / mj, fn + fs);
      alphaj.add(-1 / Ij, -(rj/ri) * taus + taur + taut);
    }
  }
}

// make a step forward in time
void Ensemble::step()
{
  // division
  const std::size_t Np = p.size();
  for (std::size_t i = 0; i < Np; ++i)
  {
    if (p[i].R >= p[i].Rdiv)
    {
      // use a random cell division axis
      const double angle = 2 * M_PI * uni_dist(rng);
      const Point axis = {std::cos(angle), std::sin(angle), 0};

      p[i].R /= std::sqrt(2);
      p[i].Rdiv = std::sqrt(Amax_dist(rng) / M_PI);
      const Point dx = p[i].R * axis;
      p[i].x = p[i].x - dx;
      p.push_back({p[i].R, std::sqrt(Amax_dist(rng) / M_PI), p[i].x + 2 * dx, p[i].v, {0,0,0}, w0, {0,0,0}, {1, {0,0,0}}, invalid, {}, 0, 0, 0});
    }
  }

  boxes(); // place all particles into boxes

  // compute all accelerations other than from collisions
  #pragma omp parallel for
  for (std::size_t i = 0; i < p.size(); ++i)
  {
    const real c = 9 * eta / (2 * rho * p[i].R * p[i].R); // linear Stokes drag rate
    const real gam = 10 * c / 3; // angular Stokes drag rate
    p[i].a = g - c * p[i].v; // external acceleration (gravity etc.) and linear viscous damping
    p[i].alpha = -gam * p[i].w; // angular viscous damping
  }

  // particle-mesh collisions
  #pragma omp parallel for
  for (std::size_t j = 0; j < mesh.f.size(); ++j)
  {
    // check all particles in cells overlapping with bounding box of this mesh element, +/- 1 cell
    Index cmin(mesh.f[j].box.xmin - box.xmin, bs); // cell index of lower box corner
    Index cmax(mesh.f[j].box.xmax - box.xmin, bs); // cell index of upper box corner
    Index ci; // cell index of particle i
    for (ci.x = std::max(cmin.x, 1l) - 1; ci.x <= cmax.x + 1 && ci.x < Nc.x; ++ci.x)
      for (ci.y = std::max(cmin.y, 1l) - 1; ci.y <= cmax.y + 1 && ci.y < Nc.y; ++ci.y)
        for (ci.z = std::max(cmin.z, 1l) - 1; ci.z <= cmax.z + 1 && ci.z < Nc.z; ++ci.z)
          for (std::size_t i = first[ci.global(Nc)]; i != invalid; i = p[i].next) // loop over all particles in this cell
            collision(p[i].x, mesh.closest(p[i].x, j), p[i].v, {0,0,0}, p[i].w, {0,0,0}, p[i].R, mesh.f[j].R, p[i].a, p[i].a, p[i].alpha, p[i].alpha, p[i].c, -j, true);
  }

  // particle-particle collisions
  #pragma omp parallel for
  for (std::size_t i = 0; i < p.size(); ++i)
  {
    const Index ci(p[i].x - box.xmin, bs); // cell index of particle i
    Index cj; // cell index of the other particle j
    for (cj.x = std::max(ci.x, 1l) - 1; cj.x <= ci.x + 1 && cj.x < Nc.x; ++cj.x) // loop over local Moore neighborhood (up to 27 cells)
      for (cj.y = std::max(ci.y, 1l) - 1; cj.y <= ci.y + 1 && cj.y < Nc.y; ++cj.y)
        for (cj.z = std::max(ci.z, 1l) - 1; cj.z <= ci.z + 1 && cj.z < Nc.z; ++cj.z)
          for (std::size_t j = first[cj.global(Nc)]; j != invalid; j = p[j].next) // loop over all particles in this cell
            if (i < j) // test each particle pair only once
              collision(p[i].x, p[j].x, p[i].v, p[j].v, p[i].w, p[j].w, p[i].R, p[j].R, p[i].a, p[j].a, p[i].alpha, p[j].alpha, p[i].c, j, false);

    // remove contact data for collisions that have ended and reset the flag of all others for the next iteration
    p[i].c.remove_if([](Contact& c){ return c.psi = !c.psi; });
  }

  // time integration (semi-implicity Euler method for translation, SPIRAL for rotation)
  #pragma omp parallel for
  for (std::size_t i = 0; i < p.size(); ++i)
  {
    p[i].v.add(dt, p[i].a); // new velocity
    p[i].x.add(dt, p[i].v); // new position
    p[i].q.update(dt, p[i].w, p[i].alpha); // update quaternion before angular velocity
    p[i].w.add(dt, p[i].alpha); // new angular velocity
  }
  t += dt; // advance the time

  // determine contact inhibition
  boxes(); // place all particles into boxes
  #pragma omp parallel for
  for (std::size_t i = 0; i < p.size(); ++i)
  {
    p[i].n = 0; // reset neighbor number
    p[i].CIa = p[i].CIf = 0; // reset contact inhibition parameters
    const Index ci(p[i].x - box.xmin, bs); // cell index of particle i
    Index cj; // cell index of the other particle j
    for (cj.x = std::max(ci.x, 1l) - 1; cj.x <= ci.x + 1 && cj.x < Nc.x; ++cj.x) // loop over local Moore neighborhood (up to 27 cells)
      for (cj.y = std::max(ci.y, 1l) - 1; cj.y <= ci.y + 1 && cj.y < Nc.y; ++cj.y)
        for (cj.z = std::max(ci.z, 1l) - 1; cj.z <= ci.z + 1 && cj.z < Nc.z; ++cj.z)
          for (std::size_t j = first[cj.global(Nc)]; j != invalid; j = p[j].next) // loop over all particles in this cell
            if (i != j)
            {
              const Point x = p[i].x - p[j].x; // distance vector from center to center
              const real x2 = x * x; // squared distance
              const real Rsum = p[i].R + p[j].R;
              if (x2 < Rsum * Rsum) // do the objects overlap?
              {
                ++p[i].n;
                const real phi = (x2 + p[i].R * p[i].R - p[j].R * p[j].R) / (2 * std::sqrt(x2) * p[i].R);
                const real s = std::sqrt(1 - phi * phi);
                p[i].CIa += std::acos(phi) - phi * s;
                p[i].CIf += s;
              }
            }
    p[i].CIa = std::max(1 - p[i].CIa / M_PI, 0.);
    p[i].CIf = std::max(1 - p[i].CIf / M_PI, 0.);
  }

  // growth, depending on contact inhibition type
  #pragma omp parallel for
  for (std::size_t i = 0; i < p.size(); ++i)
    if (p[i].CIa >= beta && p[i].CIf >= ffrac)
      p[i].R += growth / (2 * M_PI * p[i].R) * dt; // area growth rate transformed to a radius growth rate
}

int main(int argc, char** argv)
{
  std::string mfile  = (argc > 1 ? argv[1] : ""); // optional mesh file (Object File Format)
  std::string pfile  = (argc > 2 ? argv[2] : ""); // optional particle input file (CSV file in same format as output)
  std::string outdir = (argc > 3 ? argv[3] : "data"); // output directory

  if (argc > 4) rho = std::atof(argv[4]);
  if (argc > 5) E = std::atof(argv[5]);
  if (argc > 6) en = std::atof(argv[6]);
  if (argc > 7) eta = std::atof(argv[7]);

  if (argc > 8) Nmax = std::atoi(argv[8]);
  if (argc > 9) Nframes = std::atoi(argv[9]);
  if (argc > 10) Nsteps = std::atoi(argv[10]);

  if (argc > 11) Amax_mu = std::atof(argv[11]);
  if (argc > 12) Amax_CV = std::atof(argv[12]);
  if (argc > 13) growth = std::atof(argv[13]);
  if (argc > 14) beta = std::atof(argv[14]);
  if (argc > 15) ffrac = std::atof(argv[15]);
  if (argc > 16) seed = std::atoi(argv[16]);

  dt = Rmin * std::sqrt(rho * (1 - nu*nu) / E);

  Amax_dist.param(std::normal_distribution<double>::param_type(Amax_mu, Amax_CV * Amax_mu));
  std::seed_seq seq{seed, seed ^ 0x9e3779b9, seed << 6, seed >> 2};
  rng.seed(seq);

  Mesh mesh(mfile, Rmesh); // generate mesh
  Ensemble ensemble(pfile, mesh); // generate particle ensemble

  for (std::size_t i = 0; i < ensemble.p.size(); ++i)
    ensemble.p[i].Rdiv = std::sqrt(Amax_dist(rng) / M_PI);

  // print the tissue width over time
  if (ensemble.p.size() == 21)
  {
    const Point& c1  = ensemble.p[ 0].x;
    const Point& c6  = ensemble.p[ 5].x;
    const Point& c16 = ensemble.p[15].x;
    const Point& c21 = ensemble.p[20].x;
    const double w11 = (c16.x - c6.x) / 2; // in cell diameters
    const double w21 = (c21.x - c1.x) / 2; // in cell diameters
    std::cout << ensemble.t << " " << w11 << " " << w21 << std::endl;
  }
  else
  {
    const Point& c1  = ensemble.p[ 0].x;
    const Point& c11 = ensemble.p[10].x;
    const double w11 = (c11.x - c1.x) / 2; // in cell diameters
    std::cout << ensemble.t << " " << w11 << std::endl;
  }

  if (!outdir.empty())
    ensemble.output(outdir, 0); // print initial state
  for (std::size_t f = 1; f <= Nframes; ++f)
  {
    for (std::size_t s = 0; s < Nsteps; ++s)
      ensemble.step(); // make a step forward in time

    if (!outdir.empty())
      ensemble.output(outdir, f); // print a frame

    // print the tissue width over time
    if (ensemble.p.size() == 21)
    {
      const Point& c1  = ensemble.p[ 0].x;
      const Point& c6  = ensemble.p[ 5].x;
      const Point& c16 = ensemble.p[15].x;
      const Point& c21 = ensemble.p[20].x;
      const double w11 = (c16.x - c6.x) / 2; // in cell diameters
      const double w21 = (c21.x - c1.x) / 2; // in cell diameters
      std::cout << ensemble.t << " " << w11 << " " << w21 << std::endl;

      if (ensemble.t >= 10)
        return 0; // abort early if enough has been simulated
    }
    else
    {
      const Point& c1  = ensemble.p[ 0].x;
      const Point& c11 = ensemble.p[10].x;
      const double w11 = (c11.x - c1.x) / 2; // in cell diameters
      std::cout << ensemble.t << " " << w11 << std::endl;

      if (w11 >= 10.5 || ensemble.t >= 5)
        return 0; // abort early if enough has been simulated
    }
  }
}
