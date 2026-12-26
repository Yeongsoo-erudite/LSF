-- 전장 지도 그리기. 작은 도트 판에 그린 뒤 통째로 키운다
local G,E,A,X,data=require'game.state',require'game.engine',require'game.art',require'game.sound',require'game.data'
local C,CH,HEROES=data.C,data.CH,data.HEROES
local lg,floor,sin,cos,abs,max,min,pi=love.graphics,math.floor,math.sin,math.cos,math.abs,math.max,math.min,math.pi
local B={W=0,H=0,K=2}
local HX,HY=21,24
local ox,oy=0,0
local function round(x) return floor(x+.5) end
local function XY(i) local c=E.cells[i] return ox+HX*c.q,oy+HY*c.r+12*c.q end
B.XY=XY
local function rect(x,y,w,h,c,al) A.col(c,al) lg.rectangle('fill',floor(x),floor(y),w,h) end
local function dot(x,y,w,c,al) rect(round(x-w/2),round(y-w/2),w,w,c,al) end
local function ring(x,y,r,ry,c,n) A.col(c) n=n or 1 local m=max(10,round(r*3)) for i=0,m-1 do local a=i/m*6.283 lg.rectangle('fill',round(x+cos(a)*r),round(y+sin(a)*ry),n,n) end end
local fonts={}
local function txt(s,x,y,c,f)
  f=f or 10 local F=fonts[f] if not F then F=lg.newFont(f==10 and 'assets/Galmuri9.ttf' or 'assets/Galmuri11.ttf',f,'mono') F:setFilter('nearest','nearest') fonts[f]=F end
  lg.setFont(F) s=tostring(s) x,y=round(x-F:getWidth(s)/2),round(y-F:getHeight()/2)
  A.col(A.INK) for _,o in ipairs{{-1,0},{1,0},{0,-1},{0,1},{1,1},{-1,1}} do lg.print(s,x+o[1],y+o[2]) end A.col(c) lg.print(s,x,y)
  return F:getWidth(s)
end
local function bar(x,y,p,w,c) x,y=round(x-w/2),round(y) rect(x-1,y-1,w+2,4,A.INK) rect(x,y,w,2,'#6b5a78') rect(x,y,max(0,round(w*p)),2,c or (p>.5 and '#7be05f' or '#ffb52e')) end

------------------------------------------------------------ 크기와 바탕
function B.fit(x,y,w,h) -- 실제 화소 단위
  if B.x==x and B.y==y and B.w==w and B.h==h then return end
  B.x,B.y,B.w,B.h=x,y,w,h
  local k=min(w/246,h/282) if k>=1.5 then k=floor(k*4)/4 end B.K=k
  B.W,B.H=math.ceil(w/k),math.ceil(h/k) ox,oy=floor(B.W/2),floor(B.H/2)-3
  B.lo=lg.newCanvas(B.W,B.H,{dpiscale=1}) B.lo:setFilter('nearest','nearest') B.base=nil G.fx={}
end
local GR={plain={'#a9d977','#a2d270','#8fc25f'},forest={'#8fca6d','#88c467','#73ae57'},mount={'#c2c79a','#bbc092','#a3a97e'},field={'#e8d27c','#e1ca73','#c9ae5a'},sea={'#5cb8e6','#54b0e0','#3f97cc'},ruin={'#c9cfa8','#c2c8a0','#a9b088'}}
local ORDER={}
local function terrain(i)
  local S=G.S local t,j=S.terr[i],i-1 local h,x,y,c=j*37%11,0,0,GR[t] x,y=XY(i) A.cell(x,y,c[j%2+1])
  local function D(k,a,b) lg.setColor(1,1,1) A.at(k,x+a,y+b) end
  rect(x-7,y+11,14,1,c[3]) for q=0,4 do rect(x+(h+q*7)*13%18-9,y+(h+q*5)*11%16-8,2,1,c[3]) end
  local o=S.occ[i] or i==E.HQ
  if t=='sea' then for _,p in ipairs{{-7,-6},{2,-1},{-5,5}} do rect(x+p[1]+h%3,y+p[2],5,1,'#b8ecff') rect(x+p[1]+1+h%3,y+p[2]-1,2,1,'#e6faff') end return end
  if t=='forest' then D('d_tree',-13,-13) if o then D('d_tree',1,-14) else D('d_tree',-2,-8) end end
  if t=='mount' then D('d_rock',-11,o and -11 or -7) end
  if o then return end
  if t=='field' then for _,p in ipairs{{-9,-8},{2,-9},{-4,0}} do D('d_wheat',p[1],p[2]) end elseif t=='ruin' then D('d_tomb',-8,-12)
  elseif t=='plain' then if h%3==0 then D('d_flower',-5,-1) end if h%4==1 then D('d_flower2',5,4) end end
