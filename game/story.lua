-- 이야기: 움직이는 도트 장면과 한 줄씩 나타나는 글. 첫 실행과 새 장에서 나온다
local G,E,U,A,X,data=require'game.state',require'game.engine',require'game.ui',require'game.art',require'game.sound',require'game.data'
local FIRES=require'game.fires'
local lg,floor,sin,cos,max,min,abs=love.graphics,math.floor,math.sin,math.cos,math.max,math.min,math.abs
local T={} local cv,W,H=nil,240,240
local function rn(n) local x=sin(n*127.1+311.7)*43758.5453 return x-floor(x) end
local function R(x,y,w,h,c,al) A.col(c,al) lg.rectangle('fill',floor(x),floor(y),floor(w),floor(h)) end
local function glow(x,y,r,c,al) lg.setBlendMode('add') A.light(x,y,r,c,al) lg.setBlendMode('alpha') end
local function sky(cs) local n=#cs for i,c in ipairs(cs) do R(0,(i-1)*H*.72/n,W,H*.72/n+1,c) end R(0,H*.72,W,H,cs[n]) end
local function stars(t,n,al) for i=1,n or 50 do local b=.5+.5*sin(t*2+i) R(rn(i)*W,rn(i*3)*H*.5,rn(i*7)<.2 and 2 or 1,rn(i*7)<.2 and 2 or 1,'#fff6d6',(al or 1)*b) end end
local function ridge(y,a,s,c,x0) A.col(c) for x=0,W do local v=y-abs(sin((x+(x0 or 0))/s))*a-abs(sin((x+(x0 or 0))/s*2.7+1))*a*.25 lg.rectangle('fill',x,floor(v),1,H) end return function(x) return y-abs(sin((x+(x0 or 0))/s))*a-abs(sin((x+(x0 or 0))/s*2.7+1))*a*.25 end end
local function spr(k,x,y,s,al,flip) lg.setColor(1,1,1,al or 1) A.man(k,x,y,flip,s) end
local function fire(k,x,y,t,s) for _,f in ipairs(FIRES[k] or {}) do glow(x+f[1],y+f[2],f[3]=='f_x' and 50 or 34,'#ff8a36',.3) lg.setColor(1,1,1) A.man(f[3]..floor(t*9+x)%4,x+f[1],y+f[2]) for q=0,2 do local p=(t*.5+q/3)%1 R(x+f[1]+sin(t*3+q)*5*p,y+f[2]-12-p*34,1,1,'#ffd98a',1-p) end end end
local function beacon(x,y,t,on,k) k=k or 'beacon' spr(k,x,y) if on then fire(k,x,y,t) else for q=0,2 do local p=(t*.3+q/3)%1 lg.setColor(1,1,1,.35*(1-p)) A.put('x_smoke'..min(3,floor(p*4)),x+sin(t+q)*3,y-22-p*22,.6) end end end
local function eyes(x,y,s,t,al) for _,m in ipairs{-1,1} do R(x+m*s*1.5-s*.6,y,s*1.2,s*.85*(sin(t*1.1)>-.96 and 1 or .15),'#ffe169',al) R(x+m*s*1.5-s*.18+sin(t*.7)*s*.2,y+s*.12,s*.4,s*.62*(sin(t*1.1)>-.96 and 1 or 0),'#ff3d3d',al) end end
local function dark(x,y,r,t,al) A.col('#150f30',al) lg.ellipse('fill',x,y,r*1.15,r) for i=0,11 do local a=i*.571+3 lg.ellipse('fill',x+cos(a)*r*1.05,y+sin(a)*r*.9+sin(t*1.3+i)*4,r*.34,r*.3) end lg.polygon('fill',x-r*.8,y-r*.4,x-r*.62,y-r*1.55,x-r*.3,y-r*.8) lg.polygon('fill',x+r*.8,y-r*.4,x+r*.62,y-r*1.55,x+r*.3,y-r*.8) end
local function crowd(key,n,x0,x1,y0,y1,t,v,flip) local L={} for i=1,n do L[i]={rn(i*3),rn(i*5),i} end table.sort(L,function(a,b) return a[2]<b[2] end) for _,p in ipairs(L) do local x=x0+(p[1]*(x1-x0)+t*v*(.8+rn(p[3])*.4))%(x1-x0) local y=y0+p[2]*(y1-y0) spr((type(key)=='table' and key[p[3]%#key+1] or key)..'#'..floor(t*6+p[3])%2,x,y-floor(abs(sin(t*7+p[3]))*2),1,1,flip) end end
local NIGHT,DUSK,DAWN,BLOOD={'#141036','#1f1a4e','#2f2668','#4a3a86','#6b52a0'},{'#2a2260','#54408e','#9a5a98','#e0806a','#ffc07a'},{'#4a5aa8','#8a8ad0','#e0a0b8','#ffc890','#ffe8b0'},{'#1a0c22','#3a1230','#6a1c34','#a8402e','#e07a3a'}
local S={}
S.fires=function(t) sky(NIGHT) stars(t) A.col'#fff3c4' lg.circle('fill',190,40,15) A.col'#1f1a4e' lg.circle('fill',183,36,14) local a=ridge(120,34,46,'#2a2460') local b=ridge(158,30,38,'#26345e',60) local c=ridge(206,34,52,'#1f4a50',20)
  local P={{214,a},{172,a},{128,a},{84,a},{44,a},{60,b},{118,b},{176,b},{140,c},{58,c}} for i,p in ipairs(P) do local on=t>1+i*.55 beacon(p[1],p[2](p[1])+5,t,on,i==10 and 'beacon@aa' or 'beacon') if on and t<1.5+i*.55 then glow(p[1],p[2](p[1])-20,70*(1.5+i*.55-t)*2,'#ffd98a',1) end end end
S.fleet=function(t) sky(DAWN) A.col'#fff0c0' lg.circle('fill',120,96,20) glow(120,96,70,'#ff9a50',.35) R(0,104,W,H,'#35506e') for i=1,60 do local y=106+rn(i)*130 R((rn(i*3)*W+t*(4+y*.05))%W,y,6+rn(i)*10,1,'#8ab0c0',.5) end
  local L={} for i=1,34 do L[i]={rn(i*5)^1.6,rn(i*7),i} end table.sort(L,function(a,b) return a[1]<b[1] end) for _,p in ipairs(L) do local s=.35+p[1]*1.3 local x=(p[2]*(W+80)-40)+sin(t*.5+p[3])*3 local y=112+p[1]*96+sin(t*1.6+p[3])*2*s+max(0,7-t)*-2*p[1] lg.setColor(.35+p[1]*.65,.35+p[1]*.62,.48+p[1]*.5) A.man('x_ship',x,y,false,s) end for i=1,6 do lg.setColor(1,1,1,.3) A.put('x_cloud',(rn(i)*W+t*6)%(W+80)-40,100+i*5,2) end end
S.eyes=function(t) sky(NIGHT) stars(t,40,max(0,1-t/5)) local r=min(1,t/3.5) dark(120,150-r*62,30+r*32,t,1) if t>2 then eyes(120,78,11,t,min(1,t-2)) end local a=ridge(196,34,46,'#171236') local c=ridge(226,26,38,'#1b2c3a',40)
  for i,x in ipairs{28,74,120,166,212} do local on=t<2.6+i*.7 beacon(x,(i%2==0 and a or c)(x)+5,t,on) end end
S.horde=function(t) sky(BLOOD) dark(120,60,44,t,.5) eyes(120,48,8,t,.8) ridge(150,20,40,'#2a1230') for i,p in ipairs{{40,'lumber'},{96,'beacon'},{186,'lumber@a'},{146,'shrine'}} do spr(p[2],p[1],152,1) glow(p[1],136,46,'#ff6a2e',.8) lg.setColor(1,1,1) A.put('f_x'..floor(t*9+i)%4,p[1]-6,150) A.put('f_l'..floor(t*8+i)%4,p[1]+12,152) for q=0,3 do local z=(t*.25+q/4)%1 lg.setColor(.3,.2,.3,.6*(1-z)) A.put('x_smoke3',p[1]+z*20,130-z*70,1+z) end end
  R(0,152,W,H,'#3a2430') crowd({'e_spirit','e_fast','e_spirit','e_fast'},64,-20,W+20,160,236,t,-16,true) crowd('e_fly',14,-20,W+20,84,130,t,-26,true) end
S.ember=function(t) sky({'#0b0820','#0e0a28','#120d30','#171038','#1c1340'}) local b=.75+.25*sin(t*3) glow(120,170,150*b,'#ff8a3a',.55) lg.setColor(1,1,1) local k=A.fq['hangyeol0'][1] lg.draw(A.faces,k,40,60,0,1.25,1.25) R(0,60,W,160,'#0b0820',.42-.12*b) glow(120,206,60*b,'#ffb060',.9) lg.setColor(1,1,1) A.put('f_l'..floor(t*9)%4,120,222) A.put('f_s'..floor(t*8)%4,112,224) for q=0,9 do local p=(t*.3+q/10)%1 R(120+sin(t*2+q*2)*26*p,210-p*120,p<.5 and 2 or 1,p<.5 and 2 or 1,'#ffd98a',1-p) end R(0,222,W,20,'#0b0820') end
S.back=function(t) local p=(t*.16)%1 sky(t%6<3 and NIGHT or DUSK) for i=1,90 do local a,r=rn(i)*6.283-t*1.2,20+rn(i*3)*170 A.col('#fff6d6',.35+.6*rn(i*7)) lg.setLineWidth(1) lg.arc('line','open',120,120,r,a,a+.25+rn(i*5)*.4) end for q=0,40 do local a,r=q*.5-t*3,q*3 R(120+cos(a)*r,120+sin(a)*r,3,3,q%2==0 and '#ffb060' or '#ffe0a0',1-q/42) end glow(120,120,70+sin(t*4)*8,'#ff8030',.5) lg.setColor(1,1,1) A.put('f_x'..floor(t*9)%4,120,134) end
S.army=function(t) sky(DUSK) stars(t,16,.5) glow(120,120,120,'#ff9050',.22) local a=ridge(138,24,50,'#5a3a72') for _,x in ipairs{30,90,150,210} do beacon(x,a(x)+4,t,true) end R(0,146,W,H,'#4a6a4a') ridge(162,10,60,'#4f7a48') spr('hq@aa',120,176,1) fire('hq@aa',120,176,t)
  for r=0,2 do for i=0,17 do local z=i*7+(r%2)*3 spr('u_spear#0',4+z,196+r*9) spr('u_archer#0',240-z-4,196+r*9,1,1,true) end end for i=0,7 do spr('u_spear@ba#'..floor(t*5+i)%2,14+i*13,228) spr('u_monk#0',136+i*12,228,1,1,true) end
  for i,h in ipairs(data.HERO_IDS) do spr(h..'2'..(floor(t*2+i)%2==1 and '/1' or ''),66+i*22,218-(i%2)*3,1) end end
-- 표지: 산마루의 봉화, 어둑시니, 그리고 늘어선 군사
S.title=function(t) sky(NIGHT) stars(t) A.col'#fff3c4' lg.circle('fill',206,30,13) A.col'#1f1a4e' lg.circle('fill',200,27,12) dark(120,78,40,t,1) eyes(120,64,8,t,1) local a=ridge(122,28,40,'#35407a') beacon(26,a(26)+5,t,true) beacon(214,a(214)+5,t,true) beacon(176,a(176)+5,t,true) ridge(136,12,46,'#2f6a5a') spr('beacon@aa',42,146,1) fire('beacon@aa',42,146,t) for i=0,15 do spr('u_spear#0',74+i*8,140) spr('u_archer#0',78+i*8,147) end for i,h in ipairs(data.HERO_IDS) do spr(h..'0'..(floor(t*2+i)%2==1 and '/1' or ''),66+i*28,158) end end
S.chapter=function(t) local ch=T.ch local c=data.CH[ch] sky(ch==6 and NIGHT or ch>3 and BLOOD or DUSK) glow(120,110,130,ch==6 and '#8060ff' or '#ff9a5a',.4) ridge(150,20,44,ch==4 and '#2f5a80' or '#2a2450') local r=min(1,t/2.2) lg.setColor(1,1,1,r) local k=c.boss..(floor(t*3)%2==1 and '/1' or '') local w,h=A.size(c.boss) lg.setColor(.06,.03,.14,1-r*.75) A.man(k,120+(1-r)*60,166+sin(t*2)*2,false,1.3) lg.setColor(1,1,1,r) A.man(k,120+(1-r)*60,166+sin(t*2)*2,false,1.3) R(0,166,W,H,'#2a2036') crowd({'e_spirit','e_fast'},34,-20,W+20,170,204,t,-8,true) for i=0,28 do spr('u_spear#'..(t>2.6 and 2 or 0),i*9-4,226) end for i=0,28 do spr('u_archer#0',i*9,238) end end

local INTRO={{'fires','조선의 산마루에는 다섯 갈래 봉화가 있었다. 변방에 불이 오르면, 하룻밤 사이에 한양까지 닿았다.'},{'fleet','1592년 봄. 부산 앞바다가 배로 새까맣게 뒤덮였다.'},{'eyes','그러나 그날 밤, 봉화는 오르지 않았다. 요괴 어둑시니가 산마루의 불빛을 하나씩 삼킨 것이다.'},{'horde','빛이 사라진 땅에 요괴 떼가 밀려들었다. 마을이 불타고 길이 끊겼다.'},{'ember','모두가 쓰러진 봉수대에서, 살아남은 단 한 사람이 꺼지지 않는 불씨를 품고 있었다.'},{'back','쓰러질 때마다 불씨는 그를 난리 첫날 새벽으로 되돌려 보냈다. 몇 번이고, 몇 번이고.'},{'army','흩어진 군사를 모아라. 여덟 밤을 버텨라. 이번에는, 불을 꺼뜨리지 않는다.'}}
local CHAP={'부산진. 난리가 처음 닿은 바닷가. 물에 잠긴 병사들의 원혼이 장수를 앞세우고 뭍으로 올라온다.','문경새재. 새도 쉬어 넘는 고개. 숲이 숨을 죽이고, 범의 눈이 어둠 속에서 빛난다.','충주 달천. 몸을 숨길 곳 없는 벌판. 주인 잃은 말의 울음이 바람을 타고 달려온다.','한강. 강 건너에 불을 이어야 한다. 검은 물 밑에서 무언가 거대한 것이 몸을 뒤친다.','한양 도성. 무너진 성벽 너머로 쇠 씹는 소리가 들린다. 불가사리가 도성을 먹어 치우고 있다.','목멱산. 다섯 갈래 봉화가 모이는 마지막 산마루. 어둑시니가 처음으로 눈을 뜬다.'}
local st
local function say(s) if WEB and WEB.on and not G.meta.novoice and not G.meta.mute then print('@say '..s) end end
local function page(n) st.i=n st.t=0 say(st.list[n][2]) end
function T.play(list,done) st={list=list,done=done} G.ov='story' U.key=nil page(1) end
function T.intro(done) T.play(INTRO,done) end
function T.chapter(ch,done) T.ch=ch T.play({{'chapter',CHAP[ch]}},done) end
local function stop() if WEB and WEB.on then print('@say') end local f=st.done f() end
function T.skip() stop() end
local utf8=require'utf8'
local function shown() local s=st.list[st.i][2] local n=floor(st.t*13) local l=utf8.len(s) if n>=l then return s,true end return s:sub(1,utf8.offset(s,n+1)-1),false end
function T.next() local _,all=shown() if not all then st.t=99 return end if st.i<#st.list then page(st.i+1) X.play'tick' else stop() end end
function T.update(dt) if G.ov~='story' or not st then return end st.t=st.t+dt local l=utf8.len(st.list[st.i][2]) if st.t<99 and st.t>l/13+3.4+(WEB and WEB.on and not G.meta.novoice and l*.06 or 0) then if st.i<#st.list then page(st.i+1) else stop() end end st.r=(st.r or 0)+dt end
-- 장면을 작은 판에 그려 크게 보여 준다
function T.scene(name,t,x,y,w,h) if not cv then cv=lg.newCanvas(W,H,{dpiscale=1}) cv:setFilter('nearest','nearest') T.q=lg.newQuad(0,0,W,H,W,H) end
  lg.push('all') lg.reset() lg.setCanvas(cv) lg.clear(0,0,0,1) lg.setLineStyle('rough') S[name](t) lg.pop()
  local ph=min(H,h*W/w) local top=name=='title' and 8 or floor((H-ph)) T.q:setViewport(0,top,W,ph) lg.setColor(1,1,1) lg.draw(cv,T.q,x,y,0,w/W,w/W) end
local page0,scene0
function T.draw()
  local w,h=U.W,U.H U.block() U.rect(0,0,w,h,'#0b0820') local s=min(w,(h-U.top-U.bot)*.62) local x=floor((w-s)/2) local y=U.top+max(44,floor((h-U.top-U.bot-s-170)*.5)) if U.land then s=h-U.top-U.bot-20 x=U.left+10 y=U.top+10 end
  if st.i~=page0 or st.list~=scene0 then page0,scene0,st.r=st.i,st.list,0 end
  T.scene(st.list[st.i][1],st.r or 0,x,y,s,s) local f=1-min(1,(st.r or 0)*2.2) if f>0 then U.rect(x,y,s,s,'#0b0820',f) end
  U.hit(0,0,w,h,T.next) local txt,all=shown() local tx,ty,tw=max(U.left+20,floor((w-520)/2)),y+s+22,min(520,w-40) if U.land then tx,ty,tw=x+s+20,y+54,w-U.right-x-s-36 end
  U.th=U.DARK U.text(txt,tx,ty,tw,{f=(U.land or w<350) and 'm' or 'm',c='#fff6df'}) if all and floor(G.time*2)%2==0 then U.rect(tx+tw-12,ty+92,9,9,'#ffc83d') end
  for i=1,#st.list do U.rect(tx+(i-1)*13,ty+98,8,4,i<=st.i and '#ffc83d' or '#453b86') end
  local bx=w-U.right-96 U.button(bx,U.top+6,84,32,'건너뛰기',T.skip,{f='s'}) if WEB and WEB.on then U.button(bx-128,U.top+6,120,32,G.meta.novoice and '읽어 주기 꺼짐' or '읽어 주기 켜짐',function() G.meta.novoice=not G.meta.novoice if G.meta.novoice then print('@say') else say(st.list[st.i][2]) end end,{f='s'}) end
end
return T
