#!/bin/bash

echo t w11 > 11cells.csv
./tinydem '' initial_11cells.csv '' >> 11cells.csv

echo t w11 w21 > 11+10cells.csv
./tinydem '' initial_11+10cells.csv '' >> 11+10cells.csv
