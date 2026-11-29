extends Node2D
## 세로 슈팅 게임 진행: 5스테이지. 스테이지마다 잡몹 30초 → 중간보스 → 잡몹 30초 → 경고 → 대형 보스 → 클리어 → 다음 스테이지.
## 5스테이지 보스를 잡으면 ALL CLEAR(엔딩). 스테이지 사이에는 체력이 다 차고 탄 갈래는 유지된다.
## 화면 흐름(오락실식, 이어하기 없음): 로비 → 게임(ESC 일시정지) → 결과창(이니셜·순위표) → 로비.
## 조작: 방향키/WASD 이동, Space/Z 발사, ESC 일시정지, M 음소거.

const InputSetup := preload("res://input_setup.gd")
const Records := preload("res://records.gd")
const GameSettings := preload("res://game_settings.gd")
const PlayerBulletScene := preload("res://player_bullet.tscn")
const EnemyBulletScene := preload("res://enemy_bullet.tscn")
const PowerUpScene := preload("res://powerup.tscn")
const BossScene := preload("res://boss.tscn")  ## 중간보스
const BigBossScene := preload("res://big_boss.tscn")  ## 스테이지 끝 대형 보스
const ExplosionScene := preload("res://explosion.tscn")
const HomingMissileScene := preload("res://homing_missile.tscn")
## 적이 죽을 때 폭발 크기(배율). 그림 한 장면이 24px이라 2배면 48px.
const FX_SCALE := {"A": 2.0, "B": 2.5, "C": 3.0}
## 보스 연쇄 폭발: BOSS_FX_COUNT번을 BOSS_FX_GAP초 간격으로, 마지막에 BOSS_FX_FINAL_SCALE배로 한 번 더
const BOSS_FX_COUNT := 8
const BOSS_FX_GAP := 0.15
const BOSS_FX_FINAL_SCALE := 6.0
## 대형 보스는 본체가 넓어서 더 많이 터진다. 중간보스는 조금 적게.
const BIG_BOSS_FX_COUNT := 16
const MID_BOSS_FX_COUNT := 5
## 대형 보스 부위가 부서질 때 폭발 크기
const PART_FX_SCALE := 3.5
## 닫힌 코어·본체에 맞아 튕긴 총알 불꽃(크기, 최소 간격 초)
const SPARK_SCALE := 0.7
const SPARK_GAP := 0.08
## 화면 흔들림 [세기(px), 시간(초)]
const SHAKE_BOSS := [10.0, 0.6]
const SHAKE_PART := [6.0, 0.3]
const SHAKE_HIT := [4.0, 0.25]
const ENEMY_SCENES := {
	"A": preload("res://enemy_a.tscn"),
	"B": preload("res://enemy_b.tscn"),
	"C": preload("res://enemy_c.tscn"),
}
## 스테이지별 잡몹 설정
##   kinds: 나오는 종류와 비율 / moves: 종류별 움직임과 비율 / spawn: 생성 간격(시작 → 60초 때)
##   formation_every: 편대 간격(초, 0이면 없음) / speed: 적·적 총알 속도 배수
const STAGES := [
	{"kinds": {"A": 1}, "moves": {"A": [["straight", 5], ["sway", 5]]},
		"spawn": [1.2, 1.0], "formation_every": 0.0, "speed": 1.0},
	{"kinds": {"A": 6, "B": 3}, "moves": {"A": [["straight", 4], ["sway", 4], ["side", 3]], "B": [["aimed", 1]]},
		"spawn": [1.1, 0.9], "formation_every": 20.0, "speed": 1.0},
	{"kinds": {"A": 6, "B": 3, "C": 1}, "moves": {"A": [["straight", 4], ["sway", 4], ["side", 3]], "B": [["aimed", 1]], "C": [["turret", 1]]},
		"spawn": [1.0, 0.8], "formation_every": 20.0, "speed": 1.0},
	{"kinds": {"A": 6, "B": 4, "C": 1}, "moves": {"A": [["straight", 3], ["sway", 3], ["side", 5]], "B": [["aimed", 4], ["dive", 5]], "C": [["turret", 1]]},
		"spawn": [0.9, 0.7], "formation_every": 15.0, "speed": 1.0},
	{"kinds": {"A": 6, "B": 4, "C": 2}, "moves": {"A": [["straight", 3], ["sway", 3], ["side", 5]], "B": [["aimed", 4], ["dive", 5]], "C": [["turret", 1]]},
		"spawn": [0.8, 0.6], "formation_every": 15.0, "speed": 1.2},
]
## 흐름: INTRO → MOBS(0~30초) → MIDBOSS → MOBS(30~60초) → WARNING → BOSS → CLEAR
enum Phase { INTRO, MOBS, WARNING, BOSS, CLEAR, MIDBOSS }
const STAGE_LENGTH := 60.0  ## 보스가 나오기 전까지 잡몹 구간 시간(중간보스와 싸우는 시간은 빼고)
const MIDBOSS_AT := 30.0  ## 잡몹 구간 몇 초에 중간보스가 나오는지
const INTRO_TIME := 2.0
const WARNING_TIME := 2.0
const CLEAR_TIME := 2.5
## 움직임 이름 → enemy.gd의 Move 값
const MOVE_ENUM := {"straight": 0, "aimed": 0, "turret": 0, "sway": 1, "side": 2, "dive": 3, "path": 4}
const TIME_SCORE_PER_SEC := 10.0
## 편대 비행: A형 5대가 0.35초 간격으로 같은 곡선을 따라간다.
const FORMATION_SIZE := 5
const FORMATION_GAP := 0.35
## 아이템을 가진 적(갤러그식, 무작위 없음): 스테이지마다 정해진 시각(잡몹 구간 초)·위치(화면 폭 비율)·종류·움직임.
## 가진 적은 그림은 같고 둘레를 도는 빛 알갱이로 보인다. 잡으면 item을 떨군다. 매 판 똑같다.
const CARRIERS := [
	[{"t": 5.0, "kind": "A", "move": "sway", "x": 0.25, "item": "W"},
		{"t": 16.0, "kind": "A", "move": "straight", "x": 0.7, "item": "W"},
		{"t": 24.0, "kind": "A", "move": "straight", "x": 0.4, "item": "S"},
		{"t": 38.0, "kind": "A", "move": "sway", "x": 0.6, "item": "W"},
		{"t": 50.0, "kind": "A", "move": "sway", "x": 0.5, "item": "H"}],
	[{"t": 5.0, "kind": "B", "move": "aimed", "x": 0.7, "item": "W"},
		{"t": 16.0, "kind": "A", "move": "sway", "x": 0.3, "item": "W"},
		{"t": 24.0, "kind": "A", "move": "straight", "x": 0.55, "item": "S"},
		{"t": 38.0, "kind": "B", "move": "aimed", "x": 0.35, "item": "W"},
		{"t": 50.0, "kind": "B", "move": "aimed", "x": 0.5, "item": "H"}],
	[{"t": 5.0, "kind": "C", "move": "turret", "x": 0.5, "item": "W"},
		{"t": 16.0, "kind": "A", "move": "sway", "x": 0.7, "item": "W"},
		{"t": 24.0, "kind": "B", "move": "aimed", "x": 0.25, "item": "S"},
		{"t": 38.0, "kind": "C", "move": "turret", "x": 0.4, "item": "W"},
		{"t": 50.0, "kind": "A", "move": "sway", "x": 0.6, "item": "H"}],
	[{"t": 5.0, "kind": "B", "move": "dive", "x": 0.35, "item": "W"},
		{"t": 16.0, "kind": "C", "move": "turret", "x": 0.6, "item": "W"},
		{"t": 24.0, "kind": "A", "move": "sway", "x": 0.4, "item": "S"},
		{"t": 38.0, "kind": "B", "move": "dive", "x": 0.65, "item": "W"},
		{"t": 50.0, "kind": "B", "move": "dive", "x": 0.5, "item": "H"}],
	[{"t": 5.0, "kind": "C", "move": "turret", "x": 0.3, "item": "W"},
		{"t": 16.0, "kind": "B", "move": "dive", "x": 0.7, "item": "W"},
		{"t": 24.0, "kind": "A", "move": "sway", "x": 0.5, "item": "S"},
		{"t": 38.0, "kind": "C", "move": "turret", "x": 0.6, "item": "W"},
		{"t": 50.0, "kind": "B", "move": "dive", "x": 0.4, "item": "H"}],
]
## 중간보스·대형 보스가 죽으면 반드시 떨구는 아이템
const BOSS_DROP := "W"
## 종류:움직임 → 적 그림 이름(res://art/sprites/enemies/<이름>.png)
const ENEMY_LOOKS := {
	"A:straight": "a_straight", "A:sway": "a_sway", "A:side": "a_side", "A:path": "a_path",
	"B:aimed": "b_aimed", "B:dive": "b_dive", "C:turret": "c_turret",
}
## 보스 총알은 잡몹 총알과 같은 그림에 분홍빛을 더한다.
const BOSS_BULLET_TINT := Color(1.5, 0.75, 1.4)
const PICKUP_SCORE := 50
const FULL_HEAL_SCORE := 200
## 칸 색
const HP_ON := Color(1.0, 0.35, 0.4)
const SHOT_ON := Color(0.35, 1.0, 0.5)
const CELL_OFF := Color(1, 1, 1, 0.15)

