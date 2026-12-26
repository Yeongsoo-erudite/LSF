-- 전장을 덮는 화면들. 함수 이름이 곧 G.ov 값이다
local G,E,U,A,X,data=require'game.state',require'game.engine',require'game.ui',require'game.art',require'game.sound',require'game.data'
local P,H,J=require'game.play',require'game.hud',require'game.json'
local C,CH,TREE,HEROES,CARDS,EVO,NODES,ROOTS,DIFF,SKILLS=data.C,data.CH,data.TREE,data.HEROES,data.CARDS,data.EVO,data.NODES,data.ROOTS,data.DIFF,data.SKILLS
local V={}
local function go(k) return function() G.ov=k end end
-- 글자 복사. 브라우저에서는 바깥 창에 띄워 직접 복사하게 한다
local function clip(t) if WEB.on then WEB.ask('copy',t,function() end) else love.system.setClipboardText(t) end end
local function soft(f,s) f:t(s,{f='s',c=U.th.soft}) end
function V.title(f)
  local m,S=G.meta,G.S local w=math.min(f.w-6,math.floor((U.H-U.top-U.bot)*.5*200/112)) local x=math.floor(f.x+(f.w-w)/2)
  w=w-w%2 local h=math.floor(w*.64) U.box(x,f.y+3,w,h) STORY.scene('title',G.time,x,f.y+3,w,h) f:gap(h+16)
  f:h1('마지막 봉화') f:t('1592년 봄, 부산에 난리가 났는데 봉화가 오르지 않았다. 요괴 어둑시니가 불빛을 삼킨 것이다. 살아남은 당신은 꺼지지 않는 불씨를 품었다. 쓰러질 때마다 난리 첫날로 되돌아온다. 여덟 밤을 버텨 봉화를 되살려라.')
  if S then f:btn(G.ORD[S.day]..' 날부터 이어하기',P.resume,{go=true}) f:btn('처음부터 다시 시작',go'restart') else f:btn('주인공 고르기',go'choose',{go=true}) end
  f:row{{'기억의 나무',go'tree',{sub='혼불 '..m.souls}},{'테크트리',go'tech'},{'도감',go'dex',{sub=G.dexCount()..'/'..G.DEXN}}}
  f:row{{'이야기 보기',function() STORY.intro(function() G.ov='title' end) end},{'놀이 방법',go'help'},{'저장 옮기기',function() G.note2=nil G.ov='saves' end}}
  f:row{{'배경음악 '..(m.nobgm and '꺼짐' or '켜짐'),function() m.nobgm=not m.nobgm G.save() end},{'효과음 '..(m.mute and '꺼짐' or '켜짐'),function() m.mute=not m.mute X.play'coin' G.save() end}}
  soft(f,'역사를 바탕으로 한 허구입니다. 등장인물은 모두 가상입니다.'..(m.runs>0 and ' 지금까지 '..m.runs..'판, 최고 '..m.best..'밤, 승리 '..m.wins..'번.' or ''))
