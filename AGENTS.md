# AGENTS.md: Sky Dodge 작업 규칙

> 규칙은 이 파일 한 곳에만 쓴다. `CLAUDE.md`는 `@AGENTS.md` 한 줄만 둔다.

## 0. 최우선 원칙 (항상 먼저 확인)

1. **최신 사용자 지시가 이 파일보다 우선한다.** 사용자의 최신 지시와 이 파일이 다르면 최신 지시를 따르고, 그 결정을 작업 폴더 메모에 적는다.
2. **사용자가 직접 고친 파일은 덮어쓰지 않는다.**
   - 작업 전에 `git status`로 확인한다. 내가 만들지 않은 미커밋 변경이 있는 파일, 또는 사용자가 고쳤다고 말한 파일은 손대기 전에 먼저 묻는다.
   - **다음 작업은 사용자의 최신 파일부터 읽는다.** 기억이나 이전 대화 내용으로 파일 내용을 짐작하지 않는다.
   - **`author_*`, `polish_*`, `*-once` 같은 일회 제작 스크립트는 이력이며 다시 돌리지 않는다.** 다시 돌리면 사용자가 그 뒤에 고친 결과를 덮어쓴다. 같은 작업이 또 필요하면 최신 파일을 기준으로 새로 만든다.
3. **자동 검사 통과는 재미나 미술 승인이 아니다.**
   - 테스트·성능·이미지 지표가 통과해도 "재미있다", "보기 좋다", "완성"이라고 보고하지 않는다. 재미와 미술은 사용자가 판단한다.
   - 보고할 때는 세 가지를 **나눠서** 말한다.
	 - **코드로 확인한 것**: 테스트, 봇, 지표, 로그
	 - **실제 화면·소리로 본 것**: 렌더 이미지를 직접 열어 본 것, 실행해서 본 것, 들어 본 것
	 - **확인하지 못한 것**: 해 보지 않았거나 할 수 없었던 것

## 0-1. 일하는 방식

1. **정보 없이 코딩하지 않는다.**
   - 무엇을, 왜, 어떻게 동작해야 하는지 불분명하면 임의로 가정해서 만들지 않는다.
   - 먼저 질문하고, 사용자와 함께 아이디어와 계획을 정리한 뒤에 구현한다.
   - 게임 동작, 규칙, 수치, 화면, 조작에 영향이 있는 것은 묻는다. 변수 이름이나 내부 구조처럼 결과에 드러나지 않는 것은 묻지 않고 정한다.
2. **무조건 동의하지 않는다.**
   - 구현 전에 문제점과 대안을 검토해서 함께 말한다. 동의할 때도 위험이 있으면 짚는다.
   - 매번 허락을 받으라는 뜻은 아니다. 문제가 없으면 검토 결과를 짧게 말하고 진행한다. 지시와 다른 방향이 낫다고 판단되면 진행 전에 묻는다.
3. **테스트만으로 완료라고 하지 않는다.**
   - 게임을 직접 실행하고, 화면과 동작을 가능한 만큼 확인한다.
   - 방법: 창을 띄워 실행하기, `tools/render_scene.gd`로 캡처해서 열어 보기, 필요하면 입력을 넣어 움직여 보기.
   - 직접 보지 못한 부분은 0-3의 "확인하지 못한 것"에 적는다.
4. **같은 실수를 반복하지 않는다.**
   - 실수하거나 새로 알게 된 점은 아래 **6. 배운 점**에 한 줄씩 남긴다.
   - 작업 전에 6절을 읽는다. 항목이 쌓이면(약 30줄 이상) 비슷한 것을 합쳐 중복을 줄인다.

## 1. 작업 메모

- 작업마다 폴더를 만든다: `work/YYYY-MM-DD-작업이름/`
- 작업 중에 새로 정한 것은 그 폴더의 `MEMO.md`에 **날짜**와 **사용자 말 그대로**(인용) 적는다.
- 내 추측이나 아직 안 정해진 것은 "결정 대기"로 따로 적고, 사용자 말과 섞지 않는다.

