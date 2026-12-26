-- 도트 그림 불러오기와 찍기. 그림은 assets/*.png, 위치는 atlas.lua와 faces.lua
local AT,FA,FI=require'game.atlas',require'game.faces',require'game.fires'
local lg=love.graphics
local A={INK={.231,.145,.251}}
function A.hex(s,a) return {tonumber(s:sub(2,3),16)/255,tonumber(s:sub(4,5),16)/255,tonumber(s:sub(6,7),16)/255,a or 1} end
local HC={} -- 색 글자('#rrggbb')를 바로 쓰기
function A.col(s,a) local c=s if type(s)=='string' then c=HC[s] or A.hex(s) HC[s]=c end lg.setColor(c[1],c[2],c[3],a or c[4] or 1) end
function A.load()
  lg.setDefaultFilter('nearest','nearest')
  -- 그림판 아래에 흰 칸과 타원을 덧붙인다. 네모와 그림자까지 한 그림판에서 찍어야 그리기 명령이 한 번으로 묶인다
  local src=love.image.newImageData('assets/sprites.png') local sw,sh=src:getDimensions() local big=love.image.newImageData(sw,sh+36) big:paste(src,0,0,0,0,sw,sh)
  for y=0,5 do for x=0,5 do big:setPixel(x,sh+2+y,1,1,1,1) end end
  for y=0,31 do for x=0,63 do if ((x-31.5)/32)^2+((y-15.5)/16)^2<=1 then big:setPixel(x+10,sh+2+y,1,1,1,1) end end end
  A.img,A.faces,A.title=lg.newImage(big),lg.newImage('assets/faces.png'),lg.newImage('assets/title.png')
  A.q,A.fq={}, {}
  local w,h=A.img:getDimensions() for k,a in pairs(AT) do A.q[k]=lg.newQuad(a[1],a[2],a[3],a[4],w,h) end
  A.one,A.disc=lg.newQuad(2,sh+4,1,1,w,h),lg.newQuad(10,sh+2,64,32,w,h)
  w,h=A.faces:getDimensions() for k,a in pairs(FA) do A.fq[k]={lg.newQuad(a[1]*128,a[2]*128,128,128,w,h),lg.newQuad(a[1]*128+16,a[2]*128+6,96,96,w,h)} end
  local d=love.image.newImageData(64,64)
  d:mapPixel(function(x,y) local r=math.sqrt((x-31.5)^2+(y-31.5)^2)/32 return 1,1,1,math.max(0,1-r) end)
  A.glow=lg.newImage(d) A.glow:setFilter('linear','linear')
end
function A.anchor(k) local a=AT[k] return a[5],a[6] end
function A.rect(x,y,w,h) lg.draw(A.img,A.one,x,y,0,w,h) end
function A.oval(x,y,rx,ry) lg.draw(A.img,A.disc,x-rx,y-ry,0,rx/32,ry/16) end
function A.size(k) local a=AT[k] return a[3],a[4] end
-- 좌우를 뒤집을 수 있는 찍기(병사용)
function A.man(k,x,y,flip,s) local a=AT[k] s=s or 1 lg.draw(A.img,A.q[k],math.floor(x+.5)+(flip and a[5]*s or -a[5]*s),math.floor(y-a[6]*s+.5),0,flip and -s or s,s) end
function A.spin(k,x,y,r,s) local a=AT[k] lg.draw(A.img,A.q[k],x,y,r,s or 1,s or 1,a[5],a[6]) end
-- 기준점(발밑)에 맞춰 찍기
function A.put(k,x,y,s) local a=AT[k] s=s or 1 lg.draw(A.img,A.q[k],math.floor(x-a[5]*s+.5),math.floor(y-a[6]*s+.5),0,s,s) end
-- 그 자리에 왼쪽 위부터 찍기
function A.at(k,x,y) lg.draw(A.img,A.q[k],math.floor(x+.5),math.floor(y+.5)) end
-- 정사각 칸 안에 꽉 차게. dark면 그림자만 보인다
function A.icon(k,x,y,n,dark,al)
  local a=AT[k] if not a then return end local s=n/math.max(a[3],a[4])
  if dark then lg.setColor(0,0,0,.45*(al or 1)) else lg.setColor(1,1,1,al or 1) end
  lg.draw(A.img,A.q[k],x+(n-a[3]*s)/2,y+n-a[4]*s,0,s,s)
  local f=FI[k] if f and not dark and n>20 then for _,q in ipairs(f) do local b=q[3]..'1' local c=AT[b] lg.draw(A.img,A.q[b],x+(n-a[3]*s)/2+(a[5]+q[1]-c[5])*s,y+n-a[4]*s+(a[6]+q[2]-c[6])*s,0,s,s) end end
end
function A.faceId(id,T,br) br=(br or ''):sub(1,math.min(2,T or 0)) return id..(T or 0)..(br~='' and '@'..br or '') end
function A.face(id,T,br,x,y,n) lg.setColor(1,1,1) lg.draw(A.faces,A.fq[A.faceId(id,T,br)][2],x,y,0,n/96,n/96) end
function A.bust(id,T,br,x,y,n) lg.setColor(1,1,1) lg.draw(A.faces,A.fq[A.faceId(id,T,br)][1],x,y,0,n/128,n/128) end
-- 한 가지 색 정육각형과 테두리
function A.cell(x,y,c,al) A.col(c,al) A.put('hex',x,y) end
function A.edge(x,y,c,al) A.col(c,al) A.put('hexedge',x,y) end
function A.light(x,y,r,c,al) A.col(c,al) lg.draw(A.glow,x-r,y-r,0,r/32,r/32) end
return A
