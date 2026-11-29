결과: 못 돌림

```gdscript
extends SceneTree

const OUT_DIR := "res://work/2026-11-29-boss-parts-items/out"

const DARK := Color("#2A2430")
const STEEL := Color("#3A3446")
const MID := Color("#5A5368")
const EDGE := Color("#8C8499")
const WINE := Color("#5A1420")
const RED_EDGE := Color("#7A1E2C")
const RED := Color("#B8283A")
const SCARLET := Color("#E8424F")
const CORAL := Color("#FF8A7A")
const AMBER := Color("#FFB84A")
const YELLOW := Color("#FFE08A")
const ORANGE := Color("#FF772F")
const WHITE := Color("#FFF9E9")


func _initialize() -> void:
	var directory_error := DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(OUT_DIR)
	)

	_save_sprite("body_1", _make_body(), Vector2i(576, 80), directory_error)
	_save_sprite("part_1", _make_part(), Vector2i(28, 28), directory_error)
	_save_sprite("core_1_closed", _make_core(false), Vector2i(36, 30), directory_error)
	_save_sprite("core_1_open", _make_core(true), Vector2i(36, 30), directory_error)
	quit()


func _make_body() -> Image:
	var image := _blank(576, 80)

	# 양 끝 포신, 측면 장갑 턱, 가운데 코어 받침까지 한 실루엣으로 잇는다.
	_poly(image, [
		0, 0, 288, 0, 288, 80, 267, 80, 259, 74, 236, 74,
		228, 70, 211, 70, 205, 73, 180, 73, 174, 67, 155, 67,
		148, 70, 124, 70, 117, 63, 99, 63, 93, 66, 73, 66,
		67, 59, 52, 59, 52, 65, 48, 65, 48, 73, 28, 73,
		28, 65, 24, 65, 24, 58, 15, 58, 12, 54, 0, 54,
	], RED_EDGE)
	_poly(image, [
		0, 0, 288, 0, 288, 77, 269, 77, 261, 71, 237, 71,
		229, 67, 210, 67, 204, 70, 182, 70, 176, 64, 154, 64,
		147, 67, 126, 67, 119, 60, 98, 60, 92, 63, 75, 63,
		69, 56, 49, 56, 49, 62, 45, 62, 45, 70, 31, 70,
		31, 62, 27, 62, 27, 55, 17, 55, 14, 51, 0, 51,
	], DARK)

	# 위쪽 배기구와 아래쪽 장갑 사이에 가로 보강대를 둔다.
	_rect(image, 0, 0, 288, 13, STEEL)
	_rect(image, 0, 12, 288, 2, MID)
	_rect(image, 0, 14, 288, 3, WINE)
	for x in [12, 69, 141, 223]:
		_exhaust(image, x)

	# 외측 장갑판은 포신으로, 안쪽 장갑판은 코어 쪽으로 기울인다.
	_poly(image, [
		0, 19, 57, 19, 66, 28, 60, 41, 49, 48, 15, 48, 0, 43,
	], MID)
	_poly(image, [
		0, 21, 55, 21, 63, 29, 58, 40, 48, 46, 16, 46, 0, 41,
	], STEEL)
	_poly(image, [
		0, 28, 49, 28, 55, 34, 51, 41, 19, 41, 0, 37,
	], RED)
	_poly(image, [0, 28, 49, 28, 52, 31, 0, 31], SCARLET)

	# 바깥쪽에서 반복되는 장갑판. 포신과 코어 주변에는 별도 형상을 쓴다.
	_armor_panel(image, 69, 25)
	_armor_panel(image, 126, 29)
	_armor_panel(image, 183, 33)

	_poly(image, [
		199, 18, 288, 18, 288, 51, 253, 58, 229, 49, 206, 40,
	], MID)
	_poly(image, [
		203, 20, 288, 20, 288, 48, 253, 55, 230, 46, 209, 38,
	], STEEL)
	_poly(image, [
		215, 26, 255, 26, 278, 37, 288, 37, 288, 47,
		272, 47, 247, 36, 225, 36,
	], RED)
	_poly(image, [
		215, 26, 255, 26, 278, 37, 288, 37, 288, 40,
		277, 40, 254, 29, 218, 29,
	], SCARLET)
	_sensor(image, 236, 41, 11)
	_sensor(image, 269, 24, 12)

	# x=38 포대의 장갑과 총구. 반대쪽은 거울 복사한다.
	_poly(image, [24, 38, 51, 38, 56, 45, 52, 55, 24, 55, 19, 45], RED_EDGE)
	_poly(image, [25, 40, 50, 40, 53, 45, 49, 52, 27, 52, 22, 45], STEEL)
	_rect(image, 28, 40, 20, 2, EDGE)
	_sensor(image, 33, 45, 10)
	_rect(image, 30, 53, 16, 17, MID)
	_rect(image, 32, 53, 3, 14, EDGE)
	_rect(image, 36, 53, 8, 14, STEEL)
	_rect(image, 29, 66, 18, 6, RED)
	_rect(image, 32, 67, 12, 3, DARK)
	_rect(image, 34, 67, 8, 1, CORAL)

	# 폭 44px의 코어 소켓. 안쪽은 비어 있는 어두운 받침으로 남긴다.
	_poly(image, [
		243, 57, 254, 46, 288, 46, 288, 79, 270, 79, 259, 70, 249, 70,
	], RED_EDGE)
	_poly(image, [
		247, 57, 256, 49, 288, 49, 288, 77, 272, 77, 261, 67, 251, 67,
	], STEEL)
	_ellipse(image, Vector2(287.5, 64.0), Vector2(22.0, 15.0), MID)
	_ellipse(image, Vector2(287.5, 65.0), Vector2(20.0, 13.0), WINE)
	_ellipse(image, Vector2(287.5, 65.0), Vector2(17.0, 11.0), DARK)
	_rect(image, 266, 63, 2, 4, EDGE)
	_rect(image, 271, 55, 3, 1, EDGE)
	_rect(image, 274, 75, 4, 1, RED)

	_mirror_left(image)
	return image


func _armor_panel(image: Image, x: int, y: int) -> void:
	_poly(image, [
		x, y + 9, x + 9, y, x + 44, y, x + 53, y + 9,
		x + 47, y + 24, x + 39, y + 29, x + 12, y + 29,
		x + 4, y + 22,
	], MID)
	_poly(image, [
		x + 2, y + 10, x + 10, y + 2, x + 43, y + 2,
		x + 50, y + 10, x + 45, y + 23, x + 38, y + 26,
		x + 13, y + 26, x + 6, y + 21,
	], STEEL)
	_poly(image, [
		x + 4, y + 11, x + 12, y + 5, x + 41, y + 5,
		x + 46, y + 11, x + 42, y + 16, x + 9, y + 16,
	], RED)
	_rect(image, x + 12, y + 5, 29, 2, SCARLET)
	_rect(image, x + 9, y + 22, 2, 2, EDGE)
	_rect(image, x + 40, y + 21, 2, 2, EDGE)
	_sensor(image, x + 20, y + 18, 12)


func _exhaust(image: Image, x: int) -> void:
	_poly(image, [x, 0, x + 32, 0, x + 32, 6, x + 27, 11, x + 5, 11, x, 6], MID)
	_rect(image, x + 3, 0, 26, 7, DARK)
	for fin in range(5):
		_rect(image, x + 5 + 5 * fin, 0, 2, 5, STEEL)
	_rect(image, x + 7, 7, 18, 2, WINE)
	_rect(image, x + 11, 7, 10, 1, RED)


func _sensor(image: Image, x: int, y: int, width: int) -> void:
	_rect(image, x, y, width, 4, DARK)
	_rect(image, x + 1, y + 1, width - 2, 2, RED)
	_rect(image, x + 2, y + 1, width - 4, 1, CORAL)


func _make_part() -> Image:
	var image := _blank(28, 28)

	# 날개와 아래쪽 포신을 둥근 장갑 몸통에 연결한다.
	_poly(image, [0, 11, 5, 6, 14, 6, 14, 20, 5, 20, 0, 16], RED_EDGE)
	_poly(image, [1, 12, 6, 8, 14, 8, 14, 18, 5, 18, 1, 15], MID)
	_rect(image, 2, 12, 5, 2, EDGE)
	_poly(image, [8, 17, 14, 17, 14, 28, 10, 28, 8, 25], RED_EDGE)
	_rect(image, 10, 18, 4, 8, STEEL)
	_rect(image, 10, 20, 1, 5, EDGE)
	_rect(image, 10, 25, 4, 2, RED)
	_rect(image, 12, 26, 2, 1, DARK)

	_ellipse(image, Vector2(13.5, 10.5), Vector2(11.0, 11.0), RED_EDGE)
	_ellipse(image, Vector2(13.5, 10.0), Vector2(9.5, 9.5), RED)
	_ellipse(image, Vector2(13.5, 12.0), Vector2(8.0, 7.0), STEEL)
	_poly(image, [5, 8, 8, 4, 14, 2, 14, 5, 9, 6, 6, 9], SCARLET)
	_rect(image, 11, 3, 3, 1, CORAL)
	_rect(image, 6, 15, 2, 2, EDGE)
	_ellipse(image, Vector2(13.5, 12.0), Vector2(6.0, 4.0), DARK)
	_ellipse(image, Vector2(13.5, 12.0), Vector2(4.0, 2.6), SCARLET)
	_rect(image, 12, 11, 2, 2, CORAL)

	_mirror_left(image)
	return image


func _make_core(open: bool) -> Image:
	var image := _blank(36, 30)

	# 양 상태에 같은 외곽 링과 고정 볼트를 쓴다.
	_poly(image, [0, 9, 8, 0, 18, 0, 18, 30, 8, 30, 0, 21], RED_EDGE)
	_poly(image, [1, 10, 9, 1, 18, 1, 18, 29, 9, 29, 1, 20], STEEL)
	_poly(image, [2, 10, 9, 2, 18, 2, 18, 4, 10, 4, 3, 11], EDGE)
	_poly(image, [2, 20, 4, 20, 10, 26, 18, 26, 18, 28, 9, 28], MID)
	_rect(image, 3, 12, 2, 2, EDGE)
	_rect(image, 3, 17, 2, 2, EDGE)
	_ellipse(image, Vector2(17.5, 14.5), Vector2(13.0, 11.0), DARK)

	if open:
		_ellipse(image, Vector2(17.5, 14.5), Vector2(12.0, 9.6), WINE)
		_ellipse(image, Vector2(17.5, 14.5), Vector2(10.5, 8.4), SCARLET)
		_ellipse(image, Vector2(17.5, 14.5), Vector2(8.6, 7.0), ORANGE)
		_ellipse(image, Vector2(17.5, 14.5), Vector2(6.5, 5.5), AMBER)
		_ellipse(image, Vector2(17.5, 14.5), Vector2(4.6, 4.2), YELLOW)
		_ellipse(image, Vector2(17.5, 14.5), Vector2(2.8, 3.0), WHITE)

		# 옆으로 열린 덮개 끝이 발광부 가장자리에 남는다.
		_poly(image, [5, 10, 9, 7, 10, 9, 8, 13, 8, 17, 10, 21, 8, 23, 5, 19], MID)
		_rect(image, 6, 11, 1, 3, EDGE)
	else:
		# 왼쪽에 상·중·하 세 판을 맞물리게 놓고 오른쪽에 복사한다.
		_ellipse(image, Vector2(17.5, 14.5), Vector2(11.0, 9.0), WINE)
		_poly(image, [8, 10, 12, 7, 18, 6, 18, 12, 15, 14, 13, 11], MID)
		_poly(image, [9, 10, 12, 8, 17, 7, 17, 8, 13, 9, 11, 10], EDGE)
		_poly(image, [6, 13, 9, 11, 13, 12, 15, 15, 11, 17, 8, 20, 6, 17], STEEL)
		_poly(image, [7, 13, 9, 12, 12, 13, 13, 14, 9, 14, 7, 15], MID)
		_poly(image, [9, 21, 12, 17, 16, 16, 18, 18, 18, 24, 13, 23], MID)
		_poly(image, [10, 21, 13, 18, 16, 17, 17, 18, 14, 19, 12, 21], EDGE)
		_rect(image, 17, 14, 1, 2, RED)
		_rect(image, 15, 15, 2, 1, SCARLET)

	_mirror_left(image)
	return image


func _blank(width: int, height: int) -> Image:
	var image := Image.create(width, height, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	return image


func _rect(image: Image, x: int, y: int, width: int, height: int, color: Color) -> void:
	image.fill_rect(Rect2i(x, y, width, height), color)


func _poly(image: Image, coordinates: Array[int], color: Color) -> void:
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
			if offset.length_squared() <= 1.0:
				image.set_pixel(x, y, color)


func _mirror_left(image: Image) -> void:
	var width := image.get_width()
	for y in range(image.get_height()):
		for x in range(width >> 1):
			image.set_pixel(width - 1 - x, y, image.get_pixel(x, y))


func _save_sprite(sprite_name: String, image: Image, expected: Vector2i, directory_error: Error) -> void:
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
	var opaque_count := 0
	var first := -1
	for y in range(height):
		for x in range(width >> 1):
			var index := y * width + x
			var mirrored := y * width + width - 1 - x
			for channel in range(4):
				if pixels[index * 4 + channel] != pixels[mirrored * 4 + channel]:
					return "asymmetry at (%d, %d)" % [x, y]
			if pixels[index * 4 + 3] != 0:
				opaque_count += 2
				if first == -1:
					first = index

	if first == -1:
		return "empty image"

	# 8방향으로 연결된 픽셀 수가 전체 불투명 픽셀 수와 같아야 한다.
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

- `body_1`은 왼쪽 장갑 윤곽을 다각형으로 그리고 오른쪽에 복사한다. 바깥쪽 포대와 계단형 장갑을 지나 가운데 소켓까지 선체가 점차 내려온다.
- `part_1`은 타원형 장갑에 양옆 안정판과 아래쪽 포신 하나를 붙였다. 가운데 붉은 센서와 포신이 포대의 방향을 보여 준다.
- `core_1_closed`는 공통 외곽 링 안에 강철판 여섯 장을 맞물리게 배치하고 중앙 이음새에 붉은 빛을 넣었다.
- `core_1_open`은 같은 링 안에서 덮개를 양옆으로 열고, 반응로가 붉은 바깥층에서 흰 중앙으로 밝아지게 했다.

### 못 한 것 / 걱정되는 점

Godot 실행과 PNG 저장, 자동 검사, 게임 화면 합성은 수행하지 않았다. 코어를 원본 좌표 `y=66`에 중심으로 배치하면 30px 높이의 그림이 본체 하단보다 약 1px 내려온다. 이는 2배 표시에서 약 2px이며, 실제 합성에서 링과 소켓이 자연스럽게 이어지는지는 확인하지 못했다.