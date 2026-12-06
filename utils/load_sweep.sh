#!/bin/sh
# DAT575: run BookSim in throughput mode at each offered load in LOADS.
#
# Usage (from booksim2/):
#   LC_ALL=C LOADS="0.1 0.2 0.3" utils/load_sweep.sh src/booksim <config> [<parameters>] > <name>.log
#
# Every run uses sim_type=throughput, so it is measured even past saturation,
# where sweep.sh (latency mode) stops. The output has the same format as
# sweep.sh: BookSim's output with its "results:" lines, and status lines that
# start with "SWEEP: ". read_stats.py plots it.

if [ "${1}" = "" ]
then
    echo "SWEEP: Please specify a simulator executable as the first parameter."
    exit 1
fi
if [ "${LOADS}" = "" ]
then
    echo "SWEEP: Please set LOADS, e.g. LOADS=\"0.1 0.2 0.3\"."
    exit 1
fi

sim=${1}
shift

for inj in ${LOADS}
do
    echo "SWEEP: Simulating for injection rate ${inj}..."
    ${sim} "$@" sim_type=throughput print_csv_results=1 injection_rate=${inj} \
        | tee ${sim}.${$}.log
    if grep -q "results:" ${sim}.${$}.log
    then
        echo "SWEEP: Simulation run succeeded."
    else
        echo "SWEEP: Simulation run failed."
    fi
    rm ${sim}.${$}.log
done

echo "SWEEP: Load sweep complete."
