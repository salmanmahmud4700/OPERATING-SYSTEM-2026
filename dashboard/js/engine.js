/* engine.js - JS port of core/sim.awk; must give identical results */
(function(root){
const SRK={Critical:0,Urgent:1,Normal:2},ALGOS=['fcfs','sjf','srtf','rr','prio-np','prio-p','aging','mlfq'];
const rnd=x=>Math.floor(x*100+0.5)/100,f2=x=>rnd(x).toFixed(2);
function parseCSV(t){return t.replace(/\r/g,'').split('\n').filter(Boolean).slice(1).map(l=>{const c=l.split(',');return{id:+c[0],name:c[1],age:+c[2],symptoms:c[3],sev:c[4],arrival:+c[5],burst:+c[6],dept:c[7]}})}
function simulate(P,ALGO,o){
 const N=o.doctors,Q=o.quantum,AG=o.aging||5,n=P.length,pre=['srtf','prio-p','aging','mlfq'].includes(ALGO);
 const Z=()=>new Array(n+1).fill(0),id=Z(),arr=Z(),bur=Z(),rem=Z(),sr=Z(),doc=Z(),aw=Z(),qt=Z(),lvl=Z(),slice=Z(),st=Z(),sf=Z(),fin=Z(),seq=Z(),arrd=Z(),key=Z(),elig=Z(),ch=Z(),pl=Z();
 P.forEach((p,k)=>{const i=k+1;id[i]=p.id;arr[i]=p.arrival;bur[i]=p.burst;rem[i]=p.burst;sr[i]=SRK[p.sev]});
 const ord=[];for(let i=1;i<=n;i++)ord.push(i);ord.sort((a,b)=>arr[a]-arr[b]||id[a]-id[b]);ord.forEach((i,k)=>seq[i]=k+1);
 const mk=i=>{const r=doc[i]>0?0.5:0;switch(ALGO){case'fcfs':return seq[i];case'sjf':return bur[i]*1e6+seq[i];case'prio-np':return sr[i]*1e6+seq[i];
  case'srtf':return rem[i]*1e6+seq[i]-r;case'prio-p':return sr[i]*1e6+seq[i]-r;
  case'aging':return Math.max(0,sr[i]-Math.floor(aw[i]/AG))*1e6+seq[i]-r;case'rr':return qt[i];default:return lvl[i]*1e9+qt[i]}};
 const departments=[...new Set(P.map(p=>p.dept))],pool=Array.from({length:N+1},(_,d)=>d&&N>=departments.length?(departments[d-1]||'Any'):'Any'),cap=[o.beds??20,o.icu??4,o.ot??2,o.vent??3];
 const needs=i=>[1,P[i-1].sev==='Critical'?1:0,P[i-1].dept==='Surgery'&&P[i-1].sev!=='Normal'?1:0,P[i-1].sev==='Critical'?1:0];
 const run=new Array(N+1).fill(0),ls=new Array(N+1).fill(0),segs=[];let t=0,done=0,qc=0,busy=0,cs=0;
 while(done<n&&t<100000){
  for(const i of ord)if(arr[i]===t){arrd[i]=1;qt[i]=qc++}
  for(let i=1;i<=n;i++){elig[i]=arrd[i]&&rem[i]>0?1:0;ch[i]=0;pl[i]=0;if(elig[i])key[i]=mk(i)}
  const nr=new Array(N+1).fill(0),used=[0,0,0,0];
  const emergency=P.findIndex(p=>p.id===o.emergency)+1,emActive=emergency>0&&elig[emergency];
  if(emActive)key[emergency]=-1e15;
  const compatible=(d,i)=>pool[d]==='Any'||pool[d]===P[i-1].dept;
  const fit=i=>needs(i).every((x,j)=>used[j]+x<=cap[j]);
  const reserve=(d,i)=>{nr[d]=i;ch[i]=1;needs(i).forEach((x,j)=>used[j]+=x)};
  if(!pre&&!emActive)for(let d=1;d<=N;d++)if(run[d]>0)reserve(d,run[d]);
  const ordered=ord.filter(i=>elig[i]&&!ch[i]).sort((a,b)=>key[a]-key[b]||a-b);
  for(const i of ordered){if(!fit(i))continue;let d=doc[i]&&!nr[doc[i]]&&compatible(doc[i],i)?doc[i]:0;
   if(!d)for(let j=1;j<=N;j++)if(!nr[j]&&pool[j]===P[i-1].dept){d=j;break}
   if(!d)for(let j=1;j<=N;j++)if(!nr[j]&&compatible(j,i)){d=j;break}
   if(d)reserve(d,i);
  }
  for(let d=1;d<=N;d++)if(run[d]>0&&run[d]!==nr[d]){const i=run[d];cs++;slice[i]=0;doc[i]=0}
  for(let d=1;d<=N;d++){run[d]=nr[d];const i=run[d];if(i>0){doc[i]=d;
   if(!sf[i]){sf[i]=1;st[i]=t}
   rem[i]--;slice[i]++;busy++;if(ALGO!=='aging')aw[i]=0;
   if(ls[d]>0&&segs[ls[d]-1].i===i&&segs[ls[d]-1].e===t)segs[ls[d]-1].e=t+1;else{segs.push({d,i,s:t,e:t+1});ls[d]=segs.length}
   if(rem[i]===0){fin[i]=t+1;done++;run[d]=0;doc[i]=0}
   else if(ALGO==='rr'&&slice[i]>=Q){slice[i]=0;qt[i]=qc++;run[d]=0;doc[i]=0;cs++}
   else if(ALGO==='mlfq'&&lvl[i]<2&&slice[i]>=Q*(lvl[i]+1)){lvl[i]++;slice[i]=0;qt[i]=qc++;run[d]=0;doc[i]=0;cs++}}}
  for(let i=1;i<=n;i++)if(arrd[i]&&rem[i]>0&&doc[i]===0){aw[i]++;if(ALGO==='mlfq'&&lvl[i]>0&&aw[i]>=AG*4){lvl[i]--;aw[i]=0;qt[i]=qc++}}
  t++}
 let sw=0,stt=0,srr=0,s1=0,s2=0,cw=0,cn=0;const pats=[];
 for(let i=1;i<=n;i++){const tat=fin[i]-arr[i],w=tat-bur[i],r=st[i]-arr[i];sw+=w;stt+=tat;srr+=r;s1+=w+1;s2+=(w+1)*(w+1);if(P[i-1].sev==='Critical'){cw+=w;cn++}
  pats.push({id:id[i],name:P[i-1].name,start:st[i],fin:fin[i],wait:w,tat,resp:r})}
 if(done!==n)throw Error("Simulation exceeded time limit or resources unavailable");
 const metrics={wait:rnd(sw/n),tat:rnd(stt/n),resp:rnd(srr/n),thr:rnd(n/t),util:rnd(busy/(N*t)*100),fair:rnd(s1*s1/(n*s2)),crit:rnd(cn?cw/cn:0),cs,makespan:t};
 return{algo:ALGO,doctors:N,quantum:Q,pool:pool.slice(1),segments:segs.map(s=>[id[s.i],s.d,s.s,s.e]),patients:pats,metrics};
}
function toText(r){const m=r.metrics;let o=`ALGO ${r.algo} DOCTORS ${r.doctors} Q ${r.quantum}\n`;
 r.patients.forEach(p=>o+=`P ${p.id} ${p.start} ${p.fin} ${p.wait} ${p.tat} ${p.resp}\n`);
 r.segments.forEach(s=>o+=`S ${s[1]} ${s[0]} ${s[2]} ${s[3]}\n`);
 return o+`M wait=${f2(m.wait)} tat=${f2(m.tat)} resp=${f2(m.resp)} thr=${f2(m.thr)} util=${f2(m.util)} fair=${f2(m.fair)} crit=${f2(m.crit)} cs=${m.cs} makespan=${m.makespan}\n`}
function recommend(P){const c=P.filter(p=>p.sev==='Critical').length/P.length,b=P.map(p=>p.burst),mx=Math.max(...b),mn=Math.min(...b);
 if(c>0.25)return{algo:'aging',reason:'Many critical patients: priority scheduling with aging serves them first without starving others.'};
 if(mx/mn>=4)return{algo:'srtf',reason:'Highly varied consultation times: SRTF minimises average waiting.'};
 return{algo:'rr',reason:'Similar consultation times: Round Robin gives fair, bounded response.'}}

const NEED={Critical:3,Urgent:2,Normal:1},MX={Critical:[2,1,2],Urgent:[1,2,0],Normal:[0,0,1]};
function memory(P,FIT,wards){const h=wards.split(',').map(Number),n=P.length,ord=P.map((p,i)=>i).sort((a,b)=>P[a].arrival-P[b].arrival||P[a].id-P[b].id);let o=`MEM ${FIT}\n`,pl=0;
 for(const i of ord){const nd=NEED[P[i].sev];let b=-1;for(let j=0;j<h.length;j++)if(h[j]>=nd){if(FIT==='first'){b=j;break}if(b<0||(FIT==='best'&&h[j]<h[b])||(FIT==='worst'&&h[j]>h[b]))b=j}
  if(b>=0){h[b]-=nd;o+=`A ${P[i].id} ward${b+1} ${nd}\n`;pl++}else o+=`U ${P[i].id} ${nd}\n`}
 let tf=0,lg=0;h.forEach((v,j)=>{o+=`H ward${j+1} ${v}\n`;tf+=v;if(v>lg)lg=v});
 return o+`M fit=${FIT} placed=${pl} unplaced=${n-pl} free=${tf} largest=${lg} extfrag=${f2(tf?(1-lg/tf)*100:0)}\n`}
function banker(P,tot,at){const L=P.filter(p=>p.arrival<=at),S=[0,0,0],M=[],A=[];L.forEach(p=>{const m=MX[p.sev];M.push(m);const a=m.map(x=>Math.floor((x+1)/2));A.push(a);a.forEach((x,r)=>S[r]+=x)});
 const av=tot.map((x,r)=>x-S[r]),fmt=`avail=${av.join(',')}`;
 if(av.some(x=>x<0))return`BANKER UNSAFE overcommitted ${fmt}\n`;
 const wk=av.slice(),dn=L.map(()=>0),seq=[];let prog=1;
 while(seq.length<L.length&&prog){prog=0;L.forEach((p,i)=>{if(dn[i])return;if(M[i].every((x,r)=>x-A[i][r]<=wk[r])){dn[i]=1;prog=1;A[i].forEach((x,r)=>wk[r]+=x);seq.push(p.id)}})}
 return seq.length===L.length?`BANKER SAFE seq=${seq.join(' ')} ${fmt}\n`:`BANKER UNSAFE ${fmt}\n`}
function deadlock(text){const E=text.replace(/\r/g,'').split('\n').filter(l=>l.trim()).map(l=>l.trim().split(/\s+/)).filter(e=>e.length>=2),nodes=[];
 E.forEach(e=>[e[0],e[1]].forEach(x=>{if(!nodes.includes(x))nodes.push(x)}));
 const col={},stk=[];let cyc=null;
 const dfs=u=>{col[u]=1;stk.push(u);for(const e of E){if(cyc)break;if(e[0]!==u)continue;const v=e[1];if(col[v]===1)cyc=stk.slice(stk.indexOf(v)).join('>');else if(!col[v])dfs(v)}col[u]=2;stk.pop()};
 for(const u of nodes)if(!col[u]&&!cyc)dfs(u);
 return cyc?`DEADLOCK yes ${cyc}\n`:`DEADLOCK no\n`}
const DEMO='P1 R1\nR1 P2\nP2 R2\nR2 P1\n',SAFE='P1 R1\nR1 P2\nP2 R2\n';
function resText(P,c){c=c||{};return['first','best','worst'].map(f=>memory(P,f,c.wards||'4,8,3,5')).join('')+banker(P,[c.icu||4,c.ot||2,c.vent||3],c.atime===undefined?2:c.atime)+deadlock(DEMO)+deadlock(SAFE)}
const api={ALGOS,parseCSV,simulate,toText,recommend,memory,banker,deadlock,resText,DEMO,SAFE};
if(typeof module!=='undefined')module.exports=api;else root.NexusEngine=api;
})(typeof window!=='undefined'?window:this);
