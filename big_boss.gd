extends Node2D
## 대형 보스(스테이지 끝, WARNING 뒤). 본체가 화면 가로를 꽉 채우고 위쪽에 자리 잡아 위아래로 출렁인다.
## - 부위(Parts, boss_part.tscn): 본체 아래에 떠 있는 포대들. 각자 체력·탄막이 있다. 부수면 PART_POINTS점.
## - 코어(Core): 본체 가운데. 부위가 남아 있으면 닫혀 있어 피해가 없고, 부위가 다 부서지면 열린다. 코어가 죽으면 보스 처치.
## - 본체(Body): 맞아도 피해가 없다(총알이 튕김). 부딪히면 내가 피해를 받는다. 양 끝 포(guns)가 쏜다.
## 그림: res://art/sprites/bigboss/body_<번호>.png(원본 576x80, 화면 2배 = 1152x160). 없으면 Placeholder 도형.

signal shoot(pos: Vector2, velocity: Vector2)
signal damaged(boss: Node)
signal part_destroyed(part: Node, points: int)
signal core_opened(boss: Node)
signal died(boss: Node, points: int)
signal deflected(pos: Vector2)

const PartScene := preload("res://boss_part.tscn")
const PatternRunner := preload("res://pattern_runner.gd")
const MidBoss := preload("res://boss.gd")
const BODY_SIZE := Vector2(1152, 160)  ## 화면 크기
const PART_POINTS := 500
const CORE_POS := Vector2(0, 52)

## 보스별: 코어 체력, 처치 점수, 부위들(자리·체력·탄막), 본체 양 끝 포(자리·탄막)
## 코어 탄막은 중간보스 표(boss.gd PATTERNS)의 마지막 단계를 쓴다.
const BIG_BOSSES := {
	1: {"core_hp": 60, "points": 5000,
		"parts": [
			{"home": Vector2(-300, 165), "hp": 30, "patterns": [{"type": "aimed", "every": 1.6, "count": 3, "gap": 0.12, "speed": 250.0}]},
			{"home": Vector2(300, 165), "hp": 30, "offset": 2.0, "patterns": [{"type": "fan", "every": 1.8, "count": 3, "spread": 30.0, "speed": 230.0}]},
		],
		"guns": [Vector2(-500, 55), Vector2(500, 55)],
		"gun_patterns": [{"type": "down", "every": 3.0, "count": 3, "spread": 24.0, "speed": 190.0, "start": 2.0}]},
	2: {"core_hp": 80, "points": 8000,
		"parts": [
			{"home": Vector2(-280, 170), "hp": 40, "patterns": [{"type": "spiral", "every": 0.16, "arms": 2, "rot": 14.0, "speed": 165.0}]},
			{"home": Vector2(280, 170), "hp": 40, "offset": 3.1, "patterns": [{"type": "spiral", "every": 0.16, "arms": 2, "rot": -14.0, "speed": 165.0}]},
		],
		"guns": [Vector2(-500, 55), Vector2(500, 55)],
		"gun_patterns": [{"type": "aimed", "every": 2.4, "count": 2, "gap": 0.15, "speed": 240.0, "start": 2.0}]},
	3: {"core_hp": 100, "points": 11000,
		"parts": [
			{"home": Vector2(-340, 160), "hp": 40, "patterns": [{"type": "ring", "every": 2.2, "count": 10, "rot": 12.0, "speed": 170.0}]},
			{"home": Vector2(0, 190), "hp": 40, "offset": 1.5, "wander": Vector2(90, 10), "patterns": [{"type": "fan", "every": 1.5, "count": 5, "spread": 40.0, "speed": 230.0}]},
			{"home": Vector2(340, 160), "hp": 40, "offset": 3.1, "patterns": [{"type": "ring", "every": 2.2, "count": 10, "rot": -12.0, "angle": 18.0, "speed": 170.0, "start": 2.1}]},
		],
		"guns": [Vector2(-500, 55), Vector2(500, 55)],
		"gun_patterns": [{"type": "down", "every": 2.8, "count": 3, "spread": 24.0, "speed": 200.0, "start": 2.0}]},
	4: {"core_hp": 120, "points": 14000,
		"parts": [
			{"home": Vector2(-320, 165), "hp": 50, "patterns": [{"type": "aimed", "every": 0.4, "count": 1, "gap": 0.0, "speed": 300.0}]},
			{"home": Vector2(0, 195), "hp": 50, "offset": 1.5, "wander": Vector2(70, 10), "patterns": [{"type": "spiral", "every": 0.14, "arms": 3, "rot": 10.0, "speed": 180.0}]},
			{"home": Vector2(320, 165), "hp": 50, "offset": 3.1, "patterns": [{"type": "aimed", "every": 0.4, "count": 1, "gap": 0.0, "speed": 300.0, "start": 1.2}]},
		],
		"guns": [Vector2(-500, 55), Vector2(500, 55)],
		"gun_patterns": [{"type": "aimed", "every": 2.2, "count": 3, "gap": 0.12, "speed": 260.0, "start": 2.0}]},
	5: {"core_hp": 150, "points": 18000,
		"parts": [
			{"home": Vector2(-400, 150), "hp": 50, "patterns": [{"type": "ring", "every": 1.8, "count": 12, "rot": 10.0, "speed": 180.0}]},
			{"home": Vector2(-150, 195), "hp": 50, "offset": 1.0, "patterns": [{"type": "aimed", "every": 1.3, "count": 3, "gap": 0.1, "speed": 290.0}]},
			{"home": Vector2(150, 195), "hp": 50, "offset": 2.1, "patterns": [{"type": "fan", "every": 1.5, "count": 5, "spread": 36.0, "speed": 240.0}]},
			{"home": Vector2(400, 150), "hp": 50, "offset": 3.1, "patterns": [{"type": "ring", "every": 1.8, "count": 12, "rot": -10.0, "speed": 180.0, "start": 1.7}]},
		],
		"guns": [Vector2(-500, 55), Vector2(500, 55)],
		"gun_patterns": [{"type": "down", "every": 2.6, "count": 5, "spread": 40.0, "speed": 200.0, "start": 2.0}]},
}

