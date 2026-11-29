extends SceneTree

const POD_PATH := "res://art/sprites/player/pod.png"
const POD_SIZE := 10
const PALETTE := {
	".": Color(0, 0, 0, 0),
	"o": Color("#1F5A80"),
	"b": Color("#59D9FF"),
	"h": Color("#A8EEFF"),
	"d": Color("#258AB8"),
	"l": Color("#D9FAFF"),
}

var pod_rows: Array[String] = [
	"....oo....",
	"...oddo...",
	"..ohddho..",
	".ohbbbbho.",
	"obhbllbhbo",
	"obhbbbbhbo",
	".odbbbbdo.",
	".ooddddoo.",
	"..ooddoo..",
	"...oooo...",
]

func _initialize() -> void:
	var problem := validate_pod()
	if not problem.is_empty():
		fail(problem)
		return

	var sprite := Image.create(POD_SIZE, POD_SIZE, false, Image.FORMAT_RGBA8)
	for y in range(POD_SIZE):
		for x in range(POD_SIZE):
			sprite.set_pixel(x, y, PALETTE[pod_rows[y][x]])

	var save_error := sprite.save_png(POD_PATH)
	if save_error != OK:
		fail("PNG 저장 실패 (%s)" % error_string(save_error))
		return

	print("SPRITE_OK ", POD_PATH)
	quit(0)

func validate_pod() -> String:
	if pod_rows.size() != POD_SIZE:
		return "행 수는 %d여야 합니다." % POD_SIZE

	var solid: Dictionary = {}
	for y in range(POD_SIZE):
		var row := pod_rows[y]
		if row.length() != POD_SIZE:
			return "%d행의 글자 수는 %d여야 합니다." % [y + 1, POD_SIZE]
		for x in range(POD_SIZE):
			var pixel := row[x]
			if not PALETTE.has(pixel):
				return "%d행 %d열에 팔레트에 없는 문자가 있습니다." % [y + 1, x + 1]
			if pixel != row[POD_SIZE - 1 - x]:
				return "%d행 %d열 좌우 대칭 불일치" % [y + 1, x + 1]
			if pixel != ".":
				solid[Vector2i(x, y)] = true

	if solid.is_empty():
		return "불투명 픽셀이 없습니다."

	var start: Vector2i = solid.keys()[0]
	var pending: Array[Vector2i] = [start]
	solid.erase(start)
	while not pending.is_empty():
		var point: Vector2i = pending.pop_back()
		for direction in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var neighbor: Vector2i = point + direction
			if solid.erase(neighbor):
				pending.append(neighbor)

	if not solid.is_empty():
		return "상하좌우로 이어지지 않은 불투명 픽셀이 있습니다."
	return ""

func fail(problem: String) -> void:
	printerr("SPRITE_FAIL ", problem)
	quit(1)
