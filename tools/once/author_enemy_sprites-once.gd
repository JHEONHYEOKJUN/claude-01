extends SceneTree
## 일회 제작 스크립트(이력). 다시 돌리지 않는다. AGENTS.md 0-2 참고.
## 적 A·B·C 픽셀아트 → res://art/sprites/enemy_a/b/c.png (적 총알은 Codex 1회차 그림을 따로 씀)
## 출처: Codex 1·2회차 실패 후 사용자 결정("네가 직접 그려")에 따라 Claude가 그림. 팔레트는 Codex 1회차 것.
## 도안은 왼쪽 절반이고, 오른쪽은 뒤집어 붙인다. 모두 아래(플레이어 쪽)를 향한다.

const A_PALETTE := {
	".": Color(0, 0, 0, 0),
	"R": Color("#8F2638"),  # 외곽선
	"D": Color("#C43B45"),  # 어두운 빨강
	"M": Color("#F05A50"),  # 주색
	"L": Color("#FF9A72"),  # 밝은 면(가운데 줄)
	"G": Color("#FFE0A8"),  # 포신 발광
}
# 16x12: 뒤쪽(위)에 넓은 날개, 앞쪽(아래)으로 좁아지는 기수, 가운데 포신 1개
const A_HALF := [
	"....RRRR",
	"...RDDMM",
	"RRRDMMML",
	"RDDMMMLL",
	"RDMMMMLL",
	".RDDMMML",
	"..RRDMMM",
	"....RDMM",
	".....RDM",
	"......RM",
	"......RG",
	".......R",
]

const B_PALETTE := {
	".": Color(0, 0, 0, 0),
	"O": Color("#8C3E20"),  # 외곽선
	"D": Color("#C85A27"),  # 어두운 주황
	"M": Color("#F28A32"),  # 주색
	"L": Color("#FFC15A"),  # 밝은 면
	"E": Color("#FFF0A8"),  # 조준 센서 눈
}
# 18x14: 둥근 몸체, 가운데에 테두리 두른 센서 눈, 아래에 짧은 포신
const B_HALF := [
	".....OOOO",
	"...OODDDD",
	"..ODDMMMM",
	".ODMMMMLL",
	".ODMMMLLL",
	"ODMMMLLOO",
	"ODMMMLOEE",
	"ODMMMLOEE",
	"ODMMMMLOO",
	".ODMMMMMM",
	".ODDMMMMM",
	"..OODDDMM",
	"....OOOOD",
	"........O",
]

const C_PALETTE := {
	".": Color(0, 0, 0, 0),
	"P": Color("#563B78"),  # 외곽선
	"D": Color("#76509D"),  # 어두운 보라
	"M": Color("#A875CE"),  # 주색
	"L": Color("#D7A4F2"),  # 밝은 면
	"G": Color("#FFE59A"),  # 동력 코어·포신 발광
}
# 28x16: 넓은 포대, 가운데 빛나는 코어, 아래 포신 3개(가운데 1 + 양옆 대칭 1쌍)
const C_HALF := [
	".....PPPPPPPPP",
	"...PPDDDDDDDDD",
	"..PDDMMMMMMMMM",
	".PDMMMMLLLLLLL",
	"PDMMMLLMMMMMMM",
	"PDMMLLMMMDDDDD",
	"PDMMLMMMDPPPPP",
	"PDMMMMMMDPGGGG",
	"PDMMMMMMDPGGGG",
	"PDMMMMMMMDPPPP",
	"PDDMMMMMMMDDDD",
	".PDDDDDDDDDDDD",
	"..PPDDPPPPPPDD",
	"....PDP.....PD",
	"....PGP.....PG",
	"....PPP.....PP",
]


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://art/sprites"))
	var ok := true
	ok = _make("enemy_a", A_HALF, A_PALETTE, 16, 12) and ok
	ok = _make("enemy_b", B_HALF, B_PALETTE, 18, 14) and ok
	ok = _make("enemy_c", C_HALF, C_PALETTE, 28, 16) and ok
	if ok:
		print("ENEMY_SPRITES_OK")
		quit()
	else:
		quit(1)


func _make(name: String, half: Array, palette: Dictionary, w: int, h: int) -> bool:
	if half.size() != h:
		push_error("%s: rows %d != %d" % [name, half.size(), h])
		return false
	var image := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in h:
		var row: String = half[y] + half[y].reverse()
		if row.length() != w:
			push_error("%s row %d: width %d != %d" % [name, y, row.length(), w])
			return false
		for x in w:
			var ch := row.substr(x, 1)
			if not palette.has(ch):
				push_error("%s row %d: unknown '%s'" % [name, y, ch])
				return false
			image.set_pixel(x, y, palette[ch])
	var err := image.save_png(ProjectSettings.globalize_path("res://art/sprites/%s.png" % name))
	if err != OK:
		push_error("%s: save failed %d" % [name, err])
		return false
	return true