@onready var player: Area2D = $Player
@onready var enemies: Node2D = $Enemies
@onready var bosses: Node2D = $Bosses
@onready var player_bullets: Node2D = $PlayerBullets
@onready var enemy_bullets: Node2D = $EnemyBullets
@onready var powerups: Node2D = $PowerUps
@onready var effects: Node2D = $Effects
@onready var camera: Camera2D = $Camera
@onready var boss_backdrop: Sprite2D = $BossBackdrop

## 보스전 배경(res://art/bg/boss_bg_<스테이지>.png): 경고 동안 서서히 나타나고, 보스를 잡으면 사라진다.
const BACKDROP_OUT_TIME := 1.0
var backdrop_target := 0.0
var backdrop_speed := 1.0
@onready var formation_paths: Node2D = $FormationPaths
@onready var spawn_timer: Timer = $SpawnTimer
@onready var score_label: Label = $HUD/ScoreLabel
@onready var best_label: Label = $HUD/BestLabel
@onready var time_label: Label = $HUD/TimeLabel
@onready var banner: Label = $HUD/Banner
@onready var boss_bar: Control = $HUD/BossBar
@onready var boss_bar_fill: ColorRect = $HUD/BossBar/Fill
@onready var hp_cells: Container = $HUD/HPRow/Cells
@onready var shot_cells: Container = $HUD/PowerPanel/ShotRow/Cells
@onready var hud: CanvasLayer = $HUD
## 메뉴 화면들(각자 스크립트의 함수·신호를 부르므로 타입을 적지 않는다)
@onready var lobby = $Menus/Lobby
@onready var results = $Menus/Results
@onready var pause_menu = $Menus/PauseMenu
@onready var settings_menu = $Menus/SettingsMenu
@onready var mute_label: Label = $HUD/MuteLabel
@onready var audio: Node = $Audio
@onready var bgm: AudioStreamPlayer = $Audio/BGM
@onready var boss_bgm: AudioStreamPlayer = $Audio/BossBGM

