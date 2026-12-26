-- 게임 규칙. 화면이나 소리는 전혀 모른다.
-- S: 한 판의 상태(저장된다), N: 오늘 밤의 상태(저장되지 않는다)
-- 칸 번호는 1~91, 방향 번호는 0~5(동쪽부터 시계 방향)
local bit=require'game.bits'
local data=require'game.data'
local C,TREE,CH,DIFF,HEROES,CARDS,EVO,REEL,NODES,SIDE=data.C,data.TREE,data.CH,data.DIFF,data.HEROES,data.CARDS,data.EVO,data.REEL,data.NODES,data.SIDE
local BUILDS,UNITS,CARD_IDS,EVO_IDS=data.BUILDS,data.UNITS,data.CARD_IDS,data.EVO_IDS
local floor,ceil,max,min,abs,sin,cos,pi=math.floor,math.ceil,math.max,math.min,math.abs,math.sin,math.cos,math.pi
local insert,remove=table.insert,table.remove
local TYPES={'spirit','fly','fast'}
local EPS=1e-9 -- 점수가 같으면 앞선 칸을 고른다
local E={}

------------------------------------------------------------ 도우미
local function round(x) local f=floor(x) return x-f>=.5 and f+1 or f end
local function has(t,v) for i=1,#t do if t[i]==v then return i end end end
local function copy(t) if type(t)~='table' then return t end local o={} for k,v in pairs(t) do o[k]=copy(v) end return o end
local function slice(t,n) local o={} for i=1,min(n,#t) do o[i]=t[i] end return o end
local function keep(t,f) local o={} for i=1,#t do if f(t[i]) then o[#o+1]=t[i] end end return o end
-- 같은 값의 순서를 지키는 정렬
local function sort(t,less) for i=2,#t do local v,j=t[i],i-1 while j>0 and less(v,t[j]) do t[j+1]=t[j] j=j-1 end t[j+1]=v end return t end
E.round,E.has,E.copy,E.keep,E.sort=round,has,copy,keep,sort

-- 씨앗이 같으면 같은 판이 나오는 난수(mulberry32)
local function imul(a,b)
  local ah,al,bh,bl=bit.rshift(a,16),bit.band(a,0xffff),bit.rshift(b,16),bit.band(b,0xffff)
  return bit.tobit(al*bl+bit.band(ah*bl+al*bh,0xffff)*65536)
end
local function rnd(S)
  local t=bit.tobit(S.rs+0x6D2B79F5) S.rs=t
  t=imul(bit.bxor(t,bit.rshift(t,15)),bit.bor(t,1))
  t=bit.bxor(t,bit.tobit(t+imul(bit.bxor(t,bit.rshift(t,7)),bit.bor(t,61))))
  t=bit.bxor(t,bit.rshift(t,14))
  return (t%4294967296)/4294967296
end
local function pick(S,a) return a[floor(rnd(S)*#a)+1] end
local function shuffle(S,t) local o={} for i=1,#t do o[i]=t[i] end for i=#o,2,-1 do local j=floor(rnd(S)*i)+1 o[i],o[j]=o[j],o[i] end return o end

------------------------------------------------------------ 지도
local R,cells,ALL,D,NB,HQ=C.radius,{},{},{},{},nil
for q=-R,R do for r=max(-R,-q-R),min(R,-q+R) do
  cells[#cells+1]={q=q,r=r,x=1.5*q,y=math.sqrt(3)*(r+q/2)} ALL[#cells]=#cells
  if q==0 and r==0 then HQ=#cells end
end end
for i,a in ipairs(cells) do
  D[i],NB[i]={},{}
  for j,b in ipairs(cells) do
    D[i][j]=(abs(a.q-b.q)+abs(a.r-b.r)+abs(a.q+a.r-b.q-b.r))/2
    if D[i][j]==1 then insert(NB[i],j) end
  end
end
local SD={}
for i,c in ipairs(cells) do SD[i]=floor(math.atan2(c.y,c.x)/(pi/3)+.5+1e-9)%6 end
local function side(i) return SD[i] end
local function where(f) return keep(ALL,f) end
local function each(v) local o={} for i=1,#cells do o[i]=v end return o end
-- 방향 s로 a, 옆으로 b만큼 벗어난 정도
local function along(c,s,a,b) local t=s*pi/3 return -abs(c.x*cos(t)+c.y*sin(t)-a)-abs(-c.x*sin(t)+c.y*cos(t))*b end
E.cells,E.ALL,E.D,E.NB,E.HQ,E.side=cells,ALL,D,NB,HQ,side

------------------------------------------------------------ 갈래(테크트리)
local MUL={atk=true,hp=true,cd=true,out=true}
local MC={}
local function mods(k,br)
  br=br or '' local id=k..':'..br
  if MC[id] then return MC[id] end
  local m={atk=1,hp=1,cd=1,out=1,vs={}}
  for l=1,#br do
    local x=TREE[k] and TREE[k][br:sub(1,l)]
    if x then for q,v in pairs(x.m) do
      if q=='vs' then for t,w in pairs(v) do m.vs[t]=(m.vs[t] or 1)*w end
      elseif MUL[q] then m[q]=m[q]*v else m[q]=(m[q] or 0)+v end
    end end
  end
  MC[id]=m return m
end
local function M(S,o)
  if o.k=='hero' then return mods(S.hero.id,S.hero.br) end
  if o.k=='hq' then return mods('hq',S.hqBr) end
  return mods(o.k,o.br)
end
local function root(S,k) return S.root and S.root[k] or 0 end
local function rA(S) return 1+.06*root(S,'atk') end
local function rH(S) return 1+.07*root(S,'hp') end
local function rO(S) return 1+.06*root(S,'out') end
local function rbr(S,n) local b='' for _=1,n do b=b..(rnd(S)<.5 and 'a' or 'b') end return b end

local function isU(k) return k=='hero' or C.unit[k]~=nil end
local function count(S,k) local n=0 for i=1,#cells do local o=S.occ[i] if o and o.k==k then n=n+1 end end return n end
local function units(S) local n=0 for i=1,#cells do local o=S.occ[i] if o and C.unit[o.k] then n=n+1 end end return n end
local function heroAt(S) for i=1,#cells do local o=S.occ[i] if o and o.k=='hero' then return i end end end
local function steps(v,t) local n=0 for i=1,#t do if v>=t[i] then n=n+1 end end return n end
local function ulv(o) return 1+steps(o.xp or 0,{3,7,12,18}) end
local function UO(S,o) return o.k=='hero' and HEROES[S.hero.id] or C.unit[o.k] end
local function tier(lv) lv=lv or 1 return lv>=5 and 2 or lv>=3 and 1 or 0 end
local function heroT(S) return steps(S.hero.lv,C.heroTier.at) end
local function hqMax(S) return round(C.hqHp*C.hqMul[S.hqLv]*rH(S)*mods('hq',S.hqBr).hp) end
local function lightOf(S,i)
  if i==HQ then return C.light+(mods('hq',S.hqBr).light or 0) end
  local o=S.occ[i]
  return max(1,C.light+(o and M(S,o).light or 0)-(CH[S.ch].dark and o and tier(o.lv)==0 and 1 or 0))
end
local function gun(S,o) return M(S,o).gun or 0 end
local function range(S,o,i)
  local m=M(S,o) if m.gun then return m.grg end
  local U=o.k=='cannon' and C.build.cannon or UO(S,o)
  return U.rg+(m.rg or 0)+(U.rg>1 and isU(o.k) and S.terr[i]=='mount' and 1 or 0)+(o.k=='cannon' and S.hero.id=='seorin' and 1 or 0)
end
local function attack(S,o)
  local m,lv=M(S,o),o.lv or 1
  if m.gun then return rA(S)*m.gun*(lv%2==1 and 1 or 1.15) end
  local v
  if o.k=='hero' then v=UO(S,o).atk*(1+C.lvAtk*(S.hero.lv-1))*C.heroTier.atk[heroT(S)+1]*(1+.25*S.hero.sk.a)
  elseif o.k=='cannon' then v=C.build.cannon.atk*C.tierMul[lv]
  else v=UO(S,o).atk*(1+C.lvAtk*(ulv(o)-1))*C.unitTier.atk[(o.pr or 0)+1]*(1+C.grow.atk*(o.sz or 0)) end
  return rA(S)*m.atk*v
end
local function hpOf(S,o)
  local v
  if o.k=='hero' then v=UO(S,o).hp*(1+C.lvAtk*(S.hero.lv-1))*C.heroTier.hp[heroT(S)+1]*(1+.3*S.hero.sk.b)
  elseif isU(o.k) then v=C.unit[o.k].hp*(1+C.lvAtk*(ulv(o)-1))*C.unitTier.hp[(o.pr or 0)+1]*(1+C.grow.hp*(o.sz or 0))
  else v=C.build[o.k].hp*(o.k=='beacon' and S.nodes.b1 and 1.4 or 1)*C.tierMul[o.lv or 1] end
  return rH(S)*M(S,o).hp*v
end

------------------------------------------------------------ 봉수망
local function lk(S,i)
  if i==HQ then return tier(S.hqLv) end
  local o=S.occ[i] return o and o.k=='beacon' and M(S,o).link or 0
end
local function linkR(S,L,a,b) return L+((S.terr[a]=='mount' or S.terr[b]=='mount') and a~=HQ and b~=HQ and 1 or 0)+max(lk(S,a),lk(S,b)) end
-- 켜진 봉수대(live), 이어진 선(links), 밝은 칸(lit), 그물 안쪽(mesh), 켜진 수(n)
local function net(S,force)
  local bs={HQ}
  for i=1,#cells do local o=S.occ[i] if o and o.k=='beacon' and not ((o.off or 0)>0) then bs[#bs+1]=i end end
  local L,live,links,deg=C.link+(S.nodes.b3 and S.fork=='b3a' and 1 or 0),{[HQ]=true},{},{}
  for a=1,#bs do for b=a+1,#bs do if D[bs[a]][bs[b]]<=linkR(S,L,bs[a],bs[b]) then links[#links+1]={bs[a],bs[b]} end end end
  local go=true
  while go do go=false for _,l in ipairs(links) do if live[l[1]]~=live[l[2]] then live[l[1]],live[l[2]]=true,true go=true end end end
  if force then for _,b in ipairs(bs) do live[b]=true end end
  for _,l in ipairs(links) do local a,b=l[1],l[2] if live[a] and live[b] then deg[a]=(deg[a] or 0)+1 deg[b]=(deg[b] or 0)+1 end end
  local lit,mesh,n=each(false),each(false),-1
  for i in pairs(live) do
    n=n+1 local r,m=lightOf(S,i),(deg[i] or 0)>=2 and i~=HQ
    for j=1,#cells do if D[i][j]<=r then lit[j]=true if m then mesh[j]=true end end end
  end
  return {live=live,links=links,lit=lit,mesh=mesh,L=L,n=n}
end
local function litN(S) local n=0 for _,v in ipairs(net(S).lit) do if v then n=n+1 end end return n end
local function see(S) S.maxLit=max(S.maxLit,litN(S)) end

------------------------------------------------------------ 명령과 비용
local function hqC(S) return mods('hq',S.hqBr).cmd or 0 end
local function extra(S) return hqC(S)+(S.dexc and 1 or 0) end
local function maxCmd(S) return min(C.cmdMax+extra(S),C.cmd+extra(S)+(S.nodes.b2 and 1 or 0)+floor(net(S).n/C.beaconPerCmd)) end
local function dawnCmd(S)
  S.cmd=max(1,maxCmd(S)-(S.tired and 2 or 0))
  S.tired,S.traded,S.toiled,S.hired=false,false,false,false
  S.moves,S.spins,S.hero.free=0,0,true
end
local function disc(S,k)
  local v,id,d=1,S.hero.id,0
  if k=='beacon' then if S.nodes.b3 and S.fork=='b3a' then v=v*.8 end if id=='hangyeol' then v=v*.8 end
  elseif k=='cannon' and id=='seorin' then v=v*.7 end
  for i=1,#cells do local o=S.occ[i] if o and (o.br or '')~='' then d=d+(M(S,o).disc or 0) end end
  return v*(1-.05*S.hero.sk.d)*(1-min(.3,d))
end
local function cost(S,k)
  if isU(k) then return round(C.unit[k].cost*(S.hero.id=='yunseo' and .7 or 1)) end
  return max(1,round(C.build[k].cost*C.costGrow^count(S,k)*disc(S,k)))
end
local function can(S,k,i,N)
  if S.occ[i] or i==HQ or S.terr[i]=='sea' or S.terr[i]=='ruin' then return false end
  N=N or net(S)
  if N.lit[i] then return true end
  if k=='beacon' then for b in pairs(N.live) do if D[b][i]<=linkR(S,N.L,b,i) then return true end end end
  return false
end
local function afford(S,k) return S.cmd>0 and (isU(k) and S.food or S.wood)>=cost(S,k) end
local function upCost(S,o) if o.k=='hq' then return C.hqUp[S.hqLv] end return round(C.build[o.k].cost*C.upMul[o.lv or 1]*disc(S,o.k)) end
local function at(S,i) if i==HQ then return {k='hq',lv=S.hqLv,br=S.hqBr} end return S.occ[i] end
local function canUp(S,i) local o=at(S,i) return o and not isU(o.k) and (o.lv or 1)<C.maxLv and S.cmd>0 and S.wood>=upCost(S,o) or false end

------------------------------------------------------------ 갈래 고르기, 증축, 승급
local function heroPend(S) return min(2,heroT(S))>#S.hero.br end
-- 다음 증축·승급에서 고를 수 있는 갈래
local function branches(S,i)
  local o=at(S,i) if not o then return {} end
  if o.k=='hero' then return heroPend(S) and {S.hero.br..'a',S.hero.br..'b'} or {} end
  local br=o.br or ''
  if isU(o.k) then return (o.pr or 0)<2 and {br..'a',br..'b'} or {} end
  local t,n=tier(o.lv),tier((o.lv or 1)+1)
  if n<=t then return {} end
  if n==1 then return {'a','b'} end
  if br=='' then br='a' end return {br..br:sub(1,1)}
end
local function job(S,br)
  if not heroPend(S) or not TREE[S.hero.id][br] or #br~=#S.hero.br+1 or br:sub(1,#br-1)~=S.hero.br then return false end
  S.hero.br=br local i=heroAt(S) if i then S.occ[i].hp=hpOf(S,S.occ[i]) end return true
end
local function upgrade(S,i,br)
  if not canUp(S,i) then return false end
  local bs=branches(S,i) if #bs>0 and not has(bs,br) then br=bs[1] end
  S.cmd=S.cmd-1
  if i==HQ then
    S.wood=S.wood-upCost(S,{k='hq'}) local m,c=hqMax(S),hqC(S)
    S.hqLv=S.hqLv+1 if #bs>0 then S.hqBr=br end
    S.hq=S.hq+hqMax(S)-m S.cmd=S.cmd+max(0,hqC(S)-c)
  else
    local o=S.occ[i] S.wood=S.wood-upCost(S,o)
    o.lv=(o.lv or 1)+1 if #bs>0 then o.br=br end o.hp=hpOf(S,o)
  end
  see(S) return true
end
local function canPro(S,i)
  local o=S.occ[i] if not o or not C.unit[o.k] then return false end
  local p=o.pr or 0 return p<2 and ulv(o)>=C.promoteLv[p+1] and S.sp>=C.promoteCost[p+1]
end
local function promote(S,i,br)
  if not canPro(S,i) then return false end
  local o,bs=S.occ[i],branches(S,i)
  S.sp=S.sp-C.promoteCost[(o.pr or 0)+1]
  o.br=has(bs,br) and br or bs[(i-1+S.day)%2+1] o.pr=(o.pr or 0)+1 o.hp=hpOf(S,o) return true
end
-- 부대 이름: 고을 이름을 차례로 붙인다
local TOWN={'동래','김해','밀양','경주','안동','상주','진주','영천','울산','합천','거창','남해','청도','성주','예천','풍기','고령','의령','함안','창녕','하동','언양','기장','영주'}
local BAND={archer='활패',spear='창패',monk='승병패'}
local function christen(S,o) if not C.unit[o.k] or o.nm then return end S.nn=(S.nn or bit.band(S.rs,15))+1 local n=(S.nn-1)%#TOWN+1 o.nm=TOWN[n]..(S.nn>#TOWN+15 and ' 둘째 ' or ' ')..BAND[o.k] end
local function build(S,k,i)
  if not afford(S,k) or not can(S,k,i) then return false end
  local c,u,b4=cost(S,k),isU(k),floor(net(S).n/C.beaconPerCmd)
  if u then S.food=S.food-c else S.wood=S.wood-c end
  S.cmd=S.cmd-1
  S.occ[i]={k=k,xp=u and S.nodes.m4 and 3 or 0,lv=1} S.occ[i].hp=hpOf(S,S.occ[i]) if u then christen(S,S.occ[i]) end
  if k=='beacon' and floor(net(S).n/C.beaconPerCmd)>b4 and maxCmd(S)<=C.cmdMax+extra(S) then S.cmd=S.cmd+1 end
  see(S) return true
end

------------------------------------------------------------ 살림
local function yieldAt(S,k,i,N)
  N=N or net(S) local v,o=C.build[k].out[2]*(1+C.distBonus*D[i][HQ]),S.occ[i]
  if k=='lumber' and S.terr[i]=='forest' or k=='farm' and S.terr[i]=='field' then v=v*1.5 end
  if S.nodes.b3 and S.fork=='b3b' and N.mesh[i] then v=v*1.3 end
  return v*rO(S)*(o and o.k==k and C.tierMul[o.lv or 1]*M(S,o).out or 1)
end
local function harvest(S,mul)
  local N,h,m=net(S),{wood=0,food=0,sp=0},(mul or 1)*(S.toiled and .5 or 1)
  for i=1,#cells do local c=S.occ[i] local b=c and C.build[c.k]
    if b and b.out and N.lit[i] then h[b.out[1]]=h[b.out[1]]+yieldAt(S,c.k,i,N) end end
  for r,v in pairs(h) do h[r]=round(v*m) end return h
end
local function upkeep(S) local a=0 for i=1,#cells do local o=S.occ[i] if o and C.unit[o.k] and not o.free then a=a+C.unit[o.k].up+(o.sz or 0) end end return a end
local function raze(S,i)
  local o=S.occ[i] if not o or o.k=='hero' then return end
  S.occ[i]=false
  if isU(o.k) then S.food=S.food+floor(cost(S,o.k)*C.refund) return end
  local w=cost(S,o.k) for l=1,(o.lv or 1)-1 do w=w+C.build[o.k].cost*C.upMul[l]*disc(S,o.k) end
  S.wood=S.wood+floor(w*C.refund)
end
local function canMove(S,a,b)
  local o=S.occ[a] if not o or a==b then return false end
  S.occ[a]=false local r=can(S,o.k=='beacon' and 'beacon' or 'wall',b) S.occ[a]=o return r
end
local function move(S,a,b)
  local o=S.occ[a] if not canMove(S,a,b) then return false end
  if o.k=='hero' and S.hero.free then S.hero.free=false
  else
    if S.moves<1 then if S.cmd<1 then return false end S.cmd=S.cmd-1 S.moves=3 end
    S.moves=S.moves-1
  end
  S.occ[a]=false S.occ[b]=o return true
end
local function explore(S,i)
  if S.cmd<1 or S.terr[i]~='ruin' or not net(S).lit[i] then return end
  S.cmd=S.cmd-1 S.terr[i]='plain' local v=rnd(S)
  if v<.35 then S.wood=S.wood+25 return '무너진 창고에서 목재 25를 찾았다.' end
  if v<.7 then S.food=S.food+22 return '묻어 둔 항아리에서 군량 22를 찾았다.' end
  S.sp=S.sp+6 return '돌탑에 깃든 신력 6을 얻었다.'
end
local function trade(S,from)
  local to=from=='wood' and 'food' or 'wood'
  if not S.nodes.e2 or S.traded or S[from]<15 then return false end
  S[from]=S[from]-15 S[to]=S[to]+12 S.traded=true return true
end
local function hireCost(S) return round((C.hire.cost+C.hire.up*(S.day-1))*(S.nodes.e4 and .5 or 1)) end
local function hire(S) local c=hireCost(S) if S.hired or S.coin<c then return false end S.coin=S.coin-c S.hired=true S.cmd=S.cmd+1 return true end
local function toil(S) if not S.nodes.e3 or S.toiled then return false end S.toiled=true S.cmd=S.cmd+2 return true end
local function charm(S,i)
  local o=S.occ[i] if not S.nodes.s2 or not o or not isU(o.k) or o.ch or S.sp<C.charm then return false end
  S.sp=S.sp-C.charm o.ch=true return true
end

------------------------------------------------------------ 주인공
local function mastery(x) return steps(x or 0,{8,24,48}) end
local function need(lv) return 14+8*lv end
local function putHero(S,p)
  local N=net(S) local c=where(function(i) return can(S,'wall',i,N) end)
  sort(c,function(a,b) if D[a][HQ]~=D[b][HQ] then return D[a][HQ]<D[b][HQ] end return side(a)<3 and side(b)>=3 end)
  if #c==0 then return end
  local o={k='hero',xp=0} o.hp=hpOf(S,o)*p S.occ[c[1]]=o
end
local function giveHero(S,id,m) S.hero={id=id,br='',lv=1+(m or 0),xp=0,pt=1+(m or 0),sk={a=0,b=0,c=0,d=0,e=0},free=true} putHero(S,1) end
local function gain(S,n)
  local h,up=S.hero,0 h.xp=h.xp+n
  while h.lv<10 and h.xp>=need(h.lv) do h.xp=h.xp-need(h.lv) h.lv=h.lv+1 h.pt=h.pt+1 up=up+1 end return up
end
local function train(S) if S.cmd<1 then return false end S.cmd=S.cmd-1 gain(S,C.train) return true end
local function heal(S) local i=heroAt(S) if i then S.occ[i].hp=hpOf(S,S.occ[i]) end end
local function learn(S,id) local h=S.hero if h.pt<1 or h.sk[id]>=3 then return false end h.pt=h.pt-1 h.sk[id]=h.sk[id]+1 heal(S) return true end
local function unlearn(S) local h=S.hero for k,v in pairs(h.sk) do h.pt=h.pt+v h.sk[k]=0 end heal(S) end

------------------------------------------------------------ 새 판
local function LUCK() return {coin=C.spin.start,spins=0,cards={},evo={},gx=0,gl=0,chest=0,pend=0,hqLv=1,hqBr='',bag=0,fest=0,ch=1,diff='normal'} end
local function newRun(meta,seed,hid)
  hid=HEROES[hid] and hid or 'hangyeol'
  local ch=CH[meta.ch] and meta.ch or 1 local H=CH[ch]
  local S={rs=bit.tobit(seed),day=1,cmd=0,wood=C.start.wood,food=C.start.food,sp=C.start.sp,nodes=copy(meta.nodes),fork=meta.fork or 'b3a',terr={},occ=each(false),plans={},kills=0,maxLit=0,moves=0,tired=false,hungry=false,traded=false,toiled=false,hired=false,hq=C.hqHp,log={},rew=C.rewinds}
  for k,v in pairs(LUCK()) do S[k]=v end
  S.root,S.diff,S.ch=copy(meta.root or {}),DIFF[meta.diff] and meta.diff or 'normal',ch
  if S.nodes.e1 then S.wood=S.wood+20 end if S.nodes.s1 then S.sp=S.sp+4 end if S.nodes.e4 then S.coin=S.coin+12 end
  local dp=meta.dexP or 0
  if dp>0 then S.wood=S.wood+10 end if dp>1 then S.sp=S.sp+3 end if dp>2 then S.coin=S.coin+8 end if dp>3 then S.dexc=true end
  S.hq=hqMax(S)
  for i=1,#cells do
    local v,m=rnd(S),H.mix
    if D[i][HQ]==R and side(i)<3 and H.coast then S.terr[i]=v<.75 and 'sea' or 'plain'
    else S.terr[i]=v<m[1] and 'forest' or v<m[2] and 'mount' or v<m[3] and 'field' or 'plain' end
  end
  S.terr[HQ]='mount' local near=shuffle(S,NB[HQ])
  for k,t in ipairs{'forest','forest','field','field','plain','mount'} do S.terr[near[k]]=t end
  local ru=where(function(i) return D[i][HQ]==3 or D[i][HQ]==2 end) for _=1,3 do S.terr[pick(S,ru)]='ruin' end
  if H.river then for i,c in ipairs(cells) do local w=c.y+sin(c.x*.55)*.5 if abs(w-3.4)<.88 and D[i][HQ]>1 then S.terr[i]='sea' end end end
  if H.walls then
    S.hero={id=hid,br='',lv=1,sk={a=0,b=0,c=0,d=0,e=0}}
    for _,i in ipairs(slice(shuffle(S,where(function(i) return D[i][HQ]==2 and S.terr[i]~='sea' and S.terr[i]~='ruin' end)),5)) do
      S.occ[i]={k='wall',xp=0,lv=2} S.occ[i].hp=hpOf(S,S.occ[i]) end
  end
  local prev
  for n=1,C.days do
    local m repeat m=pick(S,TYPES) until m~=prev prev=m
    S.plans[n]={main=m,sides=slice(shuffle(S,H.pool),n<3 and 1 or n<7 and 2 or 3)}
  end
  giveHero(S,hid,mastery((meta.hx or {})[hid]))
  if S.nodes.b4 then
    S.hqLv=2 S.hq=hqMax(S) local N=net(S)
    local c=where(function(i) return D[i][HQ]==3 and can(S,'beacon',i,N) end)
    if #c>0 then local i=pick(S,c) S.occ[i]={k='beacon',xp=0,lv=1} S.occ[i].hp=hpOf(S,S.occ[i]) end
  end
  -- 지난 판에 잃은 부대가 원귀가 되어 둘째 밤부터 하나씩 나타난다
  S.ghosts={} for q,f in ipairs(meta.fallen or {}) do if q>6 then break end local g=copy(f) g.day=q+1 S.ghosts[q]=g end
  dawnCmd(S) S.maxLit=litN(S) return S
end

------------------------------------------------------------ 신통 카드
local function card(S,k) return S.cards[k] or 0 end
-- 인연: 짝이 되는 시설의 단을 모두 더한 만큼 카드가 강해진다
local function syn(S,k)
  local b,a=CARDS[k].by,0 if not b then return 1 end
  for i=1,#cells do local o=S.occ[i] if o and o.k==b then a=a+(o.lv or 1) end end
  return min(C.syn.max,C.syn.base+C.syn.per*a)
end
local function pw(S,k) local n=card(S,k) return n>0 and n*syn(S,k) or 0 end
local function avail(S) return keep(CARD_IDS,function(k) return card(S,k)<C.cardMax end) end
local function offer(S,n)
  local p,out,L=avail(S),{},card(S,'luck')
  while #out<(n or 3) and #p>0 do
    local w,sum={},0 for i,k in ipairs(p) do w[i]=1+(card(S,k)>0 and .7 or 0) sum=sum+w[i] end
    local v,i=rnd(S)*sum,1 v=v-w[1] while v>0 and i<#p do i=i+1 v=v-w[i] end
    local id,q=remove(p,i),rnd(S) local pL,pR=C.rarity[3]*(1+.25*L),C.rarity[2]*(1+.1*L)
    out[#out+1]={id=id,r=q<pL and 3 or q<pL+pR and 2 or 1}
  end
  return out
end
local function addCard(S,id,n) S.cards[id]=min(C.cardMax,card(S,id)+n) end
local function evoReady(S) return keep(EVO_IDS,function(k) return not S.evo[k] and card(S,k)>=3 and card(S,EVO[k].by)>=1 end) end
local function lvNeed(S) return C.lvNeed+C.lvUp*S.gl end

------------------------------------------------------------ 밤: 준비
local function enemyN(n,S) return round((C.eBase+C.ePer*n)*(CH[S.ch].num or 1)) end
local function waves(S)
  local n,p=S.day,S.plans[S.day] local out,num,s=  {},enemyN(n,S),p.sides
  for k=0,num-1 do out[#out+1]={k=k<ceil(num*.6) and p.main or TYPES[(k+n)%3+1],s=s[k%#s+1]} end
  if n==3 or n==5 then out[#out+1]={k=p.main,s=s[1],big=true} end
  if n==6 then for q,v in ipairs(s) do out[#out+1]={k=TYPES[(n+q-1)%3+1],s=v,big=true} end end
  if n>1 then for q=0,n>5 and 1 or 0 do out[#out+1]={k=TYPES[(n+q)%3+1],s=s[(q+1)%#s+1],gold=true} end end
  for q,g in ipairs(S.ghosts or {}) do if g.day==n and not g.done then out[#out+1]={k='ghost',s=s[q%#s+1],gh=q} end end
  for _=1,S.goldx or 0 do out[#out+1]={k=p.main,s=s[1],gold=true} end
  if n==C.days then out[#out+1]={k=CH[S.ch].boss,s=s[1]} end
  return out
end
local function startNight(S,sig)
  local w=C.signal[sig].w if S.wood<w then return end
  S.wood=S.wood-w S.sig=sig
  local N={t=0,en={},sp={},fx={},id=0,ult=1,force=0,buff=0,stun=0,combo=0,best=0,ct=0,zap=1.5,burn=1,pend=0,coin=0,v=0,maps={},over=0,kills=0,lost={},stole=0,tr=0,fl=S.fl0 or C.flame.start,sg={0,0,0,0,0},dimcd=0,amb=0,hqo={k='hq',cd=0,lv=S.hqLv}}
  local list=waves(S)
  for k,e in ipairs(list) do
    local cs=where(function(i) return D[i][HQ]==R and side(i)==e.s end)
    e.t=(C.enemy[e.k].boss or e.big) and 5 or .6+(k-1)*(C.spawnSec/#list) e.c=pick(S,cs) N.sp[k]=e
  end
  S.fl0,S.goldx=nil,nil N.net=net(S) for i=1,#cells do local o=S.occ[i] if o then o.cd,o.off=0,0 end end
  return N
end

------------------------------------------------------------ 밤: 싸움
local function renet(S,N)
  N.v=N.v+1 local b=N.net.n N.net=net(S,N.force>0)
  if N.net.n>=b or N.cut then return end
  for i=1,#cells do local o=S.occ[i] if o and o.k=='beacon' and not N.net.live[i] then
    N.cut=true insert(S.log,S.day..'번째 밤에 봉수망이 끊겼다.') return end end
end
-- 둘레에 미치는 힘을 칸마다 더해 둔다
local FK={'aura','ard','heal','tw','slow'}
-- 곁에 선 부대끼리의 어울림. 궁수는 앞을 막아 줄 이가 있어야 산다
function E.bond(S,i)
  local o=S.occ[i] local b={atk=1,def=1,heal=0} if not o or not isU(o.k) then return b end
  local me,sp,mk,wa=0,0,0,0
  for _,j in ipairs(NB[i]) do local u=S.occ[j] if u then
    if u.k=='wall' then wa=wa+1 elseif isU(u.k) then if UO(S,u).melee then me=me+1 end if u.k=='spear' then sp=sp+1 elseif u.k=='monk' then mk=mk+1 end end end end
  if not UO(S,o).melee then
    if me+wa>0 then b.atk=1.3 b.n='엄호' b.t='앞을 막아 주는 이가 있어 공격력 +30%'
    elseif o.k~='hero' then b.atk=.75 b.def=1.6 b.n='홀로 선 궁수' b.t='곁에 창병·승병·목책이 없어 공격력 -25%, 받는 피해 +60%' end
  elseif o.k=='spear' and sp>0 then b.def=1-.15*min(2,sp) b.n='방진' b.t='곁의 창병 덕에 받는 피해 -'..15*min(2,sp)..'%' end
  if mk>0 then b.heal=.012*min(2,mk) b.m='곁의 승병이 상처를 돌본다' end
  return b
end
local function fields(S,N)
  if N.fv==N.v and N.fd then return N.fd end
  local f={} for _,k in ipairs(FK) do f[k]=each(0) end
  local function put(i,m,ex)
    local r=min(4,m.R or 2)
    for j=1,#cells do if D[i][j]<=r and (j~=i or ex) then
      for _,k in ipairs(FK) do local v=(m[k] or 0)+(ex and ex[k] or 0) if v~=0 and not (j==i and k=='aura') then f[k][j]=f[k][j]+v end end
    end end
  end
  if S.hqBr~='' then put(HQ,mods('hq',S.hqBr)) end
  for i=1,#cells do local o=S.occ[i] if o then
    if o.k=='hero' then put(i,M(S,o),{aura=.12*S.hero.sk.c+(S.hero.id=='yunseo' and .25 or 0),heal=S.hero.id=='haeun' and 6 or 0})
    elseif (o.br or '')~='' and (isU(o.k) or N.net.lit[i]) then put(i,M(S,o)) end
  end end
  f.ba,f.bd=each(1),each(1)
  for i=1,#cells do local o=S.occ[i] if o and isU(o.k) then local b=E.bond(S,i) f.ba[i],f.bd[i]=b.atk,b.def f.heal[i]=f.heal[i]+b.heal*hpOf(S,o) end end
  N.fv,N.fd=N.v,f return f
end
local function strike(S,N,e,a,o,cr)
  if e.hp<=0 then return end
  if e.k=='bulg' and e.ph and (e.melt or 0)<=N.t then a=a*.35 end
  if N.sg[4]>0 and N.net.lit[e.c] then a=a*1.25 end
  e.hp=e.hp-a if C.enemy[e.k].boss and not e.ph and e.hp<e.mx/2 and e.hp>0 then E.phase(S,N,e) end insert(N.fx,{t='dmg',a=e.c,nx=e.nx,p=e.p,n=round(a),cr=cr})
  if e.hp>0 then return end
  N.kills=N.kills+1 S.kills=S.kills+1
  local hd=E.horde(S,e) S.heads=(S.heads or 0)+hd N.heads=(N.heads or 0)+hd
  if o then o.kl=(o.kl or 0)+hd end
  if e.gh then S.ghosts[e.gh].done=true S.back=S.back or {} insert(S.back,e.gh) end
  if o and C.unit[o.k] then o.xp=(o.xp or 0)+(S.nodes.m3 and 2 or 1) end
  if e.loot then S[e.loot[1]]=S[e.loot[1]]+e.loot[2] end
  N.combo=N.combo+1 N.ct=N.t N.best=max(N.best,N.combo)
  local c=C.enemy[e.k].boss and 12 or e.big and 8 or e.gold and 4 or rnd(S)<C.coinP and 1 or 0
  if N.combo%10==0 then c=c+2 end
  c=floor(c*(1+.4*pw(S,'wealth'))+rnd(S)*.999*(c>0 and 1 or 0)*(card(S,'wealth')>0 and 1 or 0))
  S.coin=S.coin+c N.coin=N.coin+c if e.gold or e.big then S.chest=S.chest+1 end
  S.gx=S.gx+(e.big and 5 or e.gold and 3 or 1)
  while S.gx>=lvNeed(S) do S.gx=S.gx-lvNeed(S) S.gl=S.gl+1 N.pend=N.pend+1 end
  insert(N.fx,{t='die',a=e.c,nx=e.nx,p=e.p,c=c,m=N.combo})
end
local function hurt(S,N,i,d,who)
  local sg=C.signal[2]
  if S.sig==2 then d=d*((who.k=='fly' or who.k=='fast') and sg.def2 or sg.def) end
  d=d*.88^pw(S,'ward')*(1-min(.5,fields(S,N).ard[i]))*fields(S,N).bd[i]*(N.sg[1]>0 and N.net.lit[i] and .55 or 1)
  local hi,o=heroAt(S),S.occ[i]
  if S.hero.sk.d>0 and hi and D[hi][i]<=2 and (i==HQ or o and not isU(o.k)) then d=d*(1-.15*S.hero.sk.d) end
  if i==HQ then
    S.hq=S.hq-d insert(N.fx,{t='hit',a=i,hq=true})
    if S.hq<=0 then N.over=2 N.killer=who end return
  end
  if not o then return end
  if isU(o.k) and S.terr[i]=='forest' then d=d*.8 end
  o.hp=o.hp-d insert(N.fx,{t='hit',a=i}) local m=M(S,o)
  if m.thorns then strike(S,N,who,(d+8)*m.thorns*1.5) if m.tstun and rnd(S)<m.tstun then who.st=1.2 end end
  if o.hp<=0 then
    if C.unit[o.k] then S.fallen=S.fallen or {} insert(S.fallen,{nm=o.nm,k=o.k,br=o.br or '',xp=o.xp or 0,pr=o.pr or 0,sz=o.sz or 0,kl=o.kl or 0,at=S.day,by=who.k}) end
    S.occ[i]=false insert(N.lost,{k=o.k,i=i,lv=o.lv,br=o.br,nm=o.nm}) N.v=N.v+1 insert(N.fx,{t='fall',a=i,k=o.k})
    if o.k=='beacon' then renet(S,N) end
  end
end
-- 목표까지의 거리 지도. f 날기, s 목책 통과, g 걷기
local function dmap(S,N,tg,mode)
  local key=tg..mode local m=N.maps[key] if m and m.v==N.v then return m.d end
  local d,q=each(1e9),{tg} d[tg]=0
  while #q>0 do
    local bi=1 for a=2,#q do if d[q[a]]<d[q[bi]] then bi=a end end
    local c=remove(q,bi) local o,w=S.occ[c],1
    if mode~='f' then
      if S.terr[c]=='sea' then w=2 end
      if o and c~=tg and not (mode=='s' and o.k=='wall') then w=w+3 end
    end
    for _,j in ipairs(NB[c]) do if d[c]+w<d[j] then d[j]=d[c]+w q[#q+1]=j end end
  end
  N.maps[key]={v=N.v,d=d} return d
end
local function seen(S) return S.sig==3 end
local PROD={lumber=true,farm=true,shrine=true}
local function target(S,e)
  if e.flee then return e.home end if E.dimmed then return HQ end
  local b,bd,near=HQ,1e9,D[e.c]
  if e.k=='bulg' then bd=near[HQ]+1 elseif e.k=='spirit' or e.k=='ghost' or C.enemy[e.k].boss then return HQ end
  for i=1,#cells do local o=S.occ[i]
    if o and near[i]<bd and (e.k=='bulg' and not isU(o.k) or e.k~='bulg' and (PROD[o.k] or e.k=='fly' and o.k=='beacon')) then bd=near[i] b=i end end
  return b
end
local function ty(e) return C.enemy[e.k].ty or e.k end
local function fl(e) return C.enemy[e.k].fl end
local function douse(S,N,i) S.occ[i].off=4 insert(N.fx,{t='douse',a=i}) end

-- 우두머리의 특기
-- 체력이 반으로 줄면 싸우는 방식이 바뀐다
local PH={boss='물이 차오른다! 봉화가 모두 꺼지고 원귀가 밀려온다',tiger='산군이 울부짖자 야광귀 떼가 몰려온다',horse='고삐가 끊어졌다! 쉬지 않고 내달린다',imugi='물기둥이 솟는다! 물벼락이 더 넓게 쏟아진다',bulg='온몸이 쇠로 뒤덮였다! 불덩이를 던져 녹여야 한다',dark='꺼진 봉화마다 어둑시니가 자라난다. 불을 지켜라'}
E.PH=PH
function E.phase(S,N,e)
  e.ph=2 e.ds=1 e.atk=e.atk*1.2 N.phase={k=e.k,t=PH[e.k]} insert(N.fx,{t='ult',a=e.c})
  local add=e.k=='boss' and 'spirit' or (e.k=='tiger' or e.k=='horse') and 'fast' or e.k=='imugi' and 'fly' or 'spirit'
  for q=1,e.k=='bulg' and 2 or 4 do insert(N.sp,{k=add,s=e.s,c=NB[e.c][(q*2-1)%#NB[e.c]+1],t=N.t+q*.25}) end
  if e.k=='boss' then for i=1,#cells do local o=S.occ[i] if o and o.k=='beacon' then o.off=3 insert(N.fx,{t='douse',a=i}) end end N.renet=true end
end
local BOSS={
  tiger=function(S,N,e)
    e.ds=8 for i=1,#cells do local o=S.occ[i] if o and isU(o.k) and D[i][e.c]<=2 then o.cd=max(o.cd or 0,2.5) end end insert(N.fx,{t='douse',a=e.c}) end,
  horse=function(S,N,e) e.ds=e.ph and 2.4 or 6 e.dash=1.6 end,
  imugi=function(S,N,e)
    e.ds=e.ph and 5 or 8 local R2=e.ph and 3 or 2 insert(N.fx,{t='douse',a=e.c})
    for i=1,#cells do if S.occ[i] and D[i][e.c]<=R2 then hurt(S,N,i,e.atk*.8,e) end end
    if D[e.c][HQ]<=2 then hurt(S,N,HQ,e.atk*.8,e) end end,
  dark=function(S,N,e)
    e.ds=9 local b=where(function(i) local o=S.occ[i] return o and o.k=='beacon' and not ((o.off or 0)>0) end)
    sort(b,function(x,y) return D[e.c][x]<D[e.c][y] end)
    for _,i in ipairs(slice(b,3)) do douse(S,N,i) if e.ph then e.hp=min(e.mx,e.hp+e.mx*.03) end end renet(S,N) end,
  boss=function(S,N,e)
    e.ds=10 local b,bd=nil,99
    for i=1,#cells do local o=S.occ[i] if o and o.k=='beacon' and not ((o.off or 0)>0) and D[e.c][i]<bd then bd=D[e.c][i] b=i end end
    if b then douse(S,N,b) renet(S,N) end end}

local function spawn(S,N,s)
  local T,H,F,g=C.enemy[s.k],CH[S.ch],DIFF[S.diff],S.day-1
  local hp=H.hp*F.hp*C.eHp*C.eHpGrow^g*T.hp*(s.big and C.midBossHp*2 or s.gold and C.goldHp or T.boss and 1.8 or 1)
  N.id=N.id+1
  local gh=s.gh and S.ghosts[s.gh] if gh then hp=hp*(1+.12*ulv(gh)+.35*gh.pr+.08*gh.sz)*(S.calm and .6 or 1) end
  insert(N.en,{id=N.id,k=s.k,gh=s.gh,big=s.big or T.boss and true,gold=s.gold,c=s.c,home=s.c,nx=0,p=0,hp=hp,mx=hp,atk=H.atk*F.atk*C.eAtk*C.eAtkGrow^g*T.atk*(s.big and 1.8 or s.gold and 1.4 or 1),cd=0,hits=0,s=s.s,ds=9,g=0,st=0,sl=0,dash=0})
end
-- 요괴 한 마리의 한 걸음
local function act(S,N,e,eng,F,dt)
  if e.st>0 then e.st=e.st-dt return end
  if e.sl>0 then e.sl=e.sl-dt end
  e.cd=e.cd-dt if e.hp<=0 then return end
  if BOSS[e.k] then e.ds=e.ds-dt if e.ds<=0 then BOSS[e.k](S,N,e) if N.over>0 then return end end if e.dash>0 then e.dash=e.dash-dt end end
  local fly=fl(e)
  if e.nx>0 then
    e.p=e.p+dt*C.eSpeed*(CH[S.ch].spd or 1)*(e.dash>0 and 3 or 1)*(e.sl>0 and .5 or 1)*(N.sg[4]>0 and N.net.lit[e.c] and .5 or 1)*(1-min(.6,F.slow[e.c]))*.9^pw(S,'frost')*C.enemy[e.k].sp/(S.terr[e.nx]=='sea' and not fly and 2 or 1)
    if e.p<1 then return end
    e.c,e.nx,e.p=e.nx,0,0
    if e.flee and e.c==e.home then e.gone=true return end
  end
  if N.dim then e.g=0 end
  if not fly and not e.flee and not N.dim and e.g==0 then for _,j in ipairs(NB[e.c]) do local o=S.occ[j]
    if o and isU(o.k) and UO(S,o).melee and (eng[j] or 0)<(o.k=='hero' and 5 or 4)+(M(S,o).hold or 0) then e.g=j eng[j]=(eng[j] or 0)+1 break end end end
  local to
  if e.g>0 then to=e.g else
    local tg=target(S,e)
    if not e.flee and D[e.c][tg]<=1 then to=tg else
      local d,b=dmap(S,N,tg,fly and 'f' or e.k=='spirit' and 's' or 'g'),NB[e.c][1]
      for _,j in ipairs(NB[e.c]) do if d[j]<d[b] or d[j]==d[b] and ((j-1)*7+e.id)%5<((b-1)*7+e.id)%5 then b=j end end
      local o=S.occ[b]
      if not fly and not e.flee and (b==HQ or o and not N.dim and not (e.k=='spirit' and o.k=='wall')) then to=b else e.nx=b end
    end
  end
  if not to or e.cd>0 then return end
  e.cd=1 local o=S.occ[to] local pr=o and PROD[o.k]
  hurt(S,N,to,e.atk,e) if e.k=='bulg' then e.hp=min(e.mx,e.hp+e.mx*.012) end
  if e.k=='fast' and pr and not e.big and S.sig~=2 then
    e.hits=e.hits+1
    if e.hits>=3 then local r=C.build[o.k].out[1] local a=min(S[r],r=='sp' and 2 or 6)
      S[r]=S[r]-a e.loot={r,a} e.flee=true e.g=0 N.stole=N.stole+a end
  end
end
-- 부대, 포루, 불화살 봉수대 하나의 공격
local function reach(i,e) return min(D[i][e.c],e.nx>0 and D[i][e.nx] or 99) end
local function shoot(S,N,i,o,F,dt)
  local m=M(S,o) local cn=o.k=='cannon' or m.gun and not ((o.off or 0)>0)
  if cn then if not N.net.lit[i] then return end elseif not isU(o.k) then return end
  o.cd=(o.cd or 0)-dt if o.cd>0 then return end
  local U=o.k=='cannon' and C.build.cannon or cn and {rg=m.grg} or UO(S,o)
  local lt,mel=N.net.lit[i],not cn and U.melee
  local rg=range(S,o,i)+(o.k=='archer' and S.sig==2 and 1 or 0)+(mel and lt and N.sg[3]>0 and 1 or 0)
  local b,bs=nil,-1e9
  for _,e in ipairs(N.en) do local d=reach(i,e)
    if d<=rg and e.hp>0 and not (e.k=='spirit' and not e.big and not seen(S) and not m.seen and not N.net.lit[e.c] and d>1) then
      local k=ty(e) local s=(U.good==k and 20 or U.bad==k and -10 or 0)-D[e.c][HQ]*2-e.hp/e.mx+(e.g==i and 3 or 0)
      if s>bs+EPS then bs=s b=e end
    end end
  if not b then return end
  o.cd=(cn and 1.6 or 1)*m.cd/(1+.12*pw(S,'haste'))/(not mel and lt and N.sg[2]>0 and 1.7 or 1)
  local k,boss=ty(b),C.enemy[b.k].boss
  local a=attack(S,o)*C.signal[S.sig].atk*(S.sig==3 and k=='spirit' and C.signal[3].sp or 1)
  if not N.net.lit[i] then a=a*.5 end
  if S.nodes.b3 and S.fork=='b3b' and N.net.mesh[i] then a=a*1.3 end
  if cn then a=a*(1+F.tw[i]) else
    if S.hungry and o.k~='hero' then a=a*.5 end if S.nodes.m1 then a=a*1.15 end
    if S.nodes.m2 and S.terr[i]=='forest' then a=a*1.3 end if o.ch then a=a*2 end
    a=a*(U.rg>1 and 1+.2*pw(S,'fire') or 1+.22*pw(S,'blade')) if N.buff>0 then a=a*2 end
    a=a*(1+F.aura[i])*F.ba[i] if lt then a=a*(1+C.morale*min(10,N.net.n)) if mel and N.sg[3]>0 then a=a*2 end end
    if N.amb>0 then a=a*N.ambm end
  end
  a=a*(m.vs[k] or 1)*((boss or b.big) and m.vs.boss or 1)
  local cr,cp=false,(m.crit or 0)+(card(S,'crit')>0 and .09*pw(S,'crit') or 0)
  if cp>0 and rnd(S)<cp then cr=true a=a*(S.evo.crit and 6 or 3) end
  insert(N.fx,{t='shot',a=i,c=b.c,nx=b.nx,p=b.p,k=o.k,g=U.good==k})
  strike(S,N,b,a*(U.good==k and 2 or U.bad==k and .5 or 1),o,cr)
  if m.slowHit then b.sl=boss and 1 or 2 end
  if m.stun and rnd(S)<m.stun*(boss and .4 or 1) then b.st=boss and .5 or 1.1 end
  local sr=m.nosp and 0 or max((o.k=='cannon' or U.splash) and 1 or 0,m.splash or 0)
  if sr>0 then for _,e in ipairs(N.en) do if e~=b and e.hp>0 and D[e.c][b.c]<=sr then strike(S,N,e,a*.6,o) end end end
  local q=(o.k=='hero' and heroT(S) or 0)+(m.multi or 0)
  for _,e in ipairs(N.en) do
    if q<1 then break end
    if e~=b and e.hp>0 and reach(i,e)<=rg then q=q-1 insert(N.fx,{t='shot',a=i,c=e.c,nx=e.nx,p=e.p,k=o.k,g=true}) strike(S,N,e,a*.8,o) end
  end
end
local function step(S,N)
  local dt=C.step N.t=N.t+dt
  if N.renet then N.renet=nil renet(S,N) end
  for k=1,5 do if N.sg[k]>0 then N.sg[k]=N.sg[k]-dt end end if N.amb>0 then N.amb=N.amb-dt end if N.dimcd>0 then N.dimcd=N.dimcd-dt end
  if N.dim then N.dim=N.dim+dt if N.dim>=C.dim.max then E.relight(S,N) end else N.fl=min(C.flame.max,N.fl+dt*E.flow(S,N)) end
  E.dimmed=N.dim and true or false
  if N.force>0 then N.force=N.force-dt if N.force<=0 then renet(S,N) end end
  if N.buff>0 then N.buff=N.buff-dt end if N.stun>0 then N.stun=N.stun-dt end
  local hi=heroAt(S) if hi and S.hero.sk.b>0 then local o=S.occ[hi] o.hp=min(hpOf(S,o),o.hp+dt*3*S.hero.sk.b) end
  local F=fields(S,N)
  for j=1,#cells do local u=S.occ[j] if u and F.heal[j]~=0 and isU(u.k) then u.hp=min(hpOf(S,u),u.hp+F.heal[j]*dt) end end
  local k=1 while k<=#N.sp do if N.sp[k].t<=N.t then spawn(S,N,remove(N.sp,k)) else k=k+1 end end
  local eng={} for _,e in ipairs(N.en) do if e.g>0 then if S.occ[e.g] then eng[e.g]=(eng[e.g] or 0)+1 else e.g=0 end end end
  if N.stun<=0 then for _,e in ipairs(N.en) do act(S,N,e,eng,F,dt) if N.over>0 then return end end end
  N.en=keep(N.en,function(e) return not e.gone end)
  local on=false for i=1,#cells do local o=S.occ[i] if o and (o.off or 0)>0 then o.off=o.off-dt if o.off<=0 then o.off=0 on=true end end end
  -- 지키는 이가 곁에 없는 봉수대는 요괴가 붙으면 꺼진다
  if N.t>=(N.gd or 0) then N.gd=N.t+.4
    for i=1,#cells do local o=S.occ[i] if o and o.k=='beacon' then
      local foe,own=false,false for _,e in ipairs(N.en) do if D[i][e.c]<=1 and not e.flee then foe=true break end end
      if foe then for _,j in ipairs(NB[i]) do local u=S.occ[j] if u and isU(u.k) then own=true break end end
        if not own then if not ((o.off or 0)>0) then insert(N.fx,{t='douse',a=i}) on=true end o.off=max(o.off or 0,1.6) end end
    end end end
  if on then renet(S,N) end
  local gr,bt,rg=C.eHpGrow^(S.day-1),card(S,'bolt'),card(S,'ring')
  if N.combo>0 and N.t-N.ct>2.2 then N.combo=0 end
  if bt>0 and N.t>=N.zap and #N.en>0 then
    N.zap=N.t+3
    for _=1,bt do
      local v=keep(N.en,function(e) return e.hp>0 end) if #v==0 then break end
      local e=pick(S,v) insert(N.fx,{t='bolt',a=e.c,nx=e.nx,p=e.p})
      local d=13*gr*syn(S,'bolt')*(S.evo.bolt and 2 or 1) strike(S,N,e,d)
      if S.evo.bolt then for _,f in ipairs(N.en) do if f~=e and f.hp>0 and D[f.c][e.c]<=1 then strike(S,N,f,d*.5) end end end
    end
  end
  if rg>0 and N.t>=N.burn then
    N.burn=N.t+1 local r0=S.evo.ring and 2 or 1
    for _,e in ipairs(N.en) do if e.hp>0 then for b in pairs(N.net.live) do if D[b][e.c]<=r0 then
      strike(S,N,e,1.8*rg*syn(S,'ring')*gr*(S.evo.ring and 2 or 1)) break end end end end
  end
  if not N.dim then for i=1,#cells do local o=i==HQ and N.hqo or S.occ[i] if o then shoot(S,N,i,o,F,dt) end end end
  N.en=keep(N.en,function(e) return e.hp>0 end)
  if N.t>=C.nightSec or #N.sp==0 and #N.en==0 then N.over=1 end
end
-- 봉화 신호: 불길을 써서 이어진 불빛 안의 부대에게 명령한다
function E.flow(S,N) return C.flame.base+C.flame.per*min(8,N.net.n)+(S.flx or 0) end
function E.canSign(S,N,k) local g=C.signs[k] return N.over==0 and not N.dim and N.net.n>=g.need and N.fl>=g.cost end
function E.sign(S,N,k)
  if not E.canSign(S,N,k) then return false end local g=C.signs[k] N.fl=N.fl-g.cost N.used=(N.used or 0)+1
  local function on(q) N.sg[q]=max(N.sg[q],g.sec) end on(k) if k==5 then on(1) on(2) on(3) end
  if k==1 or k==5 then for i=1,#cells do local o=S.occ[i] if o and isU(o.k) and N.net.lit[i] then local m=hpOf(S,o) o.hp=min(m,o.hp+m*.15) end end end
  if k==5 then local gr=C.eHpGrow^(S.day-1) for _,e in ipairs(N.en) do for b in pairs(N.net.live) do if D[b][e.c]<=2 then strike(S,N,e,42*gr*(e.k=='dark' and 2 or 1)) break end end end N.en=keep(N.en,function(e) return e.hp>0 end) end
  insert(N.fx,{t='sig',a=HQ,k=k}) return true
end
-- 불 끄기: 요괴는 부대를 보지 못하고 지나친다. 다시 켜면 숨었던 만큼 세게 친다
function E.dim(S,N) if N.dim or N.dimcd>0 or N.over>0 then return false end N.dim=0 N.v=N.v+1 insert(N.fx,{t='dim',a=HQ}) return true end
function E.relight(S,N)
  if not N.dim then return false end local t=N.dim N.dim=nil N.dimcd=C.dim.cd E.dimmed=false N.v=N.v+1 if t<C.dim.min then return true end
  N.amb=4 N.ambm=1.2+.28*t for _,e in ipairs(N.en) do if N.net.lit[e.c] then e.st=max(e.st,C.enemy[e.k].boss and .5 or .6+.2*t) e.nx,e.p=0,0 end end
  insert(N.fx,{t='amb',a=HQ}) return true
end
-- 플레이어가 던지는 불덩이
local function toss(S,N,c)
  if N.over>0 or N.t<N.tr then return false end
  N.tr=N.t+C.toss.cd insert(N.fx,{t='toss',a=c})
  for _,e in ipairs(N.en) do local d=min(D[e.c][c],e.nx>0 and D[e.nx][c] or 9)
    if d<=C.toss.r then if e.k=='bulg' then e.melt=N.t+6 end strike(S,N,e,C.toss.dmg*C.eHpGrow^(S.day-1)*(d>0 and .7 or 1)) end end
  N.en=keep(N.en,function(e) return e.hp>0 end) return true
end
local function ultCost(S) return C.ult-S.hero.sk.e end
local ULT={
  hangyeol=function(S,N,pow,gr)
    N.lost=keep(N.lost,function(l) if l.k~='beacon' or S.occ[l.i] then return true end
      S.occ[l.i]={k='beacon',xp=0,lv=l.lv,br=l.br,cd=0} S.occ[l.i].hp=hpOf(S,S.occ[l.i])/2 return false end)
    for i=1,#cells do if S.occ[i] then S.occ[i].off=0 end end
    N.force=10*pow renet(S,N)
    for _,e in ipairs(N.en) do for b in pairs(N.net.live) do if D[b][e.c]<=2 then strike(S,N,e,70*gr*pow) break end end end end,
  yunseo=function(S,N,pow) N.buff=12*pow end,
  haeun=function(S,N,pow,gr) N.stun=5*pow for _,e in ipairs(N.en) do strike(S,N,e,(ty(e)=='spirit' and 75 or 35)*gr*pow) end end,
  seorin=function(S,N,pow,gr)
    local b,c=-1,HQ
    for _,e in ipairs(N.en) do local n=0 for _,f in ipairs(N.en) do if D[f.c][e.c]<=1 then n=n+1 end end if n>b then b=n c=e.c end end
    for _,e in ipairs(N.en) do local d=D[e.c][c] if d<=3 then strike(S,N,e,(d<=1 and 130 or 80)*gr*pow) end end return c end}
local function ult(S,N)
  if N.ult<1 or S.sp<ultCost(S) or not heroAt(S) then return false end
  S.sp=S.sp-ultCost(S) N.ult=N.ult-1
  local c=ULT[S.hero.id](S,N,1+.2*S.hero.sk.e,C.eHpGrow^(S.day-1)) or HQ
  N.en=keep(N.en,function(e) return e.hp>0 end) insert(N.fx,{t='ult',a=c}) return true
end
-- 새벽 정산
local function endNight(S,N)
  if N.over==2 then local w=N.killer S.fin='lose' insert(S.log,S.day..'번째 밤, '..SIDE[w.s+1]..'에서 온 '..C.enemy[w.k].n..'에게 본진이 무너졌다.') return {} end
  for i=1,#cells do local o=S.occ[i] if o then o.off=0 if C.unit[o.k] then o.xp=(o.xp or 0)+(S.nodes.m3 and 4 or 2) end o.ch=false end end
  local lvUp,fell=gain(S,8+N.kills),not heroAt(S) if fell then putHero(S,.5) end
  for i=1,#cells do local o=S.occ[i] if o and not (fell and o.k=='hero') then o.hp=hpOf(S,o) end end
  S.hq=min(hqMax(S),S.hq+40*(S.hero.id=='haeun' and 2 or 1)*C.hqMul[S.hqLv])
  local h,up,NL,ex=harvest(S,C.signal[S.sig].har),upkeep(S),net(S),mods('hq',S.hqBr).xp or 0
  for i=1,#cells do local o=S.occ[i] if o then
    if (o.br or '')~='' and NL.lit[i] then local m=M(S,o) S.coin=S.coin+(m.coin or 0) h.sp=h.sp+(m.spd or 0) end
    if C.unit[o.k] then o.xp=o.xp+ex end end end
  S.wood=S.wood+h.wood S.food=S.food+h.food-up S.sp=S.sp+h.sp S.hungry=S.food<0 if S.food<0 then S.food=0 end
  S.pend=S.pend+N.pend see(S) E.dimmed=false
  for i=1,#cells do local o=S.occ[i] if o and C.unit[o.k] and (o.kl or 0)>((S.ace or {}).kl or 0) then S.ace={nm=o.nm,k=o.k,br=o.br or '',kl=o.kl} end end
  h.back={} for _,q in ipairs(S.back or {}) do local g=S.ghosts[q] local i=E.putFree(S,g.k,g.xp,g.pr,g) if i then insert(h.back,g.nm) end end S.back=nil
  if S.day>=C.days then S.fin='win' else S.day=S.day+1 dawnCmd(S) end
  h.lvUp,h.fell,h.up,h.kills,h.lost,h.stole=lvUp,fell,up,N.kills,#N.lost,N.stole return h
end
local function nights(S) return S.fin=='win' and C.days or S.day-1 end
local function reward(S)
  return ceil((S.kills*.4+nights(S)*10+round(S.maxLit*.4))*(S.fin=='win' and C.winMul or 1)*DIFF[S.diff].soul*CH[S.ch].soul+S.chest*10)
end

------------------------------------------------------------ 도깨비 놀이판(5x5, 칸 번호 1~25)
local function perDay(S) return C.spin.perDay+(S.nodes.s4 and 1 or 0) end
local function spinCost(S) return S.spins>0 and C.spin.cost+C.spin.up*(S.spins-1) or 0 end
local function sym(S)
  local L=card(S,'luck') local v=rnd(S)*(12.9+.08*L)
  v=v-(.5+.08*L) if v<0 then return 'wild' end v=v-.4 if v<0 then return 'bag' end
  return REEL[min(5,floor(v/2))+1]
end
local N5={} for a=1,25 do local x,o=(a-1)%5,{} if x>0 then insert(o,a-1) end if x<4 then insert(o,a+1) end if a>5 then insert(o,a-5) end if a<21 then insert(o,a+5) end N5[a]=o end
local function clusters(g)
  local out={}
  for _,k in ipairs(REEL) do if k~='wild' then local done={}
    for i=1,25 do if g[i]==k and not done[i] then
      local q,c={i},{} done[i]=true
      while #q>0 do local a=remove(q) c[#c+1]=a for _,b in ipairs(N5[a]) do if not done[b] and (g[b]==k or g[b]=='wild') then done[b]=true q[#q+1]=b end end end
      if #c>=C.spin.min then out[#out+1]={k=k,c=c} end
    end end end end
  return out
end
local function drop(S,g,cl)
  local h={} for i=1,25 do h[i]=g[i] end for _,i in ipairs(cl) do h[i]=false end
  for x=1,5 do local col={}
    for y=4,0,-1 do if h[y*5+x] then col[#col+1]=h[y*5+x] end end
    for y=4,0,-1 do h[y*5+x]=col[5-y] or S and sym(S) or false end end
  return h
end
local function mulOf(c) return ({1,2,3,5,8})[min(5,c)] end
local function cascade(S)
  local L,st=S.sl,{}
  for _=1,30 do
    local cs=clusters(L.g) if #cs==0 then break end
    L.ch=L.ch+1 local m,inn,cl,bags=mulOf(L.ch)*L.x,{},{},0
    for _,c in ipairs(cs) do L.p[c.k]=(L.p[c.k] or 0)+#c.c*m for _,i in ipairs(c.c) do if not inn[i] then inn[i]=true cl[#cl+1]=i end end end
    for a=1,#cl do for _,j in ipairs(N5[cl[a]]) do if L.g[j]=='bag' and not inn[j] then inn[j]=true cl[#cl+1]=j bags=bags+1 end end end
    S.bag=S.bag+bags L.g=drop(S,L.g,cl) st[#st+1]={cl=cl,g=L.g,ch=L.ch,m=m,bags=bags,p=copy(L.p)}
  end
  while S.bag>=C.spin.fest do S.bag=S.bag-C.spin.fest S.fest=S.fest+3 end return st
end
local function putUnit(S,k,xp,pr)
  local N,sd,b,bs=net(S),S.plans[S.day].sides,nil,-1e9
  for i,c in ipairs(cells) do if can(S,'wall',i,N) then
    local v=-1e9 for _,q in ipairs(sd) do v=max(v,along(c,q,k=='archer' and 1.8 or 2.8,.3)) end
    for _,j in ipairs(NB[i]) do if S.occ[j] and isU(S.occ[j].k) then v=v-.25 end end
    if v>bs+EPS then bs=v b=i end end end
  if b then S.occ[b]={k=k,xp=max(xp,S.nodes.m4 and 3 or 0),pr=pr,br=rbr(S,pr),free=true,lv=1} christen(S,S.occ[b]) S.occ[b].hp=hpOf(S,S.occ[b]) return b end
  for j=1,#cells do local o=S.occ[j] if o and o.k==k then
    o.xp=(o.xp or 0)+xp+4 if pr>(o.pr or 0) then o.br=(o.br or '')..rbr(S,pr-(o.pr or 0)) o.pr=pr end o.hp=hpOf(S,o) return j end end
  S.food=S.food+15
end
function E.putFree(S,k,xp,pr,g)
  local i=putUnit(S,k,xp,pr or 0) local o=i and S.occ[i] if not o then return end
  if g and o.xp==max(g.xp,S.nodes.m4 and 3 or 0) then o.nm,o.sz=g.nm,g.sz if #g.br==(o.pr or 0) then o.br=g.br end o.hp=hpOf(S,o) end christen(S,o) return i
end
function E.xpAll(S,n) for i=1,#cells do local o=S.occ[i] if o and C.unit[o.k] then o.xp=(o.xp or 0)+n o.hp=hpOf(S,o) end end end
-- 오늘 일어날 사건을 정한다. 미뤄 둔 일이 먼저다
function E.eventOf(S,list)
  if S.evd==S.day then return end
  for q,l in ipairs(S.later or {}) do if l.day<=S.day then remove(S.later,q) S.evd=S.day return l.id end end
  S.evd=S.day if S.day<2 or S.day>7 or rnd(S)>.75 then return end
  S.evs=S.evs or {} local c=keep(list,function(e) return not e.later and not S.evs[e.id] end) if #c==0 then return end
  local e=pick(S,c) S.evs[e.id]=true return e.id
end
local UN={archer='궁수',spear='창병',monk='승병'}
local RN={wood={'목재',1.3},food={'군량',1.1},sp={'신력',.28}}
local function finishSpin(S)
  local L,out=S.sl,{} if not L then return out end S.sl=nil
  for _,k in ipairs(REEL) do local p=L.p[k] or 0 if p>0 then
    if UN[k] and p<8 then S.food=S.food+p out[#out+1]={ic=k,r=1,p=p,n='군량 '..p,t='8점부터 병사가 온다'}
    elseif UN[k] then
      local t=p>=100 and 4 or p>=44 and 3 or p>=20 and 2 or 1
      local i=putUnit(S,k,({0,3,7,18})[t],({0,0,1,2})[t]) local ub=i and S.occ[i].br or '' local up=t>2 and ub~=''
      out[#out+1]={ic=up and k..'@'..ub or k,r=t,p=p,at=i,n=up and TREE[k][ub].n or UN[k],t=({'1단','2단','3단, 승급','5단, 최고 승급'})[t]}
    else local v=round(p*RN[k][2]) S[k]=S[k]+v out[#out+1]={ic=k,r=p>=32 and 3 or p>=16 and 2 or 1,p=p,n=RN[k][1]..' '..v,t=''} end
  end end
  if #out==0 then S.coin=S.coin+2 out[1]={ic='coin',r=1,p=0,n='엽전 2냥',t='도깨비의 위로'} end return out
end
local function spin(S)
  if S.sl then finishSpin(S) end
  local c,fr=spinCost(S),S.fest>0
  if fr then S.fest=S.fest-1 else if S.coin<c then return end S.coin=S.coin-c S.spins=S.spins+1 end
  S.sl={g={},ch=0,p={},x=fr and 2 or 1,ham=1+(card(S,'luck')>=3 and 1 or 0),fr=fr}
  for i=1,25 do S.sl.g[i]=sym(S) end local g=S.sl.g return {g=g,st=cascade(S)}
end
local function smash(S,i)
  local L=S.sl if not L or L.ham<1 then return end L.ham=L.ham-1
  local x,y,b,cl=(i-1)%5,floor((i-1)/5),L.g[i]=='wild',{}
  for j=1,25 do if j==i or b and abs((j-1)%5-x)<=1 and abs(floor((j-1)/5)-y)<=1 then cl[#cl+1]=j end end
  if L.g[i]=='bag' then S.bag=S.bag+1 end
  L.g=drop(S,L.g,cl) return {cl=cl,g=L.g,bomb=b,st=cascade(S)}
end
local function hint(g) local b,bs=nil,0 for i=1,25 do local c=0 for _,q in ipairs(clusters(drop(nil,g,{i}))) do c=c+#q.c end if c>bs then bs=c b=i end end return b end

------------------------------------------------------------ 보물궤
local function openChest(S)
  if S.chest<1 then return end S.chest=S.chest-1
  local L,v=card(S,'luck'),rnd(S) local p5,p3=C.chest[3]*(1+.15*L),C.chest[2]*(1+.1*L)
  local out={}
  for _=1,v<p5 and 5 or v<p5+p3 and 3 or 1 do
    local ev=evoReady(S)[1]
    if ev then S.evo[ev]=true out[#out+1]={ic=ev,r=4,n=EVO[ev].n,t=EVO[ev].t}
    else
      local x,un,av=rnd(S),where(function(i) local o=S.occ[i] return o and C.unit[o.k] and (o.pr or 0)==0 end),avail(S)
      if x<.5 and #av>0 then local id=pick(S,av) local g=rnd(S)<.2 and 2 or 1 addCard(S,id,g) out[#out+1]={ic=id,r=g+1,n=CARDS[id].n..(g>1 and ' +2' or ''),t=CARDS[id].t}
      elseif x<.65 and #un>0 then local o=S.occ[pick(S,un)] o.pr=1 o.br=rbr(S,1) o.xp=max(o.xp or 0,7) o.hp=hpOf(S,o) out[#out+1]={ic=o.k..'@'..o.br,r=3,n=TREE[o.k][o.br].n,t='병사 하나가 바로 승급'}
      elseif x<.82 then local c=6+floor(rnd(S)*8) S.coin=S.coin+c out[#out+1]={ic='coin',r=1,n='엽전 '..c..'냥',t='도깨비 놀이판에 쓴다'}
      elseif x<.92 then S.wood=S.wood+25 S.food=S.food+15 out[#out+1]={ic='wood',r=1,n='보급품',t='목재 25, 군량 15'}
      else S.sp=S.sp+5 out[#out+1]={ic='sp',r=2,n='신력 5',t='비기와 승급에 쓴다'} end
    end
  end
  return out
end

------------------------------------------------------------ 합치기: i번 병사를 j번 병사에게 합친다. j가 남는다
local function canAbsorb(S,i,j) local o,u=S.occ[i],S.occ[j] return i~=j and o and u and C.unit[o.k] and u.k==o.k or false end
local function merged(o,u)
  local v=copy(u) v.sz=min(#C.grow.cost,(o.sz or 0)+(u.sz or 0)+1) v.xp=(u.xp or 0)+(o.xp or 0)+4
  if (o.pr or 0)>(u.pr or 0) then v.pr,v.br=o.pr,o.br end v.ch=u.ch or o.ch return v
end
local function absorb(S,i,j) if not canAbsorb(S,i,j) then return end local u=merged(S.occ[i],S.occ[j]) S.occ[j]=u S.occ[i]=false u.hp=hpOf(S,u) return j end

------------------------------------------------------------ 남은 명령을 알아서 쓴다
local BEST={spirit='monk',fly='archer',fast='spear'}
local function autoOne(S,st)
  local p,N,sd,inc,up,un=S.plans[S.day],net(S),S.plans[S.day].sides,harvest(S),upkeep(S),units(S)
  local want=round((st.u or 1.35)*S.day+.6)
  local function pl(k,f)
    if not afford(S,k) then return false end
    local b,bs=nil,-1e9 for i=1,#cells do if can(S,k,i,N) then local v=f(i) if v>bs+EPS then bs=v b=i end end end
    return b and build(S,k,b)
  end
  local function crop(k) return pl(k,function(i) return yieldAt(S,k,i,N) end) end
  local function back(i) local v=along(cells[i],sd[(un+S.day)%#sd+1],1.8,.25)+(S.terr[i]=='mount' and .3 or 0) for _,j in ipairs(NB[i]) do local u=S.occ[j] if u and (u.k=='wall' or isU(u.k) and UO(S,u).melee) then v=v+.8 break end end return v end
  local function front(i) return along(cells[i],sd[(un+S.day)%#sd+1],2.6,.25)+(S.terr[i]=='forest' and .4 or 0) end
  if count(S,'lumber')<1 and crop'lumber' then return true end
  if count(S,'farm')<1 and crop'farm' then return true end
  if un<want and inc.food-up>-6 then
    local k=BEST[p.main]
    if count(S,k)>=ceil(want/2) then k=sort({'archer','spear','monk'},function(a,b) return count(S,a)<count(S,b) end)[1] end
    if count(S,'archer')>count(S,'spear')+count(S,'monk') and k=='archer' then k='spear' end
    if pl(k,k=='archer' and back or front) then return true end
  end
  if inc.food-up<4 and crop'farm' then return true end
  if count(S,'beacon')<min(st.b or 6,S.day*2) and pl('beacon',function(i)
    local n=0 for j=1,#cells do if D[i][j]<=C.light and not N.lit[j] then n=n+1 end end
    return n-.6*D[i][HQ]-(has(CH[S.ch].pool,side(i)) and .7 or 0) end) then return true end
  if count(S,'lumber')<3 and crop'lumber' then return true end
  if st.c and pl('cannon',front) then return true end
  if count(S,'shrine')<1 and S.day>2 and pl('shrine',function(i) return -D[i][HQ] end) then return true end
  if S.day>=2 then
    for _,f in ipairs{
      function(o) return S.day<7 and o and (o.k=='lumber' or o.k=='farm') and (o.lv or 1)<3 end,
      function(_,i) return i==HQ and S.day>3 end,
      function(o) return S.day>3 and o and o.k=='cannon' end,
      function(o) return S.day>4 and o and o.k=='beacon' and o.lv<3 end} do
      for i=1,#cells do if f(S.occ[i],i) and canUp(S,i) then if upgrade(S,i) then return true end break end end
    end
  end
  return pl('cannon',front) or pl(BEST[p.main],BEST[p.main]=='archer' and back or front) or train(S)
end
local function auto(S,st)
  st=st or {} local p,done,ha=S.plans[S.day],0,heroAt(S)
  if S.hero.free and ha then
    local md=UO(S,S.occ[ha]).melee and 2.7 or 1.8
    local function sc(i) local v=-1e9 for _,q in ipairs(p.sides) do v=max(v,along(cells[i],q,md,.3)) end return v end
    local b,bs=nil,sc(ha)+.5 for i=1,#cells do if canMove(S,ha,i) and sc(i)>bs+EPS then bs=sc(i) b=i end end
    if b and move(S,ha,b) then done=done+1 end
  end
  for _=1,30 do if S.cmd<1 or not autoOne(S,st) then break end done=done+1 end return done
end
------------------------------------------------------------ 병력
-- 부대의 사람 수. 단, 승급, 증원으로 늘어난다
local function men(S,o)
  if o.k=='hero' then return 5+S.hero.lv*3 end
  return 10+2*(ulv(o)-1)+({0,14,36})[(o.pr or 0)+1]+C.grow.men*(o.sz or 0)
end
local function menNow(S,o) return max(1,ceil(men(S,o)*min(1,o.hp/hpOf(S,o)))) end
local function army(S) local n=0 for i=1,#cells do local o=S.occ[i] if o and isU(o.k) then n=n+menNow(S,o) end end return n end
-- 요괴 한 떼의 머릿수. 날이 갈수록 불어난다(보이는 수일 뿐 세기는 따로 정해져 있다)
local function horde(S,e) return round((C.enemy[e.k].boss and 10 or e.big and 3 or 1)*10*1.12^(S.day-1)) end
local function growCost(o) return C.grow.cost[(o.sz or 0)+1] end
local function grow(S,i)
  local o=S.occ[i] local c=o and C.unit[o.k] and growCost(o) if not c or S.food<c then return false end
  S.food=S.food-c o.sz=(o.sz or 0)+1 o.hp=hpOf(S,o) return true
end
-- 군량이 넉넉하면 적게 자란 부대부터 늘린다
local function autoGrow(S)
  local n=0
  for _=1,30 do
    local b for i=1,#cells do local o=S.occ[i] if o and C.unit[o.k] and growCost(o) and (not b or (o.sz or 0)<(S.occ[b].sz or 0) or (o.sz or 0)==(S.occ[b].sz or 0) and (o.pr or 0)>(S.occ[b].pr or 0)) then b=i end end
    local net=b and harvest(S).food-upkeep(S) if not b or S.food-growCost(S.occ[b])<max(12,-net*2+10) or net<-14 or not grow(S,b) then break end n=n+1
  end
  return n
end
local function advise(S)
  local m=S.plans[S.day].main if S.day==1 then return 1 end
  if (m=='spirit' or S.day==8) and S.wood>=C.signal[3].w then return 3 end
  return S.wood>=C.signal[2].w and 2 or 1
end
local function rootCost(n) return round(40*1.17^n) end
local function nodeCost(n) return round(C.nodeCost*C.nodeGrow^(n.d-1)) end

for k,v in pairs{newRun=newRun,net=net,maxCmd=maxCmd,cost=cost,can=can,afford=afford,build=build,yieldAt=yieldAt,harvest=harvest,upkeep=upkeep,raze=raze,move=move,canMove=canMove,explore=explore,trade=trade,toil=toil,charm=charm,waves=waves,startNight=startNight,step=step,ult=ult,ultCost=ultCost,endNight=endNight} do E[k]=v end
for k,v in pairs{nights=nights,reward=reward,nodeCost=nodeCost,rootCost=rootCost,perDay=perDay,mods=mods,M=M,at=at,branches=branches,heroPend=heroPend,job=job,gun=gun,isU=isU,count=count,units=units,hpOf=hpOf,mastery=mastery,need=need,giveHero=giveHero,heroAt=heroAt,train=train,learn=learn,unlearn=unlearn,ulv=ulv,UO=UO,range=range,attack=attack,upCost=upCost,upgrade=upgrade,promote=promote} do E[k]=v end
for k,v in pairs{LUCK=LUCK,lvNeed=lvNeed,offer=offer,addCard=addCard,evoReady=evoReady,spinCost=spinCost,spin=spin,smash=smash,hint=hint,finishSpin=finishSpin,mulOf=mulOf,tier=tier,heroT=heroT,hqMax=hqMax,lightOf=lightOf,canUp=canUp,canPro=canPro,openChest=openChest,syn=syn,seen=seen,toss=toss,hire=hire,hireCost=hireCost,absorb=absorb,canAbsorb=canAbsorb,merged=merged,auto=auto,advise=advise,men=men,menNow=menNow,army=army,horde=horde,growCost=growCost,grow=grow,autoGrow=autoGrow} do E[k]=v end
return E
