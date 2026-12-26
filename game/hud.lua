-- 전장 화면의 위아래: 자원, 떠 있는 단추, 명령판
local G,E,U,A,data=require'game.state',require'game.engine',require'game.ui',require'game.art',require'game.data'
local P=require'game.play'
local C,CH,HEROES,SIDE=data.C,data.CH,data.HEROES,data.SIDE
local H={}
local TN={plain='빈 땅',forest='숲',mount='산',field='들',sea='바다',ruin='옛터'}
local TD={forest='벌목장 +50%, 부대 피해 -20%.',field='둔전 +50%.',mount='봉수대 연결과 원거리 부대 사거리 +1.',sea='건설 불가. 적이 느려진다.',ruin='불을 밝히면 탐색할 수 있다.',plain=''}
local RES={{'wood','목재'},{'food','군량'},{'sp','신력'},{'coin','엽전'}}
H.RES=RES
function H.dirs(p) local t={} for i,s in ipairs(p.sides) do t[i]=SIDE[s+1]:gsub('쪽','') end return table.concat(t,'·') end
local inc,incT,incS,incK
function H.income() local S=G.S local k=S.day*1000+S.cmd*100+S.wood+S.food*7 if incS==S and incK==k and G.time-incT<.4 then return inc end incS,incK,incT=S,k,G.time local h=E.harvest(G.S) h.food=h.food-E.upkeep(G.S) h.coin=0 inc=h return h end

local function icButton(x,y,n,fn,draw) U.button(x,y,n,n,'',fn,{draw=draw}) end
local function top(x,y,w)
  local S,lg=G.S,love.graphics
  U.text(G.ORD[S.day],x,y+3,70,{bold=true}) U.text(G.phase=='night' and '밤' or '날',x,y+23,60,{f='s',c=U.th.soft})
  local h,rx=H.income(),x+(w<360 and 48 or 56)
  for i,r in ipairs(RES) do
    local cx,cy=rx+((i-1)%2)*(w<360 and 78 or 84),y+2+math.floor((i-1)/2)*22 A.icon(r[1],cx,cy+2,18)
    local s=tostring(S[r[1]]) U.text(s,cx+22,cy,60) local d=h[r[1]]
    if d~=0 then U.text((d>0 and '+' or '')..d,cx+24+U.width(s),cy+4,40,{f='s',c=U.th.soft}) end
  end
  local bx=x+w-38
  icButton(bx,y+4,38,P.menu,function(a,b,_,_,c) for i=0,2 do U.rect(a+9,b+9+i*8,20,3,c) end end)
  icButton(bx-46,y+4,38,function() if G.N then G.paused=true end G.ov='restart' end,function(a,b,_,_,c) lg.setLineWidth(3) A.col(c) lg.arc('line','open',a+19,b+18,9,-2.2,3.2) lg.setLineWidth(1) U.rect(a+9,b+5,3,10,c) U.rect(a+9,b+12,10,3,c) end)
  icButton(bx-92,y+4,38,function() if G.N then G.paused=true end G.ov='hero' end,function(a,b) A.face(S.hero.id,E.heroT(S),S.hero.br,a,b,38) end)
  U.rect(bx-68,y+30,16,15,U.th.ink) U.text(tostring(S.hero.lv),bx-68,y+29,17,{f='s',c=U.th.bg,a='c'})
  if S.hero.pt>0 or E.heroPend(S) then U.rect(bx-97,y-1,13,13,U.th.line) U.rect(bx-94,y+2,7,7,'#f0564a') end
end
-- 지도 위에 떠 있는 단추
local function float(x,y,w,h,ic,lines,fn,o) o=o or {}
  o.draw=function(a,b,ww,hh,ink,al) local iy=b+4 if ic=='auto' then for q=0,1 do for i=0,9 do U.rect(a+ww/2-15+q*15+i,iy+4+i,3,20-i*2,ink,al) end end else A.icon(ic,a+(ww-28)/2,iy,28,false,al) end
    local yy=iy+30 for _,l in ipairs(lines) do yy=yy+U.text(l,a,yy,ww,{f='s',a='c',c=ink,al=al})-3 end end
  U.button(x,y,w,h,'',fn,o)
