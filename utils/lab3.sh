
sweep_throughput(){
  NUM_VCS=$1
  VC_BUF_SIZE=$2
  TOPOLOGY="lab3_mesh8x8"
  LC_ALL=C LOADS="0.1 0.2 0.3 0.4 0.5 0.6 0.8" \
    utils/load_sweep.sh src/booksim runfiles/$TOPOLOGY.cfg \
    num_vcs=$NUM_VCS vc_buf_size=$VC_BUF_SIZE \
    > logs/task_a1_throughput_"$NUM_VCS"x"$VC_BUF_SIZE"_$TOPOLOGY.log
}
sweep_latency(){
  NUM_VCS=$1
  VC_BUF_SIZE=$2
  TOPOLOGY="lab3_mesh8x8"
  LC_ALL=C \
    utils/sweep.sh src/booksim runfiles/$TOPOLOGY.cfg \
    num_vcs=$NUM_VCS vc_buf_size=$VC_BUF_SIZE \
    > logs/task_a1_latency_"$NUM_VCS"x"$VC_BUF_SIZE"_$TOPOLOGY.log
}
plot_througput(){
  TOPOLOGY="lab3_mesh8x8"
  python3 utils/read_stats.py \
    logs/task_a1_throughput_1x32_$TOPOLOGY.log \
    logs/task_a1_throughput_2x16_$TOPOLOGY.log \
    logs/task_a1_throughput_4x8_$TOPOLOGY.log \
    logs/task_a1_throughput_8x4_$TOPOLOGY.log \
    logs/task_a1_throughput_16x2_$TOPOLOGY.log \
    --plot throughput --out plots/task_a1_throughput_$TOPOLOGY.png
}
plot_latency(){
  TOPOLOGY="lab3_mesh8x8"
  python3 utils/read_stats.py \
    logs/task_a1_latency_1x32_$TOPOLOGY.log \
    logs/task_a1_latency_2x16_$TOPOLOGY.log \
    logs/task_a1_latency_4x8_$TOPOLOGY.log \
    logs/task_a1_latency_8x4_$TOPOLOGY.log \
    logs/task_a1_latency_16x2_$TOPOLOGY.log \
    --plot latency --out plots/task_a1_latency_$TOPOLOGY.png
}
sweep_pipeline(){
  SPECULATIVE=$1
  NO_LOOKAHEAD=$2
  TOPOLOGY="lab3_mesh8x8"
 LC_ALL=C \
    utils/sweep.sh src/booksim runfiles/$TOPOLOGY.cfg \
    speculative=$SPECULATIVE routing_delay=$NO_LOOKAHEAD\
    > logs/task_a2_speculative-"$SPECULATIVE"_routing_delay-"$NO_LOOKAHEAD"_$TOPOLOGY.log

}
plot_latency_pipeline(){
  TOPOLOGY="lab3_mesh8x8"
  python3 utils/read_stats.py \
    logs/task_a2_speculative-0_routing_delay-1_$TOPOLOGY.log \
    logs/task_a2_speculative-1_routing_delay-1_$TOPOLOGY.log \
    logs/task_a2_speculative-0_routing_delay-0_$TOPOLOGY.log \
    logs/task_a2_speculative-1_routing_delay-0_$TOPOLOGY.log \
    --plot latency --out plots/task_a2_latency_pipeline_$TOPOLOGY.png
}
sweep_buffer_depth(){
  SPECULATIVE=1
  NO_LOOKAHEAD=0
  NUM_VCS=$1
  VC_BUF_SIZE=$2
  TOPOLOGY="lab3_mesh8x8"
  LC_ALL=C \
    utils/sweep.sh src/booksim runfiles/$TOPOLOGY.cfg \
    speculative=$SPECULATIVE routing_delay=$NO_LOOKAHEAD \
    num_vcs=$NUM_VCS vc_buf_size=$VC_BUF_SIZE \
    > logs/task_a3_"$NUM_VCS"x"$VC_BUF_SIZE"_$TOPOLOGY.log
}
plot_buffer_depth(){
  NUM_VCS=$1
  TOPOLOGY="lab3_mesh8x8"
  python3 utils/read_stats.py \
    logs/task_a3_"$NUM_VCS"x3_$TOPOLOGY.log \
    logs/task_a3_"$NUM_VCS"x5_$TOPOLOGY.log \
    logs/task_a3_"$NUM_VCS"x7_$TOPOLOGY.log \
    logs/task_a3_"$NUM_VCS"x9_$TOPOLOGY.log \
    --plot latency --out plots/task_a3_num_vcs-"$NUM_VCS"_$TOPOLOGY.png
}
#echo " [ TASK A1: Sweeping throughputs... ] "
#sweep_throughput 1 32 &
#sweep_throughput 2 16 &
#sweep_throughput 4 8  &
#sweep_throughput 8 4  &
#sweep_throughput 16 2 &
#wait

#echo " [ TASK A1: Plotting throughputs... ] "
#plot_througput
#
#echo " [ TASK A1: Sweeping latencies... ] "
#sweep_latency 1 32 &
#sweep_latency 2 16 &
#sweep_latency 4 8  &
#sweep_latency 8 4  &
#sweep_latency 16 2 &
#wait
#
#echo " [ TASK A1: Plotting latencies... ] "
#plot_latency

#echo " [ TASK A2: Sweeping latencies... ] "
#sweep_pipeline 0 1 & #neither
#sweep_pipeline 1 1 & #speculative
#sweep_pipeline 0 0 & #lookahead
#sweep_pipeline 1 0 & #both
#wait
#echo " [ TASK A2: Plotting latencies... ] "
#plot_latency_pipeline
echo " [ TASK A3 (VC=4): Sweeping latencies... ] "
sweep_buffer_depth 4 3 & 
sweep_buffer_depth 4 5 &
sweep_buffer_depth 4 7 &
sweep_buffer_depth 4 9 &
wait
echo " [ TASK A3 (VC=4): Plotting latencies... ] "
plot_buffer_depth 4

echo " [ TASK A3 (VC=8): Sweeping latencies... ] "
sweep_buffer_depth 8 3 & 
sweep_buffer_depth 8 5 &
sweep_buffer_depth 8 7 &
sweep_buffer_depth 8 9 &
wait
echo " [ TASK A3 (VC=8): Plotting latencies... ] "
plot_buffer_depth 8

