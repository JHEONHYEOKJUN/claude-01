결과: 못 돌림

```gdscript
extends SceneTree

const OUT_DIR := "res://work/2026-11-29-boss-parts-items/out"

const DARK := Color("#2A2430")
const STEEL := Color("#3A3446")
const MID := Color("#5A5368")
const EDGE := Color("#8C8499")
const WHITE := Color("#FFF9E9")
const RIM_2 := Color("#69311F")
const RIM_3 := Color("#49325F")


func _initialize() -> void:
	var directory_error := DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(OUT_DIR)
	)
	var orange: Array[Color] = [
		RIM_2, Color("#8C3E20"), Color("#C85A27"), Color("#F28A32"),
		Color("#FFC15A"), Color("#FFF0A8"),
	]
	var purple: Array[Color] = [
		RIM_3, Color("#563B78"), Color("#76509D"), Color("#A875CE"),
		Color("#D7A4F2"), Color("#FFE59A"),
	]

	_save_sprite("body_2", _body_2(orange), Vector2i(576, 80), directory_error)
	_save_sprite("part_2", _part_2(orange), Vector2i(28, 28), directory_error)
	_save_sprite("core_2_closed", _core_2(orange, false), Vector2i(36, 30), directory_error)
	_save_sprite("core_2_open", _core_2(orange, true), Vector2i(36, 30), directory_error)
	_save_sprite("body_3", _body_3(purple), Vector2i(576, 80), directory_error)
	_save_sprite("part_3", _part_3(purple), Vector2i(28, 28), directory_error)
	_save_sprite("core_3_closed", _core_3(purple, false), Vector2i(36, 30), directory_error)
	_save_sprite("core_3_open", _core_3(purple, true), Vector2i(36, 30), directory_error)
	quit()


func _body_2(colors: Array[Color]) -> Image:
	var image := _blank(576, 80)

	# 낮은 양 끝에서 중앙의 둥근 용골로 이어지는 원반 외곽.
	_poly(image, [
		0, 0, 288, 0, 288, 80, 256, 80, 233, 78, 211, 74,
		188, 68, 168, 61, 147, 56, 126, 54, 116, 57, 100, 57,
		92, 54, 78, 54, 66, 58, 52, 58, 49, 63, 48, 70,
		28, 70, 26, 63, 23, 56, 12, 56, 0, 52,
	], colors[1], true)
	_poly(image, [
		0, 0, 288, 0, 288, 77, 257, 77, 233, 75, 212, 71,
		189, 65, 169, 58, 148, 53, 125, 51, 115, 54, 101, 54,
		93, 51, 77, 51, 65, 55, 51, 55, 46, 63, 45, 67,
		31, 67, 29, 62, 25, 53, 13, 53, 0, 49,
	], DARK)

	# 넓은 원반 장갑 아래로 고리 두 줄이 중앙을 향해 휘어진다.
	_poly(image, [
		0, 0, 288, 0, 288, 47, 252, 47, 216, 43, 181, 37,
		144, 28, 109, 21, 77, 17, 44, 16, 0, 19,
	], STEEL)
	_poly(image, [
		0, 9, 43, 6, 80, 8, 111, 12, 147, 20, 182, 29,
		219, 36, 253, 39, 288, 39, 288, 44, 252, 44, 218, 40,
		181, 33, 146, 24, 110, 16, 79, 12, 43, 10, 0, 13,
	], MID)
	_poly(image, [
		0, 21, 43, 19, 78, 21, 108, 26, 145, 34, 184, 44,
		221, 51, 256, 54, 288, 54, 288, 66, 255, 66, 219, 62,
		182, 54, 143, 44, 106, 36, 77, 31, 43, 29, 0, 32,
	], colors[1])
	_poly(image, [
		0, 22, 43, 20, 78, 22, 108, 27, 145, 35, 184, 45,
		221, 52, 256, 55, 288, 55, 288, 58, 255, 58, 220, 55,
		183, 48, 144, 38, 107, 30, 77, 25, 43, 23, 0, 25,
	], colors[3])
	_poly(image, [
		0, 35, 43, 33, 77, 35, 106, 40, 142, 48, 181, 58,
		218, 66, 253, 70, 288, 70, 288, 73, 253, 73, 217, 69,
		180, 61, 141, 51, 105, 43, 76, 38, 43, 36, 0, 38,
	], MID)

	# 고리의 이음매를 기울여 원주 방향을 드러낸다.
	var seams: Array[Vector2i] = [
		Vector2i(56, 19), Vector2i(100, 24), Vector2i(145, 33),
		Vector2i(189, 44), Vector2i(230, 51),
	]
	for seam in seams:
		var x := seam.x
		var y := seam.y
		_poly(image, [x, y, x + 5, y, x - 1, y + 13, x - 6, y + 13], DARK)
		_poly(image, [
			x + 5, y + 1, x + 7, y + 1, x + 2, y + 11, x, y + 11,
		], colors[2])

	_port(image, 7, 42, 13, colors)
	_port(image, 68, 43, 13, colors)
	_port(image, 109, 44, 14, colors)
	_port(image, 148, 49, 14, colors)
	_port(image, 189, 59, 14, colors)
	_port(image, 228, 66, 13, colors)

	# x=38의 포신은 고리 아래로 독립된 목을 내민다.
	_poly(image, [
		19, 39, 25, 34, 50, 34, 57, 40, 53, 51, 46, 56,
		45, 67, 31, 67, 30, 56, 23, 51,
	], MID)
	_poly(image, [23, 40, 28, 37, 48, 37, 53, 41, 49, 49, 27, 49], STEEL)
	_rect(image, 29, 37, 18, 2, EDGE)
	_port(image, 31, 42, 14, colors)
	_rect(image, 33, 51, 10, 13, STEEL)
	_rect(image, 33, 52, 2, 11, EDGE)
	_rect(image, 29, 64, 18, 5, colors[2])
	_rect(image, 32, 65, 12, 3, DARK)
	_rect(image, 34, 67, 8, 1, colors[3])
	_socket(image, colors, false)
	return image


func _body_3(colors: Array[Color]) -> Image:
	var image := _blank(576, 80)

	# 평평한 장갑 단차와 양쪽·중앙의 세 포신 블록.
	_poly(image, [
		0, 0, 288, 0, 288, 80, 260, 80, 260, 76, 240, 76,
		240, 68, 206, 68, 199, 63, 172, 63, 172, 59,
		139, 59, 132, 64, 99, 64, 99, 59, 73, 59,
		66, 65, 57, 65, 57, 73, 19, 73, 19, 65, 12, 65,
		12, 55, 0, 55,
	], colors[1], true)
	_poly(image, [
		0, 0, 288, 0, 288, 77, 263, 77, 263, 73, 243, 73,
		243, 65, 207, 65, 200, 60, 175, 60, 175, 56,
		138, 56, 131, 61, 102, 61, 102, 56, 72, 56,
		65, 62, 54, 62, 54, 70, 22, 70, 22, 62, 15, 62,
		15, 52, 0, 52,
	], DARK)

	# 상단 전면 갑판과 깊게 물린 장갑 세 구획.
	_rect(image, 0, 0, 288, 10, STEEL)
	_rect(image, 0, 9, 288, 2, MID)
	_rect(image, 0, 13, 288, 3, colors[1])
	_armor_block(image, 0, 14, 76, 29, colors)
	_armor_block(image, 69, 8, 105, 42, colors)
	_armor_block(image, 167, 17, 71, 42, colors)
	_armor_block(image, 229, 5, 68, 58, colors)

	# 판 사이의 좁은 슬롯과 아래쪽 보강대.
	_rect(image, 75, 21, 3, 18, DARK)
	_rect(image, 81, 21, 2, 14, EDGE)
	_rect(image, 167, 31, 3, 14, DARK)
	_rect(image, 173, 30, 2, 12, EDGE)
	_rect(image, 233, 22, 3, 26, DARK)
	_rect(image, 239, 21, 2, 20, EDGE)
	_rect(image, 91, 52, 65, 3, MID)
	_rect(image, 151, 49, 65, 3, colors[2])
	_rect(image, 104, 56, 22, 2, colors[1])
	_rect(image, 178, 56, 17, 2, colors[1])

	# 외측 포신 블록. 총구의 중심은 x=38, y=67.
	_poly(image, [
		10, 43, 18, 36, 59, 36, 66, 43, 66, 58, 56, 58,
		56, 71, 20, 71, 20, 62, 14, 62, 14, 55, 10, 55,
	], colors[1])
	_rect(image, 18, 40, 41, 15, MID)
	_rect(image, 21, 40, 34, 2, EDGE)
	_rect(image, 23, 44, 30, 10, STEEL)
	_rect(image, 24, 55, 28, 12, STEEL)
	_rect(image, 24, 56, 3, 10, MID)
	_rect(image, 49, 56, 3, 10, MID)
	_rect(image, 28, 63, 20, 7, colors[2])
	_rect(image, 30, 65, 16, 4, DARK)
	_rect(image, 32, 67, 12, 1, colors[4])

	# 가운데 포신은 넓은 장갑 턱과 세로 레일로 소켓을 감싼다.
	_poly(image, [
		225, 39, 234, 29, 288, 29, 288, 79, 262, 79, 262, 75,
		242, 75, 242, 67, 231, 67, 231, 58, 225, 58,
	], colors[1])
	_poly(image, [
		230, 41, 237, 33, 288, 33, 288, 75, 265, 75, 265, 72,
		246, 72, 246, 64, 235, 64, 235, 55, 230, 55,
	], STEEL)
	_rect(image, 242, 37, 4, 25, MID)
	_rect(image, 242, 37, 2, 15, EDGE)
	_rect(image, 251, 40, 5, 29, colors[2])
	_rect(image, 252, 43, 2, 12, colors[4])
	_rect(image, 263, 38, 25, 5, DARK)
	_rect(image, 267, 39, 21, 2, colors[2])
	_socket(image, colors, true)
	return image


func _armor_block(
	image: Image, x: int, y: int, width: int, height: int, colors: Array[Color]
) -> void:
	var right := x + width
	var bottom := y + height
	_poly(image, [
		x, y + 7, x + 7, y, right - 7, y, right, y + 7,
		right, bottom - 6, right - 6, bottom, x, bottom,
	], MID)
	_poly(image, [
		x + 2, y + 8, x + 8, y + 3, right - 9, y + 3, right - 3, y + 9,
		right - 3, bottom - 7, right - 8, bottom - 3, x + 2, bottom - 3,
	], STEEL)
	_rect(image, x + 9, y + 3, width - 20, 2, EDGE)
	_poly(image, [
		x + 8, y + 10, right - 13, y + 10, right - 8, y + 15,
		right - 8, y + 21, x + 8, y + 21,
	], colors[1])
	_rect(image, x + 10, y + 10, width - 25, 2, colors[2])
	_rect(image, x + 11, bottom - 8, width - 24, 3, DARK)
	_rect(image, x + 13, bottom - 7, 10, 1, colors[3])


func _port(image: Image, x: int, y: int, width: int, colors: Array[Color]) -> void:
	_poly(image, [
		x, y + 2, x + 2, y, x + width - 2, y, x + width, y + 2,
		x + width - 2, y + 6, x + 2, y + 6,
	], MID)
	_rect(image, x + 2, y + 2, width - 4, 3, DARK)
	_rect(image, x + 3, y + 4, width - 6, 1, colors[3])


func _socket(image: Image, colors: Array[Color], angular: bool) -> void:
	if angular:
		_poly(image, [
			266, 58, 273, 51, 288, 51, 288, 80, 273, 80, 266, 73,
		], MID)
		_poly(image, [
			268, 59, 275, 53, 288, 53, 288, 78, 275, 78, 268, 72,
		], colors[0])
		_poly(image, [
			271, 60, 276, 56, 288, 56, 288, 75, 276, 75, 271, 71,
		], DARK)
		_rect(image, 274, 52, 7, 1, EDGE)
		_rect(image, 267, 63, 2, 5, EDGE)
	else:
		_ellipse(image, Vector2(287.5, 65.0), Vector2(22.0, 14.5), MID)
		_ellipse(image, Vector2(287.5, 65.0), Vector2(20.0, 12.5), colors[0])
		_ellipse(image, Vector2(287.5, 65.0), Vector2(16.5, 10.0), DARK)
		_rect(image, 270, 57, 3, 1, EDGE)
		_rect(image, 266, 63, 2, 4, EDGE)
		_rect(image, 274, 75, 4, 1, colors[2])


func _part_2(colors: Array[Color]) -> Image:
	var image := _blank(28, 28)

	# 위·아래·좌·우의 포구를 원형 포탑 장갑으로 잇는다.
	_poly(image, [
		9, 0, 14, 0, 14, 28, 9, 28, 9, 23, 6, 21,
		4, 18, 0, 18, 0, 10, 4, 10, 6, 7, 9, 5,
	], colors[1], true)
	_rect(image, 10, 1, 4, 5, MID)
	_rect(image, 1, 11, 6, 6, MID)
	_rect(image, 10, 21, 4, 6, MID)
	_ellipse(image, Vector2(13.5, 13.5), Vector2(10.0, 10.0), colors[2])
	_ellipse(image, Vector2(13.5, 13.5), Vector2(8.3, 8.3), STEEL)
	_poly(image, [5, 11, 8, 7, 14, 5, 14, 7, 9, 9, 6, 13], colors[3])
	_ellipse(image, Vector2(13.5, 13.5), Vector2(5.4, 5.4), DARK)
	_ellipse(image, Vector2(13.5, 13.5), Vector2(3.4, 3.4), colors[2])
	_rect(image, 12, 12, 2, 2, colors[4])
	_rect(image, 10, 1, 1, 3, EDGE)
	_rect(image, 11, 2, 3, 2, DARK)
	_rect(image, 12, 3, 2, 1, colors[4])
	_rect(image, 1, 11, 4, 1, EDGE)
	_rect(image, 1, 12, 3, 4, DARK)
	_rect(image, 2, 13, 1, 2, colors[4])
	_rect(image, 10, 24, 1, 3, EDGE)
	_rect(image, 11, 24, 3, 3, DARK)
	_rect(image, 12, 25, 2, 1, colors[4])
	return image


func _part_3(colors: Array[Color]) -> Image:
	var image := _blank(28, 28)

	# 어깨가 넓은 장갑 상자와 아래로 돌출된 두 포신.
	_poly(image, [
		4, 0, 14, 0, 14, 22, 11, 22, 11, 28, 4, 28,
		4, 25, 2, 25, 2, 19, 0, 17, 0, 5,
	], colors[1], true)
	_poly(image, [
		5, 2, 14, 2, 14, 19, 4, 19, 1, 16, 1, 6,
	], MID)
	_rect(image, 5, 2, 9, 2, EDGE)
	_rect(image, 3, 6, 11, 10, STEEL)
	_poly(image, [3, 8, 6, 5, 14, 5, 14, 10, 3, 10], colors[2])
	_rect(image, 6, 5, 8, 1, colors[4])
	_rect(image, 10, 11, 4, 4, DARK)
	_rect(image, 11, 12, 3, 2, colors[5])
	_rect(image, 3, 16, 8, 7, colors[2])
	_rect(image, 4, 18, 6, 8, STEEL)
	_rect(image, 4, 18, 2, 7, MID)
	_rect(image, 4, 25, 7, 2, colors[3])
	_rect(image, 5, 25, 5, 2, DARK)
	_rect(image, 6, 26, 3, 1, colors[4])
	return image


func _core_2(colors: Array[Color], exposed: bool) -> Image:
	var image := _blank(36, 30)
	_poly(image, [
		0, 11, 4, 5, 9, 2, 14, 0, 18, 0, 18, 30,
		14, 30, 9, 28, 4, 25, 0, 19,
	], colors[1], true)
	_ellipse(image, Vector2(17.5, 14.5), Vector2(17.0, 14.0), STEEL)
	_ellipse(image, Vector2(17.5, 14.5), Vector2(13.7, 11.1), DARK)
	_poly(image, [2, 10, 6, 5, 11, 3, 16, 2, 16, 3, 10, 5, 6, 7, 3, 11], EDGE)
	_rect(image, 2, 13, 2, 2, MID)
	_rect(image, 2, 17, 2, 2, MID)
	_rect(image, 9, 25, 4, 1, colors[2])

	if exposed:
		var center := Vector2(17.5, 14.5)
		_ellipse(image, center, Vector2(12.2, 9.8), colors[1])
		_ellipse(image, center, Vector2(10.5, 8.6), colors[3])
		_ellipse(image, center, Vector2(8.3, 6.8), colors[4])
		_ellipse(image, center, Vector2(5.8, 4.9), colors[5])
		_ellipse(image, center, Vector2(3.4, 3.0), WHITE)
		_poly(image, [4, 12, 7, 9, 9, 9, 7, 13, 7, 17, 9, 21, 6, 21, 4, 18], MID)
		_rect(image, 5, 12, 1, 4, EDGE)
	else:
		# 두 장의 곡면 셔터가 중앙의 짧은 이음새를 감싼다.
		_ellipse(image, Vector2(17.5, 14.5), Vector2(12.3, 9.8), colors[1])
		_poly(image, [
			5, 12, 8, 8, 13, 6, 18, 6, 18, 13, 15, 14, 11, 12, 8, 15, 5, 15,
		], MID)
		_poly(image, [7, 11, 10, 8, 14, 7, 18, 7, 18, 8, 14, 8, 10, 10], EDGE)
		_poly(image, [
			5, 17, 8, 17, 11, 14, 15, 16, 18, 15, 18, 24,
			13, 24, 8, 22, 5, 19,
		], STEEL)
		_poly(image, [8, 19, 11, 16, 15, 18, 18, 17, 18, 19, 15, 20, 11, 18], MID)
		_rect(image, 16, 14, 2, 1, colors[3])
	return image


func _core_3(colors: Array[Color], exposed: bool) -> Image:
	var image := _blank(36, 30)
	_poly(image, [
		0, 7, 7, 0, 18, 0, 18, 30, 7, 30, 0, 23,
	], colors[1], true)
	_poly(image, [1, 8, 8, 1, 18, 1, 18, 29, 8, 29, 1, 22], STEEL)
	_poly(image, [2, 8, 8, 2, 18, 2, 18, 4, 9, 4, 4, 9], EDGE)
	_poly(image, [2, 21, 4, 21, 9, 26, 18, 26, 18, 28, 8, 28], MID)
	_poly(image, [4, 10, 10, 5, 18, 5, 18, 25, 10, 25, 4, 20], DARK)
	_rect(image, 2, 11, 2, 3, EDGE)
	_rect(image, 2, 16, 2, 3, MID)

	if exposed:
		_poly(image, [6, 12, 12, 7, 18, 6, 18, 24, 12, 23, 6, 18], colors[2])
		_poly(image, [8, 13, 13, 9, 18, 8, 18, 22, 13, 21, 8, 17], colors[3])
		_poly(image, [10, 14, 14, 11, 18, 10, 18, 20, 14, 19, 10, 16], colors[4])
		_poly(image, [12, 14, 15, 12, 18, 12, 18, 18, 15, 18, 12, 16], colors[5])
		_poly(image, [14, 14, 16, 13, 18, 13, 18, 17, 16, 17, 14, 16], WHITE)
		_poly(image, [5, 10, 9, 8, 9, 11, 7, 13, 7, 17, 9, 19, 9, 22, 5, 20], MID)
		_rect(image, 5, 11, 1, 4, EDGE)
	else:
		# 세 겹의 강철 판 사이로 보라색 가로 틈이 드러난다.
		_poly(image, [6, 11, 11, 7, 18, 7, 18, 12, 10, 12, 8, 14, 6, 14], MID)
		_rect(image, 11, 7, 7, 1, EDGE)
		_rect(image, 10, 12, 8, 2, colors[1])
		_rect(image, 13, 13, 5, 1, colors[3])
		_poly(image, [6, 15, 10, 14, 18, 14, 18, 17, 10, 17, 8, 19, 6, 18], MID)
		_rect(image, 11, 17, 7, 1, colors[4])
		_poly(image, [8, 20, 11, 18, 18, 18, 18, 24, 11, 24, 8, 22], STEEL)
		_rect(image, 11, 19, 7, 1, MID)
	return image


func _blank(width: int, height: int) -> Image:
	var image := Image.create(width, height, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	return image


# 세부 장갑과 발광 픽셀을 최초 실루엣 안에만 칠한다.
func _rect(image: Image, x: int, y: int, width: int, height: int, color: Color) -> void:
	var half_width := image.get_width() >> 1
	for py in range(maxi(0, y), mini(image.get_height(), y + height)):
		for px in range(maxi(0, x), mini(half_width, x + width)):
			if image.get_pixel(px, py).a > 0.0:
				image.set_pixel(px, py, color)


func _poly(
	image: Image, coordinates: Array[int], color: Color, silhouette: bool = false
) -> void:
	var points := PackedVector2Array()
	var left := image.get_width()
	var top := image.get_height()
	var right := 0
	var bottom := 0
	for i in range(0, coordinates.size(), 2):
		var x: int = coordinates[i]
		var y: int = coordinates[i + 1]
		points.append(Vector2(x, y))
		left = mini(left, x)
		top = mini(top, y)
		right = maxi(right, x)
		bottom = maxi(bottom, y)

	var half_width := image.get_width() >> 1
	for y in range(maxi(0, top), mini(image.get_height(), bottom)):
		for x in range(maxi(0, left), mini(half_width, right)):
			if not silhouette and image.get_pixel(x, y).a == 0.0:
				continue
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), points):
				image.set_pixel(x, y, color)


func _ellipse(image: Image, center: Vector2, radius: Vector2, color: Color) -> void:
	var half_width := image.get_width() >> 1
	var left := maxi(0, ceili(center.x - radius.x))
	var right := mini(half_width - 1, floori(center.x + radius.x))
	var top := maxi(0, ceili(center.y - radius.y))
	var bottom := mini(image.get_height() - 1, floori(center.y + radius.y))
	for y in range(top, bottom + 1):
		for x in range(left, right + 1):
			var offset := (Vector2(x, y) - center) / radius
			if offset.length_squared() <= 1.0 and image.get_pixel(x, y).a > 0.0:
				image.set_pixel(x, y, color)


func _mirror_left(image: Image) -> void:
	var width := image.get_width()
	for y in range(image.get_height()):
		for x in range(width >> 1):
			image.set_pixel(width - 1 - x, y, image.get_pixel(x, y))


func _save_sprite(sprite_name: String, image: Image, expected: Vector2i, directory_error: Error) -> void:
	_mirror_left(image)
	var reason := _validate(image, expected)
	if not reason.is_empty():
		print("SPRITE_FAIL ", sprite_name, " ", reason)
		return
	if directory_error != OK:
		print("SPRITE_FAIL ", sprite_name, " output directory: ", error_string(directory_error))
		return

	var path := OUT_DIR.path_join(sprite_name + ".png")
	var save_error := image.save_png(ProjectSettings.globalize_path(path))
	if save_error != OK:
		print("SPRITE_FAIL ", sprite_name, " save_png: ", error_string(save_error))
		return
	print("SPRITE_OK ", sprite_name)


func _validate(image: Image, expected: Vector2i) -> String:
	if image.get_size() != expected:
		return "size %s, expected %s" % [image.get_size(), expected]

	var width := expected.x
	var height := expected.y
	var pixels := image.get_data()
	var palette: Dictionary = {}
	var opaque_count := 0
	var transparent_count := 0
	var first := -1

	for y in range(height):
		for x in range(width >> 1):
			var index := y * width + x
			var offset := index * 4
			var mirror_offset := (y * width + width - 1 - x) * 4
			for channel in range(4):
				if pixels[offset + channel] != pixels[mirror_offset + channel]:
					return "asymmetry at (%d, %d)" % [x, y]

			var alpha: int = pixels[offset + 3]
			if alpha == 0:
				transparent_count += 2
				continue
			if alpha != 255:
				return "partial alpha at (%d, %d)" % [x, y]

			opaque_count += 2
			if first == -1:
				first = index
			var rgb := (int(pixels[offset]) << 16) | (int(pixels[offset + 1]) << 8) | int(pixels[offset + 2])
			palette[rgb] = true

	if first == -1:
		return "empty image"
	if transparent_count == 0:
		return "no transparent background"
	if palette.size() > 14:
		return "%d colors, maximum 14" % palette.size()

	var visited := PackedByteArray()
	visited.resize(width * height)
	var queue := PackedInt32Array()
	queue.append(first)
	visited[first] = 1
	var head := 0
	while head < queue.size():
		var index: int = queue[head]
		head += 1
		var x := index % width
		@warning_ignore("integer_division")
		var y := index / width
		for neighbor_y in range(maxi(0, y - 1), mini(height, y + 2)):
			for neighbor_x in range(maxi(0, x - 1), mini(width, x + 2)):
				var neighbor := neighbor_y * width + neighbor_x
				if visited[neighbor] == 0 and pixels[neighbor * 4 + 3] != 0:
					visited[neighbor] = 1
					queue.append(neighbor)

	if queue.size() != opaque_count:
		return "%d disconnected pixels" % (opaque_count - queue.size())
	return ""
```