## 0이 아니면 이 시드로 고정해서 같은 판이 재현된다(테스트·성능 측정용).
@export var fixed_seed := 0
## 처음 시작할 스테이지(확인·테스트용. 게임에서는 1)
@export var first_stage := 1
## false면 로비 없이 바로 게임을 시작한다(테스트·봇·성능 측정용).
@export var start_in_lobby := true
## 순위표·설정 파일(테스트는 따로 쓴다)
@export var records_path := "user://records.json"
@export var settings_path := "user://settings.cfg"

enum Screen { LOBBY, PLAY, RESULTS }
var screen := Screen.LOBBY
var records = null
var settings = null

var rng := RandomNumberGenerator.new()
## 효과(폭발 위치 등)용 무작위. 게임 진행용 rng와 따로 써서 효과가 게임 결과를 바꾸지 않게 한다.
var fx_rng := RandomNumberGenerator.new()
var stage := 1
var phase := Phase.INTRO
var phase_timer := 0.0
var stage_time := 0.0  ## 이번 스테이지 잡몹 구간에서 지난 시간
var elapsed := 0.0  ## 이번 도전(마지막 재시작 이후)에서 플레이한 총 시간
var score := 0.0
var best := 0.0
var kills := 0
var pickups := 0
var game_over := false
var all_clear := false
var over_time := 0.0
var boss: Node = null
var next_formation := INF
var formation_queue: Array = []  # [{t, path, group}] (t는 stage_time 기준)
var formations := {}  # group -> 처치 수
var formation_id := 0
var mid_done := false  ## 이번 스테이지 중간보스를 잡았는지
var carrier_index := 0  ## 이번 스테이지 CARRIERS 중 다음에 나올 것
var _spark_cd := 0.0
## 재생한 소리 이름 기록(테스트용). 화면 없는 실행에서도 어떤 소리가 났는지 확인할 수 있다.
var sound_log: Array[String] = []


func _ready() -> void:
	InputSetup.ensure()
	if fixed_seed != 0:
		rng.seed = fixed_seed
	else:
		rng.randomize()
	player.shoot.connect(_on_player_shoot)
	player.missile.connect(_on_player_missile)
	player.damaged.connect(_on_player_damaged)
	player.died.connect(_on_player_died)
	player.powered.connect(_on_player_powered)
	fx_rng.randomize()
	spawn_timer.timeout.connect(_spawn_enemy)
	bgm.finished.connect(_on_bgm_finished)
	boss_bgm.finished.connect(_on_boss_bgm_finished)
	records = Records.new(records_path)
	settings = GameSettings.new(settings_path)
	settings.apply()
	lobby.start_requested.connect(start_game)
	lobby.settings_requested.connect(func(): open_settings(lobby))
	results.closed.connect(show_lobby)
	pause_menu.resume_requested.connect(resume_game)
	pause_menu.settings_requested.connect(func(): open_settings(pause_menu))
	pause_menu.quit_requested.connect(quit_to_lobby)
	settings_menu.closed.connect(_on_settings_closed)
	if start_in_lobby:
		show_lobby()
	else:
		start_game(false)


func cfg() -> Dictionary:
	return STAGES[stage - 1]


func _containers() -> Array[Node2D]:
	return [enemies, bosses, player_bullets, enemy_bullets, powerups, effects]


