extends Area2D
## 중간보스(스테이지 잡몹 구간 가운데에 나온다). main이 setup(boss_id, ...)으로 몇 번인지 정한다.
## 위에서 내려와 자리를 잡고 좌우로 천천히 움직이며, 체력 비율에 따라 단계(phase)가 바뀐다.
## 단계마다 여러 패턴을 동시에 쓴다(패턴 형식은 pattern_runner.gd).
## 표(BOSSES·PATTERNS)는 원래 스테이지 보스 값이다. 중간보스로 쓸 때는 체력 MID_HP_RATIO배, 마지막 단계를 뺀다.

signal shoot(pos: Vector2, velocity: Vector2)
signal damaged(boss: Node)
signal phase_changed(boss: Node, phase: int)
signal died(boss: Node, points: int)

const PatternRunner := preload("res://pattern_runner.gd")
## 중간보스 체력 배율, 점수 배율
const MID_HP_RATIO := 0.6
const MID_POINTS_RATIO := 0.5

## 보스별 그림 크기(원본 px, 화면은 2배), 체력, 처치 점수, 단계 시작 체력 비율
const BOSSES := {
	1: {"size": Vector2(40, 28), "hp": 60, "points": 2000, "phases": [1.0, 0.66]},
	2: {"size": Vector2(44, 30), "hp": 90, "points": 4000, "phases": [1.0, 0.66]},
	3: {"size": Vector2(48, 32), "hp": 130, "points": 6000, "phases": [1.0, 0.66, 0.33]},
	4: {"size": Vector2(52, 32), "hp": 170, "points": 8000, "phases": [1.0, 0.66, 0.33]},
	5: {"size": Vector2(56, 36), "hp": 220, "points": 10000, "phases": [1.0, 0.66, 0.33]},
}
## 보스별·단계별 패턴 목록
const PATTERNS := {
	1: [
		[{"type": "aimed", "every": 1.4, "count": 3, "gap": 0.12, "speed": 260.0}],
		[{"type": "aimed", "every": 1.4, "count": 3, "gap": 0.12, "speed": 260.0},
			{"type": "ring", "every": 2.0, "count": 12, "rot": 15.0, "speed": 180.0}],
	],
	2: [
		[{"type": "spiral", "every": 0.12, "arms": 2, "rot": 13.0, "speed": 170.0}],
		[{"type": "spiral", "every": 0.12, "arms": 2, "rot": 13.0, "speed": 170.0},
			{"type": "aimed", "every": 1.6, "count": 5, "gap": 0.1, "speed": 280.0}],
	],
	3: [
		[{"type": "ring", "every": 1.6, "count": 14, "rot": 0.0, "speed": 170.0, "double": true}],
		[{"type": "fan", "every": 1.1, "count": 5, "spread": 40.0, "speed": 240.0}],
		[{"type": "spiral", "every": 0.07, "arms": 3, "rot": 11.0, "speed": 210.0}],
	],
	4: [
		[{"type": "aimed", "every": 0.18, "count": 1, "gap": 0.0, "speed": 320.0}],
		[{"type": "spiral", "every": 0.1, "arms": 2, "rot": 12.0, "speed": 180.0},
			{"type": "spiral", "every": 0.1, "arms": 2, "rot": -12.0, "speed": 180.0}],
		[{"type": "ring", "every": 1.4, "count": 18, "rot": 10.0, "speed": 190.0},
			{"type": "aimed", "every": 1.0, "count": 3, "gap": 0.1, "speed": 300.0}],
	],
	5: [
		[{"type": "ring", "every": 1.3, "count": 16, "rot": 11.0, "speed": 185.0},
			{"type": "aimed", "every": 1.2, "count": 3, "gap": 0.1, "speed": 290.0}],
		[{"type": "spiral", "every": 0.09, "arms": 2, "rot": 13.0, "speed": 185.0},
			{"type": "spiral", "every": 0.09, "arms": 2, "rot": -13.0, "speed": 185.0},
			{"type": "aimed", "every": 0.25, "count": 1, "gap": 0.0, "speed": 320.0}],
		[{"type": "ring", "every": 0.9, "count": 20, "rot": 9.0, "speed": 200.0},
			{"type": "spiral", "every": 0.06, "arms": 3, "rot": 12.0, "speed": 210.0},
			{"type": "aimed", "every": 0.8, "count": 5, "gap": 0.08, "speed": 330.0}],
	],
}

@export var enter_speed := 90.0  ## 등장할 때 내려오는 속도
@export var enter_y := 130.0  ## 자리 잡는 높이
@export var sway_amp := 300.0  ## 좌우 이동 폭(px)
@export var sway_speed := 0.45  ## 좌우 이동 빠르기(rad/s)
@export var muzzle_offset := 0.6  ## 총알이 나오는 위치(그림 높이의 비율, 아래쪽)

