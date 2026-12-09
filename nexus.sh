#!/usr/bin/env bash
# NEXUS-OS - Hospital Edition
set -u
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; export NEXUS_ROOT="$ROOT"
source "$ROOT/core/common.sh"; source "$ROOT/core/patients.sh"; source "$ROOT/core/scheduler.sh"; source "$ROOT/core/memory.sh"; source "$ROOT/core/resource.sh"
source "$ROOT/core/monitor.sh"; source "$ROOT/core/analytics.sh"; source "$ROOT/core/export.sh"
load_config
CSV="$ROOT/data/patients.csv"; ACTION=""; ARG=""; SEV=""; EXPORT=0; ALGO=rr; FIT=first; WARDS=4,8,3,5; ATIME=2
usage() { cat <<U
NEXUS-OS usage: ./nexus.sh [options]
  --csv FILE        patient CSV (default data/patients.csv)
  --validate        validate CSV        --list           list patients
  --filter SEV      Critical|Urgent|Normal   --search TXT  search text
  --add "name,age,symptoms,severity,arrival,burst,dept"
  --delete ID       --random N          --export-csv FILE
  --algo A (fcfs sjf srtf rr prio-np prio-p aging mlfq) --memory first|best|worst --wards 4,8,3,5 --banker --atime T --deadlock [FILE] --resources
  --all --doctors N --quantum N --aging N --emergency ID --export (writes output/data.js)
  --menu            interactive menu    --help
U
}
menu() {
  local c t i a
  while true; do
    printf '\n%s╔══════════════════════════════════════════════╗\n║  NEXUS-OS :: Hospital Scheduling Edition     ║\n╚══════════════════════════════════════════════╝%s\n' "$C_CYAN" "$C_RESET"
    printf '%s Doctors=%s Quantum=%s Aging=%s | Beds=%s ICU=%s OT=%s Vent=%s%s\n' "$C_YEL" "$DOCTORS" "$QUANTUM" "${AGING:-5}" "$BEDS" "$ICU" "$OT" "$VENTILATORS" "$C_RESET"
    printf '%s PATIENTS%s  1) List  2) Validate  3) Search  4) Filter by severity  5) Add  6) Delete  7) Random N\n' "$C_MAG" "$C_RESET"
    printf '%s SCHEDULE%s  8) Run one algorithm  9) Run ALL + compare  10) Monitor timeline  11) Emergency insert\n' "$C_GRN" "$C_RESET"
    printf '%s RESOURCES%s 12) Memory Fit (first/best/worst)  13) Banker safety  14) Deadlock demo\n' "$C_GRN" "$C_RESET"
    printf '%s SYSTEM%s    15) Set doctors/quantum/aging  16) Export dashboard data.js  17) Export CSV  18) Show log tail  0) Quit\n> ' "$C_CYAN" "$C_RESET"
    read -r c || break
    case $c in
      1) patients_list "$CSV";; 2) patients_validate "$CSV";;
      3) read -rp "text: " t; patients_list "$CSV" "" "$t";;
      4) read -rp "Critical|Urgent|Normal: " t; patients_list "$CSV" "$t";;
      5) read -rp "name,age,symptoms,severity,arrival,burst,dept: " t; patients_add "$CSV" "$t";;
      6) read -rp "id: " i; patients_delete "$CSV" "$i";;
      7) read -rp "how many: " i; patients_random "$i";;
      8) read -rp "algo ($ALGOS): " a; sim_run "$a" "$CSV" "$DOCTORS" "$QUANTUM" text;;
      9) analytics_run "$CSV" ;;
      10) monitor_run "${ALGO:-rr}" "$CSV" "$DOCTORS" "$QUANTUM" | tr "," "\t";;
      11) read -rp "emergency patient id: " EMERGENCY; read -rp "algo: " a; sim_run "$a" "$CSV" "$DOCTORS" "$QUANTUM" text | grep -E '^(ALGO|M )'; unset EMERGENCY;;
      12) read -rp "fit (first|best|worst): " a; mem_run "$a" "$CSV" "$WARDS";;
      13) banker_run "$CSV" "$ICU" "$OT" "$VENTILATORS" "$ATIME";;
      14) deadlock_run "$ROOT/data/deadlock_demo.txt"; deadlock_run "$ROOT/data/deadlock_safe.txt";;
      15) read -rp "doctors: " t; [[ $t =~ ^[1-9][0-9]*$ ]] && DOCTORS=$t || warn "bad doctors"
          read -rp "quantum: " t; [[ $t =~ ^[1-9][0-9]*$ ]] && QUANTUM=$t || warn "bad quantum"
          read -rp "aging: " t; [[ $t =~ ^[1-9][0-9]*$ ]] && AGING=$t || warn "bad aging";;
      16) export_all "$CSV";; 17) read -rp "file: " t; cp "$CSV" "$t" && ok "Exported to $t";;
      18) tail -n 15 "$LOG_FILE" 2>/dev/null || warn "no log yet";;
      0|q) break;; *) warn "Unknown option";;
    esac
  done
}
[[ $# -eq 0 ]] && ACTION=menu
while [[ $# -gt 0 ]]; do
  case $1 in
    --csv) CSV="${2:?--csv needs a file}"; shift;;
    --validate) ACTION=validate;; --list) ACTION=list;; --menu) ACTION=menu;;
    --filter) SEV="${2:?}"; ACTION=list; shift;;
    --search) ARG="${2:?}"; ACTION=search; shift;;
    --add) ARG="${2:?}"; ACTION=add; shift;;
    --delete) ARG="${2:?}"; ACTION=delete; shift;;
    --random) ARG="${2:?}"; ACTION=random; shift;;
    --export-csv) ARG="${2:?}"; ACTION=export; shift;;
    --export) EXPORT=1;;
    --algo) ALGO="${2:?}"; ACTION=run; shift;;
    --doctors) DOCTORS="${2:?}"; shift;;
    --quantum) QUANTUM="${2:?}"; shift;;
    --emergency) EMERGENCY="${2:?}"; shift;;
    --aging) AGING="${2:?}"; shift;;
    --all) ACTION=all;;
    --memory) FIT="${2:?}"; ACTION=memory; shift;;
    --wards) WARDS="${2:?}"; shift;;
    --banker) ACTION=banker;;
    --atime) ATIME="${2:?}"; shift;;
    --deadlock) ARG="${2:-$ROOT/data/deadlock_demo.txt}"; ACTION=deadlock; shift;;
    --monitor) ACTION=monitor;;
    --compare) ACTION=compare;;
    --resources) ACTION=resources;;
    --help|-h) usage; exit 0;;
    *) warn "Unknown flag: $1"; usage; exit 2;;
  esac; shift
