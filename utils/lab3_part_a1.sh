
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
  LC_ALL=C LOADS="0.1 0.2 0.3 0.4 0.5 0.6 0.8" \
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

echo " [ TASK A1: Sweeping throughputs... ] "
#sweep_throughput 1 32 &
#sweep_throughput 2 16 &
#sweep_throughput 4 8  &
#sweep_throughput 8 4  &
#sweep_throughput 16 2 &
#wait

echo " [ TASK A1: Plotting throughputs... ] "
plot_througput

echo " [ TASK A1: Sweeping latencies... ] "
sweep_latency 1 32 &
sweep_latency 2 16 &
sweep_latency 4 8  &
sweep_latency 8 4  &
sweep_latency 16 2 &
wait

echo " [ TASK A1: Plotting latencies... ] "
plot_latency