end
function B.bake() B.base=nil end
local function bake()
  if #ORDER==0 then for i=1,#E.cells do ORDER[i]=i end end
  E.sort(ORDER,function(a,b) local _,p=XY(a) local _,q=XY(b) return p<q end)
  B.base=B.base0 if not B.base or B.base:getWidth()~=B.W or B.base:getHeight()~=B.H then B.base=lg.newCanvas(B.W,B.H,{dpiscale=1}) B.base0=B.base end
  lg.push('all') lg.reset() lg.setCanvas(B.base) lg.clear(0,0,0,0)
  for i=1,#E.cells do local x,y=XY(i) local s=G.S.terr[i]=='sea' A.cell(x,y+10,A.INK) A.cell(x,y+8,s and '#3a7fb0' or '#b5794a') A.cell(x,y+3,s and '#4a9fd0' or '#8fbf5a') end
  for _,i in ipairs(ORDER) do terrain(i) end lg.pop()
end

------------------------------------------------------------ 효과
local function fx(t) t.l=1 G.fx[#G.fx+1]=t end
function B.up(i,big,v) local x,y=XY(i) fx{t='up',x=x,y=y,v=v or big and .012 or .028,big=big} end
local SND={shot='shot',hit='hit',die='die',bolt='zap'}
function B.drain()
  local N=G.N
  for _,f in ipairs(N.fx) do
    if f.hq then G.shake=max(G.shake,6) X.play'drum' elseif SND[f.t] then X.play(SND[f.t],f.m) end
    local x,y=XY(f.a) local u,w=x,y
    if f.nx then u,w=XY(f.c and f.t=='shot' and f.c or f.a) if f.nx>0 then local q,z=XY(f.nx) u,w=u+(q-u)*f.p,w+(z-w)*f.p end end
    if f.t=='die' then
      fx{t='orb',x=u,y=w,v=.028} for q=0,min(6,f.c)-1 do fx{t='coin',x=u+q*5,y=w,v=.022} end fx{t='die',x=u,y=w,v=.03}
    elseif f.t=='toss' then local a,b=XY(E.HQ) fx{t='toss',sx=a,sy=b-16,x=x,y=y,v=.03}
    elseif f.t=='shot' then fx{t='shot',k=f.k,g=f.g,x=x,y=y,u=u,w=w,v=.09}
    elseif f.t=='bolt' then fx{t='bolt',x=u,y=w,v=.08}
    elseif f.t=='dmg' then fx{t='dmg',n=f.n,cr=f.cr,x=u+(math.random()-.5)*9,y=w,v=.03}
    else fx{t=f.t,x=x,y=y,v=f.t=='hit' and .1 or .025} end
  end
  N.fx={} while #G.fx>220 do table.remove(G.fx,1) end
end
local GUNS={cannon=true,beacon=true,hq=true}
local FX={
  shot=function(q,p)
    local x,y=q.x+(q.u-q.x)*p,q.y+(q.w-q.y)*p-sin(p*3.14)*5
    if q.k=='archer' then local a=math.atan2(q.w-q.y,q.u-q.x) for j=0,5 do dot(x-cos(a)*j,y-sin(a)*j,j>0 and 1 or 2,j<2 and '#ffffff' or q.g and '#ffd23f' or '#e6d6b8') end
    elseif GUNS[q.k] or q.k=='hero' and HEROES[G.S.hero.id].rg>1 then dot(x,y,5,A.INK) dot(x,y,3,'#ffb52e') if p>.75 then ring(q.u,q.w,22*(p-.6),16*(p-.6),'#ff8a2b',2) end
    else for j=0,6 do local a=-2.2+j*.3+p*1.5 dot(q.u+cos(a)*9,q.w+sin(a)*8,j>2 and j<5 and 3 or 2,q.k=='hero' and '#ffd23f' or '#ffffff') end end end,
  die=function(q,p) for j=0,5 do local a=j*1.05 dot(q.x+cos(a)*14*p,q.y+sin(a)*10*p,max(1,round(4*q.l)),j%2==1 and '#ffffff' or '#d8c9f0') end end,
  bolt=function(q,p) for j=0,10 do local y=q.y*j/10 local x=q.x+(j<10 and (j*37+round(q.x))%9-4 or 0) dot(x,y,4,'#fff6b8') dot(x+2,y+q.y/20,3,'#ffe169') end ring(q.x,q.y,12*p,7*p,'#ffffff',2) end,
  coin=function(q,p) local e=p*p lg.setColor(1,1,1) A.put('coin',q.x+(B.W*.45-q.x)*e,q.y+4-sin(p*3)*14-(q.y+20)*e,.5) end,
  orb=function(q,p) local e=p*p*p dot(q.x+(B.W/2-q.x)*e+sin(p*6+q.x)*8*(1-p),q.y+(6-q.y)*e,4,'#7ff0dc') end,
  dmg=function(q,p) if q.cr or q.n>30 or not G.N or #G.N.en<9 then txt(q.n,q.x,q.y-10-p*10,q.cr and '#ff8a5c' or q.n>30 and '#ffe169' or '#ffffff',q.cr and 12 or 10) end end,
  hit=function(q) dot(q.x,q.y,round(9*q.l)+1,'#ff5a4d') end,
  toss=function(q,p)
    local e=min(1,p*2.2)
    if p<.45 then local x,y=q.sx+(q.x-q.sx)*e,q.sy+(q.y-q.sy)*e-sin(e*3.14)*30 dot(x,y,7,'#ff8a2b') dot(x,y,4,'#fff3a6')
    else local z=(p-.45)*1.8 for j=0,13 do local a=j*.449 dot(q.x+cos(a)*24*z,q.y+sin(a)*17*z,round(6*(1-z))+1,j%2==1 and '#ff8a2b' or '#ffd23f') end end end,
  up=function(q,p)
    local b,h=q.big,q.big and 90 or 42 local w=round((b and 26 or 14)*sin(q.l*3.1)) rect(round(q.x-w/2),round(q.y+8-h),max(0,w),h,'#fff0a0',.55*q.l)
    ring(q.x,q.y+7,(b and 40 or 18)*p,(b and 18 or 8)*p,'#ffd23f',2)
    if q.l>.2 then lg.setColor(1,1,1) for j=0,b and 11 or 4 do local a,d=j*2.4,(b and 34 or 16)*(.3+p) A.at('m_star',q.x+cos(a)*d-4,q.y+sin(a)*d*.6-p*26-4) end end end}
local function blast(q,p) local u=q.t=='ult' ring(q.x,q.y,(u and 120 or 20)*p,(u and 100 or 14)*p,u and '#ffb52e' or '#4a3a7a',u and 4 or 2) end

------------------------------------------------------------ 한 장면
local function epos(e)
  local a,b=XY(e.c) local j,k=(e.id*53%17/17-.5)*10,(e.id*29%13/13-.5)*7
  if e.nx>0 then local c,d=XY(e.nx) a,b=a+(c-a)*e.p,b+(d-b)*e.p end return a+j,b+k
end
local function drawEnemy(e,x,y,t,f,nt)
  local S,T=G.S,C.enemy[e.k] local al=e.k=='spirit' and not e.big and not E.seen(S) and not nt.lit[e.c] and .35 or 1
  if e.st>0 then txt('!',x+8,y-16,'#ffe169',12) end
  local hop,m,fl=round(abs(sin(t*7+e.id))*2),e.big and not T.boss and 1.7 or e.gold and 1.25 or 1,T.fl and 7 or 0
  rect(round(x-6*m),round(y+6),round(12*m),3,'#000000',.27*al)
  if e.gold then A.light(x,y-4,15,'#ffd23c',.8) end
  lg.setColor(1,1,1,al) A.put(e.k..((f+e.id)%2==1 and '/1' or ''),x,y+8-hop-fl,m)
  lg.setColor(1,1,1) if e.gold and f==1 then A.at('m_star',x+6,y-20) end if e.loot then A.put(e.loot[1],x,y-10,.8) end
  if e.hp<e.mx then bar(x,y+(T.boss and 12 or 10),e.hp/e.mx,T.boss and 30 or e.big and 22 or 12,'#ff5a4d') end
end
local function drawPiece(o,i,x,y,t,f,nt)
  local S,N=G.S,G.N local u,off=E.isU(o.k),not nt.live[i] or (o.off or 0)>0
  local T=o.k=='hero' and E.heroT(S) or u and (o.pr or 0) or E.tier(o.lv) local al=nt.lit[i] and 1 or .55
  if u then rect(x-8,y+7,16,3,'#000000',.2) end
  if o.k=='hero' then ring(x,y+8,10,4,f==1 and '#ffd23f' or '#fff3a6') end
  if T>1 then lg.setBlendMode('add') A.light(x,y,20,'#ffdc78',.35) lg.setBlendMode('alpha') end
  local id=o.k=='hero' and A.faceId(S.hero.id,T,S.hero.br) or o.k..((o.br or '')~='' and '@'..o.br or '')..(o.k=='beacon' and off and '!off' or '')
  local hop=u and (N and (o.cd or 0)>.75 and 2 or floor(t*2+i*.37)%2) or 0
  lg.setColor(1,1,1,al) A.put(id..(f==1 and '/1' or ''),x,y+9-hop) lg.setColor(1,1,1)
  local lv=o.k=='hero' and 0 or u and E.ulv(o)-1 or (o.lv or 1)-1
  for q=0,lv-1 do A.at(T>0 and 'm_dot1' or 'm_dot0',x-lv*2+q*4,y+9) end
  if (o.pr or 0)>1 then A.at('m_star',x-14,y-14) end
  if G.phase=='day' and (E.canUp(S,i) or E.canPro(S,i) or o.k=='hero' and E.heroPend(S)) then A.at('m_up',x+4,y-15) end
  if o.ch then A.at('m_star',x+6,y-16) end if N and N.buff>0 and u then ring(x,y+8,9,3,'#ff5a4d',2) end
  local mx=E.hpOf(S,o) if o.hp<mx-.5 then bar(x,y+12,o.hp/mx,16) end
end
-- 놓을 수 있는 칸, 합칠 수 있는 병사, 고른 칸의 사거리
local function marks(f,nt)
  local S,merge=G.S,G.moving and G.merging if G.phase~='day' then return end
  local k=G.tool
  if merge then
    for i=1,#E.cells do local x,y=XY(i) if E.canAbsorb(S,G.moving,i) then A.cell(x,y,'#ffe169',.6+f*.2) A.edge(x,y,'#38b56b') elseif i~=G.moving then A.cell(x,y,'#2b2560',.5) end end
  elseif k or G.moving then
    for i=1,#E.cells do
      local ok if G.moving then ok=E.canMove(S,G.moving,i) else ok=E.can(S,k,i,nt) end
      if ok then local x,y=XY(i) A.cell(x,y,'#fffbe0',.45+f*.1) A.edge(x,y,'#ff7a4d')
        if not G.moving then
          if C.build[k] and C.build[k].out then txt('+'..E.round(E.yieldAt(S,k,i,nt)),x,y,'#ffffff')
          elseif k=='beacon' then local n=0 for j=1,#E.cells do if E.D[i][j]<=C.light and not nt.lit[j] then n=n+1 end end txt('+'..n,x,y,'#ffe169') end end end end
  end
  if G.sel and not merge then
    local o,x,y=S.occ[G.sel],XY(G.sel)
    if o and (E.isU(o.k) or o.k=='cannon' or E.gun(S,o)>0) then local r=E.range(S,o,G.sel) for i=1,#E.cells do if E.D[G.sel][i]<=r and i~=G.sel then local a,b=XY(i) A.cell(a,b,'#ffffff',.28) end end end
    A.edge(x,y,'#ffffff')
  end
end
function B.draw(dt)
  local S,N,t=G.S,G.N,G.time if not S or not B.lo then return end if not B.base then bake() end
  local f=floor(t*4)%2 local nt=N and N.net or E.net(S)
  local night=G.phase=='night' or G.phase=='dusk' G.dark=G.dark+((night and 1 or 0)-G.dark)*min(1,.07*dt*60)
  lg.push('all') lg.reset() lg.setCanvas(B.lo) lg.clear(0,0,0,0)
  if G.shake>.4 then lg.translate(round((math.random()-.5)*G.shake*.6),round((math.random()-.5)*G.shake*.6)) G.shake=G.shake*.86^(dt*60) end
  lg.setColor(1,1,1) lg.setBlendMode('alpha','premultiplied') lg.draw(B.base) lg.setBlendMode('alpha')
  for i=1,#E.cells do local x,y=XY(i) if nt.lit[i] then A.cell(x,y,'#3a1f5c',G.dark*.12) else A.cell(x,y,'#2b2560',.3+G.dark*.34) end end
  if G.dark>.02 then lg.setBlendMode('add') for b in pairs(nt.live) do local x,y=XY(b) A.light(x,y,38+(E.lightOf(S,b)-2)*20+f,'#ff9a46',.38*G.dark) end lg.setBlendMode('alpha') end
  for _,l in ipairs(nt.links) do -- 봉수망: 작은 불씨가 줄지어 흐른다
    local on=nt.live[l[1]] and nt.live[l[2]] local x,y=XY(l[1]) local u,v=XY(l[2]) local n=round(math.sqrt((u-x)^2+(v-y)^2)/6)
    for i=1,n-1 do local p=(i+(on and t*1.5%1 or 0))/n local a,b=round(x+(u-x)*p),round(y+(v-y)*p)+3 rect(a-1,b,4,3,A.INK) rect(a,b,2,2,on and (i%2==1 and '#ffd23f' or '#ff8a2b') or '#8c84a0') end
  end
  marks(f,nt)
  local L,hx,hy={},XY(E.HQ) -- 위에서 아래로 겹쳐 그린다
  L[1]={hy,function() lg.setColor(1,1,1) A.put('hq'..(S.hqBr~='' and '@'..S.hqBr or '')..(f==1 and '/1' or ''),hx,hy+10) if G.phase=='day' and E.canUp(S,E.HQ) then A.at('m_up',hx+11,hy-14) end if S.hq<E.hqMax(S) then bar(hx,hy+13,S.hq/E.hqMax(S),24) end end}
  for i=1,#E.cells do local o=S.occ[i] if o then local x,y=XY(i) L[#L+1]={y,function() drawPiece(o,i,x,y,t,f,nt) end} end end
  if N then for _,e in ipairs(N.en) do local x,y=epos(e) L[#L+1]={y,function() drawEnemy(e,x,y,t,f,nt) end} end end
  E.sort(L,function(a,b) return a[1]<b[1] end) for _,l in ipairs(L) do l[2]() end
  if G.phase=='day' and G.moving and G.merging then
    for i=1,#E.cells do if E.canAbsorb(S,G.moving,i) then local x,y=XY(i) txt(E.ulv(S.occ[i])..'→'..E.ulv(E.merged(S.occ[G.moving],S.occ[i]))..'단',x,y-17,'#ffe169') end end
    local x,y=XY(G.moving) A.edge(x,y,'#ff5a4d')
  end
  lg.setColor(1,1,1) for _,s in ipairs(S.plans[S.day].sides) do local a,r=s*pi/3,116+f*2 A.put('arrow'..s,max(13,min(B.W-13,ox+cos(a)*r)),oy+sin(a)*r) end
  local kept={} for _,q in ipairs(G.fx) do q.l=q.l-q.v*dt*60 if q.l>0 then kept[#kept+1]=q local fn=(FX[q.t] or blast) fn(q,1-q.l) end end G.fx=kept
  if G.dark>.4 then for b in pairs(nt.live) do local x,y=XY(b) for j=0,1 do local p=(t*.35+j/2+b*.17)%1 dot(x+sin(t*2+j*3+b)*6*p,y-14-p*22,1,'#ffd98a',(1-p)*G.dark) end end end
  if N and N.combo>=5 then local s=N.combo..'연참' txt(s,B.W-#s*3-10,32,N.combo>=20 and '#ff8a5c' or N.combo>=10 and '#ffe169' or '#ffffff',24) end
  lg.pop() lg.setColor(1,1,1) lg.setBlendMode('alpha','premultiplied') lg.draw(B.lo,B.x,B.y,0,B.K,B.K) lg.setBlendMode('alpha')
end
-- 누른 자리(실제 화소)의 칸 번호
function B.pick(px,py)
  local x,y,b,bd=(px-B.x)/B.K,(py-B.y)/B.K,nil,15
  for i=1,#E.cells do local a,c=XY(i) local d=math.sqrt((a-x)^2+(c-y)^2) if d<bd then bd=d b=i end end return b
end
return B
