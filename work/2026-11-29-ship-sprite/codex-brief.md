# Codex 지시서: 우주선 픽셀아트 스프라이트

## 먼저 읽을 것
- `AGENTS.md`: 특히 0절 최우선 원칙과 0-1절 일하는 방식
- `work/2026-11-29-ship-sprite/MEMO.md`: 사용자가 정한 조건
- `main.tscn`: `Player` 노드 아래의 `Ship`(Polygon2D)과 `CollisionShape2D`
- `player.gd`: 참고용. 수정 금지

## 목표 (사용자 말 그대로)
> "우주선 스프라이트 코덱스한테 그려달라고 해줘"
>
> 그림체: "픽셀아트 (PNG)" / 크기: "지금 크기 유지" / 색: "하늘색 계열 유지" / 적용 범위: "그림 + 게임에 교체"

### 구체 조건
- **화면 크기**: 지금 삼각형과 같게 한다. 가로 44px, 세로 28px, Player 원점 기준으로 x -22~22, y -14~14.
- **원본 해상도**: 22x14px로 그리고, Sprite2D의 `scale = Vector2(2, 2)`로 키운다.
- **모양**: 위쪽(-y)을 향한 우주선이다. 기존 삼각형과 비슷한 실루엣(위가 뾰족하고 아래가 넓음)이어야 충돌 범위와 맞아 보인다.
- **색**: 하늘색 `#59D9FF`(지금 색 `Color(0.35, 0.85, 1)`)을 주색으로 쓴다. 같은 계열의 밝은 색·어두운 색 2~3단, 조종석 강조색 1개, 엔진 불꽃 1~2색을 쓴다. 전체 6~8색 이내로 한다.
- **배경**: 투명. 배경색은 어두운 남색 `Color(0.07, 0.08, 0.13)`이므로 외곽이 묻히지 않게 한다.
- **필터**: 이 Sprite2D에만 `texture_filter = Nearest`를 지정한다. 프로젝트 설정은 바꾸지 않는다.
- **PNG 만드는 방법**: 이 PC에는 Python이 없다. Godot 일회용 스크립트로 만든다.
  - 스크립트: `tools/once/author_ship_sprite-once.gd` (extends SceneTree, `Image.create`와 `set_pixel`로 그린 뒤 `save_png`)
  - 실행: `& "C:\Users\winte\OneDrive\Desktop\Godot_v4.7.2-stable_win64.exe" --headless --path . --script res://tools/once/author_ship_sprite-once.gd`
  - 결과: `art/sprites/ship.png`

## 고쳐도 되는 범위
- 새로 만들기: `art/sprites/ship.png`, `tools/once/author_ship_sprite-once.gd`
- 수정: `main.tscn`에서 `Player/Ship` 노드 하나만. Polygon2D를 같은 이름 `Ship`의 Sprite2D로 바꾸고, ext_resource로 `res://art/sprites/ship.png`를 연결한다.
- Godot이 자동으로 만드는 `.import`, `.uid` 파일

## 하면 안 되는 일
- 위 범위 밖 파일 수정·삭제
- `Player/CollisionShape2D`, `RectangleShape2D_player`(충돌 범위) 수정
- `player.gd`, `main.gd`, `block.gd`, `block.tscn` 수정
- `tests/`, `perf/`, `AGENTS.md`, `CLAUDE.md`, `.claude/`, `work/`의 다른 파일 수정. 단, 보고서 파일은 예외다.
- `project.godot` 수정
- git commit / push / 브랜치 변경
- 검사가 실패했는데 "통과"로 보고하기

## 끝나면 할 일
1. `.\tests\run.ps1 -Stage all` 실행
2. 보고서를 `work/2026-11-29-ship-sprite/codex-report.md`에 아래 형식으로 저장

## 보고 형식 (첫 줄은 반드시 셋 중 하나)
결과: 통과 | 실패 | 못 돌림
- 바뀐 파일:
- 돌린 검사와 결과:
- 그림 설명(실루엣, 사용한 색 목록):
- 못 한 것 / 걱정되는 점:
