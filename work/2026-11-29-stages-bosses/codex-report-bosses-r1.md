결과: 못 돌림

```gdscript
extends SceneTree

const OUTPUT_DIR: String = "res://art/sprites/bosses"

func _initialize() -> void:
	var folder_error: Error = DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(OUTPUT_DIR)
	)
	var names: Array[String] = ["boss_1", "boss_2", "boss_3", "boss_4", "boss_5"]
	var sizes: Array[Vector2i] = [
		Vector2i(40, 28), Vector2i(44, 30), Vector2i(48, 32),
		Vector2i(52, 32), Vector2i(56, 36),
	]
	var painters: Array[Callable] = [
		_paint_flagship, _paint_disc, _paint_battleship, _paint_manta, _paint_crown,
	]
	for index in range(names.size()):
		var sprite_name: String = names[index]
		var sprite_size: Vector2i = sizes[index]
		if folder_error != OK:
			print("SPRITE_FAIL ", sprite_name, " directory: ", error_string(folder_error))
			continue

		var image: Image = Image.create(sprite_size.x, sprite_size.y, false, Image.FORMAT_RGBA8)
		image.fill(Color.TRANSPARENT)
		var painter: Callable = painters[index]
		painter.call(image)
		var problem: String = _validate(image, sprite_size)
		if not problem.is_empty():
			print("SPRITE_FAIL ", sprite_name, " ", problem)
			continue

		var path: String = OUTPUT_DIR.path_join(sprite_name + ".png")
		var save_error: Error = image.save_png(ProjectSettings.globalize_path(path))
		if save_error != OK:
			print("SPRITE_FAIL ", sprite_name, " save_png: ", error_string(save_error))
			continue
		print("SPRITE_OK ", sprite_name)
	quit()


# Rasterize the left half at pixel centers and copy each pixel across the axis.
# Shapes that cross the axis extend past it so the two center columns join.
func _poly(image: Image, hex: String, points: PackedVector2Array) -> void:
	var color: Color = Color.html(hex)
	var width: int = image.get_width()
	for y in range(image.get_height()):
		for x in range(width >> 1):
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), points):
				image.set_pixel(x, y, color)
				image.set_pixel(width - 1 - x, y, color)


func _block(image: Image, hex: String, rect: Rect2i) -> void:
	var color: Color = Color.html(hex)
	var width: int = image.get_width()
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, mini(rect.end.x, width >> 1)):
			image.set_pixel(x, y, color)
			image.set_pixel(width - 1 - x, y, color)


func _paint_flagship(image: Image) -> void:
	var rim: String = "8F2638"
	var shadow: String = "C43B45"
	var hull: String = "F05A50"
	var light: String = "FF9A72"
	var glow: String = "FFE0A8"

	# Swept wing, raised spine, and one heavy forward barrel.
	_poly(image, rim, PackedVector2Array([
		Vector2(15, 2), Vector2(24, 2), Vector2(24, 26), Vector2(16, 26),
		Vector2(14, 23), Vector2(14, 19), Vector2(8, 21), Vector2(1, 18),
		Vector2(1, 14), Vector2(6, 10), Vector2(12, 8),
	]))
	_poly(image, shadow, PackedVector2Array([
		Vector2(16, 4), Vector2(23, 4), Vector2(23, 24), Vector2(17, 24),
		Vector2(16, 22), Vector2(16, 16), Vector2(8, 19), Vector2(3, 17),
		Vector2(3, 15), Vector2(7, 12), Vector2(13, 10),
	]))
	_poly(image, hull, PackedVector2Array([
		Vector2(16, 5), Vector2(23, 5), Vector2(23, 15), Vector2(14, 15),
		Vector2(8, 17), Vector2(4, 16), Vector2(8, 13), Vector2(14, 11),
	]))
	_poly(image, light, PackedVector2Array([
		Vector2(16, 6), Vector2(22, 6), Vector2(22, 8), Vector2(17, 8),
		Vector2(14, 12), Vector2(8, 14), Vector2(7, 13), Vector2(13, 11),
	]))
	_block(image, rim, Rect2i(16, 15, 8, 8))
	_block(image, hull, Rect2i(17, 16, 6, 4))
	_block(image, light, Rect2i(18, 17, 4, 2))
	_block(image, glow, Rect2i(18, 21, 4, 1))


func _paint_disc(image: Image) -> void:
	var rim: String = "8C3E20"
	var shadow: String = "C85A27"
	var hull: String = "F28A32"
	var light: String = "FFC15A"
	var glow: String = "FFF0A8"
	var socket: String = "633027"

	# Stepped disc profile with paired ports around the rim.
	_poly(image, rim, PackedVector2Array([
		Vector2(14, 2), Vector2(25, 2), Vector2(25, 28), Vector2(14, 28),
		Vector2(9, 26), Vector2(4, 22), Vector2(1, 17), Vector2(1, 13),
		Vector2(4, 8), Vector2(9, 4),
	]))
	_poly(image, shadow, PackedVector2Array([
		Vector2(15, 4), Vector2(24, 4), Vector2(24, 26), Vector2(15, 26),
		Vector2(10, 24), Vector2(6, 21), Vector2(3, 17), Vector2(3, 13),
		Vector2(6, 9), Vector2(10, 6),
	]))
	_poly(image, hull, PackedVector2Array([
		Vector2(16, 5), Vector2(24, 5), Vector2(24, 23), Vector2(14, 23),
		Vector2(9, 21), Vector2(6, 17), Vector2(6, 13), Vector2(10, 8),
	]))
	_poly(image, light, PackedVector2Array([
		Vector2(16, 6), Vector2(24, 6), Vector2(24, 8), Vector2(16, 8),
		Vector2(11, 11), Vector2(9, 14), Vector2(7, 14), Vector2(10, 9),
	]))
	_poly(image, shadow, PackedVector2Array([
		Vector2(17, 9), Vector2(24, 9), Vector2(24, 22), Vector2(17, 22),
		Vector2(13, 18), Vector2(13, 13),
	]))
	_poly(image, light, PackedVector2Array([
		Vector2(18, 11), Vector2(24, 11), Vector2(24, 19), Vector2(17, 19),
		Vector2(15, 16), Vector2(15, 14),
	]))
	_block(image, glow, Rect2i(18, 12, 8, 2))

	_block(image, socket, Rect2i(9, 7, 4, 3))
	_block(image, light, Rect2i(10, 8, 2, 1))
	_block(image, socket, Rect2i(3, 14, 5, 4))
	_block(image, glow, Rect2i(4, 15, 2, 1))
	_block(image, socket, Rect2i(9, 20, 5, 4))
	_block(image, glow, Rect2i(10, 21, 2, 1))
	_block(image, socket, Rect2i(19, 24, 6, 3))
	_block(image, light, Rect2i(20, 24, 4, 1))


func _paint_battleship(image: Image) -> void:
	var rim: String = "563B78"
	var shadow: String = "76509D"
	var hull: String = "A875CE"
	var light: String = "D7A4F2"
	var glow: String = "FFE59A"

	# Broad armored shoulders and three stepped gun housings.
	_poly(image, rim, PackedVector2Array([
		Vector2(14, 2), Vector2(27, 2), Vector2(27, 30), Vector2(19, 30),
		Vector2(17, 28), Vector2(17, 23), Vector2(14, 23), Vector2(14, 28),
		Vector2(12, 30), Vector2(7, 30), Vector2(5, 28), Vector2(5, 23),
		Vector2(2, 21), Vector2(1, 17), Vector2(1, 10), Vector2(5, 6),
		Vector2(11, 6),
	]))
	_poly(image, shadow, PackedVector2Array([
		Vector2(15, 4), Vector2(26, 4), Vector2(26, 22), Vector2(9, 22),
		Vector2(4, 20), Vector2(3, 17), Vector2(3, 11), Vector2(6, 8),
		Vector2(12, 8),
	]))
	_poly(image, hull, PackedVector2Array([
		Vector2(7, 9), Vector2(12, 9), Vector2(15, 12), Vector2(15, 16),
		Vector2(12, 19), Vector2(6, 19), Vector2(4, 17), Vector2(4, 12),
	]))
	_poly(image, light, PackedVector2Array([
		Vector2(7, 10), Vector2(12, 10), Vector2(14, 12), Vector2(7, 12),
		Vector2(5, 14), Vector2(5, 12),
	]))
	_poly(image, hull, PackedVector2Array([
		Vector2(16, 5), Vector2(26, 5), Vector2(26, 17), Vector2(18, 17),
		Vector2(15, 14), Vector2(15, 9),
	]))
	_block(image, light, Rect2i(17, 6, 9, 2))
	_block(image, rim, Rect2i(18, 10, 12, 5))
	_block(image, glow, Rect2i(19, 11, 10, 2))
	_block(image, shadow, Rect2i(7, 20, 5, 8))
	_block(image, hull, Rect2i(8, 21, 3, 4))
	_block(image, glow, Rect2i(8, 26, 3, 1))
	_block(image, rim, Rect2i(18, 18, 12, 5))
	_block(image, shadow, Rect2i(19, 20, 10, 8))
	_block(image, hull, Rect2i(20, 21, 8, 4))
	_block(image, light, Rect2i(21, 21, 6, 1))
	_block(image, glow, Rect2i(21, 26, 6, 1))


func _paint_manta(image: Image) -> void:
	var rim: String = "267260"
	var shadow: String = "339479"
	var hull: String = "52BD8C"
	var light: String = "90E0A1"
	var glow: String = "EBF9AC"
	var socket: String = "1C564D"

	# The hooks dip toward the player while the eye sits in the central nose.
	_poly(image, rim, PackedVector2Array([
		Vector2(20, 2), Vector2(29, 2), Vector2(29, 30), Vector2(23, 30),
		Vector2(19, 26), Vector2(17, 21), Vector2(12, 20), Vector2(8, 22),
		Vector2(4, 29), Vector2(2, 29), Vector2(1, 23), Vector2(2, 17),
		Vector2(5, 12), Vector2(10, 8), Vector2(16, 7),
	]))
	_poly(image, shadow, PackedVector2Array([
		Vector2(21, 4), Vector2(28, 4), Vector2(28, 28), Vector2(24, 28),
		Vector2(21, 25), Vector2(18, 19), Vector2(12, 18), Vector2(7, 20),
		Vector2(4, 25), Vector2(3, 23), Vector2(4, 17), Vector2(7, 13),
		Vector2(11, 10), Vector2(17, 9),
	]))
	_poly(image, hull, PackedVector2Array([
		Vector2(21, 5), Vector2(28, 5), Vector2(28, 18), Vector2(19, 19),
		Vector2(16, 16), Vector2(11, 16), Vector2(6, 19), Vector2(5, 21),
		Vector2(5, 18), Vector2(8, 13), Vector2(12, 11), Vector2(18, 10),
	]))
	_poly(image, light, PackedVector2Array([
		Vector2(21, 6), Vector2(28, 6), Vector2(28, 8), Vector2(22, 8),
		Vector2(18, 12), Vector2(12, 13), Vector2(8, 16), Vector2(8, 14),
		Vector2(12, 11), Vector2(18, 10),
	]))
	_poly(image, socket, PackedVector2Array([
		Vector2(21, 12), Vector2(29, 12), Vector2(29, 25), Vector2(23, 25),
		Vector2(19, 21), Vector2(18, 17),
	]))
	_poly(image, light, PackedVector2Array([
		Vector2(22, 14), Vector2(29, 14), Vector2(29, 23), Vector2(23, 23),
		Vector2(20, 20), Vector2(20, 17),
	]))
	_block(image, glow, Rect2i(22, 16, 8, 4))
	_block(image, socket, Rect2i(25, 15, 2, 7))


func _paint_crown(image: Image) -> void:
	var rim: String = "842949"
	var shadow: String = "AE3558"
	var hull: String = "DA4866"
	var light: String = "F77D87"
	var socket: String = "5D243E"
	var gold_shadow: String = "B16A32"
	var gold: String = "F1B850"
	var glow: String = "FFF0AD"

	# Crown prongs above the hull, five barrels below it.
	_poly(image, rim, PackedVector2Array([
		Vector2(25, 1), Vector2(31, 1), Vector2(31, 35), Vector2(25, 35),
		Vector2(23, 33), Vector2(23, 28), Vector2(21, 28), Vector2(21, 32),
		Vector2(19, 34), Vector2(15, 34), Vector2(13, 32), Vector2(13, 27),
		Vector2(11, 27), Vector2(11, 30), Vector2(9, 32), Vector2(5, 32),
		Vector2(3, 30), Vector2(3, 25), Vector2(1, 22), Vector2(1, 16),
		Vector2(5, 12), Vector2(5, 4), Vector2(8, 4), Vector2(13, 9),
		Vector2(16, 8), Vector2(16, 3), Vector2(19, 3), Vector2(22, 7),
		Vector2(24, 6),
	]))
	_poly(image, shadow, PackedVector2Array([
		Vector2(26, 3), Vector2(30, 3), Vector2(30, 28), Vector2(12, 25),
		Vector2(7, 25), Vector2(3, 21), Vector2(3, 17), Vector2(7, 13),
		Vector2(7, 7), Vector2(12, 11), Vector2(18, 10), Vector2(18, 6),
		Vector2(21, 9), Vector2(25, 8),
	]))
	_poly(image, gold_shadow, PackedVector2Array([
		Vector2(26, 3), Vector2(30, 3), Vector2(30, 12), Vector2(23, 13),
		Vector2(18, 12), Vector2(12, 14), Vector2(7, 12), Vector2(7, 7),
		Vector2(12, 11), Vector2(18, 10), Vector2(18, 6), Vector2(21, 9),
		Vector2(25, 8),
	]))
	_poly(image, gold, PackedVector2Array([
		Vector2(27, 4), Vector2(30, 4), Vector2(30, 9), Vector2(23, 11),
		Vector2(19, 11), Vector2(19, 8), Vector2(21, 10), Vector2(26, 9),
	]))
	_poly(image, hull, PackedVector2Array([
		Vector2(8, 14), Vector2(15, 12), Vector2(20, 14), Vector2(20, 21),
		Vector2(16, 25), Vector2(10, 23), Vector2(6, 23), Vector2(4, 20),
		Vector2(4, 17),
	]))
	_poly(image, light, PackedVector2Array([
		Vector2(8, 15), Vector2(15, 13), Vector2(17, 14), Vector2(13, 16),
		Vector2(8, 17), Vector2(5, 19), Vector2(5, 17),
	]))
	_block(image, socket, Rect2i(7, 19, 6, 3))
	_block(image, gold, Rect2i(8, 19, 4, 1))
	_block(image, shadow, Rect2i(5, 24, 4, 6))
	_block(image, shadow, Rect2i(15, 24, 4, 8))
	_block(image, shadow, Rect2i(25, 26, 6, 7))
	_block(image, hull, Rect2i(6, 24, 2, 3))
	_block(image, hull, Rect2i(16, 25, 2, 4))
	_block(image, hull, Rect2i(26, 27, 4, 3))
	_block(image, gold, Rect2i(6, 28, 2, 1))
	_block(image, gold, Rect2i(16, 30, 2, 1))
	_block(image, glow, Rect2i(26, 31, 4, 1))

	_poly(image, socket, PackedVector2Array([
		Vector2(24, 11), Vector2(32, 11), Vector2(32, 27), Vector2(24, 27),
		Vector2(20, 23), Vector2(18, 19), Vector2(20, 15),
	]))
	_poly(image, gold_shadow, PackedVector2Array([
		Vector2(25, 12), Vector2(31, 12), Vector2(31, 26), Vector2(25, 26),
		Vector2(21, 22), Vector2(20, 19), Vector2(21, 16),
	]))
	_poly(image, gold, PackedVector2Array([
		Vector2(26, 14), Vector2(30, 14), Vector2(30, 24), Vector2(26, 24),
		Vector2(22, 19),
	]))
	_poly(image, glow, PackedVector2Array([
		Vector2(27, 16), Vector2(30, 16), Vector2(30, 22), Vector2(27, 22),
		Vector2(24, 19),
	]))


func _validate(image: Image, expected_size: Vector2i) -> String:
	if image.get_size() != expected_size:
		return "wrong dimensions"

	var colors: Dictionary = {}
	var opaque_count: int = 0
	var start: Vector2i = Vector2i(-1, -1)
	for y in range(expected_size.y):
		for x in range(expected_size.x):
			var pixel: Color = image.get_pixel(x, y)
			if pixel != image.get_pixel(expected_size.x - 1 - x, y):
				return "asymmetric pixels"
			if pixel.a == 0.0:
				continue
			if pixel.a != 1.0:
				return "partially transparent pixel"
			colors[pixel.to_rgba32()] = true
			opaque_count += 1
			start = Vector2i(x, y)

	if colors.size() > 8:
		return "more than eight opaque colors"
	if opaque_count < 2:
		return "empty sprite or isolated pixel"

	var visited: PackedByteArray = PackedByteArray()
	visited.resize(expected_size.x * expected_size.y)
	var pending: Array[Vector2i] = [start]
	visited[start.y * expected_size.x + start.x] = 1
	var head: int = 0
	var bounds: Rect2i = Rect2i(Vector2i.ZERO, expected_size)

	while head < pending.size():
		var point: Vector2i = pending[head]
		head += 1
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				var neighbor: Vector2i = point + Vector2i(dx, dy)
				if not bounds.has_point(neighbor):
					continue
				var offset: int = neighbor.y * expected_size.x + neighbor.x
				if visited[offset] != 0 or image.get_pixelv(neighbor).a == 0.0:
					continue
				visited[offset] = 1
				pending.append(neighbor)

	if pending.size() != opaque_count:
		return "disconnected pixels"
	return ""
```

