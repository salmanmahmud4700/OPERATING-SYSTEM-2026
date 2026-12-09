#!/usr/bin/env bash
# Export the scheduler snapshot and monitoring/analytics sidecars.
export_all(){
  sim_export "$1" || return
  monitor_run "$ALGO" "$1" "$DOCTORS" "$QUANTUM" > "$NEXUS_ROOT/output/monitor.csv"
  analytics_run "$1" > "$NEXUS_ROOT/output/comparison.txt"
}