func _clear_field() -> void:
	for c in _containers():
		for n in c.get_children():
			c.remove_child(n)
			n.queue_free()
		c.process_mode = Node.PROCESS_MODE_INHERIT
	boss = null


## 새 판: first_stage(게임에서는 1)부터, 점수 0, 탄 갈래 0. play_sound면 시작음을 낸다.
func start_game(play_sound: bool = true) -> void:
	get_tree().paused = false
	screen = Screen.PLAY
	lobby.hide()
	results.hide()
	pause_menu.hide()
	settings_menu.hide()
	hud.show()
	player.show()
	all_clear = false
	elapsed = 0.0
	score = 0.0
	kills = 0
	pickups = 0
	game_over = false
	over_time = 0.0
	best = float(records.best())
	if play_sound:
		play_sfx("Restart")
	_play_bgm()
	start_stage(first_stage, false)


## 로비: 판을 비우고 메뉴를 띄운다. 뒤로 별·행성 배경과 배경음악이 계속 흐른다.
func show_lobby() -> void:
	get_tree().paused = false
	screen = Screen.LOBBY
	game_over = false
	_clear_field()
	spawn_timer.stop()
	formation_queue.clear()
	phase = Phase.INTRO
	player.set_process(false)
	player.hide()
	hud.hide()
	results.hide()
	pause_menu.hide()
	settings_menu.hide()
	backdrop_target = 0.0
	boss_backdrop.modulate.a = 0.0
	best = float(records.best())
	_play_bgm()
	lobby.open(records)


## 판이 끝남(죽음·엔딩·로비로 나가기): 멈추고 결과창을 띄운다. 기록은 결과창에서 이니셜을 받은 뒤 저장한다.
func _finish_run(cleared: bool) -> void:
	game_over = true
	all_clear = cleared
	over_time = 0.0
	best = maxf(best, score)
	spawn_timer.stop()
	player.set_process(false)
	for c in _containers():
		c.process_mode = Node.PROCESS_MODE_DISABLED  # 적·보스·총알·아이템 멈춤
	banner.hide()
	_stop_bgm()
	_update_hud()
	screen = Screen.RESULTS
	results.open(run_info(), records)


## 이번 판 요약(결과창·기록용)
func run_info() -> Dictionary:
	return {"score": int(score), "stage": stage, "kills": kills, "time": time_text(), "cleared": all_clear}


# ---------- 일시정지·설정 ----------
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and screen == Screen.PLAY and not game_over:
		get_viewport().set_input_as_handled()
		pause_game()


func pause_game() -> void:
	get_tree().paused = true
	pause_menu.open()


func resume_game() -> void:
	pause_menu.hide()
	get_tree().paused = false


## 일시정지 중 로비로: 그때까지 점수로 결과창(기록)을 거친다.
func quit_to_lobby() -> void:
	pause_menu.hide()
	get_tree().paused = false
	_finish_run(false)


var _settings_from = null  ## 설정을 연 화면(로비 또는 일시정지 메뉴)


func open_settings(from) -> void:
	_settings_from = from
	from.hide()
	settings_menu.open(settings, records)


func _on_settings_closed() -> void:
	if _settings_from == lobby:
		lobby.best_label.text = "BEST  %d" % records.best()  # 기록을 지웠을 수 있다
	if is_instance_valid(_settings_from):
		_settings_from.refocus_settings()


## 스테이지를 처음부터 시작한다. keep_power면 탄 갈래를 유지한다(체력은 항상 가득).
func start_stage(n: int, keep_power: bool = true) -> void:
	stage = clampi(n, 1, STAGES.size())
	_clear_field()
	var shot: int = player.shot_level
	var view := get_viewport_rect().size
	player.reset(Vector2(view.x / 2.0, view.y - 60.0))
	if keep_power:
		player.shot_level = shot
		player.update_pods()
	stage_time = 0.0
	var every: float = cfg().formation_every
	next_formation = every if every > 0.0 else INF
	formation_queue.clear()
	formations.clear()
	mid_done = false
	carrier_index = 0
	spawn_timer.stop()
	boss_bar.hide()
	backdrop_target = 0.0
	boss_backdrop.modulate.a = 0.0
	_end_boss_bgm()  # 보스전 중에 스테이지를 바꾼 경우(테스트·확인용)
	phase = Phase.INTRO
	phase_timer = INTRO_TIME
	_show_banner("STAGE %d" % stage)
	_update_hud()


## 스테이지 시작 글자를 건너뛰고 바로 잡몹 구간으로(테스트·확인용).
func skip_intro() -> void:
	if phase == Phase.INTRO:
		_begin_mobs()


## 잡몹 구간을 건너뛰고 바로 대형 보스를 부른다(테스트·확인용). 중간보스도 지난 것으로 친다.
func skip_to_boss() -> Node:
	if phase == Phase.INTRO:
		_begin_mobs()
	spawn_timer.stop()
	formation_queue.clear()
	mid_done = true
	return _spawn_boss()


