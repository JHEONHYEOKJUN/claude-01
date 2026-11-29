extends Node2D
## 먼 배경: 행성·은하가 가끔(interval_range초마다) 화면 위에서 나타나 별보다 느리게 내려간다.
## 게임 진행용 rng와 따로 쓰는 무작위라서, 배경 때문에 적 등장 같은 게임 결과가 바뀌지 않는다.
## 그림은 res://art/bg/*.png. 없으면 아무것도 나오지 않는다.

const TEXTURE_PATHS := ["res://art/bg/planet_ring.png", "res://art/bg/planet_small.png", "res://art/bg/galaxy.png"]

@export var interval_range := Vector2(20.0, 30.0)  ## 다음 것이 나올 때까지(초)
@export var first_delay := 4.0  ## 시작 후 첫 번째가 나오기까지(초)
@export var speed_range := Vector2(10.0, 15.0)  ## 내려가는 속도(px/s). 가장 먼 별(20~28)보다 느리게
@export var pixel_scale := 2.0
@export var tint := Color(0.75, 0.75, 0.85, 0.8)  ## 어둡고 흐리게

var rng := RandomNumberGenerator.new()
var textures: Array[Texture2D] = []
var timer := 0.0
var bag: Array[int] = []  # 섞은 순서대로 하나씩 꺼낸다(세 그림이 고르게 돌아가며 나온다)


func _ready() -> void:
	rng.randomize()
	for p in TEXTURE_PATHS:
		if ResourceLoader.exists(p):
			textures.append(load(p))
	reset()


func reset() -> void:
	for c in get_children():
		c.queue_free()
	timer = first_delay


func _process(delta: float) -> void:
	var view := get_viewport_rect().size
	for s in get_children():
		s.position.y += s.get_meta("speed") * delta
		if s.position.y - s.get_meta("half_h") > view.y:
			s.queue_free()
	if textures.is_empty():
		return
	timer -= delta
	if timer <= 0.0:
		timer = rng.randf_range(interval_range.x, interval_range.y)
		spawn()


## 하나를 화면 위에 내보낸다. 모든 그림이 한 번씩 나온 뒤에 다시 섞는다.
func spawn() -> Sprite2D:
	var view := get_viewport_rect().size
	if bag.is_empty():
		for i in textures.size():
			bag.append(i)
		for i in range(bag.size() - 1, 0, -1):
			var j := rng.randi_range(0, i)
			var tmp := bag[i]
			bag[i] = bag[j]
			bag[j] = tmp
	var idx: int = bag.pop_back()
	var s := Sprite2D.new()
	s.texture = textures[idx]
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.scale = Vector2.ONE * pixel_scale
	s.modulate = tint
	s.flip_h = rng.randf() < 0.5
	var half: Vector2 = s.texture.get_size() * pixel_scale / 2.0
	s.position = Vector2(rng.randf_range(half.x, view.x - half.x), -half.y)
	s.set_meta("speed", rng.randf_range(speed_range.x, speed_range.y))
	s.set_meta("half_h", half.y)
	add_child(s)
	return s
