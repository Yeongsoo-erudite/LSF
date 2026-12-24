/* ===== 수치는 모두 여기서 조정 ===== */
const CONFIG={
  days:8,nightSec:32,spawnSec:15,eSpeed:1.3,step:0.1,radius:5,hqHp:240,start:{wood:40,food:30,sp:5},cmd:4,cmdMax:8,beaconPerCmd:3,
  light:2,link:3,costGrow:1.1,distBonus:.15,refund:.75,rewinds:2,train:18,maxLv:5,tierMul:[1,1.15,2.3,2.6,5],upMul:[.7,2,1.4,4],hqUp:[25,70,50,140],hqMul:[1,1.15,1.8,2.1,3.4],lvAtk:.06,unitTier:{atk:[1,2.3,5.5],hp:[1,1.8,3.4]},heroTier:{at:[4,7,10],atk:[1,1.7,2.8,4.6],hp:[1,1.5,2.2,3.2]},promoteCost:[3,6],promoteLv:[3,5],
  build:{beacon:{n:'봉수대',cost:10,hp:60},lumber:{n:'벌목장',cost:15,hp:40,out:['wood',10]},farm:{n:'둔전',cost:15,hp:40,out:['food',8]},shrine:{n:'서낭당',cost:25,hp:40,out:['sp',3]},wall:{n:'목책',cost:8,hp:160},cannon:{n:'포루',cost:30,hp:75,atk:16,rg:3}},
  unit:{archer:{n:'궁수',cost:10,up:2,hp:66,atk:10,rg:3,good:'fly',bad:'spirit'},spear:{n:'창병',cost:10,up:2,hp:150,atk:13.5,rg:1,good:'fast',bad:'fly',melee:1},monk:{n:'승병',cost:12,up:2,hp:130,atk:12.5,rg:1,good:'spirit',melee:1}},
  enemy:{spirit:{n:'원귀',hp:1,sp:.5,atk:1},fly:{n:'그슨새',hp:.8,sp:.65,atk:1,fl:1},fast:{n:'야광귀',hp:.6,sp:1.05,atk:.7},boss:{n:'물귀신 장수',hp:9,sp:.35,atk:3,ty:'spirit',boss:1},tiger:{n:'새재의 범',hp:8,sp:.6,atk:3.4,ty:'fast',boss:1},horse:{n:'통곡하는 말',hp:8.5,sp:.7,atk:3.2,ty:'fast',boss:1},imugi:{n:'검은 이무기',hp:8,sp:.42,atk:3.2,ty:'fly',boss:1,fl:1},bulg:{n:'불가사리',hp:12,sp:.4,atk:3.4,ty:'fast',boss:1},dark:{n:'어둑시니',hp:12,sp:.33,atk:3.8,ty:'spirit',boss:1}},
  eHp:26,eHpGrow:1.77,eAtk:4.8,eAtkGrow:1.38,eBase:5,ePer:3.4,goldHp:3.5,midBossHp:3,
  signal:[null,{n:'풍년의 불',w:0,atk:.75,har:1.8,d:'내일 수확 +80%. 공격력 -25%'},{n:'파수의 불',w:8,atk:1,har:1,def:.85,def2:.45,d:'그슨새와 야광귀에게 받는 피해 절반, 도둑질을 막음, 궁수 사거리 +1'},{n:'돌격의 불',w:16,atk:1.3,sp:1.55,har:.8,d:'공격력 +30%, 원귀와 물귀신에게는 두 배. 숨은 원귀가 드러남. 내일 수확 -20%'}],
  syn:{base:.2,per:.1,max:1.2},hire:{cost:12,up:4},toss:{cd:4,dmg:17,r:1},
  ult:5,charm:4,spin:{start:6,cost:15,up:0,fest:8,min:4,perDay:2},coinP:.1,lvNeed:6,lvUp:3,reroll:3,cardMax:5,rarity:[.68,.26,.06],chest:[.58,.32,.10],winMul:1.5,nodeCost:30,nodeGrow:1.5
};
/*DATA*/
const DIFF={easy:{n:'쉬움',hp:.7,atk:.65,soul:.8,t:'천천히 익히며 즐긴다. 혼불 80%'},normal:{n:'보통',hp:1,atk:1,soul:1,t:'계획이 필요하다. 혼불 100%'},hard:{n:'어려움',hp:1.7,atk:1.45,soul:1.5,t:'성장을 마친 뒤의 도전. 혼불 150%'}};
/* 주인공은 모두 가상 인물 */
const HEROES={
 hangyeol:{n:'한결',role:'봉수군',hp:150,atk:12,rg:3,good:'fly',pass:'봉수대 비용 -20%',un:'되살아나는 불씨',ud:'무너진 봉수대를 되살리고, 모든 봉수대가 한꺼번에 타올라 두 칸 안의 요괴를 태운다.',st:'동료가 모두 쓰러진 밤, 홀로 불씨를 품고 내려왔다. 다시는 불을 꺼뜨리지 않으려 한다.',fit:'넓게 뻗는 전략'},
 yunseo:{n:'윤서',role:'의병장',hp:290,atk:25,rg:1,melee:1,good:'fast',pass:'병사 모집 군량 -30%, 두 칸 안 부대 공격력 +25%',un:'붉은 깃발',ud:'12초 동안 모든 부대의 공격력이 두 배가 된다.',st:'서당 훈장의 딸로 붓을 쥐고 자랐다. 고을이 불타던 날 붓을 놓고 칼을 들자 사람들이 뒤를 따랐다.',fit:'병사를 많이 모으는 전략'},
 haeun:{n:'해운',role:'승병장',hp:400,atk:27,rg:1,melee:1,good:'spirit',pass:'두 칸 안 부대가 매초 체력 6 회복, 새벽마다 본진 회복 2배',un:'범종 소리',ud:'모든 요괴를 5초 동안 멈추고 피해를 준다. 혼령에게는 두 배다.',st:'살생을 끊으려 산에 든 옛 군관이다. 떠도는 원혼을 재우려고 다시 산문을 나섰다.',fit:'좁게 지키는 전략'},
 seorin:{n:'서린',role:'화포장',hp:140,atk:14,rg:3,splash:1,pass:'포루 비용 -30%, 사거리 +1',un:'신기전 일제 사격',ud:'요괴가 가장 많이 모인 곳을 불화살로 뒤덮는다.',st:'군기시에서 쫓겨난 화약 장인이다. 아무도 믿지 않던 설계도를 전장에서 증명하려 한다.',fit:'시설로 막는 전략'}};
const SKILLS=[{id:'a',n:'무예',t:'주인공 공격력 +25%'},{id:'b',n:'강골',t:'주인공 체력 +30%, 전투 중 회복'},{id:'c',n:'통솔',t:'2칸 안 부대 공격력 +12%'},{id:'d',n:'축성',t:'건설 비용 -5%, 2칸 안 시설 피해 -15%'},{id:'e',n:'기합',t:'비기 신력 -1, 비기 효과 +20%'}];