## 바로 중간보스를 부른다(테스트·확인용).
func skip_to_midboss() -> Node:
	if phase == Phase.INTRO:
		_begin_mobs()
	stage_time = MIDBOSS_AT
	return _spawn_midboss()


func _process(delta: float) -> void:
	if Input.is_action_just_pressed("mute"):
		toggle_mute()
	boss_backdrop.modulate.a = move_toward(boss_backdrop.modulate.a, backdrop_target, backdrop_speed * delta)
	_spark_cd -= delta
	if screen != Screen.PLAY or game_over:
		over_time += delta
		return

	match phase:
		Phase.INTRO:
			phase_timer -= delta
			if phase_timer <= 0.0:
				_begin_mobs()
		Phase.MOBS:
			_tick_play(delta)
			stage_time += delta
			var sp: Array = cfg().spawn
			spawn_timer.wait_time = lerpf(sp[0], sp[1], clampf(stage_time / STAGE_LENGTH, 0.0, 1.0))
			_update_formations()
			_update_carriers()
			if not mid_done and stage_time >= MIDBOSS_AT:
				_spawn_midboss()
			elif stage_time >= STAGE_LENGTH:
				_begin_warning()
		Phase.MIDBOSS:
			_tick_play(delta)
		Phase.WARNING:
			_tick_play(delta)
			phase_timer -= delta
			if phase_timer <= 0.0:
				_spawn_boss()
		Phase.BOSS:
			_tick_play(delta)
		Phase.CLEAR:
			phase_timer -= delta
			if phase_timer <= 0.0:
				if stage >= STAGES.size():
					_show_ending()
				else:
					start_stage(stage + 1, true)
	_update_hud()


func _tick_play(delta: float) -> void:
	elapsed += delta
	score += delta * TIME_SCORE_PER_SEC


func _begin_mobs() -> void:
	phase = Phase.MOBS
	banner.hide()
	spawn_timer.wait_time = cfg().spawn[0]
	spawn_timer.start()


func _begin_warning() -> void:
	phase = Phase.WARNING
	phase_timer = WARNING_TIME
	spawn_timer.stop()
	formation_queue.clear()
	_show_banner("WARNING")
	play_sfx("Warning")
	_set_backdrop(true, WARNING_TIME)


## 보스전 배경을 secs초 동안 켜거나 끈다. 그림이 없으면 아무 일도 없다.
func _set_backdrop(on: bool, secs: float) -> void:
	if on:
		var path := "res://art/bg/boss_bg_%d.png" % stage
		if not ResourceLoader.exists(path):
			return
		boss_backdrop.texture = load(path)
	backdrop_target = 1.0 if on else 0.0
	backdrop_speed = 1.0 / maxf(secs, 0.01)


func _spawn_boss() -> Node:
	phase = Phase.BOSS
	banner.hide()
	_play_boss_bgm()
	if backdrop_target < 1.0:
		_set_backdrop(true, 0.5)  # 경고를 건너뛰고 바로 부른 경우(테스트·확인용)
	var b := BigBossScene.instantiate()
	b.position = Vector2(get_viewport_rect().size.x / 2.0, -b.BODY_SIZE.y * 0.6)
	bosses.add_child(b)  # 부위·코어 노드를 쓰므로 트리에 넣은 뒤 setup
	b.setup(stage, player, cfg().speed)
	b.shoot.connect(_on_boss_shoot)
	b.damaged.connect(_on_boss_damaged)
	b.died.connect(_on_boss_died)
	b.part_destroyed.connect(_on_boss_part_destroyed)
	b.core_opened.connect(_on_core_opened)
	b.deflected.connect(_on_deflected)
	boss = b
	boss_bar.show()
	return b


## 중간보스: 잡몹 구간 MIDBOSS_AT초에 경고 없이 내려온다. 잡는 동안 잡몹은 안 나온다.
func _spawn_midboss() -> Node:
	phase = Phase.MIDBOSS
	spawn_timer.stop()
	formation_queue.clear()
	var b := BossScene.instantiate()
	b.setup(stage, player, cfg().speed, true)
	b.position = Vector2(get_viewport_rect().size.x / 2.0, -b.half_size.y * 2.0)
	b.shoot.connect(_on_boss_shoot)
	b.damaged.connect(_on_boss_damaged)
	b.died.connect(_on_midboss_died)
	bosses.add_child(b)
	boss = b
	boss_bar.show()
	return b


func _on_midboss_died(b: Node, points: int) -> void:
	if game_over:
		return
	score += points
	kills += 1
	boss = null
	mid_done = true
	play_sfx("Explosion")
	var center: Vector2 = b.global_position
	var half: Vector2 = b.half_size
	for i in MID_BOSS_FX_COUNT:
		var off := Vector2(fx_rng.randf_range(-half.x, half.x), fx_rng.randf_range(-half.y, half.y))
		spawn_explosion(center + off, fx_rng.randf_range(2.5, 3.5), i * BOSS_FX_GAP)
	spawn_explosion(center, 4.5, MID_BOSS_FX_COUNT * BOSS_FX_GAP)
	camera.shake(SHAKE_PART[0], SHAKE_PART[1])
	spawn_powerup(center, BOSS_DROP)
	boss_bar.hide()
	_begin_mobs()


