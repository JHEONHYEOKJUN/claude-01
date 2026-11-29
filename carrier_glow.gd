extends Node2D
## 아이템을 가진 적 둘레를 도는 빛 알갱이. 자식 점(Dot1~)들을 같은 간격으로 타원 궤도에 돌린다.
## 적 그림은 다른 적과 같고, 이 빛으로만 구별한다. 반지름은 적 씬에서 정한다.

@export var radius := 22.0
@export var period := 1.1  ## 한 바퀴 시간(초)
@export var squash := 0.6  ## 세로 납작함(1이면 원)

var t := 0.0


func _process(delta: float) -> void:
	if not visible:
		return
	t += delta
	var dots := get_children()
	for i in dots.size():
		var a := TAU * (t / period + float(i) / float(dots.size()))
		var d := dots[i] as Node2D
		d.position = Vector2(cos(a) * radius, sin(a) * radius * squash)
		d.modulate.a = 0.8 + 0.2 * sin(t * 9.0 + float(i) * 1.7)
		d.z_index = 1 if sin(a) > 0.0 else -1  # 앞뒤로 도는 느낌
