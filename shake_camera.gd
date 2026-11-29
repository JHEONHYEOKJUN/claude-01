extends Camera2D
## 화면 흔들림. shake(세기 px, 시간 초)를 부르면 그동안 offset을 무작위로 흔들고 점점 줄인다.
## 점수·체력 표시(HUD, CanvasLayer)는 카메라와 상관없어 흔들리지 않는다.
## 게임 진행용 rng와 따로 쓰는 무작위라서 게임 결과(재현성)에 영향이 없다.

var rng := RandomNumberGenerator.new()
var strength := 0.0
var duration := 0.0
var left := 0.0


func _ready() -> void:
	rng.randomize()


func shake(amount: float, time: float) -> void:
	# 더 센 흔들림이 오면 덮어쓰고, 약한 것은 무시한다.
	if amount >= strength * (left / maxf(duration, 0.001)):
		strength = amount
		duration = time
		left = time


func _process(delta: float) -> void:
	if left <= 0.0:
		offset = Vector2.ZERO
		return
	left -= delta
	var k := maxf(left, 0.0) / duration
	offset = Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * strength * k
