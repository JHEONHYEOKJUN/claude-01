extends Sprite2D
## 픽셀 폭발 한 번. 가로 띠 그림(res://art/fx/explosion.png, 6장면)을 frame_time초씩 넘기고 끝나면 사라진다.
## 그림이 없으면 아무것도 보이지 않고 바로 사라진다(게임에는 영향 없음).

const STRIP := "res://art/fx/explosion.png"
const FRAMES := 6

@export var frame_time := 0.06

var t := 0.0
var delay := 0.0  ## 이 시간(초) 뒤에 시작(보스 연쇄 폭발용)


func _ready() -> void:
	add_to_group("fx")
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if ResourceLoader.exists(STRIP):
		texture = load(STRIP)
		hframes = FRAMES
		frame = 0
	visible = delay <= 0.0


func _process(delta: float) -> void:
	if texture == null:
		queue_free()
		return
	if delay > 0.0:
		delay -= delta
		visible = delay <= 0.0
		return
	t += delta
	var f := int(t / frame_time)
	if f >= FRAMES:
		queue_free()
		return
	frame = f
