extends Area2D
## 파워업 아이템. 천천히 내려오고, 플레이어가 닿으면 플레이어 쪽에서 먹는다.
##   W 탄 갈래(초록) / H 체력 회복(빨강) / S 보호막(노랑)
## 그림(res://art/sprites/items/item_<소문자>.png)이 있으면 그 그림을, 없으면 색 사각형 + 글자를 보여 준다.

const COLORS := {
	"W": Color(0.35, 1.0, 0.5),
	"H": Color(1.0, 0.35, 0.4),
	"S": Color(1.0, 0.9, 0.3),
}

@export var kind := "W"
@export var speed := 90.0

var t := 0.0
var _uses_icon := false


func _ready() -> void:
	add_to_group("powerup")
	$Inner.color = COLORS.get(kind, Color.WHITE)
	$Letter.text = kind
	var path := "res://art/sprites/items/item_%s.png" % kind.to_lower()
	if ResourceLoader.exists(path):
		_uses_icon = true
		($Icon as Sprite2D).texture = load(path)
		$Icon.visible = true
		$Border.visible = false
		$Inner.visible = false
		$Letter.visible = false


func _process(delta: float) -> void:
	t += delta
	position.y += speed * delta
	# 눈에 띄게 살짝 깜빡인다.
	var pulse := 0.6 + 0.4 * sin(t * 8.0)
	if _uses_icon:
		$Icon.modulate = Color(1, 1, 1).lerp(Color(1.6, 1.6, 1.6), (pulse - 0.6) / 0.4)
	else:
		$Border.modulate.a = pulse
	if position.y > get_viewport_rect().size.y + 30.0:
		queue_free()
