extends Area2D
## 플레이어 총알. 위로 날아가고, 적이 맞으면 적 쪽에서 지운다.

@export var speed := 900.0


func _ready() -> void:
	add_to_group("player_bullet")


func _process(delta: float) -> void:
	position.y -= speed * delta
	if position.y < -30.0:
		queue_free()
