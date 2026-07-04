#!/usr/bin/env bash
# Watch the final evaluation: emit on completion (results), error, or ~15-min heartbeat.
LOG=/home/ubuntu/Documents/MotionLab/eval_babel.out
PID="${1:?pass eval PID}"
hb=0
while true; do
  if ! kill -0 "$PID" 2>/dev/null; then
    echo "EVAL_DONE (process exited). Result tail: $(grep -iE 'FID|R_precision|Matching|Diversity|R1|R2|R3|Metrics' "$LOG" | tail -20 | tr '\n' '|')"
    break
  fi
  if grep -qiE "Traceback|RuntimeError|CUDA out of memory|Error:" "$LOG" 2>/dev/null; then
    echo "EVAL_ERROR: $(grep -iE 'Traceback|RuntimeError|out of memory|Error:' "$LOG" | tail -3 | tr '\n' '|')"
    break
  fi
  hb=$((hb+1))
  if [ "$hb" -ge 90 ]; then  # ~15 min (90 * 10s)
    echo "EVAL_HEARTBEAT: still running | gpu $(nvidia-smi --query-gpu=memory.used,utilization.gpu --format=csv,noheader | head -1)"
    hb=0
  fi
  sleep 10
done
