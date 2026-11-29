extends Area2D
## 플레이어 우주선. 상하좌우 이동(화면 전체), Space/Z 연사, 체력 3칸.
## 맞으면 1칸 줄고 잠깐 무적(깜빡임). 적 총알과 적 본체 모두 피해를 준다.
## 파워업: 탄 갈래(W)·연사 속도(R)는 0~3단계, 맞으면 각각 1단계씩 내려간다.
##         체력 회복(H), 보호막(S, 몇 초 동안 피해 없음).

signal shoot(shots: Array)  # [[위치, 속도], ...] 한 번 쏠 때의 총알들
signal damaged(hp: int)
signal died
signal powered(kind: String, result: String)

const MAX_LEVEL := 3
## 탄 갈래 단계별 [x 위치 차이, 각도(도)] 목록
const SHOT_PATTERNS := [
	[[0.0, 0.0]],
	[[-7.0, 0.0], [7.0, 0.0]],
	[[0.0, -10.0], [0.0, 0.0], [0.0, 10.0]],
	[[0.0, -20.0], [0.0, -10.0], [0.0, 0.0], [0.0, 10.0], [0.0, 20.0]],
]
## 연사 속도 단계별 발사 간격(초): 초당 8, 10, 12, 15발
const RATE_INTERVALS := [0.125, 0.1, 1.0 / 12.0, 1.0 / 15.0]

@export var speed := 420.0
@export var max_hp := 3
@export var invuln_time := 1.0
@export var shield_time := 5.0
@export var bullet_speed := 900.0
@export var half_size := Vector2(22, 14)
@export var muzzle_offset := -16.0

var hp := 3
var shot_level := 0
var rate_level := 0
var shield := 0.0
var invuln := 0.0
var fire_cd := 0.0
var alive := true
## 테스트·성능 측정용. 켜면 피해를 받지 않는다.
var god_mode := false

@onready var ship: CanvasItem = $Ship
@onready var shield_vis: CanvasItem = $Shield


func _ready() -> void:
	area_entered.connect(_on_area_entered)


func reset(start_pos: Vector2) -> void:
	position = start_pos
	hp = max_hp
	shot_level = 0
	rate_level = 0
	shield = 0.0
	invuln = 0.0
	fire_cd = 0.0
	alive = true
	ship.visible = true
	shield_vis.visible = false
	set_process(true)


func fire_interval() -> float:
	return RATE_INTERVALS[rate_level]


func _process(delta: float) -> void:
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var view := get_viewport_rect().size
	position += dir * speed * delta
	position.x = clampf(position.x, half_size.x, view.x - half_size.x)
	position.y = clampf(position.y, half_size.y, view.y - half_size.y)

	fire_cd -= delta
	if Input.is_action_pressed("fire") and fire_cd <= 0.0:
		fire_cd = fire_interval()
		var shots := []
		for p in SHOT_PATTERNS[shot_level]:
			var v := Vector2.UP.rotated(deg_to_rad(p[1])) * bullet_speed
			shots.append([position + Vector2(p[0], muzzle_offset), v])
		shoot.emit(shots)

	if shield > 0.0:
		shield -= delta
		# 끝나기 1초 전부터 깜빡여서 알려 준다.
		shield_vis.visible = shield > 1.0 or int(shield * 10.0) % 2 == 0
		if shield <= 0.0:
			shield_vis.visible = false

	if invuln > 0.0:
		invuln -= delta
		ship.visible = int(invuln * 12.0) % 2 == 0
		if invuln <= 0.0:
			ship.visible = true
	elif alive:
		# 무적이 끝났는데 아직 겹쳐 있는 적이 있으면 그때 피해를 받는다.
		for a in get_overlapping_areas():
			if a.is_in_group("powerup"):
				continue
			_take_hit(a)
			break


## 파워업 효과를 적용하고 결과를 돌려준다: up / max / heal / full / shield
func apply_powerup(kind: String) -> String:
	match kind:
		"W":
			if shot_level >= MAX_LEVEL:
				return "max"
			shot_level += 1
			return "up"
		"R":
			if rate_level >= MAX_LEVEL:
				return "max"
			rate_level += 1
			return "up"
		"H":
			if hp >= max_hp:
				return "full"
			hp += 1
			return "heal"
		"S":
			shield = shield_time
			shield_vis.visible = true
			return "shield"
	return "unknown"


func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("powerup"):
		if alive and not area.is_queued_for_deletion():
			var kind: String = area.kind
			area.queue_free()
			powered.emit(kind, apply_powerup(kind))
		return
	_take_hit(area)


func _take_hit(area: Area2D) -> void:
	if not alive or god_mode or invuln > 0.0:
		return
	if shield > 0.0:
		if area.is_in_group("enemy_bullet"):
			area.queue_free()
		return
	hp -= 1
	shot_level = maxi(0, shot_level - 1)
	rate_level = maxi(0, rate_level - 1)
	invuln = invuln_time
	if area.is_in_group("enemy_bullet"):
		area.queue_free()
	damaged.emit(hp)
	if hp <= 0:
		alive = false
		ship.visible = true
		died.emit()
