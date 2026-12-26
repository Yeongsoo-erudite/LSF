-- 게임이 함께 쓰는 상태(G)와 저장, 도감, 플레이 기록
local E,data,J=require'game.engine',require'game.data',require'game.json'
local C,TREE,HEROES,CARDS,EVO=data.C,data.TREE,data.HEROES,data.CARDS,data.EVO
local G={phase='title',sel=nil,tool=nil,moving=nil,merging=false,undo={},hist={},msg='',speed=1,paused=false,acc=0,fx={},dark=0,shake=0,time=0,timers={},toasts={},party={},act={}}
local FILE='save.json'

local function newMeta() return {souls=0,nodes={},fork='b3a',runs=0,best=0,wins=0,clear=0,ch=1,hx={},names={},hero='hangyeol',dex={},root={},fallen={},evs={},dexP=0,diff='normal',speed=1} end
G.meta=newMeta()

function G.after(t,f) G.timers[#G.timers+1]={t=G.time+t,f=f} end
function G.tick(dt)
  G.time=G.time+dt local due={}
  for i=#G.timers,1,-1 do if G.timers[i].t<=G.time then table.insert(due,1,table.remove(G.timers,i)) end end
  for _,d in ipairs(due) do d.f() end
end

------------------------------------------------------------ 이름과 설명
G.DESC={beacon='주변 2칸을 밝히고 3칸 안의 봉수대와 이어진다. 2곳마다 명령 +1. 숫자는 새로 밝아질 칸 수.',lumber='매일 목재. 숲에서 +50%, 본진에서 멀수록 더 번다.',farm='매일 군량. 들에서 +50%, 본진에서 멀수록 더 번다.',shrine='매일 신력. 비기에 쓴다.',wall='적의 길을 막는다. 원귀와 그슨새는 지나간다.',cannon='사거리 3칸. 맞은 곳 주변까지 피해를 준다. 불이 켜져 있어야 쏜다.',archer='사거리 3칸, 산에서 +1. 그슨새에게 2배, 원귀에게 절반.',spear='곁의 적을 셋까지 붙잡는다. 야광귀에게 2배, 그슨새에게 절반.',monk='곁의 적을 셋까지 붙잡는다. 원귀에게 피해 2배.'}
G.EDESC={spirit='본진으로 곧장 오며 목책을 통과한다. 어두운 칸에서는 보이지 않는다. 승병이 강하다.',fly='날아와 봉수대와 생산 건물을 노린다. 궁수가 강하다.',fast='빠르게 달려와 자원을 훔쳐 달아난다. 창병이 강하다.',boss='봉화를 하나씩 꺼뜨린다.',tiger='포효로 곁의 병사를 멈춰 세운다.',horse='이따금 세 배로 빠르게 달려든다.',imugi='날아와 물벼락으로 둘레를 한꺼번에 친다.',bulg='가까운 시설부터 먹어 치우며 체력을 되찾는다.',dark='봉화를 셋씩 한꺼번에 삼킨다.'}
G.ORD={'첫째','둘째','셋째','넷째','다섯째','여섯째','일곱째','여덟째'}
G.HT={'각성','영웅','전설'}
function G.nameOf(k,br) br=br or '' if br~='' then return TREE[k][br].n end if k=='hq' then return '본진 봉수대' end return HEROES[k] and HEROES[k].role or (C.build[k] or C.unit[k]).n end
function G.textOf(k,br) br=br or '' if br~='' then return TREE[k][br].t end if k=='hq' then return '무너지면 진다. 새벽마다 회복한다.' end return HEROES[k] and HEROES[k].pass or G.DESC[k] end
function G.heroName(id) local n=G.meta.names[id] return n and n~='' and n or HEROES[id].n end
-- 도장(그림) 이름
function G.icon(k,br) br=br or '' return (HEROES[k] and k..#br or k)..(br~='' and '@'..br or '') end

------------------------------------------------------------ 저장
function G.save()
  pcall(G.scanDex)
  love.filesystem.write(FILE,J.encode{meta=G.meta,S=G.N and G.duskS or G.S,hist=G.hist,log=G.log,logs=G.logs})
end
local FLAGS={'tired','hungry','traded','toiled','hired','dexc'}
-- 예전 저장(웹판 포함)을 지금 형식에 맞춘다
local function fix(s)
  if s['end'] then return end
  for k,v in pairs(E.LUCK()) do if s[k]==nil then s[k]=v end end
  for _,k in ipairs(FLAGS) do if s[k]==0 then s[k]=false end end
  s.fallen,s.ghosts,s.evs=s.fallen or {},s.ghosts or {},s.evs or {} s.moves,s.spins,s.pend,s.root=s.moves or 0,s.spins or 0,s.pend or 0,s.root or {}
  if not s.hero or #s.occ~=#E.cells then return end
  s.hero.br=s.hero.br or '' if s.hero.free==0 then s.hero.free=false end
  local function t(l) return ({'','a','aa'})[E.tier(l)+1] end
  if #s.hqBr<#t(s.hqLv) then s.hqBr=t(s.hqLv) end
  for i=1,#s.occ do local o=s.occ[i] if o and o.k~='hero' then
    if o.ch==0 then o.ch=false end if o.free==0 then o.free=false end
    local w=E.isU(o.k) and ({'','a','aa'})[(o.pr or 0)+1] or t(o.lv) if #(o.br or '')<#w then o.br=w end
  end end
  if type(s.sl)~='table' then s.sl=nil end
  return s
end
function G.take(d)
  local m=newMeta() for k,v in pairs(d.meta) do m[k]=v end
  if d.meta.clear==nil then m.clear=(m.wins or 0)>0 and 1 or 0 end
  if not HEROES[m.hero] then m.hero='hangyeol' end if m.mute==0 then m.mute=false end
  G.meta,G.speed=m,m.speed or 1 G.hist={}
  for i,h in ipairs(d.hist or {}) do if type(h)=='string' then h=J.decode(h) end G.hist[i]=h and fix(h) or false end
  G.S=type(d.S)=='table' and type(d.S.occ)=='table' and fix(d.S) or nil
  G.log,G.logs,G.N=d.log,d.logs or {},nil
end
function G.load()
  if not love.filesystem.getInfo(FILE) then return end
  local s=love.filesystem.read(FILE)
  local ok,d=pcall(J.decode,s)
  if ok and type(d)=='table' and d.meta then G.take(d) else love.filesystem.write('save_broken.json',s) end
end
function G.exportCode() return love.data.encode('string','base64',J.encode{meta=G.meta,S=G.N and G.duskS or G.S}) end
function G.importCode(t)
  local ok,d=pcall(function() local d=J.decode(love.data.decode('string','base64',(t:gsub('%s','')))) assert(type(d.meta.souls)=='number') G.take(d) return d end)
  if ok then G.save() end return ok
end

------------------------------------------------------------ 되돌리기
function G.snap() local u=G.undo u[#u+1]=E.copy(G.S) if #u>30 then table.remove(u,1) end end
function G.unsnap() table.remove(G.undo) end

------------------------------------------------------------ 도감
local B7,B5={'','a','b','aa','ab','ba','bb'},{'','a','b','aa','bb'}
local function list(ks,bs) local o={} for _,k in ipairs(ks) do for _,b in ipairs(bs) do o[#o+1]=k..':'..b end end return o end
local function pre(p,ks) local o={} for _,k in ipairs(ks) do o[#o+1]=p..k end return o end
local HB={'hq'} for _,k in ipairs(data.BUILDS) do HB[#HB+1]=k end
G.DEX={{'주인공과 직업',list(data.HERO_IDS,B7)},{'병사',list(data.UNITS,B7)},{'시설',list(HB,B5)},{'신통',pre('c:',data.CARD_IDS)},{'진화',pre('v:',data.EVO_IDS)},{'요괴',pre('e:',data.ENEMIES)}}
G.DEXN=0 for _,x in ipairs(G.DEX) do G.DEXN=G.DEXN+#x[2] end
G.DEXR={{.25,'시작 목재 +10'},{.5,'시작 신력 +3'},{.75,'시작 엽전 +8'},{1,'하루 명령 +1'}}
function G.dexCount() local n=0 for _ in pairs(G.meta.dex) do n=n+1 end return n end
function G.dexInfo(id)
  local k,b=id:match('^(.-):(.*)$')
  if k=='c' then local c=CARDS[b] return {ic=b,n=c.n,t=c.t..(c.by and '. '..C.build[c.by].n..' 인연으로 강해진다' or ''),h='새벽에 고르거나 보물궤에서 얻는다.'} end
  if k=='v' then return {ic=b,n=EVO[b].n,t=EVO[b].t,h=CARDS[b].n..' 3단에 '..CARDS[EVO[b].by].n..' 카드를 갖추고 보물궤를 연다.'} end
  if k=='e' then local n for i,c in ipairs(data.CH) do if c.boss==b then n=i end end return {ic=b,n=C.enemy[b].n,t=G.EDESC[b],h=n and n..'장 마지막 밤에 나타난다.' or '밤에 나타난다.'} end
  return {ic=G.icon(k,b),n=HEROES[k] and b=='' and HEROES[k].n..', '..HEROES[k].role or G.nameOf(k,b),t=G.textOf(k,b),h=b~='' and G.nameOf(k,b:sub(1,-2))..'에서 갈라진다.' or HEROES[k] and '이 주인공으로 시작한다.' or '짓거나 모집한다.'}
end
function G.see(ids)
  local d,nw=G.meta.dex,{} for _,i in ipairs(ids) do if not d[i] then d[i]=1 nw[#nw+1]=i end end
  if #nw==0 then return end
  G.meta.souls=G.meta.souls+#nw*3 local n=G.dexCount()
  G.meta.dexP=0 for _,r in ipairs(G.DEXR) do if n>=G.DEXN*r[1]-1e-9 then G.meta.dexP=G.meta.dexP+1 end end
  if #nw>3 then table.insert(G.toasts,{ic='chest',t='도감에 '..#nw..'가지를 새로 적었다',n=#nw*3})
  else for _,i in ipairs(nw) do local x=G.dexInfo(i) table.insert(G.toasts,{ic=x.ic,t='도감: '..x.n,n=3}) end end
end
function G.scanDex()
  local S,s=G.S,{} if not S then return end
  local function add(k,b) for l=0,#(b or '') do s[#s+1]=k..':'..(b or ''):sub(1,l) end end
  add(S.hero.id,S.hero.br) add('hq',S.hqBr)
  for i=1,#S.occ do local o=S.occ[i] if o and o.k~='hero' then add(o.k,o.br) end end
  for k in pairs(S.cards) do s[#s+1]='c:'..k end for k in pairs(S.evo) do s[#s+1]='v:'..k end
  G.see(s)
end

------------------------------------------------------------ 플레이 기록(이 기기에만 남는다)
G.logs={}
function G.logStart() local S=G.S G.log={at=os.date('%Y-%m-%d %H:%M'),hero=S.hero.id,diff=S.diff,ch=S.ch,days={},fin='진행 중'} G.dayT=G.time G.acts={} end
function G.rec(a) if G.acts then G.acts[a]=(G.acts[a] or 0)+1 end end
function G.logDay(x) if not G.log then return end x.sec=math.floor(G.time-(G.dayT or 0)) x.act=G.acts G.dayT=G.time G.acts={} table.insert(G.log.days,x) end
function G.logEnd(how) if not G.log then return end G.log.fin=how table.insert(G.logs,G.log) while #G.logs>20 do table.remove(G.logs,1) end G.log=nil end
return G
