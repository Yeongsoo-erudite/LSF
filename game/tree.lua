-- 기억의 나무: 가지마다 네 기억, 뿌리는 끝없이 자란다. 180x250 도트 그림
local G,E,U,A,X,data=require'game.state',require'game.engine',require'game.ui',require'game.art',require'game.sound',require'game.data'
local NODES,ROOTS=data.NODES,data.ROOTS
local T={}
local TP={b1={66,150},b2={46,136},b3={26,144},b4={16,120},e1={114,150},e2={134,136},e3={154,144},e4={164,120},m1={70,112},m2={52,96},m3={34,80},m4={50,54},s1={110,112},s2={128,96},s3={146,80},s4={130,54}}
local RP={atk={48,222},hp={90,230},out={132,222}}
local BY={} for _,n in ipairs(NODES) do BY[n.id]=n end
local sel,img,key='b1'
local function own(id) return G.meta.nodes[id] end
local function open(id) local d=tonumber(id:sub(2)) return d==1 or own(id:sub(1,1)..(d-1)) and true end
local function lit() local n=0 for _ in pairs(G.meta.nodes) do n=n+1 end return n end
local function root(k) return G.meta.root[k] or 0 end
local function paint()
  local lg,sin,cos,floor=love.graphics,math.sin,math.cos,math.floor
  local BK,BD,BL='#8a5a34','#5f3a22','#b5794a'
  local function R(x,y,w,h,c) A.col(c) lg.rectangle('fill',floor(x+.5),floor(y+.5),floor(w+.5),floor(h+.5)) end
  lg.push('all') lg.reset() img=img or lg.newCanvas(180,250,{dpiscale=1}) img:setFilter('nearest','nearest') lg.setCanvas(img) lg.clear()
  for i,c in ipairs{'#ffd9b8','#ffe6c4','#fff0d2','#e9f5c8'} do R(0,(i-1)*48,180,49,c) end
  for _,c in ipairs{{24,26,9},{150,20,11}} do for j=-floor(c[3]/2),floor(c[3]/2) do R(c[1]-c[3],c[2]+j,c[3]*2+j,1,'#ffffff') end end
  R(0,196,180,6,'#8fcf5a') R(0,202,180,48,'#a56b3f') for i=0,39 do R(i*47%180,206+i*29%42,2,2,i%2==1 and '#8a5530' or '#bd8050') end
  local function ln(a,b,w,c) local n=math.sqrt((b[1]-a[1])^2+(b[2]-a[2])^2) for i=0,n do local p=i/n R(a[1]+(b[1]-a[1])*p-w/2,a[2]+(b[2]-a[2])*p+sin(p*3.14)*3-w/2,w,w,c) end end
  local function limb(...) local t={...} for _,o in ipairs{{2,BD},{0,BK}} do for i=2,#t do ln(t[i-1],t[i],math.max(3,9-(i-1)*1.6)+o[1],o[2]) end end end
  for k,p in pairs(RP) do local l=math.min(9,2+root(k)/2) local a={90+(p[1]-90)*.15,198} ln(a,p,l+2,BD) ln(a,p,l,BK) end
  for y=100,203 do local w=floor(17+math.max(0,(y-170)*.45)-(y<120 and (120-y)*.2 or 0)+.5) R(90-w/2-1,y,w+2,1,BD) R(90-w/2,y,w,1,BK) R(90-w/2+2,y,3,1,BL) if y%9<2 then R(90+y%4,y,4,1,BD) end end
  limb({88,176},TP.b1,TP.b2,TP.b3,TP.b4) limb({92,176},TP.e1,TP.e2,TP.e3,TP.e4) limb({88,140},TP.m1,TP.m2,TP.m3,TP.m4) limb({92,140},TP.s1,TP.s2,TP.s3,TP.s4) limb({90,118},{90,86},{90,62})
  local function tuft(x,y,r,on,h)
    for q=0,6 do local a,s=q*.9+h,floor(r*.55) local u,v=x+cos(a)*r*.8,y+sin(a)*r*.6
      for j=-s,s do local w=math.sqrt(s*s-j*j+s*.8) R(u-w,v+j,w*2,1,on and (j<-s*.2 and '#ffc2dc' or '#ff9ac4') or (j<-s*.2 and '#a8d977' or '#86c45c')) end end
    if on then for q=0,5 do R(x+cos(q*2.1+h)*r*1.1,y+sin(q*2.1+h)*r*.8,2,2,'#ffffff') end end end
  local n=lit() tuft(90,50,16+n*.5,n>11,0) tuft(72,64,11,n>5,1) tuft(108,64,11,n>5,2)
  for i,d in ipairs(NODES) do local p=TP[d.id] tuft(p[1],p[2]-1,own(d.id) and 13 or open(d.id) and 8 or 5,own(d.id),i) end
  for i=0,n*2-1 do R(i*53%170+5,188+i*7%9,2,1,'#ff9ac4') end lg.pop()
