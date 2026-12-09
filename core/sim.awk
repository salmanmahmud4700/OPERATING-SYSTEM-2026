# sim.awk - unit-tick scheduler for all algorithms (mirrors dashboard/js/engine.js exactly)
function rnd(x){return int(x*100+0.5)/100}
function mk(i,  a,r){r=(doc[i]>0)?0.5:0
 if(ALGO=="fcfs")return seq[i]
 if(ALGO=="sjf")return bur[i]*1000000+seq[i]
 if(ALGO=="prio-np")return sr[i]*1000000+seq[i]
 if(ALGO=="srtf")return rem[i]*1000000+seq[i]-r
 if(ALGO=="prio-p")return sr[i]*1000000+seq[i]-r
 if(ALGO=="aging"){a=sr[i]-int(aw[i]/AG);if(a<0)a=0;return a*1000000+seq[i]-r}
 if(ALGO=="rr")return qt[i]
 return lvl[i]*1000000000+qt[i]}
function compatible(d,i){return pool[d]=="Any"||pool[d]==dep[i]}
function need(i,j){if(j==1)return 1;if(j==2||j==4)return sev[i]=="Critical";return dep[i]=="Surgery"&&sev[i]!="Normal"}
function fits(i, j){for(j=1;j<=4;j++)if(used[j]+need(i,j)>cap[j])return 0;return 1}
function reserve(d,i, j){nr[d]=i;ch[i]=1;for(j=1;j<=4;j++)used[j]+=need(i,j)}
BEGIN{FS=",";cap[1]=BEDS;cap[2]=ICU;cap[3]=OT;cap[4]=VENT;SRK["Critical"]=0;SRK["Urgent"]=1;SRK["Normal"]=2}
NR>1&&NF{gsub(/\r/,"");n++;id[n]=$1;nm[n]=$2;sev[n]=$5;arr[n]=$6+0;bur[n]=$7+0;rem[n]=$7+0;sr[n]=SRK[$5];dep[n]=$8;if(!seenDept[$8]++){departments[++nd]=$8};if(id[n]+0==EM+0&&EM!="")em=n}
END{
 for(i=1;i<=n;i++)ord[i]=i
 for(i=2;i<=n;i++){x=ord[i];j=i-1;while(j>=1&&(arr[ord[j]]>arr[x]||(arr[ord[j]]==arr[x]&&id[ord[j]]+0>id[x]+0))){ord[j+1]=ord[j];j--};ord[j+1]=x}
 for(i=1;i<=n;i++)seq[ord[i]]=i
 pre=(ALGO=="srtf"||ALGO=="prio-p"||ALGO=="aging"||ALGO=="mlfq")
 for(d=1;d<=N;d++)pool[d]=(N>=nd&&d<=nd)?departments[d]:"Any"
 t=0;done=0;qc=0;ns=0;busy=0;cs=0
 while(done<n&&t<100000){
  for(k=1;k<=n;k++){i=ord[k];if(arr[i]==t){arrd[i]=1;qt[i]=qc++}}
  for(i=1;i<=n;i++){elig[i]=(arrd[i]&&rem[i]>0)?1:0;ch[i]=0;pl[i]=0;if(elig[i])key[i]=mk(i)}
  for(j=1;j<=4;j++)used[j]=0
  for(d=1;d<=N;d++)nr[d]=0
  emActive=(em>0&&elig[em]);if(emActive)key[em]=-1000000000000000
  if(!pre&&!emActive)for(d=1;d<=N;d++)if(run[d]>0)reserve(d,run[d])
  for(i=1;i<=n;i++)tried[i]=0
  for(c=1;c<=n;c++){b=0;for(i=1;i<=n;i++)if(elig[i]&&!ch[i]&&!tried[i]&&(b==0||key[i]<key[b]))b=i;if(b==0)break;tried[b]=1;if(!fits(b))continue
   d=0;if(doc[b]>0&&!nr[doc[b]]&&compatible(doc[b],b))d=doc[b]
   if(!d)for(j=1;j<=N;j++)if(!nr[j]&&pool[j]==dep[b]){d=j;break}
   if(!d)for(j=1;j<=N;j++)if(!nr[j]&&compatible(j,b)){d=j;break}
   if(d)reserve(d,b)
  }
  for(d=1;d<=N;d++)if(run[d]>0&&run[d]!=nr[d]){i=run[d];cs++;slice[i]=0;doc[i]=0}
  for(d=1;d<=N;d++){run[d]=nr[d];i=run[d];if(i>0){doc[i]=d
   if(!sf[i]){sf[i]=1;st[i]=t}
   rem[i]--;slice[i]++;busy++;if(ALGO!="aging")aw[i]=0
   if(ls[d]>0&&sp[ls[d]]==i&&se[ls[d]]==t)se[ls[d]]=t+1
   else{ns++;sd[ns]=d;sp[ns]=i;ss[ns]=t;se[ns]=t+1;ls[d]=ns}
   if(rem[i]==0){fin[i]=t+1;done++;run[d]=0;doc[i]=0}
   else if(ALGO=="rr"&&slice[i]>=Q){slice[i]=0;qt[i]=qc++;run[d]=0;doc[i]=0;cs++}
   else if(ALGO=="mlfq"&&lvl[i]<2&&slice[i]>=Q*(lvl[i]+1)){lvl[i]++;slice[i]=0;qt[i]=qc++;run[d]=0;doc[i]=0;cs++}}}
  for(i=1;i<=n;i++)if(arrd[i]&&rem[i]>0&&doc[i]==0){aw[i]++;if(ALGO=="mlfq"&&lvl[i]>0&&aw[i]>=AG*4){lvl[i]--;aw[i]=0;qt[i]=qc++}}
  t++}
 if(done!=n||n==0){print "Simulation failed: empty input or time limit" > "/dev/stderr";exit 2}
 for(i=1;i<=n;i++){tat=fin[i]-arr[i];w=tat-bur[i];r=st[i]-arr[i];W[i]=w;T[i]=tat;R[i]=r;sw+=w;stt+=tat;srr+=r;fx=w+1;s1+=fx;s2+=fx*fx;if(sev[i]=="Critical"){cw+=w;cn++}}
 mw=rnd(sw/n);mt=rnd(stt/n);mr=rnd(srr/n);th=rnd(n/t);ut=rnd(busy/(N*t)*100);fr=rnd(s1*s1/(n*s2));cr=rnd(cn?cw/cn:0)
 if(FMT=="json"){
  printf "{\"algo\":\"%s\",\"doctors\":%d,\"quantum\":%d,\"pool\":[",ALGO,N,Q
  for(d=1;d<=N;d++)printf "%s\"%s\"",(d>1?",":""),pool[d]
  printf "],\"segments\":["
  for(s=1;s<=ns;s++)printf "%s[%s,%d,%d,%d]",(s>1?",":""),id[sp[s]],sd[s],ss[s],se[s]
  printf "],\"patients\":["
  for(i=1;i<=n;i++)printf "%s{\"id\":%s,\"name\":\"%s\",\"start\":%d,\"fin\":%d,\"wait\":%d,\"tat\":%d,\"resp\":%d}",(i>1?",":""),id[i],nm[i],st[i],fin[i],W[i],T[i],R[i]
  printf "],\"metrics\":{\"wait\":%.2f,\"tat\":%.2f,\"resp\":%.2f,\"thr\":%.2f,\"util\":%.2f,\"fair\":%.2f,\"crit\":%.2f,\"cs\":%d,\"makespan\":%d}}",mw,mt,mr,th,ut,fr,cr,cs,t
 } else {
  printf "ALGO %s DOCTORS %d Q %d\n",ALGO,N,Q
  for(i=1;i<=n;i++)printf "P %s %d %d %d %d %d\n",id[i],st[i],fin[i],W[i],T[i],R[i]
  for(s=1;s<=ns;s++)printf "S %d %s %d %d\n",sd[s],id[sp[s]],ss[s],se[s]
  printf "M wait=%.2f tat=%.2f resp=%.2f thr=%.2f util=%.2f fair=%.2f crit=%.2f cs=%d makespan=%d\n",mw,mt,mr,th,ut,fr,cr,cs,t}
}
