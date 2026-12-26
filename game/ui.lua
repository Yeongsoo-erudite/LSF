-- 도트풍 화면 도구: 글자, 단추, 세로로 쌓는 배치(Flow). 매 프레임 새로 그린다
local A,utf8=require'game.art',require'utf8'
local lg=love.graphics
local U={u=1,W=360,H=640,top=0,bot=0,hits={},scroll={},vel=0}
local LIGHT={bg='#cdeeb0',card='#fff6df',card2='#f2dfb8',ink='#3b2540',soft='#7a5f6b',line='#8a5a44',fire='#d2541f'}
local DARK={bg='#2b2560',card='#453b86',card2='#352d6c',ink='#fff6df',soft='#c9bdf0',line='#1c1740',fire='#ffc83d'}
U.LIGHT,U.DARK,U.th=LIGHT,DARK,LIGHT
local FD={s={'Galmuri11',12,17},m={'Galmuri14',15,22},h={'Galmuri11',24,32},t={'Galmuri11',36,46}}
local fonts,cache={}, {}

function U.resize()
  local w,h=lg.getDimensions() local sx,sy,sw,sh=0,0,w,h
  if love.window.getSafeArea then sx,sy,sw,sh=love.window.getSafeArea() end
  local land=w>h*1.15
  local u=math.max(1,math.floor(land and math.min(w/640,h/350) or math.min(w/340,h/560)))
  if u~=U.u or not fonts.m then
    fonts,cache={}, {} for k,d in pairs(FD) do fonts[k]=lg.newFont('assets/'..d[1]..'.ttf',d[2]*u,'mono') fonts[k]:setFilter('nearest','nearest') end
  end
  U.u,U.land,U.w,U.h=u,land,w,h
  U.W,U.H=w/u,h/u U.top,U.bot=math.max(0,sy/u),math.max(0,(h-sy-sh)/u) U.left,U.right=math.max(0,sx/u),math.max(0,(w-sx-sw)/u)
end
function U.width(s,f) return fonts[f or 'm']:getWidth(s)/U.u end

