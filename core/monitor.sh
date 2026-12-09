#!/usr/bin/env bash
# Derive monitoring timeline from scheduler trace, without any external runtime.
monitor_run(){
  sim_run "$1" "$2" "$3" "$4" text | awk -v CSV="$2" 'BEGIN{FS=",";while((getline line < CSV)>0){if(++row==1)continue;split(line,p,",");if(p[1]!=""){arr[p[1]]=p[6]+0;count++}}close(CSV);FS=" "} $1=="P"{fin[$2]=$4+0;if($4>last)last=$4} $1=="S"{for(t=$4;t<$5;t++)active[t]++} END{print "time,waiting,running,completed";for(t=0;t<=last;t++){a=0;c=0;for(i in arr){if(arr[i]<=t)a++;if(fin[i]<=t)c++}printf "%d,%d,%d,%d\n",t,a-c-active[t],active[t],c}}'
}