end
-- 아군과 요괴의 머릿수를 겨루는 막대
local fa,fb,ft=0,0,-1
local function force(x,y,w)
  local S,N=G.S,G.N local a,b=fa,fb
  if G.time-ft<.15 and G.time>=ft then elseif N then a,b=E.army(S),0 for _,e in ipairs(N.en) do b=b+math.max(1,math.ceil(E.horde(S,e)*e.hp/e.mx)) end for _,e in ipairs(N.sp) do b=b+E.horde(S,e) end else a,b=E.army(S),0 for _,e in ipairs(E.waves(S)) do b=b+E.horde(S,e) end end if a~=fa or b~=fb or G.time-ft>=.15 or G.time<ft then ft=G.time end fa,fb=a,b
  U.box(x,y,w,10,'#7b3f9e',nil,2) U.rect(x,y,math.floor(w*a/math.max(1,a+b)),10,'#38a596') U.rect(x+math.floor(w*a/math.max(1,a+b))-1,y-2,3,14,'#fff6df')
  U.rect(x-2,y+13,w+4,17,'#2b1b2e',.7) U.text('아군 '..a,x+3,y+13,w/2,{f='s',c='#a8f0dc'}) U.text('요괴 '..b,x,y+13,w-3,{f='s',a='r',c='#e6c4ff'})