end
local HELP={{'성장','<b>주인공</b>: 밤을 넘기거나 수련하면 단이 오르고 기술점을 얻습니다. 4·7·10단에서 크게 강해지고, 4단과 7단에서 직업을 고릅니다. 같은 주인공으로 오래 버틸수록 다음 판을 더 높은 단에서 시작합니다.','<b>부대</b>: 칸 아래 숫자가 병력입니다. 싸울수록 단이 오르고, 3단과 5단에서 두 갈래 중 하나로 승급합니다. <b>증원</b>하면 군량으로 열 명씩, 다섯 번까지 늘립니다. 병력이 늘면 공격력과 체력도 오르고, 싸우다 다치면 줄었다가 새벽에 다시 찹니다.','<b>시설과 본진</b>: 5단까지 증축합니다. 3단에서 갈래를 고르고, 5단에서 그 갈래를 완성합니다. 초록 화살표가 뜨면 올릴 수 있습니다.'},
 {'운','<b>도깨비 놀이판</b>: 매일 한 번 무료이고, 엽전으로 더 돌립니다. 같은 그림이 넷 이상 붙으면 터지고 연쇄가 이어질수록 점수가 커집니다. 마지막에 방망이로 한 칸을 깨 연쇄를 더 노리세요.','<b>신통</b>: 밤에 모은 혼으로 새벽에 카드를 고릅니다. 짝이 되는 시설을 늘리고 증축하면 강해집니다. 3단이 된 번개, 불꽃 고리, 급소는 짝이 있으면 보물궤에서 진화합니다.','<b>불덩이</b>: 밤에 지도를 누르면 4초마다 직접 던집니다.','<b>크게 보기</b>: 두 손가락으로 벌리거나 단추를 누르면 지도가 커지고, 끌어서 옮길 수 있습니다.','<b>보물궤</b>: 금빛 요괴와 우두머리를 잡으면 새벽에 엽니다.'},
 {'잘못 골랐을 때','그날 내린 명령은 <b>되돌리기</b>로 취소합니다. 탐색과 놀이판 뒤에는 그 이전으로 돌아갈 수 없습니다.','<b>어제로</b>를 쓰면 전날 아침으로 돌아갑니다. 한 판에 두 번이며, 본진이 무너진 뒤에도 쓸 수 있습니다.','시설과 병사는 옮길 수 있고, 치우면 비용의 75%를 돌려받습니다. 주인공의 기술은 낮에, 기억의 나무는 판 사이에 무료로 다시 고릅니다.'},
 {'밤의 지휘','<b>봉화 신호</b>: 불길을 써서 횃불을 1~5개 올립니다. 이어진 불빛 안의 부대만 따릅니다. 봉수대가 많을수록 불길이 빨리 차고, 더 큰 신호를 올릴 수 있습니다.','<b>불 끄기</b>: 요괴가 부대를 보지 못하고 지나칩니다. 충분히 끌어들인 뒤 켜면 잠시 훨씬 세게 칩니다. 본진은 여전히 맞으니 오래 끌지 마세요.','<b>둘째 싸움</b>: 우두머리는 체력이 반으로 줄면 싸우는 방식이 바뀝니다.'},
 {'함께 서기','<b>엄호</b>: 곁에 창병·승병·목책이 있는 궁수는 공격력 +30%. 홀로 선 궁수는 약해집니다.','<b>방진</b>: 창병끼리 붙으면 받는 피해가 줄어듭니다. 승병은 곁의 부대를 치료합니다.'},
 {'되풀이되는 봄','지난 판에 잃은 부대는 원귀가 되어 돌아옵니다. 쓰러뜨리면 그 모습 그대로 합류합니다.','낮의 사건은 한 번 골라 보면 다음 판부터 결과를 미리 알 수 있습니다.'},
 {'봉수망','봉수대는 주변 2칸을 밝히고, 건물과 부대는 밝은 칸에만 놓습니다. 곁에 지키는 부대가 없으면 요괴가 붙었을 때 꺼집니다.','붉은 화살표가 오늘 밤 요괴가 오는 방향입니다.','봉수대가 본진까지 이어지지 않으면 꺼집니다. 그 구역의 건물은 멈추고 부대 공격력은 절반이 됩니다.','본진에서 멀수록 수확이 늘지만 지키기 어렵습니다.'}}
function V.help(f)
  f:h1('놀이 방법') f:t('낮에 명령을 내려 준비하고, 밤 32초를 버팁니다. 여덟 밤을 넘기면 승리합니다. 져도 혼불을 얻어 더 강해집니다.')
  for _,s in ipairs(HELP) do f:h2(s[1]) for i=2,#s do U.rect(f.x+2,f.y+8,6,6,U.th.fire) f.x,f.w=f.x+16,f.w-16 f:t(s[i],{b=U.th.fire,gap=8}) f.x,f.w=f.x-16,f.w+16 end end
  f:h2('요괴') for _,k in ipairs{'spirit','fly','fast'} do f:item(k,'<b>'..C.enemy[k].n..'</b>',{G.EDESC[k]}) end f:btn('돌아가기',go'title',{go=true})
