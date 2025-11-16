#!/bin/bash

projectTopDir=$(pwd)
mkdir sim_work
mkdir ./sim_work/sim_preprocessor
cp ./vec/message.txt $projectTopDir/sim_work/sim_preprocessor/message.txt
cp ./vec/1_blocks.txt $projectTopDir/sim_work/sim_preprocessor/1_blocks.txt
cd ./sim_work/sim_preprocessor
xvlog $projectTopDir/rtl/preprocessor.v
xvlog $projectTopDir/tb/preprocessor_tb.v
xelab -debug typical preprocessor_tb -s preprocessor_sim
xsim preprocessor_sim -gui -t $projectTopDir/tb/wave_preprocessor.tcl