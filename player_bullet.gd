extends Area2D
## 플레이어 총알. 정해진 속도로 날아가고(탄 갈래에 따라 비스듬히), 적이 맞으면 적 쪽에서 지운다.

var velocity := Vector2(0, -900)


func _ready() -> void:
	add_to_group("player_bullet")
	rotation = Vector2.UP.angle_to(velocity)


func _process(delta: float) -> void:
	position += velocity * delta
	var view := get_viewport_rect().size
	if position.y < -30.0 or position.x < -30.0 or position.x > view.x + 30.0:
		queue_free()