end
------------------------------------------------------------ 주인공, 장, 난이도 고르기
function V.choose(f)
  local m=G.meta local id=m.hero local h,ms=HEROES[id],E.mastery(m.hx[id]) local n=math.min(170,f.w*.46)
  U.box(f.x+3,f.y+3,n,n) A.bust(id,0,'',f.x+3,f.y+3,n) local tx,tw=f.x+n+18,f.w-n-18
  local y=f.y+U.text(G.heroName(id),tx,f.y,tw,{f='t'}) y=y+U.text(h.role,tx,y,tw,{c=U.th.soft})+4 U.text(h.st,tx,y,tw,{f='s'}) f:gap(math.max(n+14,y-f.y+U.th2(h.st,'s',tw)+8))
  f:grid(4,4,76,function(i,x,yy,w,hh) local k=data.HERO_IDS[i] U.button(x+3,yy+3,w-6,hh-6,'',function() m.hero=k X.play'tick' G.save() end,{on=k==id,draw=function(a,b,ww,_,ink) A.face(k,0,'',a+(ww-44)/2,b+2,44) U.text(HEROES[k].n,a,b+45,ww,{a='c',f='s',c=ink}) end}) end)
  f:t('<b>특기</b> '..h.pass..'\n<b>비기</b> '..h.un..'. '..h.ud..'\n<b>싸움</b> '..(h.melee and '앞에서 적을 붙잡는 근접전' or h.splash and '주변까지 맞히는 원거리 포격' or '사거리 3칸의 원거리 공격')..'. 체력 '..h.hp..', 공격력 '..h.atk..'\n<b>어울림</b> '..h.fit..(ms>0 and '\n<b>숙련</b> '..(ms+1)..'단에서 시작' or ''),{b=U.th.fire})
  f:btn('이름 바꾸기',function() if WEB.on then WEB.ask('name',m.names[id] or '',function(t) m.names[id]=t:gsub('[%c<>]',''):match('^%s*(.-)%s*$') G.save() end) return end G.edit={id=id,t=m.names[id] or ''} love.keyboard.setTextInput(true) G.mod={'name'} end,{f='s',h=34})
  f:h2('어디를 지킬까')
  f:grid(6,3,104,function(k,x,yy,w,hh) local op=k<=m.clear+1 U.button(x+3,yy+3,w-6,hh-6,'',function() m.ch=k X.play'tick' G.save() end,{on=k==m.ch,off=not op,draw=function(a,b,ww,_,ink,al)
    A.icon(CH[k].boss,a+(ww-48)/2,b+3,48,not op) U.text(k..'장',a,b+52,ww,{a='c',c=ink,al=al,bold=true}) U.text(op and CH[k].n or '앞 장을 깨면',a,b+73,ww,{a='c',f='s',c=ink,al=al}) if k<=m.clear then U.rect(a+ww-34,b,34,17,'#38a596') U.text('깼음',a+ww-34,b,34,{f='s',a='c',c='#ffffff'}) end end}) end)
  local c=CH[m.ch] f:t(c.t..' 우두머리는 <b>'..C.enemy[c.boss].n..'</b>, '..c.c..'에게 약하다. 혼불 '..c.soul..'배.',{b=U.th.fire})
  local t={} for i,k in ipairs(data.DIFF_IDS) do t[i]={DIFF[k].n,function() m.diff=k X.play'tick' G.save() end,{on=k==m.diff}} end f:row(t) f:t(DIFF[m.diff].t)
  if #(m.fallen or {})>0 then local n={} for _,g in ipairs(m.fallen) do n[#n+1]=g.nm end f:h2('돌아올 원귀') f:t('지난 봄에 잃은 부대입니다. 둘째 밤부터 하나씩 나타나며, 쓰러뜨리면 합류합니다.') for _,g in ipairs(m.fallen) do f:item(G.icon(g.k,g.br),'<b>'..g.nm..'</b>',{G.nameOf(g.k,g.br)..', '..E.ulv(g)..'단'..(g.kl>0 and ', 요괴 '..g.kl..'마리를 쓰러뜨렸던 부대' or '')}) end end
  f:btn('이 사람으로 시작',P.begin,{go=true,h=54}) f:btn('표지로',go'title')
