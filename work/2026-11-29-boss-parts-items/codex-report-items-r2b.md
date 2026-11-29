결과: 못 돌림

```gdscript
extends SceneTree

const WIDTH: int = 16
const HEIGHT: int = 20
const SYMBOL_WIDTH: int = 8
const SYMBOL_X: int = 4
const OUTPUT_DIR: String = "res://work/2026-11-29-boss-parts-items/out"

# . 투명, o 외곽선, b 테두리, u 밝은 유리, g 어두운 유리, w 반사광
var CAPSULE: Array[String] = [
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
	".obggggggggggbo.",
	".obggggggggggbo.",
	"..obggggggggbo..",
	"...oobbbbbboo...",
	".....oooooo.....",
]

# 상징의 점은 아래에 있는 유리 픽셀을 유지한다.
var WEAPON: Array[String] = [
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

var HEART: Array[String] = [
	".pp..pp.",
	"pppppppp",
	"pppppppp",
	".pppppp.",
	"..pppp..",
	"...pp...",
]

var SHIELD: Array[String] = [
	"llllllll",
	"lccppccl",
	"lccppccl",
	"lccppccl",
	"lccppccl",
	".lcppcl.",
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

### 2. 도안별 줄 수와 글자 수

줄 번호는 1부터 센다.

| 줄 | CAPSULE (20줄) | WEAPON (10줄) | HEART (6줄) | SHIELD (9줄) |
|---:|---:|---:|---:|---:|
| 1 | 16 | 8 | 8 | 8 |
| 2 | 16 | 8 | 8 | 8 |
| 3 | 16 | 8 | 8 | 8 |
| 4 | 16 | 8 | 8 | 8 |
| 5 | 16 | 8 | 8 | 8 |
| 6 | 16 | 8 | 8 | 8 |
| 7 | 16 | 8 | — | 8 |
| 8 | 16 | 8 | — | 8 |
| 9 | 16 | 8 | — | 8 |
| 10 | 16 | 8 | — | — |
| 11 | 16 | — | — | — |
| 12 | 16 | — | — | — |
| 13 | 16 | — | — | — |
| 14 | 16 | — | — | — |
| 15 | 16 | — | — | — |
| 16 | 16 | — | — | — |
| 17 | 16 | — | — | — |
| 18 | 16 | — | — | — |
| 19 | 16 | — | — | — |
| 20 | 16 | — | — | — |

캡슐 16·17번째 줄의 가운데 `g`를 각각 10개로 맞췄다. 15~18번째 줄의 불투명 폭은 `16 → 14 → 14 → 12`이며, 폭이 줄어드는 곳에서 양쪽이 각 1픽셀씩 들어간다. 도안상 모든 행의 불투명 구간은 가운데에서 이어지므로 캡슐은 한 덩어리이며 외딴 픽셀이 없다.

### 3. 못 한 것 / 걱정되는 점

도안의 글자 수와 대칭을 답변에서 직접 확인했다. Godot 실행, PNG 저장, 렌더 확인, 프로젝트 적용은 수행하지 않았다.