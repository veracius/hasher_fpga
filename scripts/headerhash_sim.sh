#!/bin/bash

projectTopDir=$(pwd)
mkdir sim_work
mkdir ./sim_work/headerhash_sim
cp ./vec/headerhash_vec.txt $projectTopDir/sim_work/headerhash_sim/headerhash_vec.txt
cp ./vec/headerhash_truth.txt $projectTopDir/sim_work/headerhash_sim/headerhash_truth.txt
cp ./vec/blockheaders.txt $projectTopDir/sim_work/headerhash_sim/blockheaders.txt
cp ./vec/blockhashes.txt $projectTopDir/sim_work/headerhash_sim/blockhashes.txt

cd ./sim_work/headerhash_sim
xvlog -sv $projectTopDir/rtl/sha_pkg.sv
xvlog -sv $projectTopDir/rtl/scheduler.sv
xvlog -sv $projectTopDir/rtl/iterator.sv
xvlog $projectTopDir/rtl/preprocessor.v
xvlog $projectTopDir/rtl/sha.v
xvlog -sv $projectTopDir/rtl/headerhash.sv

xvlog $projectTopDir/tb/headerhash_tb.v
xelab -debug typical headerhash_tb -s headerhash_sim -timescale 1ns/100ps
xsim headerhash_sim -gui -t $projectTopDir/tb/headerhash_wave.tcl
