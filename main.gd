extends Node2D
## 세로 슈팅 게임 진행: 적 생성(시간에 따라 종류·움직임 추가, 편대 비행), 총알, 파워업,
## 점수, 체력, 생존 시간, 게임 오버/재시작, 소리.
## 조작: 방향키/WASD 이동, Space/Z 발사, M 음소거. 게임 오버 후 Enter 또는 R로 재시작.

const InputSetup := preload("res://input_setup.gd")
const PlayerBulletScene := preload("res://player_bullet.tscn")
const EnemyBulletScene := preload("res://enemy_bullet.tscn")
const PowerUpScene := preload("res://powerup.tscn")
const ENEMY_SCENES := {
	"A": preload("res://enemy_a.tscn"),
	"B": preload("res://enemy_b.tscn"),
	"C": preload("res://enemy_c.tscn"),
}
## 이 시간(초)부터 등장한다.
const UNLOCK_TIME := {"A": 0.0, "B": 20.0, "C": 45.0}
## 등장한 종류끼리의 생성 비율.
const SPAWN_WEIGHT := {"A": 6, "B": 3, "C": 1}
## 종류별로 고를 수 있는 움직임: [이름, 비율, 등장 시간(초)]
const MOVES := {
	"A": [["straight", 5, 0.0], ["sway", 5, 0.0], ["side", 4, 10.0]],
	"B": [["aimed", 6, 0.0], ["dive", 4, 30.0]],
	"C": [["turret", 1, 0.0]],
}
## 움직임 이름 → enemy.gd의 Move 값
const MOVE_ENUM := {"straight": 0, "aimed": 0, "turret": 0, "sway": 1, "side": 2, "dive": 3, "path": 4}
const SPAWN_START := 1.2
const SPAWN_MIN := 0.5
const SPAWN_DECAY := 0.01
const TIME_SCORE_PER_SEC := 10.0
const RESTART_DELAY := 0.6
## 편대 비행: 15초부터 15초마다, A형 5대가 0.35초 간격으로 같은 곡선을 따라간다.
const FORMATION_START := 15.0
const FORMATION_EVERY := 15.0
const FORMATION_SIZE := 5
const FORMATION_GAP := 0.35
## 파워업
## 적이 나올 때 아이템을 가질 확률. 가진 적(carrier)은 금색으로 보이고 잡으면 반드시 떨군다.
const CARRIER_CHANCE := {"A": 0.10, "B": 0.25, "C": 0.70}
const DROP_WEIGHT := {"W": 50, "H": 25, "S": 25}
## 종류:움직임 → 적 그림 이름(res://art/sprites/enemies/<이름>.png, 금색은 <이름>_gold.png)
const ENEMY_LOOKS := {
	"A:straight": "a_straight", "A:sway": "a_sway", "A:side": "a_side", "A:path": "a_path",
	"B:aimed": "b_aimed", "B:dive": "b_dive", "C:turret": "c_turret",
}
## 금색 그림이 아직 없을 때 대신 쓰는 금색 물들이기
const GOLD_TINT := Color(1.7, 1.35, 0.45)
const PICKUP_SCORE := 50
const FULL_HEAL_SCORE := 200
## 칸 색
const HP_ON := Color(1.0, 0.35, 0.4)
const SHOT_ON := Color(0.35, 1.0, 0.5)
const CELL_OFF := Color(1, 1, 1, 0.15)

@onready var player: Area2D = $Player
@onready var enemies: Node2D = $Enemies
@onready var player_bullets: Node2D = $PlayerBullets
@onready var enemy_bullets: Node2D = $EnemyBullets
@onready var powerups: Node2D = $PowerUps
@onready var formation_paths: Node2D = $FormationPaths
@onready var spawn_timer: Timer = $SpawnTimer
@onready var score_label: Label = $HUD/ScoreLabel
@onready var best_label: Label = $HUD/BestLabel
@onready var time_label: Label = $HUD/TimeLabel
@onready var hp_cells: Container = $HUD/HPRow/Cells
@onready var shot_cells: Container = $HUD/PowerPanel/ShotRow/Cells
@onready var game_over_panel: Control = $HUD/GameOverPanel
@onready var hint_label: Label = $HUD/GameOverPanel/Center/VBox/Hint
@onready var mute_label: Label = $HUD/MuteLabel
@onready var audio: Node = $Audio
@onready var bgm: AudioStreamPlayer = $Audio/BGM