------------------------------------------------------------ 글자: <b>굵게</b>를 쓸 수 있고 낱말 단위로 줄을 바꾼다
local function layout(str,f,w)
  local key=f..'|'..math.floor(w)..'|'..str if cache[key] then return cache[key] end
  local font,lines,line,lw,sp=fonts[f],{},{},0,U.width(' ',f)
  local function flush() lines[#lines+1]={seg=line,w=lw} line,lw={},0 end
  local function add(s,b,x) line[#line+1]={s=s,b=b,x=x} end
  local bold,word,ww=false,{},0
  local function push()
    if #word==0 then return end
    if lw>0 and lw+sp+ww>w then flush() end
    local x=lw>0 and lw+sp or 0
    for _,g in ipairs(word) do
      local gw=font:getWidth(g.s)/U.u
      if x+gw>w and gw>w*.6 then -- 한 낱말이 한 줄보다 길 때
        for _,c in utf8.codes(g.s) do local ch=utf8.char(c) local cw=font:getWidth(ch)/U.u if x+cw>w then lw=x flush() x=0 end add(ch,g.b,x) x=x+cw end
      else add(g.s,g.b,x) x=x+gw end
      lw=x
    end
    word,ww={},0
  end
  for part,tag in (str..'<>'):gmatch('(.-)(<[^>]*>)') do
    local i=1
    while i<=#part do
      local c=part:sub(i,i)
      if c==' ' then push() i=i+1 elseif c=='\n' then push() flush() i=i+1
      else local j=part:find('[ \n]',i) or #part+1 local s=part:sub(i,j-1) word[#word+1]={s=s,b=bold} ww=ww+font:getWidth(s)/U.u i=j end
    end
    if tag=='<b>' then bold=true elseif tag=='</b>' then bold=false end
  end
  push() if #line>0 or #lines==0 then flush() end
  local m=0 for _,l in ipairs(lines) do m=math.max(m,l.w) end lines.w=m
  U.cached=(U.cached or 0)+1 if U.cached>1500 then cache,U.cached={},0 end
  cache[key]=lines return lines
end
function U.th2(str,f,w) return #layout(str,f or 'm',w or 1e4)*FD[f or 'm'][3] end
-- o: f 글꼴, c 색, b 굵은 글자 색, a 정렬(l/c/r), al 투명도. 그린 높이를 돌려준다
function U.text(str,x,y,w,o)
  o=o or {} local f=o.f or 'm' local L,lh=layout(str,f,w),FD[f][3]
  if not U.dry and y<U.H and y+#L*lh>0 then
    lg.setFont(fonts[f]) local k=1/U.u
    for i,l in ipairs(L) do
      local ox=o.a=='c' and (w-l.w)/2 or o.a=='r' and w-l.w or 0 local yy=math.floor(y+(i-1)*lh+(lh-FD[f][2])/2)
      for _,g in ipairs(l.seg) do
        local c,xx=g.b and o.b or o.c or U.th.ink,math.floor(x+ox+g.x+.5)
        if U.late then local q=U.late[f] q[#q+1]={c,o.al,g.s,xx,yy,g.b or o.bold}
        else A.col(c,o.al) lg.print(g.s,xx,yy,0,k,k) if g.b or o.bold then lg.print(g.s,xx+1,yy,0,k,k) end end
      end
    end
  end
  return #L*lh
end

-- 글자를 모았다가 글꼴별로 한꺼번에 찍는다. 네모와 글자가 번갈아 나오면 그리기 명령이 수백 번으로 늘기 때문이다
function U.hold() U.late={s={},m={},h={},t={}} end
function U.flush() local L=U.late U.late=nil if not L then return end local k=1/U.u
  for f,q in pairs(L) do if #q>0 then lg.setFont(fonts[f]) for i=1,#q do local g=q[i] A.col(g[1],g[2]) lg.print(g[3],g[4],g[5],0,k,k) if g[6] then lg.print(g[3],g[4]+1,g[5],0,k,k) end end end end end

------------------------------------------------------------ 누르기와 끌기
function U.begin() U.hits={} end
function U.hit(x,y,w,h,fn) if not U.dry then U.hits[#U.hits+1]={x,y,w,h,fn} end end
function U.block() U.hits[#U.hits+1]={-1,-1,1e5,1e5,false} end
local function inside(r,x,y) return x>=r[1] and y>=r[2] and x<r[1]+r[3] and y<r[2]+r[4] end
function U.press(x,y) U.down={x=x,y=y,ly=y,drag=false} U.vel=0 end
function U.drag(x,y)
  local d=U.down if not d then return end
  if not d.drag and math.abs(x-d.x)+math.abs(y-d.y)>9 then d.drag=true end
  if d.drag and U.key then U.scroll[U.key]=(U.scroll[U.key] or 0)-(y-d.ly) U.vel=(y-d.ly)*.6+U.vel*.4 end
  d.ly=y
end
function U.release(x,y)
  local d=U.down U.down=nil if not d or d.drag then return end
  for i=#U.hits,1,-1 do local r=U.hits[i] if inside(r,x,y) and inside(r,d.x,d.y) then if r[5] then r[5](x,y) end return end end
end
local function held(x,y,w,h) local d=U.down return d and not d.drag and inside({x,y,w,h},d.x,d.y) end
function U.wheel(n) if U.key then U.scroll[U.key]=(U.scroll[U.key] or 0)-n*48 end end
function U.glide(dt) if not U.down and U.key and math.abs(U.vel)>.3 then U.scroll[U.key]=(U.scroll[U.key] or 0)-U.vel*dt*60 U.vel=U.vel*.94^(dt*60) end end

------------------------------------------------------------ 상자와 단추
function U.rect(x,y,w,h,c,al) if not U.dry then A.col(c,al) A.rect(x,y,w,h) end end
function U.box(x,y,w,h,c,line,b) b=b or 3 U.rect(x-b,y,w+2*b,h,line or U.th.line) U.rect(x,y-b,w,h+2*b,line or U.th.line) U.rect(x,y,w,h,c or U.th.card) end
-- o: go 빨강, on 눌림, off 못 누름, sub 작은 글, ic 그림, f 글꼴. draw(x,y,w,h)를 주면 안을 직접 그린다
function U.button(x,y,w,h,label,fn,o)
  o=o or {} if U.dry then return end
  if y>U.H+10 or y+h<-10 then return end
  local p=not o.off and held(x,y,w,h) local al=o.off and .45 or 1
  local c,c2,ink=U.th.card,U.th.card2,U.th.ink
  if o.go then c,c2,ink='#f0564a','#b8343a','#ffffff' elseif o.on then c,c2,ink='#ffc83d','#d98a1f','#3b2540' end
  if o.off then lg.push() end
  if p then y=y+2 end
  A.col(U.th.line,al) A.rect(x-3,y,w+6,h) A.rect(x,y-3,w,h+6)
  A.col(c,1) if o.off then A.col(c,.6) end A.rect(x,y,w,h) A.col(c2,al) if p then A.rect(x,y,w,3) else A.rect(x,y+h-4,w,4) end
  if o.draw then o.draw(x,y,w,h-4,ink,al)
  else
    local f,tx,tw=o.f or 'm',x+6,w-12
    local hh=U.th2(label,f,tw)+(o.sub and U.th2(o.sub,'s',tw) or 0) local yy=y+(h-4-hh)/2
    yy=yy+U.text(label,tx,yy,tw,{f=f,c=ink,a='c',al=al,bold=o.go})
    if o.sub then U.text(o.sub,tx,yy,tw,{f='s',c=ink,a='c',al=al*.85}) end
  end
  if o.off then lg.pop() end
  U.hit(x,y,w,h,not o.off and fn or false)
end

------------------------------------------------------------ 위에서 아래로 쌓기
local F={} F.__index=F
function U.flow(x,y,w) return setmetatable({x=x,y=y,w=w,y0=y},F) end
function F:gap(n) self.y=self.y+n end
function F:t(str,o) o=o or {} self.y=self.y+U.text(str,self.x,self.y,self.w,o)+(o.gap or 10) end
function F:h1(s,o) o=o or {} o.f=o.f or 't' o.gap=o.gap or 8 self:t(s,o) end
function F:h2(s) self:gap(6) self:t(s,{f='h',gap=2}) U.rect(self.x,self.y,self.w,3,U.th.line) self:gap(12) end
function F:btn(label,fn,o) o=o or {} local h=o.h or math.max(46,U.th2(label,o.f or 'm',self.w-12)+(o.sub and U.th2(o.sub,'s',self.w-12) or 0)+18) U.button(self.x+3,self.y+3,self.w-6,h,label,fn,o) self.y=self.y+h+12 end
-- 한 줄에 여러 단추: {{글,함수,옵션(wt 너비 비율)},...}
function F:row(t,h)
  local sum,x,hh=0,self.x,h or 46 for _,b in ipairs(t) do b[3]=b[3] or {} sum=sum+(b[3].wt or 1) end
  local unit=(self.w-(#t-1)*0)/sum
  if not h then for _,b in ipairs(t) do local bw=unit*(b[3].wt or 1)-20 hh=math.max(hh,U.th2(b[1],b[3].f or 'm',bw)+(b[3].sub and U.th2(b[3].sub,'s',bw) or 0)+18) end end
  for _,b in ipairs(t) do local bw=unit*(b[3].wt or 1) U.button(math.floor(x+3.5),self.y+3,math.floor(bw-7),hh,b[1],b[2],b[3]) x=x+bw end
  self.y=self.y+hh+10
end
-- 같은 크기 칸 나누기: f(i,x,y,w,h)
function F:grid(n,cols,h,f,g) g=g or 4 local w=(self.w-(cols-1)*g)/cols
  for i=1,n do local c,r=(i-1)%cols,math.floor((i-1)/cols) f(i,math.floor(self.x+c*(w+g)),self.y+r*(h+g),math.floor(w),h) end
  self.y=self.y+math.ceil(n/cols)*(h+g)+6 end
-- 그림과 글이 있는 한 칸
function F:item(ic,title,subs,o) o=o or {}
  local tw,h=self.w-78,U.th2(title,'m',self.w-78) for _,s in ipairs(subs) do if s~='' then h=h+U.th2(s,'s',tw) end end h=math.max(60,h+12)
  U.box(self.x+3,self.y+3,self.w-6,h,U.th.card,nil,2) if not U.dry then A.icon(ic,self.x+10,self.y+3+(h-48)/2,48,o.dark) end
  local y=self.y+9 y=y+U.text(title,self.x+68,y,tw) for _,s in ipairs(subs) do if s~='' then y=y+U.text(s,self.x+68,y,tw,{f='s',c=U.th.soft}) end end
  self.y=self.y+h+10 end
function F:bar(p,c) U.rect(self.x,self.y,self.w,10,U.th.line) U.rect(self.x+2,self.y+2,(self.w-4)*math.max(0,math.min(1,p)),6,c or '#ffc83d') self:gap(16) end

-- 화면 전체를 덮는 두루마리. key가 같으면 읽던 자리를 기억한다
function U.page(key,body,maxw)
  U.block() U.rect(0,0,U.W,U.H,U.th.bg)
  local w=math.min(U.W-U.left-U.right-28,maxw or 560) local x=math.floor((U.W+U.left-U.right-w)/2)
  if U.key~=key then U.key=key U.scroll[key]=0 U.vel=0 end
  local s=math.max(0,math.min(U.scroll[key] or 0,math.max(0,(U.ph or 0)-U.H))) U.scroll[key]=s s=math.floor(s)
  local f=U.flow(x,U.top+16-s,w) body(f) U.ph=f.y+s+U.bot+20
  if U.ph>U.H then local bh=U.H*U.H/U.ph U.rect(U.W-4,(U.H-bh)*s/(U.ph-U.H),3,bh,U.th.soft,.5) end
end
-- 가운데 뜨는 창
function U.modal(body,maxw)
  U.block() U.rect(0,0,U.W,U.H,'#14102e',.86) local th=U.th U.th=DARK
  local w=math.min(U.W-U.left-U.right-24,maxw or 440) local x=math.floor((U.W+U.left-U.right-w)/2)
  U.dry=true local f=U.flow(x,0,w) body(f) U.dry=false local h=f.y
  local room=U.H-U.top-U.bot-20 local s=0
  if h>room then if U.key~='modal' then U.key='modal' U.scroll.modal=0 end s=math.max(0,math.min(U.scroll.modal or 0,h-room)) U.scroll.modal=s elseif U.key=='modal' then U.key=nil end
  body(U.flow(x,math.floor(U.top+10+math.max(0,(room-h)/2)-s),w)) U.th=th
end
return U
