-- 전장 그리기. 한 칸에 한 부대가 서고, 병력만큼 병사가 보인다. 두 배로 촘촘한 도트 판에 그려 키운다
local G,E,A,X,data=require'game.state',require'game.engine',require'game.art',require'game.sound',require'game.data'
local FIRES=require'game.fires'
local C,CH,HEROES=data.C,data.CH,data.HEROES
local lg,floor,ceil,sin,cos,abs,max,min,pi,sqrt=love.graphics,math.floor,math.ceil,math.sin,math.cos,math.abs,math.max,math.min,math.pi,math.sqrt
local veil,lamps
local B={W=0,H=0,K=2,cam={z=1,x=0,y=0}}
local HX,HY,N91=42,48,#E.cells
local ox,oy=0,0
local function round(x) return floor(x+.5) end
local function XY(i) local c=E.cells[i] return ox+HX*c.q,oy+HY*c.r+24*c.q end
B.XY=XY
local function H1(n) local x=sin(n*127.1+311.7)*43758.5453 return x-floor(x) end -- 늘 같은 값이 나오는 흩뿌리기
local HT={} for i=0,1023 do HT[i]=H1(i) end
local function rn(n) return HT[floor(n)%1024] end
local function rect(x,y,w,h,c,al) A.col(c,al) A.rect(floor(x),floor(y),w,h) end
local function dot(x,y,w,c,al) rect(round(x-w/2),round(y-w/2),w,w,c,al) end
local function ring(x,y,r,ry,c,n,al) A.col(c,al) n=n or 2 local m=max(12,round(r*2)) for i=0,m-1 do local a=i/m*6.283 A.rect(round(x+cos(a)*r),round(y+sin(a)*ry),n,n) end end
local fonts,TQ={}, {[12]={},[24]={}}
local OUT={{-1,0},{1,0},{0,-1},{0,1},{1,1},{-1,1}}
local function txt(s,x,y,c,f,al) local q=TQ[f or 12] q[#q+1]={tostring(s),x,y,c,al} end -- 모았다가 맨 끝에 한꺼번에 찍는다
local function loadFonts() for f in pairs(TQ) do if not fonts[f] then local F=lg.newFont('assets/Galmuri11.ttf',f,'mono') F:setFilter('nearest','nearest') fonts[f]=F end end end
local function flushText() for f,q in pairs(TQ) do local F=fonts[f] if #q>0 then lg.setFont(F) local hh=F:getHeight()/2 for i=1,#q do local g=q[i] local s=g[1] local x,y=round(g[2]-F:getWidth(s)/2),round(g[3]-hh)
  A.col(A.INK,g[5]) for j=1,6 do lg.print(s,x+OUT[j][1],y+OUT[j][2]) end A.col(g[4],g[5]) lg.print(s,x,y) end TQ[f]={} end end end
local function bar(x,y,p,w,c) x,y=round(x-w/2),round(y) rect(x-1,y-1,w+2,5,A.INK) rect(x,y,w,3,'#5b4a68') rect(x,y,max(0,round(w*p)),3,c or (p>.5 and '#7be05f' or '#ffb52e')) rect(x,y,max(0,round(w*p)),1,'#ffffff',.35) end

------------------------------------------------------------ 크기, 확대, 바탕
function B.fit(x,y,w,h) -- 실제 화소 단위
  if B.x==x and B.y==y and B.w==w and B.h==h then return end
  B.x,B.y,B.w,B.h=x,y,w,h loadFonts()
  local k=min(w/484,h/566) if k>=2 then k=floor(k*4)/4 end B.K=k
  B.W,B.H=ceil(w/k),ceil(h/k) ox,oy=floor(B.W/2),floor(B.H/2)+4
  B.lo=lg.newCanvas(B.W,B.H,{dpiscale=1}) local f=k>=2 and 'nearest' or 'linear' B.lo:setFilter(f,f)
  B.lm=lg.newCanvas(ceil(B.W/4),ceil(B.H/4),{dpiscale=1}) B.lm:setFilter('linear','linear') B.base=nil G.fx={} B.stuck={}
end
local cam=B.cam
local function clampCam() cam.z=max(1,min(3,cam.z)) local mx,my=B.w*(cam.z-1)/2,B.h*(cam.z-1)/2 cam.x=max(-mx,min(mx,cam.x)) cam.y=max(-my,min(my,cam.y)) end
function B.inside(px,py) return B.x and px>=B.x and py>=B.y and px<B.x+B.w and py<B.y+B.h end
function B.zoom(f,px,py) local z0=cam.z cam.z=max(1,min(3,z0*f)) local r=cam.z/z0 local cx,cy=px-B.x-B.w/2,py-B.y-B.h/2 cam.x=cx-(cx-cam.x)*r cam.y=cy-(cy-cam.y)*r clampCam() end
function B.pan(dx,dy) cam.x=cam.x+dx cam.y=cam.y+dy clampCam() end
function B.look() if cam.z>1.05 then cam.z=1 else cam.z=2 local hx,hy=XY(G.sel or E.heroAt(G.S) or E.HQ) cam.x,cam.y=-(hx*B.K-B.w/2)*2,-(hy*B.K-B.h/2)*2 end clampCam() end

local ORDER={}
local TREES={'d_tree0','d_tree1','d_tree2','d_pine0','d_pine1'}
local function deco(i) -- 시설이 서면 뒤쪽 가장자리에만 남긴다
  local S=G.S local t,x,y=S.terr[i],XY(i) local o=S.occ[i] or i==E.HQ
  local function D(k,a,b) lg.setColor(0,0,0,.18) A.oval(floor(x+a),floor(y+b),8,3) lg.setColor(1,1,1) A.put(k,x+a,y+b) end
  if t=='forest' then
    for j=1,o and 4 or 9 do local a,b=(j*17+i*7)%44-22,-20+floor((j-1)*(o and 1.2 or 4.8)) local lim=28-abs(b)*.55 a=max(-lim+6,min(lim-6,a)) if o then a=(j-2.5)*13 end D(TREES[(i*3+j*2)%5+1],a,b) end
  elseif t=='mount' then if o then D('d_rocks',(i%2)*20-10,-13) else D(i%2==0 and 'd_rock0' or 'd_rock1',0,14) if i%3==0 then D('d_pine0',-16,17) D('d_pine1',15,18) end end
  elseif t=='field' then if not o then for r=0,5 do for c=0,7 do local a,b=c*6-21+(r%2)*3,-15+r*6 if abs(a)<26-abs(b)*.5 then lg.setColor(1,1,1) A.put('d_wheat'..(r+c+i)%2,x+a,y+b) end end end end
  elseif t=='ruin' then D('d_tomb',0,14) D('d_tree2',-16,12)
  elseif t=='plain' and not o then if i%5==0 then D('d_bloom',-12,-2) elseif i%7==0 then D('d_tree1',12,-4) end end
end
function B.bake() B.base=nil end
local SEA={}
local function bake()
  if #ORDER==0 then for i=1,N91 do ORDER[i]=i end end
  E.sort(ORDER,function(a,b) local _,p=XY(a) local _,q=XY(b) return p<q end)
  B.base=B.base0 if not B.base or B.base:getWidth()~=B.W or B.base:getHeight()~=B.H then B.base=lg.newCanvas(B.W,B.H,{dpiscale=1}) B.base:setFilter('nearest','nearest') B.base0=B.base end
  SEA={} lg.push('all') lg.reset() lg.setCanvas(B.base) lg.clear(0,0,0,0) lg.setColor(1,1,1)
  for i=1,N91 do local x,y=XY(i) if E.D[i][E.HQ]==C.radius then A.put('cliff',x,y) end end
  for i=1,N91 do local x,y=XY(i) A.cell(x-1,y,'#7a8f58') A.cell(x+1,y+1,'#7a8f58') end lg.setColor(1,1,1)
  for i=1,N91 do local x,y=XY(i) local t=G.S.terr[i] A.put('g_'..t..(i*7%3),x,y) if t=='sea' then SEA[#SEA+1]=i end end
  for _,i in ipairs(ORDER) do deco(i) end lg.pop()
end

------------------------------------------------------------ 대형: 병사가 설 자리
local FORM={}
local function form(kind,n,dir) -- dir: 0~11, 30도 간격으로 바라보는 쪽
  local id=kind..n..'/'..dir if FORM[id] then return FORM[id] end
  local a=dir*pi/6 local fx,fy,px,py=cos(a),sin(a),-sin(a),cos(a) local L={}
  local function add(f,p) L[#L+1]={round(fx*f+px*p),round((fy*f+py*p)*.66)} end
  if kind=='spear' then -- 장창: 어깨를 맞댄 세 줄
    local c=ceil(n/3) for k=0,n-1 do local r=floor(k/c) local m=min(c,n-r*c) add(12-r*8,(k%c-(m-1)/2)*min(7,46/c)) end
  elseif kind=='archer' then -- 궁수: 엇갈린 세 줄
    local c=ceil(n/3) for k=0,n-1 do local r=floor(k/c) local m=min(c,n-r*c) add(6-r*9,(k%c-(m-1)/2+(r%2)*.5-.25)*min(8,46/c)) end
  elseif kind=='horse' then -- 기병: 쐐기
    local k,r=0,0 while k<n do for q=0,r do if k<n then add(13-r*10,(q-r/2)*14) k=k+1 end end r=r+1 end
  else for k=0,n-1 do local q,t=sqrt((k+.5)/n)*(kind=='mob' and 21 or 19),k*2.39996 L[#L+1]={round(cos(t)*q),round(sin(t)*q*.62)} end end
  E.sort(L,function(u,v) return u[2]<v[2] end) FORM[id]=L return L
end
local function drawn(n) if G.lite then return min(12,round(4+n*.2)) end return min(24,round(6+n*.4)) end
local KF=setmetatable({},{__index=function(t,k) local v={[0]=k..'#0',k..'#1',k..'#2'} t[k]=v return v end})
local facing,shotAt,shown,bdir={},{},{},{}
local function dirOf(dx,dy) return round(math.atan2(dy/.8,dx)/(pi/6))%12 end
local function baseDir(i) if facing[i] then return facing[i] end local s=G.S.plans[G.S.day].sides local c,b,bv=E.cells[i],s[1],-1e9 for _,q in ipairs(s) do local v=c.x*cos(q*pi/3)+c.y*sin(q*pi/3) if v>bv then bv=v b=q end end return b*2%12 end

------------------------------------------------------------ 효과
local function fx(t) t.l=1 G.fx[#G.fx+1]=t return t end
function B.up(i,big,v) local x,y=XY(i) fx{t='up',x=x,y=y,v=v or big and .012 or .028,big=big} end
local function puff(x,y,c) fx{t='puff',x=x,y=y,v=.05,c=c} end
local GUNS={cannon=true,beacon=true,hq=true}
local flash=0
local function shotKind(i,k) local S,o=G.S,G.S.occ[i]
  if i==E.HQ or k=='beacon' then return 'fire' end if not o then return 'fire' end local br=o.br or ''
  if k=='cannon' then return br=='aa' and 'rocket' or br:sub(1,1)=='b' and 'gun' or 'ball' end
  if k=='archer' then return br=='ba' and 'gun' or 'arrow' end
  if k=='hero' then return HEROES[S.hero.id].rg>1 and (S.hero.id=='seorin' and 'ball' or 'fire') or 'slash' end
  if k=='monk' and br=='ba' then return 'spark' end return 'thrust' end
local SND={shot='shot',hit='hit',die='die',bolt='zap'}
function B.drain()
  local N,S=G.N,G.S
  for _,f in ipairs(N.fx) do
    if f.hq then G.shake=max(G.shake,8) X.play'drum' elseif SND[f.t] then X.play(SND[f.t],f.m) end
    local x,y=XY(f.a) local u,w=x,y
    if f.nx then u,w=XY(f.c and f.t=='shot' and f.c or f.a) if f.nx>0 then local q,z=XY(f.nx) u,w=u+(q-u)*f.p,w+(z-w)*f.p end end
    if f.t=='die' then
      fx{t='orb',x=u,y=w,v=.028} for q=0,min(6,f.c)-1 do fx{t='coin',x=u+q*9,y=w,v=.022} end for q=1,5 do puff(u+rn(q*7+G.time*60)*30-15,w+rn(q*3+G.time*60)*18-9,'#d8c9f0') end
    elseif f.t=='toss' then local a,b=XY(E.HQ) fx{t='toss',sx=a,sy=b-36,x=x,y=y,v=.03}
    elseif f.t=='shot' then
      local k=shotKind(f.a,f.k) local d=dirOf(u-x,w-y) if E.cells[f.a] then facing[f.a]=d shotAt[f.a]=G.time end
      local o=S.occ[f.a] local n=o and E.isU(o.k) and o.k~='hero' and drawn(E.menNow(S,o)) or 6
      fx{t='shot',k=k,g=f.g,x=x,y=y,u=u,w=w,n=min(k=='arrow' and (G.lite and 8 or 18) or G.lite and 5 or 10,n),s=floor(G.time*60)%900,v=(k=='arrow' and .032 or k=='ball' and .04 or k=='rocket' and .032 or k=='fire' and .05 or .085)}
      if k=='ball' then for q=0,3 do fx{t='smoke',x=x+cos(d*pi/6)*(18+q*3),y=y-12+sin(d*pi/6)*(14+q*2),v=.03+q*.004} end end
    elseif f.t=='bolt' then fx{t='bolt',x=u,y=w,v=.07} flash=max(flash,.3)
    elseif f.t=='sig' then -- 봉화 이어 올리기: 본진에서 먼 곳일수록 늦게 타오른다
      for b in pairs(N.net.live) do local a,c=XY(b) local g=fx{t='relay',x=a,y=c,k=f.k,v=.022} g.l=1+E.D[b][E.HQ]*.1 end flash=.4 local g=fx{t='shout',x=x,y=y,n=f.k..'거! '..C.signs[f.k].n,v=.012} g.l=1
    elseif f.t=='dim' then fx{t='shout',x=x,y=y,n='불을 꺼라!',v=.014} for b in pairs(N.net.live) do local a,c=XY(b) fx{t='smoke',x=a,y=c-20,v=.02} fx{t='smoke',x=a+4,y=c-14,v=.016} end
    elseif f.t=='amb' then flash=1 G.shake=max(G.shake,8) fx{t='shout',x=x,y=y,n='지금이다!',v=.013} for b in pairs(N.net.live) do local a,c=XY(b) fx{t='relay',x=a,y=c,k=5,v=.03} end
    elseif f.t=='dmg' then if f.cr or f.n>60 or #N.en<7 then fx{t='dmg',n=f.n,cr=f.cr,x=u+(math.random()-.5)*20,y=w,v=.03} end
    elseif f.t=='hit' then fx{t='hit',x=x+rn(G.time*99)*30-15,y=y+rn(G.time*77)*16-8,v=.1}
    else fx{t=f.t,x=x,y=y,v=.025} if f.t=='ult' then flash=.6 end end
  end
  N.fx={} while #G.fx>260 do table.remove(G.fx,1) end
end
local function boom(x,y,z,r) -- 터지는 불
  for j=0,17 do local a=j*.349+r local q=r*z*(.6+.4*rn(j*13)) dot(x+cos(a)*q,y+sin(a)*q*.66-z*8,round((1-z)*r*.42)+1,z<.35 and '#fff3b0' or j%3==0 and '#ff5a2e' or '#ffb02e') end
  if z<.4 then A.col('#fff6d0') A.oval(floor(x),floor(y-3),r*.5*(1-z),r*.36*(1-z)) end
end
local SHOT={
  arrow=function(q,p) -- 화살비: 부대원 수만큼 높이 떠올라 쏟아진다
    local d=sqrt((q.u-q.x)^2+(q.w-q.y)^2) local arc=34+d*.3
    for j=1,q.n do local s=q.s+j*5 local lag=rn(s)*.3 local z=(p*1.32-lag) if z>0 and z<1 then
      local x0,y0=q.x+rn(s+1)*34-17,q.y-10+rn(s+2)*18-9 local x1,y1=q.u+rn(s+3)*38-19,q.w+rn(s+4)*24-12
      local x,y=x0+(x1-x0)*z,y0+(y1-y0)*z-arc*4*z*(1-z) local vx,vy=x1-x0,(y1-y0)-arc*4*(1-2*z)
      lg.setColor(1,1,1) A.spin('x_arrow',floor(x),floor(y),math.atan2(vy,vx)) if q.g then dot(x,y,2,'#ffe169') end
    elseif z>=1 and not q['d'..j] then q['d'..j]=true local k=B.stuck k[#k+1]={q.u+rn(s+3)*38-19,q.w+rn(s+4)*24-12,G.time+1.1,rn(s+5)} if #k>140 then table.remove(k,1) end end end end,
  rocket=function(q,p) for j=1,q.n do local s=q.s+j*5 local z=p*1.4-rn(s)*.4 if z>0 and z<1 then local x1,y1=q.u+rn(s+3)*44-22,q.w+rn(s+4)*28-14 local x,y=q.x+(x1-q.x)*z,q.y-20+(y1-q.y+20)*z-220*z*(1-z)*.5+sin(z*20+j)*2 dot(x,y,3,'#fff3b0') for t=1,4 do dot(x-(x1-q.x)*.025*t,y+3*t*(1-2*z)+2,3-floor(t/2),t<3 and '#ff8f2b' or '#b8a8b8',1-t*.18) end elseif z>=1 and z<1.3 then boom(q.u+rn(s+3)*44-22,q.w+rn(s+4)*28-14,(z-1)/.3,11) end end end,
  gun=function(q,p) for j=1,q.n do local s=q.s+j*3 local z=p*1.5-rn(s)*.5 if z>0 and z<1 then local x0,y0=q.x+rn(s+1)*28-14,q.y-9+rn(s+2)*14-7 local x,y=x0+(q.u+rn(s+3)*24-12-x0)*z,y0+(q.w-6+rn(s+4)*14-7-y0)*z dot(x,y,2,'#fff3b0') dot(x-(q.u-q.x)*.04,y-(q.w-q.y)*.04,2,'#ffb02e',.7) if z<.3 then dot(x0,y0,5,'#fff3b0') end end end end,
  ball=function(q,p) if p<.62 then local z=p/.62 local x,y=q.x+(q.u-q.x)*z,q.y-16+(q.w-q.y+16)*z-30*4*z*(1-z)*.6 dot(x,y,7,A.INK) dot(x-1,y-1,3,'#8c96b8') for t=1,4 do dot(x-(q.u-q.x)*.03*t,y+t,3,'#ff8f2b',.8-t*.17) end else boom(q.u,q.w,(p-.62)/.38,26) if not q.b then q.b=true G.shake=max(G.shake,2.5) end end end,
  fire=function(q,p) if p<.75 then local z=p/.75 local x,y=q.x+(q.u-q.x)*z,q.y-24+(q.w-q.y+20)*z-24*4*z*(1-z)*.5 for t=5,0,-1 do dot(x-(q.u-q.x)*.022*t,y+t,6-t,t>3 and '#ff5a2e' or t>1 and '#ff8f2b' or '#fff3b0') end else boom(q.u,q.w,(p-.75)*4,12) end end,
  slash=function(q,p) for j=0,15 do local a=-2.4+j*.2+p*1.8 local w=j>4 and j<12 and 4 or 2 dot(q.u+cos(a)*(18+p*6),q.w-4+sin(a)*(14+p*4),w,j%2==0 and '#fff6d0' or '#ffd23f',1-p*.6) end end,
  spark=function(q,p) for j=1,3 do local x,y=q.u+rn(q.s+j)*30-15,q.w-46 for t=0,8 do local z=y+t*6 dot(x+rn(q.s+j*9+t+floor(p*4)*3)*9-4,z,t%2==0 and 3 or 2,'#ffe169',1-p) end end end,
  thrust=function(q,p) for j=1,min(6,q.n) do local s=q.s+j*7 local a=rn(s)*6.28 dot(q.u+rn(s+1)*26-13+cos(a)*p*7,q.w-4+rn(s+2)*16-8+sin(a)*p*5,3-floor(p*2.9),q.g and '#ffe169' or '#ffffff',1-p*.5) end end}
local FX={
  shot=function(q,p) SHOT[q.k](q,p) end,
  relay=function(q,p) if p<0 then return end local h=min(1,p*4) for j=1,q.k do local a=q.x+(j-(q.k+1)/2)*10 for s=0,6 do local z=s/6 dot(a+sin(p*20+s+j)*2,q.y-20-z*46*h,round((1-z)*7*(1-p))+1,s<2 and '#fff3b0' or s<4 and '#ffc93d' or '#ff8f2b',1-p*.6) end end ring(q.x,q.y+4,100*p,60*p,'#ffd98a',3,1-p) end,
  shout=function(q,p) local z=min(1,p*8) txt(q.n,q.x,q.y-56-z*10,'#ffe9b0',24,p>.7 and (1-p)/.3 or 1) end,
  puff=function(q,p) lg.setColor(1,1,1,1-p) A.put('x_smoke'..min(3,floor(p*4)),q.x,q.y-p*10,.7) end,
  smoke=function(q,p) lg.setColor(.9,.88,.95,.8*(1-p)) A.put('x_smoke'..min(3,floor(p*4)),q.x,q.y-p*16) end,
  bolt=function(q,p) local x=q.x for y=q.y,-10,-9 do local nx=x+rn(y+floor(p*3)*31+q.x)*18-9 A.col(p<.5 and '#ffffff' or '#ffe169',1-p*.7) lg.setLineWidth(p<.4 and 5 or 3) lg.line(x,y,nx,y-9) x=nx end lg.setLineWidth(1) boom(q.x,q.y,p,16) end,
  coin=function(q,p) local e=p*p lg.setColor(1,1,1) A.put('coin',q.x+(B.W*.45-q.x)*e,q.y+8-sin(p*3)*28-(q.y+30)*e,.5) end,
  orb=function(q,p) local e=p*p*p local x,y=q.x+(B.W/2-q.x)*e+sin(p*6+q.x)*14*(1-p),q.y+(10-q.y)*e dot(x,y,6,'#4fd0c0') dot(x-1,y-1,3,'#e8fffb') end,
  dmg=function(q,p) txt(q.n,q.x,q.y-24-p*18,q.cr and '#ff8a5c' or q.n>60 and '#ffe169' or '#ffffff',q.cr and 24 or 12) end,
  hit=function(q) for j=0,4 do local a=j*1.26 dot(q.x+cos(a)*(1-q.l)*9,q.y-6+sin(a)*(1-q.l)*7,3,j%2==0 and '#ff5a4d' or '#ffd0a0',q.l) end end,
  toss=function(q,p) local e=min(1,p*2.2)
    if p<.45 then local x,y=q.sx+(q.x-q.sx)*e,q.sy+(q.y-q.sy)*e-sin(e*3.14)*70 for t=6,0,-1 do dot(x-(q.x-q.sx)*.018*t,y+t*2*(2*e-1)*-1,15-t*2,t>4 and '#b8342c' or t>2 and '#ff5a2e' or t>0 and '#ff8f2b' or '#fff3b0') end
    else if not q.b then q.b=true G.shake=max(G.shake,7) flash=max(flash,.5) end boom(q.x,q.y,(p-.45)/.55,46) boom(q.x,q.y,min(1,(p-.45)*2.4),24) end end,
  up=function(q,p) local b,h=q.big,q.big and 170 or 80 local w=round((b and 48 or 26)*sin(q.l*3.1)) rect(round(q.x-w/2),round(q.y+14-h),max(0,w),h,'#fff0a0',.5*q.l) ring(q.x,q.y+10,(b and 74 or 34)*p,(b and 34 or 16)*p,'#ffd23f',3)
    if q.l>.2 then lg.setColor(1,1,1) for j=0,b and 15 or 6 do local a,d=j*2.4,(b and 62 or 30)*(.3+p) A.at('m_star',q.x+cos(a)*d-4,q.y+sin(a)*d*.6-p*48-4) end end end}
local function blast(q,p) local u=q.t=='ult' ring(q.x,q.y,(u and 240 or 40)*p,(u and 200 or 28)*p,u and '#ffb52e' or '#7a5fc0',u and 6 or 3,1-p*.5) end

------------------------------------------------------------ 부대, 시설, 요괴
local function light(x,y,r,c,al) A.col(c,al) lg.draw(A.glow,(x-r)/4,(y-r)/4,0,r/128,r/128) end
local LQ={} -- 이번 장면의 불빛
local function lamp(x,y,r,c,al) LQ[#LQ+1]={x,y,r,c,al} end
local EM={} -- 어둠을 덮은 뒤 그릴 빛나는 것
local function flames(k,x,y,t,sz) if G.N and G.N.dim then return end for j,f in ipairs(FIRES[k] or {}) do local s=f[3]
  EM[#EM+1]=function() lg.setColor(1,1,1) A.put(s..floor(t*9+j*1.7+x)%4,x+f[1],y+f[2]) for q=0,1 do local p=(t*.7+q/2+j*.31+x*.01)%1 dot(x+f[1]+sin(t*3+q*2+j)*5*p,y+f[2]-14-p*30,p<.5 and 2 or 1,p<.6 and '#ffd98a' or '#ff8f2b',1-p) end end
  lamp(x+f[1],y+f[2]-6,(s=='f_x' and 60 or s=='f_l' and 48 or 34)+rn(floor(t*8)+j)*4,'#ffb060',.7) end end
local BANNER={archer='#3fb0a5',spear='#e0523f',monk='#f0a02e'}
local function cloth(x,y,c,t) rect(x,y-30,2,30,'#6d4530') dot(x+1,y-31,3,'#ffd257') for q=0,11 do local w=round(sin(t*5-q*.5+x)*q*.14) rect(x+2+q,y-29+w,1,9,c) rect(x+2+q,y-29+w,1,1,'#ffffff',.35) end rect(x+5,y-27,4,4,'#fff3c4') end
local function losses(key,n,x,y,L) local b=shown[key] if b and n<b then for q=n+1,min(b,n+6) do local p=L[(q-1)%#L+1] puff(x+p[1],y+p[2]) end end shown[key]=n end
local function drawUnit(o,i,x,y,t,al)
  local S,N=G.S,G.N local hero=o.k=='hero' local br=hero and '' or o.br or '' local n=drawn(E.menNow(S,o)) local kind=o.k
  if hero then kind='mob' n=min(12,n) elseif o.k=='spear' and br:sub(1,1)=='b' and br~='bb' then kind='horse' n=ceil(n*.55) elseif o.k=='monk' then kind='monk' elseif o.k=='archer' then kind='archer' end
  local d=baseDir(i) local L=form(kind,n,d) local a=d*pi/6 local cx,cy=cos(a),sin(a)*.66 local flip=cos(a)<-.1 local since=G.time-(shotAt[i] or -9)
  losses('u'..i,n,x,y,L)
  local melee=E.UO(S,o).melee local push=melee and N and max(0,1-since/.9)*(kind=='horse' and 16 or 11) or 0 -- 앞으로 밀고 나간다
  local key=hero and 'u_'..S.hero.id or 'u_'..o.k..(br~='' and '@'..br or '')
  local kf=KF[key] for k,p in ipairs(L) do local lag=rn(k*7+i)*.14 local f=since>lag and since<.3+lag and 2 or N and since<1.2 and floor(t*8+k)%2 or floor(t*1.6+rn(k*3+i)*2)%2
    local hop=N and N.buff>0 and round(abs(sin(t*9+k))*3) or 0 local gx,gy=x+p[1]+cx*push,y+p[2]+cy*push+4 lg.setColor(0,0,0,.2*al) A.rect(floor(gx-4),floor(gy-1),8,2) lg.setColor(1,1,1,al) A.man(kf[f],gx,gy-hop,flip) end
  if hero then -- 주인공은 부대 가운데에 크게
    local T=E.heroT(S) ring(x,y+8,16,7,floor(t*3)%2==0 and '#ffd23f' or '#fff3a6',2) lg.setColor(1,1,1,al) A.man(A.faceId(S.hero.id,T,S.hero.br)..(floor(t*2)%2==1 and '/1' or ''),x+cx*push,y+11-(since<.25 and 4 or 0),flip)
    if T>1 then lamp(x,y-8,46,'#ffdc78',.5) else lamp(x,y-8,30,'#ffcf90',.4) end
  elseif (o.pr or 0)>0 then lg.setColor(1,1,1,al) A.man(o.k..'@'..br..(floor(t*2+i)%2==1 and '/1' or ''),x-cx*9,y+8-cy*9-(since<.2 and 2 or 0),flip) end
  if al==1 then cloth(round(x-cx*17-(flip and -5 or 5)),round(y-cy*17+4),hero and '#ffb52e' or BANNER[o.k],t+i) end
  if N and N.buff>0 then ring(x,y+4,25,13,'#ff5a4d',2) end
  if N and N.net.lit[i] then local a=melee and (N.sg[3]>0 and '#ff5a4d') or not melee and (N.sg[2]>0 and '#ffd23f') or N.sg[1]>0 and '#6fd0ff' if a then ring(x,y+5,24+sin(t*8)*2,12,a,2,.8) end end
  if N and N.amb>0 then ring(x,y+4,27,14,'#ffffff',2,.7) end
end
local WORK={lumber='u_wood',farm='u_farmer'}
local function drawPiece(o,i,x,y,t,nt)
  local S,N=G.S,G.N local u=E.isU(o.k) local off=not nt.live[i] or (o.off or 0)>0 local al=nt.lit[i] and 1 or .6
  if u then drawUnit(o,i,x,y,t,al) else
    local k=o.k..((o.br or '')~='' and '@'..o.br or '') lg.setColor(0,0,0,.2*al) A.oval(x+2,y+12,26,8) lg.setColor(1,1,1,al) A.put(k,x,y+15)
    if o.k~='beacon' and o.k~='wall' then local s=G.time-(shotAt[i] or -9) if o.k=='cannon' and s<.2 then lg.setColor(1,.95,.7,.6) A.put(k,x,y+15) end end
    if o.k=='beacon' and off then for q=0,2 do local p=(t*.4+q/3)%1 lg.setColor(1,1,1,.7*(1-p)) A.put('x_smoke'..min(3,floor(p*4)),x+sin(t+q*2)*4,y-24-p*26,.7) end elseif nt.lit[i] then flames(k,x,y+15,t) end
    if WORK[o.k] and not N and nt.lit[i] then for q=0,1 do local p=sin(t*.6+q*2.6+i) local wx=x+p*22 lg.setColor(1,1,1) A.man(WORK[o.k]..'#'..floor(t*5+q)%2,wx,y+19+q*2,cos(t*.6+q*2.6+i)<0) end end
  end
end
local function badge(o,i,x,y) -- 병력 숫자와 단
  local S=G.S local u=E.isU(o.k) if u then
    local n,m=E.menNow(S,o),E.men(S,o) local s=tostring(n) local w=#s*7+8 rect(x-w/2,y+15,w,12,A.INK,.85) txt(s,x+1,y+21,n<m*.5 and '#ff8a5c' or o.sz and o.sz>0 and '#ffe169' or '#ffffff')
    for q=1,o.pr or 0 do lg.setColor(1,1,1) A.at('m_star',x+w/2-5+q*9,y+16) end
    if n<m then rect(x-w/2,y+27,w,2,'#5b4a68') rect(x-w/2,y+27,round(w*n/m),2,n>m*.5 and '#7be05f' or '#ffb52e') end
  else local lv,mx=(o.lv or 1)-1,E.hpOf(S,o) for q=0,lv-1 do lg.setColor(1,1,1) A.put(E.tier(o.lv)>0 and 'm_dot1' or 'm_dot0',x-lv*4+q*8+4,y+22,2) end if o.hp<mx-.5 then bar(x,y+21,o.hp/mx,34) end end
  if G.phase=='day' and (E.canUp(S,i) or E.canPro(S,i) or o.k=='hero' and E.heroPend(S)) then lg.setColor(1,1,1) A.put('m_up',x+18,y-10+round(sin(G.time*4)*2),.8) end
  if o.ch then lg.setColor(1,1,1) A.at('m_star',x+12,y-32) end
end
local function epos(e) local a,b=XY(e.c) if e.nx>0 then local c,d=XY(e.nx) return a+(c-a)*e.p,b+(d-b)*e.p,c-a,d-b end return a,b end
-- 돌아온 원귀: 지난 판에 잃은 부대의 모습 그대로, 푸른빛을 띠고 온다
local function drawGhost(e,x,y,t)
  local g=G.S.ghosts[e.gh] or {k='spear',br='',pr=0} local n=max(2,ceil(12*e.hp/e.mx)) local dx=e.nx>0 and XY(e.nx)-XY(e.c) or 0 if dx~=0 then bdir[e.id]=dx end dx=bdir[e.id] or 0
  local L=form(g.k=='monk' and 'monk' or g.k,12,dx<0 and 6 or 0) losses('e'..e.id,n,x,y,L) local k='u_'..g.k..(g.br~='' and '@'..g.br or '')
  for q=1,n do local p=L[(q*5-1)%#L+1] lg.setColor(.45,.75,1,.85) A.man(k..'#'..(e.cd>.65 and e.nx==0 and 2 or floor(t*5+q)%2),x+p[1],y+p[2]+2-round(abs(sin(t*2+q))*3),dx<0) end
  if g.pr>0 then lg.setColor(.55,.85,1,.9) A.man(g.k..'@'..g.br,x,y+6-round(sin(t*2)*2),dx<0) end cloth(x-14,y+2,'#7fb0ff',t) lamp(x,y,44,'#80b0ff',.8)
  EM[#EM+1]=function() for q=0,3 do local p=(t*.5+q/4)%1 dot(x+sin(t*2+q*2)*18,y-p*34,3,'#a8d8ff',1-p) end if g.nm then txt(g.nm,x,y-40,'#c8e6ff') end bar(x,y+14,e.hp/e.mx,34,'#7fb0ff') end
end
local function drawEnemy(e,x,y,t,nt,few)
  if e.k=='ghost' then return drawGhost(e,x,y,t) end
  local S,T=G.S,C.enemy[e.k] local al=e.k=='spirit' and not e.big and not E.seen(S) and not nt.lit[e.c] and .4 or 1
  local base=T.boss and 12 or e.big and 6 or (few or G.lite) and 6 or 9 local n=max(1,ceil(base*e.hp/e.mx)) local ty=T.boss and (T.ty or 'spirit') or e.k local L=form('mob',base,0)
  local dx=0 if e.nx>0 then dx=XY(e.nx)-XY(e.c) bdir[e.id]=dx elseif e.g>0 then local a,b=XY(e.g) dx=a-x bdir[e.id]=dx x,y=x+(a-x)*.24,y+(b-y)*.24 else dx=bdir[e.id] or 0 end
  if T.fl or ty=='fly' then y=y-10 end local flip=dx<0 local frozen=G.N.stun>0 or e.st>0
  if e.gold then EM[#EM+1]=function() lg.setBlendMode('add') A.light(x,y-4,26,'#ffd23c',.5) lg.setBlendMode('alpha') end lamp(x,y,30,'#ffd23c',.8) end
  losses('e'..e.id,n,x,y,L) if al==1 then lamp(x,y-2,e.big and 52 or 34,'#ffb0d0',.62) else lamp(x,y,26,'#a0c0ff',.25) end -- 어둠 속에서도 윤곽은 보이게
  local kf,tt,m=KF['e_'..ty],frozen and 0 or t,T.boss and 1.5 or 1 for k=1,n do local p=L[(k*5-1)%#L+1] local j=k*11+e.id local hop=round(abs(sin(tt*(e.k=='fast' and 11 or 7)+j))*(ty=='fly' and 5 or 3)) local wx=x+p[1]*m+sin(tt*1.3+j)*2 local wy=y+p[2]*m+4
    lg.setColor(0,0,0,.25*al) A.rect(floor(wx-5),floor(wy+(ty=='fly' and 9 or -1)),10,2) if e.gold then lg.setColor(1,.85,.35,al) elseif frozen then lg.setColor(.6,.8,1,al) else lg.setColor(1,1,1,al) end
    A.man(kf[frozen and 0 or e.cd>.65 and e.g+0>=0 and e.nx==0 and 2 or floor(tt*7+j)%2],wx,wy-hop,flip) end
  if T.boss and e.ph then lamp(x,y-20,90,'#ff4040',.6) for q=0,5 do local z=(t*.8+q/6)%1 local a=q*1.05+t EM[#EM+1]=function() dot(x+cos(a)*34*(1-z*.4),y+6-z*70,4-floor(z*3),q%2==0 and '#ff5a4d' or '#c060ff',1-z) end end end
  if T.boss or e.big then lg.setColor(0,0,0,.3) A.oval(x,y+8,T.boss and 38 or 20,T.boss and 12 or 7) lg.setColor(1,1,1,al) if e.sl>0 then lg.setColor(.7,.9,1,al) end local s=T.boss and 1 or .85 A.man(e.k..(floor(t*3+e.id)%2==1 and '/1' or ''),x,y+10-round(abs(sin(t*3+e.id))*(T.boss and 5 or 3)),dx>0 and T.boss,s) if T.boss then lamp(x,y-30,70,'#c060ff',.35) end end
  if e.loot then lg.setColor(1,1,1) A.put(e.loot[1],x,y-26,.7) end if frozen then EM[#EM+1]=function() txt('!',x+12,y-26,'#ffe169',24) end end
  if e.hp<e.mx or T.boss or e.big then EM[#EM+1]=function() bar(x,y+(T.boss and 18 or 13),e.hp/e.mx,T.boss and 64 or e.big and 38 or 24,'#ff5a4d') end end
end
local MK={t=0}
local function marks(f,nt)
  local S,merge=G.S,G.moving and G.merging if G.phase~='day' then return end local k=G.tool
  if merge then for i=1,N91 do local x,y=XY(i) if E.canAbsorb(S,G.moving,i) then A.cell(x,y,'#ffe169',.5+f*.2) A.edge(x,y,'#38b56b') elseif i~=G.moving then A.cell(x,y,'#2b2560',.5) end end
  elseif k or G.moving then local id=(k or '')..'/'..(G.moving or 0)..'/'..S.cmd..'/'..S.wood..'/'..S.food..'/'..S.day
    if MK.id~=id or G.time-MK.t>.5 or G.time<MK.t then MK={id=id,t=G.time} for i=1,N91 do
      local ok if G.moving then ok=E.canMove(S,G.moving,i) else ok=E.can(S,k,i,nt) end
      if ok then local s,c if not G.moving then if C.build[k] and C.build[k].out then s,c='+'..E.round(E.yieldAt(S,k,i,nt)),'#ffffff'
          elseif k=='beacon' then local n=0 for j=1,N91 do if E.D[i][j]<=C.light and not nt.lit[j] then n=n+1 end end s,c='+'..n,'#ffe169' end end MK[#MK+1]={i,s,c} end end end
    for q=1,#MK do local m=MK[q] local x,y=XY(m[1]) A.cell(x,y,'#fffbe0',.42+f*.12) A.edge(x,y,'#ff7a4d') if m[2] then txt(m[2],x,y,m[3]) end end end
  if G.sel and not merge then local o,x,y=S.occ[G.sel],XY(G.sel)
    if o and (E.isU(o.k) or o.k=='cannon' or E.gun(S,o)>0) then local r=E.range(S,o,G.sel) for i=1,N91 do if E.D[G.sel][i]<=r and i~=G.sel then local a,b=XY(i) A.cell(a,b,'#ffffff',.24) end end end A.edge(x,y,'#ffffff') end
end
-- 장마다 다른 날씨
local WX={{'#ffffff',30,9,1.5},{'#a6d06a',26,16,2},{'#e8d8a0',60,6,1},{'#cfe6ff',-40,190,1},{'#ffb8d2',24,14,2},{'#c9b0ff',-10,-14,1}}
local function weather(t) local c=WX[G.S.ch] for j=1,G.S.ch==4 and 46 or 26 do local x,y=(rn(j*7)*B.W+t*c[2]*(.6+rn(j)))%B.W,(rn(j*11)*B.H+t*c[3]*(.6+rn(j*5)))%B.H
  if G.S.ch==4 then rect(x,y,1,9,c[1],.5) elseif G.S.ch==5 then lg.setColor(1,1,1,.9) A.spin('x_petal',x,y+sin(t*2+j)*6,t+j) else dot(x+sin(t*1.4+j)*8,y,2,c[1],.7) end end end
local FOG,LAMPS,fogT,fogN,lampK
local function sput(sb,k,x,y,s) local q=A.q[k] local w,h=A.anchor(k) s=s or 1 sb:add(q,floor(x-w*s+.5),floor(y-h*s+.5),0,s,s) end
function veil(nt,t)
  local n=floor(t*8) if fogT==n and fogN==nt then return end fogT,fogN=n,nt if not FOG then FOG=lg.newSpriteBatch(A.img,800,'dynamic') end FOG:clear()
  FOG:setColor(1,1,1,.8) for _,i in ipairs(SEA) do local x,y=XY(i) sput(FOG,'g_sea'..floor(t*1.5+i)%3,x,y) end
  local c=A.hex'#2b2560' for i=1,N91 do if not nt.lit[i] then local x,y=XY(i) FOG:setColor(c[1],c[2],c[3],.34) sput(FOG,'hex',x,y) FOG:setColor(.42,.38,.66,.34) for q=0,G.lite and -1 or 1 do sput(FOG,'x_cloud',x+sin(t*.4+i+q*3)*9,y+q*16-4,.8) end end end
  c=A.hex'#ffd98a' FOG:setColor(c[1],c[2],c[3],.12) for i=1,N91 do if nt.lit[i] and G.S.terr[i]~='sea' then local x,y=XY(i) for _,j in ipairs(E.NB[i]) do if not nt.lit[j] then sput(FOG,'hexedge',x,y) end end end end
end
function lamps(nt,f) -- 칸과 봉수대의 불빛
  if not LAMPS then LAMPS=lg.newSpriteBatch(A.glow,200,'dynamic') end LAMPS:clear()
  local function add(x,y,r,c,al) c=A.hex(c) LAMPS:setColor(c[1],c[2],c[3],al) LAMPS:add((x-r)/4,(y-r)/4,0,r/128,r/128) end
  for i=1,N91 do if nt.lit[i] then local x,y=XY(i) add(x,y,46,'#b08a68',.2) end end for b in pairs(nt.live) do local x,y=XY(b) add(x,y,96+(E.lightOf(G.S,b)-2)*42+f*2,'#ffa860',.5) end
end
local owe=0
function B.draw(dt)
  owe=owe+dt if G.mod and B.drawnFor==G.S and owe<.2 then return B.blit() end -- 창이 덮고 있을 때는 뒤의 지도를 가끔만 그린다
  B.drawnFor=G.S B.render(owe) owe=0 B.blit()
end
function B.render(dt)
  local S,N,t=G.S,G.N,G.time if not S or not B.lo then return end if not B.base then bake() end LQ,EM={},{}
  if not N then shown={} end if B.hist~=S.day then B.hist=S.day facing={} end
  local f=floor(t*4)%2 local nt=N and N.net or E.net(S) local night=G.phase=='night' or G.phase=='dusk'
  G.dark=G.dark+((night and 1 or 0)-G.dark)*min(1,.05*dt*60) flash=max(0,flash-dt*3) local dk=G.dark
  lg.push('all') lg.reset() lg.setCanvas(B.lo) lg.clear(A.hex(G.phase=='day' and '#8ecdf0' or '#8ecdf0'))
  for j=0,13 do lg.setColor(1,1,1,.55) A.put('x_cloud',(rn(j*3)*B.W+t*(4+rn(j)*7))%(B.W+90)-45,rn(j*5+1)*B.H,j%3==0 and 2 or 1) end -- 구름바다 위에 뜬 땅
  if G.shake>.4 then lg.translate(round((math.random()-.5)*G.shake),round((math.random()-.5)*G.shake)) G.shake=G.shake*.86^(dt*60) end
  lg.setColor(1,1,1) lg.setBlendMode('alpha','premultiplied') lg.draw(B.base) lg.setBlendMode('alpha')
  veil(nt,t) lg.setColor(1,1,1) lg.draw(FOG)
  marks(f,nt)
  for _,l in ipairs(nt.links) do local on=nt.live[l[1]] and nt.live[l[2]] local x,y=XY(l[1]) local u,v=XY(l[2]) local n=round(sqrt((u-x)^2+(v-y)^2)/11)
    for i=1,n-1 do local p=(i+(on and t*1.4%1 or 0))/n local a,b=round(x+(u-x)*p),round(y+(v-y)*p)+8 rect(a-2,b-1,6,5,A.INK,.7) rect(a-1,b,4,3,on and (i%2==1 and '#ffd23f' or '#ff8f2b') or '#8c84a0') if on and i%3==0 then lamp(a,b,12,'#ffb060',.5) end end end
  local now=t for q=#B.stuck,1,-1 do local s=B.stuck[q] if s[3]<now then table.remove(B.stuck,q) else lg.setColor(1,1,1,min(1,(s[3]-now)*3)) A.spin('x_stuck',s[1],s[2],s[4]*.8-.4) end end
  local L,hx,hy={},XY(E.HQ)
  L[1]={hy,function() local k='hq'..(S.hqBr~='' and '@'..S.hqBr or '') lg.setColor(0,0,0,.22) A.oval(hx,hy+15,32,9) lg.setColor(1,1,1) A.put(k,hx,hy+19) flames(k,hx,hy+19,t) end}
  local few=N and #N.en>16
  for i=1,N91 do local o=S.occ[i] if o then local x,y=XY(i) L[#L+1]={y,function() drawPiece(o,i,x,y,t,nt) end} end end
  if N then for _,e in ipairs(N.en) do local x,y=epos(e) L[#L+1]={y,function() drawEnemy(e,x,y,t,nt,few) end}
    if C.enemy[e.k].boss and not N.ann then N.ann=true G.banner={t=t,k=e.k,a=C.enemy[e.k].n,b='우두머리가 나타났다'} G.shake=14 X.play'drum' end end end
  E.sort(L,function(a,b) return a[1]<b[1] end) for _,l in ipairs(L) do l[2]() end
  if dk>.02 or S.ch==6 then -- 밤: 불빛이 닿는 곳만 드러난다
    lg.setCanvas(B.lm) lg.origin() local fl=flash*.7 local dm=N and N.dim if dm then fl=-.14 end lg.clear(1-dk*(.64-fl),1-dk*(.66-fl),1-dk*(.34-fl*.6),1)
    if dk>.02 and not dm then lg.setBlendMode('add') local lk=f+floor(t*8)*2 if lampK~=lk or B.lampN~=nt then lampK,B.lampN=lk,nt lamps(nt,f) end lg.setColor(1,1,1,dk) lg.draw(LAMPS)
      for _,l in ipairs(LQ) do light(l[1],l[2],l[3],l[4],l[5]*dk) end
      for _,q in ipairs(G.fx) do if q.t=='toss' or q.t=='bolt' then light(q.x,q.y,130,'#ffc080',q.l*dk) elseif q.t=='shot' and (q.k=='fire' or q.k=='ball' or q.k=='rocket') then local p=1-q.l light(q.x+(q.u-q.x)*p,q.y+(q.w-q.y)*p,44,'#ffb060',.8*dk) end end end
    lg.setBlendMode('alpha') lg.setCanvas(B.lo) lg.setColor(1,1,1) lg.setBlendMode('multiply','premultiplied') lg.draw(B.lm,0,0,0,4,4) lg.setBlendMode('alpha') end
  for _,e in ipairs(EM) do e() end
  if not G.lite then weather(t) end
  local kept={} for _,q in ipairs(G.fx) do q.l=q.l-q.v*dt*60*(N and G.speed>1 and 1.4 or 1) if q.l>0 then kept[#kept+1]=q local fn=(FX[q.t] or blast) if q.l<=1 then fn(q,1-q.l) end end end G.fx=kept
  for i=1,N91 do local o=S.occ[i] if o then local x,y=XY(i) badge(o,i,x,y) end end
  if G.phase=='day' and E.canUp(S,E.HQ) then lg.setColor(1,1,1) A.put('m_up',hx+26,hy-20,.8) end if S.hq<E.hqMax(S) then bar(hx,hy+26,S.hq/E.hqMax(S),48) end
  if G.phase=='day' and G.moving and G.merging then for i=1,N91 do if E.canAbsorb(S,G.moving,i) then local x,y=XY(i) txt(E.men(S,S.occ[i])..'→'..E.men(S,E.merged(S.occ[G.moving],S.occ[i]))..'명',x,y-30,'#ffe169') end end local x,y=XY(G.moving) A.edge(x,y,'#ff5a4d') end
  lg.setColor(1,1,1) for _,s in ipairs(S.plans[S.day].sides) do local a,r=s*pi/3,226+sin(t*4)*4 A.put('arrow'..s,max(26,min(B.W-26,ox+cos(a)*r)),max(26,min(B.H-26,oy+sin(a)*r))) end
  if N and N.combo>=5 then txt(N.combo..'연참',B.W-46,B.H*.2,N.combo>=20 and '#ff8a5c' or N.combo>=10 and '#ffe169' or '#ffffff',24) end
  flushText() lg.pop()
end
function B.blit()
  lg.setColor(1,1,1) lg.setScissor(B.x,B.y,B.w,B.h) lg.setBlendMode('alpha','premultiplied') local z=B.K*cam.z
  lg.draw(B.lo,floor(B.x+B.w/2+cam.x-B.W*z/2),floor(B.y+B.h/2+cam.y-B.H*z/2),0,z,z) lg.setBlendMode('alpha') lg.setScissor()
end
-- 누른 자리(실제 화소)의 칸 번호
function B.pick(px,py) local z=B.K*cam.z local x,y,b,bd=(px-(B.x+B.w/2+cam.x-B.W*z/2))/z,(py-(B.y+B.h/2+cam.y-B.H*z/2))/z,nil,30
  for i=1,N91 do local a,c=XY(i) local d=sqrt((a-x)^2+(c-y)^2) if d<bd then bd=d b=i end end return b end
return B
