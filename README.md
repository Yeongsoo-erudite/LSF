# LSF
The Last Signal Fire

## 마지막 봉화 (LÖVE 2D)

LÖVE 11.5로 만든 도트 그래픽 전략 인크리멘털 게임입니다.

1592년 봄, 봉화가 오르지 않은 조선을 배경으로 합니다. 역사를 바탕으로 한 허구이며 등장인물은 모두 가상입니다.

- 실행: [LÖVE 11.5](https://love2d.org)를 설치하고 이 폴더에서 `love .`
- 아이폰: 사파리에서 https://yeongsoo-erudite.github.io/LSF/ 를 열고 공유 버튼에서 "홈 화면에 추가"
- 파일 하나로 묶기(안드로이드 등): `zip -9 -r last-beacon.love main.lua conf.lua game assets README.md`

| 파일 | 내용 |
| --- | --- |
| `game/data.lua` | 수치, 테크트리, 장, 카드 등 모든 값과 글 |
| `game/engine.lua` | 규칙과 전투 계산. 화면을 전혀 모른다 |
| `game/state.lua` | 상태, 저장, 도감, 플레이 기록 |
| `game/play.lua` | 플레이어의 행동과 하루의 흐름 |
| `game/board.lua` | 전장 지도와 효과 |
| `game/hud.lua` | 위쪽 자원 줄과 아래 명령판 |
| `game/luck.lua` | 도깨비 놀이판, 신통 카드, 보물궤, 승급 창 |
| `game/screens.lua`, `game/tree.lua` | 표지, 주인공, 테크트리, 도감, 기억의 나무 |
| `game/ui.lua`, `game/art.lua`, `game/sound.lua` | 화면 도구, 그림, 소리 |
| `game/music.lua`, `assets/bgm_*.ogg` | 배경음악 여섯 곡. `python3 tools/make_music.py`로 다시 만든다(numpy, scipy, ffmpeg 필요) |
| `game/events.lua` | 낮에 일어나는 사건과 선택지 |
| `game/report.lua` | 판이 끝날 때 쓰는 장계와 그림 저장 |
| `game/story.lua` | 도입 이야기와 장마다의 장면 |
| `assets/sprites.png` | 도트 그림. `python3 tools/make_art.py`로 다시 만든다(Pillow 필요) |

브라우저판은 LÖVE 엔진을 브라우저에서 돌리는 [love.js](https://github.com/Davidobot/love.js)(MIT)를 씁니다. `index.html`은 엔진을 켜는 시작 파일이고 게임은 모두 `game.love` 안의 Lua입니다. Lua를 고친 뒤에는 `game.love`를 다시 묶어야 반영됩니다: `zip -9 -r game.love main.lua conf.lua game assets README.md`. `love.js`는 저장을 바로 남기도록 한 줄, 소리를 한꺼번에 멈출 때 나던 엔진 오류를 세 군데 고쳤습니다.

글꼴은 Galmuri(SIL OFL 1.1)이며 `assets/Galmuri-LICENSE.txt`에 사용 조건이 있습니다.
