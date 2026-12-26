-- 마지막 봉화 (LÖVE 11.5)
local G,U,A,B,X
local utf8=require'utf8'
function love.load(arg)
  math.randomseed(os.time())
  A=require'game.art' A.load() U=require'game.ui' G=require'game.state' X=require'game.sound' X.load() B=require'game.board' WEB=require'game.web' MUSIC=require'game.music'
  require'game.play' HUD=require'game.hud' LUCK=require'game.luck' SCREEN=require'game.screens'
  G.load() G.ov='title' U.resize() love.keyboard.setKeyRepeat(true)
end
function love.resize() U.resize() end
function love.update(dt)
  dt=math.min(dt,.1) G.tick(dt) G.update(dt) LUCK.update() WEB.update() MUSIC.update(dt) U.glide(dt) G.dt=dt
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
  if G.ov then scaled(function() U.page(G.ov,SCREEN[G.ov]) end) end
  if G.mod then local m=G.mod scaled(function() U.modal(function(f) if G.mod==m then (LUCK[m[1]] or SCREEN[m[1]])(f,m[2]) end end) end) end
  scaled(toast)
end
local function pos(x,y) return x/U.u,y/U.u end
function love.mousepressed(x,y,b) if b==1 then U.press(pos(x,y)) end end
function love.mousemoved(x,y) U.drag(pos(x,y)) end
function love.mousereleased(x,y,b) if b==1 then U.release(pos(x,y)) end end
function love.wheelmoved(_,y) U.wheel(y) end
function love.textinput(t) if G.edit and utf8.len(G.edit.t)<8 then G.edit.t=G.edit.t..t G.edit.ime=nil end end
function love.textedited(t) if G.edit then G.edit.ime=t end end
function love.keypressed(k)
  local P=G.act
  if G.edit then if k=='backspace' then local o=utf8.offset(G.edit.t,-1) if o then G.edit.t=G.edit.t:sub(1,o-1) end elseif k=='return' or k=='escape' then G.edit.done() end return end
  if k=='escape' then -- 안드로이드의 뒤로 가기
    if G.mod then if G.mod[1]=='board' and not LUCK.bd.busy and not LUCK.bd.aim or G.mod[1]=='pick' then P.unmod() end
    elseif G.ov=='title' then if G.S then P.resume() elseif not WEB.on then love.event.quit() end
    elseif G.ov=='fallen' or G.ov=='result' then return
    elseif G.ov then P.close() elseif G.tool or G.sel or G.moving then P.desel() elseif G.phase=='dusk' then P.back() else P.menu() end
  elseif not G.ov and not G.mod then
    if G.phase=='night' then if k=='1' or k=='2' or k=='3' then P.speed(tonumber(k)) elseif k=='space' then P.pause() end
    elseif G.phase=='day' and k=='z' and love.keyboard.isDown('lctrl','rctrl','lgui','rgui') then P.undo() end
  end
end
-- 다른 앱으로 넘어가면 멈추고 저장한다
function love.focus(on) MUSIC.hush=not on and not WEB.on if not on and G and G.meta then if G.N then G.paused=true end G.save() end end
function love.quit() if G and G.meta then G.save() end end
