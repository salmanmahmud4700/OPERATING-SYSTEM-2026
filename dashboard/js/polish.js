/* polish.js - cyber UI layer: boot, glitch, particles, gauge, sparklines, rings, Chart.js charts, toasts, bed map, podium, Bangla */
(()=>{'use strict';
const $=id=>document.getElementById(id),C=$('content'),RM=matchMedia('(prefers-reduced-motion:reduce)').matches;
const css=n=>getComputedStyle(document.body).getPropertyValue(n).trim();
const PAL=['#00f0ff','#ff2bd6','#39ff88','#f5aa55','#79a0ff','#a487ec','#ed84d3','#9aaec4'];
/* ---- boot sequence ---- */
(()=>{const b=$('boot');let seen=false;try{seen=sessionStorage.getItem('nx-boot')==='1'}catch(e){}if(RM||seen){b.remove();return}const finish=()=>{try{sessionStorage.setItem('nx-boot','1')}catch(e){}b.remove()};$('bootText').textContent='NEXUS-OS INITIALIZING...';const sk=document.createElement('button');sk.id='bootSkip';sk.textContent='Skip';sk.onclick=finish;b.append(sk);setTimeout(finish,900)})();
/* ---- particles ---- */
(()=>{const c=$('particles'),x=c.getContext('2d');if(RM)return;let w,h;const pts=Array.from({length:45},()=>({x:Math.random(),y:Math.random(),v:.0002+Math.random()*.0004}));
 const rs=()=>{w=c.width=innerWidth;h=c.height=innerHeight};rs();addEventListener('resize',rs);
 (function f(){x.clearRect(0,0,w,h);x.fillStyle='#00f0ff';pts.forEach(p=>{p.y-=p.v;if(p.y<0)p.y=1;x.globalAlpha=.5;x.fillRect(p.x*w,p.y*h,2,2)});requestAnimationFrame(f)})()})();
/* ---- toasts / emergency banner ---- */
function toast(s,bad){const e=document.createElement('div');e.className='tst'+(bad?' bad':'');e.textContent=s;while($('toasts').children.length>=2)$('toasts').firstChild.remove();$('toasts').append(e);setTimeout(()=>e.remove(),3500)}
$('emergency').addEventListener('click',()=>{const b=$('emban');b.style.display='block';setTimeout(()=>b.style.display='none',4000)});
let seen=null,flags={};
function watchEvents(){const play=NXState().playing;const ev=[...document.querySelectorAll('#events .event')].map(e=>e.textContent);if(seen===null){seen=new Set(ev);return}
 ev.forEach(e=>{if(!seen.has(e)){seen.add(e);if(!play)return;if(/preempted/.test(e))toast(e.replace(/^T\+\d+/,'').trim().replace('Patient #','Patient #'),1);else if(/completed/.test(e))toast(e.replace(/^T\+\d+/,'').trim())}})}
/* ---- helpers ---- */
const reg=[];function mkChart(parent,title,cfg,h){const art=document.createElement('article');art.className='panel';art.innerHTML=`<div class="charthead"><h3></h3><button>PNG</button></div><div class="cjs"><canvas></canvas></div>`;art.querySelector('h3').textContent=title;parent.append(art);
 const tc=css('--text'),gc='#8899aa33';cfg.options=Object.assign({responsive:true,maintainAspectRatio:false,animation:false},cfg.options||{});
 const sc=cfg.options.scales=cfg.options.scales||{};if(cfg.type!=='radar')['x','y'].forEach(a=>{sc[a]=Object.assign({ticks:{color:tc},grid:{color:gc}},sc[a]||{});sc[a].ticks=Object.assign({color:tc},sc[a].ticks);if(sc[a].title)sc[a].title.color=tc});
 else sc.r={ticks:{display:false},grid:{color:gc},angleLines:{color:gc},pointLabels:{color:tc}};
 cfg.options.plugins=Object.assign({legend:{labels:{color:tc}}},cfg.options.plugins||{});
 const ch=new Chart(art.querySelector('canvas'),cfg);reg.push(ch);
 art.querySelector('button').onclick=()=>{const a=document.createElement('a');a.download=title.replace(/[^a-z0-9]/gi,'_')+'.png';const c=document.createElement('canvas');c.width=ch.canvas.width;c.height=ch.canvas.height;const g=c.getContext('2d');g.fillStyle=css('--panel')||'#10182c';g.fillRect(0,0,c.width,c.height);g.drawImage(ch.canvas,0,0);a.href=c.toDataURL();a.click()};return art}
const dropPanel=t=>[...document.querySelectorAll('#charts .panel')].forEach(p=>{const h=p.querySelector('h3');if(h&&h.textContent.trim()===t)p.remove()});
const trace=(S,a)=>Array.from({length:a.metrics.makespan+1},(_,i)=>NXLive.snapshot(S.P,a,i));
const dl=(svg,n)=>{};
/* ---- main post-render hook ---- */
function hook(){const S=NXState();if(!S.results||!S.results[S.algo])return;const a=S.results[S.algo],m=a.metrics,s=NXLive.snapshot(S.P,a,S.t),pg=S.page;
 reg.splice(0).forEach(c=>{try{c.destroy()}catch(e){}});
 const hd=$('heading');hd.dataset.t=hd.textContent;hd.classList.add('glitch');
 const charts=$('charts'),T=trace(S,a),tk=T.map((_,i)=>i);
 /* KPI sparklines */
 const ser={Patients:tk.map(i=>S.P.filter(p=>p.arrival<=i).length),Waiting:T.map(z=>z.waiting.length),Completed:T.map(z=>z.completed.length),'Avg wait':T.map(z=>z.completed.length?z.completed.reduce((q,p)=>q+p.wait,0)/z.completed.length:0),Utilization:T.map(z=>z.active.length/S.config.doctors*100),Switches:tk.map(i=>a.segments.filter(g=>g[3]<=i).length)};
 document.querySelectorAll('.kpi').forEach(k=>{const n=k.querySelector('small').textContent,v=ser[n];if(!v)return;const mx=Math.max(1,...v),pts=v.slice(0,S.t+1).map((y,i)=>`${i*100/Math.max(1,v.length-1)},${22-y/mx*20}`).join(' ');k.insertAdjacentHTML('beforeend',`<svg viewBox="0 0 100 24" preserveAspectRatio="none"><polyline points="${pts}" fill="none" stroke="#00f0ff" stroke-width="1.5"/></svg>`);
  const b=k.querySelector('b'),end=parseFloat(b.textContent);if(!RM&&!S.playing&&!isNaN(end)&&!b.dataset.cu){b.dataset.cu=1;const sfx=b.textContent.replace(/[\d.]/g,''),t0=performance.now();(function f(t1){const p=Math.min(1,(t1-t0)/600);b.textContent=(end*p).toFixed(end%1?2:0)+sfx;if(p<1)requestAnimationFrame(f)})(t0)}});
 /* gauge + bottleneck */
 const use=[['Doctors',s.active.length,S.config.doctors],['Beds',s.active.length,S.config.beds],['ICU',s.active.filter(z=>S.P.find(p=>p.id===z[0]).sev==='Critical').length,S.config.icu],['OT',s.active.filter(z=>{const p=S.P.find(p=>p.id===z[0]);return p.dept==='Surgery'&&p.sev!=='Normal'}).length,S.config.ot],['Ventilator',s.active.filter(z=>S.P.find(p=>p.id===z[0]).sev==='Critical').length,S.config.vent]].map(([n,v,mx])=>({n,v,mx,pc:Math.round(v/mx*100)}));
 const top=use.slice().sort((x,y)=>y.pc-x.pc)[0],u=Math.round(s.active.length/S.config.doctors*100),ang=-90+u*1.8;
 const gauge=`<article class="panel"><h3>Doctor utilization (live)</h3><svg class="gauge" viewBox="0 0 200 120"><path d="M20 100A80 80 0 0 1 180 100" fill="none" stroke="#263750" stroke-width="14"/><path d="M20 100A80 80 0 0 1 180 100" fill="none" stroke="${u>85?'#ff648a':'var(--accent)'}" stroke-width="14" stroke-dasharray="${251.3*u/100} 251.3" style="transition:stroke-dasharray .6s"/><g style="transform-origin:100px 100px;transform:rotate(${ang}deg);transition:transform .8s cubic-bezier(.3,1.6,.5,1)"><line x1="100" y1="100" x2="100" y2="34" stroke="#ff2bd6" stroke-width="3"/></g><circle cx="100" cy="100" r="6" fill="#ff2bd6"/><text x="100" y="118" text-anchor="middle" fill="${css('--text')}" font-size="14" font-family="Orbitron">${u}%</text></svg></article>`;
 const bott=`<article class="panel ${top.pc>=100?'pulse-r':''}"><h3>Bottleneck radar</h3><b style="font-size:22px;color:${top.pc>=100?'#ff648a':'var(--accent)'}">${top.n} ${top.pc}%</b><p>Most stressed resource right now</p>${use.map(r=>`<small>${r.n} ${r.v}/${r.mx}</small><div class="meter"><i style="width:${Math.min(100,r.pc)}%;background:${r.pc>=100?'#ff648a':r.pc>70?'#f5aa55':'var(--accent)'}"></i></div>`).join('')}</article>`;
 if((pg==='Overview'||pg==='Monitor')&&charts)charts.insertAdjacentHTML('beforebegin',`<div class="grid">${gauge}${bott}</div>`);
 /* countdown rings */
 document.querySelectorAll('.grid .panel').forEach(p=>{const h=p.querySelector('h3');if(!h||!/^Doctor \d/.test(h.textContent))return;const mt=p.textContent.match(/(\d+) min left/),w=parseFloat((p.querySelector('.meter i')||{style:{width:'0'}}).style.width)||0,r=18,cf=2*Math.PI*r;
  const busy=!!mt;p.querySelector('b').insertAdjacentHTML('afterend',`<svg class="ring" width="52" height="52" viewBox="0 0 44 44"><circle cx="22" cy="22" r="${r}" fill="none" stroke="#263750" stroke-width="4"/><circle cx="22" cy="22" r="${r}" fill="none" stroke="${busy?'#39ff88':'#555'}" stroke-width="4" stroke-dasharray="${cf*(100-w)/100} ${cf}" transform="rotate(-90 22 22)"/><text x="22" y="26" text-anchor="middle" font-size="11" fill="${css('--text')}">${busy?mt[1]:'-'}</text></svg>`)});
 /* Chart.js */
 if(charts){dropPanel('Patient state timeline');dropPanel('Doctor utilization');
  if(pg==='Overview'||pg==='Monitor')mkChart(charts,'Waiting / Running / Completed over time',{type:'line',data:{labels:tk,datasets:[['Waiting',T.map(z=>z.waiting.length)],['Running',T.map(z=>z.active.length)],['Completed',T.map(z=>z.completed.length)]].map(([l,d],i)=>({label:l,data:d,fill:true,stack:'s',borderColor:PAL[i*1+0===0?0:i===1?1:2],backgroundColor:['#f5aa5566','#00f0ff66','#39ff8866'][i],pointRadius:0,tension:.25}))},options:{scales:{y:{stacked:true}}}});
  if(pg==='Compare'||pg==='Reports'){dropPanel('Waiting / turnaround');dropPanel('Normalized metric radar');const A=NexusEngine.ALGOS,M=A.map(k=>S.results[k].metrics);
   mkChart(charts,'Algorithm comparison: waiting vs turnaround',{type:'bar',data:{labels:A,datasets:[{label:'Avg wait',data:M.map(x=>x.wait),backgroundColor:'#00f0ffaa'},{label:'Avg turnaround',data:M.map(x=>x.tat),backgroundColor:'#ff2bd6aa'}]}});
   const keys=['wait','tat','thr','fair','util'];mkChart(charts,'Metric radar (outer = better)',{type:'radar',data:{labels:['Wait','Turnaround','Throughput','Fairness','Utilization'],datasets:M.map((v,i)=>({label:A[i],borderColor:PAL[i%8],backgroundColor:PAL[i%8]+'18',borderWidth:1.5,pointRadius:2,data:keys.map(k=>{const mx=Math.max(.001,...M.map(z=>z[k]));return ['wait','tat'].includes(k)?1-v[k]/mx:v[k]/mx})}))}})}
  if(pg==='Heatmap'||pg==='Reports'){dropPanel('Arrival vs waiting time');dropPanel('Wait histogram');const W=a.patients;
   mkChart(charts,'Arrival time vs wait time',{type:'scatter',data:{datasets:[{label:'Patients',data:S.P.map(p=>({x:p.arrival,y:W.find(z=>z.id===p.id).wait})),backgroundColor:'#ff2bd6'}]},options:{scales:{x:{title:{display:true,text:'Arrival (min)'}},y:{title:{display:true,text:'Wait (min)'}}}}});
   const mx=Math.max(...W.map(p=>p.wait)),st=Math.max(1,Math.ceil((mx+1)/8)),bins=Array.from({length:8},(_,i)=>W.filter(p=>Math.floor(p.wait/st)===i).length);
   mkChart(charts,'Wait-time histogram',{type:'bar',data:{labels:bins.map((_,i)=>`${i*st}-${i*st+st-1}`),datasets:[{label:'Patients',data:bins,backgroundColor:'#39ff88aa'}]}})}}
 /* Resources: bed map */
 if(pg==='Resources'){const crit=s.active.filter(z=>S.P.find(p=>p.id===z[0]).sev==='Critical').length,res=s.waiting.filter(p=>p.sev==='Critical').length,occ=s.active.length-crit;let c='';for(let i=0;i<S.config.beds;i++){const k=i<crit?'icu':i<crit+occ?'occ':i<crit+occ+res?'res':'free';c+=`<span class="bm ${k}">${i+1}</span>`}
  C.insertAdjacentHTML('afterbegin',`<article class="panel"><h3>Ward bed map</h3><div class="bedmap">${c}</div><small>■ free &nbsp; <span style="color:#ecb65b">■</span> occupied &nbsp; <span style="color:#e96385">■</span> ICU &nbsp; <span style="color:#79a0ff">■</span> reserved (critical waiting)</small></article>`+bott);
  if(S.playing&&!flags.res&&top.pc>=100){toast(top.n+' full',1);flags.res=1}else if(top.pc<100)flags.res=0;
  if(/DEADLOCK yes/.test(C.textContent)&&!flags.dl){toast('Demo: intentional deadlock cycle');flags.dl=1}}else flags.dl=0;
 /* Race podium */
 if(pg==='Race'){const h=[...C.querySelectorAll('h3')].find(x=>/Podium/.test(x.textContent));if(h){while(h.nextElementSibling)h.nextElementSibling.remove();const o=NexusEngine.ALGOS.slice().sort((x,y)=>S.results[x].metrics.makespan-S.results[y].metrics.makespan).slice(0,3),med=['🥇','🥈','🥉'],ht=[120,90,70],ord=[1,0,2];h.insertAdjacentHTML('afterend',`<div class="podium">${ord.map(i=>`<div style="height:${ht[i]}px">${med[i]}<br><b>${o[i]}</b><br><small>${S.results[o[i]].metrics.makespan} min</small></div>`).join('')}</div>`)}}
 /* journey chips + flip board */
 document.querySelectorAll('td').forEach(td=>{if(/^Triage →/.test(td.textContent))td.innerHTML=td.textContent.split(' → ').map(x=>`<span class="bed ${/[✓●]/.test(x)?'occupied':''}">${x}</span>`).join(' → ')});
 document.querySelectorAll('.panel').forEach(p=>{const h=p.querySelector('h3');if(h&&h.textContent==='Live queue')p.querySelectorAll('tbody td').forEach((td,i)=>{td.classList.add('flip');td.style.animationDelay=(i%9)*30+'ms'})});
 if(S.lang)bn();watchEvents()}
/* ---- Bangla (full UI) ---- */
const BN={'Overview':'সারসংক্ষেপ','Patients':'রোগী','Waiting':'অপেক্ষমান','Completed':'সম্পন্ন','Avg wait':'গড় অপেক্ষা','Utilization':'ব্যবহার','Switches':'কনটেক্সট সুইচ','Live queue':'লাইভ সারি','Patient':'রোগী','Severity':'গুরুত্ব','Elapsed':'অতিবাহিত','Critical':'গুরুতর','Urgent':'জরুরি','Normal':'সাধারণ','Name':'নাম','Age':'বয়স','Symptoms':'উপসর্গ','Arrival':'আগমন','Burst':'পরামর্শ সময়','Department':'বিভাগ','Actions':'কার্যক্রম','Edit':'সম্পাদনা','Delete':'মুছুন','Token':'টোকেন','Run simulation':'সিমুলেশন চালান','+ Emergency':'+ জরুরি','Algorithm':'অ্যালগরিদম','Doctors':'ডাক্তার','Quantum':'কোয়ান্টাম','Patient registry':'রোগীর তালিকা','New patient':'নতুন রোগী','Add patient':'রোগী যোগ','AI triage':'এআই ট্রিয়াজ','Export CSV':'সিএসভি রপ্তানি','Doctor utilization (live)':'ডাক্তার ব্যবহার (লাইভ)','Bottleneck radar':'বাধা রাডার','Ward bed map':'ওয়ার্ড শয্যা মানচিত্র','Doctor-wise Gantt':'ডাক্তার অনুযায়ী গ্যান্ট','Scheduling trace':'সময়সূচি ট্রেস','Patient metrics':'রোগীর মেট্রিক্স','Start':'শুরু','Finish':'শেষ','Wait':'অপেক্ষা','Turnaround':'টার্নঅ্যারাউন্ড','Response':'রেসপন্স','Active resource allocation':'সক্রিয় সম্পদ বণ্টন','Deadlock graph':'ডেডলক গ্রাফ','Configuration':'কনফিগারেশন','Staffing simulator':'কর্মী সিমুলেটর','Export report':'প্রতিবেদন রপ্তানি','Print / Save PDF':'প্রিন্ট / পিডিএফ','Algorithm race / elapsed progress':'অ্যালগরিদম রেস','Run':'চালান','Step +1':'ধাপ +১','▶ Play':'▶ চালু','Ⅱ Pause':'Ⅱ বিরতি','EVENT STREAM':'ইভেন্ট স্ট্রিম','FIRST FIT':'ফার্স্ট ফিট','BEST FIT':'বেস্ট ফিট','WORST FIT':'ওয়ার্স্ট ফিট','BUSY':'ব্যস্ত','IDLE':'অলস','Available':'প্রস্তুত'};
const original=new WeakMap();
Object.assign(BN,{'Any':'যেকোনো','Best for critical':'গুরুতর রোগীর জন্য সেরা','Most stressed resource right now':'সবচেয়ে চাপে থাকা সম্পদ','Bottleneck radar':'বাধা রাডার'});
function bn(on=NXState().lang){document.documentElement.lang=on?'bn':'en';const w=document.createTreeWalker(document.body,NodeFilter.SHOW_TEXT);let n;while(n=w.nextNode()){if(/^(SCRIPT|STYLE|PRE|TEXTAREA)$/.test(n.parentNode.tagName))continue;if(!on){if(original.has(n)){n.nodeValue=original.get(n);original.delete(n)}continue}const t=n.nodeValue.trim();let v=BN[t];if(!v&&/^Doctor \d+ · /.test(t))v=t.replace('Doctor','ডাক্তার').replace('Any','যেকোনো');if(!v&&/ min left$/.test(t))v=t.replace(' min left',' মিনিট বাকি');if(!v&&/^RECOMMENDED/.test(t))v=t.replace('RECOMMENDED','সুপারিশ').replace('Measured best average wait','সর্বনিম্ন গড় অপেক্ষা').replace('best critical wait','সর্বনিম্ন গুরুতর অপেক্ষা');if(v){if(!original.has(n))original.set(n,n.nodeValue);n.nodeValue=n.nodeValue.replace(t,v)}}$('lang').textContent=on?'English':'বাংলা'}
$('lang').addEventListener('click',()=>setTimeout(()=>bn(),0));
/* ---- observe renders ---- */
let busy=false;const mo=new MutationObserver(()=>{if(busy)return;busy=true;mo.disconnect();try{hook()}catch(e){console.error(e)}mo.observe(C,{childList:true});busy=false});
mo.observe(C,{childList:true});setTimeout(()=>{try{mo.disconnect();hook()}finally{mo.observe(C,{childList:true})}},50);
})();
