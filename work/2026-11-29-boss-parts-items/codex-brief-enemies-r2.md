# Codex 지시서 (2회차): 잡몹 c_turret 하나 고치기

명령을 실행하려고 하지 말고, 답변 글로만 결과를 줘라. 저장·실행·검사·적용은 Claude가 한다.

## 먼저 읽을 것
- 1회차 지시서: `work/2026-11-29-boss-parts-items/codex-brief-enemies-r1.md`
- 1회차 네 코드: `work/2026-11-29-boss-parts-items/r1-author_enemies-once.gd`

## 1회차 실행 결과 (Claude가 직접 돌림)
- a_straight, a_sway, a_side, a_path, b_aimed, b_dive: 통과(크기·대칭·한 덩어리·잡티 모두 OK). **이 6개는 다시 만들지 않는다.**
- `SPRITE_FAIL c_turret row 5 width 26, expected 28` → c_turret 도안 6번째 줄(0부터 5)이 26글자.

## 할 일
- **c_turret 하나만** 만드는 GDScript 파일을 준다(28x16, 저장 경로 `res://work/2026-11-29-boss-parts-items/out/c_turret.png`, 나머지 조건은 1회차와 같음).
- 모든 줄을 정확히 28글자로. 고친 뒤 **줄마다 글자 수를 한 줄씩 적어서** 보고한다. 좌우 대칭이 깨지지 않게.
- 표는 `var`로 쓴다(`const` 안에 배열을 넣으면 오류가 날 수 있다).

## 보고 형식
첫 줄: `결과: 통과` | `결과: 실패` | `결과: 못 돌림`
1. ```gdscript 코드 블록 하나 (파일 전체)
2. 줄 수와 각 줄 글자 수
3. 못 한 것 / 걱정되는 점
