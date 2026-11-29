결과: 못 돌림

```gdscript
extends SceneTree

const SIZES := {
	"a_straight": Vector2i(16, 12),
	"a_sway": Vector2i(16, 12),
	"a_side": Vector2i(16, 12),
	"a_path": Vector2i(16, 12),
	"b_aimed": Vector2i(18, 14),
	"b_dive": Vector2i(18, 14),
	"c_turret": Vector2i(28, 16),
	"item_w": Vector2i(12, 12),
	"item_h": Vector2i(12, 12),
	"item_s": Vector2i(12, 12),
}

const RED := {
	".": Color(0, 0, 0, 0),
	"o": Color("#8F2638"),
	"d": Color("#C43B45"),
	"m": Color("#F05A50"),
	"h": Color("#FF9A72"),
	"g": Color("#FFE0A8"),
}

const ORANGE := {
	".": Color(0, 0, 0, 0),
	"o": Color("#8C3E20"),
	"d": Color("#C85A27"),
	"m": Color("#F28A32"),
	"h": Color("#FFC15A"),
	"g": Color("#FFF0A8"),
}

const PURPLE := {
	".": Color(0, 0, 0, 0),
	"o": Color("#563B78"),
	"d": Color("#76509D"),
	"m": Color("#A875CE"),
	"h": Color("#D7A4F2"),
	"g": Color("#FFE59A"),
}

const SPRITES := {
	"a_straight": {
		"path": "res://art/sprites/enemies/a_straight.png",
		"palette": RED,
		"rows": [
			"................",
			"......oooo......",
			".....odmmdo.....",
			"....odmhhmdo....",
			"...odmhhhhmdo...",
			".oodmmhmmhmmdoo.",
			"oddmmhmmmmhmmddo",
			"oommmdmmmmdmmmoo",
			"..oooddmmddooo..",
			".....odmmdo.....",
			"......oddo......",
			"......oooo......",
		],
	},
	"a_sway": {
		"path": "res://art/sprites/enemies/a_sway.png",
		"palette": RED,
		"rows": [
			"o..............o",
			"oo............oo",
			"odo...oooo...odo",
			"ohdo.oddddo.odho",
			".ohdoommmmd oho.".replace("md o", "mood"),
			".omhddmhhmddhmo.",
			"..omhhmmmmhhmo..",
			"...oddmhhmddo...",
			"....oomddmoo....",
			"......oddo......",
			"......oooo......",
			"................",
		],
	},
	"a_side": {
		"path": "res://art/sprites/enemies/a_side.png",
		"palette": RED,
		"rows": [
			"................",
			".oo..........oo.",
			".odoo......oodo.",
			"omhddooooooddhmo",
			"omgmmmddddmmmgmo",
			"omhmhhmmmmhhmhmo",
			"oddmmhmhhmhmmddo",
			".oooodmmmdoooo.",
			".....odmmdo.....",
			"......oooo......",
			"................",
			"................",
		],
	},
	"a_path": {
		"path": "res://art/sprites/enemies/a_path.png",
		"palette": RED,
		"rows": [
			"................",
			".....oooooo.....",
			"...ooddddddoo...",
			"..odmmhhhhmmdo..",
			".odmhhmmmmhhmdo.",
			".odmhmdggdmhmdo.",
			".odmmmdggdmmmdo.",
			"..oddmhmmhmddo..",
			"...oomdmmdmoo...",
			".....odoodo.....",
			"......oooo......",
			"................",
		],
	},
	"b_aimed": {
		"path": "res://art/sprites/enemies/b_aimed.png",
		"palette": ORANGE,
		"rows": [
			"..................",
			"......oooooo......",
			"....ooddddddoo....",
			"...odmmhhhhmmdo...",
			"..odmhmmmmmmhmdo..",
			".odmhdoggggodhmdo.",
			".odmmoggggggommdo.",
			".odmmodggggdommdo.",
			"..odmhdmmmmdhmdo..",
			"...oddmhhhhmddo...",
			"....ooddmmddoo....",
			"......odmmdo......",
			".......oooo.......",
			"..................",
		],
	},
	"b_dive": {
		"path": "res://art/sprites/enemies/b_dive.png",
		"palette": ORANGE,
		"rows": [
			"..................",
			"oo.....oooo.....oo",
			"odo...oddddo...odo",
			"omdo.od hmmhdo.odmo".replace(" ", ""),
			".ohdoodhmmhdoodho.",
			"..ohddmhmmhmddho..",
			"...omdhmmmmhdmo...",
			"....omdhmmhdmo....",
			".....odhmmhdo.....",
			"......odmmdo......",
			"......odggdo......",
			".......oddo.......",
			"........oo........",
			"..................",
		],
	},
	"c_turret": {
		"path": "res://art/sprites/enemies/c_turret.png",
		"palette": PURPLE,
		"rows": [
			"............................",
			".....oooooooooooooooooo.....",
			"...ooddddddddddddddddddoo...",
			"..oodmmhhhhhmmmmhhhhhmmdoo..",
			".odmmhhhmmmmddddmmmmhh hmmdo.".replace(" ", ""),
			"odmmhmmmddoggggggoddmmmhmmdo",
			"odmmhmmmddoggggggoddmmmhmmdo",
			"odmmmdddd doddddddodddddmmmdo".replace(" ", ""),
			"odmddmmmmmddddddddmmmmmddmdo",
			".odmmhmmhhmmddddmmhhmmhmmdo.",
			".oddmo...odddmmdddo...omddo.",
			".odhmo...odhhmmhhdo...omhdo.",
			"..ooo....odddmmdddo....ooo..",
			".........odggmmggdo.........",
			"..........oooooooo..........",
			"............................",
		],
	},
	"item_w": {
		"path": "res://art/sprites/items/item_w.png",
		"palette": {
			".": Color(0, 0, 0, 0),
			"e": Color("#5CFF80"),
			"h": Color("#A5FFB7"),
			"d": Color("#174C36"),
			"g": Color("#E1FF92"),
		},
		"rows": [
			"............",
			"...eeeeee...",
			"..ehhhhhhe..",
			".ehddggddhe.",
			".edgdggdgde.",
			".edggddggde.",
			".eddgddgdde.",
			".edddggddde.",
			".ehddddddhe.",
			"..ehhhhhhe..",
			"...eeeeee...",
			"............",
		],
	},
	"item_h": {
		"path": "res://art/sprites/items/item_h.png",
		"palette": {
			".": Color(0, 0, 0, 0),
			"e": Color("#FF5A66"),
			"h": Color("#FFB3B9"),
			"d": Color("#67233B"),
			"g": Color("#FFE6E9"),
		},
		"rows": [
			"............",
			"...eeeeee...",
			"..ehhhhhhe..",
			".ehggddgghe.",
			".edggggggde.",
			".edggggggde.",
			".eddggggdde.",
			".edddggddde.",
			".ehddddddhe.",
			"..ehhhhhhe..",
			"...eeeeee...",
			"............",
		],
	},
	"item_s": {
		"path": "res://art/sprites/items/item_s.png",
		"palette": {
			".": Color(0, 0, 0, 0),
			"e": Color("#FFE24D"),
			"h": Color("#FFF2A0"),
			"d": Color("#614A21"),
			"g": Color("#FFF8CC"),
		},
		"rows": [
			"............",
			"...eeeeee...",
			"..ehhhhhhe..",
			".ehgggggghe.",
			".edgddddgde.",
			".edgddddgde.",
			".eddgddgdde.",
			".edddggddde.",
			".ehddddddhe.",
			"..ehhhhhhe..",
			"...eeeeee...",
			"............",
		],
	},
}

func _initialize() -> void:
	for key in SPRITES:
		var sprite_name: String = key
		var problem := _save_sprite(sprite_name)
		if problem.is_empty():
			print("SPRITE_OK ", sprite_name)
		else:
			print("SPRITE_FAIL ", sprite_name, " ", problem)
	quit()


func _save_sprite(sprite_name: String) -> String:
	var sprite: Dictionary = SPRITES[sprite_name]
	var size: Vector2i = SIZES[sprite_name]
	var rows: Array = sprite["rows"]
	var palette: Dictionary = sprite["palette"]

	if rows.size() != size.y:
		return "expected %d rows, got %d" % [size.y, rows.size()]

	for y in range(size.y):
		var row: String = rows[y]
		if row.length() != size.x:
			return "row %d expected width %d, got %d" % [y + 1, size.x, row.length()]
		for x in range(size.x):
			var pixel := row.substr(x, 1)
			if not palette.has(pixel):
				return "row %d column %d unknown pixel '%s'" % [y + 1, x + 1, pixel]
			if pixel != row.substr(size.x - 1 - x, 1):
				return "row %d is not horizontally symmetric" % [y + 1]

	var image := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	for y in range(size.y):
		var row: String = rows[y]
		for x in range(size.x):
			var color: Color = palette[row.substr(x, 1)]
			image.set_pixel(x, y, color)

	var path: String = sprite["path"]
	var directory := ProjectSettings.globalize_path(path.get_base_dir())
	var directory_error := DirAccess.make_dir_recursive_absolute(directory)
	if directory_error != OK:
		return "directory creation failed: %s" % error_string(directory_error)

	var save_error := image.save_png(path)
	if save_error != OK:
		return "PNG save failed: %s" % error_string(save_error)

	return ""
```

