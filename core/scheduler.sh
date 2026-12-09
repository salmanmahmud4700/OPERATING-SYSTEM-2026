#!/usr/bin/env bash
# scheduler.sh - runs sim.awk; exports output/data.js
ALGOS="fcfs sjf srtf rr prio-np prio-p aging mlfq"
sim_run() { # algo csv doctors quantum fmt
  case " $ALGOS " in *" $1 "*) ;; *) die "Unknown algorithm '$1' (use: $ALGOS)";; esac
  [[ $3 =~ ^[1-9][0-9]*$ && $4 =~ ^[1-9][0-9]*$ ]] || die "doctors and quantum must be positive integers"
  patients_validate "$2" >/dev/null 2>&1 || die "Invalid CSV: $2"
  awk -v ALGO="$1" -v N="$3" -v Q="$4" -v AG="${AGING:-5}" -v BEDS="${BEDS:-20}" -v ICU="${ICU:-4}" -v OT="${OT:-2}" -v VENT="${VENTILATORS:-3}" -v EM="${EMERGENCY:-}" -v FMT="${5:-text}" -f "$NEXUS_ROOT/core/sim.awk" "$2"
}
sim_export() { # csv
  local out="$NEXUS_ROOT/output/data.js" a c=0
  mkdir -p "$NEXUS_ROOT/output"
  {
    printf 'window.NEXUS_DATA={"config":{"doctors":%s,"quantum":%s,"beds":%s,"icu":%s,"ot":%s,"vent":%s,"aging":%s,"wards":"%s"},"patients":[' "$DOCTORS" "$QUANTUM" "$BEDS" "$ICU" "$OT" "$VENTILATORS" "${AGING:-5}" "$WARDS"
    awk -F, 'NR>1&&NF{gsub(/\r/,"");printf "%s{\"id\":%s,\"name\":\"%s\",\"age\":%s,\"symptoms\":\"%s\",\"sev\":\"%s\",\"arrival\":%s,\"burst\":%s,\"dept\":\"%s\"}",(c++?",":""),$1,$2,$3,$4,$5,$6,$7,$8}' "$1"
    printf '],"results":{'
    for a in $ALGOS; do
      [[ $c -gt 0 ]] && printf ','
      printf '"%s":' "$a"; sim_run "$a" "$1" "$DOCTORS" "$QUANTUM" json; c=1
    done
    printf '},"text":"%s"};\n' "$(res_text "$1" | awk '{printf "%s\\n",$0}')"
  } > "$out"
  ok "Wrote $out"
}
