extends Area2D
## 대형 보스의 부위(본체에서 떨어져 떠 있는 포대)와 코어. big_boss.gd가 setup으로 값을 넣는다.
## - 부위: 정해진 자리(home) 주변을 천천히 움직이며 자기 탄막을 쏜다. 체력이 다 닳으면 부서진다.
## - 코어(is_core): 본체 가운데. 부위가 남아 있는 동안은 닫혀 있어(shielded) 맞아도 피해가 없고 쏘지 않는다.
##   부위가 다 부서지면 열리고(open), 그때부터 맞으며 탄막을 쏜다. 체력 ENRAGE_AT 이하면 더 자주 쏜다.
## 그림: 부위 res://art/sprites/bigboss/part_<번호>.png, 코어 core_<번호>_closed.png / core_<번호>_open.png
## (없으면 Placeholder 도형). 닫힌 코어는 그림이 없으면 Shutter 도형으로 덮는다.

signal shoot(pos: Vector2, velocity: Vector2)
signal damaged(part: Node)
signal died(part: Node, points: int)
signal deflected(pos: Vector2)  ## 닫힌 코어·등장 중에 맞음(피해 없음)

const PatternRunner := preload("res://pattern_runner.gd")
const HIT_ON := 0.05
const HIT_OFF := 0.07
const HIT_COLOR := Color(2.4, 2.4, 2.4)
const ENRAGE_AT := 0.5
const ENRAGE_RATE := 1.2

@export var is_core := false

var boss_id := 1
var max_hp := 30
var hp := 30
var points := 500
var home := Vector2.ZERO  ## 보스 기준 자리
var wander := Vector2(40, 14)  ## 자리 주변 움직임 폭(px)
var wander_speed := Vector2(0.8, 1.3)  ## rad/s
var phase_offset := 0.0
var muzzle_offset := 22.0
var radius := 26.0  ## 봇·충돌 판단용
var target: Node2D
var speed_mult := 1.0
var shielded := false
var entering := true
var dead := false
var enraged := false
var t := 0.0
var velocity := Vector2.ZERO
var hit_on := 0.0
var hit_cd := 0.0
var flash := 0.0
var runner := PatternRunner.new()
var _patterns: Array = []


## info: {home, hp, patterns, wander?, radius?}
func setup(id: int, info: Dictionary, target_node: Node2D, mult: float) -> void:
	boss_id = id
	target = target_node
	speed_mult = mult
	max_hp = int(info.hp)
	hp = max_hp
	home = info.get("home", Vector2.ZERO)
	position = home
	wander = info.get("wander", wander)
	phase_offset = float(info.get("offset", 0.0))
	radius = float(info.get("radius", radius))
	_patterns = info.patterns
	runner.set_patterns(_patterns, float(info.get("delay", 1.0)))
	var shape := CircleShape2D.new()
	shape.radius = radius
	$CollisionShape2D.shape = shape
	var ph: Polygon2D = $Placeholder
	ph.scale = Vector2.ONE * (radius / 26.0)
	if is_core:
		shielded = true
		ph.color = Color(1.0, 0.45, 0.3)
	_update_look()


func _ready() -> void:
	add_to_group("boss")
	area_entered.connect(_on_area_entered)


func hp_ratio() -> float:
	return float(hp) / float(max_hp)


## 코어를 연다(부위가 다 부서졌을 때 big_boss가 부른다).
func open() -> void:
	shielded = false
	flash = 0.6
	runner.set_patterns(_patterns, 1.0)
	_update_look()


func _update_look() -> void:
	var tex_path := ""
	if is_core:
		tex_path = "res://art/sprites/bigboss/core_%d_%s.png" % [boss_id, "closed" if shielded else "open"]
	else:
		tex_path = "res://art/sprites/bigboss/part_%d.png" % boss_id
	var has_tex := ResourceLoader.exists(tex_path)
	if has_tex:
		($Visual as Sprite2D).texture = load(tex_path)
	$Visual.visible = has_tex
	$Placeholder.visible = not has_tex
	$Shutter.visible = is_core and shielded and not has_tex


func _process(delta: float) -> void:
	t += delta
	var old := global_position
	if not is_core:
		position = home + Vector2(sin(t * wander_speed.x + phase_offset) * wander.x, sin(t * wander_speed.y + phase_offset) * wander.y)
	if not entering and not shielded and not dead:
		runner.update(delta, global_position + Vector2(0, muzzle_offset), target, speed_mult, func(pos, vel): shoot.emit(pos, vel))
	velocity = (global_position - old) / maxf(delta, 0.0001)

	hit_on -= delta
	hit_cd -= delta
	if flash > 0.0:
		flash -= delta
		modulate = Color(2.2, 2.2, 2.2) if int(flash * 20.0) % 2 == 0 else Color.WHITE
	elif shielded:
		modulate = Color(0.75, 0.75, 0.85)
	else:
		modulate = HIT_COLOR if hit_on > 0.0 else Color.WHITE


func _on_area_entered(area: Area2D) -> void:
	if not area.is_in_group("player_bullet") or area.is_queued_for_deletion():
		return
	area.queue_free()
	if shielded or entering:
		deflected.emit(area.global_position)
	else:
		take_hit()


func take_hit(amount: int = 1) -> void:
	if dead or entering or shielded:
		return
	hp -= amount
	if hp <= 0:
		hp = 0
		dead = true
		died.emit(self, points)
		queue_free()
		return
	damaged.emit(self)
	if hit_cd <= 0.0:
		hit_on = HIT_ON
		hit_cd = HIT_ON + HIT_OFF
	if is_core and not enraged and hp_ratio() <= ENRAGE_AT:
		enraged = true
		runner.rate = ENRAGE_RATE
		flash = 0.4