var boss_id := 1
var max_hp := 60
var hp := 60
var points := 2000
var phase := 0
var speed_mult := 1.0  ## 스테이지 5에서 총알이 빨라진다
var target: Node2D
var entering := true
var dead := false
var t := 0.0
var flash := 0.0  ## 단계 변화 깜빡임 남은 시간
const HIT_ON := 0.05
const HIT_OFF := 0.07
const HIT_COLOR := Color(2.4, 2.4, 2.4)
var hit_on := 0.0  ## 맞아서 밝게 보이는 남은 시간
var hit_cd := 0.0  ## 다음 맞을 때 깜빡임까지 남은 시간
var half_size := Vector2(40, 28)
var half_width := 32.0  ## 봇·충돌 판단용(그림 폭 절반보다 조금 작게)
var velocity := Vector2.ZERO
var runner := PatternRunner.new()
## 단계 시작 체력 비율(중간보스면 마지막 단계를 뺀 것)
var thresholds: Array = []


## mid면 중간보스: 체력 MID_HP_RATIO배, 점수 MID_POINTS_RATIO배, 마지막 단계 없음.
func setup(id: int, target_node: Node2D, mult: float = 1.0, mid: bool = true) -> void:
	boss_id = id
	target = target_node
	speed_mult = mult
	var info: Dictionary = BOSSES[id]
	thresholds = info.phases.duplicate()
	if mid:
		max_hp = int(round(info.hp * MID_HP_RATIO))
		points = int(info.points * MID_POINTS_RATIO)
		if thresholds.size() > 1:
			thresholds.pop_back()
	else:
		max_hp = info.hp
		points = info.points
	hp = max_hp
	half_size = info.size  # 원본 크기의 절반 × 2배 = 원본 크기
	half_width = info.size.x * 0.8
	var shape := RectangleShape2D.new()
	shape.size = info.size * 2.0 * Vector2(0.8, 0.7)  # 그림보다 조금 작게
	$CollisionShape2D.shape = shape
	var ph: ColorRect = $Placeholder
	ph.size = info.size * 2.0
	ph.position = -info.size
	var tex_path := "res://art/sprites/bosses/boss_%d.png" % id
	if ResourceLoader.exists(tex_path):
		($Visual as Sprite2D).texture = load(tex_path)
		$Visual.visible = true
		ph.visible = false
	_enter_phase(0)


func _ready() -> void:
	add_to_group("boss")
	area_entered.connect(_on_area_entered)


func hp_ratio() -> float:
	return float(hp) / float(max_hp)


func _enter_phase(p: int) -> void:
	phase = p
	runner.set_patterns(PATTERNS[boss_id][p], 0.8)  # 단계가 바뀐 뒤 잠깐 쉬고 시작


func _process(delta: float) -> void:
	t += delta
	var view := get_viewport_rect().size
	var old := position
	if entering:
		position.y += enter_speed * delta
		if position.y >= enter_y:
			position.y = enter_y
			entering = false
			t = 0.0
	else:
		position.x = view.x / 2.0 + sway_amp * sin(t * sway_speed)
		runner.update(delta, _muzzle(), target, speed_mult, func(pos, vel): shoot.emit(pos, vel))
	velocity = (position - old) / maxf(delta, 0.0001)

	hit_on -= delta
	hit_cd -= delta
	if flash > 0.0:
		# 단계가 바뀔 때의 긴 깜빡임이 맞을 때 깜빡임보다 우선
		flash -= delta
		modulate = Color(2.2, 2.2, 2.2) if int(flash * 20.0) % 2 == 0 else Color.WHITE
	else:
		modulate = HIT_COLOR if hit_on > 0.0 else Color.WHITE


## half_size는 화면 기준 절반 크기(원본 크기 × 2배 ÷ 2 = 원본 크기)
func _muzzle() -> Vector2:
	return global_position + Vector2(0, half_size.y * muzzle_offset)


func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("player_bullet"):
		area.queue_free()
		take_hit()


## 맞을 때 깜빡임: HIT_ON초 밝게, 그 뒤 최소 HIT_OFF초는 원래대로 둔다.
## 계속 맞아도(5갈래·유도탄 동시 명중) 밝은 상태로 붙어 있지 않고 눈에 보이게 깜빡인다.
func _hit_flash() -> void:
	if hit_cd <= 0.0:
		hit_on = HIT_ON
		hit_cd = HIT_ON + HIT_OFF


func take_hit(amount: int = 1) -> void:
	if dead or entering:
		return
	hp -= amount
	if hp <= 0:
		hp = 0
		dead = true
		died.emit(self, points)
		queue_free()
		return
	damaged.emit(self)
	_hit_flash()
	var p := 0
	for i in thresholds.size():
		if hp_ratio() <= thresholds[i]:
			p = i
	if p > phase:
		_enter_phase(p)
		flash = 0.4
		phase_changed.emit(self, p)