| 그림 | 방식 | 크기 | 불투명 팔레트 | 형태 |
|---|---|---|---|---|
| `boss_1` | 수식 | 40×28 | 5색 | 넓은 붉은 날개와 중앙 포신 1개 |
| `boss_2` | 수식 | 44×30 | 6색 | 주황색 원반과 둘레 포구 7개 |
| `boss_3` | 수식 | 48×32 | 5색 | 보라색 측면 장갑판과 하단 포신 3개 |
| `boss_4` | 수식 | 52×32 | 6색 | 아래로 휜 청록색 날개 끝과 중앙 조준 센서 |
| `boss_5` | 수식 | 56×36 | 8색 | 진홍색 선체, 금색 왕관과 코어, 하단 포신 5개 |

5종 모두 다각형과 사각형을 왼쪽 절반에 래스터화한 뒤 오른쪽에 복사합니다. 문자열 칸 도안의 줄 수와 글자 수 확인은 해당 사항이 없습니다.

**코드로 확인한 것** · 팔레트 선언을 기준으로 모두 8색 이하입니다. 저장 전에 치수, 픽셀 단위 대칭, 알파, 색 수, 8방향 연결을 검사하도록 작성했습니다.

**실제 화면·소리로 본 것** · 첨부 이미지에서 기존 적의 계단형 윤곽과 명암을 참고했습니다.

**확인하지 못한 것** · Godot 파싱과 실행, PNG 저장은 검증하지 못했습니다. 실제 크기에서 원반 둘레 포구와 최종 보스의 하단 포신이 얼마나 또렷하게 구분되는지도 화면에서 확인하지 못했습니다.