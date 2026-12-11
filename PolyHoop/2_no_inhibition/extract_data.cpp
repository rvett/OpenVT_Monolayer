#include <iostream>
#include <fstream>
#include <sstream>
#include <string>
#include <vector>
#include <cmath>

struct Polygon
{
  double x, y, A, A0, f;
};

std::vector<Polygon> polygons;

int main(int argc, char** argv)
{
  if (argc != 2)
  {
    std::cerr << "Usage: " << argv[0] << " frame.vtp\n";
    return 1;
  }
  
  std::ifstream f(argv[1]);
  if (!f.is_open())
  {
    std::cerr << "Error: Unable to read file " << argv[1] << "!\n";
    return 2;
  }
  
  for (std::string line; std::getline(f, line); )
  {
    std::size_t pos = line.find("NumberOfPolys");
    if (pos != std::string::npos)
    {
      std::istringstream iss(line);
      iss.seekg(pos + 15);
      std::size_t N;
      iss >> N;
      polygons.resize(N);
    }
    else if (line.find("Name=\"centroid\"") != std::string::npos)
    {
      double z;
      for (auto& p : polygons)
        f >> p.x >> p.y >> z;
    }
    else if (line.find("Name=\"area\"") != std::string::npos)
    {
      for (auto& p : polygons)
        f >> p.A;
    }
    else if (line.find("Name=\"area0\"") != std::string::npos)
    {
      for (auto& p : polygons)
        f >> p.A0;
    }
    else if (line.find("Name=\"free\"") != std::string::npos)
    {
      for (auto& p : polygons)
        f >> p.f;
    }
  }
  f.close();
  
  // print values
  for (auto& p : polygons)
    std::cout << p.x << "," << p.y << "," << std::sqrt(p.A0/M_PI) << "," << p.A / p.A0 << "," << p.f << "\n";

  return 0;
}