## 2. 프로젝트

- 엔진: Godot 4.7.2. 실행 파일은 `$env:GODOT_PATH`를 쓰고, 없으면 `C:\Users\winte\OneDrive\Desktop\Godot_v4.7.2-stable_win64.exe`.
- 화면 요소는 **씬의 노드로 구성**한다. 코드로 그리는 `_draw()`는 쓰지 않는다.
- 주요 파일:
  - `main.tscn` / `main.gd`: 진행. 5스테이지, 스테이지마다 시작 글자(2초) → 잡몹 30초 → 중간보스 → 잡몹 30초 → `WARNING`(2초) → 대형 보스 → `STAGE CLEAR`(2.5초, 체력 가득, 탄 갈래 유지) → 다음 스테이지, 5스테이지 뒤 `ALL CLEAR`. 오락실식(이어하기 없음): 로비 → 게임 → 결과창 → 로비, 새 판은 항상 1스테이지·점수 0·탄 갈래 0. 화면 상태는 `screen`(LOBBY·PLAY·RESULTS), 판 끝은 `_finish_run()`. 스테이지별 적 종류·움직임·생성 간격·편대·속도 배수는 `STAGES` 표에 있다. `fixed_seed`를 0이 아닌 값으로 주면 결과가 재현된다. 확인·테스트용: `first_stage`, `start_stage(n)`, `skip_intro()`, `skip_to_midboss()`, `skip_to_boss()`(중간보스도 지난 것으로 침).
  - `boss.gd` + `boss.tscn`: **중간보스** 5종(옛 스테이지 보스). 표 `BOSSES`·`PATTERNS`는 원래 값이고, 중간보스로 쓸 때 체력 `MID_HP_RATIO`(0.6)배·마지막 단계 없음. 그림은 `art/sprites/bosses/boss_<번호>.png`(Codex).
  - `big_boss.gd` + `big_boss.tscn`: **대형 보스** 5종(스테이지 끝). 본체(Body)가 화면 가로를 꽉 채우고 위쪽에서 출렁인다(맞아도 피해 없음, 부딪히면 피해). 부위(`boss_part.*`, 떠 있는 포대, 각자 체력·탄막, 부수면 500점)를 다 부수면 가운데 코어가 열리고(그 전에는 총알이 튕김) 코어를 잡으면 처치. 코어 체력 절반 이하면 더 자주 쏜다. 수치·부위 자리·탄막은 `BIG_BOSSES` 표, 코어 탄막은 중간보스 표의 마지막 단계. 그림 `art/sprites/bigboss/body_<n>.png`(576x80, 화면 2배)·`part_<n>.png`·`core_<n>_closed/open.png`(Codex). 확인·테스트용 `arrive_now()`·`debug_break_parts()`·`take_hit(n)`(부위부터 차례로).
  - 탄막 패턴(aimed·fan·ring·spiral·down)은 `pattern_runner.gd` 한 곳에서 실행한다(중간보스·부위·코어·본체 포가 같이 씀).
  - `player.gd`: 상하좌우 이동, 발사, 체력 3칸과 무적 시간. 무기 단계(W) 0~3: 1갈래 / 2갈래 / 2갈래 + 유도탄 포드 1 / 2갈래 + 포드 3(`SHOT_PATTERNS`·`POD_COUNTS`). 포드는 `main.tscn`의 `Player/Pods`(우주선 둘레를 반지름 `orbit_radius`·`orbit_period`초에 한 바퀴 돈다)(그림 `art/sprites/player/pod.png`), 유도탄은 `homing_missile.*`(그림 `missile.png`, 내 총알과 같은 레이어·그룹).
  - `enemy.gd` + `enemy_a/b/c.tscn`: 적 3종(직선형, 조준형, 포대형). 쏘는 방식(pattern)과 움직임(move: 직선, S자, 옆 등장, 돌진, 편대 곡선)이 따로 있다. 종류별 수치는 각 씬의 인스펙터에 있다.
  - 편대 경로: `main.tscn`의 `FormationPaths` 아래 Path2D 곡선(에디터에서 점을 끌어 바꿀 수 있다).
  - `powerup.*`: 파워업 캡슐 W(탄 갈래)·H(회복)·S(보호막, 켜지면 `main.tscn`의 `Player/Shield` 방패 모양 빛). 연사는 초당 10발 고정(`player.gd`의 `FIRE_INTERVAL`), 탄 갈래 단계는 `player.gd`의 `SHOT_PATTERNS`. 그림은 `art/sprites/items/`(같은 캡슐 + 안의 상징, Codex). 대형 보스가 떨군 것은 `magnet`으로 나에게 끌려온다.
  - 아이템 드롭(갤러그식, 무작위 없음): 스테이지마다 `main.gd`의 `CARRIERS` 표(시각·위치·종류·움직임·아이템)대로 나온 적만 아이템을 갖는다. 그림은 보통 적과 같고 둘레를 도는 빛 알갱이(`carrier_glow.*`)로 보인다. 중간보스·대형 보스는 반드시 W(`BOSS_DROP`) 1개.
  - 적 그림: 움직임마다 다른 그림. 연결은 `main.gd`의 `ENEMY_LOOKS`, 파일은 `art/sprites/enemies/`.
  - 효과: `explosion.*`(픽셀 폭발 6장면, 그림은 `art/fx/explosion.png`, Codex), `shake_camera.gd`(`main.tscn`의 `Camera`, 화면 흔들림). 크기·연쇄 폭발·흔들림 세기는 `main.gd`의 `FX_SCALE`·`BOSS_FX_*`·`SHAKE_*`. 효과 무작위(`fx_rng`)는 게임과 따로 쓴다. 맞을 때 깜빡임은 0.05초 밝게 → 최소 0.07초 원래대로(계속 맞아도 보이게, `boss.gd`·`enemy.gd`).
  - 보스전 배경: `main.tscn`의 `BossBackdrop`, 그림 `art/bg/boss_bg_<스테이지>.png`(Codex). 경고 동안 나타나고 보스를 잡으면 사라진다.
  - 배경: `main.tscn`의 `DeepSpace`(행성·은하, `deep_space.gd`, 게임과 따로 쓰는 무작위) → `Starfield`(CPUParticles2D 3겹).
  - 그림 검사: `tools/sprite_check.gd`(크기·대칭·한 덩어리·잡티), `tools/art_metrics.gd`.
  - `player_bullet.*`, `enemy_bullet.*`: 총알.
  - `input_setup.gd`: 입력 동작(move_left/right/up/down, fire, mute, pause=ESC) 등록. 게임과 봇이 같이 쓴다.
  - 메뉴(`main.tscn`의 `Menus` CanvasLayer, 일시정지 중에도 도는 `process_mode = ALWAYS`): `lobby.*`(START·RECORDS·SETTINGS·QUIT, 기록 보기 포함), `results.*`(결과창: 이번 판 + 상위 10위, 10위 안이면 이니셜 3글자 입력), `pause_menu.*`(ESC), `settings_menu.*`(음악·효과음 음량, 전체 화면, 조작 안내, 기록 지우기). 순위표 표시는 `record_table.*`·`record_row.tscn`, 버튼·패널 모양은 `ui_theme.tres`. 글자는 영어.
  - 저장: 순위표 `records.gd`(`user://records.json`, 10위까지, 같은 점수는 먼저 낸 기록이 위, 0점 제외), 설정 `game_settings.gd`(`user://settings.cfg`). 경로는 `main`의 `records_path`·`settings_path`.
  - `audio/*.wav` + `main.tscn`의 `Audio` 노드: 효과음 9종(발사, 적 피격, 폭발, 내 피격, 게임 오버, 시작음(Restart), 아이템, 경고, 스테이지 클리어)과 배경음악(보통 `BGM`, 보스전 `BossBGM` 공통 1곡). 소리마다 크기는 각 AudioStreamPlayer의 `volume_db`, 설정 화면 음량은 버스(`default_bus_layout.tres`의 `Music`·`SFX`)로 조절한다. 재생 기록은 `main.sound_log`에 남는다(테스트용).
  - 충돌 레이어: 1 플레이어, 2 적, 3 내 총알, 4 적 총알, 5 파워업.
