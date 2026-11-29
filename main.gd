extends Node2D
## Sky Dodge 게임 진행 담당: 블록 생성, 점수, 게임 오버/재시작.
## 조작: ←/→ 또는 A/D 이동, 게임 오버 후 Space/Enter 또는 R로 재시작.

const BlockScene := preload("res://block.tscn")

@onready var player: Area2D = $Player
@onready var blocks: Node2D = $Blocks
@onready var spawn_timer: Timer = $SpawnTimer
@onready var score_label: Label = $HUD/ScoreLabel
@onready var best_label: Label = $HUD/BestLabel
@onready var game_over_panel: Control = $HUD/GameOverPanel
@onready var hint_label: Label = $HUD/GameOverPanel/Center/VBox/Hint

## 0이 아니면 이 시드로 고정해서 같은 판이 재현된다(테스트·성능 측정용).
@export var fixed_seed := 0

var rng := RandomNumberGenerator.new()
var elapsed := 0.0
var score := 0.0
var best := 0.0
var game_over := false


func _ready() -> void:
	if fixed_seed != 0:
		rng.seed = fixed_seed
	else:
		rng.randomize()
	player.hit.connect(_on_player_hit)
	spawn_timer.timeout.connect(_spawn_block)
	_reset()


func _reset() -> void:
	for b in blocks.get_children():
		blocks.remove_child(b)
		b.queue_free()
	blocks.process_mode = Node.PROCESS_MODE_INHERIT
	elapsed = 0.0
	score = 0.0
	game_over = false
	player.position.x = get_viewport_rect().size.x / 2.0
	player.set_process(true)
	game_over_panel.hide()
	spawn_timer.wait_time = 0.6
	spawn_timer.start()
	_update_hud()


func _process(delta: float) -> void:
	if game_over:
		if Input.is_action_just_pressed("ui_accept") or Input.is_key_pressed(KEY_R):
			_reset()
		return

	# 시간이 갈수록 블록이 더 자주 나온다.
	elapsed += delta
	score += delta * 10.0
	spawn_timer.wait_time = maxf(0.12, 0.6 - elapsed * 0.012)
	_update_hud()


func _spawn_block() -> void:
	var view_w := get_viewport_rect().size.x
	var size := Vector2(rng.randf_range(30.0, 90.0), rng.randf_range(20.0, 40.0))
	var block := BlockScene.instantiate()
	block.setup(size, Color.from_hsv(rng.randf(), 0.55, 1.0), rng.randf_range(220.0, 360.0) + elapsed * 6.0)
	block.position = Vector2(rng.randf_range(size.x / 2.0, view_w - size.x / 2.0), -size.y)
	blocks.add_child(block)


func _on_player_hit() -> void:
	if game_over:
		return
	game_over = true
	best = maxf(best, score)
	spawn_timer.stop()
	player.set_process(false)
	blocks.process_mode = Node.PROCESS_MODE_DISABLED  # 블록 멈춤
	hint_label.text = "Score %d   -   Press Space or R to restart" % int(score)
	game_over_panel.show()
	_update_hud()


func _update_hud() -> void:
	score_label.text = "SCORE  %d" % int(score)
	best_label.text = "BEST   %d" % int(best)
