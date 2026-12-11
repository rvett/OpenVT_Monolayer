#!/bin/bash

GCC=g++-15
$GCC -O3 -o polyhoop_11cells polyhoop_11cells.cpp
$GCC -O3 -o polyhoop_11+10cells polyhoop_11+10cells.cpp
$GCC -O3 -o extract_data extract_data.cpp

for s in 11cells 11+10cells; do
  echo $s
  ./polyhoop_$s ensemble_$s.off data_$s > output_$s.txt
  filename=$s.csv
  h="t,w11"
  if [ "$s" = "11+10cells" ]; then
    h="$h,w21"
  fi
  echo $h > $filename
  for i in $(seq 0 1000); do
    izp=`printf "%06d" $i`
    f=data_$s/frame$izp.vtp
    if [ -f $f ]; then
      csv=${f%.vtp}.csv
      ./extract_data $f > $csv
      t=`tail -n+$((i+1)) output_$s.txt | head -n1 | awk -F'[,=]' '{print $3}'`
      w=""
      if [ "$s" = "11+10cells" ]; then
        w=`awk 'NR == 7 {x0 = $1} NR == 17 {x1 = $1} END {print x1 - x0}' $csv`,
      fi
      w=$w`awk 'NR == 2 {x0 = $1} {x1 = $1} END {print x1 - x0}' $csv`
      echo "$t,$w" >> $filename
    fi
  done
done
