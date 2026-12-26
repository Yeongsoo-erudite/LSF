-- 장계: 한 판을 한 장의 보고서로 남긴다. 그림으로 저장할 수 있다
local G,E,U,A,data=require'game.state',require'game.engine',require'game.ui',require'game.art',require'game.data'
local C,CH,HEROES=data.C,data.CH,data.HEROES
local M={}
local INKC,RED='#33233f','#b8342c'
local function num(n) local s=tostring(math.floor(n)) while true do local k s,k=s:gsub('^(%d+)(%d%d%d)','%1,%2') if k==0 then return s end end end
local DAY={'첫째','둘째','셋째','넷째','다섯째','여섯째','일곱째','여덟째'}
-- 이번 판에서 있었던 일만으로 글을 짓는다
function M.lines(S)
  local w,L=S.fin=='win',{} local role=G.nameOf(S.hero.id,S.hero.br)
  L[#L+1]='임진년 봄, '..CH[S.ch].n..'의 '..role..' '..G.heroName(S.hero.id)..', 삼가 아룁니다.'
  L[#L+1]=(w and '여덟 밤 내내 봉화를 꺼뜨리지 않았습니다. ' or E.nights(S)>0 and DAY[E.nights(S)]..' 밤까지 불을 지켰으나, 이튿날 밤 본진이 무너졌습니다. ' or '첫 밤을 넘기지 못했습니다. ')..'물리친 요괴가 '..num(math.max(S.heads or 0,S.kills or 0))..'마리에 이릅니다.'
  local a=S.ace if a and a.nm then L[#L+1]='으뜸은 '..a.nm..'('..G.nameOf(a.k,a.br)..')이니, 홀로 '..num(a.kl)..'마리를 쓰러뜨렸습니다.' end
  local n,last=0,nil for _,f in ipairs(S.fallen or {}) do n=n+1 if f.nm and (not last or f.kl>=last.kl) then last=f end end
  if last then L[#L+1]=DAY[last.at]..' 밤, '..last.nm..'가 '..C.enemy[last.by].n..'에게 스러졌습니다.'..(n>1 and ' 잃은 부대가 모두 '..n..'입니다.' or '') else L[#L+1]='단 한 부대도 잃지 않았습니다.' end
  local b={} for _,g in ipairs(S.ghosts or {}) do if g.done and g.nm then b[#b+1]=g.nm end end if #b>0 then L[#L+1]='지난 봄에 잃었던 '..table.concat(b,', ')..'가 돌아왔습니다.' end
  if (S.best or 0)>=10 then L[#L+1]='한 호흡에 '..S.best..'무리를 잇달아 베기도 하였습니다.' end
  L[#L+1]=w and (S.ch==6 and '다섯 갈래 봉화가 모두 이어졌으니, 이제 여름이 올 것입니다.' or '불은 다음 산마루로 건너갔습니다.') or '품속의 불씨는 아직 따뜻합니다. 다시 봄으로 돌아가겠습니다.'
  return L
end
-- x,y에서 너비 w로 그리고 높이를 돌려준다
function M.draw(S,x,y,w)
  local y0,L=y,M.lines(S) local pad=22 local tw=w-pad*2 local h=0
  for _,l in ipairs(L) do h=h+U.th2(l,'m',tw)+9 end h=h+212
  U.box(x,y,w,h,'#f6e8c8','#8a5a34') U.rect(x,y,w,10,'#c9a06a') U.rect(x,y+h-10,w,10,'#c9a06a') U.rect(x-7,y-3,7,16,'#5f3a22') U.rect(x+w,y-3,7,16,'#5f3a22') U.rect(x-7,y+h-13,7,16,'#5f3a22') U.rect(x+w,y+h-13,7,16,'#5f3a22')
  U.text('장계',x,y+24,w,{f='t',a='c',c=INKC}) y=y+76
  for _,l in ipairs(L) do y=y+U.text(l,x+pad,y,tw,{c=INKC})+9 end
  if not U.dry then local lg=love.graphics local by=y0+h-26 U.rect(x+pad,by,tw,2,'#c9a06a') lg.setColor(1,1,1)
    local list,seen={},{} for i=1,#S.occ do local o=S.occ[i] if o and C.unit[o.k] and #list<7 then list[#list+1]=o end end
    A.icon(G.icon('hq',S.hqBr),x+pad,by-62,62) for i,o in ipairs(list) do local k='u_'..o.k..((o.br or '')~='' and '@'..o.br or '') for q=0,3 do lg.setColor(1,1,1) A.man(k..'#0',x+pad+88+(i-1)*(tw-190)/7+q%2*9,by-8+math.floor(q/2)*7,false) end end
    A.icon(A.faceId(S.hero.id,E.heroT(S),S.hero.br),x+w-pad-104,by-52,52) A.col(RED) lg.setLineWidth(3) lg.rectangle('line',x+w-pad-44,by-50,42,42) lg.setLineWidth(1) U.text('봉수\n지인',x+w-pad-43,by-46,42,{a='c',c=RED,f='s',bold=true}) end
  return h
end
-- 그림 파일로 만들기
function M.export(S)
  local w=360 U.dry=true local h=M.draw(S,16,14,w-32)+28 U.dry=false local u=U.u local k=math.max(2,u)
  local cv=love.graphics.newCanvas(w*u,h*u,{dpiscale=1}) local H=U.H U.H=1e5
  love.graphics.push('all') love.graphics.reset() love.graphics.setCanvas(cv) love.graphics.clear(A.hex'#2b2560') love.graphics.scale(u) M.draw(S,16,14,w-32) love.graphics.pop() U.H=H
  -- 브라우저판 엔진은 PNG를 만들지 못해, 화소를 넘기고 브라우저가 그림으로 바꾼다
  if WEB and WEB.on then local d=cv:newImageData() love.filesystem.write('pic.bin',d:getString()) print('@img '..d:getWidth()..' '..d:getHeight()) return end
  local ok,img=pcall(function() return cv:newImageData():encode('png') end) if not ok then return '그림을 만들지 못했습니다.' end
  local name='janggye-'..os.date('%Y%m%d-%H%M%S')..'.png' love.filesystem.write(name,img:getString()) love.system.openURL('file://'..love.filesystem.getSaveDirectory()) return '그림을 저장했습니다: '..name
end
return M
