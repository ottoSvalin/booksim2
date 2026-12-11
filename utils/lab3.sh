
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

sweep_latency_hotspot_b1(){
  ARBITER=$1
  SPECULATIVE=1
  NO_LOOKAHEAD=0
  NUM_VCS=2
  VC_BUF_SIZE=5
  TOPOLOGY="lab3_mesh8x8"
  LC_ALL=C initial_step=0.0025 \
    utils/sweep.sh src/booksim runfiles/$TOPOLOGY.cfg \
    speculative=$SPECULATIVE routing_delay=$NO_LOOKAHEAD \
    num_vcs=$NUM_VCS vc_buf_size=$VC_BUF_SIZE \
    traffic="hotspot(0)" sample_period=20000 \
    priority=$ARBITER \
    vc_allocator=separable_input_first \
    sw_allocator=separable_input_first \
    > logs/task_b1_latency_hotspot_"$ARBITER"_$TOPOLOGY.log
}
sweep_throughput_b1(){
  ARBITER=$1
  SPECULATIVE=1
  SPECULATIVE=1
  NO_LOOKAHEAD=0
  NUM_VCS=2
  VC_BUF_SIZE=5
  TOPOLOGY="lab3_mesh8x8"
  LC_ALL=C \
    LOADS="0.005 0.01 0.0125 0.015 0.0175 0.02 0.03 0.05" \
    utils/load_sweep.sh src/booksim runfiles/$TOPOLOGY.cfg \
    speculative=$SPECULATIVE routing_delay=$NO_LOOKAHEAD \
    num_vcs=$NUM_VCS vc_buf_size=$VC_BUF_SIZE \
    traffic="hotspot(0)" sample_period=20000 \
    priority=$ARBITER \
    vc_allocator=separable_input_first \
    sw_allocator=separable_input_first \
    > logs/task_b1_throughput_hotspot_"$ARBITER"_$TOPOLOGY.log
}
run_hotspot_b1(){
  ARBITER=$1
  SPECULATIVE=1
  SPECULATIVE=1
  NO_LOOKAHEAD=0
  NUM_VCS=2
  VC_BUF_SIZE=5
  TOPOLOGY="lab3_mesh8x8"
  src/booksim runfiles/$TOPOLOGY.cfg \
    speculative=$SPECULATIVE routing_delay=$NO_LOOKAHEAD \
    num_vcs=$NUM_VCS vc_buf_size=$VC_BUF_SIZE \
    traffic="hotspot(0)" sample_period=20000 \
    injection_rate=0.05 sim_type=throughput \
    pair_stats=1 stats_out=logs/stats_task_b1_run_"$ARBITER"_"$TOPOLOGY".txt \
    priority=$ARBITER \
    vc_allocator="separable_input_first(round_robin)" \
    sw_allocator="separable_input_first(round_robin)" \
    > logs/task_b1_run_"$ARBITER"_"$TOPOLOGY".log
}
sweep_latency_ur_b1(){
  ARBITER=$1
  SPECULATIVE=1
  SPECULATIVE=1
  NO_LOOKAHEAD=0
  NUM_VCS=2
  VC_BUF_SIZE=5
  TOPOLOGY="lab3_mesh8x8"
  LC_ALL=C \
    utils/sweep.sh src/booksim runfiles/$TOPOLOGY.cfg \
    speculative=$SPECULATIVE routing_delay=$NO_LOOKAHEAD \
    num_vcs=$NUM_VCS vc_buf_size=$VC_BUF_SIZE \
    priority=$ARBITER \
    vc_allocator=separable_input_first \
    sw_allocator=separable_input_first \
    > logs/task_b1_latency_ur_"$ARBITER"_$TOPOLOGY.log
}
plot_througput_b1(){
  TOPOLOGY="lab3_mesh8x8"
  python3 utils/read_stats.py \
    logs/task_b1_throughput_hotspot_none_$TOPOLOGY.log \
    logs/task_b1_throughput_hotspot_age_$TOPOLOGY.log \
    logs/task_b2_throughput_hotspot_my_$TOPOLOGY.log \
    --plot throughput --out plots/b1/task_b1_throughput_hotspot_$TOPOLOGY.png \
    --min sent
}
plot_latency_b1(){
  TOPOLOGY="lab3_mesh8x8"
  python3 utils/read_stats.py \
    logs/task_b1_latency_hotspot_none_$TOPOLOGY.log \
    logs/task_b1_latency_hotspot_age_$TOPOLOGY.log \
    logs/task_b2_latency_hotspot_my_$TOPOLOGY.log \
    --plot latency --out plots/b1/task_b1_latency_hotspot_$TOPOLOGY.png
}
plot_latency_ur_b1(){
  TOPOLOGY="lab3_mesh8x8"
  python3 utils/read_stats.py \
    logs/task_b1_latency_ur_none_$TOPOLOGY.log \
    logs/task_b1_latency_ur_age_$TOPOLOGY.log \
    logs/task_b1_latency_ur_my_$TOPOLOGY.log \
    --plot latency --out plots/b1/task_b1_latency_ur_$TOPOLOGY.png
}
map_b1(){
  TOPOLOGY="lab3_mesh8x8"
  python3 utils/fairness.py --map plots/b1/lab3_task_b1_maps.png \
  "Round-robin"  logs/stats_task_b1_run_none_$TOPOLOGY.txt \
  "Oldest first" logs/stats_task_b1_run_age_$TOPOLOGY.txt \
  "my_arbiter" logs/stats_task_b2_run_my_$TOPOLOGY.txt  
}
sweep_latency_hotspot_b2(){
  SPECULATIVE=1
  NO_LOOKAHEAD=0
  NUM_VCS=2
  VC_BUF_SIZE=5
  TOPOLOGY="lab3_mesh8x8"
  LC_ALL=C initial_step=0.0025 \
    utils/sweep.sh src/booksim runfiles/$TOPOLOGY.cfg \
    speculative=$SPECULATIVE routing_delay=$NO_LOOKAHEAD \
    num_vcs=$NUM_VCS vc_buf_size=$VC_BUF_SIZE \
    traffic="hotspot(0)" sample_period=20000 \
    priority="hop_count "\
    vc_allocator="separable_input_first(my)" \
    sw_allocator="separable_input_first(my)" \
    > logs/task_b2_latency_hotspot_my_$TOPOLOGY.log
}
sweep_throughput_b2(){
  SPECULATIVE=1
  NO_LOOKAHEAD=0
  NUM_VCS=2
  VC_BUF_SIZE=5
  TOPOLOGY="lab3_mesh8x8"
  LC_ALL=C \
    LOADS="0.005 0.01 0.0125 0.015 0.0175 0.02 0.03 0.05" \
    utils/load_sweep.sh src/booksim runfiles/$TOPOLOGY.cfg \
    speculative=$SPECULATIVE routing_delay=$NO_LOOKAHEAD \
    num_vcs=$NUM_VCS vc_buf_size=$VC_BUF_SIZE \
    traffic="hotspot(0)" sample_period=20000 \
    priority="hop_count" \
    vc_allocator="separable_input_first(my)" \
    sw_allocator="separable_input_first(my)" \
    > logs/task_b2_throughput_hotspot_my_$TOPOLOGY.log
}
run_hotspot_b2(){
  SPECULATIVE=1
  NO_LOOKAHEAD=0
  NUM_VCS=2
  VC_BUF_SIZE=5
  TOPOLOGY="lab3_mesh8x8"
  src/booksim runfiles/$TOPOLOGY.cfg \
    speculative=$SPECULATIVE routing_delay=$NO_LOOKAHEAD \
    num_vcs=$NUM_VCS vc_buf_size=$VC_BUF_SIZE \
    traffic="hotspot(0)" sample_period=20000 \
    injection_rate=0.05 sim_type=throughput \
    pair_stats=1 stats_out=logs/stats_task_b2_run_my_"$TOPOLOGY".txt \
    priority="hop_count"\
    vc_allocator="separable_input_first(my)" \
    sw_allocator="separable_input_first(my)"
    #> logs/task_b2_run_"$ARBITER"_"$TOPOLOGY".log

    # runfiles/lab3_mesh8x8.cfg speculative=1 routing_delay=0 num_vcs=2 vc_buf_size=5 traffic="hotspot(0)" sample_period=20000 injection_rate=0.05 sim_type=throughput pair_stats=1 stats_out=logs/stats_task_b2_run_my_arb_lab3_mesh8x8.txt priority="hop_count" vc_allocator="separable_input_first(my)" sw_allocator="separable_input_first(my)"
}
map_b2(){
  TOPOLOGY="lab3_mesh8x8"
  python3 utils/fairness.py --map plots/b1/lab3_task_b2_maps.png \
  "Round-robin"  logs/stats_task_b1_run_none_$TOPOLOGY.txt \
  "My" logs/stats_task_b2_run_my_$TOPOLOGY.txt 
}
sweep_latency_ur_b2(){
  SPECULATIVE=1
  NO_LOOKAHEAD=0
  NUM_VCS=2
  VC_BUF_SIZE=5
  TOPOLOGY="lab3_mesh8x8"
  LC_ALL=C \
    utils/sweep.sh src/booksim runfiles/$TOPOLOGY.cfg \
    speculative=$SPECULATIVE routing_delay=$NO_LOOKAHEAD \
    num_vcs=$NUM_VCS vc_buf_size=$VC_BUF_SIZE \
    priority="hop_count"\
    vc_allocator="separable_input_first(my)" \
    sw_allocator="separable_input_first(my)" \
    > logs/task_b1_latency_ur_my_$TOPOLOGY.log
}
sweep_latency_ur_c3(){
  SW_ALLOC=$1
  SPECULATIVE=1
  SPECULATIVE=1
  NO_LOOKAHEAD=0
  #NUM_VCS=2
  NUM_VCS=8
  VC_BUF_SIZE=5
  TOPOLOGY="lab3_fly8"
  LC_ALL=C \
    utils/sweep.sh src/booksim runfiles/$TOPOLOGY.cfg \
    speculative=$SPECULATIVE routing_delay=$NO_LOOKAHEAD \
    num_vcs=$NUM_VCS vc_buf_size=$VC_BUF_SIZE \
    sw_allocator=$SW_ALLOC \
    hold_switch_for_packet=0 \
    > logs/task_c3_latency_"$SW_ALLOC"_$TOPOLOGY.log
}

