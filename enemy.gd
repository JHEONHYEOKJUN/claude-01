extends Area2D
## 적 공용 스크립트. 종류별 값은 enemy_a/b/c.tscn 인스펙터에서 정한다.
##
## 쏘는 방식(pattern)
##   STRAIGHT: 아래로 쏜다 / AIMED: 플레이어 쪽으로 쏜다 / TURRET: 3발 부채꼴
## 움직임(move, main이 생성할 때 정한다)
##   DEFAULT: 직선으로 내려옴(TURRET은 위에 멈춰 좌우 이동 후 떠남)
##   SWAY:    좌우로 S자를 그리며 내려오고 아래로 사라짐
##   SIDE:    화면 옆에서 나타나 가로지름
##   DIVE:    내려오다 멈춰 깜빡인 뒤, 그때 플레이어 위치로 돌진해 지나감
##   PATH:    편대 비행. 정해진 곡선(Curve2D)을 따라감

signal shoot(pos: Vector2, velocity: Vector2)
signal damaged(enemy: Node)  # 맞았지만 아직 살아 있음
signal died(enemy: Node, points: int)

enum Pattern { STRAIGHT, AIMED, TURRET }
enum Move { DEFAULT, SWAY, SIDE, DIVE, PATH }
enum State { DESCEND, STRAFE, LEAVE, WINDUP, DASH }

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
@export_group("Moves")
@export var sway_amp := 110.0  ## S자 좌우 폭(px)
@export var sway_freq := 2.4  ## S자 빠르기(rad/s)
@export var side_speed := 220.0
@export var dive_y_range := Vector2(100, 220)
@export var dive_windup := 0.6
@export var dive_speed := 480.0
@export var path_speed := 220.0

var move: Move = Move.DEFAULT
var side_dir := 1.0
var curve: Curve2D
var path_progress := 0.0
var formation_group := 0
## 아이템을 가진 적(main의 CARRIERS 표로 정해진 적만). 그림은 같고 둘레를 도는 빛 알갱이(CarrierGlow)로 보인다.
## 잡으면 item을 떨군다.
var carrier := false
var item := ""

var hp := 0
var velocity := Vector2.ZERO
var target: Node2D
var fire_cd := 0.0
var state := State.DESCEND
var stop_y := 120.0
var strafe_dir := 1.0
var stay := 0.0
var windup := 0.0
var t_alive := 0.0
var dead := false
var flash := 0.0
var hit_cd := 0.0  ## 다음 맞을 때 깜빡임까지 남은 시간


## main이 move를 정한 뒤 부른다. rng는 main의 것을 같이 써서 판이 재현되게 한다.
func setup(rng: RandomNumberGenerator, target_node: Node2D) -> void:
	target = target_node
	hp = max_hp
	fire_cd = first_shot_delay
	stop_y = rng.randf_range(stop_y_range.x, stop_y_range.y)
	if move == Move.DIVE:
		stop_y = rng.randf_range(dive_y_range.x, dive_y_range.y)
	strafe_dir = 1.0 if rng.randf() < 0.5 else -1.0


func _ready() -> void:
	add_to_group("enemy")
	if hp <= 0:
		hp = max_hp
	area_entered.connect(_on_area_entered)


## 움직임에 맞는 그림으로 바꾼다. 그림이 없으면 씬에 있는 기본 그림을 그대로 쓴다.
func set_look(tex: Texture2D) -> void:
	if tex != null:
		($Visual as Sprite2D).texture = tex


## 아이템을 가진 적으로 만든다(빛 알갱이 켜기).
func set_carrier(item_kind: String) -> void:
	carrier = true
	item = item_kind
	$CarrierGlow.show()


func _process(delta: float) -> void:
	t_alive += delta
	var view := get_viewport_rect().size
	match move:
		Move.SWAY:
			velocity = Vector2(sway_amp * sway_freq * cos(sway_freq * t_alive), speed)
		Move.SIDE:
			velocity = Vector2(side_dir * side_speed, 25.0)
		Move.DIVE:
			_update_dive(delta)
		Move.PATH:
			if not _update_path(delta):
				return
		_:
			if pattern == Pattern.TURRET:
				_update_turret(delta, view)
			else:
				velocity = Vector2(0, speed)
	if move != Move.PATH:
		position += velocity * delta

	if state == State.DESCEND and position.y >= stop_y:
		if pattern == Pattern.TURRET and move == Move.DEFAULT:
			position.y = stop_y
			state = State.STRAFE
		elif move == Move.DIVE:
			position.y = stop_y
			state = State.WINDUP
			windup = dive_windup

	var on_screen := position.y > 0.0 and position.x > 0.0 and position.x < view.x
	var can_fire := on_screen and (state == State.STRAFE if pattern == Pattern.TURRET and move == Move.DEFAULT else state == State.DESCEND)
	fire_cd -= delta
	if can_fire and fire_cd <= 0.0:
		fire_cd = fire_interval
		_fire()

	hit_cd -= delta
	if flash > 0.0:
		flash -= delta
		modulate = Color(2.5, 2.5, 2.5) if flash > 0.0 else Color.WHITE
	elif state == State.WINDUP:
		modulate = Color(2.2, 2.2, 2.2) if int(windup * 16.0) % 2 == 0 else Color.WHITE

	var out_bottom := position.y > view.y + 60.0
	var out_side := position.x < -80.0 or position.x > view.x + 80.0
	var out_top := position.y < -60.0 and (state == State.LEAVE or state == State.DASH)
	if out_bottom or out_side or out_top:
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


func _update_dive(delta: float) -> void:
	match state:
		State.DESCEND:
			velocity = Vector2(0, speed)
		State.WINDUP:
			velocity = Vector2.ZERO
			windup -= delta
			if windup <= 0.0:
				var dir := Vector2.DOWN
				if is_instance_valid(target):
					dir = (target.global_position - global_position).normalized()
				velocity = dir * dive_speed
				state = State.DASH
				modulate = Color.WHITE


## 곡선을 따라간다. 끝에 닿으면 지우고 false를 돌려준다.
func _update_path(delta: float) -> bool:
	if curve == null:
		velocity = Vector2(0, speed)
		position += velocity * delta
		return true
	var old := position
	path_progress += path_speed * delta
	if path_progress >= curve.get_baked_length():
		queue_free()
		return false
	position = curve.sample_baked(path_progress)
	velocity = (position - old) / maxf(delta, 0.0001)
	return true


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
	# 맞을 때 깜빡임: 0.05초 밝게, 그 뒤 최소 0.07초는 원래대로(계속 맞아도 깜빡임이 보이게)
	if hit_cd <= 0.0:
		flash = 0.05
		hit_cd = 0.12
	if hp <= 0:
		dead = true
		died.emit(self, points)
		queue_free()
	else:
		damaged.emit(self)
