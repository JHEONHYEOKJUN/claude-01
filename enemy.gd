extends Area2D
## 적 공용 스크립트. 종류별 값은 enemy_a/b/c.tscn 인스펙터에서 정한다.
##   STRAIGHT: 내려오며 아래로 쏜다
##   AIMED:    내려오며 플레이어 쪽으로 쏜다
##   TURRET:   위쪽까지 내려와 멈춘 뒤 좌우로 움직이며 3발 부채꼴로 쏘고, stay_time 뒤 위로 떠난다

signal shoot(pos: Vector2, velocity: Vector2)
signal damaged(enemy: Node)  # 맞았지만 아직 살아 있음
signal died(enemy: Node, points: int)

enum Pattern { STRAIGHT, AIMED, TURRET }

@export var kind := "A"
@export var pattern: Pattern = Pattern.STRAIGHT
@export var max_hp := 1
@export var speed := 140.0
@export var fire_interval := 1.5
@export var first_shot_delay := 0.8
@export var bullet_speed := 300.0
@export var points := 100
@export var half_width := 16.0
@export var muzzle_offset := 14.0
@export_group("Turret")
@export var stop_y_range := Vector2(80, 200)
@export var strafe_speed := 120.0
@export var stay_time := 8.0
@export var spread_deg := 15.0

enum State { DESCEND, STRAFE, LEAVE }

var hp := 0
var velocity := Vector2.ZERO
var target: Node2D
var fire_cd := 0.0
var state := State.DESCEND
var stop_y := 120.0
var strafe_dir := 1.0
var stay := 0.0
var dead := false
var flash := 0.0


## main이 생성 직후 부른다. rng는 main의 것을 같이 써서 판이 재현되게 한다.
func setup(rng: RandomNumberGenerator, target_node: Node2D) -> void:
	target = target_node
	hp = max_hp
	fire_cd = first_shot_delay
	stop_y = rng.randf_range(stop_y_range.x, stop_y_range.y)
	strafe_dir = 1.0 if rng.randf() < 0.5 else -1.0


func _ready() -> void:
	add_to_group("enemy")
	if hp <= 0:
		hp = max_hp
	area_entered.connect(_on_area_entered)


func _process(delta: float) -> void:
	var view := get_viewport_rect().size
	if pattern == Pattern.TURRET:
		_update_turret(delta, view)
	else:
		velocity = Vector2(0, speed)
	position += velocity * delta
	if pattern == Pattern.TURRET and state == State.DESCEND and position.y >= stop_y:
		position.y = stop_y
		state = State.STRAFE

	var can_fire := position.y > 0.0 and (pattern != Pattern.TURRET or state == State.STRAFE)
	fire_cd -= delta
	if can_fire and fire_cd <= 0.0:
		fire_cd = fire_interval
		_fire()

	if flash > 0.0:
		flash -= delta
		modulate = Color(2.5, 2.5, 2.5) if flash > 0.0 else Color.WHITE

	if position.y > view.y + 60.0 or (state == State.LEAVE and position.y < -60.0):
		queue_free()


func _update_turret(delta: float, view: Vector2) -> void:
	match state:
		State.DESCEND:
			velocity = Vector2(0, speed)
		State.STRAFE:
			stay += delta
			if position.x < half_width + 10.0:
				strafe_dir = 1.0
			elif position.x > view.x - half_width - 10.0:
				strafe_dir = -1.0
			velocity = Vector2(strafe_dir * strafe_speed, 0)
			if stay >= stay_time:
				state = State.LEAVE
		State.LEAVE:
			velocity = Vector2(0, -speed)


func _fire() -> void:
	var origin := global_position + Vector2(0, muzzle_offset)
	match pattern:
		Pattern.STRAIGHT:
			shoot.emit(origin, Vector2(0, bullet_speed))
		Pattern.AIMED:
			var dir := Vector2.DOWN
			if is_instance_valid(target):
				dir = (target.global_position - origin).normalized()
			shoot.emit(origin, dir * bullet_speed)
		Pattern.TURRET:
			for a in [-spread_deg, 0.0, spread_deg]:
				shoot.emit(origin, Vector2.DOWN.rotated(deg_to_rad(a)) * bullet_speed)


func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("player_bullet"):
		area.queue_free()
		take_hit()


func take_hit() -> void:
	if dead:
		return
	hp -= 1
	flash = 0.06
	if hp <= 0:
		dead = true
		died.emit(self, points)
		queue_free()
	else:
		damaged.emit(self)
