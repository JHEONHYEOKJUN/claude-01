---
name: codex-handoff
description: 그림이 필요한 작업(스프라이트, 배경, UI 그림, 아이콘, 이펙트 이미지 등)을 Codex에게 넘기고, 돌아온 결과를 직접 다시 확인한 뒤에만 커밋한다. 그림 작업을 시작할 때, 또는 art-loop 스킬이 한 회차의 그림을 만들 때 사용.
---

# Codex에게 그림 작업 넘기기

그림이 필요한 작업은 내가 직접 그리지 않고 Codex에게 넘긴다. 나는 **지시서를 쓰고, 결과를 검증하고, 커밋 여부를 정한다.**

## 0. 준비

- Codex CLI가 있는지 확인한다: `Get-Command codex`.
  - 없으면 여기서 멈추고 사용자에게 알린다. 대신 그리지 않는다.
  - 설치: `npm install -g @openai/codex`(2026-11-29 설치함). 로그인(`codex login`)은 사용자가 직접 한다.
- 작업 폴더를 만든다: `work/YYYY-MM-DD-작업이름/`. AGENTS.md 1절 참고.
- `git status`로 사용자가 직접 고친 파일이 있는지 확인하고, 그 파일은 "하면 안 되는 일"에 넣는다.

## 1. 지시서 쓰기: `work/<작업>/codex-brief.md`

아래 틀을 그대로 쓴다. 비어 있는 칸이 있으면 넘기지 않는다.

```markdown
# Codex 지시서: <작업 이름>

## 먼저 읽을 것
- AGENTS.md (특히 0절 최우선 원칙)
- <관련 씬/스크립트/기준 그림 경로>
- <art/reference/ 의 기준 그림, art/rubric.md 등>

## 목표 (사용자 말 그대로)
> "<사용자가 한 말을 고치지 말고 그대로 인용>"

## 고쳐도 되는 범위
- <예: art/sprites/player/*.png 새로 만들기·수정>
- <예: player.tscn 의 Sprite2D texture 경로만>

## 하면 안 되는 일
- 위 범위 밖 파일 수정·삭제
- 사용자가 직접 고친 파일 수정: <목록>
- tests/, perf/, AGENTS.md, CLAUDE.md, .claude/ 수정
- git commit / push / 브랜치 변경
- 검사가 실패했는데 "통과"로 보고하기

## 끝나면 할 일
1. `.\tests\run.ps1` 실행
2. 보고서를 `work/<작업>/codex-report.md` 에 아래 형식으로 저장

## 보고 형식 (첫 줄은 반드시 셋 중 하나)
결과: 통과 | 실패 | 못 돌림
- 바뀐 파일:
- 돌린 검사와 결과:
- 못 한 것 / 걱정되는 점:
```

`통과`, `실패`, `못 돌림`의 뜻은 이렇다.
- **통과**: 목표대로 만들었고 검사도 통과했다.
- **실패**: 만들었지만 검사가 실패했거나, 목표를 못 맞췄다.
- **못 돌림**: 환경이나 권한 문제로 작업이나 검사를 실행하지 못했다.

## 2. 넘기기

```powershell
Get-Content -Raw work\<작업>\codex-brief.md | codex exec -C . --sandbox workspace-write -o work\<작업>\codex-last-message.md -
```

- `-`: 지시서를 stdin으로 읽는다.
- `-C .`: 프로젝트 폴더를 작업 루트로 쓴다.
- `--sandbox workspace-write`: 프로젝트 폴더 안에서만 쓸 수 있다. `danger-full-access`나 `--dangerously-bypass-*` 옵션은 쓰지 않는다.
- `-o`: Codex의 마지막 답을 파일로 저장한다. 보고서 본문은 지시서대로 `codex-report.md`에 저장된다.
- 확인한 버전은 codex-cli 0.172.0(2026-11-29)이다. 버전이 바뀌어 옵션이 안 맞으면 `codex exec --help`로 다시 확인하고 이 파일을 고친다.
- 로그인이 안 돼 있으면(`codex login status` → `Not logged in`) 사용자에게 `codex login`을 부탁한다. 로그인은 사용자가 직접 한다.

## 3. 결과 검증: Codex 보고를 믿지 말고 직접 확인

1. **보고 첫 줄**을 읽는다. `실패`나 `못 돌림`이면 커밋하지 않고, 사용자에게 그대로 전한다.
2. **바뀐 파일**을 본다: `git status --porcelain`, `git diff --stat`.
   - 범위 밖 파일이 바뀌었으면 커밋하지 않고 사용자에게 알린다. 마음대로 되돌리지 않는다.
3. **검사**를 내가 다시 돌린다: `.\tests\run.ps1`.
4. **렌더**를 직접 본다.
   ```powershell
   & $env:GODOT_PATH --path . --script res://tools/render_scene.gd -- --scene <씬> --out work/<작업>/render.png --frames 60
   ```
   만들어진 PNG를 Read로 열어 눈으로 확인한다. 그림이 안 보이거나, 깨졌거나, 엉뚱한 위치에 있지 않은지 본다.
5. 그림 품질을 반복해서 다듬는 작업이면 `art-loop` 스킬의 지표 스크립트도 돌린다.

## 4. 커밋

- 3번의 확인이 **모두** 통과했을 때만 커밋한다.
- 커밋 메시지에 "Codex 작업, Claude 검증"과 작업 폴더 경로를 적는다.
- 사용자에게는 "자동 검사는 통과했지만 그림이 괜찮은지는 직접 봐 달라"고 렌더 이미지와 함께 보고한다. AGENTS.md 0-3 참고.
- 푸시는 사용자가 요청할 때만 한다.
