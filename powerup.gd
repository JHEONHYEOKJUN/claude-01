extends Area2D
## 파워업 아이템. 천천히 내려오고, 플레이어가 닿으면 플레이어 쪽에서 먹는다.
##   W 탄 갈래(초록) / R 연사 속도(파랑) / H 체력 회복(빨강) / S 보호막(노랑)

const COLORS := {
	"W": Color(0.35, 1.0, 0.5),
	"R": Color(0.4, 0.7, 1.0),
	"H": Color(1.0, 0.35, 0.4),
	"S": Color(1.0, 0.9, 0.3),
}

@export var kind := "W"
@export var speed := 90.0

var t := 0.0


func _ready() -> void:
	add_to_group("powerup")
	$Inner.color = COLORS.get(kind, Color.WHITE)
	$Letter.text = kind


func _process(delta: float) -> void:
	t += delta
	position.y += speed * delta
	# 눈에 띄게 테두리를 살짝 깜빡인다.
	$Border.modulate.a = 0.6 + 0.4 * sin(t * 8.0)
	if position.y > get_viewport_rect().size.y + 30.0:
		queue_free()
