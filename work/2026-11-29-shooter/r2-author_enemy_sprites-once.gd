extends SceneTree

const OUTLINE := Color("#121421")

const PALETTES := {
	"A": {
		"R": Color("#a52d45"),
		"D": Color("#812436"),
		"M": Color("#ed514f"),
		"L": Color("#ff9475"),
		"G": Color("#ffd58c"),
	},
	"B": {
		"O": Color("#f07832"),
		"D": Color("#9c3e26"),
		"M": Color("#e95c35"),
		"L": Color("#ffb05c"),
		"E": Color("#ffe082"),
	},
	"C": {
		"P": Color("#9b62cf"),
		"D": Color("#583b8c"),
		"M": Color("#8051b5"),
		"L": Color("#c18be8"),
		"G": Color("#f2c5ff"),
	},
}

const SPRITES := [
	{
		"name": "enemy_a",
		"width": 16,
		"height": 12,
		"half_width": 8,
		"half": [
			"....DD..",
			"...DRM..",
			"..DRMM..",
			".DRMMML.",
			"DRMMMMML",
			"RMMMMMML",
			"RMMMMMML",
			".RMMMMML",
			"..RMMMML",
			"...RGG..",
			"...RGG..",
			"....DD..",
		],
		"palette": "A",
	},
	{
		"name": "enemy_b",
		"width": 18,
		"height": 14,
		"half_width": 9,
		"half": [
			"....DD...",
			"..DDMM...",
			".DMMMMM..",
			"DMMLMMM..",
			"RMMMMMM..",
			"RMMMMMM..",
			"RMMEMMM..",
			"RMMMMMM..",
			"RMMMMMM..",
			".RMMMMM..",
			"..RMMML..",
			"...RML...",
			"...RGG...",
			"....DD...",
		],
		"palette": "B",
	},
	{
		"name": "enemy_c",
		"width": 28,
		"height": 16,
		"half_width": 14,
		"half": [
			"......DD......",
			"....DDMM......",
			"..DDMMMM......",
			".DMMMMMM......",
			"DMMLMMMM......",
			"RMMMMMMM......",
			"RMMMMMMM......",
			"RMMMMMMM......",
			"RMMMMMMM......",
			"RMMMMMMM......",
			".RMMMMMM......",
			"..RMMMMM......",
			"...RMMMM......",
			"..RRGGMM......",
			"....RGG........",
			"......DD......",
		],
		"palette": "C",
	},
]

func _initialize() -> void:
	_make()
	quit()


func _make() -> void:
	for sprite_data in SPRITES:
		var half: Array = sprite_data["half"]
		var half_width: int = sprite_data["half_width"]
		var height: int = sprite_data["height"]
		var width: int = sprite_data["width"]

		assert(half.size() == height, "%s: 행 수가 맞지 않습니다" % sprite_data["name"])
		assert(half_width * 2 == width, "%s: 전체 폭이 맞지 않습니다" % sprite_data["name"])

		var image := Image.create(width, height, false, Image.FORMAT_RGBA8)
		image.fill(Color(0, 0, 0, 0))
		var palette: Dictionary = PALETTES[sprite_data["palette"]]

		for y in range(height):
			var row: String = half[y]
			assert(row.length() == half_width, "%s %d행: HALF 폭이 맞지 않습니다" % [sprite_data["name"], y])
			for x in range(half_width):
				var symbol: String = row.substr(x, 1)
				if symbol == ".":
					continue
				assert(palette.has(symbol), "%s %d행: 알 수 없는 색 문자 %s" % [sprite_data["name"], y, symbol])
				image.set_pixel(x, y, palette[symbol])
				image.set_pixel(width - 1 - x, y, palette[symbol])

		var path := "res://art/sprites/%s.png" % sprite_data["name"]
		var error := image.save_png(path)
		assert(error == OK, "%s 저장 실패: %s" % [path, error])


func _init() -> void:
	pass
