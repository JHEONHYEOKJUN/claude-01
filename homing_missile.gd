extends Area2D
## 보조무기 포드가 쏘는 유도탄. 가장 가까운 적·보스를 찾아 초당 turn_rate 라디안까지 방향을 틀며 쫓는다.
## 내 총알과 같은 충돌 레이어(3)·그룹(player_bullet)이라, 적·보스가 맞으면 피해 1을 받고 유도탄은 사라진다.
## 그림(res://art/sprites/player/missile.png, 위를 향함)이 없으면 작은 사각형으로 보인다.

const TEX := "res://art/sprites/player/missile.png"

@export var speed := 420.0
@export var turn_rate := 5.0  ## 초당 최대 회전(라디안)
@export var life := 3.0
@export var retarget_every := 0.2

var velocity := Vector2(0, -420)
var target: Node2D
var t := 0.0
var _retarget := 0.0


func _ready() -> void:
	add_to_group("player_bullet")
	velocity = velocity.normalized() * speed
	if ResourceLoader.exists(TEX):
		($Visual as Sprite2D).texture = load(TEX)
		$Visual.visible = true
		$Placeholder.visible = false
	rotation = velocity.angle() + PI / 2.0


func _process(delta: float) -> void:
	t += delta
	if t > life:
		queue_free()
		return
	_retarget -= delta
	if _retarget <= 0.0 or not _alive(target):
		_retarget = retarget_every
		target = _find_target()
	if _alive(target):
		var want := (target.global_position - global_position).angle()
		var cur := velocity.angle()
		var diff := wrapf(want - cur, -PI, PI)
		var step := clampf(diff, -turn_rate * delta, turn_rate * delta)
		velocity = Vector2.from_angle(cur + step) * speed
	position += velocity * delta
	rotation = velocity.angle() + PI / 2.0
	var view := get_viewport_rect().size
	if position.y < -40.0 or position.y > view.y + 40.0 or position.x < -40.0 or position.x > view.x + 40.0:
		queue_free()


## n은 타입을 적지 않는다: 이미 지워진 적이 들어오면 타입 검사에서 먼저 오류가 나기 때문(봇 실전에서 발견).
func _alive(n) -> bool:
	if not is_instance_valid(n) or n.is_queued_for_deletion():
		return false
	if n.get("dead") == true:
		return false
	if n.get("shielded") == true:  # 닫힌 대형 보스 코어는 노리지 않는다(부위부터)
		return false
	if n.is_in_group("boss") and n.get("entering") == true:
		return false
	return true


## 가장 가까운 적·보스(화면 안, 죽지 않은 것)
func _find_target() -> Node2D:
	var best: Node2D = null
	var best_d := INF
	var view := get_viewport_rect().size
	for g in ["enemy", "boss"]:
		for n in get_tree().get_nodes_in_group(g):
			var node := n as Node2D
			if node == null or not _alive(node):
				continue
			var p := node.global_position
			if p.y < 0.0 or p.x < 0.0 or p.x > view.x:
				continue
			var d := global_position.distance_squared_to(p)
			if d < best_d:
				best_d = d
				best = node
	return best