const HT=['','각성','영웅','전설'];
/* 밤에 요괴의 혼을 모으면 셋 중 하나를 고른다 */
const CARDS={fire:{n:'불화살',t:'원거리 공격력 +20%',by:'cannon'},blade:{n:'칼바람',t:'근접 공격력 +22%',by:'wall'},bolt:{n:'번개',t:'3초마다 벼락 한 줄기',by:'shrine'},ring:{n:'불꽃 고리',t:'봉수대 곁의 요괴가 불에 탐',by:'beacon'},haste:{n:'잰손',t:'공격 속도 +12%',by:'farm'},ward:{n:'호신부',t:'받는 피해 -12%',by:'wall'},crit:{n:'급소',t:'9% 확률로 피해 3배',by:'cannon'},frost:{n:'서리',t:'요괴 이동 속도 -10%',by:'shrine'},wealth:{n:'재물운',t:'엽전 획득 +40%',by:'lumber'},luck:{n:'천운',t:'놀이판, 카드, 보물궤 운이 좋아짐. 3단이면 방망이 +1'}};
const EVO={bolt:{by:'haste',n:'천둥벼락',t:'벼락 피해 2배, 곁의 요괴까지 맞음'},ring:{by:'fire',n:'업화',t:'불꽃 피해 2배, 두 칸까지 번짐'},crit:{by:'luck',n:'일격필살',t:'급소 피해가 3배에서 6배로'}};
const REEL=['archer','spear','monk','wood','food','sp','wild'];
const NODES=[
 {b:'봉수',id:'b1',d:1,n:'돌 봉수대',t:'봉수대 체력 +40%'},{b:'봉수',id:'b2',d:2,n:'새벽 파발',t:'하루 명령 +1'},{b:'봉수',id:'b3',d:3,fork:[['b3a','천 리 봉화','연결 거리 +1칸, 봉수대 비용 -20%'],['b3b','그물 봉화','봉수대 둘 이상과 이어진 봉수대 곁은 수확·공격 +30%']]},
 {b:'살림',id:'e1',d:1,n:'비축 목재',t:'시작 목재 +20'},{b:'살림',id:'e2',d:2,n:'물물교환',t:'하루 한 번, 목재와 군량을 15 대 12로 교환'},{b:'살림',id:'e3',d:3,n:'밤샘 부역',t:'하루 한 번, 내일 수확을 절반으로 줄이고 명령 +2'},
 {b:'병법',id:'m1',d:1,n:'매서운 시위',t:'부대 공격력 +15%'},{b:'병법',id:'m2',d:2,n:'숲속 매복',t:'숲에 있는 부대 공격력 +30%'},{b:'병법',id:'m3',d:3,n:'백전노장',t:'병사가 경험을 두 배로 쌓음'},
 {b:'신령',id:'s1',d:1,n:'품속 부적',t:'시작 신력 +4'},{b:'신령',id:'s2',d:2,n:'부적 쓰기',t:'신력 4로 부대 하나의 오늘 밤 공격력 2배'},{b:'신령',id:'s3',d:3,n:'앞선 꿈',t:'내일 밤의 요괴와 방향까지 미리 보임'},
 {b:'봉수',id:'b4',d:4,n:'이어받은 봉화',t:'본진 2단과 봉수대 하나로 시작'},{b:'살림',id:'e4',d:4,n:'객주의 벗',t:'시작 엽전 +12, 품꾼 반값'},{b:'병법',id:'m4',d:4,n:'훈련도감',t:'새로 모은 병사가 2단에서 시작'},{b:'신령',id:'s4',d:4,n:'도깨비 벗',t:'놀이판을 하루 한 번 더 돌림'}];