- 전투 코드 = `main.*`, `player.*`, `enemy*`, `boss.*`, `player_bullet.*`, `enemy_bullet.*`, `powerup.*`, `explosion.*`, `shake_camera.gd`, `homing_missile.*`, `input_setup.gd`, `big_boss.*`, `boss_part.*`, `pattern_runner.gd`, `carrier_glow.*`.

## 3. 검사

| 명령 | 하는 일 |
|---|---|
| `.\tests\run.ps1` | 바뀐 파일을 보고 필요한 단계만 돌린다 |
| `.\tests\run.ps1 -Stage P0` / `P1` / `all` | 단계를 직접 고른다 |
| `.\perf\run_bench.ps1` | 성능 측정 + 회귀 비교 + `perf/PERF_LOG.md` 기록 |

- **P0**: 깨지면 게임이 안 되는 것(실행 → 로비 → START, 충돌 → 게임 오버 → 결과창 → 이니셜 → 로비 → 새 판, 스테이지 진행 → 중간보스 → 대형 보스 → 클리어 → 다음 스테이지 → 엔딩).
- **P1**: 게임 전반(HUD, 스테이지별 적, 중간보스·대형 보스 5종(부위·코어), 아이템 드롭 표, 파워업, 화면 밖 정리, 이동 범위, 재현성, 소리, 순위표, 로비·설정·일시정지·결과창).
- 테스트의 `make_main()`은 로비 없이(`start_in_lobby = false`) 스테이지 시작 글자(2초)도 건너뛰고 잡몹 구간에서 시작한다. 순위표·설정은 테스트 파일(`user://test_*`)을 매번 비우고 쓴다. 메뉴 조작은 `tap(action)`으로 실제 입력 경로를 탄다.
- **봇**: 보스(스테이지)마다 플레이어 조작(`move_*`, `fire`)만 쓰는 봇이 스테이지 시작부터 보스를 잡을 때까지 화면 없이 싸운다. 깼는지, 전체·보스전 시간, 잃은 체력, 처치 수를 `tests/results/bot_log.csv`에 남긴다(옛 형식 기록은 `bot_log_until_*.csv`, 블록 게임 시절은 `bot_log_dodge.csv`). 전투 코드가 바뀌면 자동으로 같이 돈다. 보스를 추가하면 `tests/bots/boss_bot.gd`의 `ENCOUNTERS`에 등록한다.
- 성능 측정 장면은 대형 보스 5의 코어가 열려 화난 상태(적 총알 평균 약 200개, 부위 단계는 약 43개)다(`perf/scenario.gd`).
- 성능을 고친 뒤에는 `perf/regression.gd`로 바꾸기 전과 결과가 같은지 확인한다. 기준을 일부러 바꿀 때만 `-UpdateBaseline`을 쓴다.

