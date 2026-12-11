#include <iostream>
#include <fstream>
#include <sstream>
#include <string>
#include <vector>
#include <cmath>

struct Cell
{
  double x, y;
  double A, A0;
  double f;
};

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
    std::cerr << "Error: Unable to open file " << argv[1] << "!\n";
    return 2;
  }
  
  std::vector<Cell> cells;
  
  for (std::string line; std::getline(f, line); )
  {
    std::size_t pos = line.find("NumberOfPolys");
    if (pos != std::string::npos)
    {
      std::istringstream iss(line);
      iss.seekg(pos+15);
      std::size_t N;
      iss >> N;
      cells.resize(N);
    }
    if (line.find("Name=\"centroid\"") != std::string::npos)
    {
      std::getline(f, line);
      std::istringstream iss(line);
      double z;
      for (auto& c : cells)
        iss >> c.x >> c.y >> z;
    }
    else if (line.find("Name=\"area\"") != std::string::npos)
    {
      std::getline(f, line);
      std::istringstream iss(line);
      for (auto& c : cells)
        iss >> c.A;
    }
    else if (line.find("Name=\"area0\"") != std::string::npos)
    {
      std::getline(f, line);
      std::istringstream iss(line);
      for (auto& c : cells)
        iss >> c.A0;
    }
    else if (line.find("Name=\"free\"") != std::string::npos)
    {
      std::getline(f, line);
      std::istringstream iss(line);
      for (auto& c : cells)
        iss >> c.f;
    }
  }
  
  f.close();
  
  // print data
  std::cout << "x,y,r,a,f\n";
  for (auto& c : cells)
    std::cout << c.x << "," << c.y << "," << std::sqrt(c.A/M_PI) << "," << c.A / c.A0 << "," << c.f << "\n";

  return 0;
}