sweep_latency_ur_d2(){
  #VC_BUF_SIZE=5
  VC_BUF_SIZE=$1 # max: t_crt = 6
  BUFFER_POLICY=$2 #shared/private
  SPECULATIVE=1
  NO_LOOKAHEAD=0
  NUM_VCS=8
  TOPOLOGY="lab3_mesh8x8"
  LC_ALL=C \
    utils/sweep.sh src/booksim runfiles/$TOPOLOGY.cfg \
    speculative=$SPECULATIVE routing_delay=$NO_LOOKAHEAD \
    num_vcs=$NUM_VCS vc_buf_size=$VC_BUF_SIZE \
    buffer_policy=$BUFFER_POLICY \
    > logs/task_d2_ur_"$BUFFER_POLICY"_"$VC_BUF_SIZE"_$TOPOLOGY.log

  echo "[COMPLETED] {VC_BUF_SIZE=$VC_BUF_SIZE, BUFFER_POLICY=$BUFFER_POLICY}"
}
plot_latency_ur_d2(){
  TOPOLOGY="lab3_mesh8x8"
  python3 utils/read_stats.py \
    logs/task_d2_ur_private_6_$TOPOLOGY.log \
    logs/task_d2_ur_private_5_$TOPOLOGY.log \
    logs/task_d2_ur_private_4_$TOPOLOGY.log \
    logs/task_d2_ur_private_3_$TOPOLOGY.log \
    logs/task_d2_ur_private_2_$TOPOLOGY.log \
    logs/task_d2_ur_private_1_$TOPOLOGY.log \
    logs/task_d2_ur_shared_6_$TOPOLOGY.log \
    logs/task_d2_ur_shared_5_$TOPOLOGY.log \
    logs/task_d2_ur_shared_4_$TOPOLOGY.log \
    logs/task_d2_ur_shared_3_$TOPOLOGY.log \
    logs/task_d2_ur_shared_2_$TOPOLOGY.log \
    logs/task_d2_ur_shared_1_$TOPOLOGY.log \
    --plot latency --out plots/b1/task_d2_latency_ur_$TOPOLOGY.png
}
sweep_latency_transpose_d2(){
  #VC_BUF_SIZE=5
  VC_BUF_SIZE=$1 # max: t_crt = 6
  BUFFER_POLICY=$2 #shared/private
  SPECULATIVE=1
  NO_LOOKAHEAD=0
  NUM_VCS=2
  TOPOLOGY="lab3_mesh8x8"
  TRAFFIC="transpose"
  LC_ALL=C initial_step=0.02 \
    utils/sweep.sh src/booksim runfiles/$TOPOLOGY.cfg \
    speculative=$SPECULATIVE routing_delay=$NO_LOOKAHEAD \
    num_vcs=$NUM_VCS vc_buf_size=$VC_BUF_SIZE \
    traffic=$TRAFFIC buffer_policy=$BUFFER_POLICY \
    > logs/task_d2_transpose_"$BUFFER_POLICY"_"$VC_BUF_SIZE"_$TOPOLOGY.log

  echo "[COMPLETED] {VC_BUF_SIZE=$VC_BUF_SIZE, BUFFER_POLICY=$BUFFER_POLICY}"
}
plot_latency_transpose_d2(){
  TOPOLOGY="lab3_mesh8x8"
  python3 utils/read_stats.py \
    logs/task_d2_transpose_private_6_$TOPOLOGY.log \
    logs/task_d2_transpose_private_5_$TOPOLOGY.log \
    logs/task_d2_transpose_private_4_$TOPOLOGY.log \
    logs/task_d2_transpose_private_3_$TOPOLOGY.log \
    logs/task_d2_transpose_private_2_$TOPOLOGY.log \
    logs/task_d2_transpose_private_1_$TOPOLOGY.log \
    logs/task_d2_transpose_shared_6_$TOPOLOGY.log \
    logs/task_d2_transpose_shared_5_$TOPOLOGY.log \
    logs/task_d2_transpose_shared_4_$TOPOLOGY.log \
    logs/task_d2_transpose_shared_3_$TOPOLOGY.log \
    logs/task_d2_transpose_shared_2_$TOPOLOGY.log \
    logs/task_d2_transpose_shared_1_$TOPOLOGY.log \
    --plot latency --out plots/b1/task_d2_latency_transpose_$TOPOLOGY.png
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
#echo " [ TASK A3 (VC=2): Sweeping latencies... ] "
#sweep_buffer_depth 2 3 & 
#sweep_buffer_depth 2 5 &
#sweep_buffer_depth 2 7 &
#sweep_buffer_depth 2 9 &
#wait
#echo " [ TASK A3 (VC=2): Plotting latencies... ] "
#plot_buffer_depth 2




#echo " [ TASK B1: Sweeping hotspot latencies... ] "
#sweep_latency_hotspot_b1 "none" &
#sweep_latency_hotspot_b1 "age"  &
#sweep_latency_hotspot_b2 &
#wait
#
echo " [ TASK B1: Plotting hotspot latencies... ] "
plot_latency_b1
#
#
#echo " [ TASK B1: Sweeping hotspot throughputs... ] "
#sweep_throughput_b1 "none" &
#sweep_throughput_b1 "age"  &
#sweep_throughput_b2 &
#wait
#
echo " [ TASK B1: Plotting hotspot throughputs... ] "
plot_througput_b1
#
#
#echo " [ TASK B1: Running hotspot at 0.05... ] "
#run_hotspot_b1 "none" &
#run_hotspot_b1 "age"  &
#run_hotspot_b2 &
#wait
#
echo " [ TASK B1: Mapping hotspot at 0.05... ] "
map_b1
#
#echo " [ TASK B1: Sweeping UR latencies... ] "
#sweep_latency_ur_b1 "none" &
#sweep_latency_ur_b1 "age"  &
#sweep_latency_ur_b2 &
#wait

echo " [ TASK B1: Plotting UR latencies... ] "
plot_latency_ur_b1


#echo " [ TASK C3: Sweeping UR latencies... ] "
#sweep_latency_ur_c3 "islip(1)" &
#sweep_latency_ur_c3 "islip(2)" &
#sweep_latency_ur_c3 "islip(3)" &
#sweep_latency_ur_c3 "islip(4)" &
#sweep_latency_ur_c3 "max_size" &
#wait
#echo " [ TASK C3: Complete! ] "

#echo " [ TASK D2: Sweeping UR latencies... (1/3)] "
#sweep_latency_ur_d2 6 "private" &
#sweep_latency_ur_d2 5 "private" &
#sweep_latency_ur_d2 4 "private" &
#sweep_latency_ur_d2 3 "private" &
#wait
#echo " [ TASK D2: Sweeping UR latencies... (2/3)] "
#sweep_latency_ur_d2 2 "private" &
#sweep_latency_ur_d2 1 "private" &
#
#sweep_latency_ur_d2 6 "shared" &
#sweep_latency_ur_d2 5 "shared" &
#wait
#echo " [ TASK D2: Sweeping UR latencies... (3/3)] "
#sweep_latency_ur_d2 4 "shared" &
#sweep_latency_ur_d2 3 "shared" &
#sweep_latency_ur_d2 2 "shared" &
#sweep_latency_ur_d2 1 "shared" &
#wait
#echo " [ TASK D2: Plotting UR latencies... ] "
#plot_latency_ur_d2

#echo " [ TASK D2: Sweeping Transpose latencies... (1/3)] "
#sweep_latency_transpose_d2 6 "private"  &
#sweep_latency_transpose_d2 5 "private" &
#sweep_latency_transpose_d2 4 "private" &
#sweep_latency_transpose_d2 3 "private" &
#wait
#echo " [ TASK D2: Sweeping Transpose latencies... (2/3)] "
#sweep_latency_transpose_d2 2 "private" &
#sweep_latency_transpose_d2 1 "private" &
#
#sweep_latency_transpose_d2 6 "shared" &
#sweep_latency_transpose_d2 5 "shared" &
#wait
#echo " [ TASK D2: Sweeping Transpose latencies... (3/3)] "
#sweep_latency_transpose_d2 4 "shared" &
#sweep_latency_transpose_d2 3 "shared" &
#sweep_latency_transpose_d2 2 "shared" &
#sweep_latency_transpose_d2 1 "shared" &
#wait
#echo " [ TASK D2: Plotting Transpose latencies... ] "
#plot_latency_transpose_d2
#
#echo " [ TASK D2: Complete! ] "