## 4. 역할 나누기

- **그림이 필요한 작업은 Codex에게 넘긴다**: `.claude/skills/codex-handoff/SKILL.md`.
  - Codex는 `통과` · `실패` · `못 돌림` 중 하나로 보고한다.
  - 결과는 내가 바뀐 파일 · 검사 · 렌더를 다시 확인한 뒤에만 커밋한다.
- **그림 반복 작업**은 루프로 돌린다: `.claude/skills/art-loop/SKILL.md`.

## 5. 커밋 · 푸시

- 해당 단계 검사가 통과한 뒤에만 커밋한다. 실패를 숨기고 커밋하지 않는다.
- 푸시는 사용자가 요청할 때만 한다. 원격은 `origin` = `JHEONHYEOKJUN/claude-01`(공개 저장소).

## 6. 배운 점 (주제별, 쌓이면 합치기)

> 2026-11-29 30줄에 닿아 주제별로 합쳤다. 원래 줄들은 git 기록(`c693488` 이전)에 남아 있다.

**작업 방식**
- 추측하지 말고 확인한다: 저장소 이름은 푸시 전에 실제로 있는지(`sky-dodge` 추측이 틀렸음), 도구 옵션은 설치된 버전의 `--help`로(codex exec 옵션을 짐작했음), Codex가 read-only면 `codex doctor`의 `sandbox backend`부터(신뢰 등록이 원인이라고 잘못 짐작했음), 고친 결과는 다시 넣기 전에 파일을 직접 본다(출력이 잘려 sed가 실패한 줄 알고 한 번 더 넣어 `"pause"` 키가 두 번 들어감).
- 같은 문제를 고칠 때는 비슷한 다른 곳도 같이 고친다(오디오 경고를 run.ps1만 고치고 run_bench.ps1을 빼먹어 "회귀 실패"로 잘못 기록됨).
- 실험으로 넣은 설정은 실패하면 바로 되돌린다(테스트 시작 시 음소거가 다른 테스트를 깨뜨림).
- 커밋은 `git add -A` 말고 바꾼 파일만 이름으로 add한다(사용자의 AGENTS.md 수정이 섞였음).
- 기록 파일을 고칠 때 파일 전체를 한꺼번에 바꾸지 않는다(`perl … /g`로 멀쩡한 옛 항목까지 망가뜨림). 커밋 상태로 되돌린 뒤 새 항목만 다시 쓴다.
- 한 테스트 파일에서 스크립트 오류가 나면 뒤쪽의 상관없는 검사까지 실패할 수 있다(보호막 검사). 첫 오류부터 고치고 다시 돌린다.