func _on_boss_part_destroyed(part: Node, points: int) -> void:
	if game_over:
		return
	score += points
	play_sfx("Explosion")
	spawn_explosion(part.global_position, PART_FX_SCALE)
	camera.shake(SHAKE_PART[0], SHAKE_PART[1])
	_update_hud()


func _on_core_opened(_b: Node) -> void:
	play_sfx("Warning")


## 닫힌 코어·본체에 맞아 튕긴 총알: 작은 불꽃(너무 많지 않게 간격을 둔다)
func _on_deflected(pos: Vector2) -> void:
	if _spark_cd > 0.0:
		return
	_spark_cd = SPARK_GAP
	spawn_explosion(pos, SPARK_SCALE)


func _on_boss_shoot(pos: Vector2, vel: Vector2) -> void:
	var b := _on_enemy_shoot(pos, vel)
	b.modulate = BOSS_BULLET_TINT


func _on_boss_damaged(_b: Node) -> void:
	play_sfx("EnemyHit")


func _on_boss_died(b: Node, points: int) -> void:
	if game_over:
		return
	score += points
	kills += 1
	boss = null
	play_sfx("Explosion")
	# 보스 연쇄 폭발: 보스 자리 주변에서 여러 번 터지고 마지막에 크게
	var center: Vector2 = b.global_position
	var half: Vector2 = b.half_size
	for i in BIG_BOSS_FX_COUNT:
		var off := Vector2(fx_rng.randf_range(-half.x, half.x), fx_rng.randf_range(-half.y, half.y))
		spawn_explosion(center + off, fx_rng.randf_range(2.5, 4.0), i * BOSS_FX_GAP * 0.6)
	var core_pos: Vector2 = center + b.CORE_POS
	spawn_explosion(core_pos, BOSS_FX_FINAL_SCALE, BIG_BOSS_FX_COUNT * BOSS_FX_GAP * 0.6)
	camera.shake(SHAKE_BOSS[0], SHAKE_BOSS[1])
	# 반드시 W 1개. 스테이지가 바로 넘어가므로 플레이어에게 끌려간다.
	var drop := spawn_powerup(core_pos, BOSS_DROP)
	drop.magnet = player
	_set_backdrop(false, BACKDROP_OUT_TIME)
	_end_boss_bgm()
	play_sfx("StageClear")
	# 남은 잡몹·총알을 지우고 체력을 채운다(탄 갈래는 그대로).
	for c in [enemies, enemy_bullets]:
		for n in c.get_children():
			n.queue_free()
	player.hp = player.max_hp
	boss_bar.hide()
	phase = Phase.CLEAR
	phase_timer = CLEAR_TIME
	_show_banner("ALL CLEAR" if stage >= STAGES.size() else "STAGE CLEAR")
	_update_hud()


func _show_ending() -> void:
	_finish_run(true)


func _show_banner(text: String) -> void:
	banner.text = text
	banner.show()


# ---------- 적 ----------
## 이 스테이지에 나오는 적 종류.
func available_kinds() -> Array[String]:
	var kinds: Array[String] = []
	for k in cfg().kinds:
		kinds.append(k)
	return kinds


func _pick_weighted(names: Array, weights: Array) -> String:
	var total := 0.0
	for w in weights:
		total += w
	var r := rng.randf() * total
	for i in names.size():
		r -= weights[i]
		if r < 0.0:
			return names[i]
	return names[names.size() - 1]


func _pick_kind() -> String:
	var kinds: Dictionary = cfg().kinds
	return _pick_weighted(kinds.keys(), kinds.values())


## 이 스테이지에서 그 종류가 쓰는 움직임.
func available_moves(kind: String) -> Array:
	var names := []
	for m in cfg().moves.get(kind, []):
		names.append(m[0])
	return names


## 종류별 기본 움직임(그 스테이지 표에 없는 종류를 직접 부를 때 쓴다)
const DEFAULT_MOVE := {"A": "straight", "B": "aimed", "C": "turret"}


func _pick_move(kind: String) -> String:
	var names := []
	var weights := []
	for m in cfg().moves.get(kind, []):
		names.append(m[0])
		weights.append(m[1])
	if names.is_empty():
		return DEFAULT_MOVE[kind]
	return _pick_weighted(names, weights)


