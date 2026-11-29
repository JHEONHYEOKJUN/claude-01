extends Area2D
## 플레이어 우주선. 상하좌우 이동(화면 전체), Space/Z 연사, 체력 3칸.
## 맞으면 1칸 줄고 잠깐 무적(깜빡임). 적 총알과 적 본체 모두 피해를 준다.

signal shoot(pos: Vector2)
signal damaged(hp: int)
signal died

@export var speed := 420.0
@export var max_hp := 3
@export var fire_interval := 0.125  # 초당 8발
@export var invuln_time := 1.0
@export var half_size := Vector2(22, 14)
@export var muzzle_offset := -16.0

var hp := 3
var invuln := 0.0
var fire_cd := 0.0
var alive := true
## 테스트·성능 측정용. 켜면 피해를 받지 않는다.
var god_mode := false

@onready var ship: CanvasItem = $Ship


func _ready() -> void:
	area_entered.connect(_on_area_entered)


func reset(start_pos: Vector2) -> void:
	position = start_pos
	hp = max_hp
	invuln = 0.0
	fire_cd = 0.0
	alive = true
	ship.visible = true
	set_process(true)


func _process(delta: float) -> void:
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var view := get_viewport_rect().size
	position += dir * speed * delta
	position.x = clampf(position.x, half_size.x, view.x - half_size.x)
	position.y = clampf(position.y, half_size.y, view.y - half_size.y)

	fire_cd -= delta
	if Input.is_action_pressed("fire") and fire_cd <= 0.0:
		fire_cd = fire_interval
		shoot.emit(position + Vector2(0, muzzle_offset))

	if invuln > 0.0:
		invuln -= delta
		ship.visible = int(invuln * 12.0) % 2 == 0
		if invuln <= 0.0:
			ship.visible = true
	elif alive:
		# 무적이 끝났는데 아직 겹쳐 있는 적이 있으면 그때 피해를 받는다.
		for a in get_overlapping_areas():
			_take_hit(a)
			break


func _on_area_entered(area: Area2D) -> void:
	_take_hit(area)


func _take_hit(area: Area2D) -> void:
	if not alive or god_mode or invuln > 0.0:
		return
	hp -= 1
	invuln = invuln_time
	if area.is_in_group("enemy_bullet"):
		area.queue_free()
	damaged.emit(hp)
	if hp <= 0:
		alive = false
		ship.visible = true
		died.emit()
