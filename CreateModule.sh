#!/bin/bash

#RTL file (verilog)
echo "//$1" >> ./rtl/$1.v
echo "" >> ./rtl/$1.v
echo "" >> ./rtl/$1.v

# Test Harness File (verilog
./CreateHarness.sh $1

#Necessary Scripts
#for Sim
echo "#!/bin/bash" >> ./scripts/$1_sim.sh
echo "" >> ./scripts/$1_sim.sh
echo "projectTopDir=\$(pwd)" >> ./scripts/$1_sim.sh
echo "mkdir sim_work" >> ./scripts/$1_sim.sh
echo "mkdir ./sim_work/$1_sim" >> ./scripts/$1_sim.sh
echo "cp ./vec/$1_vec.txt \$projectTopDir/sim_work/$1_sim/$1_vec.txt" >> ./scripts/$1_sim.sh
echo "cd ./sim_work/$1_sim" >> ./scripts/$1_sim.sh
echo "xvlog \$projectTopDir/rtl/$1.v" >> ./scripts/$1_sim.sh
echo "xvlog \$projectTopDir/tb/$1_tb.v" >> ./scripts/$1_sim.sh
echo "xelab -debug typical $1_tb -s $1_sim -timescale 1ns/100ps" >> ./scripts/$1_sim.sh
echo "xsim $1_sim -gui -t \$projectTopDir/tb/$1_wave.tcl" >> ./scripts/$1_sim.sh
chmod +x ./scripts/$1_sim.sh

#Wave Setup TCL script
echo "remove_wave [get_waves *]" >> ./tb/$1_wave.tcl
echo "add_wave -radix bin {{/$1_tb/clk}} {{/$1_tb/rst}}" >> ./tb/$1_wave.tcl
echo "add_wave -radix dec {{/$1_tb/clk_cnt}}" >> ./tb/$1_wave.tcl
echo "add_wave_divider $1_IO" >>./tb/$1_wave.tcl
echo "add_wave -radix hex {{/$1_tb/dataIn}} " >>./tb/$1_wave.tcl
echo "add_wave -radix hex {{/$1_tb/dataOut}} " >>./tb/$1_wave.tcl

echo "run all" >> ./tb/$1_wave.tcl
echo "save_wave_config {./$1_sim.wcfg}" >> ./tb/$1_wave.tcl


#echo "" >> ./tb/$1_wave.tcl
