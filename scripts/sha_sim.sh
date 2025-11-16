#!/bin/bash

projectTopDir=$(pwd)
mkdir sim_work
mkdir ./sim_work/sha_sim
cp ./vec/1_blocks.txt $projectTopDir/sim_work/sha_sim/1_blocks.txt
cp ./vec/1_hashes.txt $projectTopDir/sim_work/sha_sim/1_hashes.txt
cp ./vec/3_hashout.txt $projectTopDir/sim_work/sha_sim/3_hashout.txt

cd ./sim_work/sha_sim
xvlog -sv $projectTopDir/rtl/sha_pkg.sv
xvlog -sv $projectTopDir/rtl/scheduler.sv
xvlog -sv $projectTopDir/rtl/iterator.sv

xvlog $projectTopDir/rtl/sha.v
xvlog $projectTopDir/tb/sha_tb.v
xelab -debug typical sha_tb -s sha_sim -timescale 1ns/100ps
xsim sha_sim -gui -t $projectTopDir/tb/sha_wave.tcl