**검증**
- 봇 결과만 믿지 않는다. 가만히 있는 봇과 비교해서 실제로 피하는지 본다.
- 충돌 콜백(area_entered) 안에서 Area2D를 `add_child`하면 "flushing queries" 오류가 난다. `add_child.call_deferred`를 쓴다. `take_hit()` 직접 호출로는 안 보이고 실제 총알로 잡는 경로에서만 드러났다. 실제 입력·충돌 경로로도 테스트한다.
- 판정하려고 같은 실행을 한 번 더 돌리지 않는다(결과가 흔들리고 봇 기록이 두 번 쌓임). 필요한 정보(`--verbose`)는 첫 실행에서 같이 받는다.
- 성능 "가장 무거운 장면"은 짐작하지 말고 잰다. 잡몹 구간(적 총알 9개)보다 보스 5 탄막(113~153개)이 훨씬 무거웠다. 대형 보스 때도 부위 단계(43개)보다 코어 화남(200개)이 무거웠다. `Performance.TIME_PHYSICS_PROCESS`는 `_physics_process`가 없으면 0이라 보고하지 않는다.
- 문턱 바로 앞으로 시간을 옮기는 테스트(예: `MIDBOSS_AT - 0.05`)는 프레임 시간을 더하면 소수 오차로 29.9999에 멈춘다. 1~2프레임 여유를 둔다(3프레임 → 5프레임).

