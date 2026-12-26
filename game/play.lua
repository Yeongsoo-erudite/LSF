-- 플레이어의 행동과 하루의 흐름
local G,E,B,X,A,data=require'game.state',require'game.engine',require'game.board',require'game.sound',require'game.art',require'game.data'
local C,CH,TREE=data.C,data.CH,data.TREE
local P=G.act
local EV=require'game.events'
local HQ=E.HQ

------------------------------------------------------------ 첫 판에는 조금씩 열린다
local OPEN={beacon=1,lumber=1,farm=1,archer=1,spear=1,luck=2,monk=2,train=2,wall=3,sig=3,shrine=3,cannon=4,hire=4}
G.OPEN=OPEN
function G.lock(k) return G.meta.runs==0 and G.S and G.S.day<(OPEN[k] or 1) and G.S.hero.lv<9 end
local FIRST={'<b>벌목장</b>을 숲에, <b>둔전</b>을 들에 지어 보세요. 남은 명령으로 궁수와 창병을 모읍니다. 어려우면 <b>알아서 배치</b>를 누르세요.','<b>도깨비 놀이판</b>이 열렸습니다. 하루 한 번 무료입니다. 오른쪽 위 얼굴에서 주인공의 기술도 골라 보세요.','오늘부터 밤에 올릴 <b>불</b>을 고릅니다. 요괴는 두 방향에서 옵니다.','<b>포루</b>와 <b>품꾼</b>이 열렸습니다. 초록 화살표가 뜬 곳은 더 강하게 올릴 수 있습니다.'}
local HINT={'오른쪽 위 <b>얼굴</b>을 눌러 첫 기술을 고르세요. 왼쪽 위 <b>놀이판</b>은 매일 한 번 무료입니다.','봉수대 둘마다 하루 명령이 하나 늘고, 밤에 올릴 수 있는 <b>봉화 신호</b>도 늘어납니다. 쉬운 밤에는 풍년의 불로 수확을 불리세요.','오늘부터 두 방향에서 오고, 덩치 큰 우두머리도 섞여 있습니다. 붉은 화살표를 확인하세요.','부대를 눌러 <b>증원</b>하면 군량으로 병력이 열 명씩 늘어납니다. 남는 군량을 묵히지 마세요.','곁에 지키는 부대가 없는 봉수대는 요괴가 붙으면 꺼집니다. 끊기지 않게 우회로를 만드세요.','오늘 밤은 방향마다 우두머리가 하나씩 옵니다. 비기를 아껴 두세요.','오늘 밤은 세 방향에서 옵니다.','마지막 밤입니다. 이 장의 우두머리가 옵니다. 비기를 아껴 두세요.'}
local function hint(d) return G.meta.runs==0 and FIRST[d] or HINT[d] end

