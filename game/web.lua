-- 브라우저(아이폰 등)에서만 쓰는 연결: 저장 밀어 넣기와 글자 입력창
local G=require'game.state'
local W={on=love.system.getOS()=='Web'}
if W.on then io.stdout:setvbuf'line' end
local wait
function W.sync() if W.on then print('@sync') end end
-- 바깥 입력창을 띄운다. 정하면 done(글자)
function W.ask(kind,text,done) if love.filesystem.getInfo('in.txt') then love.filesystem.remove('in.txt') end wait=done print('@ask '..kind..' '..(text or '')) end
function W.update() if wait and love.filesystem.getInfo('in.txt') then local s,f=love.filesystem.read('in.txt'),wait love.filesystem.remove('in.txt') wait=nil f(s or '') end end
if W.on then local save=G.save function G.save() save() W.sync() end end
return W
