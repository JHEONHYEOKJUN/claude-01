extends Area2D
## 적 총알. 정해진 속도로 날아가고, 플레이어가 맞으면 플레이어 쪽에서 지운다.

var velocity := Vector2(0, 300)


func _ready() -> void:
	add_to_group("enemy_bullet")


func _process(delta: float) -> void:
	position += velocity * delta
	var view := get_viewport_rect().size
	if position.x < -30.0 or position.x > view.x + 30.0 or position.y < -30.0 or position.y > view.y + 30.0:
		queue_free()
