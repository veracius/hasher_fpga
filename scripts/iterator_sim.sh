#!/bin/bash

projectTopDir=$(pwd)
mkdir sim_work
mkdir ./sim_work/iterator_sim
cp ./vec/1_hashes.txt $projectTopDir/sim_work/iterator_sim/1_hashes.txt
cp ./vec/2_msgSchedule.txt $projectTopDir/sim_work/iterator_sim/2_msgSchedule.txt
cp ./vec/2_varsinit.txt $projectTopDir/sim_work/iterator_sim/2_varsinit.txt
cp ./vec/3_hashout.txt $projectTopDir/sim_work/iterator_sim/3_hashout.txt

cd ./sim_work/iterator_sim
xvlog -sv $projectTopDir/rtl/sha_pkg.sv
xvlog -sv $projectTopDir/rtl/iterator.sv
xvlog  $projectTopDir/tb/iterator_tb.v
xelab -debug typical iterator_tb -s iterator_sim -timescale 1ns/100ps
xsim iterator_sim -gui -t $projectTopDir/tb/iterator_wave.tcl