### 그림마다 고른 방식

| 그림 | 조형 |
|---|---|
| `body_2` | 낮은 양 끝에서 둥글게 내려오는 원반 선체. 주황 고리 장갑을 따라 기울어진 이음매와 작은 포구를 배치했다. |
| `part_2` | 원형 포탑의 상하좌우에 포구 네 개를 붙였다. 포구 안쪽에는 짧은 노란 선을 넣었다. |
| `core_2_closed` | 원형 테두리 안에 곡면 강철 셔터를 맞물리고, 중앙에 짧은 주황색 틈을 냈다. |
| `core_2_open` | 같은 테두리에서 셔터를 좌우로 물렸다. 바깥 주황부터 안쪽 노랑과 흰색까지 둥근 발광층을 쌓았다. |
| `body_3` | 폭과 높이가 다른 각진 장갑판을 겹쳤다. 아래 외곽은 양측 포신과 넓은 중앙 포신을 중심으로 계단처럼 꺾었다. |
| `part_3` | 두꺼운 사각 장갑 아래에 평행한 포신 두 개를 내렸다. 중앙의 작은 노란 센서와 포구가 각각 읽히게 배치했다. |
| `core_3_closed` | 모서리를 깎은 사각 테두리에 강철판 세 층을 넣고, 사이로 보라색 빛이 가로로 새게 했다. |
| `core_3_open` | 같은 테두리 안에 각진 보라색 발광층을 쌓았다. 중심으로 갈수록 노랑과 흰색이 드러난다. |

### 못 한 것 / 걱정되는 점

코드에 크기, RGBA 좌우 대칭, 투명 배경, 14색 제한, 8방향 연결 검사를 넣었다. Godot 실행과 PNG 저장은 수행하지 않았다. 실제 게임 화면에서 2배로 표시했을 때 HUD 아래로 드러나는 장갑의 양, 배경 위 외곽선 대비, 양 끝 총구와 발사 위치의 정렬은 확인하지 못했다.