| 그림 | 줄 수 | 위에서부터 각 줄의 글자 수 |
|---|---:|---|
| `a_straight` | 12 | 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16 |
| `a_sway` | 12 | 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16 |
| `a_side` | 12 | 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16 |
| `a_path` | 12 | 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16 |
| `b_aimed` | 14 | 18, 18, 18, 18, 18, 18, 18, 18, 18, 18, 18, 18, 18, 18 |
| `b_dive` | 14 | 18, 18, 18, 18, 18, 18, 18, 18, 18, 18, 18, 18, 18, 18 |
| `c_turret` | 16 | 28, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28 |
| `item_w` | 12 | 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12 |
| `item_h` | 12 | 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12 |
| `item_s` | 12 | 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12 |

좌우 대칭은 `a_straight`, `a_sway`, `a_side`, `a_path`의 매 줄에서 1번째와 16번째부터 가운데까지, `b_aimed`와 `b_dive`는 1번째와 18번째부터, `c_turret`은 1번째와 28번째부터, `item_w`, `item_h`, `item_s`는 1번째와 12번째부터 비교하도록 했다. 원래 줄과 뒤집은 줄의 같은 위치를 한 글자씩 대조하는 방식이다.

Godot 실행, PNG 저장, 연결성 자동 검사, 실제 게임 화면에서의 가독성은 확인하지 못했다.