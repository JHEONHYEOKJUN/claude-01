# Codex 지시서 (2회차): 아이템 캡슐 3종 고치기

명령을 실행하려고 하지 말고, 답변 글로만 결과를 줘라. 저장·실행·검사·적용은 Claude가 한다.

## 1회차 네 코드 (Claude가 실행한 그대로, 문법 하나만 고침: `const CAPSULE/WEAPON/HEART/SHIELD: Array[String]` → `var`)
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
	".obgggggggggbo.",
	".obgggggggggbo.",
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

목표·크기·색·조건은 1회차와 같다: 16x20, 좌우 대칭, 한 덩어리, 외딴 점 없음, 같은 캡슐 + 안의 상징(W 힘이 솟는 위쪽 화살표·불꽃 금색, H 하트 빨강, S 방패 강철 파랑).

## 1회차 실행 결과 (Claude가 직접 돌림)
```
SPRITE_FAIL item_w capsule row 16 has 15 columns
SPRITE_FAIL item_h capsule row 16 has 15 columns
SPRITE_FAIL item_s capsule row 16 has 15 columns
```
→ 캡슐 도안 16번째 줄(0부터 세면 16)이 15글자라서 세 그림 모두 저장되지 않았다.

## 할 일
- 캡슐 도안의 모든 줄을 **정확히 16글자**로 고친다. 고친 뒤 **모든 도안(CAPSULE, WEAPON, HEART, SHIELD)의 줄마다 글자 수를 한 줄씩 적어서** 보고한다.
- 좌우 대칭이 깨지지 않게 고친다(16번째 줄은 바로 위·아래 줄과 모양이 이어져야 한다).
- 표는 처음부터 `var`로 쓴다.
- 나머지(색, 상징, 크기, 저장 경로)는 1회차 그대로.

## 보고 형식
첫 줄: `결과: 통과` | `결과: 실패` | `결과: 못 돌림`
1. ```gdscript 코드 블록 하나 (파일 전체)
2. 도안마다 줄 수와 각 줄 글자 수
3. 못 한 것 / 걱정되는 점
