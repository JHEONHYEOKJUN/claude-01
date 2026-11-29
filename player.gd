extends Area2D
## 플레이어 우주선. 상하좌우 이동(화면 전체), Space/Z 연사, 체력 3칸.
## 맞으면 1칸 줄고 잠깐 무적(깜빡임). 적 총알과 적 본체 모두 피해를 준다.
## 파워업(W) 단계 0~3, 맞으면 1단계 내려간다(2026-11-29 사용자 결정):
##   0 = 주무기 1갈래 / 1 = 2갈래 / 2 = 2갈래 + 유도탄 포드 1개 / 3 = 2갈래 + 포드 3개
## 체력 회복(H), 보호막(S, 몇 초 동안 피해 없음). 연사 속도는 초당 10발로 고정.

signal shoot(shots: Array)  # [[위치, 속도], ...] 한 번 쏠 때의 총알들
signal missile(pos: Vector2)  # 포드가 유도탄 한 발을 쏨
signal damaged(hp: int)
signal died
signal powered(kind: String, result: String)

const MAX_LEVEL := 3
## 주무기 단계별 [x 위치 차이, 각도(도)] 목록
const SHOT_PATTERNS := [
	[[0.0, 0.0]],
	[[-7.0, 0.0], [7.0, 0.0]],
	[[-7.0, 0.0], [7.0, 0.0]],
	[[-7.0, 0.0], [7.0, 0.0]],
]
## 단계별 보조무기(유도탄 포드) 수. 포드는 뒤 → 왼쪽 → 오른쪽 순서로 켜진다.
const POD_COUNTS := [0, 0, 1, 3]
const POD_TEX := "res://art/sprites/player/pod.png"
## 발사 간격(초): 초당 10발 고정
const FIRE_INTERVAL := 0.1

@export var speed := 420.0
@export var max_hp := 3
@export var invuln_time := 1.0
@export var shield_time := 5.0
@export var bullet_speed := 900.0
@export var half_size := Vector2(22, 14)
@export var muzzle_offset := -16.0
@export var missile_interval := 0.6  ## 포드 하나가 유도탄을 쏘는 간격(초)
@export var orbit_radius := 44.0  ## 포드가 도는 반지름(px)
@export var orbit_period := 2.0  ## 포드가 한 바퀴 도는 시간(초)

var orbit_angle := 0.0

var hp := 3
var shot_level := 0
var shield := 0.0
var invuln := 0.0
var fire_cd := 0.0
var alive := true
## 테스트·성능 측정용. 켜면 피해를 받지 않는다.
var god_mode := false

var pod_cd: Array[float] = [0.0, 0.0, 0.0]

@onready var ship: CanvasItem = $Ship
@onready var pods: Array[Sprite2D] = [$Pods/Back, $Pods/Left, $Pods/Right]
@onready var shield_vis: CanvasItem = $Shield


func _ready() -> void:
	area_entered.connect(_on_area_entered)
	# 포드 그림: Codex 그림이 있으면 쓰고, 없으면 작은 하늘색 사각형
	var tex: Texture2D = null
	if ResourceLoader.exists(POD_TEX):
		tex = load(POD_TEX)
	else:
		var img := Image.create(5, 5, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.35, 0.85, 1.0))
		tex = ImageTexture.create_from_image(img)
	for p in pods:
		p.texture = tex
	update_pods()


func reset(start_pos: Vector2) -> void:
	position = start_pos
	hp = max_hp
	shot_level = 0
	shield = 0.0
	invuln = 0.0
	fire_cd = 0.0
	alive = true
	ship.visible = true
	shield_vis.visible = false
	update_pods()
	set_process(true)


## 지금 단계에 켜져 있는 포드 수
func pod_count() -> int:
	return POD_COUNTS[shot_level]


## 단계에 맞게 포드를 켜고 끈다. 새로 켜진 포드는 발사 시간을 엇갈리게 맞춘다.
func update_pods() -> void:
	var n := pod_count()
	for i in pods.size():
		var on := i < n
		if on and not pods[i].visible:
			pod_cd[i] = missile_interval * float(i) / 3.0
		pods[i].visible = on
	_place_pods()


## 켜진 포드를 우주선 둘레 원 위에 같은 간격으로 놓는다(포드 수가 바뀌어도 간격이 다시 맞춰진다).
func _place_pods() -> void:
	var n := pod_count()
	for i in n:
		var a := orbit_angle + TAU * float(i) / float(n)
		pods[i].position = Vector2(cos(a), sin(a)) * orbit_radius


func fire_interval() -> float:
	return FIRE_INTERVAL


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

	# 보조무기 포드는 우주선 주변을 돈다.
	orbit_angle = fposmod(orbit_angle + TAU / orbit_period * delta, TAU)
	_place_pods()
	# 켜진 포드마다 missile_interval초에 한 발(발사 키를 누르고 있을 때만), 그 순간 포드 위치에서
	var firing := Input.is_action_pressed("fire")
	for i in pod_count():
		pod_cd[i] -= delta
		if firing and pod_cd[i] <= 0.0:
			pod_cd[i] = missile_interval
			missile.emit(pods[i].global_position + Vector2(0, -8))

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
			update_pods()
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
	update_pods()
	invuln = invuln_time
	if area.is_in_group("enemy_bullet"):
		area.queue_free()
	damaged.emit(hp)
	if hp <= 0:
		alive = false
		ship.visible = true
		died.emit()
