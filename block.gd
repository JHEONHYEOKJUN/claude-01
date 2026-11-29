extends Area2D
## 떨어지는 블록. Main이 생성할 때 setup()으로 크기/색/속도를 정한다.

var speed := 300.0


func setup(block_size: Vector2, color: Color, fall_speed: float) -> void:
	speed = fall_speed
	var visual: ColorRect = $Visual
	visual.size = block_size
	visual.position = -block_size / 2.0
	visual.color = color
	# 모양 리소스는 모든 블록이 공유하므로 블록마다 새로 만든다.
	var shape := RectangleShape2D.new()
	shape.size = block_size
	$CollisionShape2D.shape = shape


func _process(delta: float) -> void:
	position.y += speed * delta
	if position.y > get_viewport_rect().size.y + 60.0:
		queue_free()
