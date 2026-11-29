extends SceneTree

const A_PALETTE := {
	".": Color("#00000000"),
	"R": Color("#8F2638"), # 외곽선
	"D": Color("#C43B45"), # 어두운 빨강
	"M": Color("#F05A50"), # 주색
	"L": Color("#FF9A72"), # 밝은 면
	"G": Color("#FFE0A8"), # 포신 발광부
}
const A_HALF := [
	"....RR..",
	"...RDDR.",
	"..RDMMLR",
	".RDMMLLR",
	"RDMMLLLR",
	"RMLLLLMR",
	"RLLLLLLR",
	"RMMMMMMR",
	".RMMMMR.",
	"..RMMR..",
	"...RGR..",
	"...RR...",
]

const B_PALETTE := {
	".": Color("#00000000"),
	"O": Color("#8C3E20"), # 외곽선
	"D": Color("#C85A27"), # 어두운 주황
	"M": Color("#F28A32"), # 주색
	"L": Color("#FFC15A"), # 밝은 면
	"E": Color("#FFF0A8"), # 센서 눈
}
const B_HALF := [
	"....OO...",
	"..OODDOO..",
	".ODDMMDOO.",
	"ODMMMMMDO",
	"ODMMMMMDO",
	"ODMLLMMDO",
	"ODMLEMMDO",
	"ODMLLMMDO",
	"ODMMMMMDO",
	".ODMMMMDO.",
	"..ODMMDO..",
	"...ODDO...",
	"...OMMO...",
	"...OO.OO..",
]

const C_PALETTE := {
	".": Color("#00000000"),
	"P": Color("#563B78"), # 외곽선
	"D": Color("#76509D"), # 어두운 보라
	"M": Color("#A875CE"), # 주색
	"L": Color("#D7A4F2"), # 밝은 면
	"G": Color("#FFE59A"), # 포신 발광부
}
const C_HALF := [
	".......PPPPPPP",
	"......PPDDDDDP",
	".....PDMMMMMDP",
	"....PDMMMMMMMDP",
	"...PDMMMMMMMMDP",
	"..PDMMMMMMMMMMDP",
	".PDMMMMMMMMMMMDP",
	"PDMMMMMMMMMMMMDP",
	"PDMLMMMMMMMMMMDP",
	"PDMLMMMMMMMMMMDP",
	"PDMMGMMMMMMMMMDP",
	"PDMMGMMMMMMMMMDP",
	"PDMMMMMMMMMMMMDP",
	"PDMMMMMMMMMMMMDP",
	"PDMMMMMMMMMMMMDP",
	"PPPPPPPPPPPPPPP",
]

const BULLET_PALETTE := {
	".": Color("#00000000"),
	"O": Color("#A94C21"), # 외곽선
	"D": Color("#E77A22"), # 바깥 빛
	"L": Color("#FFC94D"), # 밝은 중심
	"C": Color("#FFF4B0"), # 핵
}
const BULLET_HALF := [
	"..O",
	".OD",
	"ODL",
	"ODC",
	".DL",
	"..O",
]

func _initialize() -> void:
	var ok := true
	ok = _make(A_HALF, A_PALETTE, 16, 12, "res://art/sprites/enemy_a.png") and ok
	ok = _make(B_HALF, B_PALETTE, 18, 14, "res://art/sprites/enemy_b.png") and ok
	ok = _make(C_HALF, C_PALETTE, 28, 16, "res://art/sprites/enemy_c.png") and ok
	ok = _make(BULLET_HALF, BULLET_PALETTE, 6, 6, "res://art/sprites/enemy_bullet.png") and ok
	if ok:
		print("ENEMY_SPRITES_OK")
		quit()
	else:
		quit(1)

func _make(half: Array, palette: Dictionary, w: int, h: int, path: String) -> bool:
	if half.size() != h:
		push_error("%s: expected %d rows, got %d" % [path, h, half.size()])
		return false
	for y in range(h):
		if half[y].length() * 2 != w:
			push_error("%s row %d: expected half-width %d, got %d" % [path, y, w / 2, half[y].length()])
			return false
		for character in half[y]:
			if not palette.has(character):
				push_error("%s row %d: missing palette character %s" % [path, y, character])
				return false

	var image := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in range(h):
		var row: String = half[y]
		var full_row := row + row.reverse()
		for x in range(w):
			image.set_pixel(x, y, palette[full_row[x]])

	var directory := ProjectSettings.globalize_path("res://art/sprites")
	var dir_error := DirAccess.make_dir_recursive_absolute(directory)
	if dir_error != OK:
		push_error("Could not create sprite directory: %s" % directory)
		return false
	var save_error := image.save_png(ProjectSettings.globalize_path(path))
	if save_error != OK:
		push_error("Could not save sprite: %s (error %d)" % [path, save_error])
		return false
	return true

func _ready() -> void:
	pass
