extends Node2D
## 세로 슈팅 게임 진행: 적 생성(시간에 따라 종류 추가), 총알, 점수, 체력, 게임 오버/재시작.
## 조작: 방향키/WASD 이동, Space/Z 발사. 게임 오버 후 Enter 또는 R로 재시작.

const InputSetup := preload("res://input_setup.gd")
const PlayerBulletScene := preload("res://player_bullet.tscn")
const EnemyBulletScene := preload("res://enemy_bullet.tscn")
const ENEMY_SCENES := {
	"A": preload("res://enemy_a.tscn"),
	"B": preload("res://enemy_b.tscn"),
	"C": preload("res://enemy_c.tscn"),
}
## 이 시간(초)부터 등장한다.
const UNLOCK_TIME := {"A": 0.0, "B": 20.0, "C": 45.0}
## 등장한 종류끼리의 생성 비율.
const SPAWN_WEIGHT := {"A": 6, "B": 3, "C": 1}
const SPAWN_START := 1.2
const SPAWN_MIN := 0.5
const SPAWN_DECAY := 0.01
const TIME_SCORE_PER_SEC := 10.0
const RESTART_DELAY := 0.6

@onready var player: Area2D = $Player
@onready var enemies: Node2D = $Enemies
@onready var player_bullets: Node2D = $PlayerBullets
@onready var enemy_bullets: Node2D = $EnemyBullets
@onready var spawn_timer: Timer = $SpawnTimer
@onready var score_label: Label = $HUD/ScoreLabel
@onready var best_label: Label = $HUD/BestLabel
@onready var hp_label: Label = $HUD/HPLabel
@onready var game_over_panel: Control = $HUD/GameOverPanel
@onready var hint_label: Label = $HUD/GameOverPanel/Center/VBox/Hint

## 0이 아니면 이 시드로 고정해서 같은 판이 재현된다(테스트·성능 측정용).
@export var fixed_seed := 0

var rng := RandomNumberGenerator.new()
var elapsed := 0.0
var score := 0.0
var best := 0.0
var kills := 0
var game_over := false
var over_time := 0.0


func _ready() -> void:
	InputSetup.ensure()
	if fixed_seed != 0:
		rng.seed = fixed_seed
	else:
		rng.randomize()
	player.shoot.connect(_on_player_shoot)
	player.damaged.connect(_on_player_damaged)
	player.died.connect(_on_player_died)
	spawn_timer.timeout.connect(_spawn_enemy)
	_reset()


func _containers() -> Array[Node2D]:
	return [enemies, player_bullets, enemy_bullets]


func _reset() -> void:
	for c in _containers():
		for n in c.get_children():
			c.remove_child(n)
			n.queue_free()
		c.process_mode = Node.PROCESS_MODE_INHERIT
	elapsed = 0.0
	score = 0.0
	kills = 0
	game_over = false
	over_time = 0.0
	var view := get_viewport_rect().size
	player.reset(Vector2(view.x / 2.0, view.y - 60.0))
	game_over_panel.hide()
	spawn_timer.wait_time = SPAWN_START
	spawn_timer.start()
	_update_hud()


func _process(delta: float) -> void:
	if game_over:
		over_time += delta
		if over_time > RESTART_DELAY and (Input.is_action_just_pressed("ui_accept") or Input.is_key_pressed(KEY_R)):
			_reset()
		return

	elapsed += delta
	score += delta * TIME_SCORE_PER_SEC
	spawn_timer.wait_time = maxf(SPAWN_MIN, SPAWN_START - elapsed * SPAWN_DECAY)
	_update_hud()


## 지금 시간에 나올 수 있는 적 종류.
func available_kinds() -> Array[String]:
	var kinds: Array[String] = []
	for k in ["A", "B", "C"]:
		if elapsed >= UNLOCK_TIME[k]:
			kinds.append(k)
	return kinds


func _pick_kind() -> String:
	var kinds := available_kinds()
	var total := 0
	for k in kinds:
		total += SPAWN_WEIGHT[k]
	var r := rng.randf() * total
	for k in kinds:
		r -= SPAWN_WEIGHT[k]
		if r < 0.0:
			return k
	return kinds[kinds.size() - 1]


## kind를 비우면 시간에 맞춰 고른다. 테스트에서 종류를 지정할 수 있다.
func _spawn_enemy(kind: String = "") -> Node:
	if kind == "":
		kind = _pick_kind()
	var e: Node = ENEMY_SCENES[kind].instantiate()
	e.setup(rng, player)
	var view_w := get_viewport_rect().size.x
	e.position = Vector2(rng.randf_range(e.half_width + 8.0, view_w - e.half_width - 8.0), -30.0)
	e.shoot.connect(_on_enemy_shoot)
	e.died.connect(_on_enemy_died)
	enemies.add_child(e)
	return e


func _on_player_shoot(pos: Vector2) -> void:
	var b := PlayerBulletScene.instantiate()
	b.position = pos
	player_bullets.add_child(b)


func _on_enemy_shoot(pos: Vector2, vel: Vector2) -> void:
	var b := EnemyBulletScene.instantiate()
	b.position = pos
	b.velocity = vel
	enemy_bullets.add_child(b)


func _on_enemy_died(_enemy: Node, points: int) -> void:
	if game_over:
		return
	score += points
	kills += 1
	_update_hud()


func _on_player_damaged(_hp: int) -> void:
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
		c.process_mode = Node.PROCESS_MODE_DISABLED  # 적·총알 멈춤
	hint_label.text = "Score %d  (%d kills)   -   Press Enter or R to restart" % [int(score), kills]
	game_over_panel.show()
	_update_hud()


func _update_hud() -> void:
	score_label.text = "SCORE  %d" % int(score)
	best_label.text = "BEST   %d" % int(best)
	hp_label.text = "HP  %d/%d" % [maxi(player.hp, 0), player.max_hp]
