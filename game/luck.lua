-- 운: 도깨비 놀이판, 신통 카드, 보물궤
local G,E,U,A,X,B,data=require'game.state',require'game.engine',require'game.ui',require'game.art',require'game.sound',require'game.board',require'game.data'
local P=require'game.play'
local C,CARDS,EVO=data.C,data.CARDS,data.EVO
local L={}
local RC={'#5b4fa0','#3f7fc0','#c07a1f','#c2407a'} -- 보통, 진귀, 전설, 진화
local KN={'보통','진귀','전설'}
local function loot(f,list)
  f:grid(#list,#list<3 and #list or 3,112,function(i,x,y,w,h) local o=list[i] local age=G.time-(L.t0 or 0)-(i-1)*.12 if age<0 then return end
    U.box(x+3,y+3,w-6,h-8,RC[o.r]) local n=math.min(1,age*6)*40 if not U.dry then A.icon(o.ic,x+(w-n)/2,y+10+(40-n)/2,n) end
    U.text(o.n,x+5,y+52,w-10,{a='c',f=U.width(o.n)>w-10 and 's' or 'm',bold=true}) U.text(o.t..(o.p and o.p>0 and '\n'..o.p..'점' or ''),x+5,y+73,w-10,{a='c',f='s',c=U.DARK.soft}) end)