end
------------------------------------------------------------ 탭: 주인공, 가진 것, 테크트리, 도감
local function tabs(f,c)
  local t={} for _,x in ipairs{{'hero','주인공',G.S},{'have','가진 것',G.S},{'tech','테크트리',true},{'dex','도감',true}} do if x[3] then t[#t+1]={x[2],go(x[1]),{on=x[1]==c,f=f.w<350 and 's' or 'm'}} end end f:row(t,42)
end
local function back(f) f:btn(G.S and (G.phase=='day' or G.phase=='night' or G.phase=='dusk') and '전장으로' or '돌아가기',P.close,{go=true}) end
function V.hero(f)
  local S,day=G.S,G.phase=='day' local h=S.hero local HR,T,pd=HEROES[h.id],E.heroT(S),E.heroPend(S) tabs(f,'hero')
  U.box(f.x+3,f.y+3,96,96) A.face(h.id,T,h.br,f.x+3,f.y+3,96) local tx,tw=f.x+116,f.w-116
  U.text(G.heroName(h.id),tx,f.y,tw,{f='t'}) U.text((T>0 and G.HT[T]..' ' or '')..G.nameOf(h.id,h.br)..' '..h.lv..'단',tx,f.y+46,tw) U.text(h.lv>9 and '더 오를 곳이 없다.' or '다음 단까지 경험 '..E.need(h.lv)-h.xp,tx,f.y+67,tw,{f='s',c=U.th.soft})
  U.rect(tx,f.y+90,tw,10,U.th.line) U.rect(tx+2,f.y+92,(tw-4)*(h.lv>9 and 1 or h.xp/E.need(h.lv)),6,'#ffc83d') f:gap(114)
  if pd then f:btn('새 직업 고르기',P.job,{go=true,off=not day}) end
  if T<3 then local t=C.heroTier f:t(('%d단에 <b>%s</b>: 공격력 %.1f배, 체력 %.1f배%s.'):format(t.at[T+1],G.HT[T+1],t.atk[T+2]/t.atk[T+1],t.hp[T+2]/t.hp[T+1],T<2 and ', 새 직업' or ''),{b=U.th.fire}) end
  f:h2('기술점 '..h.pt)
  for _,k in ipairs(SKILLS) do U.button(f.x+3,f.y+3,f.w-6,44,'',function() P.learn(k.id) end,{off=not day or h.pt<1 or h.sk[k.id]>2,draw=function(x,y,w,hh,ink,al)
    U.text(k.n,x+10,y+9,60,{c=ink,al=al,bold=true}) U.text(k.t,x+58,y+(hh-U.th2(k.t,'s',w-120))/2,w-120,{f='s',c=ink,al=al}) for i=0,2 do U.rect(x+w-54+i*16,y+14,12,12,'#ffc83d',al) if h.sk[k.id]<=i then U.rect(x+w-52+i*16,y+16,8,8,U.th.card) end end end}) f:gap(53) end
  f:gap(4) f:t('<b>'..HR.un..'</b> (신력 '..E.ultCost(S)..'): '..HR.ud,{b=U.th.fire}) f:t('<b>특기</b> '..HR.pass..(h.br~='' and '\n<b>직업</b> '..G.textOf(h.id,h.br) or ''),{b=U.th.fire}) if not day then soft(f,'기술과 직업은 낮에 고를 수 있습니다.') end
  back(f) local any=false for _,v in pairs(h.sk) do any=any or v>0 end f:btn('기술 다시 고르기 (무료)',P.unlearn,{off=not day or not any})
end
function V.have(f)
  local S,h=G.S,H.income() tabs(f,'have')
  f:grid(4,4,72,function(i,x,y,w) local r=H.RES[i] A.icon(r[1],x+(w-30)/2,y,30) U.text(tostring(S[r[1]]),x,y+31,w,{a='c',bold=true}) local d=h[r[1]] U.text(r[2]..(d~=0 and (d>0 and ' +' or ' ')..d or ''),x,y+53,w,{a='c',f='s',c=U.th.soft}) end)
  f:t('하루 명령 '..E.maxCmd(S)..', 본진 체력 '..E.round(S.hq)..'/'..E.hqMax(S)..', 복주머니 '..S.bag..'/'..C.spin.fest..', 잔치 '..S.fest..'번, 불씨 '..S.rew..'번 남음.')
  local function group(ks) local m,o={},{} for i=1,#S.occ do local u=S.occ[i] if u and E.has(ks,u.k) then local id=G.icon(u.k,u.br) if not m[id] then m[id]={u=u} o[#o+1]=id end table.insert(m[id],E.isU(u.k) and E.ulv(u) or u.lv or 1) end end
    table.sort(o) for _,id in ipairs(o) do local g=m[id] table.sort(g,function(a,b) return a>b end) f:item(id,'<b>'..G.nameOf(g.u.k,g.u.br)..'</b> '..#g,{G.textOf(g.u.k,g.u.br),table.concat(g,'단, ')..'단'}) end if #o==0 then soft(f,'아직 없습니다.') end end
  local cs=E.keep(data.CARD_IDS,function(k) return S.cards[k] end) E.sort(cs,function(a,b) return S.cards[a]>S.cards[b] end) f:h2('신통 카드 '..#cs)
  for _,k in ipairs(cs) do local d,ev=CARDS[k],S.evo[k] f:item(k,'<b>'..(ev and EVO[k].n or d.n)..'</b> '..S.cards[k]..'단'..(ev and ' 진화' or ''),{ev and EVO[k].t or d.t,(d.by and C.build[d.by].n..' 인연으로 위력 '..E.round(E.syn(S,k)*100)..'%' or '')..(EVO[k] and not ev and (d.by and '. ' or '')..CARDS[EVO[k].by].n..' 카드와 함께 3단이면 진화' or '')}) end if #cs==0 then soft(f,'밤에 혼을 모으면 새벽에 얻습니다.') end
  f:h2('병사 '..E.units(S)) group(data.UNITS) local n=1 for i=1,#S.occ do local o=S.occ[i] if o and not E.isU(o.k) then n=n+1 end end
  f:h2('시설 '..n) f:item(G.icon('hq',S.hqBr),'<b>'..G.nameOf('hq',S.hqBr)..'</b>',{G.textOf('hq',S.hqBr),S.hqLv..'단'}) group(data.BUILDS)
  local ns={} for _,d in ipairs(NODES) do if S.nodes[d.id] then local nm=d.n for _,x in ipairs(d.fork or {}) do if x[1]==S.fork then nm=x[2] end end ns[#ns+1]=nm end end local c=#ns
  for _,r in ipairs(data.ROOT_IDS) do if (S.root[r] or 0)>0 then ns[#ns+1]=ROOTS[r].n..' '..S.root[r]..'단' end end f:h2('기억의 나무 '..c) f:t(#ns>0 and table.concat(ns,', ') or '아직 없습니다.') back(f)
end
local tk local TKS={} for _,l in ipairs{data.HERO_IDS,data.UNITS,{'hq'},data.BUILDS} do for _,k in ipairs(l) do TKS[#TKS+1]=k end end
function V.tech(f)
  local S=G.S tk=tk or (S and S.hero.id or G.meta.hero) local hero,unit=HEROES[tk],C.unit[tk] tabs(f,'tech')
  local when=hero and {'4단','7단'} or unit and {'3단, 신력 3','5단, 신력 6'} or {'3단 증축','5단 증축'}
  f:grid(#TKS,7,60,function(i,x,y,w,h) local k=TKS[i] U.button(x+2,y+3,w-4,h-6,'',function() tk=k X.play'tick' end,{on=k==tk,draw=function(a,b,ww,_,ink) A.icon(G.icon(k,''),a+(ww-28)/2,b+3,28) U.text(HEROES[k] and HEROES[k].n or k=='hq' and '본진' or G.nameOf(k),a,b+33,ww,{f='s',a='c',c=ink}) end}) end,3) f:gap(4)
  local function now(b) if not S then return 0 end if hero then return S.hero.id==tk and S.hero.br==b and 1 or 0 end if tk=='hq' then return S.hqBr==b and 1 or 0 end local n=0 for i=1,#S.occ do local o=S.occ[i] if o and o.k==tk and (o.br or '')==b then n=n+1 end end return n end
  local function hof(b,w) return 104+U.th2(G.textOf(tk,b),'s',w-14) end
  local function node(b,x,y,w,h) local n=now(b) U.box(x,y,w,h,U.th.card,n>0 and '#ffc83d' or nil) A.icon(G.icon(tk,b),x+(w-60)/2,y+6,60,not G.meta.dex[tk..':'..b]) U.text(G.nameOf(tk,b),x,y+70,w,{a='c',bold=true}) U.text(G.textOf(tk,b),x+7,y+94,w-14,{f='s',a='c'}) if n>0 then U.rect(x+w-36,y-4,40,18,'#ffc83d') U.text((hero or tk=='hq') and '지금' or n..'곳',x+w-36,y-4,40,{f='s',a='c',c='#3b2540'}) end end
  local ln,cx=U.th.line,f.x+f.w/2 local rw=math.min(240,f.w*.7) local h0=hof('',rw) node('',math.floor(cx-rw/2),f.y+4,rw,h0) f:gap(h0+10)
  U.rect(cx-3,f.y-6,6,12,ln) f:gap(8) f:t(when[1]..': 둘 중 하나를 고른다',{f='s',a='c',gap=4}) local w=math.floor(f.w/2-10) local xs={f.x+3,f.x+f.w-w-3}
  U.rect(xs[1]+w/2-3,f.y,xs[2]-xs[1]+6,6,ln) local h1=math.max(hof('a',w),hof('b',w)) for i,b in ipairs{'a','b'} do U.rect(xs[i]+w/2-3,f.y,6,14,ln) node(b,xs[i],f.y+16,w,h1) end f:gap(h1+24)
  local h2,rows=0,{} for i,b in ipairs{'a','b'} do rows[i]={} for _,s in ipairs{'a','b'} do if TREE[tk][b..s] then table.insert(rows[i],b..s) h2=math.max(h2,hof(b..s,w)) end end U.rect(xs[i]+w/2-3,f.y-6,6,10,ln) U.text(when[2],xs[i],f.y+4,w,{f='s',a='c',c=U.th.soft}) end f:gap(26)
  local n=math.max(#rows[1],#rows[2]) for q=1,n do for i=1,2 do if rows[i][q] then node(rows[i][q],xs[i],f.y,w,h2) end end f:gap(h2+14) end
  soft(f,'그림자로 보이는 것은 아직 이뤄 본 적이 없습니다.') back(f)
end
local ds
function V.dex(f)
  local d,n=G.meta.dex,G.dexCount() local p=n/G.DEXN tabs(f,'dex') f:t('<b>'..n..'</b> / '..G.DEXN..' 밝혀냄',{f='h',b=U.th.fire,gap=4}) f:bar(p)
  f:grid(4,4,52,function(i,x,y,w,h) local r=G.DEXR[i] local on=p>=r[1] U.rect(x,y,w,h,on and '#ffc83d' or U.th.card2) local c=on and '#3b2540' or U.th.soft U.text(math.ceil(G.DEXN*r[1])..'개',x,y+3,w,{f='s',a='c',c=c,bold=true}) U.text(r[2],x+2,y+18,w-4,{f='s',a='c',c=c}) end)
  local i=ds and G.dexInfo(ds) if i then f:item(i.ic,'<b>'..(d[ds] and i.n or '???')..'</b>',{d[ds] and i.t or '아직 모른다. 단서: '..i.h},{dark=not d[ds]}) else f:t('칸을 누르면 설명이 나옵니다. 처음 밝힐 때마다 혼불 3개를 얻습니다.') end
  for _,g in ipairs(G.DEX) do local c=0 for _,id in ipairs(g[2]) do if d[id] then c=c+1 end end f:h2(g[1]..' '..c..'/'..#g[2]) local cols=math.max(7,math.floor(f.w/56))
    f:grid(#g[2],cols,50,function(q,x,y,w,h) local id=g[2][q] U.button(x+2,y+2,w-4,h-4,'',function() ds=id U.scroll.dex=0 X.play'tick' end,{on=id==ds,draw=function(a,b,ww,hh) A.icon(G.dexInfo(id).ic,a+(ww-34)/2,b+(hh-34)/2,34,not d[id]) end}) end,3) end back(f)
end
------------------------------------------------------------ 판의 갈림길
function V.restart(f)
  local S=G.S local r=S and S.day>1 and E.reward(S) or 0 f:h1('처음부터 다시') f:t('이번 판은 여기서 끝나고 난리 첫날로 돌아갑니다. '..(r>0 and '지금까지 버틴 만큼 혼불 '..r..'개를 받습니다.' or '아직 첫 밤을 넘기지 않아 혼불은 없습니다.'))
  f:btn('다시 시작하기',P.drop,{go=true}) if S then f:btn('이번 판 계속하기',P.resume) end
end
function V.fallen(f)
  local S=G.S f:h1('본진이 무너졌다') f:t(S.log[#S.log]) f:t('품속의 불씨가 아직 따뜻합니다. '..G.ORD[S.day]..' 날 아침으로 돌아가 다르게 싸워 볼 수 있습니다.')
  f:btn(G.ORD[S.day]..' 날 아침으로 돌아가기 ('..S.rew..'번 남음)',P.redo,{go=true}) f:btn('이 판을 마치고 혼불 '..E.reward(S)..'개 받기',P.accept)
end
function V.result(f)
  local S=G.last local w=S.fin=='win' f:h1(w and (S.ch==6 and '마지막 봉화가 타올랐다' or '봉화가 이어졌다') or '불이 꺼졌다')
  f:t(w and '여덟 밤이 지나고, 불빛이 북쪽 산마루로 건너간다. '..CH[S.ch].n..' 봉화를 지켜냈다.'..(S.ch<6 and ' 다음은 '..(S.ch+1)..'장, '..CH[S.ch+1].n..' 차례다.' or ' 어둑시니가 흩어지고, 다섯 갈래 봉화가 모두 목멱산에 닿았다. 되풀이되던 봄이 마침내 여름으로 흐른다.') or '품속의 불씨가 당신을 다시 난리 첫날 새벽으로 데려간다.')
  f:gap(REPORT.draw(S,f.x+8,f.y+4,f.w-16)+20) f:btn('장계를 그림으로 저장',function() G.note2=REPORT.export(S) end) if G.note2 then f:t(G.note2,{f='s'}) end
  local function r(a,b) f:t(a,{gap=0}) U.text(tostring(b),f.x,f.y-22,f.w,{a='r',bold=true}) U.rect(f.x,f.y+3,f.w,2,U.th.line) f:gap(10) end
  r('물리친 요괴 '..S.kills..'무리',E.round(S.kills*.4)) r('버틴 밤 '..E.nights(S)..' × 10',E.nights(S)*10) r('가장 넓었던 불빛 '..S.maxLit..'칸',E.round(S.maxLit*.4))
  if CH[S.ch].soul~=1 then r(S.ch..'장 보상','× '..CH[S.ch].soul) end if S.diff~='normal' then r('난이도 '..DIFF[S.diff].n,'× '..DIFF[S.diff].soul) end if w then r('승리 보너스','× 1.5') end if S.chest>0 then r('못 연 보물궤 '..S.chest..'개','+'..S.chest*10) end
  f:t('얻은 혼불 <b>'..E.reward(S)..'</b>',{f='h',b=U.th.fire}) f:btn('기억의 나무로',go'tree',{go=true}) f:btn('바로 다시 시작',go'choose')
end
function V.saves(f)
  f:h1('저장 옮기기') f:t('진행은 이 기기에 저절로 저장됩니다. 다른 기기나 웹판에서 옮겨 오려면, 그쪽 "저장 옮기기"에서 복사한 글자를 이 기기로 보내 복사한 다음 아래의 불러오기를 누르세요.')
  f:btn('내 저장 글자 복사',function() clip(G.exportCode()) G.note2=not WEB.on and '복사했습니다. 다른 기기에 붙여 넣어 불러오세요.' or nil end)
  f:btn('복사해 둔 글자 불러오기',function() local function done(t) G.note2=G.importCode(t) and '불러왔습니다. 표지에서 이어 하세요.' or '읽을 수 없는 글자입니다. 처음부터 끝까지 복사했는지 확인하세요. 지금 저장은 그대로 있습니다.' end
    if WEB.on then WEB.ask('load','',function(t) if t~='' then done(t) end end) else done(love.system.getClipboardText() or '') end end)
  soft(f,'불러오면 지금 이 기기의 진행을 덮어씁니다.')
  f:btn('플레이 기록 복사',function() local t={} for _,l in ipairs(G.logs) do t[#t+1]=l end t[#t+1]=G.log clip(J.encode(t)) G.note2=not WEB.on and '플레이 기록을 복사했습니다.' or nil end) soft(f,'기록에는 판마다 걸린 시간과 누른 단추, 밤의 결과만 담기며 이 기기에만 남습니다.')
  if G.note2 then f:t('<b>'..G.note2..'</b>',{b=U.th.fire}) end f:btn('돌아가기',go'title',{go=true})
end
V.tree=require'game.tree'.draw
function V.name(f)
  local e=G.edit local function done() G.meta.names[e.id]=e.t:match('^%s*(.-)%s*$') G.mod=nil G.edit=nil love.keyboard.setTextInput(false) G.save() end
  f:h1('이름 바꾸기',{f='h'}) U.box(f.x+3,f.y+3,f.w-6,44) U.text(e.t..(e.ime or '')..(math.floor(G.time*2)%2==0 and '_' or ''),f.x+14,f.y+14,f.w-28) U.hit(f.x,f.y,f.w,50,function() love.keyboard.setTextInput(true) end) f:gap(60)
  soft(f,'비워 두면 원래 이름 '..HEROES[e.id].n..'(으)로 돌아갑니다. 여덟 글자까지.') f:btn('정하기',done,{go=true}) G.edit.done=done
end
return V