end
local function changed() key=nil G.save() end
local function pay(c) if G.meta.souls<c then return false end G.meta.souls=G.meta.souls-c X.play'bell' return true end
local function mark(p,ox,oy,k,label,state,id)
  local x,y=ox+p[1]*k,oy+p[2]*k local n=state=='own' and 16 or 24
  if state~='own' then U.box(math.floor(x-n/2),math.floor(y-n/2),n,n,state=='can' and '#a8f0c0' or state=='root' and '#e8c79a' or '#fff6df','#5f3a22',2) U.text(label,x-20,y-9,40,{f='s',a='c',c='#3b2540'}) else U.box(math.floor(x-n/2),math.floor(y-n/2),n,n,'#ffc83d','#5f3a22',2) end
  if sel==id and not U.dry then love.graphics.setLineWidth(3) A.col'#f0564a' love.graphics.rectangle('line',math.floor(x-18),math.floor(y-18),36,36) end
  U.hit(x-21,y-21,42,42,function() sel=id X.play'tick' end)
end
function T.draw(f)
  local m=G.meta local s=m.souls
  local k2=lit()..'|'..root'atk'..'|'..root'hp'..'|'..root'out' if key~=k2 or not img then key=k2 paint() end
  f:h1('기억의 나무') f:t('밝힌 기억 '..lit()..'/'..#NODES..'. 남은 혼불 <b>'..s..'</b>',{b=U.th.fire})
  local w=math.min(f.w-8,430) local k,ox=w/180,math.floor(f.x+(f.w-w)/2) local oy=f.y+4 U.box(ox,oy,w,250*k) love.graphics.setColor(1,1,1) love.graphics.draw(img,ox,oy,0,k,k)
  for _,l in ipairs{{'봉수',25,168},{'살림',155,168},{'병법',36,40},{'신령',144,40}} do U.rect(ox+l[2]*k-17,oy+l[3]*k,34,18,'#fff6df',.85) U.text(l[1],ox+l[2]*k-17,oy+l[3]*k+1,34,{f='s',a='c',c='#5f3a22'}) end
  for _,n in ipairs(NODES) do local c=E.nodeCost(n) mark(TP[n.id],ox,oy,k,open(n.id) and tostring(c) or '?',own(n.id) and 'own' or open(n.id) and s>=c and 'can' or '',n.id) end
  for _,r in ipairs(data.ROOT_IDS) do mark(RP[r],ox,oy,k,tostring(root(r)),s>=E.rootCost(root(r)) and 'can' or 'root',r) end
  f:gap(250*k+20) local n=BY[sel]
  if n then
    local c,op,o=E.nodeCost(n),open(n.id),own(n.id)
    if n.fork then f:h2(n.b..' '..n.d..'단: 갈림길') f:t('둘 중 하나만 켭니다. 한 번 밝히면 판 사이에 무료로 바꿉니다.') local t={}
      for i,x in ipairs(n.fork) do t[i]={x[2],function() if not own'b3' then if not pay(c) then return end m.nodes.b3=1 end m.fork=x[1] changed() end,{sub=x[3]..(o and '' or '\n혼불 '..c),on=o and m.fork==x[1],off=not o and (not op or s<c)}} end f:row(t)
    else f:h2(n.b..' '..n.d..'단: '..n.n) f:t(n.t) if o then f:t('<b>이미 밝힌 기억입니다.</b>',{b=U.th.fire}) else f:btn(op and '혼불 '..c..'개로 밝히기' or '앞의 기억을 먼저 밝히세요',function() if pay(c) then m.nodes[n.id]=1 changed() end end,{go=true,off=not op or s<c}) end end
  else local l=root(sel) local c=E.rootCost(l) f:h2(ROOTS[sel].n..' '..l..'단') f:t(ROOTS[sel].t..'씩 끝없이 쌓입니다. 지금 +'..l*(sel=='hp' and 7 or 6)..'%.') f:btn('혼불 '..c..'개로 키우기',function() if pay(c) then m.root[sel]=l+1 changed() end end,{go=true,off=s<c}) end
  local any=lit()>0 for _,r in ipairs(data.ROOT_IDS) do any=any or root(r)>0 end
  if G.S then f:btn('돌아가기',function() G.ov='title' end,{go=true}) else f:btn('다음 봄을 시작한다',function() G.ov='choose' end,{go=true}) f:btn('표지로',function() G.ov='title' end) end
  f:btn('모두 되돌려받고 다시 키우기',function() for _,d in ipairs(NODES) do if own(d.id) then m.souls=m.souls+E.nodeCost(d) end end for r,l in pairs(m.root) do for i=0,l-1 do m.souls=m.souls+E.rootCost(i) end end m.nodes,m.root={}, {} changed() end,{off=not any})
end
return T
