# Codex 지시서 (2회차): 아이템 캡슐 3종 고치기

명령을 실행하려고 하지 말고, 답변 글로만 결과를 줘라. 저장·실행·검사·적용은 Claude가 한다.

## 먼저 읽을 것
- 1회차 지시서: `work/2026-11-29-boss-parts-items/codex-brief-items-r1.md` (목표·크기·색·조건은 그대로)
- 1회차 네 코드(Claude가 실행한 그대로): `work/2026-11-29-boss-parts-items/r1-author_items-once.gd`
  - Claude가 고친 것은 문법 하나뿐: `const CAPSULE/WEAPON/HEART/SHIELD: Array[String]` → `var` (Godot 4.7에서 "isn't a constant expression" 오류).

## 1회차 실행 결과 (Claude가 직접 돌림)
```
SPRITE_FAIL item_w capsule row 16 has 15 columns
SPRITE_FAIL item_h capsule row 16 has 15 columns
SPRITE_FAIL item_s capsule row 16 has 15 columns
```
→ 캡슐 도안 16번째 줄(0부터 세면 16)이 15글자라서 세 그림 모두 저장되지 않았다.

## 할 일
- 캡슐 도안의 모든 줄을 **정확히 16글자**로 고친다. 고친 뒤 **모든 도안(CAPSULE, WEAPON, HEART, SHIELD)의 줄마다 글자 수를 한 줄씩 적어서** 보고한다.
- 좌우 대칭이 깨지지 않게 고친다(16번째 줄은 바로 위·아래 줄과 모양이 이어져야 한다).
- 표는 처음부터 `var`로 쓴다.
- 나머지(색, 상징, 크기, 저장 경로)는 1회차 그대로.

## 보고 형식
첫 줄: `결과: 통과` | `결과: 실패` | `결과: 못 돌림`
1. ```gdscript 코드 블록 하나 (파일 전체)
2. 도안마다 줄 수와 각 줄 글자 수
3. 못 한 것 / 걱정되는 점