## 0이 아니면 이 시드로 고정해서 같은 판이 재현된다(테스트·성능 측정용).
@export var fixed_seed := 0

var rng := RandomNumberGenerator.new()
var elapsed := 0.0
var score := 0.0
var best := 0.0
var kills := 0
var pickups := 0
var game_over := false
var over_time := 0.0
var next_formation := FORMATION_START
var formation_queue: Array = []  # [{t, path, group}]
var formations := {}  # group -> 처치 수
var formation_id := 0
## 재생한 소리 이름 기록(테스트용). 화면 없는 실행에서도 어떤 소리가 났는지 확인할 수 있다.
var sound_log: Array[String] = []
var _started := false


func _ready() -> void:
	InputSetup.ensure()
	if fixed_seed != 0:
		rng.seed = fixed_seed
	else:
		rng.randomize()
	player.shoot.connect(_on_player_shoot)
	player.damaged.connect(_on_player_damaged)
	player.died.connect(_on_player_died)
	player.powered.connect(_on_player_powered)
	spawn_timer.timeout.connect(_spawn_enemy)
	bgm.finished.connect(_on_bgm_finished)
	_reset()


func _containers() -> Array[Node2D]:
	return [enemies, player_bullets, enemy_bullets, powerups]


func _reset() -> void:
	for c in _containers():
		for n in c.get_children():
			c.remove_child(n)
			n.queue_free()
		c.process_mode = Node.PROCESS_MODE_INHERIT
	elapsed = 0.0
	score = 0.0
	kills = 0
	pickups = 0
	game_over = false
	over_time = 0.0
	next_formation = FORMATION_START
	formation_queue.clear()
	formations.clear()
	var view := get_viewport_rect().size
	player.reset(Vector2(view.x / 2.0, view.y - 60.0))
	game_over_panel.hide()
	spawn_timer.wait_time = SPAWN_START
	spawn_timer.start()
	if _started:
		play_sfx("Restart")
	_started = true
	_play_bgm()
	_update_hud()


func _process(delta: float) -> void:
	if Input.is_action_just_pressed("mute"):
		toggle_mute()
	if game_over:
		over_time += delta
		if over_time > RESTART_DELAY and (Input.is_action_just_pressed("ui_accept") or Input.is_key_pressed(KEY_R)):
			_reset()
		return

	elapsed += delta
	score += delta * TIME_SCORE_PER_SEC
	spawn_timer.wait_time = maxf(SPAWN_MIN, SPAWN_START - elapsed * SPAWN_DECAY)
	_update_formations()
	_update_hud()


# ---------- 적 ----------
## 지금 시간에 나올 수 있는 적 종류.
func available_kinds() -> Array[String]:
	var kinds: Array[String] = []
	for k in ["A", "B", "C"]:
		if elapsed >= UNLOCK_TIME[k]:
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
	var kinds := available_kinds()
	var weights := []
	for k in kinds:
		weights.append(SPAWN_WEIGHT[k])
	return _pick_weighted(kinds, weights)


## 지금 시간에 그 종류가 쓸 수 있는 움직임.
func available_moves(kind: String) -> Array:
	var names := []
	for m in MOVES[kind]:
		if elapsed >= m[2]:
			names.append(m[0])
	return names


func _pick_move(kind: String) -> String:
	var names := []
	var weights := []
	for m in MOVES[kind]:
		if elapsed >= m[2]:
			names.append(m[0])
			weights.append(m[1])
	return _pick_weighted(names, weights)


## kind·move를 비우면 시간에 맞춰 고른다. 테스트에서 지정할 수 있다.
func _spawn_enemy(kind: String = "", move: String = "") -> Node:
	if kind == "":
		kind = _pick_kind()
	if move == "":
		move = _pick_move(kind)
	var e: Node = ENEMY_SCENES[kind].instantiate()
	e.move = MOVE_ENUM[move]
	e.setup(rng, player)
	e.carrier = rng.randf() < CARRIER_CHANCE[kind]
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


## 움직임별 그림(금색 적은 금색 그림)을 입힌다. 그림이 없으면 씬 기본 그림을 쓰고, 금색은 물들인다.
func _apply_look(e: Node, kind: String, move: String) -> void:
	var look: String = ENEMY_LOOKS.get("%s:%s" % [kind, move], "")
	var tex: Texture2D = null
	if look != "":
		tex = _load_look(look + ("_gold" if e.carrier else ""))
	e.set_look(tex)
	if e.carrier and tex == null:
		(e.get_node("Visual") as CanvasItem).self_modulate = GOLD_TINT