done
if [[ $EXPORT == 1 && -z $ACTION ]]; then ACTION=all; fi
case $ACTION in
  run) sim_run "$ALGO" "$CSV" "$DOCTORS" "$QUANTUM" text; if [[ $EXPORT == 1 ]]; then export_all "$CSV"; fi;;
  all) for a in $ALGOS; do sim_run "$a" "$CSV" "$DOCTORS" "$QUANTUM" text | grep -E '^(ALGO|M )'; done; if [[ $EXPORT == 1 ]]; then export_all "$CSV"; fi;;
  monitor) monitor_run "$ALGO" "$CSV" "$DOCTORS" "$QUANTUM";;
  compare) analytics_run "$CSV";;
  memory) mem_run "$FIT" "$CSV" "$WARDS";;
  banker) banker_run "$CSV" "$ICU" "$OT" "$VENTILATORS" "$ATIME";;
  deadlock) deadlock_run "$ARG";;
  resources) res_text "$CSV";;
  validate) patients_validate "$CSV";;
  list) patients_validate "$CSV" >/dev/null && patients_list "$CSV" "$SEV";;
  search) patients_list "$CSV" "" "$ARG";;
  add) patients_add "$CSV" "$ARG";;
  delete) patients_delete "$CSV" "$ARG";;
  random) patients_random "$ARG";;
  export) patients_validate "$CSV" >/dev/null && cp "$CSV" "$ARG" && ok "Exported to $ARG";;
  menu) menu;;
esac