------------------------------------------------------------ 능력치와 미리보기
function G.stats(i)
  local S,r=G.S,E.round if i==HQ then
    local a={{'체력',E.hqMax(S)},{'빛',E.lightOf(S,i)..'칸'},{'하루 명령',E.maxCmd(S)}} local o=E.at(S,HQ)
    if E.gun(S,o)>0 then a[4]={'공격력',r(E.attack(S,o))} end return a end
  local o,a=S.occ[i],{} local u=E.isU(o.k)
  if not u and C.build[o.k].out then a[#a+1]={'하루 수확',r(E.yieldAt(S,o.k,i))} end
  if u or o.k=='cannon' or E.gun(S,o)>0 then a[#a+1]={'공격력',r(E.attack(S,o))} a[#a+1]={'사거리',E.range(S,o,i)..'칸'} end
  if o.k=='beacon' then a[#a+1]={'빛',E.lightOf(S,i)..'칸'} end a[#a+1]={'체력',r(E.hpOf(S,o))} return a
end
function G.statLine(i) local t={} for _,x in ipairs(G.stats(i)) do t[#t+1]=x[1]..' '..x[2] end return table.concat(t,', ') end
-- 올렸을 때 달라지는 것만 {이름, 전, 후}. 사본으로 시험해 본다
function G.peek(i,br)
  local S,b=G.S,G.stats(i) local c=E.copy(S) c.cmd,c.wood,c.sp=9,9999,9999
  if i~=HQ and E.isU(c.occ[i].k) then if c.occ[i].k=='hero' then E.job(c,br) else E.promote(c,i,br) end else E.upgrade(c,i,br) end
  G.S=c local a=G.stats(i) G.S=S
  local m,d={},{} for _,x in ipairs(b) do m[x[1]]=x[2] end
  for _,x in ipairs(a) do if m[x[1]]~=x[2] then d[#d+1]={x[1],m[x[1]]==nil and '없음' or m[x[1]],x[2]} end end return d
end
function G.kOf(i) if i==HQ then return 'hq',G.S.hqBr end local o=G.S.occ[i] if o.k=='hero' then return G.S.hero.id,G.S.hero.br end return o.k,o.br or '' end

------------------------------------------------------------ 창이 뜨는 차례: 승급 축하, 신통, 보물궤
function G.next()
  if G.mod then return end
  if #G.party>0 then X.fanfare(6) G.mod={'party',table.remove(G.party,1)}
  elseif G.phase=='day' and G.S and not G.ov then if G.S.ev then G.mod={'event',G.S.ev} elseif G.S.pend>0 then P.cards() elseif G.S.chest>0 then G.mod={'chest'} end end
end
function P.unmod() if G.S and G.S.sl then return end G.mod=nil G.next() end
local function did() G.save() B.bake() end
local function boost(i,big) if not i then return end B.up(i,big) if big then X.fanfare(6) G.shake=12 else X.play'bell' end end
local function heroParty(T0)
  local S=G.S local T,h,id=E.heroT(S),C.heroTier,S.hero.id if T<=T0 then return end
  table.insert(G.party,{title=G.heroName(id)..', '..G.HT[T],fa={id,T0,S.hero.br},fb={id,T,S.hero.br},rows={{'공격력',h.atk[T0+1]..'배',h.atk[T+1]..'배'},{'체력',h.hp[T0+1]..'배',h.hp[T+1]..'배'},{'한 번에 공격',(T0+1)..'마리',(T+1)..'마리'}},t=E.heroPend(S) and '이제 새 직업을 고릅니다.' or '',job=E.heroPend(S)})
end

------------------------------------------------------------ 판 시작과 끝
function P.begin()
  local ch=G.meta.ch G.meta.chs=G.meta.chs or {} if not G.meta.chs[tostring(ch)] and STORY then G.meta.chs[tostring(ch)]=1 STORY.chapter(ch,P.begin) return end
  if G.S and G.log then G.logEnd('포기') end
  G.S=E.newRun(G.meta,love.math.random(1,2^31-1),G.meta.hero) G.hist={E.copy(G.S)} G.fx={} G.logStart()
  G.N,G.phase,G.tool,G.sel,G.moving,G.merging,G.undo,G.msg,G.dark,G.ov,G.mod=nil,'day',nil,nil,nil,false,{},hint(1),0,nil,nil did()
end
function P.resume() if not G.log then G.logStart() end if G.N then G.phase='night' G.paused=false else G.phase='day' end if G.msg=='' then G.msg=hint(G.S.day) end G.ov=nil B.bake() G.next() end
local function finish()
  local m,S=G.meta,G.S m.runs=m.runs+1 m.best=math.max(m.best,E.nights(S))
  if S.fin=='win' then m.wins=m.wins+1 if S.ch>m.clear then m.clear=S.ch if S.ch<6 then m.ch=S.ch+1 end end end
  -- 잃은 부대는 다음 봄의 원귀가 된다. 되찾은 부대는 명단에서 지운다
  local back,l={}, {} for _,g in ipairs(S.ghosts or {}) do if g.done and g.nm then back[g.nm]=true end end
  for _,f in ipairs(S.fallen or {}) do if f.nm and not back[f.nm] then l[#l+1]=f back[f.nm]=true end end for _,f in ipairs(m.fallen or {}) do if f.nm and not back[f.nm] then l[#l+1]=f back[f.nm]=true end end
  E.sort(l,function(a,b) return a.pr*20+a.xp+a.sz*4>b.pr*20+b.xp+b.sz*4 end) m.fallen={} for i=1,math.min(6,#l) do m.fallen[i]=l[i] end
  m.souls=m.souls+E.reward(S) m.hx[S.hero.id]=(m.hx[S.hero.id] or 0)+E.nights(S) G.hist={} G.logEnd(S.fin=='win' and '승리' or S.fin=='lose' and '패배' or '포기')
end
function P.accept() finish() G.last=G.S G.S=nil G.save() G.note2=nil G.phase='result' G.ov='result' end
function P.drop() if G.N then G.S=G.duskS G.N=nil end if G.S and G.S.day>1 then finish() end G.S=nil G.log=nil G.hist={} G.mod=nil G.save() G.phase='title' G.ov='choose' end
local function goTo(d)
  local left=G.S.rew-1 G.S=E.copy(G.hist[d]) G.S.rew=left while #G.hist>d do table.remove(G.hist) end
  G.N,G.phase,G.tool,G.sel,G.moving,G.undo,G.dark,G.ov=nil,'day',nil,nil,nil,{},0,nil
  G.msg=G.ORD[d]..' 날 아침으로 돌아왔습니다. 불씨를 '..left..'번 더 쓸 수 있습니다.' did()
end
function P.rewind() if G.S.rew>0 and G.hist[G.S.day-1] then goTo(G.S.day-1) end end
function P.redo() goTo(G.S.day) end

------------------------------------------------------------ 낮
function P.tool(k) G.tool=G.tool~=k and k or nil G.sel,G.moving=nil,nil end
function P.desel() G.sel,G.moving,G.tool=nil,nil,nil end
function P.cancel() G.moving=nil end
function P.move() G.merging=false G.moving=G.sel end
function P.absorb() G.merging=true G.moving=G.sel end
function P.undo() if #G.undo>0 then G.S=table.remove(G.undo) G.sel,G.moving=nil,nil did() end end
local function try(f,snd) G.snap() if f() then if snd then X.play(snd) end else G.unsnap() end did() end
function P.grow() local i=G.sel G.snap() if E.grow(G.S,i) then did() B.up(i,false) X.play'bell' G.msg='' else G.unsnap() end end
function P.raze() G.snap() E.raze(G.S,G.sel) G.sel=nil G.msg='치웠습니다.' did() end
function P.charm() try(function() return E.charm(G.S,G.sel) end,'bell') end
function P.trade(f) try(function() return E.trade(G.S,f) end,'coin') end
function P.hire() try(function() return E.hire(G.S) end,'coin') end
function P.toil() try(function() return E.toil(G.S) end) end
function P.explore() local r=E.explore(G.S,G.sel) if r then G.msg=r G.undo={} G.sel=nil X.play'coin' end did() end
function P.learn(id) try(function() return E.learn(G.S,id) end,'bell') end
function P.unlearn() try(function() E.unlearn(G.S) return true end) end
function P.auto() G.snap() local n=E.auto(G.S) local g=E.autoGrow(G.S) if n+g==0 then G.unsnap() G.msg='지금 자원으로는 더 할 일이 없습니다.' else G.msg='명령 '..n..'개를 알아서 썼습니다.'..(g>0 and ' 병력도 <b>'..g*C.grow.men..'명</b> 늘렸습니다.' or '')..' 마음에 들지 않으면 되돌리기를 누르세요.' X.play'build' end P.desel() did() end
function P.foe()
  P.desel() local c,o,S={},{},G.S for _,e in ipairs(E.waves(S)) do if not c[e.k] then o[#o+1]=e.k end c[e.k]=(c[e.k] or 0)+1 end
  for i,k in ipairs(o) do o[i]=C.enemy[k].n..' '..c[k] end G.msg='<b>'..table.concat(o,', ')..'</b>. '..G.EDESC[S.plans[S.day].main] for _,g in ipairs(S.ghosts or {}) do if g.day==S.day and not g.done and g.nm then G.msg='오늘 밤, 지난 봄에 잃은 <b>'..g.nm..'</b>('..G.nameOf(g.k,g.br)..')가 원귀가 되어 온다. 쓰러뜨리면 제정신을 찾아 합류한다. '..table.concat(o,', ')..'.' end end
end
function P.train()
  local S=G.S local l,T0=S.hero.lv,E.heroT(S) G.snap() if not E.train(S) then G.unsnap() return end
  boost(E.heroAt(S),E.heroT(S)>T0) heroParty(T0) if #G.party>0 then G.after(.5,G.next) end
  G.msg=S.hero.lv>l and '<b>'..G.heroName(S.hero.id)..'</b> '..S.hero.lv..'단이 되었다! 얼굴을 눌러 기술을 고르세요.' or '수련했다. 다음 단까지 경험 '..(E.need(S.hero.lv)-S.hero.xp)..'.' P.desel() did()
end
-- 갈래가 둘이면 고르는 창을 띄우고, 하나면 바로 올린다
local function apply(i,br)
  local S=G.S local k,b0=G.kOf(i) local o=S.occ[i] local hero,unit=o and o.k=='hero',o and i~=HQ and E.isU(o.k)
  local rows,T=G.peek(i,br),E.heroT(S) G.snap()
  local ok if hero then ok=E.job(S,br) elseif unit then ok=E.promote(S,i,br) else ok=E.upgrade(S,i,br) end
  if not ok then G.unsnap() return end
  local _,b1=G.kOf(i) G.sel=i did() boost(i,b1~=b0)
  if b1~=b0 then
    local p={title=G.nameOf(k,b1),rows=rows,t=G.textOf(k,b1),job=hero and E.heroPend(S)}
    if hero then p.fa,p.fb={k,T,b0},{k,T,b1} else p.a,p.b=G.icon(k,b0),G.icon(k,b1) end
    table.insert(G.party,p) G.after(.6,G.next)
  end
end
function P.upgrade() local i=G.sel if not E.canUp(G.S,i) then return end if #E.branches(G.S,i)>1 then G.mod={'pick',i} else apply(i) end end
function P.promote() if E.canPro(G.S,G.sel) then G.mod={'pick',G.sel} end end
function P.job() G.mod=nil local i=E.heroAt(G.S) if i and E.heroPend(G.S) then G.ov=nil G.mod={'pick',i} end end
function P.branch(i,b) G.mod=nil apply(i,b) end
-- 지도를 눌렀을 때
function P.cell(b)
  local S=G.S
  if G.phase=='night' then if b and G.N and not G.paused and E.toss(S,G.N,b) then G.rec'toss' X.play'ult' B.drain() end return end
  if G.phase~='day' then return end
  if G.moving and G.merging then
    if not b or b==G.moving then return end
    if not E.canAbsorb(S,G.moving,b) then G.note='같은 종류의 병사에게만 합칠 수 있습니다. 표시된 병사를 누르세요.' return end
    local u=S.occ[b] local l,a0,h0=E.ulv(u),E.attack(S,u),E.hpOf(S,u) G.snap() E.absorb(S,G.moving,b) G.rec'merge' G.moving=nil did() boost(b,false)
    local v=S.occ[b] G.sel=nil G.msg=('<b>%s</b>에게 합쳤습니다. %d단→<b>%d단</b>, 공격력 %.1f→<b>%.1f</b>, 체력 %d→<b>%d</b>. 되돌리기로 취소할 수 있습니다.'):format(G.nameOf(v.k,v.br),l,E.ulv(v),a0,E.attack(S,v),h0,E.hpOf(S,v)) return
  end
  if G.moving then if b then G.snap() if E.move(S,G.moving,b) then G.sel=b G.moving=nil X.play'build' did() else G.unsnap() G.moving=nil G.sel=b end end return end
  if G.tool and b and E.can(S,G.tool,b) and E.afford(S,G.tool) then
    G.snap() E.build(S,G.tool,b) X.play'build' G.msg=''
    if not E.afford(S,G.tool) then G.msg=S.cmd>0 and '자원이 모자랍니다. 다른 명령을 내리거나 해 질 녘으로 가세요.' or '오늘 명령을 모두 썼습니다. 해 질 녘으로 가세요.' G.tool=nil end did() return
  end
  G.tool=nil G.sel=G.sel~=b and b or nil
end

------------------------------------------------------------ 해 질 녘과 밤
function P.dusk() P.desel() if G.lock'sig' then P.sig(G.S.day==2 and G.S.wood>=8 and 2 or 1) return end G.phase='dusk' end
function P.back() G.phase='day' end
------------------------------------------------------------ 봉화 신호와 불 끄기
function P.sign(k) if G.N and not G.paused and E.sign(G.S,G.N,k) then G.rec('sign'..k) X.play('drum') G.after(.15,function() X.play'drum' end) if k==5 then X.play'ult' G.shake=12 end B.drain() end end
function P.dim() local N=G.N if not N or G.paused then return end if N.dim then E.relight(G.S,N) X.play'ult' G.shake=8 elseif E.dim(G.S,N) then G.rec'dim' X.play'bell' end B.drain() end
------------------------------------------------------------ 낮의 사건
function P.event(id,q) local S,o=G.S,EV.by[id][q] G.meta.evs[id..q]=1 S.ev=nil o[3](S,E) G.mod={'eventend',id,q} X.play'coin' G.undo={} G.hist[S.day]=E.copy(S) G.save() B.bake() end
function P.sig(k)
  local c=E.copy(G.S) local n=E.startNight(G.S,k) if not n then return end
  G.duskS,G.N,G.undo,G.phase,G.paused,G.acc=c,n,{},'night',false,0 local s={} for i,e in ipairs(n.sp) do s[i]='e:'..e.k end G.see(s) X.play'drum' local n=0 for _,e in ipairs(G.N.sp) do n=n+E.horde(G.S,e) end G.foes=n G.banner={t=G.time,k=G.S.plans[G.S.day].main,a=G.ORD[G.S.day]..' 밤',b='아군 '..E.army(G.S)..'명, 요괴 '..n..'마리'}
end
function P.speed(k) G.speed=k G.meta.speed=k end
function P.pause() G.paused=not G.paused end
function P.ult() if E.ult(G.S,G.N) then X.play'ult' G.shake=10 B.drain() end end
local function dawn()
  local S,N=G.S,G.N local d0,T0,lv=S.day,E.heroT(S),{} for i=1,#S.occ do local o=S.occ[i] lv[i]=o and C.unit[o.k] and E.ulv(o) end
  local r=E.endNight(S,N) G.logDay{day=d0,night=E.round(N.t),kills=N.kills,left=#N.en+#N.sp,lost=#N.lost,combo=N.best,hq=E.round(S.hq),lv=S.hero.lv,sig=S.sig} G.N,G.duskS=nil,nil
  S.best=math.max(S.best or 0,N.best)
  if S.fin=='lose' and S.rew>0 and G.hist[d0] then G.phase='fallen' G.ov='fallen' return end
  if S.fin then P.accept() return end
  S.ev=E.eventOf(S,EV.list)
  G.hist[S.day]=E.copy(S) if r.lvUp>0 then X.play'bell' end
  local f=r.food-r.up G.phase='day' G.sel=nil
  G.msg='새벽: 목재 +'..r.wood..', 군량 '..(f>=0 and '+' or '-')..math.abs(f)..', 신력 +'..r.sp..(r.lost>0 and '. 잃은 곳 '..r.lost or '')..'.'..(r.lvUp>0 and ' <b>'..G.heroName(S.hero.id)..' '..S.hero.lv..'단!</b>' or '')..(r.fell and ' 주인공이 쓰러져 절반의 체력으로 돌아왔다.' or '')..(#r.back>0 and ' <b>'..table.concat(r.back,', ')..'가 제정신으로 돌아와 합류했다!</b>' or '')..(S.hungry and ' <b>군량이 떨어졌다!</b>' or ' '..hint(S.day))
  did() for i=1,#S.occ do local o=S.occ[i] if lv[i] and o and C.unit[o.k] and E.ulv(o)>lv[i] then B.up(i,false,.02) end end heroParty(T0) G.after(.3,G.next)
end
function G.update(dt)
  if G.phase~='night' or not G.N or G.paused or G.ov or G.mod then return end
  G.acc=G.acc+dt*G.speed local k=0
  while G.acc>=C.step and k<12 and G.N.over==0 do E.step(G.S,G.N) G.acc=G.acc-C.step k=k+1 end
  if G.N.phase then local p=G.N.phase G.N.phase=nil G.banner={t=G.time,k=p.k,a='둘째 싸움',b=p.t,long=true} G.shake=16 X.play'drum' X.play'ult' end
  B.drain() if G.N.over>0 then dawn() end
end
function P.menu() if G.N then G.paused=true end G.ov='title' end
function P.close() if G.S and (G.phase=='day' or G.phase=='night' or G.phase=='dusk') then G.ov=nil G.next() else G.ov='title' end end
return P
