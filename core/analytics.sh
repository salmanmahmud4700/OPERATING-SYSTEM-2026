#!/usr/bin/env bash
# Compare all algorithms and select lowest average wait (deterministic tie order).
analytics_run(){
  local a
  for a in $ALGOS; do sim_run "$a" "$1" "$DOCTORS" "$QUANTUM" text | awk -v a="$a" '/^M /{print a,$0}'; done | awk '{print;split($3,w,"=");if(NR==1||w[2]+0<best){best=w[2]+0;winner=$1}}END{print "WINNER",winner,"mean_wait="best}'
}
