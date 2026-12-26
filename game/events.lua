-- 낮의 사건. 고른 적이 있는 선택은 다음 봄부터 결과가 미리 보인다
-- 각 선택: {단추 글, 결과 글, 하는 일(S,E), 필요한 자원}
local function add(S,k,n) S[k]=math.max(0,S[k]+n) end
local function later(S,n,id) S.later=S.later or {} table.insert(S.later,{day=S.day+n,id=id}) end
local L={
 {id='refugee',ic='food',n='피란민 행렬',t='짐을 인 사람들이 산길을 넘어온다. 아이가 불빛을 보고 울음을 그친다.',
  {'군량을 나눠 준다','군량 15를 썼다. 이틀 뒤 이들이 창을 들고 돌아온다.',function(S) add(S,'food',-15) later(S,2,'thanks') end,{'food',15}},
  {'목책 짓기를 부탁한다','목재 18을 얻었다.',function(S) add(S,'wood',18) end}},
 {id='thanks',ic='spear',later=true,n='돌아온 피란민',t='며칠 전 밥을 나눠 준 사람들이 창을 깎아 들고 왔다.',
  {'반갑게 맞는다','창병 한 부대가 합류했다. 군량을 먹지 않는다.',function(S,E) E.putFree(S,'spear',5,0) end},
  {'농사를 맡긴다','군량 30을 얻었다.',function(S) add(S,'food',30) end}},
 {id='uibyeong',ic='archer',n='의병의 편지',t='이웃 고을 의병장이 화살이 떨어졌다며 사람을 보냈다.',
  {'목재를 보낸다','목재 16을 썼다. 고마움의 표시로 궁수 한 부대가 왔다.',function(S,E) add(S,'wood',-16) E.putFree(S,'archer',4,0) end,{'wood',16}},
  {'함께 싸우자고 한다','오늘 밤 봉화 불길이 가득 찬 채로 시작한다.',function(S) S.fl0=10 end}},
 {id='dokkaebi',ic='wild',n='도깨비의 씨름',t='길목에서 도깨비가 씨름을 하자고 조른다. 메밀묵 냄새가 난다.',
  {'왼쪽으로 넘긴다','도깨비는 왼쪽이 약하다! 엽전 14냥을 얻었다.',function(S) add(S,'coin',14) end},
  {'오른쪽으로 넘긴다','꼼짝도 안 한다. 진 값으로 엽전 6냥을 냈다.',function(S) add(S,'coin',-6) end}},
 {id='monkgate',ic='monk',n='불탄 절',t='그을린 일주문 앞에 승려들이 앉아 있다. 종만 겨우 건졌다고 한다.',
  {'종을 봉수대에 건다','신력 8을 얻었다.',function(S) add(S,'sp',8) end},
  {'함께 가자고 한다','승병 한 부대가 합류했다. 군량 10을 썼다.',function(S,E) add(S,'food',-10) E.putFree(S,'monk',4,0) end,{'food',10}}},
 {id='letter',ic='haste',n='젖은 장계',t='쓰러진 파발의 품에서 장계가 나왔다. 물에 젖어 반만 읽힌다.',
  {'대신 전하러 보낸다','하루 명령을 2 썼다. 사흘 뒤 답이 온다.',function(S) S.cmd=math.max(0,S.cmd-2) later(S,3,'reply') end,{'cmd',2}},
  {'읽을 수 있는 만큼 읽는다','적의 움직임을 알아냈다. 본진 체력을 30 되찾고 신력 3을 얻었다.',function(S,E) S.hq=math.min(E.hqMax(S),S.hq+30) add(S,'sp',3) end}},
 {id='reply',ic='chest',later=true,n='조정의 답',t='파발이 말을 갈아타며 돌아왔다. 봉인된 궤를 내려놓는다.',
  {'궤를 연다','보물궤 하나를 얻었다.',function(S) S.chest=S.chest+1 end},
  {'병사들에게 나눠 준다','모든 부대가 경험 4를 얻었다.',function(S,E) E.xpAll(S,4) end}},
 {id='well',ic='sp',n='마르지 않는 우물',t='무너진 마을 한가운데 우물에서 푸른 빛이 새어 나온다.',
  {'물을 길어 마신다','모든 부대가 경험 3을 얻었다.',function(S,E) E.xpAll(S,3) end},
  {'불씨를 비춰 본다','우물 속 얼굴이 웃는다. 신력 5를 얻고 본진 체력을 15 잃었다.',function(S) add(S,'sp',5) S.hq=math.max(1,S.hq-15) end}},
 {id='smith',ic='blade',n='떠돌이 대장장이',t='모루를 진 사내가 쇠만 있으면 무엇이든 만든다고 큰소리친다.',
  {'목재로 숯을 구워 준다','목재 20을 썼다. 신통 하나를 새벽에 더 고른다.',function(S) add(S,'wood',-20) S.pend=S.pend+1 end,{'wood',20}},
  {'품삯만 준다','엽전 8냥을 썼다. 오늘 명령이 2 늘었다.',function(S) add(S,'coin',-8) S.cmd=S.cmd+2 end,{'coin',8}}},
 {id='tigerfox',ic='luck',n='여우 고개',t='고운 여인이 길을 묻는다. 치마 끝에 흰 꼬리가 스친다.',
  {'모른 척 길을 알려 준다','여우가 웃으며 사라졌다. 엽전 9냥이 놓여 있다.',function(S) add(S,'coin',9) end},
  {'꼬리를 밟는다','여우가 울며 달아났다. 오늘 밤 요괴 하나가 금빛으로 나타난다.',function(S) S.goldx=(S.goldx or 0)+1 end}},
 {id='child',ic='fire',n='불을 든 아이',t='열 살쯤 된 아이가 봉수대에 불을 붙이겠다고 고집을 부린다.',
  {'횃불을 맡긴다','아이가 밤새 불을 지킨다. 이번 판 내내 봉화 불길이 더 빨리 찬다.',function(S) S.flx=(S.flx or 0)+.12 end},
  {'안전한 곳으로 보낸다','아이가 두고 간 보따리에 군량 20이 들어 있었다.',function(S) add(S,'food',20) end}},
 {id='graves',ic='bag',n='이름 없는 무덤',t='비석 없는 무덤이 줄지어 있다. 지난 봄에도 이 자리를 지난 것 같다.',
  {'이름을 새겨 준다','돌아온 원귀들의 힘이 이번 판 동안 약해진다.',function(S) S.calm=true end},
  {'술을 한 잔 올린다','복주머니 3개를 얻었다.',function(S) S.bag=S.bag+3 end}}}
local M={list=L,by={}} for _,e in ipairs(L) do M.by[e.id]=e end
return M
