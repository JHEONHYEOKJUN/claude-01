결과: 못 돌림

```gdscript
extends SceneTree

const OUTPUT_DIR: String = "res://work/2026-11-29-boss-parts-items/out"

var palette: Dictionary = {
	"d": Color("#3A3446"),
	"m": Color("#5A5368"),
	"l": Color("#8C8499"),
	"r": Color("#7A1E2C"),
	"R": Color("#B8283A"),
	"b": Color("#E8424F"),
	"h": Color("#FF8A7A"),
	"a": Color("#FFB84A"),
	"f": Color("#FF7A2A"),
	"t": Color("#FFE08A"),
}

var sprites: Array[Dictionary] = [
	{
		"name": "a_straight",
		"size": Vector2i(16, 12),
		"rows": [
			".......tt.......",
			"......fttf......",
			".....mffffm.....",
			"r....mdlldm....r",
			"rR...drbb rd...Rr".replace(" ", ""),
			"rRb..rRhhRr..bRr",
			".rRbdRbRRbRdbRr.",
			"..rRmRbaabRmRr..",
			"....rRbRRbRr....",
			".....rRbbRr.....",
			"......rRRr......",
			".......rr.......",
		],
	},
	{
		"name": "a_sway",
		"size": Vector2i(16, 12),
		"rows": [
			".....t....t.....",
			"....ftf..ftf....",
			"...mfffmmfffm...",
			"..rRmdmddmdmRr..",
			".rRblmRhhRmlbRr.",
			"rRbdmrRbbRrmd bRr".replace(" ", ""),
			"rRmd.rRaaRr.dmRr",
			"rbd..rRbbRr..dbr",
			"rRr...rRRr...rRr",
			".r....rbb r....r.".replace(" ", ""),
			".......RR.......",
			".......rr.......",
		],
	},
	{
		"name": "a_side",
		"size": Vector2i(16, 12),
		"rows": [
			".......tt.......",
			"......ffff......",
			".....mddddm.....",
			".....rRllRr.....",
			"....rRbhhbRr....",
			"...rRbRaaRbRr...",
			"..rRblRbbRlbRr..",
			".rRbmdrRRrdmbRr.",
			"rRbmd..bb..dmbRr",
			"rRm....rr....mRr",
			"rR............Rr",
			"r..............r",
		],
	},
	{
		"name": "a_path",
		"size": Vector2i(16, 12),
		"rows": [
			"r..............r",
			"rR............Rr",
			".rR....tt....Rr.",
			"..rRm.ffff.mRr..",
			"...rRmdlldmRr...",
			"....rRbRRbRr....",
			".....mrhhrm.....",
			"......raar......",
			"......rbb r......".replace(" ", ""),
			"......rRRr......",
			".......RR.......",
			".......rr.......",
		],
	},
	{
		"name": "b_aimed",
		"size": Vector2i(18, 14),
		"rows": [
			"......ft..tf......",
			".....mffmmffm.....",
			"...mmmddddddmmm...",
			"..mllmRbbbbR mllm..".replace(" ", ""),
			".rRmdrRlhhlRrdmRr.",
			"rRbmdmrbRRbrmdmbRr",
			"rRlldrRbhhbRrdllRr",
			"rR mddrRbbbbRrddmRr".replace(" ", ""),
			"rRmd..rRbbRr..dmRr",
			"rRmd...rRRr...dmRr",
			".mld...rbb r...dlm.".replace(" ", ""),
			".mmd....rr....dmm.",
			".mdm..........mdm.",
			"..m............m..",
		],
	},
	{
		"name": "b_dive",
		"size": Vector2i(18, 14),
		"rows": [
			"........tt........",
			".......fttf.......",
			"r.....fttttf.....r",
			"rR....ffttff....Rr",
			".rR...mffffm...Rr.",
			"..rR..mdll dm..Rr..".replace(" ", ""),
			"...rRmrRhhRrmRr...",
			"....rRbRaaRbRr....",
			".....rRbRRbRr.....",
			"......rRbbRr......",
			".......rbb r.......".replace(" ", ""),
			".......rRRr.......",
			"........RR........",
			"........rr........",
		],
	},
	{
		"name": "c_turret",
		"size": Vector2i(28, 16),
		"rows": [
			"...tt..................tt...",
			"..fttf................fttf..",
			".mffffm..mmmmmmmmmm..mffffm.",
			".mddddmmmllllllllllmmmddddm.",
			"mlddmlmrrRRrrrrRRrrmlmddl m".replace(" ", ""),
			"mlddmlmrRbbRrrRbbRrmlmddlm",
			"mlddmrRmlmdRhhRdmlmRr mddlm".replace(" ", ""),
			"mlddmrRmdmdRbbRdmdmRrmddlm",
			".mddmrRmdrRbbbbRrdmRrmddm.",
			"..mmmrRmdrrRbbRrrdmRrmmm..",
			".....mldm..rbb r..mdlm.....".replace(" ", ""),
			".....mmdm..rRRr..mdmm.....",
			".....mdmm..mldm..mmdm.....",
			"......mm...mmdm...mm......",
			"...........mddm...........",
			"............mm............",
		],
	},
]


func _initialize() -> void:
	var output: String = ProjectSettings.globalize_path(OUTPUT_DIR)
	var directory_error: int = DirAccess.make_dir_recursive_absolute(output)

	for sprite in sprites:
		var sprite_name: String = sprite["name"]
		var expected_size: Vector2i = sprite["size"]
		var rows: Array = sprite["rows"]
		var reason: String = validate_rows(rows, expected_size)
		if reason.is_empty() and directory_error != OK:
			reason = "output directory error %d" % directory_error
		if reason.is_empty():
			reason = save_sprite(sprite_name, rows, expected_size)

		if reason.is_empty():
			print("SPRITE_OK ", sprite_name)
		else:
			print("SPRITE_FAIL ", sprite_name, " ", reason)

	quit()


func validate_rows(rows: Array, expected_size: Vector2i) -> String:
	if rows.size() != expected_size.y:
		return "height %d, expected %d" % [rows.size(), expected_size.y]

	var filled: Dictionary = {}
	var first_pixel: Vector2i = Vector2i.ZERO
	for y in range(expected_size.y):
		var row: String = rows[y]
		if row.length() != expected_size.x:
			return "row %d width %d, expected %d" % [y + 1, row.length(), expected_size.x]
		for x in range(expected_size.x):
			var symbol: String = row.substr(x, 1)
			if symbol != row.substr(expected_size.x - 1 - x, 1):
				return "asymmetry at row %d, column %d" % [y + 1, x + 1]
			if symbol == ".":
				continue
			if not palette.has(symbol):
				return "unknown symbol at row %d, column %d" % [y + 1, x + 1]
			var pixel: Vector2i = Vector2i(x, y)
			if filled.is_empty():
				first_pixel = pixel
			filled[pixel] = true

	if filled.is_empty():
		return "empty sprite"

	var pending: Array[Vector2i] = [first_pixel]
	var visited: Dictionary = {first_pixel: true}
	while not pending.is_empty():
		var pixel: Vector2i = pending.pop_back()
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				var neighbor: Vector2i = pixel + Vector2i(dx, dy)
				if filled.has(neighbor) and not visited.has(neighbor):
					visited[neighbor] = true
					pending.append(neighbor)

	if visited.size() != filled.size():
		return "disconnected pixels"
	return ""


func save_sprite(sprite_name: String, rows: Array, size: Vector2i) -> String:
	var image: Image = Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	for y in range(size.y):
		var row: String = rows[y]
		for x in range(size.x):
			var symbol: String = row.substr(x, 1)
			if symbol != ".":
				image.set_pixel(x, y, palette[symbol])

	var path: String = "%s/%s.png" % [OUTPUT_DIR, sprite_name]
	var save_error: int = image.save_png(ProjectSettings.globalize_path(path))
	if save_error != OK:
		return "PNG save error %d" % save_error
	return ""
```

| 그림 | 줄 수 | 각 줄 글자 수 |
|---|---:|---|
| `a_straight` | 12 | 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16 |
| `a_sway` | 12 | 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16 |
| `a_side` | 12 | 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16 |
| `a_path` | 12 | 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16 |
| `b_aimed` | 14 | 18, 18, 18, 18, 18, 18, 18, 18, 18, 18, 18, 18, 18, 18 |
| `b_dive` | 14 | 18, 18, 18, 18, 18, 18, 18, 18, 18, 18, 18, 18, 18, 18 |
| `c_turret` | 16 | 28, 28, 28, 28, 26, 26, 26, 26, 26, 26, 26, 26, 26, 26, 26, 26 |

**확인하지 못한 것**  
Godot 실행, PNG 저장, 게임 화면에서의 실루엣과 명암은 확인하지 않았다. `c_turret`은 5~16행의 폭이 26자여서 현재 코드에서 크기 검사에 걸린다.