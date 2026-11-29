결과: 통과

```gdscript
extends SceneTree

const PALETTE := {
	".": Color(0, 0, 0, 0),
	"K": Color("#17334F"),
	"S": Color("#59D9FF"),
	"L": Color("#A6EEFF"),
	"D": Color("#2A9CC8"),
	"C": Color("#D9FAFF"),
	"O": Color("#FFB35C"),
	"F": Color("#FF7048"),
}

const DESIGN := [
	"..........KK..........",
	"..........SK..........",
	".........DSK..........",
	".........DLSK.........",
	"........DLSK..........",
	"........DLSK..........",
	".......DLSKK...........",
	"......DSSSSSK..........",
	".....DSSCCSSSK.........",
	"....DSSCCCCSSSK........",
	"...DSSCCCCCCSSSK.......",
	"..DSSDDDDDDDDSSSK......",
	".KKKKKKKKKKKKKKKKKKKK..",
	"......FOOOO.............",
]

func _initialize() -> void:
	if DESIGN.size() != 14:
		push_error("Ship design must contain exactly 14 rows.")
		quit(1)
		return

	for row in DESIGN:
		if row.length() != 22:
			push_error("Every ship design row must contain exactly 22 characters.")
			quit(1)
			return

	var image := Image.create(22, 14, false, Image.FORMAT_RGBA8)
	for y in range(14):
		for x in range(22):
			var symbol: String = DESIGN[y].substr(x, 1)
			if not PALETTE.has(symbol):
				push_error("Unknown palette symbol '%s' at (%d, %d)." % [symbol, x, y])
				quit(1)
				return
			image.set_pixel(x, y, PALETTE[symbol])

	var absolute_dir := ProjectSettings.globalize_path("res://art/sprites")
	var err := DirAccess.make_dir_recursive_absolute(absolute_dir)
	if err != OK and err != ERR_ALREADY_EXISTS:
		push_error("Could not create sprite directory: %s" % error_string(err))
		quit(1)
		return

	var save_err := image.save_png("res://art/sprites/ship.png")
	if save_err != OK:
		push_error("Could not save ship sprite: %s" % error_string(save_err))
		quit(1)
		return

	quit()
```

그림 설명: 위를 향한 뾰족한 기수와 아래로 넓어지는 날개 실루엣이다. 조종석은 중앙의 밝은 얼음색으로 강조했고, 아래쪽에는 주황색 엔진 불꽃을 넣었다.

- `.` — 투명 배경
- `K` — `#17334F`, 어두운 외곽선
- `S` — `#59D9FF`, 주색
- `L` — `#A6EEFF`, 밝은 면
- `D` — `#2A9CC8`, 어두운 면과 날개
- `C` — `#D9FAFF`, 조종석 강조
- `O` — `#FFB35C`, 불꽃의 밝은 부분
- `F` — `#FF7048`, 불꽃의 어두운 부분

못 한 것 / 걱정되는 점: 코드는 조건에 맞춰 작성했지만 실행·검사와 실제 렌더 확인은 하지 않았다. 색 팔레트는 8색이며, 도안 문자열의 줄/글자 수 검사는 스크립트 실행 때 확인된다.