**Godot**
- 실행 파일은 바탕화면 쪽(`Downloads\Godot_v4.7.2-stable_win64.exe`는 콘솔 래퍼만 든 폴더).
- `_draw()`로만 그리면 에디터에 안 보인다. 화면 요소는 노드로.
- SceneTree 스크립트에서 `_initialize` 때 붙인 노드는 아직 `_ready` 전이다. 한 프레임 기다린 뒤 쓴다.
- GDScript: 타입 없는 값은 `:=` 추론이 안 된다(`var x: float = ...`). **4번이나 반복했다**(main·p·b 같은 노드 변수에서 꺼낸 값). 새 코드를 쓴 뒤 `var \w+ := (main|p|b|e)\.`를 grep으로 찾아 미리 고친다. `const`는 다른 `const`를 담은 딕셔너리를 값으로 못 가진다(`var`로). 이미 지워졌을 수 있는 노드를 받는 함수 인자는 타입을 적지 않는다(타입 검사가 `is_instance_valid`보다 먼저 오류를 냄, 유도탄에서 봇이 발견).
- `res://` 안의 `.csv`는 번역 파일로 가져간다. 기록 폴더에 `.gdignore`.
- `--headless` 화면은 1152x**1152**다. 테스트는 첫 프레임 **뒤에** `root.size = Vector2i(1152, 648)`로 맞춘다.
- 헤드리스(더미 오디오)는 재생했던 소리가 종료 시 `resources still in use at exit`·`Leaked instance: AudioStream*`로 남는다(창 모드는 안 남음). 남은 것이 전부 소리일 때만 경고로 보고, 다른 것이 남으면 실패(run.ps1·run_bench.ps1 둘 다). 실제 소리는 창 모드에서 `AudioServer.get_bus_peak_volume_left_db`로 잰다.
- 스크립트 파스 오류가 있으면 테스트가 끝나지 않고 멈춘다(run.ps1에 시간 제한 없음). 새 코드를 쓴 뒤 먼저 `--headless --import`로 `SCRIPT ERROR`가 없는지 본다.
- 새 그림(png)을 만든 뒤에는 `--headless --import`를 돌려야 `load()`가 된다(에디터는 자동, 헤드리스 테스트는 안 됨).
- 창 모드 캡처 스크립트는 프레임 수로 기다리면 실제 시간이 훨씬 짧다(수천 FPS). `--fixed-fps 60`으로 돌리거나 시간으로 기다린다.

**Windows·PowerShell**
- 한글이 든 `.ps1`은 UTF-8 **BOM**으로 저장하고(PowerShell 5.1), Bash에서 `powershell.exe`로 부르지 말고 PowerShell 도구로 직접 돌린다(PERF_LOG에 깨진 글자가 기록됨).
- 한글 텍스트를 외부 프로그램에 파이프로 넘기면 깨진다. 파일 경로로 넘기거나 `$OutputEncoding`을 UTF-8로.
- PowerShell에서 `claude mcp add ... -- 명령`은 `--`가 사라진다. `.mcp.json`을 직접 쓴다.
- 내 셸은 로그인 창을 못 띄운다. 첫 `git push` 같은 인증은 터미널 탭(run_in_terminal)에서.
- 이 PC에는 Python이 없다(`python`은 스토어 안내만 나옴). 파일 고치기는 Edit 도구·perl·sed로.

**Codex**
- 쓰기 권한 없이(read-only) 돌면 자기 결과를 검증하지 못해 "통과"라고 해도 틀린다. 항상 직접 실행하고 확대해서 눈으로 본다. 2026-11-29 사용자가 권한을 준 뒤 `sandbox backend`가 `disabled` → `elevated`. 쓰기 모드는 아직 확인 안 함(다음에 넘길 때 실행 기록의 `sandbox:` 값을 본다).
- 픽셀 도안은 "절반 도안 + 대칭"이면 계속 실패했다(절반 안에 전체를 그림). **전체 폭 도안 + `tools/sprite_check.gd` 검사**로 바꾸니 적·아이템 10장 중 9장, 보스 5장 중 5장이 1회차에 통과했다. 큰 그림(행성·은하)은 **수식 코드**로 받으면 1회에 통과했다.
- 검사 통과 ≠ 의도대로 그림이다(W·S 상징이 비슷했음). 보고서 첫 줄과 본문이 다를 때도 있다.
- "명령 실행하지 말고 글로만" 지시면 Codex는 파일도 열지 않는다(2회차가 "파일 내용을 붙여 달라"로 끝남). 고칠 코드·기준 코드는 지시서에 직접 붙인다.
