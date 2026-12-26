-- 배경음악: 장면에 맞는 곡을 골라 부드럽게 바꾼다. 곡은 조금씩 풀어 가며 이어 붙인다
local G,E=require'game.state',require'game.engine'
local M={list={}} -- 지금 울리는 곡들(바뀌는 동안은 둘)
local VOL=.8
local function pick()
  local S=G.S
  if G.ov=='tree' then return 'tree' end
  if G.ov=='title' or G.ov=='story' or G.ov=='choose' or G.ov=='help' or G.ov=='saves' or G.ov=='result' or G.ov=='fallen' or not S then return 'title' end
  if G.phase=='night' then return S.day==require'game.data'.C.days and 'boss' or 'night' end
  if G.phase=='day' or G.phase=='dusk' then return S.day%2==1 and 'day1' or 'day2' end
  return 'title'
end
local function start(name)
  local fd=love.filesystem.newFileData('assets/bgm_'..name..'.ogg') local d=love.sound.newDecoder(fd,16384)
  return {name=name,fd=fd,d=d,v=0,s=love.audio.newQueueableSource(d:getSampleRate(),d:getBitDepth(),d:getChannelCount(),8)}
end
local function feed(t)
  local fresh=false
  for _=1,t.s:getFreeBufferCount()>6 and 2 or 1 do if t.s:getFreeBufferCount()<1 then break end -- 한 장면에 한 토막씩(바닥나면 둘) 풀어 멈칫하지 않게 한다
    local c=t.d:decode() if not c then t.d=love.sound.newDecoder(t.fd,16384) c=t.d:decode() if not c then return end end
    t.s:queue(c) fresh=true
  end
  if fresh and not t.s:isPlaying() then t.s:play() end
end
function M.update(dt)
  if not love.audio then return end
  local want=not G.meta.nobgm and not M.hush and pick() or nil local found=false
  for _,t in ipairs(M.list) do if t.name==want then found=true end end
  if want and not found then M.list[#M.list+1]=start(want) end
  for i=#M.list,1,-1 do local t=M.list[i]
    local to=t.name==want and VOL*((G.paused and G.phase=='night' or G.mod and G.mod[1]=='board') and .5 or 1) or 0
    t.v=t.v+math.max(-dt/.9,math.min(dt/.9,to-t.v)) t.s:setVolume(t.v)
    if t.name~=want and t.v<=.01 then t.s:stop() table.remove(M.list,i) else feed(t) end
  end
  M.now=want
end
return M
