결과: 못 돌림

```gdscript
extends SceneTree

const WIDTH: int = 16
const HEIGHT: int = 20
const SYMBOL_WIDTH: int = 8
const SYMBOL_X: int = 4
const OUTPUT_DIR: String = "res://work/2026-11-29-boss-parts-items/out"

# . 투명, o 외곽선, b 테두리, u 밝은 유리, g 어두운 유리, w 반사광
const CAPSULE: Array[String] = [
	".....oooooo.....",
	"...oobbbbbboo...",
	"..obuuuuuuuubo..",
	".obwuuuuuuuuwbo.",
	".obwuuuuuuuuwbo.",
	"obuuuuuuuuuuuubo",
	"obuuuuuuuuuuuubo",
	"obggggggggggggbo",
	"obggggggggggggbo",
	"obggggggggggggbo",
	"obggggggggggggbo",
	"obggggggggggggbo",
	"obggggggggggggbo",
	"obggggggggggggbo",
	"obggggggggggggbo",
	".obgggggggggbo.",
	".obgggggggggbo.",
	"..obggggggggbo..",
	"...oobbbbbboo...",
	".....oooooo.....",
]

# 상징의 점은 아래에 있는 유리 픽셀을 유지한다.
const WEAPON: Array[String] = [
	"...pp...",
	"..lppl..",
	".lp..pl.",
	"lpc..cpl",
	"...pp...",
	"..lppl..",
	".lp..pl.",
	"cpl..lpc",
	"...ll...",
	"...cc...",
]

const HEART: Array[String] = [
	".pp..pp.",
	"pppppppp",
	"pppppppp",
	".pppppp.",
	"..pppp..",
	"...pp...",
]

const SHIELD: Array[String] = [
	"llllllll",
	"lccppccl",
	"lccppccl",
	"lccppccl",
	"lccppccl",
	".lcp pcl.".replace(" ", ""),
	".lcppcl.",
	"..lppl..",
	"...ll...",
]


func _initialize() -> void:
	var folder_error: Error = DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(OUTPUT_DIR)
	)
	var folder_reason: String = ""
	if folder_error != OK:
		folder_reason = "output directory: " + error_string(folder_error)

	_make_sprite("item_w", WEAPON, 6, {
		"o": Color("#8A4A12"), "b": Color("#E0861F"),
		"c": Color("#FFB43C"), "l": Color("#FFE08A"), "p": Color("#FFF7D6"),
	}, folder_reason)
	_make_sprite("item_h", HEART, 8, {
		"o": Color("#7A1E2C"), "b": Color("#F0606A"), "p": Color("#FFE3E7"),
	}, folder_reason)
	_make_sprite("item_s", SHIELD, 7, {
		"o": Color("#2C3F7A"), "b": Color("#4E6FC4"),
		"c": Color("#7FA6FF"), "l": Color("#CFE0FF"), "p": Color("#FFFFFF"),
	}, folder_reason)
	quit()


func _make_sprite(
	sprite_name: String,
	symbol: Array[String],
	symbol_y: int,
	palette: Dictionary,
	folder_reason: String
) -> void:
	if not folder_reason.is_empty():
		print("SPRITE_FAIL ", sprite_name, " ", folder_reason)
		return

	if CAPSULE.size() != HEIGHT:
		print("SPRITE_FAIL ", sprite_name, " wrong capsule row count")
		return
	if symbol_y < 0 or symbol_y + symbol.size() > HEIGHT:
		print("SPRITE_FAIL ", sprite_name, " symbol outside canvas")
		return

	palette["."] = Color(0.0, 0.0, 0.0, 0.0)
	palette["u"] = Color("#2C3350")
	palette["g"] = Color("#1E2236")
	palette["w"] = Color("#FFFFFF")

	var image: Image = Image.create_empty(WIDTH, HEIGHT, false, Image.FORMAT_RGBA8)
	for y in range(HEIGHT):
		var row: String = CAPSULE[y]
		if row.length() != WIDTH:
			print("SPRITE_FAIL ", sprite_name, " capsule row ", y + 1, " has ", row.length(), " columns")
			return
		var symbol_row: String = ""
		if y >= symbol_y and y < symbol_y + symbol.size():
			symbol_row = symbol[y - symbol_y]
			if symbol_row.length() != SYMBOL_WIDTH:
				print("SPRITE_FAIL ", sprite_name, " symbol row ", y - symbol_y + 1, " has ", symbol_row.length(), " columns")
				return

		for x in range(WIDTH):
			var pixel: String = row[x]
			if not symbol_row.is_empty() and x >= SYMBOL_X and x < SYMBOL_X + SYMBOL_WIDTH:
				var mark: String = symbol_row[x - SYMBOL_X]
				if mark != ".":
					if pixel != "u" and pixel != "g":
						print("SPRITE_FAIL ", sprite_name, " symbol overlaps capsule at ", Vector2i(x, y))
						return
					pixel = mark
			if not palette.has(pixel):
				print("SPRITE_FAIL ", sprite_name, " unknown pixel ", pixel)
				return
			var color: Color = palette[pixel]
			image.set_pixel(x, y, color)

	if image.get_size() != Vector2i(WIDTH, HEIGHT):
		print("SPRITE_FAIL ", sprite_name, " wrong image size")
		return
	for y in range(HEIGHT):
		for x in range(SYMBOL_X * 2):
			if image.get_pixel(x, y) != image.get_pixel(WIDTH - 1 - x, y):
				print("SPRITE_FAIL ", sprite_name, " asymmetric pixel at ", Vector2i(x, y))
				return

	var path: String = OUTPUT_DIR.path_join(sprite_name + ".png")
	var save_error: Error = image.save_png(ProjectSettings.globalize_path(path))
	if save_error != OK:
		print("SPRITE_FAIL ", sprite_name, " save: ", error_string(save_error))
		return
	print("SPRITE_OK ", sprite_name)
```

2. 세 그림 모두 완성 도안은 20줄 × 16칸이다. 공통 캡슐은 1~20행 각 16글자이며, 상징은 가운데 8칸에 겹친다.

   | 그림 | 완성 도안 | 상징 도안 |
   |---|---|---|
   | `item_w` | 20줄, 각 16글자 | 10줄, 각 8글자 |
   | `item_h` | 20줄, 각 16글자 | 6줄, 각 8글자 |
   | `item_s` | 20줄, 각 16글자 | 9줄, 각 8글자 |

3. 첨부 확대본을 보고 H 하트를 옮겼다. 원본 하트와 픽셀 단위로 일치하는지, 세 PNG가 정상 저장되는지, 게임 화면에서 상징이 또렷하게 읽히는지는 확인하지 못했다.