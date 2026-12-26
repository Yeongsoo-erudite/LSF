-- 마지막 봉화 (LÖVE 11.5)
local G,U,A,B,X
local utf8=require'utf8'
function love.load(arg)
  math.randomseed(os.time())
  A=require'game.art' A.load() U=require'game.ui' G=require'game.state' X=require'game.sound' X.load() B=require'game.board' WEB=require'game.web' MUSIC=require'game.music' STORY=require'game.story' REPORT=require'game.report'
  require'game.play' HUD=require'game.hud' LUCK=require'game.luck' SCREEN=require'game.screens'
  G.load() G.ov='title' U.resize() if not G.meta.story then STORY.intro(function() G.meta.story=true G.ov='title' G.save() end) end love.keyboard.setKeyRepeat(true)
end
-- 그래도 밀리는 기기에서는 병사 수와 날씨, 안개를 줄인다(G.lite)
local slow,seen=0,0
local function pace(d) if not G or G.lite or G.ov or not G.S or d>.4 then return end slow,seen=slow+d,seen+1 if seen>=75 then if slow/seen>.045 then G.lite=true end slow,seen=0,0 end end
-- 브라우저에서는 전장을 초당 30장으로 고르게 그린다. 건너뛴 장면에는 앞 그림이 그대로 남는다
if love.system.getOS()=='Web' then local run=love.run function love.run(...) local step,last=run(...),0 return function() local now=love.timer.getTime() if G and G.S and not G.ov and now-last<.029 then return end pace(now-last) last=now return step() end end end
function love.resize() U.resize() end
function love.update(dt)
  dt=math.min(dt,.1) G.tick(dt) G.update(dt) LUCK.update() WEB.update() MUSIC.update(dt) STORY.update(dt) U.glide(dt) G.dt=dt
  if not G.toast and #G.toasts>0 then G.toast=table.remove(G.toasts,1) G.toast.till=G.time+1.7 elseif G.toast and G.time>G.toast.till then G.toast=nil end
end
local function toast()
  local t=G.toast if not t then return end local w=U.width(t.t,'s')+U.width('혼불 +'..t.n,'s')+64
  local x,y=math.floor((U.W-w)/2),U.H-U.bot-46
  if G.S and not G.ov and not G.mod then local m=HUD.rect() x,y=math.floor(m[1]+(m[3]-w)/2),m[2]+(G.phase=='day' and 74 or 26) end
  U.box(x,y,w,30,'#3b2540','#ffc83d') A.icon(t.ic,x+5,y+3,24) U.text(t.t,x+36,y+7,400,{f='s',c='#fff6df'}) U.text('혼불 +'..t.n,x+w-10-U.width('혼불 +'..t.n,'s'),y+7,90,{f='s',c='#ffc83d',bold=true})
end
function love.draw()
  local night=G.phase=='night' or G.phase=='dusk'
  U.th=(G.ov=='tree' or G.ov=='help' or not G.ov and not night) and U.LIGHT or U.DARK
  U.begin() love.graphics.clear(A.hex(U.th.bg))
  local function scaled(f) love.graphics.push() love.graphics.scale(U.u) f() love.graphics.pop() end
  if G.S and not G.ov then
    local m=HUD.rect() B.fit(math.floor(m[1]*U.u),math.floor(m[2]*U.u),math.floor(m[3]*U.u),math.floor(m[4]*U.u))
    B.draw(G.dt or 0) scaled(HUD.draw) if not G.mod then U.key=nil end
  end
  if G.ov=='story' then scaled(STORY.draw) elseif G.ov then scaled(function() U.page(G.ov,SCREEN[G.ov]) end) end
  if G.mod then local m=G.mod scaled(function() U.modal(function(f) if G.mod==m then (LUCK[m[1]] or SCREEN[m[1]])(f,m[2],m[3]) end end) end) end
  if G.ov~='story' then scaled(toast) end
end
local function pos(x,y) return x/U.u,y/U.u end
-- 지도는 두 손가락으로 키우고, 키운 뒤에는 끌어서 옮긴다
local function onMap(x,y) return G.S and not G.ov and not G.mod and B.inside(x,y) end
local pinch
local function touches() local t=love.touch and love.touch.getTouches() or {} if #t<2 then pinch=nil return end
  local a,b=love.touch.getPosition(t[1]) local c,d=love.touch.getPosition(t[2]) local mx,my,r=(a+c)/2,(b+d)/2,math.sqrt((a-c)^2+(b-d)^2)
  if pinch then B.zoom(r/math.max(1,pinch[3]),mx,my) B.pan(mx-pinch[1],my-pinch[2]) elseif not onMap(mx,my) then return end pinch={mx,my,r} U.down=nil return true end
function love.touchmoved() touches() end
function love.touchreleased() pinch=nil end
function love.mousepressed(x,y,b) if pinch then return end if b==1 then U.press(pos(x,y)) U.map=onMap(x,y) end end
function love.mousemoved(x,y,dx,dy) if pinch then return end U.drag(pos(x,y)) if U.map and U.down and U.down.drag then B.pan(dx or 0,dy or 0) end end
function love.mousereleased(x,y,b) if b==1 then U.release(pos(x,y)) end end
function love.wheelmoved(_,y) local mx,my=love.mouse.getPosition() if onMap(mx,my) then B.zoom(1.15^y,mx,my) else U.wheel(y) end end
function love.textinput(t) if G.edit and utf8.len(G.edit.t)<8 then G.edit.t=G.edit.t..t G.edit.ime=nil end end
function love.textedited(t) if G.edit then G.edit.ime=t end end
function love.keypressed(k)
  local P=G.act
  if G.edit then if k=='backspace' then local o=utf8.offset(G.edit.t,-1) if o then G.edit.t=G.edit.t:sub(1,o-1) end elseif k=='return' or k=='escape' then if G.edit.done then G.edit.done() end end return end
  if k=='escape' then -- 안드로이드의 뒤로 가기
    if G.mod then if G.mod[1]=='board' and not LUCK.bd.busy and not LUCK.bd.aim or G.mod[1]=='pick' then P.unmod() end
    elseif G.ov=='story' then STORY.skip()
    elseif G.ov=='title' then if G.S then P.resume() elseif not WEB.on then love.event.quit() end
    elseif G.ov=='fallen' or G.ov=='result' then return
    elseif G.ov then P.close() elseif G.tool or G.sel or G.moving then P.desel() elseif G.phase=='dusk' then P.back() else P.menu() end
  elseif not G.ov and not G.mod then
    if G.phase=='night' then if k:match'^[1-5]$' then P.sign(tonumber(k)) elseif k=='d' then P.dim() elseif k=='tab' then P.speed(G.speed%3+1) elseif k=='space' then P.pause() end
    elseif G.phase=='day' and k=='z' and love.keyboard.isDown('lctrl','rctrl','lgui','rgui') then P.undo() end
  end
end
-- 다른 앱으로 넘어가면 멈추고 저장한다
function love.lowmemory() collectgarbage() end
function love.focus(on) MUSIC.hush=not on and not WEB.on if not on and G and G.meta then if G.N then G.paused=true end G.save() end end
function love.quit() if G and G.meta then G.save() end end
