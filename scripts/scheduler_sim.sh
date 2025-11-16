#!/bin/bash

projectTopDir=$(pwd)
mkdir sim_work
mkdir ./sim_work/scheduler_sim
cp ./vec/1_blocks.txt $projectTopDir/sim_work/scheduler_sim/1_blocks.txt
cp ./vec/2_msgSchedule.txt $projectTopDir/sim_work/scheduler_sim/2_msgSchedule.txt
cp ./vec/2_varsinit.txt $projectTopDir/sim_work/scheduler_sim/2_varsinit.txt
#cp ./rtl/sha_pkg.v $projectTopDir/sim_work/scheduler_sim/sha_pkg.v
cd ./sim_work/scheduler_sim
xvlog -sv $projectTopDir/rtl/sha_pkg.sv
xvlog -sv $projectTopDir/rtl/scheduler.sv
xvlog $projectTopDir/tb/scheduler_tb.v
xelab -debug typical scheduler_tb -s scheduler_sim -timescale 1ns/100ps
xsim scheduler_sim -gui -t $projectTopDir/tb/scheduler_wave.tcl