@export var enter_speed := 70.0
@export var enter_y := 86.0  ## 자리 잡는 높이(본체 가운데)
@export var bob_amp := 10.0
@export var bob_speed := 0.8

var boss_id := 1
var target: Node2D
var speed_mult := 1.0
var points := 5000
var max_hp := 1
## 남은 체력 합(부위 + 코어). 중간보스(boss.gd)와 같은 이름으로 읽을 수 있게 한다.
var hp: int:
	get:
		return hp_total()
var entering := true
var dead := false
var t := 0.0
var velocity := Vector2.ZERO
var half_size := BODY_SIZE / 2.0  ## main(폭발 범위)·봇이 쓴다
var half_width := BODY_SIZE.x / 2.0
var parts: Array = []
var gun_runners: Array = []
var guns: Array = []

@onready var body: Area2D = $Body
@onready var core: Area2D = $Core
@onready var parts_root: Node2D = $Parts


func setup(id: int, target_node: Node2D, mult: float = 1.0) -> void:
	boss_id = id
	target = target_node
	speed_mult = mult
	var info: Dictionary = BIG_BOSSES[id]
	points = info.points
	var tex_path := "res://art/sprites/bigboss/body_%d.png" % id
	if ResourceLoader.exists(tex_path):
		($Body/Visual as Sprite2D).texture = load(tex_path)
		$Body/Visual.visible = true
		$Body/Placeholder.visible = false
	max_hp = 0
	for p_info in info.parts:
		var part: Area2D = PartScene.instantiate()
		parts_root.add_child(part)
		part.setup(id, p_info, target_node, mult)
		part.points = PART_POINTS
		_connect_part(part)
		part.died.connect(_on_part_died)
		parts.append(part)
		max_hp += part.max_hp
	var core_pats: Array = MidBoss.PATTERNS[id].back()
	core.setup(id, {"home": CORE_POS, "hp": info.core_hp, "patterns": core_pats, "radius": 34.0}, target_node, mult)
	core.points = points
	_connect_part(core)
	core.died.connect(_on_core_died)
	max_hp += core.max_hp
	guns = info.guns
	for g in guns:
		var r := PatternRunner.new()
		r.set_patterns(info.gun_patterns)
		gun_runners.append(r)


func _connect_part(part: Node) -> void:
	part.shoot.connect(func(pos, vel): shoot.emit(pos, vel))
	part.damaged.connect(func(_p): damaged.emit(self))
	part.deflected.connect(func(pos): deflected.emit(pos))


func _ready() -> void:
	body.area_entered.connect(_on_body_hit)


## 남은 체력(살아 있는 부위 + 코어)
func hp_total() -> int:
	var total := 0
	for p in parts:
		if is_instance_valid(p) and not p.dead:
			total += p.hp
	if is_instance_valid(core) and not core.dead:
		total += core.hp
	return total


func hp_ratio() -> float:
	return float(hp_total()) / float(maxi(max_hp, 1))


func alive_parts() -> Array:
	return parts.filter(func(p): return is_instance_valid(p) and not p.dead)


func _process(delta: float) -> void:
	if dead:
		return
	t += delta
	var old := position
	if entering:
		position.y += enter_speed * delta
		if position.y >= enter_y:
			position.y = enter_y
			entering = false
			t = 0.0
			for p in parts + [core]:
				p.entering = false
	else:
		position.y = enter_y + bob_amp * sin(t * bob_speed)
		for i in guns.size():
			gun_runners[i].update(delta, global_position + guns[i], target, speed_mult, func(pos, vel): shoot.emit(pos, vel))
	velocity = (position - old) / maxf(delta, 0.0001)


func _on_body_hit(area: Area2D) -> void:
	if area.is_in_group("player_bullet") and not area.is_queued_for_deletion():
		area.queue_free()
		deflected.emit(area.global_position)


func _on_part_died(part: Node, pts: int) -> void:
	part_destroyed.emit(part, pts)
	if alive_parts().is_empty() and core.shielded:
		core.open()
		core_opened.emit(self)


func _on_core_died(_c: Node, _pts: int) -> void:
	if dead:
		return
	dead = true
	# 같은 프레임에 본체 포가 더 쏘면 main이 총알을 치운 뒤에 남는다(지워질 때까지 멈춘다).
	set_process(false)
	died.emit(self, points)
	queue_free()


## 확인·테스트용: amount만큼 부위부터 차례로 깎고, 남으면 코어를 깎는다(부위가 다 부서지면 코어가 열린다).
## 실제 게임에서는 총알이 부위·코어에 직접 맞는다. 등장 중에는 피해가 없다.
func take_hit(amount: int = 1) -> void:
	var left := amount
	for p in alive_parts():
		if left <= 0:
			return
		var d: int = mini(left, p.hp)
		p.take_hit(d)
		left -= d
	if left > 0 and is_instance_valid(core) and not core.dead:
		core.take_hit(mini(left, core.hp))


## 확인·테스트용: 등장을 건너뛰고 바로 자리를 잡는다.
func arrive_now() -> void:
	position.y = enter_y
	entering = false
	t = 0.0
	for p in parts + [core]:
		if is_instance_valid(p):
			p.entering = false


## 확인·테스트용: 부위를 모두 부순다(코어가 열린다).
func debug_break_parts() -> void:
	for p in alive_parts():
		p.entering = false
		p.take_hit(p.hp)
