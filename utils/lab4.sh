# C3 pt1
sweep_c3_none(){
  CLASS1_LOAD=$1 #0.10, 0.25
  TOPOLOGY="lab4_mesh8x8"
  LC_ALL=C LOADS="{0.05,$CLASS1_LOAD} {0.1,$CLASS1_LOAD} {0.2,$CLASS1_LOAD} {0.3,$CLASS1_LOAD}" \
  utils/load_sweep.sh src/booksim runfiles/"$TOPOLOGY".cfg \
  'token_rho={0.05,-1}' \
  'token_sigma="{20.0,-1}' \
  > logs/task_c3_none_"$CLASS1_LOAD"_"$TOPOLOGY".log
}

plot_c3_1(){
  CLASS1_LOAD=$1 #0.10, 0.25
  TOPOLOGY="lab4_mesh8x8"
  python3 utils/read_classes.py \
  logs/task_c3_none_"$CLASS1_LOAD"_"$TOPOLOGY".log \
  --plot class1:avg class1:max class1:thr --ymax auto --out \
  plots/l4/c3-1_"$CLASS1_LOAD".png
}

sweep_c3_prio(){
  CLASS1_LOAD=$1 #0.10 0.25
  TOPOLOGY="lab4_mesh8x8"
  RHO=$2 # start at 0.05
  SIGMA=$3 # start at 20.0

  # F = 1
  src/booksim runfiles/"$TOPOLOGY".cfg \
  injection_rate="{0.05, $CLASS1_LOAD}" \
  token_rho="{$RHO,-1}" \
  token_sigma="{$SIGMA,-1}" \
  priority="class" \
  class_priority="{1,0}" \
  > logs/task_c3_prio_"$TOPOLOGY".log

  # F = 5
  src/booksim runfiles/"$TOPOLOGY".cfg \
  injection_rate="{0.05, $CLASS1_LOAD}" \
  injection_process="{on_off,bernoulli}" \
  token_rho="{$RHO,-1}" \
  token_sigma="{$SIGMA,-1}" \
  burst_beta=0.02 \
  burst_alpha=0.005 \
  priority="class" \
  class_priority="{1,0}" \
  >> logs/task_c3_prio_"$TOPOLOGY".log

  # F = 10
  src/booksim runfiles/"$TOPOLOGY".cfg \
  injection_rate="{0.05, $CLASS1_LOAD}" \
  injection_process="{on_off,bernoulli}" \
  token_rho="{$RHO,-1}" \
  token_sigma="{$SIGMA,-1}" \
  burst_beta=0.02 \
  burst_alpha=0.002222 \
  priority="class" \
  class_priority="{1,0}" \
  >> logs/task_c3_prio_"$TOPOLOGY".log

  # F = 20
  src/booksim runfiles/"$TOPOLOGY".cfg \
  injection_rate="{0.05, $CLASS1_LOAD}" \
  injection_process="{on_off,bernoulli}" \
  token_rho="{$RHO,-1}" \
  token_sigma="{$SIGMA,-1}" \
  burst_beta=0.02 \
  burst_alpha=0.001053 \
  priority="class" \
  class_priority="{1,0}" \
  >> logs/task_c3_prio_"$TOPOLOGY".log
}

plot_c3_2(){
  CLASS1_LOAD=$1 #0.10, 0.25
  TOPOLOGY="lab4_mesh8x8"
  python3 utils/read_classes.py \
  logs/task_c3_prio_"$TOPOLOGY".log \
  --plot class0:max class0:netmax class1:max --ymax auto --out \
  plots/l4/c3-2_"$CLASS1_LOAD".png
}

echo " [ TASK C3-1 ]"

sweep_c3_none 0.10
plot_c3_1 0.10

sweep_c3_none 0.25
plot_c3_1 0.25

echo " [ TASK C3-2 ] "