end
local function floats(x,y,w,h)
  local S=G.S
  U.button(x+w-74,y+(G.phase=='night' and 62 or 74),66,30,require'game.board'.cam.z>1.05 and '전체 보기' or '크게 보기',require'game.board'.look,{f='s'})
  if G.phase=='night' then
    U.box(x+9,y+7,w-18,10,U.th.card2,nil,2) U.rect(x+9,y+7,(w-18)*math.min(1,S.gx/E.lvNeed(S)),10,'#4fd0c0') U.text('혼 '..S.gx..'/'..E.lvNeed(S),x+12,y+20,100,{f='s'}) force(x+80,y+26,w-160) return
  end
  if G.phase~='day' then return end
  force(x+98,y+12,w-196)
  local c0=E.spinCost(S)
  if not G.lock'luck' then float(x+8,y+8,78,56,'wild',{'놀이판 '..(S.fest>0 and '잔치!' or S.spins>=E.perDay(S) and '내일' or c0>0 and c0..'냥' or '무료')},function() P.desel() if S.sl then E.finishSpin(S) end G.mod={'board'} end,{on=c0==0 or S.fest>0}) end
  float(x+w-86,y+8,78,56,'auto',{'알아서 배치'},P.auto,{off=S.cmd<1})
  local p,nx=S.plans[S.day],S.nodes.s3 and S.plans[S.day+1]
  local l={C.enemy[p.main].n..' '..#E.waves(S),'<b>'..H.dirs(p)..'</b>'} for _,g in ipairs(S.ghosts or {}) do if g.day==S.day and not g.done then l[3]='<b>원귀 부대</b>' end end if nx then l[#l+1]='내일 '..C.enemy[nx.main].n l[#l+1]=H.dirs(nx) end
  local fh=42+#l*15 float(x+8,y+h-fh-8,84,fh,S.day==C.days and CH[S.ch].boss or p.main,l,P.foe)
  if not G.lock'hire' then float(x+w-86,y+h-80,78,72,'coin',{S.hired and '품꾼 옴' or '품꾼 '..E.hireCost(S)..'냥','명령 +1'},P.hire,{off=S.hired or S.coin<E.hireCost(S)}) end
end

local function nextInfo(i)
  local S=G.S local k,br=G.kOf(i) local lv=E.at(S,i).lv or 1 local nm='<b>'..G.nameOf(k,br)..'</b> '..lv..'단. '
  if lv>=C.maxLv then return nm..'최고 단계. '..G.statLine(i)..'. '..G.textOf(k,br) end
  local bs=E.branches(S,i) if #bs>1 then return nm..'다음 증축에서 <b>'..G.nameOf(k,bs[1])..'</b>, <b>'..G.nameOf(k,bs[2])..'</b> 중 하나를 고릅니다.' end
  local d={} for _,x in ipairs(G.peek(i)) do d[#d+1]=x[1]..' '..x[2]..'→<b>'..x[3]..'</b>' end
  return nm..(#bs>0 and '증축하면 <b>'..G.nameOf(k,bs[1])..'</b>! '..G.textOf(k,bs[1])..'. ' or '증축: ')..table.concat(d,', ')..'.'
end
local function upBtn(i) local S=G.S local o=E.at(S,i) if (o.lv or 1)>=C.maxLv then return end local n,ok=#E.branches(S,i),E.canUp(S,i)
  return {n>1 and '갈래 고르기' or n>0 and '승급 증축' or '증축',P.upgrade,{sub='목재 '..E.upCost(S,o),go=ok,off=not ok}} end
-- 고른 칸의 설명과 할 수 있는 일
local function selected()
  local S,i=G.S,G.sel local o,a=S.occ[i],{} local function add(b) if b then a[#a+1]=b end end
  local mv={'이동',P.move,{sub=S.moves>0 and S.moves..'번 남음' or '명령 1',off=S.moves<1 and S.cmd<1}}
  if i==E.HQ then add(upBtn(i)) return nextInfo(i),a end
  if not o then
    local lit=E.net(S).lit[i] if S.terr[i]=='ruin' then add{'탐색',P.explore,{sub='명령 1',go=lit and S.cmd>0,off=not lit or S.cmd<1}} end
    return '<b>'..TN[S.terr[i]]..'</b> '..(lit and '' or '어둠에 덮임. ')..TD[S.terr[i]],a end
  if o.k=='hero' then
    local pd=E.heroPend(S) if pd then add{'직업 고르기',P.job,{go=true}} end
    add{'성장',function() G.ov='hero' end,{sub=S.hero.pt>0 and S.hero.pt..'점' or nil}} if S.hero.free then mv[3]={sub='무료'} end add(mv)
    return '<b>'..G.heroName(S.hero.id)..'</b> '..G.nameOf(S.hero.id,S.hero.br)..' '..S.hero.lv..'단. '..G.statLine(i)..'. '..(pd and '<b>새 직업을 고를 수 있습니다!</b>' or G.textOf(S.hero.id,S.hero.br)),a end
  if E.isU(o.k) then
    local l,p=E.ulv(o),o.pr or 0 local bd=E.bond(S,i) local x='<b>'..G.nameOf(o.k,o.br)..'</b> '..(o.nm and o.nm..', ' or '')..l..'단, <b>'..E.men(S,o)..'명</b>. '..G.statLine(i)..'. '..(bd.n and '<b>'..bd.n..'</b>: '..bd.t..'. ' or '')..(bd.m and bd.m..'. ' or '')
    if p>1 then x=x..G.textOf(o.k,o.br)..'. 더 오를 곳이 없다.' else
      local n={} for _,b in ipairs(E.branches(S,i)) do n[#n+1]='<b>'..G.nameOf(o.k,b)..'</b>' end
      x=x..(l>=C.promoteLv[p+1] and '지금' or C.promoteLv[p+1]..'단부터')..' 승급: '..table.concat(n,' 또는 ')..'.'
      local ok=E.canPro(S,i) add{'승급',P.promote,{sub='신력 '..C.promoteCost[p+1],go=ok,off=not ok}} end
    if S.nodes.s2 then add{'부적',P.charm,{sub='신력 '..C.charm,off=o.ch or S.sp<C.charm}} end
    local gc=E.growCost(o) if gc then add{'증원',P.grow,{sub='군량 '..gc..', +'..C.grow.men..'명',go=S.food>=gc and not E.canPro(S,i),off=S.food<gc}} end
    add(mv) add{'합치기',P.absorb,{off=E.count(S,o.k)<2}} add{'해산',P.raze} return x,a end
  add(upBtn(i)) add(mv) add{'철거',P.raze} return nextInfo(i),a
end
local function info(str,x,y,w) local f=U.th2(str,'m',w)<=66 and 'm' or 's' U.text(str,x,y,w,{f=f,b=U.th.fire}) end
local TOOLS={} for _,k in ipairs(data.BUILDS) do TOOLS[#TOOLS+1]=k end for _,k in ipairs(data.UNITS) do TOOLS[#TOOLS+1]=k end TOOLS[10]='train'
local function tools(f)
  local S=G.S
  f:grid(10,5,62,function(i,x,y,w,h)
    local k=TOOLS[i] local lock,u=G.lock(k),k~='train' and E.isU(k) local nm,sub,off,fn,ic
    if k=='train' then nm,sub,off,fn='수련','경험 '..C.train,S.cmd<1 or S.hero.lv>9,P.train
    else nm=(u and C.unit or C.build)[k].n sub=(u and '군량 ' or '목재 ')..E.cost(S,k) off=not E.afford(S,k) fn=function() P.tool(k) end end
    if lock then nm,sub,off=G.OPEN[k]..'일째','열림',true end
    U.button(x+2,y+2,w-4,h-4,'',fn,{on=G.tool==k,off=off,draw=function(a,b,ww,_,ink,al)
      if k=='train' then A.icon(G.icon(S.hero.id,''),a+(ww-26)/2,b+1,26,lock,al) else A.icon(k,a+(ww-26)/2,b+1,26,lock,al) end
      U.text(nm,a,b+26,ww,{f='s',a='c',c=ink,al=al}) U.text(sub,a,b+39,ww,{f='s',a='c',c=G.tool==k and ink or U.th.soft,al=al}) end})
  end)
end
local function dayPanel(f)
  local S,x,a=G.S,G.msg,nil
  if G.moving and G.merging then local o=S.occ[G.moving] x=G.note or '이 <b>'..G.nameOf(o.k,o.br)..'</b>('..E.ulv(o)..'단)을 누구에게 합칠까요? 표시된 병사를 누르세요. 누른 병사가 남아 강해집니다.' a={{'그만',P.cancel}}
  elseif G.moving then x='옮길 칸을 고르세요.' a={{'그만',P.cancel}}
  elseif G.tool then x='<b>'..G.nameOf(G.tool)..'</b> '..G.DESC[G.tool]
  elseif G.sel then x,a=selected() a[#a+1]={'닫기',P.desel} end
  if not G.moving then G.note=nil end
  info(x,f.x,f.y,f.w) f:gap(72) local y0=f.y
  if a then f:grid(#a,3,62,function(i,bx,by,w,h) local b=a[i] U.button(bx+3,by+2,w-6,h-4,b[1],b[2],b[3]) end) f.y=y0+138 else tools(f) end
  if S.nodes.e2 or S.nodes.e3 then local t={}
    if S.nodes.e2 then t[1]={S.traded and '교환함' or '목재→군량',function() P.trade'wood' end,{f='s',off=S.traded or S.wood<15}} t[2]={'군량→목재',function() P.trade'food' end,{f='s',off=S.traded or S.food<15}} end
    if S.nodes.e3 then t[#t+1]={'밤샘 부역',P.toil,{f='s',off=S.toiled}} end f:row(t,32) end
  local t={{'되돌리기',P.undo,{off=#G.undo<1,wt=1,f='s'}}} if S.day>1 then t[2]={'어제로 ('..S.rew..')',P.rewind,{off=S.rew<1 or not G.hist[S.day-1],wt=1,f='s'}} end
  t[#t+1]={'해 질 녘 (명령 '..S.cmd..')',P.dusk,{go=true,wt=1.9}} f:row(t,46)
end

local function duskPanel(f)
  local S=G.S local p=S.plans[S.day]
  info('오늘 밤 올릴 불을 고르세요. '..C.enemy[p.main].n..' 중심으로 '..#E.waves(S)..'마리가 옵니다.'..(S.hungry and ' <b>군량이 떨어져 부대 공격력이 절반입니다.</b>' or ''),f.x,f.y,f.w) f:gap(48)
  for k=1,3 do local s=C.signal[k] local ok=S.wood>=s.w
    U.button(f.x+3,f.y+3,f.w-6,60,'',function() P.sig(k) end,{off=not ok,draw=function(x,y,w,h,ink,al)
      U.text(s.n,x+8,y+7,86,{c=U.th.fire,bold=true,al=al}) U.text('목재 '..s.w..(k==E.advise(S) and ', 추천' or ''),x+8,y+31,80,{f='s',c=ink,al=al}) U.text(s.d,x+98,y+(h-U.th2(s.d,'s',w-106))/2,w-106,{f='s',c=ink,al=al}) end}) f:gap(68) end
  f:row({{'낮으로',P.back}},40)
end
local function torch(x,y,n,on,al) for q=0,n-1 do U.rect(x+q*9+2,y+8,3,10,'#8a5634',al) if on then A.col('#ffffff',al) A.put('f_s'..math.floor(G.time*9+q)%4,x+q*9+3,y+10,1) else U.rect(x+q*9+1,y+4,5,4,'#6b5a8a',al) end end end
local function nightPanel(f)
  local S,N=G.S,G.N local dimmed=N.dim and true or false
  local tip=dimmed and '<b>불을 껐습니다.</b> 요괴가 부대를 보지 못하고 지나칩니다. 다시 켜면 '..('%.1f'):format(1.2+.28*N.dim)..'배로 기습합니다.' or '새벽까지 <b>'..math.max(0,math.ceil(C.nightSec-N.t))..'초</b>. 본진 체력 '..math.max(0,math.ceil(S.hq))..'. '..(N.t>=N.tr and '<b>지도를 눌러 불덩이를 던지세요</b>' or '불덩이 준비 중')
  info(tip,f.x,f.y,f.w) f:gap(48)
  -- 불길: 이어진 봉수대가 많을수록 빨리 찬다
  local m,cy=C.flame.max,f.y U.text('불길',f.x+3,cy-2,40,{f='s'}) local bx,bw=f.x+36,f.w-122 U.rect(bx-2,cy,bw+4,12,U.th.line) U.rect(bx,cy+2,bw,8,'#453b86') U.rect(bx,cy+2,math.floor(bw*N.fl/m),8,N.fl>=m and '#fff3b0' or '#ff8f2b') for q=1,m-1 do U.rect(bx+math.floor(bw*q/m),cy+2,1,8,U.th.line) end U.text('봉수대 '..N.net.n,f.x+f.w-80,cy-2,77,{f='s',a='r',c='#ffc83d'}) f:gap(20)
  f:grid(5,5,72,function(k,x,y,w,h) local g=C.signs[k] local ok,on,lack=E.canSign(S,N,k),N.sg[k]>0,N.net.n<g.need
    U.button(x+2,y+2,w-4,h-4,'',function() P.sign(k) end,{on=on,off=not ok and not on,draw=function(a,b,ww,hh,ink,al) torch(a+(ww-k*9)/2+1,b+4,k,ok or on,al) U.text(g.n,a,b+25,ww,{f='s',a='c',c=ink,al=al}) U.text(on and math.ceil(N.sg[k])..'초' or lack and '봉수대 '..g.need or '불길 '..g.cost,a,b+42,ww,{f='s',a='c',c=lack and '#ff9a8a' or ink,al=al}) end}) end)
  f:gap(-2)
  f:row({{HEROES[S.hero.id].un,P.ult,{go=true,sub='신력 '..E.ultCost(S)..', '..N.ult..'회',wt=1.25,off=S.sp<E.ultCost(S) or N.ult<1 or not E.heroAt(S)}},{dimmed and '불 켜고 기습!' or '불 끄기',P.dim,{on=dimmed,sub=dimmed and '' or N.dimcd>0 and math.ceil(N.dimcd)..'초 뒤' or '숨었다 친다',off=not dimmed and N.dimcd>0}}},54)
  local t={{G.paused and '계속' or '멈춤',P.pause,{on=G.paused,f='s'}}} for k=1,3 do t[#t+1]={k..'배',function() P.speed(k) end,{on=G.speed==k,f='s'}} end f:row(t,34)
end
-- 지도 자리를 먼저 정하고(rect), 지도를 그린 다음 그 위에 단추를 올린다
function H.rect()
  local S,x,w=G.S,U.left+8,U.W-U.left-U.right-16
  local more=S.nodes.e2 or S.nodes.e3
  local ph=72+138+(more and 42 or 0)+62 H.ph=ph
  if U.land then local pw=math.min(400,w*.46) H.p={U.left+8+w-pw,U.top+54,pw} H.t={x,U.top+2,w} H.m={0,U.top+50,U.left+8+w-pw-8,U.H-U.top-50-U.bot}
  else local pw=math.min(w,620) H.p={x+(w-pw)/2,U.H-U.bot-ph,pw} H.t={x+(w-pw)/2,U.top+2,pw} H.m={0,U.top+52,U.W,U.H-U.bot-ph-6-U.top-52} end
  return H.m
end
function H.draw()
  local m=H.m U.hit(m[1],m[2],m[3],m[4],function(x,y) P.cell(require'game.board'.pick(x*U.u,y*U.u)) end)
  U.hold() local side=math.max(0,(m[3]-620)/2) floats(m[1]+side,m[2],m[3]-side*2,m[4]) top(H.t[1],H.t[2],H.t[3])
  local f=U.flow(H.p[1],H.p[2],H.p[3])
  if G.phase=='day' then dayPanel(f) elseif G.phase=='dusk' then duskPanel(f) elseif G.phase=='night' and G.N then nightPanel(f) end
  U.flush()
  local b=G.banner if b then local t=(G.time-b.t)*(b.long and .7 or 1) if t>2.4 then G.banner=nil else -- 밤의 시작과 우두머리 등장
    local e=math.min(1,t*4)*math.min(1,(2.4-t)*4) local by=m[2]+m[4]*.42 U.rect(m[1],by-34*e,m[3],68*e,'#1a0f2c',.86) U.rect(m[1],by-34*e-3,m[3],3,'#ffc83d') U.rect(m[1],by+34*e,m[3],3,'#ffc83d')
    if e>.9 then local s=math.floor((1-math.min(1,t*2))*60) A.icon(b.k,m[1]+m[3]/2-140-s,by-30,60) U.text(b.a,m[1]+m[3]/2-64+s,by-29,260,{f='h',c='#fff6df'}) U.text(b.b,m[1]+m[3]/2-64+s,by+(b.long and 1 or 4),math.min(260,m[3]/2+54),{c='#ffc83d',f=b.long and 's' or 'm'}) end end end
end
return H
