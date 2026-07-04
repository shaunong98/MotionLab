#!/usr/bin/env bash
# Watcher for the BABEL training run. Emits selective stdout lines (=events):
#  - CHECKPOINT  when a new epoch=N.ckpt appears (~every 50 epochs)
#  - HEARTBEAT   hourly progress (epoch + loss + gpu)
#  - ALERT       on error / unexpected process death
#  - COMPLETED   when training finishes
LOG=/home/ubuntu/Documents/MotionLab/train_babel.out
CKPT=/home/ubuntu/Documents/MotionLab/experiments/rfmotion/babel_curriculum/checkpoints
PID="${1:?pass training PID}"
last_ckpt=""; err_seen=0; hb=0
progress(){ /home/ubuntu/anaconda3/envs/rfmotion/bin/python /home/ubuntu/Documents/MotionLab/scripts/tb_progress.py 2>/dev/null; }
while true; do
  if grep -qE "max_epochs=1820 reached|The checkpoints are stored" "$LOG" 2>/dev/null; then
    echo "COMPLETED: training finished — $(ls "$CKPT" 2>/dev/null | grep -c ckpt) checkpoints saved"
    break
  fi
  if ! kill -0 "$PID" 2>/dev/null; then
    echo "ALERT: training PID $PID gone with no completion marker. tail: $(grep -ivE '━|Warn' "$LOG" | tail -4 | tr '\n' ' ')"
    break
  fi
  if [ "$err_seen" -eq 0 ] && grep -qiE "Traceback|RuntimeError|CUDA error|out of memory|: nan" "$LOG" 2>/dev/null; then
    echo "ALERT: error in log: $(grep -iE 'Traceback|RuntimeError|CUDA error|out of memory' "$LOG" | tail -2 | tr '\n' ' ')"
    err_seen=1
  fi
  cur_ckpt=$(ls -1 "$CKPT" 2>/dev/null | grep -oE "epoch=[0-9]+" | sort -t= -k2 -n | tail -1)
  if [ -n "$cur_ckpt" ] && [ "$cur_ckpt" != "$last_ckpt" ]; then
    echo "CHECKPOINT: $cur_ckpt saved | $(progress)"
    last_ckpt="$cur_ckpt"
  fi
  hb=$((hb+1))
  if [ "$hb" -ge 360 ]; then
    echo "HEARTBEAT: $(progress) | gpu $(nvidia-smi --query-gpu=memory.used,utilization.gpu --format=csv,noheader 2>/dev/null | head -1)"
    hb=0
  fi
  sleep 60
done