end
------------------------------------------------------------ 놀이판 움직임
local bd={tiles={},pay='',pts={}} L.bd=bd
local co
local function wait(s) if bd.fast then return end local t=G.time+s while G.time<t and not bd.fast do coroutine.yield() end end
local function run(f) co=coroutine.create(f) end
function L.update() if co then if not G.S or not G.mod or G.mod[1]~='board' then co=nil bd.busy=false return end local ok,e=coroutine.resume(co) if not ok then error(e) end if coroutine.status(co)=='dead' then co=nil end end end
local function tile(k,i,from) local x,y=(i-1)%5,math.floor((i-1)/5) return {k=k,x=x,y=y,from=from or y,t=G.time} end
local function fill(g,drop) bd.tiles={} for i=1,25 do bd.tiles[i]=tile(g[i],i,drop and math.floor((i-1)/5)-6) if drop then bd.tiles[i].t=G.time+(i-1)%5*.045 end end end
-- 터진 칸을 비우고 위에서 떨어뜨린다
local function play(cl,g)
  local gone={} for _,i in ipairs(cl) do bd.tiles[i].pop=G.time gone[i]=true end wait(.23)
  local nt={} for x=0,4 do local col={} for y=4,0,-1 do local i=y*5+x+1 if not gone[i] then col[#col+1]=bd.tiles[i] end end
    local up=1 for y=4,0,-1 do local i,d=y*5+x+1,col[5-y] if d then nt[i]=tile(d.k,i,d.y) else nt[i]=tile(g[i],i,-up) up=up+1 end end end
  bd.tiles=nt wait(.25)
end
local function steps(st)
  for _,q in ipairs(st) do
    bd.big=q.ch>1 bd.pay=q.ch>1 and q.ch..'연쇄! 점수 '..q.m..'배' or q.m>1 and '잔치! 점수 2배' or '터졌다!' X.play('win',1.122^(q.ch*2)) if q.ch>2 then G.shake=q.ch*2 end
    for _,i in ipairs(q.cl) do bd.tiles[i].lit=true end wait(q.ch>1 and .3 or .26) play(q.cl,q.g) bd.pts=q.p if q.bags>0 then X.play'coin' end
  end
end
local function cash()
  local out=E.finishSpin(G.S) local top=0 bd.busy,bd.fast,bd.aim=false,false,false bd.out=out L.t0=G.time local n={}
  for i,o in ipairs(out) do top=math.max(top,o.r) n[i]=o.n if o.at then G.sel=o.at end end X.fanfare(top>3 and 6 or top>2 and 4 or 2)
  G.msg='놀이판: '..table.concat(n,', ')..'.' bd.big=top>2 or G.S.fest>0 bd.pay=G.S.fest>0 and '도깨비 잔치 '..G.S.fest..'번 남음!' or top>2 and '대박!' or '받았다!' G.save() B.bake()
end
local function settle()
  if G.S.sl.ham<1 then cash() return end
  bd.busy,bd.fast,bd.big,bd.aim=false,false,false,true bd.pay='방망이 '..G.S.sl.ham..'번! 깰 칸을 고르세요' bd.hint=nil
  local s=G.S.sl G.after(2.5,function() if G.S and G.S.sl==s and bd.aim then bd.hint=E.hint(s.g) end end)
end
function P.spin() if bd.busy then return end local x=E.spin(G.S) if not x then return end bd.busy,bd.fast,bd.out,bd.pts,bd.hint,bd.aim=true,false,nil,{},nil,false G.undo={} G.save() X.play'drum' bd.pay='도깨비가 판을 흔든다' bd.big=false
  run(function() fill(x.g,true) wait(.55) steps(x.st) settle() end) end
function P.smash(i) if bd.busy or not bd.aim or not G.S.sl then return end local x=E.smash(G.S,i) if not x then return end bd.busy,bd.aim,bd.hint=true,false,nil G.save() X.play(x.bomb and 'ult' or 'hit') G.shake=8 run(function() play(x.cl,x.g) steps(x.st) settle() end) end
local function openBoard() bd.out,bd.pts,bd.pay,bd.big={},{},'같은 그림이 넷 이상 붙으면 터집니다',false bd.out=nil if not bd.tiles[1] or not G.S.sl then local k={'archer','wood','spear','food','monk','sp'} local g={} for i=0,24 do g[i+1]=k[(i*7+math.floor(i/5))%6+1] end fill(g) end end
function L.board(f)
  local S=G.S if G.mod~=bd.own then bd.own=G.mod openBoard() end
  f:h1('도깨비 놀이판',{f='h',a='c'})
  if not U.dry then A.icon('bag',f.x,f.y,26) end U.box(f.x+36,f.y+7,f.w-100,12,U.DARK.card2) U.rect(f.x+36,f.y+7,(f.w-100)*S.bag/C.spin.fest,12,'#ff5a7a') U.text(S.bag..'/'..C.spin.fest,f.x+f.w-54,f.y+2,54,{a='r'}) f:gap(34)
  if bd.out then loot(f,bd.out) else
    local n=math.floor(math.min(f.w-12,U.H-U.top-U.bot-330)/5) n=math.max(44,math.min(68,n)) local bx,by=math.floor(f.x+(f.w-n*5)/2),f.y+3
    U.box(bx,by,n*5,n*5,'#241d4e')
    if not U.dry then
      local lg=love.graphics lg.setScissor(bx*U.u,math.max(0,by*U.u),n*5*U.u,n*5*U.u)
      for i=1,25 do local t=bd.tiles[i] local p=math.max(0,math.min(1,(G.time-t.t)/.22)) p=p*p local y=t.from+(t.y-t.from)*p local x,yy=bx+t.x*n,by+y*n local s=n-8
        U.rect(x+2,yy+2,n-4,n-4,t.lit and '#ffc83d' or bd.hint==i and (math.floor(G.time*4)%2==0 and '#38a596' or '#453b86') or '#453b86')
        if t.pop then s=s*math.max(0,1-(G.time-t.pop)*5) end A.icon(t.k,x+(n-s)/2,yy+(n-s)/2,s,false,S.sl and 1 or .45)
        if bd.aim then U.hit(x,by+t.y*n,n,n,function() P.smash(i) end) end end
      lg.setScissor()
    end
    f:gap(n*5+14)
    local x=f.x for _,k in ipairs(data.REEL) do local p=bd.pts[k] if p then if not U.dry then A.icon(k,x,f.y,20) end U.text(tostring(p),x+23,f.y,50) x=x+30+U.width(tostring(p)) end end f:gap(26)
  end
  f:t(bd.pay,{f=bd.big and 'h' or 'm',a='c',c=bd.big and '#ffc83d' or nil})
  if bd.busy then f:btn('빨리 보기',function() bd.fast=true end) elseif bd.aim then f:btn('그만하고 보상 받기',cash) else
    local c,fr,no=E.spinCost(S),S.fest>0,S.spins>=E.perDay(S)
    f:btn(fr and '잔치 돌리기 ('..S.fest..'번, 점수 2배)' or no and '오늘은 여기까지' or c>0 and c..'냥으로 한 번 더 (가진 엽전 '..S.coin..')' or '오늘의 무료 놀이',P.spin,{go=true,off=not fr and (no or S.coin<c)}) f:btn('전장으로',P.unmod)
    f:btn(bd.rule and '규칙 접기' or '규칙과 확률',function() bd.rule=not bd.rule end,{f='s',h=34})
    if bd.rule then f:t('병사 셋과 자원 셋은 각각 15.5%, 도깨비불은 3.9%, 복주머니는 3.1%로 나옵니다. 연쇄가 이어지면 점수가 2, 3, 5, 8배로 커집니다. 다 멈추면 방망이로 한 칸을 깰 수 있고, 도깨비불을 깨면 둘레 아홉 칸이 터집니다. 병사는 8점에 1단, 20점에 2단, 44점에 승급, 100점에 최고 승급입니다. 터진 자리 옆의 복주머니를 '..C.spin.fest..'개 모으면 점수 2배 잔치가 3번 열립니다. 놀이로 온 병사는 군량을 먹지 않습니다.',{f='s',c=U.DARK.soft}) end
  end
end
------------------------------------------------------------ 신통 카드
local cd
function P.cards()
  local S,l=G.S,{} while S.chest>0 do for _,o in ipairs(E.openChest(S)) do l[#l+1]=o end end
  cd={o=E.offer(S,S.pend>1 and 4 or 3),s={},n=0,loot=l} if #l>0 then G.undo={} B.bake() X.fanfare(math.min(6,#l+1)) end
  if #cd.o==0 then S.pend=0 cd=nil G.save() return end G.mod={'cards'}
end
local function take(i)
  local S=G.S if cd.s[i] then return end local c=cd.o[i] E.addCard(S,c.id,c.r) cd.s[i]=true cd.n=cd.n+1 X.play'coin'
  if cd.n>=math.min(S.pend,#cd.o) then S.pend=0 cd=nil G.undo={} G.mod=nil G.save() G.next() end
end
function L.cards(f)
  local S=G.S if not cd then return end local n=math.min(S.pend,#cd.o)
  if #cd.loot>0 then local s={} for _,x in ipairs(cd.loot) do s[#s+1]=(x.r==4 and '진화! ' or '')..x.n end if not U.dry then A.icon('chest',f.x,f.y,30) end f:gap(math.max(36,U.text(table.concat(s,', '),f.x+38,f.y+2,f.w-38,{c='#ffc83d'})+8)) end
  f:h1('신통 고르기',{f='h'}) f:t('어젯밤 모은 혼으로 <b>'..n..'장</b>을 고릅니다'..(n>1 and ' ('..cd.n..'/'..n..')' or ''),{b='#ffc83d'})
  for i,c in ipairs(cd.o) do
    local d,l,ev,by=CARDS[c.id],S.cards[c.id] or 0,EVO[c.id],nil for _,k in ipairs(data.EVO_IDS) do if EVO[k].by==c.id and not S.evo[k] then by=k end end
    local syn=(d.by and C.build[d.by].n..' 인연 '..E.round(E.syn(S,c.id)*100)..'%' or '인연 없음')..(ev and not S.evo[c.id] and ', 3단+'..CARDS[ev.by].n..' 진화' or by and ', '..CARDS[by].n..'의 짝' or '')
    U.button(f.x+3,f.y+3,f.w-6,90,'',function() take(i) end,{off=cd.s[i],draw=function(x,y,w,h,ink,al)
      U.rect(x,y,5,h,RC[c.r],al) A.icon(c.id,x+12,y+14,46,false,al) U.text(d.n..(c.r>1 and ' +'..c.r or ''),x+68,y+6,w-140,{c=ink,bold=true,al=al}) U.text(d.t,x+68,y+28,w-128,{f='s',c=ink,al=al}) U.text(syn,x+68,y+h-21,w-76,{f='s',c='#a8f0c0',al=al})
      U.text(KN[c.r],x+w-66,y+7,60,{f='s',a='r',c=c.r>1 and '#ffc83d' or ink,al=al}) U.text(l..'→'..math.min(C.cardMax,l+c.r)..'단',x+w-66,y+24,60,{f='s',a='r',c=ink,al=al}) end}) f:gap(101)
  end
  f:t('짝이 되는 시설을 늘리고 증축할수록 인연이 올라 카드가 강해집니다.',{f='s',c=U.DARK.soft})
  f:btn('다시 뽑기 ('..C.reroll..'냥, 가진 엽전 '..S.coin..')',function() S.coin=S.coin-C.reroll cd.o=E.offer(S,S.pend>1 and 4 or 3) X.play'tick' end,{off=S.coin<C.reroll or cd.n>0})
end
------------------------------------------------------------ 보물궤
local got
local function open() local l=E.openChest(G.S) if not l then return end got=l L.t0=G.time G.undo={} G.save() B.bake() X.fanfare(#l+1) G.shake=#l*3 G.mod={'loot'} end
function L.chest(f)
  f:h1('보물궤',{f='h',a='c'}) local n=120+(math.floor(G.time*3)%2)*4 if not U.dry then A.icon('chest',f.x+(f.w-n)/2,f.y+124-n,n) end U.hit(f.x,f.y,f.w,126,open) f:gap(136)
  f:t('금빛 요괴가 떨어뜨렸다. '..(G.S.chest>1 and G.S.chest..'개 남음.' or ''),{a='c'}) f:btn('열기',open,{go=true}) f:t('하나, 셋, 다섯 가지 중 한 가지로 나옵니다.'..(#E.evoReady(G.S)>0 and ' <b>진화할 신통이 있습니다!</b>' or ''),{f='s',b='#ffc83d'})
end
function L.loot(f)
  local ev for _,x in ipairs(got) do ev=ev or x.r==4 end
  f:h1(ev and '신통이 진화했다!' or #got==5 and '다섯 가지 보물!' or #got==3 and '세 가지 보물!' or '보물을 얻었다',{f='h',a='c'}) loot(f,got)
  if G.S.chest>0 then f:btn('다음 보물궤 ('..G.S.chest..')',open,{go=true}) else f:btn('전장으로',P.unmod,{go=true}) end
end
------------------------------------------------------------ 승급 축하와 갈래 고르기
function L.party(f,q)
  f:h1(q.title,{f='h',a='c'}) local c=f.x+f.w/2
  if not U.dry then if q.fa then A.face(q.fa[1],q.fa[2],q.fa[3],c-130,f.y+30,72) A.face(q.fb[1],q.fb[2],q.fb[3],c+4,f.y,124) else A.icon(q.a,c-130,f.y+40,72) A.icon(q.b,c+4,f.y,120) end
    for i=0,11 do U.rect(c-42+i*1.5,f.y+56+i,3,24-i*2,'#ffc83d') end end f:gap(136)
  for _,r in ipairs(q.rows) do U.text(r[1],f.x,f.y+6,f.w*.36,{a='r'}) U.text(tostring(r[2]),f.x+f.w*.4,f.y+6,f.w*.2,{a='c',c=U.DARK.soft}) U.text(tostring(r[3]),f.x+f.w*.62,f.y,f.w*.38,{f='h',c='#ffc83d'}) f:gap(34) end
  f:gap(4) if q.t and q.t~='' then f:t(q.t,{a='c'}) end
  if q.job then f:btn('직업 고르러 가기',P.job,{go=true}) else f:btn('좋다',P.unmod,{go=true}) end
end
local EV=require'game.events'
function L.event(f,id)
  local S,e=G.S,EV.by[id] f:h1(e.n,{f='h',a='c'}) if not U.dry then A.icon(e.ic,f.x+f.w/2-40,f.y,80) end f:gap(90) f:t(e.t)
  for q=1,2 do local o=e[q] local known=G.meta.evs[id..q] f:btn(o[1],function() P.event(id,q) end,{go=q==1 and known,off=o[4] and S[o[4][1]]<o[4][2],sub=known and '지난 봄의 기억: '..o[2] or '어떻게 될지 모른다',h=math.max(60,46+U.th2(known and '지난 봄의 기억: '..o[2] or '','s',f.w-18))}) end
  f:t('한 번 고른 선택은 다음 봄부터 결과가 보입니다.',{f='s',c=U.DARK.soft})
end
function L.eventend(f,id,q) local e=EV.by[id] f:h1(e.n,{f='h',a='c'}) if not U.dry then A.icon(e.ic,f.x+f.w/2-32,f.y,64) end f:gap(74) f:t(e[q][2],{a='c'}) f:btn('알겠다',P.unmod,{go=true}) end
function L.pick(f,i)
  local S=G.S local k=G.kOf(i) local bs=E.branches(S,i) if #bs<2 then G.mod=nil return end
  local hero=k==S.hero.id local o=E.at(S,i)
  f:h1(hero and '직업 고르기' or '갈래 고르기',{f='h',a='c'}) f:t(G.nameOf(k,bs[1]:sub(1,-2))..'의 앞길을 정합니다. '..(hero and '' or E.isU(k) and '비용은 신력 '..C.promoteCost[(o.pr or 0)+1]..'. ' or '비용은 목재 '..E.upCost(S,o)..', 명령 1. ')..'이번 판에서는 되돌리기로만 바꿀 수 있습니다.',{a='c'})
  local w=f.w/2-8 local info,h={},0
  for q,b in ipairs(bs) do
    local d={} for _,x in ipairs(G.peek(i,b)) do d[#d+1]=x[1]..' '..x[2]..'→'..x[3] end
    local nx={} for _,s in ipairs{'a','b'} do local t=data.TREE[k][b..s] if #b<2 and t then nx[#nx+1]=t.n end end
    info[q]={G.textOf(k,b),table.concat(d,'\n'),#nx>0 and '다음: '..table.concat(nx,', ') or ''}
    local hh=136 for _,s in ipairs(info[q]) do if s~='' then hh=hh+U.th2(s,'s',w-14)+6 end end h=math.max(h,hh)
  end
  for q,b in ipairs(bs) do local x=math.floor(f.x+3+(q-1)*(w+10))
    U.button(x,f.y+3,w-1,h,'',function() P.branch(i,b) end,{draw=function(a,y) A.icon(G.icon(k,b),a+(w-88)/2,y+8,88) U.text(G.nameOf(k,b),a+4,y+102,w-8,{a='c',bold=true}) local yy=y+128
      for n,s in ipairs(info[q]) do if s~='' then yy=yy+U.text(s,a+7,yy,w-14,{f='s',a='c',c=n==2 and '#ffc83d' or n==3 and U.DARK.soft or nil})+6 end end end}) end
  f:gap(h+14) f:btn(hero and '나중에 고르기' or '그만두기',P.unmod)
end
return L
