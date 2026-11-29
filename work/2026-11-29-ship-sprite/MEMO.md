# 우주선 스프라이트 작업 메모

## 사용자가 정한 것

- **2026-11-29**: "우주선 스프라이트 코덱스한테 그려달라고 해줘"
- **2026-11-29** 질문에 대한 답:
  - 그림체: "픽셀아트 (PNG)"
  - 크기: "지금 크기 유지" (가로 44, 세로 28, 충돌 범위 그대로)
  - 색: "하늘색 계열 유지"
  - 적용 범위: "그림 + 게임에 교체"

- **2026-11-29**: "신뢰 등록해줘" → `codex exec --trust`로 등록함. 하지만 read-only는 그대로였다. 원인은 Windows 샌드박스가 없는 것이었다(`codex doctor`: `sandbox backend disabled`).
- **2026-11-29**: 방식 선택에서 "글로만 받기 (추천)"을 고름 → Codex가 스크립트를 글로 주고, Claude가 저장·실행·검증한다.

## 회차 기록

| 회차 | Codex 보고 | Claude 검증 | 파일 |
|---|---|---|---|
| 0 (파일 쓰기 방식) | 못 돌림 | read-only라 아무것도 못 함. 한글 지시서도 깨짐 | `codex-brief.md`, `codex-last-message.md` |
| 1 | 통과 | **실행 불가**: 14줄 중 8줄이 22글자가 아님. 좌우 비대칭 | `codex-brief-text.md`, `codex-report-round1.md` |
| 2 | 통과 | 실행됨(22x14 PNG). 하지만 불꽃 2개, 외곽선이 배경과 같은 색, 조종석 없음. 보고에 쓴 C·D가 도안에 없음 | `codex-report-round2.md`, `round2-*` |
| 3 | 못 돌림 | 절반 안에 우주선 전체를 그려서, 뒤집으면 두 대가 됨. 실행하지 않음 | `codex-brief-text-round3.md`, `codex-report-round3.md` |

→ 3회차 후 멈추고 사용자에게 보고함. 게임에는 적용하지 않았다.

- **2026-11-29**: 다음 방법으로 "2회차를 내가 고치기"를 고름. → **AGENTS.md 4절 "그림은 Codex에게" 규칙의 예외**로, Claude가 2회차 도안을 직접 고친다.
  - 고친 것: 불꽃을 가운데 1개(4px)로, 외곽선 `K`를 `#101522`에서 `#1F5A80`으로, 조종석 `C`와 어두운 면 `D` 추가, 날개 아래 외곽선 추가.
  - 유지한 것: 실루엣, 주색·밝은 면·불꽃 색, HALF 14x11 대칭 구조.
  - 결과: `tools/once/author_ship_sprite-once.gd`를 1회 실행해 `art/sprites/ship.png`를 만들었다(잡티 0, 끊긴 조각 0, 한 덩어리). `main.tscn`의 `Player/Ship`을 Sprite2D(scale 2, Nearest)로 교체했다. 충돌 범위는 그대로다.
  - 검증: 테스트 P0·P1·봇 모두 통과. 렌더(`final-render.png`)와 확대(`final-preview-x16.png`)를 직접 열어 봤다. 그림이 괜찮은지는 사용자가 판단한다.

## 결정 대기 (내가 정한 것, 사용자 확인 필요)

- 원본 해상도는 22x14 픽셀이고, 2배로 키워 44x28로 보여 준다. 픽셀이 크게 보이는 정도는 바뀔 수 있다.
- PNG는 Codex가 Godot 일회용 스크립트(`tools/once/author_ship_sprite-once.gd`)로 만든다. 이 PC에는 Python이 없기 때문이다.
- 이 스프라이트에만 Nearest 필터를 쓴다. 프로젝트 전체 설정은 바꾸지 않는다.
