const C=CONFIG,$=i=>document.getElementById(i),cv=$('map'),cx=cv.getContext('2d'),calm=matchMedia('(prefers-reduced-motion:reduce)').matches;
const KEY='lastBeacon.v1',S3=Math.sqrt(3);
let meta={souls:0,nodes:{},fork:'b3a',runs:0,best:0,wins:0,hx:{},names:{},hero:'hangyeol',dex:{},root:{}},S=null,N=null,phase='title',tool=null,sel=-1,movingFrom=-1,merging=false,undo=[],msg='',speed=1,paused=false,acc=0,last=0,fx=[],dark=0,ox=0,oy=0,W=0,H=0,base=null;
let hist=[],shake=0;const esc=t=>String(t).replace(/[&<>"']/g,c=>'&#'+c.charCodeAt(0)+';'),HN=id=>esc((meta.names||{})[id]||HEROES[id].n);
/* 플레이 기록: 한 판을 문서 하나로 남긴다 */
let LG=null,LD=null,lt=0,rdb=null;
const newDay=()=>LD={day:S?S.day:1,sec:0,act:{},build:{},cards:[]};
function logStart(){if(LG)logEnd('첫날 포기');LG={id:Date.now().toString(36),at:new Date().toString().slice(0,24),hero:S.hero.id,diff:S.diff,ch:S.ch,nodes:Object.keys(S.nodes).length,days:[],end:'진행 중'};newDay();lt=performance.now()}
function rec(a,id){if(!LG)return;if(!LD)newDay();const n=performance.now();LD.sec+=Math.min(60,(n-lt)/1000);lt=n;LD.act[a]=(LD.act[a]||0)+1;if(a==='build')LD.build[id]=(LD.build[id]||0)+1;if(a==='sig')LD.sig=+id;if(a==='take'&&cards&&cards.o[id])LD.cards.push(cards.o[id].id+cards.o[id].r);if(a==='speed')LD.speed=+id}
function logDay(x){if(!LG)return;rec('_');delete LD.act._;LD.sec=Math.round(LD.sec);LG.days.push({...LD,...x});if(LG.days.length>40)LG.days.shift();newDay();logSend()}
function logEnd(e){if(!LG)return;LG.end=e;LG.why=S?S.log.slice(-2):[];logSend();try{const a=JSON.parse(localStorage.getItem(KEY+'.log')||'[]');a.push(LG);localStorage.setItem(KEY+'.log',JSON.stringify(a.slice(-20)))}catch(x){}LG=null}
let sending=Promise.resolve();function logSend(){if(!rdb||!LG)return;const d=JSON.parse(JSON.stringify(LG));sending=sending.then(()=>rdb.doc('runs/'+d.id).set(d)).catch(()=>{})}
Promise.resolve(window.claude?.use?.('db')).then(d=>{rdb=d||null;logSend()}).catch(()=>{});
const save=()=>{try{scanDex()}catch(e){}try{localStorage.setItem(KEY,JSON.stringify({meta,S:N?duskS:S,hist,LG}))}catch(e){}};
let duskS=null;
const ordinal=['','첫째','둘째','셋째','넷째','다섯째','여섯째','일곱째','여덟째'];
const DESC={beacon:'주변 2칸을 밝히고 3칸 안의 봉수대와 이어진다. 3곳마다 명령 +1. 숫자는 새로 밝아질 칸 수.',lumber:'매일 목재. 숲에서 +50%, 본진에서 멀수록 더 번다.',farm:'매일 군량. 들에서 +50%, 본진에서 멀수록 더 번다.',shrine:'매일 신력. 비기에 쓴다.',wall:'적의 길을 막는다. 원귀와 그슨새는 지나간다.',cannon:'사거리 3칸. 맞은 곳 주변까지 피해를 준다. 불이 켜져 있어야 쏜다.',archer:'사거리 3칸, 산에서 +1. 그슨새에게 2배, 원귀에게 절반.',spear:'곁의 적을 셋까지 붙잡는다. 야광귀에게 2배, 그슨새에게 절반.',monk:'곁의 적을 셋까지 붙잡는다. 원귀에게 피해 2배.'};
const EDESC={spirit:'본진으로 곧장 오며 목책을 통과한다. 어두운 칸에서는 보이지 않는다. 승병이 강하다.',fly:'날아와 봉수대와 생산 건물을 노린다. 궁수가 강하다.',fast:'빠르게 달려와 자원을 훔쳐 달아난다. 창병이 강하다.'};
const TN={plain:'빈 땅',forest:'숲',mount:'산',field:'들',sea:'바다',ruin:'옛터'};

