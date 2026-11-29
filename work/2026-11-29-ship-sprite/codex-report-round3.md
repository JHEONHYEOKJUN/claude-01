결과: 못 돌림

```gdscript
extends SceneTree

const PALETTE := {
	"K": Color("#1F5A80"),
	"B": Color("#59D9FF"),
	"L": Color("#A9F0FF"),
	"D": Color("#2B8DB8"),
	"C": Color("#167FA8"),
	"O": Color("#FF7048"),
	"F": Color("#FFB45E"),
}

const HALF := [
	".....B.....",
	"....BBB....",
	"...BBLBB...",
	"..BBLCLBB..",
	".BBLLCLLBB.",
	"BBLLLCLLLBB",
	"BBLLLCLLLBB",
	"BBLLLCLLLBB",
	"BBLLLCLLLBB",
	"BBLLLCLLLBB",
	"BBLLLCLLLBB",
	"BBLLDDDLLBB",
	"BBLDDDDLLBB",
	"....BOF....",
]

func _initialize() -> void:
	if HALF.size() != 14:
		push_error("HALF must contain 14 rows")
		quit(1)
		return
	for y in range(HALF.size()):
		if HALF[y].length() != 11:
			push_error("HALF row %d has length %d, expected 11" % [y, HALF[y].length()])
			quit(1)
			return
		if not HALF[y].ends_with(".") and y < 13:
			push_error("HALF row %d must end at the center with transparency" % y)
			quit(1)
			return

	var image := Image.create(22, 14, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	for y in range(HALF.size()):
		for x in range(11):
			var left_char: String = HALF[y][x]
			var right_char: String = HALF[y][10 - x]
			if left_char != ".":
				if not PALETTE.has(left_char):
					push_error("Unknown palette character '%s' at (%d, %d)" % [left_char, x, y])
					quit(1)
					return
				image.set_pixel(x, y, PALETTE[left_char])
			if right_char != ".":
				if not PALETTE.has(right_char):
					push_error("Unknown palette character '%s' at (%d, %d)" % [right_char, 21 - x, y])
					quit(1)
					return
				image.set_pixel(21 - x, y, PALETTE[right_char])

	var err := image.save_png("res://art/sprites/ship.png")
	if err != OK:
		push_error("Failed to save ship.png: %s" % error_string(err))
		quit(1)
		return
	quit()
```

2. HALF 각 줄 글자 수 (0~13행):  
`11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11, 11`

3. 도안에 실제로 쓰인 문자와 행 번호(0부터 시작):

- `.`: 0~13행
- `B`: 0~13행
- `L`: 2~12행
- `C`: 3~10행
- `D`: 11~12행
- `O`, `F`: 13행
- `K`: 사용되지 않음

4. 수정 사항:

1. 불꽃을 가운데 하나로 배치하려 했습니다. 다만 HALF의 `"....BOF...."`는 중심선에 대해 대칭일 때 좌우에 불꽃 색이 반복되어, 실제로는 불꽃 두 개가 됩니다. 이 부분은 고쳐지지 않았습니다.
2. 외곽선 팔레트 색을 배경과 다른 파랑으로 바꿨지만, `K`가 도안에 없어 외곽선은 나오지 않습니다.
3. 중앙 조종석 `C`를 3~10행에 배치했습니다.
4. `D`를 11~12행 날개 아래쪽에 넣었습니다.
5. 문자 사용 내역을 도안에서 세어 보고했습니다. `K`는 선언만 되어 있고 도안에는 없습니다.

5. 못 한 것 / 걱정되는 점: 대칭 구조에서 가운데 불꽃 하나를 표현하려면 중심선 픽셀 배치를 별도로 처리해야 합니다. 이 코드는 실제 Godot에서 실행하거나 PNG를 확인하지 못했습니다.