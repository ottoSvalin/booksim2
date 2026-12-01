#!/bin/bash
sweep(){
  TRAFFIC=$1
  ROUTING=$2
  TOPOLOGY="lab2_mesh8x8"
  echo "Running traffic=$TRAFFIC"
  LC_ALL=C utils/sweep.sh src/booksim runfiles/$TOPOLOGY.cfg "traffic=$TRAFFIC" "routing_function=$ROUTING" > logs/task_c_sweep_"$TRAFFIC"_"$ROUTING"_"$TOPOLOGY".log
}

plot(){
  TRAFFIC=$1
  TOPOLOGY="lab2_mesh8x8"
  python3 utils/read_stats.py \
    logs/task_c_sweep_"$TRAFFIC"_dor_"$TOPOLOGY".log \
    logs/task_c_sweep_"$TRAFFIC"_escape_vc_random_"$TOPOLOGY".log \
    logs/task_c_sweep_"$TRAFFIC"_escape_vc_prio_credits_"$TOPOLOGY".log \
    --plot latency --out plots/task_c_sweep_"$TRAFFIC"_"$TOPOLOGY".png
}

run_flits(){
  TRAFFIC=$1
  ROUTING=$2
  INJECTION_RATE=$3
  TOPOLOGY="lab2_mesh8x8"
  src/booksim runfiles/$TOPOLOGY.cfg routing_function=$ROUTING \
    traffic=$TRAFFIC injection_rate=$INJECTION_RATE \
    sent_flits_out=logs/task_c_link_"$TRAFFIC"_"$INJECTION_RATE"_"$ROUTING"_"$TOPOLOGY".txt
}

run(){
  TRAFFIC=$1
  ROUTING=$2
  INJECTION_RATE=$3
  TOPOLOGY="lab2_mesh8x8"
  src/booksim runfiles/$TOPOLOGY.cfg routing_function=$ROUTING \
    traffic=$TRAFFIC injection_rate=$INJECTION_RATE \
    > logs/task_c_run_"$TRAFFIC"_"$INJECTION_RATE"_"$ROUTING"_"$TOPOLOGY".log
}

link_maps(){
  ROUTING=$1
  TOPOLOGY="lab2_mesh8x8"
  python3 utils/link_heatmap.py \
    plots/task_c_link_"$ROUTING"_"$TOPOLOGY".png \
    "$ROUTING, uniform, 0.15" \
    logs/task_c_link_uniform_0.15_"$ROUTING"_"$TOPOLOGY".txt \
    "$ROUTING, transpose, 0.12" \
    logs/task_c_link_transpose_0.12_"$ROUTING"_"$TOPOLOGY".txt \
    "$ROUTING, tornado, 0.12" \
    logs/task_c_link_tornado_0.12_"$ROUTING"_"$TOPOLOGY".txt \
    "$ROUTING, neighbor, 0.4" \
    logs/task_c_link_neighbor_0.4_"$ROUTING"_"$TOPOLOGY".txt
}

hop_count(){
  TRAFFIC=$1
  ROUTING=$2
  INJECTION_RATE=$3
  TOPOLOGY="lab2_mesh8x8"
  echo "[Hop count check] $ROUTING"
  grep -E -m 1 "Hops average" logs/task_c_run_"$TRAFFIC"_"$INJECTION_RATE"_"$ROUTING"_"$TOPOLOGY".log
}

check_deadlock(){
  TRAFFIC=$1
  ROUTING=$2
  INJECTION_RATE=$3
  TOPOLOGY="lab2_mesh8x8"
  echo "[Deadlock check] $ROUTING"
  grep -E -m 1 "Possible network deadlock" logs/task_c_run_"$TRAFFIC"_"$INJECTION_RATE"_"$ROUTING"_"$TOPOLOGY".log
}
echo "[ Checking hop count... ]"
run "uniform" "dor" 0.05 &
run "uniform" "escape_vc_random" 0.05 &
run "uniform" "escape_vc_prio_credits" 0.05 &
wait
hop_count "uniform" "dor" 0.05
hop_count "uniform" "escape_vc_random" 0.05
hop_count "uniform" "escape_vc_prio_credits" 0.05

echo "[ Checking for deadlocks... ]"
run "uniform" "escape_vc_random" 0.3 &
run "uniform" "escape_vc_prio_credits" 0.3 &
wait
check_deadlock "uniform" "escape_vc_random" 0.3
check_deadlock "uniform" "escape_vc_prio_credits" 0.3

echo "[ Running sweep for escape_vc_random... ]"
sweep "uniform"   "escape_vc_random" &
sweep "transpose" "escape_vc_random" &
sweep "tornado"   "escape_vc_random" &
sweep "neighbor"  "escape_vc_random" &
wait

echo "[ Running sweep for dor... ]"
sweep "uniform"   "dor" &
sweep "transpose" "dor" &
sweep "tornado"   "dor" &
sweep "neighbor"  "dor" &
wait

echo "[ Running sweep for escape_vc_prio_credits... ]"
sweep "uniform"   "escape_vc_prio_credits" &
sweep "transpose" "escape_vc_prio_credits" &
sweep "tornado"   "escape_vc_prio_credits" &
sweep "neighbor"  "escape_vc_prio_credits" &
wait

echo "[ Plotting latencies... ]"
plot "uniform" 
plot "transpose"
plot "tornado"
plot "neighbor"

echo "[ Running with set injection rates... ]"
run_flits "uniform"   "escape_vc_prio_credits" 0.15  & 
run_flits "transpose" "escape_vc_prio_credits" 0.12  &
run_flits "tornado"   "escape_vc_prio_credits" 0.12  &
run_flits "neighbor"  "escape_vc_prio_credits" 0.4   &
wait
link_maps "escape_vc_prio_credits"