func _load_look(look_name: String) -> Texture2D:
	if not _look_cache.has(look_name):
		var path := "res://art/sprites/enemies/%s.png" % look_name
		_look_cache[look_name] = load(path) if ResourceLoader.exists(path) else null
	return _look_cache[look_name]


func _update_formations() -> void:
	if elapsed >= next_formation:
		start_formation(rng.randi_range(0, formation_paths.get_child_count() - 1))
		# 시간이 건너뛴 경우(테스트·측정)에도 밀린 편대를 한꺼번에 내보내지 않는다.
		next_formation = FORMATION_START + (floorf((elapsed - FORMATION_START) / FORMATION_EVERY) + 1.0) * FORMATION_EVERY
	while not formation_queue.is_empty() and formation_queue[0].t <= elapsed:
		var q: Dictionary = formation_queue.pop_front()
		_spawn_formation_member(q.path, q.group)


## 편대 하나를 예약한다(FORMATION_GAP 간격으로 한 대씩 나온다). 편대 번호를 돌려준다.
func start_formation(path_index: int) -> int:
	formation_id += 1
	formations[formation_id] = 0
	for i in FORMATION_SIZE:
		formation_queue.append({"t": elapsed + i * FORMATION_GAP, "path": path_index, "group": formation_id})
	return formation_id


func _spawn_formation_member(path_index: int, group: int) -> Node:
	var path: Path2D = formation_paths.get_child(path_index)
	var e := _spawn_enemy("A", "path")
	e.curve = path.curve
	e.formation_group = group
	e.position = path.curve.sample_baked(0.0)
	return e


func _on_enemy_shoot(pos: Vector2, vel: Vector2) -> void:
	var b := EnemyBulletScene.instantiate()
	b.position = pos
	b.velocity = vel
	enemy_bullets.add_child(b)


func _on_enemy_damaged(_enemy: Node) -> void:
	play_sfx("EnemyHit")


func _on_enemy_died(enemy: Node, points: int) -> void:
	if game_over:
		return
	score += points
	kills += 1
	play_sfx("Explosion")
	# 금색 적(carrier)은 반드시 떨군다. 편대를 전부 잡아도 하나 더 준다.
	var drops := 1 if enemy.carrier else 0
	var g: int = enemy.formation_group
	if g != 0 and formations.has(g):
		formations[g] += 1
		if formations[g] >= FORMATION_SIZE:
			drops += 1
			formations.erase(g)
	for i in drops:
		spawn_powerup(enemy.global_position + Vector2(i * 30.0, 0))
	_update_hud()


# ---------- 파워업 ----------
func spawn_powerup(pos: Vector2, kind: String = "") -> Node:
	if kind == "":
		kind = _pick_weighted(DROP_WEIGHT.keys(), DROP_WEIGHT.values())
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


func _on_player_damaged(hp: int) -> void:
	if hp > 0:
		play_sfx("PlayerHit")
	_update_hud()


func _on_player_died() -> void:
	if game_over:
		return
	game_over = true
	over_time = 0.0
	best = maxf(best, score)
	spawn_timer.stop()
	player.set_process(false)
	for c in _containers():
		c.process_mode = Node.PROCESS_MODE_DISABLED  # 적·총알·아이템 멈춤
	hint_label.text = "Time %s   Score %d  (%d kills)   -   Press Enter or R to restart" % [time_text(), int(score), kills]
	game_over_panel.show()
	_stop_bgm()
	play_sfx("GameOver")
	_update_hud()


# ---------- 화면 표시 ----------
func time_text() -> String:
	var s := int(elapsed)
	return "%02d:%02d" % [s / 60, s % 60]


func _update_hud() -> void:
	score_label.text = "SCORE  %d" % int(score)
	best_label.text = "BEST   %d" % int(best)
	time_label.text = time_text()
	_set_cells(hp_cells, maxi(player.hp, 0), HP_ON)
	_set_cells(shot_cells, player.shot_level, SHOT_ON)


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
	bgm.play()


func _stop_bgm() -> void:
	sound_log.append("BGM_STOP")
	bgm.stop()


func _on_bgm_finished() -> void:
	if not game_over:
		bgm.play()  # 반복


func toggle_mute() -> void:
	var muted := not AudioServer.is_bus_mute(0)
	AudioServer.set_bus_mute(0, muted)
	mute_label.visible = muted
