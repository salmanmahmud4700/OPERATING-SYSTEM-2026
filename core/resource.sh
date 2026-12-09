#!/usr/bin/env bash
# resource.sh - Banker's safety check (ICU, OT, Ventilator) + deadlock detection on a resource-allocation graph
banker_run() { # csv ICU OT VENT atime
  patients_validate "$1" >/dev/null 2>&1 || die "Invalid CSV: $1"
  awk -F, -v TI="$2" -v TO="$3" -v TV="$4" -v AT="$5" '
  BEGIN{MX["Critical"]="2 1 2";MX["Urgent"]="1 2 0";MX["Normal"]="0 0 1"}
  NR>1&&NF{gsub(/\r/,"");if($6+0<=AT+0){n++;id[n]=$1;split(MX[$5],m," ");for(r=1;r<=3;r++){M[n,r]=m[r]+0;A[n,r]=int((m[r]+1)/2);S[r]+=A[n,r]}}}
  END{av[1]=TI-S[1];av[2]=TO-S[2];av[3]=TV-S[3]
   if(av[1]<0||av[2]<0||av[3]<0){printf "BANKER UNSAFE overcommitted avail=%d,%d,%d\n",av[1],av[2],av[3];exit}
   for(r=1;r<=3;r++)wk[r]=av[r]
   cnt=0;prog=1
   while(cnt<n&&prog){prog=0;for(i=1;i<=n;i++)if(!dn[i]){ok=1;for(r=1;r<=3;r++)if(M[i,r]-A[i,r]>wk[r])ok=0
     if(ok){dn[i]=1;cnt++;prog=1;for(r=1;r<=3;r++)wk[r]+=A[i,r];seq=seq (seq==""?"":" ") id[i]}}}
   if(cnt==n)printf "BANKER SAFE seq=%s avail=%d,%d,%d\n",seq,av[1],av[2],av[3]
   else printf "BANKER UNSAFE avail=%d,%d,%d\n",av[1],av[2],av[3]}' "$1"
}
deadlock_run() { # edge-file ("from to" per line)
  [[ -f $1 ]] || die "Graph file not found: $1"
  awk '
  function add(x,  q){for(q=1;q<=nn;q++)if(nl[q]==x)return;nl[++nn]=x}
  function dfs(u,  k,v,q,s){col[u]=1;stk[++sp]=u
   for(k=1;k<=ne&&!found;k++)if(ef[k]==u){v=et[k]
    if(col[v]==1){s="";for(q=1;q<=sp;q++){if(stk[q]==v)on=1;if(on)s=s (s==""?"":">") stk[q]};on=0;cyc=s;found=1}
    else if(col[v]==0)dfs(v)}
   col[u]=2;sp--}
  NF>=2{ef[++ne]=$1;et[ne]=$2;add($1);add($2)}
  END{for(u=1;u<=nn&&!found;u++)if(col[nl[u]]==0)dfs(nl[u])
   if(found)print "DEADLOCK yes " cyc; else print "DEADLOCK no"}' "$1"
}
res_text() { # csv -> all memory/banker/deadlock results
  local f
  for f in first best worst; do mem_run "$f" "$1" "$WARDS"; done
  banker_run "$1" "$ICU" "$OT" "$VENTILATORS" "$ATIME"
  deadlock_run "$NEXUS_ROOT/data/deadlock_demo.txt"; deadlock_run "$NEXUS_ROOT/data/deadlock_safe.txt"
}