## kind·move를 비우면 스테이지에 맞춰 고른다. 테스트에서 지정할 수 있다.
func _spawn_enemy(kind: String = "", move: String = "") -> Node:
	if kind == "":
		kind = _pick_kind()
	if move == "":
		move = _pick_move(kind)
	var e: Node = ENEMY_SCENES[kind].instantiate()
	e.move = MOVE_ENUM[move]
	var m: float = cfg().speed
	if m != 1.0:
		e.speed *= m
		e.bullet_speed *= m
		e.side_speed *= m
		e.dive_speed *= m
		e.path_speed *= m
	e.setup(rng, player)
	_apply_look(e, kind, move)
	var view := get_viewport_rect().size
	match move:
		"side":
			e.side_dir = -1.0 if rng.randf() < 0.5 else 1.0
			e.position = Vector2(-30.0 if e.side_dir > 0.0 else view.x + 30.0, rng.randf_range(90.0, 260.0))
		"sway":
			var margin: float = e.sway_amp + e.half_width + 8.0
			e.position = Vector2(rng.randf_range(margin, view.x - margin), -30.0)
		_:
			e.position = Vector2(rng.randf_range(e.half_width + 8.0, view.x - e.half_width - 8.0), -30.0)
	e.shoot.connect(_on_enemy_shoot)
	e.damaged.connect(_on_enemy_damaged)
	e.died.connect(_on_enemy_died)
	enemies.add_child(e)
	return e


var _look_cache := {}


## 움직임별 그림을 입힌다. 그림이 없으면 씬 기본 그림을 쓴다. (아이템을 가진 적도 그림은 같다)
func _apply_look(e: Node, kind: String, move: String) -> void:
	var look: String = ENEMY_LOOKS.get("%s:%s" % [kind, move], "")
	var tex: Texture2D = null
	if look != "":
		tex = _load_look(look)
	e.set_look(tex)


## CARRIERS 표에서 시각이 된 것을 내보낸다(잡몹 구간에서만).
func _update_carriers() -> void:
	var table: Array = CARRIERS[stage - 1]
	while carrier_index < table.size() and float(table[carrier_index].t) <= stage_time:
		spawn_carrier(table[carrier_index])
		carrier_index += 1


## 아이템을 가진 적 하나: 표에 적힌 종류·움직임·위치(화면 폭 비율)로 나온다.
func spawn_carrier(entry: Dictionary) -> Node:
	var e := _spawn_enemy(entry.kind, entry.move)
	e.position.x = get_viewport_rect().size.x * float(entry.x)
	e.set_carrier(entry.item)
	return e


func _load_look(look_name: String) -> Texture2D:
	if not _look_cache.has(look_name):
		var path := "res://art/sprites/enemies/%s.png" % look_name
		_look_cache[look_name] = load(path) if ResourceLoader.exists(path) else null
	return _look_cache[look_name]


func _update_formations() -> void:
	var every: float = cfg().formation_every
	if every > 0.0 and stage_time >= next_formation:
		start_formation(rng.randi_range(0, formation_paths.get_child_count() - 1))
		# 시간이 건너뛴 경우(테스트·측정)에도 밀린 편대를 한꺼번에 내보내지 않는다.
		next_formation = (floorf(stage_time / every) + 1.0) * every
	while not formation_queue.is_empty() and formation_queue[0].t <= stage_time:
		var q: Dictionary = formation_queue.pop_front()
		_spawn_formation_member(q.path, q.group)


## 편대 하나를 예약한다(FORMATION_GAP 간격으로 한 대씩 나온다). 편대 번호를 돌려준다.
func start_formation(path_index: int) -> int:
	formation_id += 1
	formations[formation_id] = 0
	for i in FORMATION_SIZE:
		formation_queue.append({"t": stage_time + i * FORMATION_GAP, "path": path_index, "group": formation_id})
	return formation_id


func _spawn_formation_member(path_index: int, group: int) -> Node:
	var path: Path2D = formation_paths.get_child(path_index)
	var e := _spawn_enemy("A", "path")
	e.curve = path.curve
	e.formation_group = group
	e.position = path.curve.sample_baked(0.0)
	return e


func _on_enemy_shoot(pos: Vector2, vel: Vector2) -> Node:
	var b := EnemyBulletScene.instantiate()
	b.position = pos
	b.velocity = vel
	enemy_bullets.add_child(b)
	return b


func _on_enemy_damaged(_enemy: Node) -> void:
	play_sfx("EnemyHit")


func _on_enemy_died(enemy: Node, points: int) -> void:
	if game_over:
		return
	score += points
	kills += 1
	play_sfx("Explosion")
	spawn_explosion(enemy.global_position, FX_SCALE.get(enemy.kind, 2.0))
	# 아이템은 표(CARRIERS)로 정한 적만 떨군다(무작위 없음).
	if enemy.carrier:
		spawn_powerup(enemy.global_position, enemy.item)
	var g: int = enemy.formation_group
	if g != 0 and formations.has(g):
		formations[g] += 1
		if formations[g] >= FORMATION_SIZE:
			formations.erase(g)
	_update_hud()


