# LSF
The Last Signal Fire

## 마지막 봉화 (LÖVE 2D)

LÖVE 11.5로 만든 도트 그래픽 전략 인크리멘털 게임입니다.

1592년 봄, 봉화가 오르지 않은 조선을 배경으로 합니다. 역사를 바탕으로 한 허구이며 등장인물은 모두 가상입니다.

- 실행: [LÖVE 11.5](https://love2d.org)를 설치하고 이 폴더에서 `love .`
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
| `assets/sprites.png` | 도트 그림. 위치는 `game/atlas.lua` |

글꼴은 Galmuri(SIL OFL 1.1)이며 `assets/Galmuri-LICENSE.txt`에 사용 조건이 있습니다.
