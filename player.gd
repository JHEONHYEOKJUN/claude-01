extends Area2D
## 플레이어 우주선. 좌우로 움직이고, 블록에 닿으면 hit 신호를 보낸다.

signal hit

@export var speed := 540.0
@export var half_width := 22.0


func _ready() -> void:
	area_entered.connect(_on_area_entered)


func _process(delta: float) -> void:
	var dir := Input.get_axis("ui_left", "ui_right")
	if Input.is_key_pressed(KEY_A):
		dir -= 1.0
	if Input.is_key_pressed(KEY_D):
		dir += 1.0
	dir = clampf(dir, -1.0, 1.0)
	var view_w := get_viewport_rect().size.x
	position.x = clampf(position.x + dir * speed * delta, half_width, view_w - half_width)


func _on_area_entered(_area: Area2D) -> void:
	hit.emit()