# ---------- 파워업 ----------
func spawn_powerup(pos: Vector2, kind: String = "W") -> Node:
	var p := PowerUpScene.instantiate()
	p.kind = kind
	p.position = pos
	# 적이 충돌 처리 중에 죽으면 그 안에서 Area2D를 바로 추가할 수 없다(Godot 오류). 처리가 끝난 뒤 추가한다.
	powerups.add_child.call_deferred(p)
	return p


func _on_player_powered(_kind: String, result: String) -> void:
	pickups += 1
	score += PICKUP_SCORE
	if result == "full":
		score += FULL_HEAL_SCORE
	play_sfx("PowerUp")
	_update_hud()


# ---------- 플레이어 ----------
func _on_player_shoot(shots: Array) -> void:
	for s in shots:
		var b := PlayerBulletScene.instantiate()
		b.position = s[0]
		b.velocity = s[1]
		player_bullets.add_child(b)
	play_sfx("Shoot")


## 보조무기 포드의 유도탄 한 발(내 총알과 같은 상자에 넣는다)
func _on_player_missile(pos: Vector2) -> void:
	var m := HomingMissileScene.instantiate()
	m.position = pos
	player_bullets.add_child(m)


func _on_player_damaged(hp: int) -> void:
	if hp > 0:
		play_sfx("PlayerHit")
	camera.shake(SHAKE_HIT[0], SHAKE_HIT[1])
	_update_hud()


# ---------- 효과 ----------
## 픽셀 폭발 하나. 충돌 처리 중에 불릴 수 있어서 처리가 끝난 뒤 추가한다.
func spawn_explosion(pos: Vector2, size_scale: float = 2.0, delay: float = 0.0) -> Node:
	var fx := ExplosionScene.instantiate()
	fx.position = pos
	fx.scale = Vector2.ONE * size_scale
	fx.delay = delay
	effects.add_child.call_deferred(fx)
	return fx


func _on_player_died() -> void:
	if game_over:
		return
	_finish_run(false)
	play_sfx("GameOver")


# ---------- 화면 표시 ----------
func time_text() -> String:
	var s := int(elapsed)
	return "%02d:%02d" % [s / 60, s % 60]


## 위 가운데 글자: 스테이지와 보스까지 남은 시간(보스전에는 BOSS)
func stage_text() -> String:
	match phase:
		Phase.MOBS:
			var left := int(ceil(maxf(0.0, STAGE_LENGTH - stage_time)))
			return "STAGE %d   %02d:%02d" % [stage, left / 60, left % 60]
		Phase.MIDBOSS:
			return "STAGE %d   MID BOSS" % stage
		Phase.WARNING, Phase.BOSS:
			return "STAGE %d   BOSS" % stage
	return "STAGE %d" % stage


func _update_hud() -> void:
	score_label.text = "SCORE  %d" % int(score)
	best_label.text = "BEST   %d" % int(best)
	time_label.text = stage_text()
	_set_cells(hp_cells, maxi(player.hp, 0), HP_ON)
	_set_cells(shot_cells, player.shot_level, SHOT_ON)
	if is_instance_valid(boss):
		boss_bar_fill.size.x = boss_bar.size.x * boss.hp_ratio()


func _set_cells(box: Container, filled: int, on: Color) -> void:
	for i in box.get_child_count():
		(box.get_child(i) as ColorRect).color = on if i < filled else CELL_OFF


## 채워진 칸 수(테스트용).
func cells_filled(box: Container) -> int:
	var n := 0
	for c in box.get_children():
		if (c as ColorRect).color != CELL_OFF:
			n += 1
	return n


# ---------- 소리 ----------
## Audio 아래 같은 이름의 AudioStreamPlayer를 재생한다. 볼륨은 각 노드의 volume_db로 조절한다.
func play_sfx(sfx: String) -> void:
	sound_log.append(sfx)
	var p := audio.get_node_or_null(sfx) as AudioStreamPlayer
	if p:
		p.play()


func _play_bgm() -> void:
	sound_log.append("BGM")
	boss_bgm.stop()
	bgm.play()


func _stop_bgm() -> void:
	sound_log.append("BGM_STOP")
	bgm.stop()
	boss_bgm.stop()


## 보스가 나오면 보스 음악(공통 1곡)으로 바꾼다.
func _play_boss_bgm() -> void:
	sound_log.append("BOSS_BGM")
	bgm.stop()
	boss_bgm.play()


## 보스를 잡으면(또는 다음 스테이지로 가면) 원래 음악으로 돌아온다.
func _end_boss_bgm() -> void:
	if not boss_bgm.playing:
		return
	sound_log.append("BOSS_BGM_END")
	boss_bgm.stop()
	bgm.play()


func _on_bgm_finished() -> void:
	if not game_over and not boss_bgm.playing:
		bgm.play()  # 반복


func _on_boss_bgm_finished() -> void:
	if not game_over and phase == Phase.BOSS:
		boss_bgm.play()  # 반복


func toggle_mute() -> void:
	var muted := not AudioServer.is_bus_mute(0)
	AudioServer.set_bus_mute(0, muted)
	mute_label.visible = muted
