#!/usr/bin/env bash
# Compares bash (sim.awk) vs JS (engine.js) for every algorithm, scenario, doctor count.
cd "$(dirname "$0")/.." || exit 1
export NEXUS_ROOT="$PWD"; source core/common.sh; source core/patients.sh; source core/scheduler.sh; source core/memory.sh; source core/resource.sh
command -v node >/dev/null || { echo "Node.js is required only for the developer parity test"; exit 2; }
pass=0; fail=0
for csv in data/patients.csv data/scenario_*.csv; do for a in $ALGOS; do for d in 1 2 3; do for q in 2 4; do
  if diff <(sim_run "$a" "$csv" "$d" "$q" text) <(node tests/run_js.js "$csv" "$a" "$d" "$q") >/dev/null; then pass=$((pass+1)); else fail=$((fail+1)); echo "MISMATCH $csv $a d=$d q=$q"; fi
done; done; done; done
echo "schedulers bash vs JS: $pass identical, $fail mismatched"
# --- resources / memory parity ---
p2=0; f2=0
for csv in data/patients.csv data/scenario_*.csv; do
  for fit in first best worst; do for w in 4,8,3,5 10,5,5 2,2,2; do
    if diff <(mem_run $fit $csv $w) <(node tests/run_js2.js mem $csv $fit $w) >/dev/null; then p2=$((p2+1)); else f2=$((f2+1)); echo "MISMATCH mem $csv $fit $w"; fi; done; done
  for tot in "4 2 3" "2 1 1" "9 9 9"; do for at in 0 2 5 11 50; do
    if diff <(banker_run $csv $tot $at) <(node tests/run_js2.js banker $csv $tot $at) >/dev/null; then p2=$((p2+1)); else f2=$((f2+1)); echo "MISMATCH banker $csv $tot $at"; fi; done; done
done
for g in data/deadlock_demo.txt data/deadlock_safe.txt; do
  if diff <(deadlock_run $g) <(node tests/run_js2.js deadlock $g) >/dev/null; then p2=$((p2+1)); else f2=$((f2+1)); echo "MISMATCH deadlock $g"; fi; done
echo "resources/memory/deadlock bash vs JS: $p2 identical, $f2 mismatched"; [[ $f2 -eq 0 && $fail -eq 0 ]]
