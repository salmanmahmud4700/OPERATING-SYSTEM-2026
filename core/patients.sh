#!/usr/bin/env bash
# patients.sh - patient management on CSV (id,name,age,symptoms,severity,arrival,burst,department)
HEADER="id,name,age,symptoms,severity,arrival,burst,department"

patients_validate() {
  local f="$1"
  [[ -f $f ]] || die "CSV not found: $f"
  [[ "$(head -1 "$f" | tr -d '\r')" == "$HEADER" ]] || die "Bad CSV header in $f"
  awk -F, 'NR>1 && NF{
    gsub(/\r/,"")
    e=""
    if(NF!=8) e=e" column-count"
    if($0~/["\\]/) e=e" unsupported-quote-or-backslash"
    if($1!~/^[1-9][0-9]*$/) e=e" id"
    if(seen[$1]++) e=e" duplicate-id"
    if($2=="") e=e" name"
    if($3!~/^[0-9]+$/||$3>120) e=e" age"
    if($5!~/^(Critical|Urgent|Normal)$/) e=e" severity"
    if($6!~/^[0-9]+$/||$6>10000) e=e" arrival"
    if($7!~/^[0-9]+$/||$7<1||$7>1000) e=e" burst"
    if($8=="") e=e" department"
    if(e!=""){printf "line %d invalid:%s\n",NR,e; bad++}
  } END{exit (bad||NR<2)?1:0}' "$f" >&2 || die "Validation failed for $f"
  ok "Validated $(($(wc -l < "$f")-1)) patients in $f"
}

patients_list() {  # file [severity] [search]
  local f="$1" sev="${2:-}" q="${3:-}"
  awk -F, -v sev="$sev" -v q="$(echo "$q" | tr 'A-Z' 'a-z')" 'NR==1{printf "%-4s %-10s %-4s %-22s %-9s %-4s %-5s %s\n",$1,$2,$3,$4,$5,$6,$7,$8;next}
    NF{gsub(/\r/,""); if(sev!=""&&$5!=sev)next; if(q!=""&&index(tolower($0),q)==0)next
    printf "%-4s %-10s %-4s %-22s %-9s %-4s %-5s %s\n",$1,$2,$3,$4,$5,$6,$7,$8}' "$f"
}

patients_add() {  # file "name,age,symptoms,severity,arrival,burst,department"
  local f="$1" row="$2" next
  next=$(awk -F, 'NR>1&&$1+0>m{m=$1+0}END{print m+1}' "$f")
  local tmp; tmp=$(mktemp); { head -1 "$f"; echo "$next,$row"; } > "$tmp"
  patients_validate "$tmp" >/dev/null 2>&1 || { rm -f "$tmp"; die "Invalid patient row: $row"; }
  rm -f "$tmp"; echo "$next,$row" >> "$f"; ok "Added patient #$next"
}

patients_delete() {  # file id
  local f="$1" id="$2"
  [[ $id =~ ^[0-9]+$ ]] || die "Invalid id: $id"
  grep -q "^$id," "$f" || die "No patient with id $id"
  local tmp; tmp=$(mktemp); awk -F, -v id="$id" 'NR==1||$1!=id' "$f" > "$tmp" && mv "$tmp" "$f"; ok "Deleted patient #$id"
}

patients_random() {  # n -> stdout CSV
  local n="${1:-10}"; [[ $n =~ ^[0-9]+$ && $n -ge 1 ]] || die "Invalid count: $n"
  awk -v n="$n" 'BEGIN{srand();split("Karim Rina Salma Jamal Nila Tarek Mitu Rafiq Lima Sohel",N," ")
    split("Critical Urgent Normal Normal",S," ");split("General Cardiology Emergency Pediatrics Surgery Orthopedics",D," ")
    print "id,name,age,symptoms,severity,arrival,burst,department"; t=0
    for(i=1;i<=n;i++){t+=int(rand()*4);printf "%d,%s,%d,symptom,%s,%d,%d,%s\n",i,N[1+int(rand()*10)],1+int(rand()*85),S[1+int(rand()*4)],t,1+int(rand()*9),D[1+int(rand()*6)]}}'
}
