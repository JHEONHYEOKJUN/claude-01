extends Area2D
## 파워업 아이템(캡슐). 천천히 내려오고, 플레이어가 닿으면 플레이어 쪽에서 먹는다.
##   W 탄 갈래 / H 체력 회복 / S 보호막(방패)
## 그림(res://art/sprites/items/item_<소문자>.png, 같은 캡슐 + 안의 상징)이 있으면 그 그림을, 없으면 색 사각형 + 글자를 보여 준다.
## magnet이 정해져 있으면(대형 보스가 떨군 것) 잠깐 뒤 그쪽으로 끌려간다(스테이지가 바로 넘어가므로).

const COLORS := {
	"W": Color(1.0, 0.7, 0.25),
	"H": Color(1.0, 0.35, 0.4),
	"S": Color(0.45, 0.8, 1.0),
}
const MAGNET_DELAY := 0.4
const MAGNET_SPEED := 520.0

@export var kind := "W"
@export var speed := 90.0

var t := 0.0
var magnet: Node2D = null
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
	if is_instance_valid(magnet) and t > MAGNET_DELAY:
		position = position.move_toward(magnet.global_position, MAGNET_SPEED * delta)
	else:
		position.y += speed * delta
	# 눈에 띄게 살짝 깜빡인다.
	var pulse := 0.6 + 0.4 * sin(t * 8.0)
	if _uses_icon:
		$Icon.modulate = Color(1, 1, 1).lerp(Color(1.6, 1.6, 1.6), (pulse - 0.6) / 0.4)
	else:
		$Border.modulate.a = pulse
	if position.y > get_viewport_rect().size.y + 30.0:
		queue_free()
