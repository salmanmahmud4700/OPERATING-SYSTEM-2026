#!/usr/bin/env bash
# memory.sh - Bed/Ward allocation: First/Best/Worst Fit. Need: Critical=3 beds, Urgent=2, Normal=1.
mem_run() { # fit csv wards(e.g. 4,8,3,5)
  case $1 in first|best|worst) ;; *) die "fit must be first|best|worst";; esac
  [[ $3 =~ ^[1-9][0-9]*(,[1-9][0-9]*)*$ ]] || die "wards must look like 4,8,3,5"
  patients_validate "$2" >/dev/null 2>&1 || die "Invalid CSV: $2"
  awk -F, -v FIT="$1" -v WARDS="$3" '
  function rnd(x){return int(x*100+0.5)/100}
  BEGIN{NEED["Critical"]=3;NEED["Urgent"]=2;NEED["Normal"]=1;w=split(WARDS,h,",")}
  NR>1&&NF{gsub(/\r/,"");n++;id[n]=$1;arr[n]=$6+0;nd[n]=NEED[$5]}
  END{for(i=1;i<=n;i++)ord[i]=i
   for(i=2;i<=n;i++){x=ord[i];j=i-1;while(j>=1&&(arr[ord[j]]>arr[x]||(arr[ord[j]]==arr[x]&&id[ord[j]]+0>id[x]+0))){ord[j+1]=ord[j];j--};ord[j+1]=x}
   printf "MEM %s\n",FIT
   for(k=1;k<=n;k++){i=ord[k];b=0
    for(j=1;j<=w;j++)if(h[j]+0>=nd[i]){if(FIT=="first"){b=j;break}if(b==0||(FIT=="best"&&h[j]+0<h[b]+0)||(FIT=="worst"&&h[j]+0>h[b]+0))b=j}
    if(b){h[b]=h[b]-nd[i];printf "A %s ward%d %d\n",id[i],b,nd[i];pl++}else printf "U %s %d\n",id[i],nd[i]}
   for(j=1;j<=w;j++){printf "H ward%d %d\n",j,h[j];tf+=h[j];if(h[j]+0>lg)lg=h[j]+0}
   printf "M fit=%s placed=%d unplaced=%d free=%d largest=%d extfrag=%.2f\n",FIT,pl,n-pl,tf,lg,rnd(tf?(1-lg/tf)*100:0)}' "$2"
}
