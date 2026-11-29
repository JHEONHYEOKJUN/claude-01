결과: 못 돌림

1. GDScript 파일 전체

```gdscript
extends SceneTree

const RED = {
	"o": Color("#862638"),
	"d": Color("#b63743"),
	"r": Color("#df4b49"),
	"l": Color("#ff6959"),
	"h": Color("#ff9a70"),
	"w": Color("#ffe0a3"),
}

const GREEN = {
	"o": Color("#43f676"),
	"b": Color("#a1ff9b"),
	"d": Color("#16483b"),
	"a": Color("#dfff99"),
}

const YELLOW = {
	"o": Color("#ffe24d"),
	"b": Color("#fff18a"),
	"d": Color("#59451e"),
	"a": Color("#fff8c2"),
}

var SPRITES = [
	{
		"name": "a_side",
		"path": "res://art/sprites/enemies/a_side.png",
		"size": Vector2i(16, 12),
		"palette": RED,
		"rows": [
			"................",
			".oo..........oo.",
			".odo..oooo..odo.",
			"odldoorddroodldo",
			"olhrdlhrrhldr hlo".replace(" ", ""),
			"orhrrhlwwlhrrhro",
			".orrllhllhllrro.",
			"..oodlrrrrldoo..",
			"....odlrrldo....",
			".....odh hdo.....".replace(" ", ""),
			"......oddo......",
			".......oo.......",
		],
	},
	{
		"name": "item_w",
		"path": "res://art/sprites/items/item_w.png",
		"size": Vector2i(12, 12),
		"palette": GREEN,
		"rows": [
			"............",
			"...oooooo...",
			"..obbbbbbo..",
			".obddddddbo.",
			".oddd aadddo.".replace(" ", ""),
			".oadaaaad ao.".replace(" ", ""),
			".oaadaadaao.",
			".odadaadado.",
			".obdaaaadbo.",
			"..obbbbbbo..",
			"...oooooo...",
			"............",
		],
	},
	{
		"name": "item_s",
		"path": "res://art/sprites/items/item_s.png",
		"size": Vector2i(12, 12),
		"palette": YELLOW,
		"rows": [
			"............",
			"...oooooo...",
			"..obbbbbbo..",
			".obddddddbo.",
			".oaaaaaaaao.",
			".oaddddddao.",
			".odaddddado.",
			".oddaddaddo.",
			".obddaaddbo.",
			"..obbbbbbo..",
			"...oooooo...",
			"............",
		],
	},
]

func _initialize() -> void:
	var failed := false
	for sprite in SPRITES:
		var reason := _validate_and_save(sprite)
		if reason.is_empty():
			print("SPRITE_OK %s %s" % [sprite["name"], sprite["path"]])
		else:
			print("SPRITE_FAIL %s %s" % [sprite["name"], reason])
			failed = true
	quit(1 if failed else 0)


func _validate_and_save(sprite: Dictionary) -> String:
	var size: Vector2i = sprite["size"]
	var rows: Array = sprite["rows"]
	var palette: Dictionary = sprite["palette"]

	if rows.size() != size.y:
		return "expected %d rows, got %d" % [size.y, rows.size()]

	var solid := {}
	var first := Vector2i.ZERO
	var image := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)

	for y in range(size.y):
		var row: String = rows[y]
		if row.length() != size.x:
			return "row %d expected width %d, got %d" % [y + 1, size.x, row.length()]

		for x in range(size.x):
			var pixel := row[x]
			if pixel != row[size.x - 1 - x]:
				return "row %d is asymmetric at column %d" % [y + 1, x + 1]
			if pixel == ".":
				continue
			if not palette.has(pixel):
				return "unknown palette symbol '%s' at row %d, column %d" % [pixel, y + 1, x + 1]

			var point := Vector2i(x, y)
			if solid.is_empty():
				first = point
			solid[point] = true
			image.set_pixel(x, y, palette[pixel])

	if solid.is_empty():
		return "no opaque pixels"

	var seen := {first: true}
	var pending: Array[Vector2i] = [first]
	var directions: Array[Vector2i] = [
		Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN,
	]
	while not pending.is_empty():
		var point: Vector2i = pending.pop_back()
		for direction in directions:
			var neighbor := point + direction
			if solid.has(neighbor) and not seen.has(neighbor):
				seen[neighbor] = true
				pending.append(neighbor)

	if seen.size() != solid.size():
		return "opaque pixels are not connected through shared edges"

	var path: String = sprite["path"]
	var directory := ProjectSettings.globalize_path(path.get_base_dir())
	var directory_error := DirAccess.make_dir_recursive_absolute(directory)
	if directory_error != OK:
		return "directory creation failed (%d)" % directory_error

	var save_error := image.save_png(path)
	if save_error != OK:
		return "PNG save failed (%d)" % save_error
	return ""
```

2. 줄 수와 각 줄의 글자 수

| 그림 | 줄 수 | 위에서부터 각 줄의 글자 수 (`.` 포함, 공백 제거 후) |
|---|---:|---|
| `a_side` | 12 | 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16 |
| `item_w` | 12 | 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12 |
| `item_s` | 12 | 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12 |

3. 못 한 것 / 걱정되는 점

- Godot 실행과 PNG 저장, 새 도안의 렌더 확인은 못 했다.
- 팔레트는 첨부 이미지에 맞춰 근사했다. 1회차 스크립트의 색상값과 일치하는지는 확인하지 못했다.