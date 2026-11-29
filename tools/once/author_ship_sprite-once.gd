extends SceneTree
## 일회 제작 스크립트(이력). 다시 돌리지 않는다. AGENTS.md 0-2 참고.
## 우주선 픽셀아트 22x14 → res://art/sprites/ship.png
## 출처: Codex 2회차 도안(work/2026-11-29-ship-sprite/round2-*)을 사용자 결정에 따라 Claude가 수정.
##   불꽃 가운데 1개, 외곽선 색 변경, 조종석(C)·어두운 면(D) 추가.
## 도안은 왼쪽 절반(14줄 x 11글자)이고, 오른쪽은 뒤집어 붙인다(좌우 대칭 보장).

const PALETTE := {
	".": Color(0.0, 0.0, 0.0, 0.0),
	"K": Color("#1F5A80"),  # 외곽선 (배경 #121421과 구별되게)
	"S": Color("#59D9FF"),  # 주색
	"L": Color("#A8EEFF"),  # 밝은 면
	"D": Color("#258AB8"),  # 어두운 면, 조종석 테두리, 엔진
	"C": Color("#D9FAFF"),  # 조종석
	"O": Color("#FFB45E"),  # 불꽃 안쪽(밝음)
	"F": Color("#FF7048"),  # 불꽃 바깥(어두움)
}

const HALF := [
	"..........K",
	".........KS",
	"........KSS",
	".......KSSL",
	"......KSSDC",
	".....KSSLDC",
	"....KSSLLSD",
	"...KSSLLSSS",
	"..KSSLLSSSS",
	".KSSLLSSSSS",
	"KSSLLSSSSSS",
	"KDSLLSSSSSS",
	"KKKKKKKDSSD",
	".........FO",
]


func _initialize() -> void:
	if HALF.size() != 14:
		push_error("HALF must contain 14 rows.")
		quit(1)
		return

	var image := Image.create(22, 14, false, Image.FORMAT_RGBA8)
	for y in range(14):
		var row: String = HALF[y] + HALF[y].reverse()
		if row.length() != 22:
			push_error("Row %d must contain 22 characters, got %d." % [y, row.length()])
			quit(1)
			return
		for x in range(22):
			var symbol := row.substr(x, 1)
			if not PALETTE.has(symbol):
				push_error("Unknown palette symbol '%s' at (%d, %d)." % [symbol, x, y])
				quit(1)
				return
			image.set_pixel(x, y, PALETTE[symbol])

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://art/sprites"))
	var err := image.save_png(ProjectSettings.globalize_path("res://art/sprites/ship.png"))
	if err != OK:
		push_error("Could not save ship sprite. Error: %d" % err)
		quit(1)
		return
	print("SHIP_OK 22x14")
	quit()