const SIDE=['동쪽','남동쪽','남서쪽','서쪽','북서쪽','북동쪽'];
const E=(()=>{
  const C=CONFIG,R=C.radius,cells=[],key=(q,r)=>q+','+r,ix={};
  for(let q=-R;q<=R;q++)for(let r=Math.max(-R,-q-R);r<=Math.min(R,-q+R);r++){ix[key(q,r)]=cells.length;cells.push({q,r,x:1.5*q,y:Math.sqrt(3)*(r+q/2)})}
  const D=cells.map(a=>cells.map(b=>(Math.abs(a.q-b.q)+Math.abs(a.r-b.r)+Math.abs(a.q+a.r-b.q-b.r))/2));
  const NB=cells.map((_,i)=>cells.map((_,j)=>j).filter(j=>D[i][j]===1)),HQ=ix['0,0'];
  const side=i=>((Math.round(Math.atan2(cells[i].y,cells[i].x)/(Math.PI/3))%6)+6)%6;
  const rnd=S=>{let t=S.rs=(S.rs+0x6D2B79F5)|0;t=Math.imul(t^t>>>15,t|1);t^=t+Math.imul(t^t>>>7,t|61);return((t^t>>>14)>>>0)/4294967296};
  const pick=(S,a)=>a[Math.floor(rnd(S)*a.length)];
  const MC={};
  function mods(k,br){const id=k+':'+(br||'');if(MC[id])return MC[id];const m={atk:1,hp:1,cd:1,out:1,vs:{}};for(let l=1;l<=(br||'').length;l++){const x=TREE[k]&&TREE[k][br.slice(0,l)];if(!x)continue;for(const q in x.m){const v=x.m[q];if(q==='vs')for(const t in v)m.vs[t]=(m.vs[t]||1)*v[t];else if(q==='atk'||q==='hp'||q==='cd'||q==='out')m[q]*=v;else m[q]=(m[q]||0)+v}}return MC[id]=m}
  const M=(S,o)=>o.k==='hero'?mods(S.hero.id,S.hero.br):o.k==='hq'?mods('hq',S.hqBr):mods(o.k,o.br);
  const root=(S,k)=>(S.root&&S.root[k])||0,rA=S=>1+.06*root(S,'atk'),rH=S=>1+.07*root(S,'hp'),rO=S=>1+.06*root(S,'out');
  const rbr=(S,n)=>{let b='';for(let i=0;i<n;i++)b+=rnd(S)<.5?'a':'b';return b};
  const cntE=(n,S)=>Math.round((C.eBase+C.ePer*n)*(CH[S.ch].num||1));
  function newRun(meta,seed,hid){hid=HEROES[hid]?hid:'hangyeol';const ch=CH[meta.ch]?meta.ch:1;
    const S={rs:seed|0,day:1,cmd:0,...C.start,nodes:Object.assign({},meta.nodes),fork:meta.fork||'b3a',terr:[],occ:cells.map(()=>null),plans:[],kills:0,maxLit:0,scouted:0,moves:0,five:0,tired:0,hungry:0,traded:0,toiled:0,hq:C.hqHp,log:[],rew:C.rewinds,...LUCK(),root:{...(meta.root||{})},diff:DIFF[meta.diff]?meta.diff:'normal',ch};
    if(S.nodes.e1)S.wood+=20;if(S.nodes.s1)S.sp+=4;if(S.nodes.e4)S.coin+=12;const dp=meta.dexP||0;if(dp>0)S.wood+=10;if(dp>1)S.sp+=3;if(dp>2)S.coin+=8;if(dp>3)S.dexc=1;S.hq=hqMax(S);
    S.terr=cells.map((_,i)=>{const d=D[i][HQ],s=side(i),v=rnd(S);if(d===R&&s<3&&CH[ch].coast)return v<.75?'sea':'plain';const m=CH[ch].mix;return v<m[0]?'forest':v<m[1]?'mount':v<m[2]?'field':'plain'});
    S.terr[HQ]='mount';const near=NB[HQ].slice().sort(()=>rnd(S)-.5);['forest','forest','field','field','plain','mount'].forEach((t,k)=>S.terr[near[k]]=t);
    const ru=cells.map((_,i)=>i).filter(i=>D[i][HQ]===3||D[i][HQ]===2);for(let k=0;k<3;k++)S.terr[pick(S,ru)]='ruin';if(CH[ch].river)cells.forEach((c,i)=>{const w=c.y+Math.sin(c.x*.55)*.5;if(Math.abs(w-3.4)<.88&&D[i][HQ]>1)S.terr[i]='sea'});if(CH[ch].walls)cells.map((_,i)=>i).filter(i=>D[i][HQ]===2&&!['sea','ruin'].includes(S.terr[i])).sort(()=>rnd(S)-.5).slice(0,5).forEach(i=>{S.occ[i]={k:'wall',hp:0,xp:0,lv:2};S.occ[i].hp=hpOf({...S,hero:{id:hid,br:'',sk:{}}},S.occ[i])});
    const ty=['spirit','fly','fast'];let prev='';
    for(let n=1;n<=C.days;n++){let m;do m=pick(S,ty);while(m===prev);prev=m;const ss=CH[ch].pool.slice().sort(()=>rnd(S)-.5).slice(0,n<3?1:n<7?2:3);S.plans.push({main:m,sides:ss})}
    giveHero(S,hid,mastery((meta.hx||{})[hid]));if(S.nodes.b4){S.hqLv=2;S.hq=hqMax(S);const N=net(S),c=cells.map((_,i)=>i).filter(i=>D[i][HQ]===3&&can(S,'beacon',i,N));if(c.length){const i=pick(S,c);S.occ[i]={k:'beacon',xp:0,lv:1};S.occ[i].hp=hpOf(S,S.occ[i])}}dawnCmd(S);S.maxLit=net(S).lit.filter(Boolean).length;return S}
  function LUCK(){return{coin:C.spin.start,spins:0,pity:0,cards:{},evo:{},gx:0,gl:0,chest:0,pend:0,hqLv:1,hqBr:'',bag:0,fest:0,sl:null,v5:1,scouted:1,ch:1,diff:'normal'}}
  const card=(S,k)=>S.cards[k]||0;
  /* 인연: 짝이 되는 시설의 단을 모두 더한 만큼 카드가 강해진다 */
  const synLv=(S,b)=>S.occ.reduce((a,o)=>a+(o&&o.k===b?o.lv||1:0),0);
  const syn=(S,k)=>{const b=CARDS[k].by;return b?Math.min(C.syn.max,C.syn.base+C.syn.per*synLv(S,b)):1};
  const pw=(S,k)=>card(S,k)?card(S,k)*syn(S,k):0;
  const mastery=x=>[8,24,48].filter(t=>(x||0)>=t).length;
  const need=lv=>14+8*lv;
  function giveHero(S,id,m){S.hero={id,br:'',lv:1+(m||0),xp:0,pt:1+(m||0),sk:{a:0,b:0,c:0,d:0,e:0},free:1};putHero(S,1)}
  const heroAt=S=>S.occ.findIndex(o=>o&&o.k==='hero');
  function putHero(S,p){const N=net(S),c=cells.map((_,i)=>i).filter(i=>can(S,'wall',i,N)).sort((a,b)=>D[a][HQ]-D[b][HQ]||(side(b)<3)-(side(a)<3));if(!c.length)return;const o={k:'hero',xp:0};o.hp=hpOf(S,o)*p;S.occ[c[0]]=o}
  function gain(S,n){const h=S.hero;let up=0;h.xp+=n;while(h.lv<10&&h.xp>=need(h.lv)){h.xp-=need(h.lv);h.lv++;h.pt++;up++}return up}
  function train(S){if(!S.cmd)return false;S.cmd--;gain(S,C.train);return true}
  function learn(S,id){const h=S.hero;if(h.pt<1||h.sk[id]>=3)return false;h.pt--;h.sk[id]++;const i=heroAt(S);if(i>=0)S.occ[i].hp=hpOf(S,S.occ[i]);return true}
  function unlearn(S){const h=S.hero;for(const k in h.sk){h.pt+=h.sk[k];h.sk[k]=0}const i=heroAt(S);if(i>=0)S.occ[i].hp=hpOf(S,S.occ[i])}
  const ulv=o=>1+[3,7,12,18].filter(t=>(o.xp||0)>=t).length;
  const UO=(S,o)=>o.k==='hero'?HEROES[S.hero.id]:C.unit[o.k];
  const tier=o=>{const l=o.lv||1;return l>=5?2:l>=3?1:0},hqT=S=>tier({lv:S.hqLv}),heroT=S=>C.heroTier.at.filter(l=>S.hero.lv>=l).length;
  const hqMax=S=>Math.round(C.hqHp*C.hqMul[S.hqLv-1]*rH(S)*mods('hq',S.hqBr).hp),lightOf=(S,i)=>{if(i===HQ)return C.light+(mods('hq',S.hqBr).light||0);const o=S.occ[i];return Math.max(1,C.light+(o?M(S,o).light||0:0)-(CH[S.ch].dark&&o&&!tier(o)?1:0))};
  const gun=(S,o)=>M(S,o).gun||0;
  const range=(S,o,i)=>{const m=M(S,o);if(m.gun)return m.grg;const U=o.k==='cannon'?C.build.cannon:UO(S,o);return U.rg+(m.rg||0)+(U.rg>1&&isU(o.k)&&S.terr[i]==='mount'?1:0)+(o.k==='cannon'&&S.hero.id==='seorin'?1:0)};
  const attack=(S,o)=>{const m=M(S,o);return rA(S)*(m.gun?m.gun*((o.lv||1)%2?1:1.15):m.atk*(o.k==='hero'?UO(S,o).atk*(1+C.lvAtk*(S.hero.lv-1))*C.heroTier.atk[heroT(S)]*(1+.25*S.hero.sk.a):o.k==='cannon'?C.build.cannon.atk*C.tierMul[(o.lv||1)-1]:UO(S,o).atk*(1+C.lvAtk*(ulv(o)-1))*C.unitTier.atk[o.pr||0]))};
  const lk=(S,i)=>i===HQ?tier({lv:S.hqLv}):S.occ[i]&&S.occ[i].k==='beacon'?M(S,S.occ[i]).link||0:0;
  const linkR=(S,L,a,b)=>L+((S.terr[a]==='mount'||S.terr[b]==='mount')&&a!==HQ&&b!==HQ?1:0)+Math.max(lk(S,a),lk(S,b));
  function net(S,force){
    const bs=[HQ];S.occ.forEach((o,i)=>{if(o&&o.k==='beacon'&&!(o.off>0))bs.push(i)});
    const L=C.link+(S.nodes.b3&&S.fork==='b3a'?1:0),live={[HQ]:1},links=[],deg={};
    for(let a=0;a<bs.length;a++)for(let b=a+1;b<bs.length;b++)if(D[bs[a]][bs[b]]<=linkR(S,L,bs[a],bs[b]))links.push([bs[a],bs[b]]);
    let ch=1;while(ch){ch=0;for(const[a,b]of links)if(!!live[a]!==!!live[b]){live[a]=live[b]=1;ch=1}}
    if(force)bs.forEach(b=>live[b]=1);
    links.forEach(([a,b])=>{if(live[a]&&live[b]){deg[a]=(deg[a]||0)+1;deg[b]=(deg[b]||0)+1}});
    const lit=cells.map(()=>false),mesh=cells.map(()=>false);
    for(const k in live){const i=+k;cells.forEach((_,j)=>{if(D[i][j]<=lightOf(S,i)){lit[j]=true;if(deg[i]>=2&&i!==HQ)mesh[j]=true}})}
    return{live,links,lit,mesh,L,n:Object.keys(live).length-1}}
  const hqC=S=>mods('hq',S.hqBr).cmd||0,maxCmd=S=>Math.min(C.cmdMax+hqC(S)+(S.dexc||0),C.cmd+hqC(S)+(S.dexc||0)+(S.nodes.b2?1:0)+Math.floor(net(S).n/C.beaconPerCmd));
  function dawnCmd(S){S.cmd=Math.max(1,maxCmd(S)-(S.tired?2:0));S.tired=0;S.scouted=1;S.moves=0;S.traded=0;S.toiled=0;S.hired=0;S.spins=0;S.hero.free=1}
  const count=(S,k)=>S.occ.filter(o=>o&&o.k===k).length;
  const isU=k=>k==='hero'||k in C.unit;
  const disc=(S,k)=>(k==='beacon'&&S.nodes.b3&&S.fork==='b3a'?.8:1)*(k==='beacon'&&S.hero.id==='hangyeol'?.8:k==='cannon'&&S.hero.id==='seorin'?.7:1)*(1-.05*S.hero.sk.d)*(1-Math.min(.3,S.occ.reduce((a,o)=>a+(o&&o.br?M(S,o).disc||0:0),0)));
  const cost=(S,k)=>isU(k)?Math.round(C.unit[k].cost*(S.hero.id==='yunseo'?.7:1)):Math.max(1,Math.round(C.build[k].cost*Math.pow(C.costGrow,count(S,k))*disc(S,k)));
  function can(S,k,i,N){N=N||net(S);if(S.occ[i]||i===HQ||S.terr[i]==='sea'||S.terr[i]==='ruin')return false;
    if(k==='beacon')return N.lit[i]||Object.keys(N.live).some(b=>D[b][i]<=linkR(S,N.L,+b,i));
    return N.lit[i]}
  const afford=(S,k)=>S.cmd>0&&(isU(k)?S.food:S.wood)>=cost(S,k);
  const hpOf=(S,o)=>rH(S)*M(S,o).hp*(o.k==='hero'?UO(S,o).hp*(1+C.lvAtk*(S.hero.lv-1))*C.heroTier.hp[heroT(S)]*(1+.3*S.hero.sk.b):isU(o.k)?C.unit[o.k].hp*(1+C.lvAtk*(ulv(o)-1))*C.unitTier.hp[o.pr||0]:C.build[o.k].hp*(o.k==='beacon'&&S.nodes.b1?1.4:1)*C.tierMul[(o.lv||1)-1]);
  const upCost=(S,o)=>o.k==='hq'?C.hqUp[S.hqLv-1]:Math.round(C.build[o.k].cost*C.upMul[(o.lv||1)-1]*disc(S,o.k));
  const canUp=(S,i)=>{const o=i===HQ?{k:'hq',lv:S.hqLv}:S.occ[i];return!!o&&!isU(o.k)&&(o.lv||1)<C.maxLv&&S.cmd>0&&S.wood>=upCost(S,o)};
  /* 다음 증축·승급에서 고를 수 있는 갈래 */
  function branches(S,i){if(i===HQ||S.occ[i]&&!isU(S.occ[i].k)){const o=i===HQ?{k:'hq',lv:S.hqLv,br:S.hqBr}:S.occ[i],t=tier(o),n=tier({lv:(o.lv||1)+1});return n>t?(n===1?['a','b']:[(o.br||'a')+(o.br||'a')[0]]):[]}const o=S.occ[i];return o.k==='hero'?heroPend(S)?['a','b'].map(x=>S.hero.br+x):[]:(o.pr||0)<2?['a','b'].map(x=>(o.br||'')+x):[]}
  const heroPend=S=>Math.min(2,heroT(S))>S.hero.br.length;
  function job(S,br){if(!heroPend(S)||!TREE[S.hero.id][br]||br.length!==S.hero.br.length+1||!br.startsWith(S.hero.br))return false;const i=heroAt(S);S.hero.br=br;if(i>=0)S.occ[i].hp=hpOf(S,S.occ[i]);return true}
  function upgrade(S,i,br){if(!canUp(S,i))return false;const bs=branches(S,i);if(bs.length&&!bs.includes(br))br=S.bias&&bs.length>1?S.bias:bs[0];S.cmd--;if(i===HQ){S.wood-=upCost(S,{k:'hq'});const m=hqMax(S),c=hqC(S);S.hqLv++;if(bs.length)S.hqBr=br;S.hq+=hqMax(S)-m;S.cmd+=Math.max(0,hqC(S)-c)}else{const o=S.occ[i];S.wood-=upCost(S,o);o.lv=(o.lv||1)+1;if(bs.length)o.br=br;o.hp=hpOf(S,o)}S.maxLit=Math.max(S.maxLit,net(S).lit.filter(Boolean).length);return true}
  const canPro=(S,i)=>{const o=S.occ[i],p=o&&o.pr||0;return!!o&&!!C.unit[o.k]&&p<2&&ulv(o)>=C.promoteLv[p]&&S.sp>=C.promoteCost[p]};
  function promote(S,i,br){if(!canPro(S,i))return false;const o=S.occ[i],bs=branches(S,i);S.sp-=C.promoteCost[o.pr||0];o.br=bs.includes(br)?br:bs[(i+S.day)%2];o.pr=(o.pr||0)+1;o.hp=hpOf(S,o);return true}
  function build(S,k,i){if(!afford(S,k)||!can(S,k,i))return false;const c=cost(S,k);if(isU(k))S.food-=c;else S.wood-=c;S.cmd--;const b4=Math.floor(net(S).n/C.beaconPerCmd);S.occ[i]={k,hp:0,xp:isU(k)&&S.nodes.m4?3:0,lv:1};S.occ[i].hp=hpOf(S,S.occ[i]);
    if(k==='beacon'&&Math.floor(net(S).n/C.beaconPerCmd)>b4&&maxCmd(S)<=C.cmdMax+hqC(S)+(S.dexc||0))S.cmd++;
    S.maxLit=Math.max(S.maxLit,net(S).lit.filter(Boolean).length);return true}
  function yieldAt(S,k,i,N){N=N||net(S);const[res,b]=C.build[k].out;let v=b*(1+C.distBonus*D[i][HQ]);if(k==='lumber'&&S.terr[i]==='forest'||k==='farm'&&S.terr[i]==='field')v*=1.5;if(S.nodes.b3&&S.fork==='b3b'&&N.mesh[i])v*=1.3;const o=S.occ[i];return v*rO(S)*(o&&o.k===k?C.tierMul[(o.lv||1)-1]*M(S,o).out:1)}
  function harvest(S,mul){const N=net(S),o={wood:0,food:0,sp:0};S.occ.forEach((c,i)=>{if(c&&C.build[c.k]&&C.build[c.k].out&&N.lit[i])o[C.build[c.k].out[0]]+=yieldAt(S,c.k,i,N)});const m=(mul||1)*(S.toiled?.5:1);for(const r in o)o[r]=Math.round(o[r]*m);return o}
  const upkeep=S=>S.occ.reduce((a,o)=>a+(o&&C.unit[o.k]&&!o.free?C.unit[o.k].up:0),0);
  function raze(S,i){const o=S.occ[i];if(!o||o.k==='hero')return;if(!isU(o.k)){S.occ[i]=null;let w=cost(S,o.k);for(let l=1;l<(o.lv||1);l++)w+=C.build[o.k].cost*C.upMul[l-1]*disc(S,o.k);S.wood+=Math.floor(w*C.refund)}else{S.occ[i]=null;S.food+=Math.floor(cost(S,o.k)*C.refund)}}
  function canMove(S,a,b){const o=S.occ[a];if(!o||a===b)return false;S.occ[a]=null;const r=can(S,o.k==='beacon'?'beacon':'wall',b);S.occ[a]=o;return r}
  function move(S,a,b){const o=S.occ[a];if(!canMove(S,a,b))return false;if(o.k==='hero'&&S.hero.free)S.hero.free=0;else{if(!S.moves){if(!S.cmd)return false;S.cmd--;S.moves=3}S.moves--}S.occ[a]=null;S.occ[b]=o;return true}
  function scout(S){if(S.scouted||(!S.nodes.s3&&!S.cmd))return false;if(!S.nodes.s3)S.cmd--;S.scouted=1;return true}
  function explore(S,i){if(!S.cmd||S.terr[i]!=='ruin'||!net(S).lit[i])return null;S.cmd--;S.terr[i]='plain';const v=rnd(S);if(v<.35){S.wood+=25;return'무너진 창고에서 목재 25를 찾았다.'}if(v<.7){S.food+=22;return'묻어 둔 항아리에서 군량 22를 찾았다.'}S.sp+=6;return'돌탑에 깃든 신력 6을 얻었다.'}
  function trade(S,from){const to=from==='wood'?'food':'wood';if(!S.nodes.e2||S.traded||S[from]<15)return false;S[from]-=15;S[to]+=12;S.traded=1;return true}
  const hireCost=S=>Math.round((C.hire.cost+C.hire.up*(S.day-1))*(S.nodes.e4?.5:1));
  function hire(S){if(S.hired||S.coin<hireCost(S))return false;S.coin-=hireCost(S);S.hired=1;S.cmd++;return true}
  function toil(S){if(!S.nodes.e3||S.toiled)return false;S.toiled=1;S.cmd+=2;return true}
  function charm(S,i){const o=S.occ[i];if(!S.nodes.s2||!o||!isU(o.k)||o.ch||S.sp<C.charm)return false;S.sp-=C.charm;o.ch=1;return true}
  function waves(S){const n=S.day,p=S.plans[n-1],out=[],num=cntE(n,S),ty=['spirit','fly','fast'];
    for(let k=0;k<num;k++){const t=k<Math.ceil(num*.6)?p.main:ty[(k+n)%3],s=p.sides[k%p.sides.length];out.push({k:t,s})}
    if(n===3||n===5)out.push({k:p.main,s:p.sides[0],big:1});if(n===6)p.sides.forEach((s,q)=>out.push({k:ty[(n+q)%3],s,big:1}));if(n>1)for(let q=0;q<(n>5?2:1);q++)out.push({k:ty[(n+q)%3],s:p.sides[(q+1)%p.sides.length],gold:1});if(n===C.days)out.push({k:CH[S.ch].boss,s:p.sides[0]});return out}
  function startNight(S,sig){
    const w=C.signal[sig].w;if(S.wood<w||S.dead)return null;S.wood-=w;S.sig=sig;
    const N={t:0,en:[],sp:[],fx:[],id:0,ult:1,force:0,buff:0,stun:0,combo:0,best:0,ct:0,zap:1.5,burn:1,pend:0,coin:0,v:0,maps:{},over:0,kills:0,lost:[],cut:0,stole:0,start:net(S).n};
    const list=waves(S);list.forEach((e,k)=>{const cs=cells.map((_,i)=>i).filter(i=>D[i][HQ]===R&&side(i)===e.s);N.sp.push({...e,t:C.enemy[e.k].boss||e.big?5:.6+k*(C.spawnSec/list.length),c:pick(S,cs)})});
    N.net=net(S);S.occ.forEach(o=>{if(o){o.cd=0;o.off=0}});return N}
  function hurt(S,N,i,d,who){
    if(S.sig===2)d*=who&&(who.k==='fly'||who.k==='fast')?C.signal[2].def2:C.signal[2].def;d*=Math.pow(.88,pw(S,'ward'))*(1-Math.min(.5,fields(S,N).ard[i]));const hi=heroAt(S);if(S.hero.sk.d&&hi>=0&&D[hi][i]<=2&&(i===HQ||S.occ[i]&&!isU(S.occ[i].k)))d*=1-.15*S.hero.sk.d;
    if(i===HQ){S.hq-=d;N.fx.push({t:'hit',a:i,hq:1});if(S.hq<=0){N.over=2;N.killer=who}return}
    const o=S.occ[i];if(!o)return;if(isU(o.k)&&S.terr[i]==='forest')d*=.8;o.hp-=d;N.fx.push({t:'hit',a:i});const tm=M(S,o);if(tm.thorns&&who){strike(S,N,who,(d+8)*tm.thorns*1.5,null);if(tm.tstun&&rnd(S)<tm.tstun)who.st=1.2}
    if(o.hp<=0){S.occ[i]=null;N.lost.push({k:o.k,i,lv:o.lv,br:o.br});N.v++;N.fx.push({t:'fall',a:i,k:o.k});if(o.k==='beacon')renet(S,N)}}
  function renet(S,N){N.v++;const b=N.net.n;N.net=net(S,N.force>0);const dead=S.occ.some((o,i)=>o&&o.k==='beacon'&&!N.net.live[i]);if(dead&&N.net.n<b&&!N.cut){N.cut=1;S.log.push(S.day+'번째 밤에 봉수망이 끊겼다.')}}
  /* 둘레에 미치는 힘을 칸마다 더해 둔다 */
  function fields(S,N){if(N.fv===N.v&&N.fd)return N.fd;const z=()=>cells.map(()=>0),f={aura:z(),ard:z(),heal:z(),tw:z(),slow:z()};
    const put=(i,m,extra)=>{const R0=Math.min(4,(m.R||2)+(extra&&extra.R||0));cells.forEach((_,j)=>{if(D[i][j]>R0||j===i&&!extra)return;for(const k in f){const v=(m[k]||0)+(extra&&extra[k]||0);if(v&&!(j===i&&k==='aura'))f[k][j]+=v}})};
    if(S.hqBr)put(HQ,mods('hq',S.hqBr));S.occ.forEach((o,i)=>{if(!o)return;const u=isU(o.k);if(!u&&(!N.net.lit[i]||!o.br))return;const m=M(S,o);if(o.k==='hero')put(i,m,{aura:.12*S.hero.sk.c+(S.hero.id==='yunseo'?.25:0),heal:S.hero.id==='haeun'?6:0});else if(o.br)put(i,m)});
    N.fv=N.v;return N.fd=f}
  function dmap(S,N,tg,mode){const k=tg+mode;let m=N.maps[k];if(m&&m.v===N.v)return m.d;
    const d=cells.map(()=>1e9),q=[tg];d[tg]=0;while(q.length){let bi=0;for(let a=1;a<q.length;a++)if(d[q[a]]<d[q[bi]])bi=a;const c=q.splice(bi,1)[0];
      let w=mode==='f'?1:S.terr[c]==='sea'?2:1;const o=S.occ[c];if(o&&c!==tg&&mode!=='f'&&!(mode==='s'&&o.k==='wall'))w+=3;
      for(const j of NB[c])if(d[c]+w<d[j]){d[j]=d[c]+w;q.push(j)}}
    N.maps[k]={v:N.v,d};return d}
  const seen=S=>S.sig===3;
  const PROD={lumber:1,farm:1,shrine:1};
  function target(S,e){if(e.flee)return e.home;if(e.k==='bulg'){let b=HQ,bd=D[e.c][HQ]+1;S.occ.forEach((o,i)=>{if(o&&!isU(o.k)&&D[e.c][i]<bd){bd=D[e.c][i];b=i}});return b}if(e.k==='spirit'||C.enemy[e.k].boss)return HQ;let b=HQ,bd=1e9;S.occ.forEach((o,i)=>{if(o&&(PROD[o.k]||e.k==='fly'&&o.k==='beacon')&&D[e.c][i]<bd){bd=D[e.c][i];b=i}});return b}
  const ty=e=>C.enemy[e.k].ty||e.k,fl=e=>!!C.enemy[e.k].fl;
  function step(S,N){
    const dt=C.step;N.t+=dt;if(N.force>0){N.force-=dt;if(N.force<=0)renet(S,N)}if(N.buff>0)N.buff-=dt;if(N.stun>0)N.stun-=dt;
    const hi0=heroAt(S),hp0=hi0>=0?S.occ[hi0]:null;if(hp0&&S.hero.sk.b)hp0.hp=Math.min(hpOf(S,hp0),hp0.hp+dt*3*S.hero.sk.b);
    const F=fields(S,N);S.occ.forEach((u,j)=>{if(u&&F.heal[j]&&isU(u.k))u.hp=Math.min(hpOf(S,u),u.hp+F.heal[j]*dt)});
    while(N.sp.length&&N.sp.some(s=>s.t<=N.t)){const k=N.sp.findIndex(s=>s.t<=N.t),s=N.sp.splice(k,1)[0],T=C.enemy[s.k],hp=CH[S.ch].hp*DIFF[S.diff].hp*C.eHp*Math.pow(C.eHpGrow,S.day-1)*T.hp*(s.big?C.midBossHp*2:s.gold?C.goldHp:C.enemy[s.k].boss?1.8:1);
      N.en.push({id:++N.id,k:s.k,big:s.big||!!C.enemy[s.k].boss,gold:s.gold,c:s.c,home:s.c,nx:-1,p:0,hp,mx:hp,atk:CH[S.ch].atk*DIFF[S.diff].atk*C.eAtk*Math.pow(C.eAtkGrow,S.day-1)*T.atk*(s.big?1.8:s.gold?1.4:1),cd:0,hits:0,s:s.s,ds:9})}
    const eng={};N.en.forEach(e=>{if(e.g>=0){if(S.occ[e.g])eng[e.g]=(eng[e.g]||0)+1;else e.g=-1}});
    if(!(N.stun>0))for(const e of N.en){
      if(e.st>0){e.st-=dt;continue}if(e.sl>0)e.sl-=dt;e.cd-=dt;if(e.hp<=0)continue;
      if(e.k==='tiger'){e.ds-=dt;if(e.ds<=0){e.ds=8;S.occ.forEach((o,i)=>{if(o&&isU(o.k)&&D[i][e.c]<=2)o.cd=Math.max(o.cd,2.5)});N.fx.push({t:'douse',a:e.c})}}
      if(e.k==='horse'){e.ds-=dt;if(e.ds<=0){e.ds=6;e.dash=1.6}if(e.dash>0)e.dash-=dt}
      if(e.k==='imugi'){e.ds-=dt;if(e.ds<=0){e.ds=8;N.fx.push({t:'douse',a:e.c});S.occ.forEach((o,i)=>{if(o&&D[i][e.c]<=2)hurt(S,N,i,e.atk*.8,e)});if(D[e.c][HQ]<=2)hurt(S,N,HQ,e.atk*.8,e);if(N.over)return}}
      if(e.k==='dark'){e.ds-=dt;if(e.ds<=0){e.ds=9;S.occ.map((o,i)=>i).filter(i=>S.occ[i]&&S.occ[i].k==='beacon'&&!(S.occ[i].off>0)).sort((a,b)=>D[e.c][a]-D[e.c][b]).slice(0,3).forEach(i=>{S.occ[i].off=4;N.fx.push({t:'douse',a:i})});renet(S,N)}}
      if(e.k==='boss'){e.ds-=dt;if(e.ds<=0){e.ds=10;let b=-1,bd=99;S.occ.forEach((o,i)=>{if(o&&o.k==='beacon'&&!(o.off>0)&&D[e.c][i]<bd){bd=D[e.c][i];b=i}});if(b>=0){S.occ[b].off=4;renet(S,N);N.fx.push({t:'douse',a:b})}}}
      if(e.nx>=0){e.p+=dt*C.eSpeed*(CH[S.ch].spd||1)*(e.dash>0?3:1)*(e.sl>0?.5:1)*(1-Math.min(.6,F.slow[e.c]))*Math.pow(.9,pw(S,'frost'))*C.enemy[e.k].sp/(S.terr[e.nx]==='sea'&&!fl(e)?2:1);if(e.p>=1){e.c=e.nx;e.nx=-1;e.p=0;if(e.flee&&e.c===e.home){e.gone=1;continue}}else continue}
      if(!fl(e)&&!e.flee&&!(e.g>=0))for(const j of NB[e.c]){const o=S.occ[j];if(o&&isU(o.k)&&UO(S,o).melee&&(eng[j]||0)<(o.k==='hero'?5:4)+(M(S,o).hold||0)){e.g=j;eng[j]=(eng[j]||0)+1;break}}
      let at=-1;if(e.g>=0)at=e.g;else{const tg=target(S,e);
        if(!e.flee&&D[e.c][tg]<=1)at=tg;else{const d=dmap(S,N,tg,fl(e)?'f':e.k==='spirit'?'s':'g');let b=NB[e.c][0];for(const j of NB[e.c])if(d[j]<d[b]||d[j]===d[b]&&(j*7+e.id)%5<(b*7+e.id)%5)b=j;
          const o=S.occ[b];if(!fl(e)&&!e.flee&&(b===HQ||o&&!(e.k==='spirit'&&o.k==='wall')))at=b;else e.nx=b}}
      if(at>=0&&e.cd<=0){e.cd=1;const o=S.occ[at],pr=o&&PROD[o.k];hurt(S,N,at,e.atk,e);if(e.k==='bulg')e.hp=Math.min(e.mx,e.hp+e.mx*.012);
        if(e.k==='fast'&&pr&&!e.big&&S.sig!==2&&++e.hits>=3){const r=C.build[o.k].out[0],a=Math.min(S[r],r==='sp'?2:6);S[r]-=a;e.loot=[r,a];e.flee=1;e.g=-1;N.stole+=a}}
      if(N.over)return}
    N.en=N.en.filter(e=>!e.gone);
    let rn=0;S.occ.forEach(o=>{if(o&&o.off>0){o.off-=dt;if(o.off<=0){o.off=0;rn=1}}});if(rn)renet(S,N);
    const gr=Math.pow(C.eHpGrow,S.day-1),bt=card(S,'bolt'),rg0=card(S,'ring');
    if(N.combo&&N.t-N.ct>2.2)N.combo=0;
    if(bt&&N.t>=N.zap&&N.en.length){N.zap=N.t+3;for(let q=0;q<bt;q++){const v=N.en.filter(e=>e.hp>0);if(!v.length)break;const e=pick(S,v);N.fx.push({t:'bolt',a:e.c,nx:e.nx,p:e.p});const d=13*gr*syn(S,'bolt')*(S.evo.bolt?2:1);strike(S,N,e,d,null);if(S.evo.bolt)for(const f of N.en)if(f!==e&&f.hp>0&&D[f.c][e.c]<=1)strike(S,N,f,d*.5,null)}}
    if(rg0&&N.t>=N.burn){N.burn=N.t+1;const R0=S.evo.ring?2:1,bs=Object.keys(N.net.live).map(Number);for(const e of N.en)if(e.hp>0&&bs.some(b=>D[b][e.c]<=R0))strike(S,N,e,1.8*rg0*syn(S,'ring')*gr*(S.evo.ring?2:1),null)}
    const hi=heroAt(S);
    for(let i=0;i<cells.length;i++){const o=i===HQ?N.hqo=N.hqo||{k:'hq',cd:0,lv:S.hqLv}:S.occ[i];if(!o)continue;const m=M(S,o),cn=o.k==='cannon'||!!m.gun&&!(o.off>0);if(!cn&&!isU(o.k)||cn&&!N.net.lit[i])continue;o.cd-=dt;if(o.cd>0)continue;
      const U=o.k==='cannon'?C.build.cannon:cn?{rg:m.grg}:UO(S,o),rg=range(S,o,i)+(o.k==='archer'&&S.sig===2?1:0);
      let b=null,bs=-1e9;for(const e of N.en){const d=Math.min(D[i][e.c],e.nx>=0?D[i][e.nx]:99);if(d>rg||e.hp<=0)continue;if(e.k==='spirit'&&!e.big&&!seen(S)&&!m.seen&&!N.net.lit[e.c]&&d>1)continue;const k=ty(e),s=(U.good===k?20:U.bad===k?-10:0)-D[e.c][HQ]*2-e.hp/e.mx+(e.g===i?3:0);if(s>bs){bs=s;b=e}}
      if(!b)continue;o.cd=(cn?1.6:1)*m.cd/(1+.12*pw(S,'haste'));const k=ty(b);let a=attack(S,o)*C.signal[S.sig].atk*(S.sig===3&&k==='spirit'?C.signal[3].sp:1);
      if(!N.net.lit[i])a*=.5;if(S.nodes.b3&&S.fork==='b3b'&&N.net.mesh[i])a*=1.3;
      if(!cn){if(S.hungry&&o.k!=='hero')a*=.5;if(S.nodes.m1)a*=1.15;if(S.nodes.m2&&S.terr[i]==='forest')a*=1.3;if(o.ch)a*=2;a*=U.rg>1?1+.2*pw(S,'fire'):1+.22*pw(S,'blade');if(N.buff>0)a*=2;a*=1+F.aura[i]}else a*=1+F.tw[i];a*=(m.vs[k]||1)*(C.enemy[b.k].boss||b.big?m.vs.boss||1:1);
      let cr=0;const cp=(m.crit||0)+(card(S,'crit')?.09*pw(S,'crit'):0);if(cp&&rnd(S)<cp){cr=1;a*=S.evo.crit?6:3}
      N.fx.push({t:'shot',a:i,c:b.c,nx:b.nx,p:b.p,k:o.k,g:U.good===k});
      strike(S,N,b,a*(U.good===k?2:U.bad===k?.5:1),o,cr);const im=C.enemy[b.k].boss;if(m.slowHit)b.sl=im?1:2;if(m.stun&&rnd(S)<m.stun*(im?.4:1))b.st=im?.5:1.1;
      const sr=m.nosp?0:Math.max(o.k==='cannon'||U.splash?1:0,m.splash||0);if(sr)for(const e of N.en)if(e!==b&&e.hp>0&&D[e.c][b.c]<=sr)strike(S,N,e,a*.6,o);
      const ex=(o.k==='hero'?heroT(S):0)+(m.multi||0);if(ex){let q=ex;for(const e of N.en){if(!q)break;if(e===b||e.hp<=0||Math.min(D[i][e.c],e.nx>=0?D[i][e.nx]:99)>rg)continue;q--;N.fx.push({t:'shot',a:i,c:e.c,nx:e.nx,p:e.p,k:o.k,g:1});strike(S,N,e,a*.8,o)}}}
    N.en=N.en.filter(e=>e.hp>0);
    if(N.t>=C.nightSec||!N.sp.length&&!N.en.length)N.over=1}
  function strike(S,N,e,a,o,cr){if(e.hp<=0)return;e.hp-=a;N.fx.push({t:'dmg',a:e.c,nx:e.nx,p:e.p,n:Math.round(a),cr});if(e.hp>0)return;N.kills++;S.kills++;if(o&&C.unit[o.k])o.xp=(o.xp||0)+(S.nodes.m3?2:1);if(e.loot)S[e.loot[0]]+=e.loot[1];N.combo++;N.ct=N.t;N.best=Math.max(N.best,N.combo);
    let c=C.enemy[e.k].boss?12:e.big?8:e.gold?4:rnd(S)<C.coinP?1:0;if(N.combo%10===0)c+=2;c=Math.floor(c*(1+.4*pw(S,'wealth'))+rnd(S)*.999*(c?1:0)*(card(S,'wealth')?1:0));S.coin+=c;N.coin+=c;if(e.gold||e.big)S.chest++;
    S.gx+=e.big?5:e.gold?3:1;while(S.gx>=lvNeed(S)){S.gx-=lvNeed(S);S.gl++;N.pend++}
    N.fx.push({t:'die',a:e.c,nx:e.nx,p:e.p,c,m:N.combo,ch:e.gold||e.big})}
  const lvNeed=S=>C.lvNeed+C.lvUp*S.gl;
  /* 카드 */
  const avail=S=>Object.keys(CARDS).filter(k=>card(S,k)<C.cardMax);
  function offer(S,n){const p=avail(S),out=[],L=card(S,'luck');while(out.length<(n||3)&&p.length){const w=p.map(k=>1+(card(S,k)?.7:0));let v=rnd(S)*w.reduce((a,b)=>a+b),i=0;while((v-=w[i])>0&&i<p.length-1)i++;const id=p.splice(i,1)[0],q=rnd(S),pL=C.rarity[2]*(1+.25*L),pR=C.rarity[1]*(1+.1*L);out.push({id,r:q<pL?3:q<pL+pR?2:1})}return out}
  function addCard(S,id,n){S.cards[id]=Math.min(C.cardMax,card(S,id)+n)}
  const evoReady=S=>Object.keys(EVO).filter(k=>!S.evo[k]&&card(S,k)>=3&&card(S,EVO[k].by)>=1);
  /* 도깨비 뽑기 */
  const spinCost=S=>S.spins?C.spin.cost+C.spin.up*(S.spins-1):0;
  const SW=5;
  function sym(S){const L=card(S,'luck');let v=rnd(S)*(12.9+.08*L);if((v-=.5+.08*L)<0)return'wild';if((v-=.4)<0)return'bag';return REEL[Math.min(5,Math.floor(v/2))]}
  function clusters(g){const out=[];for(const k of REEL)if(k!=='wild'){const seen={};for(let i=0;i<25;i++){if(g[i]!==k||seen[i])continue;const q=[i],c=[];seen[i]=1;while(q.length){const a=q.pop();c.push(a);for(const b of nb5(a))if(!seen[b]&&(g[b]===k||g[b]==='wild')){seen[b]=1;q.push(b)}}if(c.length>=C.spin.min)out.push({k,c})}}return out}
  const nb5=a=>{const o=[],x=a%SW;if(x)o.push(a-1);if(x<4)o.push(a+1);if(a>4)o.push(a-5);if(a<20)o.push(a+5);return o};
  function drop(S,g,cl){const h=g.slice();cl.forEach(i=>h[i]=null);for(let x=0;x<SW;x++){const col=[];for(let y=4;y>=0;y--)if(h[y*5+x])col.push(h[y*5+x]);for(let y=4;y>=0;y--)h[y*5+x]=col[4-y]||(S?sym(S):null)}return h}
  const mulOf=c=>[1,2,3,5,8][Math.min(4,c-1)];
  function cascade(S){const L=S.sl,st=[];for(let g=0;g<30;g++){const cs=clusters(L.g);if(!cs.length)break;L.ch++;const m=mulOf(L.ch)*L.x,cl=new Set();let bags=0;for(const c of cs){c.n=c.c.length;L.p[c.k]=(L.p[c.k]||0)+c.n*m;c.c.forEach(i=>cl.add(i))}
      [...cl].forEach(i=>nb5(i).forEach(j=>{if(L.g[j]==='bag'&&!cl.has(j)){cl.add(j);bags++}}));S.bag+=bags;const c=[...cl];L.g=drop(S,L.g,c);st.push({cl:c,g:L.g,ch:L.ch,m,bags,p:{...L.p}})}
    while(S.bag>=C.spin.fest){S.bag-=C.spin.fest;S.fest+=3}return st}
  function spin(S){if(S.sl)finishSpin(S);const c=spinCost(S),fr=S.fest>0;if(!fr){if(S.coin<c)return null;S.coin-=c;S.spins++}else S.fest--;
    S.sl={g:[],ch:0,p:{},x:fr?2:1,ham:1+(card(S,'luck')>=3?1:0),fr};for(let i=0;i<25;i++)S.sl.g.push(sym(S));const g=S.sl.g;return{g,st:cascade(S)}}
  function smash(S,i){const L=S.sl;if(!L||L.ham<1)return null;L.ham--;const x=i%5,y=(i-x)/5,b=L.g[i]==='wild',cl=[];for(let j=0;j<25;j++){const u=j%5,v=(j-u)/5;if(j===i||b&&Math.abs(u-x)<=1&&Math.abs(v-y)<=1)cl.push(j)}if(L.g[i]==='bag')S.bag++;L.g=drop(S,L.g,cl);return{cl,g:L.g,bomb:b,st:cascade(S)}}
  const hint=g=>{let b=-1,bs=0;for(let i=0;i<25;i++){const c=clusters(drop(null,g,[i])).reduce((a,c)=>a+c.c.length,0);if(c>bs){bs=c;b=i}}return b};
  function finishSpin(S){const L=S.sl;if(!L)return[];S.sl=null;const out=[],nm={archer:'궁수',spear:'창병',monk:'승병'};
    for(const k of REEL){const p=L.p[k]||0;if(!p)continue;if(nm[k]&&p<8){S.food+=p;out.push({ic:k,r:1,p,at:-1,n:`군량 ${p}`,t:'8점부터 병사가 온다'})}else if(nm[k]){const t=p>=100?3:p>=44?2:p>=20?1:0,at=putUnit(S,k,[0,3,7,18][t],[0,0,1,2][t]),ub=at>=0?S.occ[at].br||'':'';out.push({ic:t>1&&ub?k+'@'+ub:k,r:t+1,p,at,n:t>1&&ub?TREE[k][ub].n:nm[k],t:['1단','2단','3단, 승급','5단, 최고 승급'][t]})}
      else{const v=Math.round(p*{wood:1.3,food:1.1,sp:.28}[k]);S[k]+=v;out.push({ic:k,r:p>=32?3:p>=16?2:1,p,at:-1,n:`${{wood:'목재',food:'군량',sp:'신력'}[k]} ${v}`,t:''})}}
    if(!out.length){S.coin+=2;out.push({ic:'coin',r:1,p:0,at:-1,n:'엽전 2냥',t:'도깨비의 위로'})}return out}
  function putUnit(S,k,xp,pr){const N=net(S),sd=S.scouted?S.plans[S.day-1].sides:CH[S.ch].pool;let b=-1,bs=-1e9;cells.forEach((c,i)=>{if(!can(S,'wall',i,N))return;let v=-1e9;for(const q of sd){const t=q*Math.PI/3;v=Math.max(v,-Math.abs(c.x*Math.cos(t)+c.y*Math.sin(t)-(k==='archer'?1.8:2.8))-Math.abs(-c.x*Math.sin(t)+c.y*Math.cos(t))*.3)}NB[i].forEach(j=>{if(S.occ[j]&&isU(S.occ[j].k))v-=.25});if(v>bs){bs=v;b=i}});
    if(b>=0){S.occ[b]={k,xp:Math.max(xp,S.nodes.m4?3:0),pr,br:rbr(S,pr||0),free:1,lv:1};S.occ[b].hp=hpOf(S,S.occ[b]);return b}
    const j=S.occ.findIndex(o=>o&&o.k===k);if(j>=0){S.occ[j].xp=(S.occ[j].xp||0)+xp+4;if((pr||0)>(S.occ[j].pr||0)){S.occ[j].br=(S.occ[j].br||'')+rbr(S,pr-(S.occ[j].pr||0));S.occ[j].pr=pr}S.occ[j].hp=hpOf(S,S.occ[j]);return j}S.food+=15;return-1}
  /* 보물궤 */
  function openChest(S){if(S.chest<1)return null;S.chest--;const L=card(S,'luck'),v=rnd(S),p5=C.chest[2]*(1+.15*L),p3=C.chest[1]*(1+.1*L),n=v<p5?5:v<p5+p3?3:1,out=[];
    for(let q=0;q<n;q++){const ev=evoReady(S)[0];if(ev){S.evo[ev]=1;out.push({ic:ev,r:4,n:EVO[ev].n,t:EVO[ev].t});continue}
      const x=rnd(S),un=S.occ.map((o,i)=>i).filter(i=>S.occ[i]&&C.unit[S.occ[i].k]&&!S.occ[i].pr),av=avail(S);
      if(x<.5&&av.length){const id=pick(S,av),g=rnd(S)<.2?2:1;addCard(S,id,g);out.push({ic:id,r:g+1,n:CARDS[id].n+(g>1?' +2':''),t:CARDS[id].t})}
      else if(x<.65&&un.length){const i=pick(S,un),o=S.occ[i];o.pr=1;o.br=rbr(S,1);o.xp=Math.max(o.xp||0,7);o.hp=hpOf(S,o);out.push({ic:o.k+'@'+o.br,r:3,n:TREE[o.k][o.br].n,t:'병사 하나가 바로 승급'})}
      else if(x<.82){const c=6+Math.floor(rnd(S)*8);S.coin+=c;out.push({ic:'coin',r:1,n:`엽전 ${c}냥`,t:'도깨비 놀이판에 쓴다'})}
      else if(x<.92){S.wood+=25;S.food+=15;out.push({ic:'wood',r:1,n:'보급품',t:'목재 25, 군량 15'})}
      else{S.sp+=5;out.push({ic:'sp',r:2,n:'신력 5',t:'비기와 승급에 쓴다'})}}
    return out}
  /* i번 병사를 j번 병사에게 합친다. j가 남는다 */
  const canAbsorb=(S,i,j)=>{const o=S.occ[i],u=S.occ[j];return i!==j&&!!o&&!!u&&!!C.unit[o.k]&&u.k===o.k};
  const merged=(o,u)=>({...u,xp:(u.xp||0)+(o.xp||0)+4,...((o.pr||0)>(u.pr||0)?{pr:o.pr,br:o.br}:{}),ch:u.ch||o.ch});
  function absorb(S,i,j){if(!canAbsorb(S,i,j))return-1;const u=S.occ[j]=merged(S.occ[i],S.occ[j]);S.occ[i]=null;u.hp=hpOf(S,u);return j}
  /* 남은 명령을 알아서 쓴다 */
  function auto(S,st){st=st||{};const p=S.plans[S.day-1],best={spirit:'monk',fly:'archer',fast:'spear'},all=cells.map((_,i)=>i);let g=0,done=0;
    const ha=heroAt(S);if(S.hero.free&&ha>=0){const md=UO(S,S.occ[ha]).melee?2.7:1.8,sc=i=>Math.max(...p.sides.map(q=>{const t=q*Math.PI/3,c=cells[i];return-Math.abs(c.x*Math.cos(t)+c.y*Math.sin(t)-md)-Math.abs(-c.x*Math.sin(t)+c.y*Math.cos(t))*.3})),cur=sc(ha);let b=-1,bs=cur+.5;all.forEach(i=>{if(canMove(S,ha,i)&&sc(i)>bs){bs=sc(i);b=i}});if(b>=0&&move(S,ha,b))done++}
    while(S.cmd>0&&g++<30){const N=net(S),units=S.occ.filter(o=>o&&C.unit[o.k]).length,want=Math.round((st.u||1.35)*S.day+.6),sd=S.scouted?p.sides:CH[S.ch].pool,inc=harvest(S),up=upkeep(S);
      const pl=(k,f)=>{if(!afford(S,k))return false;let b=-1,bs=-1e9;for(const i of all)if(can(S,k,i,N)){const v=f(i);if(v>bs){bs=v;b=i}}return b>=0&&build(S,k,b)};
      const y=k=>i=>yieldAt(S,k,i,N),fr=i=>{const t=sd[(units+S.day)%sd.length]*Math.PI/3,c=cells[i];return-Math.abs(c.x*Math.cos(t)+c.y*Math.sin(t)-2.6)-Math.abs(-c.x*Math.sin(t)+c.y*Math.cos(t))*.25+(S.terr[i]==='forest'?.4:0)};
      const ok=(()=>{if(count(S,'lumber')<1&&pl('lumber',y('lumber')))return 1;if(count(S,'farm')<1&&pl('farm',y('farm')))return 1;
        if(units<want&&inc.food-up>-6){let k=best[p.main];if(count(S,k)>=Math.ceil(want/2))k=['archer','spear','monk'].sort((a,b)=>count(S,a)-count(S,b))[0];if(pl(k,fr))return 1}
        if(inc.food-up<4&&pl('farm',y('farm')))return 1;if(count(S,'beacon')<Math.min(st.b||6,S.day*2)&&pl('beacon',i=>cells.filter((_,j)=>D[i][j]<=C.light&&!N.lit[j]).length-.6*D[i][HQ]-(CH[S.ch].pool.includes(side(i))?.7:0)))return 1;
        if(count(S,'lumber')<3&&pl('lumber',y('lumber')))return 1;if(st.c&&pl('cannon',fr))return 1;if(count(S,'shrine')<1&&S.day>2&&pl('shrine',i=>-D[i][HQ]))return 1;if(S.day>=2){for(const f of[i=>S.day<7&&S.occ[i]&&['lumber','farm'].includes(S.occ[i].k)&&(S.occ[i].lv||1)<3,i=>i===HQ&&S.day>3,i=>S.day>3&&S.occ[i]&&S.occ[i].k==='cannon',i=>S.day>4&&S.occ[i]&&S.occ[i].k==='beacon'&&S.occ[i].lv<3]){const i=all.find(i=>f(i)&&canUp(S,i));if(i!==undefined&&upgrade(S,i))return 1}}
        if(pl('cannon',fr)||pl(best[p.main],fr)||train(S))return 1})();if(!ok)break;done++}return done}
  function advise(S){const n=S.day,a=k=>S.wood>=C.signal[k].w,m=S.plans[n-1].main,raid=S.occ.filter(o=>o&&PROD[o.k]).length;if(n===1)return 1;if(m==='spirit'||n===8)return a(3)?3:a(2)?2:1;return a(2)?2:1}
  function toss(S,N,c){if(N.over||N.t<(N.tr||0))return false;N.tr=N.t+C.toss.cd;const gr=Math.pow(C.eHpGrow,S.day-1);N.fx.push({t:'toss',a:c});for(const e of N.en){const d=Math.min(D[e.c][c],e.nx>=0?D[e.nx][c]:9);if(d<=C.toss.r)strike(S,N,e,C.toss.dmg*gr*(d?.7:1),null)}N.en=N.en.filter(e=>e.hp>0);return true}
  const ultCost=S=>C.ult-S.hero.sk.e;
  function ult(S,N){if(N.ult<1||S.sp<ultCost(S)||heroAt(S)<0)return false;S.sp-=ultCost(S);N.ult--;const id=S.hero.id,pw=1+.2*S.hero.sk.e,gr=Math.pow(C.eHpGrow,S.day-1);let at=HQ;
    if(id==='hangyeol'){N.lost=N.lost.filter(l=>{if(l.k==='beacon'&&!S.occ[l.i]){S.occ[l.i]={k:'beacon',xp:0,lv:l.lv,br:l.br,cd:0};S.occ[l.i].hp=hpOf(S,S.occ[l.i])/2;return false}return true});S.occ.forEach(o=>{if(o)o.off=0});N.force=10*pw;renet(S,N);const bs=Object.keys(N.net.live).map(Number);N.en.forEach(e=>{if(bs.some(b=>D[b][e.c]<=2))strike(S,N,e,70*gr*pw,null)})}
    if(id==='yunseo')N.buff=12*pw;
    if(id==='haeun'){N.stun=5*pw;N.en.forEach(e=>strike(S,N,e,(ty(e)==='spirit'?75:35)*gr*pw,null))}
    if(id==='seorin'){let b=-1;for(const e of N.en){const n=N.en.filter(f=>D[f.c][e.c]<=1).length;if(n>b){b=n;at=e.c}}N.en.forEach(e=>{const d=D[e.c][at];if(d<=3)strike(S,N,e,(d<=1?130:80)*gr*pw,null)})}
    N.en=N.en.filter(e=>e.hp>0);N.fx.push({t:'ult',a:at});return true}
  function endNight(S,N){ // 새벽 정산
    if(N.over===2){const who=N.killer;S.end='lose';S.log.push(S.day+'번째 밤, '+SIDE[who.s]+'에서 온 '+C.enemy[who.k].n+'에게 본진이 무너졌다.');return{}}
    S.occ.forEach(o=>{if(o){o.off=0;if(C.unit[o.k]){o.xp=(o.xp||0)+(S.nodes.m3?4:2)}o.ch=0}});const lvUp=gain(S,8+N.kills),fell=heroAt(S)<0;if(fell)putHero(S,.5);S.occ.forEach(o=>{if(o&&!(fell&&o.k==='hero'))o.hp=hpOf(S,o)});S.hq=Math.min(hqMax(S),S.hq+40*(S.hero.id==='haeun'?2:1)*C.hqMul[S.hqLv-1]);
    const h=harvest(S,C.signal[S.sig].har),up=upkeep(S),NL=net(S);let ex=mods('hq',S.hqBr).xp||0;S.occ.forEach((o,i)=>{if(!o||!o.br||!NL.lit[i])return;const m=M(S,o);if(m.coin)S.coin+=m.coin;if(m.spd)h.sp+=m.spd});if(ex)S.occ.forEach(o=>{if(o&&C.unit[o.k])o.xp+=ex});S.wood+=h.wood;S.food+=h.food-up;S.sp+=h.sp;S.hungry=S.food<0?1:0;if(S.food<0)S.food=0;
    S.five=0;S.pend+=N.pend;
    S.maxLit=Math.max(S.maxLit,net(S).lit.filter(Boolean).length);
    if(S.day>=C.days){S.end='win'}else{S.day++;dawnCmd(S)}
    return{...h,lvUp,fell,up,kills:N.kills,lost:N.lost.length,stole:N.stole}}
  const nights=S=>S.end==='win'?C.days:S.day-1;
  const reward=S=>Math.ceil((S.kills*.4+nights(S)*10+Math.round(S.maxLit*.4))*(S.end==='win'?C.winMul:1)*DIFF[S.diff].soul*CH[S.ch].soul+S.chest*10);
  const rootCost=n=>Math.round(40*Math.pow(1.17,n)),perDay=S=>C.spin.perDay+(S.nodes.s4?1:0);
  const nodeCost=n=>Math.round(C.nodeCost*Math.pow(C.nodeGrow,n.d-1));
  return{cells,D,NB,HQ,side,newRun,net,maxCmd,cost,can,afford,build,yieldAt,harvest,upkeep,raze,move,scout,explore,trade,toil,charm,waves,startNight,step,ult,endNight,nights,reward,nodeCost,rootCost,perDay,mods,M,branches,heroPend,job,gun,hqC,isU,count,hpOf,mastery,need,giveHero,heroAt,train,learn,unlearn,ulv,UO,range,attack,upCost,upgrade,promote,canMove,ultCost,LUCK,lvNeed,offer,addCard,evoReady,spinCost,spin,smash,hint,finishSpin,mulOf,tier,hqT,heroT,hqMax,lightOf,canUp,canPro,openChest,syn,synLv,pw,seen,toss,hire,hireCost,absorb,canAbsorb,merged,auto,advise}
})();
