결과: 못 돌림

### 1. GDScript 파일 전체

```gdscript
extends SceneTree

const OUT_DIR := "res://work/2026-11-29-boss-parts-items/out"

const DARK := Color("#2A2430")
const STEEL := Color("#3A3446")
const MID := Color("#5A5368")
const EDGE := Color("#8C8499")

const TEAL := Color("#1E5A52")
const JADE := Color("#2E8A72")
const GREEN := Color("#4CC08A")
const MINT := Color("#A8F0B0")
const LIME := Color("#F2FF9A")

const WINE := Color("#5A1430")
const CRIMSON := Color("#9A1E40")
const RED := Color("#D8324E")
const PINK := Color("#FF8A9A")
const BRONZE := Color("#B8862A")
const GOLD := Color("#F2C14A")

const YELLOW := Color("#FFF0A8")
const WHITE := Color("#FFF9E9")


func _initialize() -> void:
	var directory_error := DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(OUT_DIR)
	)

	_save_sprite("body_4", _body_4(), Vector2i(576, 80), directory_error)
	_save_sprite("part_4", _part_4(), Vector2i(28, 28), directory_error)
	_save_sprite("core_4_closed", _core_4(false), Vector2i(36, 30), directory_error)
	_save_sprite("core_4_open", _core_4(true), Vector2i(36, 30), directory_error)
	_save_sprite("body_5", _body_5(), Vector2i(576, 80), directory_error)
	_save_sprite("part_5", _part_5(), Vector2i(28, 28), directory_error)
	_save_sprite("core_5_closed", _core_5(false), Vector2i(36, 30), directory_error)
	_save_sprite("core_5_open", _core_5(true), Vector2i(36, 30), directory_error)
	quit()


func _body_4() -> Image:
	var image := _blank(576, 80)

	# 바깥 갈고리는 아래로 휘고, 그 안쪽 날개는 올라갔다가 중앙에서 다시 내려온다.
	_poly(image, [
		0, 12, 60, 5, 127, 0, 215, 0, 251, 4, 288, 3,
		288, 80, 270, 80, 254, 76, 238, 69, 212, 64, 185, 55,
		155, 52, 126, 45, 104, 45, 84, 49, 69, 56, 53, 59,
		49, 71, 27, 71, 26, 60, 14, 62, 5, 59, 14, 52, 0, 49,
	], JADE)
	_poly(image, [
		0, 15, 62, 8, 127, 2, 215, 2, 251, 7, 288, 6,
		288, 77, 271, 77, 255, 73, 239, 66, 213, 61, 186, 52,
		155, 49, 127, 42, 104, 42, 83, 46, 68, 53, 51, 56,
		46, 68, 30, 68, 28, 57, 16, 59, 11, 58, 20, 51, 0, 46,
	], DARK)
	_poly(image, [
		0, 17, 63, 10, 136, 4, 213, 4, 252, 10, 254, 29,
		222, 50, 189, 48, 157, 44, 126, 37, 88, 39, 55, 50,
		21, 55, 29, 46, 0, 41,
	], MID)
	_poly(image, [
		0, 19, 63, 12, 137, 6, 212, 6, 249, 12, 248, 28,
		220, 47, 190, 45, 158, 41, 126, 34, 88, 36, 54, 47,
		28, 51, 33, 45, 0, 39,
	], STEEL)
	_poly(image, [
		0, 23, 64, 15, 139, 9, 202, 9, 221, 15, 205, 34,
		169, 37, 129, 30, 88, 32, 52, 43, 35, 45, 38, 41, 0, 36,
	], TEAL)
	_poly(image, [
		0, 23, 64, 15, 139, 9, 202, 9, 217, 14,
		193, 13, 138, 13, 65, 19, 0, 26,
	], JADE)

	# 비스듬한 줄무늬가 장갑의 굽은 방향을 드러낸다.
	for x in [52, 80, 108, 136, 164]:
		_poly(image, [
			x, 18, x + 7, 17, x + 27, 32, x + 19, 34,
		], JADE)
		_poly(image, [
			x + 2, 18, x + 5, 18, x + 19, 29, x + 16, 29,
		], GREEN)
	_poly(image, [0, 34, 23, 36, 41, 40, 34, 43, 0, 38], MID)
	_poly(image, [17, 55, 36, 47, 56, 45, 49, 50, 23, 56], GREEN)

	# 중앙 머리의 단안 센서와 그 아래의 빈 코어 소켓.
	_poly(image, [
		209, 24, 228, 13, 253, 11, 269, 16, 288, 13,
		288, 62, 254, 63, 232, 55, 218, 43,
	], MID)
	_poly(image, [
		214, 25, 229, 16, 252, 14, 269, 19, 288, 16,
		288, 59, 254, 60, 234, 53, 221, 42,
	], STEEL)
	_poly(image, [220, 26, 237, 20, 258, 18, 252, 24, 228, 32], JADE)
	_poly(image, [224, 38, 241, 39, 255, 49, 244, 48], TEAL)
	_ellipse(image, Vector2(287.5, 34), Vector2(30, 12), TEAL)
	_ellipse(image, Vector2(287.5, 34), Vector2(27, 9), DARK)
	_ellipse(image, Vector2(287.5, 34), Vector2(20, 6), GREEN)
	_ellipse(image, Vector2(287.5, 33), Vector2(12, 4), MINT)
	_ellipse(image, Vector2(287.5, 34), Vector2(3, 5), DARK)
	_rect(image, 278, 31, 5, 1, LIME)

	_poly(image, [22, 45, 30, 41, 48, 41, 55, 49, 49, 57, 27, 57], JADE)
	_poly(image, [25, 46, 31, 44, 47, 44, 51, 49, 47, 55, 29, 55], STEEL)
	_rect(image, 31, 54, 14, 15, MID)
	_rect(image, 34, 55, 8, 12, DARK)
	_rect(image, 31, 55, 2, 9, EDGE)
	_rect(image, 29, 65, 18, 5, JADE)
	_rect(image, 32, 66, 12, 3, DARK)
	_rect(image, 34, 67, 8, 1, MINT)

	_ellipse(image, Vector2(287.5, 64.5), Vector2(22, 15), MID)
	_ellipse(image, Vector2(287.5, 65), Vector2(20, 13), TEAL)
	_ellipse(image, Vector2(287.5, 66), Vector2(16, 10), DARK)
	_rect(image, 268, 62, 2, 4, EDGE)
	_rect(image, 273, 54, 4, 1, GREEN)
	_rect(image, 275, 75, 4, 1, JADE)
	return _mirror_left(image)


func _body_5() -> Image:
	var image := _blank(576, 80)

	# 왕관 이빨, 포대 어깨, 아래쪽 장갑 턱을 하나의 실루엣으로 잇는다.
	_poly(image, [
		0, 18, 18, 18, 36, 7, 49, 17, 78, 17, 96, 6, 108, 17,
		151, 12, 169, 2, 182, 13, 213, 13, 235, 2, 247, 13,
		263, 13, 277, 0, 288, 0, 288, 80, 269, 80, 259, 77,
		244, 77, 233, 70, 223, 70, 217, 73, 196, 73, 185, 66,
		170, 66, 163, 69, 143, 69, 132, 62, 114, 62, 105, 65,
		87, 65, 76, 58, 62, 58, 56, 63, 52, 63, 50, 72,
		26, 72, 24, 63, 19, 63, 13, 57, 0, 55,
	], CRIMSON)
	_poly(image, [
		0, 21, 19, 21, 36, 11, 48, 20, 79, 20, 96, 10, 107, 20,
		153, 15, 169, 6, 181, 16, 214, 16, 235, 6, 246, 16,
		264, 16, 278, 3, 288, 3, 288, 77, 270, 77, 260, 74,
		245, 74, 234, 67, 222, 67, 216, 70, 197, 70, 186, 63,
		169, 63, 162, 66, 144, 66, 133, 59, 113, 59, 104, 62,
		88, 62, 77, 55, 61, 55, 55, 60, 49, 60, 47, 69,
		29, 69, 27, 60, 20, 60, 14, 54, 0, 52,
	], DARK)
	_poly(image, [
		0, 23, 22, 23, 36, 14, 48, 23, 80, 23, 96, 14, 106, 23,
		155, 18, 169, 10, 181, 19, 215, 19, 235, 10, 246, 19,
		265, 19, 280, 6, 288, 6, 288, 27, 260, 31, 216, 27,
		179, 29, 137, 27, 102, 32, 58, 28, 0, 34,
	], WINE)
	_poly(image, [
		0, 24, 22, 24, 36, 15, 48, 24, 80, 24, 96, 15, 106, 24,
		155, 19, 169, 11, 181, 20, 215, 20, 235, 11, 246, 20,
		265, 20, 280, 7, 288, 7, 288, 10, 281, 10, 266, 23,
		245, 23, 234, 15, 215, 23, 180, 23, 169, 15, 156, 22,
		106, 27, 96, 19, 81, 27, 47, 27, 36, 19, 23, 27, 0, 27,
	], BRONZE)
	_poly(image, [268, 18, 280, 7, 288, 7, 288, 10, 281, 10, 271, 19], GOLD)
	_poly(image, [215, 20, 235, 11, 242, 17, 237, 16, 234, 14, 221, 20], GOLD)

	# V자 이중 장갑을 중앙으로 갈수록 아래에 배치한다.
	_royal_plate(image, 67, 29)
	_royal_plate(image, 123, 34)
	_royal_plate(image, 179, 39)
	_poly(image, [210, 28, 246, 25, 264, 32, 288, 24, 288, 59, 243, 56, 221, 44], MID)
	_poly(image, [214, 30, 246, 28, 264, 35, 288, 27, 288, 56, 244, 53, 223, 42], STEEL)
	_poly(image, [224, 32, 245, 31, 264, 39, 288, 32, 288, 43, 265, 48, 244, 40], CRIMSON)
	_poly(image, [224, 32, 245, 31, 264, 39, 288, 32, 288, 35, 264, 42, 244, 34], RED)
	_poly(image, [236, 44, 255, 51, 273, 48, 264, 53, 247, 54], BRONZE)

	# 포대 어깨와 장갑 이음새가 총구 쪽으로 모인다.
	_poly(image, [0, 37, 18, 31, 56, 31, 74, 42, 66, 53, 53, 59, 21, 59, 0, 49], MID)
	_poly(image, [0, 40, 19, 34, 55, 34, 70, 43, 64, 51, 52, 56, 22, 56, 0, 47], STEEL)
	_poly(image, [6, 41, 20, 36, 54, 36, 62, 42, 53, 49, 23, 49], CRIMSON)
	_poly(image, [6, 41, 20, 36, 54, 36, 57, 38, 22, 38, 10, 43], RED)
	_poly(image, [19, 44, 29, 40, 47, 40, 57, 45, 53, 55, 48, 60, 28, 60, 22, 55], BRONZE)
	_poly(image, [23, 45, 30, 43, 46, 43, 53, 46, 50, 53, 46, 57, 29, 57, 25, 53], DARK)
	_rect(image, 30, 43, 16, 2, GOLD)
	_rect(image, 32, 47, 12, 2, RED)
	_rect(image, 35, 47, 6, 1, PINK)
	_rect(image, 28, 55, 20, 14, MID)
	_rect(image, 31, 55, 3, 10, EDGE)
	_rect(image, 38, 55, 7, 10, STEEL)
	_rect(image, 26, 65, 24, 6, BRONZE)
	_rect(image, 30, 66, 16, 4, DARK)
	_rect(image, 32, 67, 12, 1, GOLD)

	# 중앙 금 고리는 어두운 빈 받침을 두른다.
	_ellipse(image, Vector2(287.5, 64.5), Vector2(22, 15), BRONZE)
	_ellipse(image, Vector2(287.5, 64), Vector2(20, 13), GOLD)
	_ellipse(image, Vector2(287.5, 65), Vector2(18, 11), WINE)
	_ellipse(image, Vector2(287.5, 66), Vector2(16, 9), DARK)
	_rect(image, 275, 54, 5, 1, YELLOW)
	_rect(image, 269, 63, 2, 3, MID)
	_rect(image, 281, 76, 7, 1, BRONZE)
	return _mirror_left(image)


func _royal_plate(image: Image, x: int, y: int) -> void:
	_poly(image, [
		x, y + 7, x + 10, y, x + 45, y, x + 57, y + 7,
		x + 49, y + 20, x + 36, y + 29, x + 20, y + 27, x + 7, y + 18,
	], MID)
	_poly(image, [
		x + 3, y + 8, x + 11, y + 2, x + 44, y + 2, x + 53, y + 8,
		x + 47, y + 18, x + 36, y + 26, x + 21, y + 24, x + 9, y + 17,
	], STEEL)
	_poly(image, [
		x + 6, y + 8, x + 14, y + 4, x + 43, y + 4, x + 48, y + 8,
		x + 36, y + 18, x + 25, y + 17,
	], CRIMSON)
	_poly(image, [
		x + 6, y + 8, x + 14, y + 4, x + 43, y + 4,
		x + 46, y + 6, x + 15, y + 6, x + 10, y + 9,
	], RED)
	_poly(image, [
		x + 14, y + 15, x + 26, y + 20, x + 36, y + 21,
		x + 44, y + 16, x + 42, y + 20, x + 36, y + 24, x + 24, y + 22,
	], BRONZE)
	_rect(image, x + 33, y + 21, 4, 1, GOLD)
	_rect(image, x + 11, y + 9, 2, 2, EDGE)


func _part_4() -> Image:
	var image := _blank(28, 28)

	# 바깥으로 벌어진 팔 끝이 안쪽 위로 돌아오는 집게.
	_poly(image, [
		14, 8, 8, 8, 3, 11, 0, 16, 1, 22, 4, 26, 9, 28,
		12, 26, 11, 22, 8, 20, 9, 23, 7, 23, 5, 20, 5, 17, 14, 18,
	], JADE)
	_poly(image, [
		14, 10, 8, 10, 4, 12, 2, 16, 3, 21, 6, 25,
		9, 26, 11, 25, 8, 25, 5, 22, 4, 18, 6, 15, 14, 16,
	], DARK)
	_poly(image, [1, 16, 4, 12, 7, 11, 5, 15, 3, 17, 4, 22, 2, 20], GREEN)
	_ellipse(image, Vector2(13.5, 10), Vector2(9.5, 9), TEAL)
	_ellipse(image, Vector2(13.5, 10), Vector2(8, 7.5), MID)
	_ellipse(image, Vector2(13.5, 11), Vector2(7, 6), STEEL)
	_poly(image, [6, 8, 8, 5, 11, 3, 14, 3, 14, 5, 10, 6, 8, 8], GREEN)
	_ellipse(image, Vector2(13.5, 11), Vector2(6, 4), DARK)
	_ellipse(image, Vector2(13.5, 11), Vector2(4, 2.5), GREEN)
	_rect(image, 12, 10, 2, 2, LIME)
	return _mirror_left(image)


func _part_5() -> Image:
	var image := _blank(28, 28)

	# 위아래로 갈라진 포대 날개가 중앙 보석의 뒤에서 X자를 이룬다.
	_poly(image, [0, 2, 5, 1, 11, 6, 14, 8, 14, 16, 8, 15, 2, 9], BRONZE)
	_poly(image, [1, 3, 5, 3, 11, 8, 14, 9, 14, 14, 8, 13, 3, 8], STEEL)
	_poly(image, [1, 3, 5, 2, 10, 7, 8, 7, 4, 4, 2, 5], GOLD)
	_poly(image, [0, 24, 2, 19, 8, 14, 14, 13, 14, 21, 6, 27, 2, 27], BRONZE)
	_poly(image, [2, 24, 4, 20, 9, 16, 14, 15, 14, 19, 6, 25, 3, 26], STEEL)
	_poly(image, [2, 24, 4, 20, 7, 18, 7, 20, 5, 22, 4, 25], GOLD)
	_rect(image, 2, 6, 3, 2, DARK)
	_rect(image, 2, 24, 3, 2, DARK)

	_poly(image, [5, 11, 10, 6, 14, 5, 14, 23, 10, 22, 5, 17], WINE)
	_poly(image, [6, 12, 10, 8, 14, 7, 14, 21, 10, 20, 6, 16], MID)
	_poly(image, [7, 13, 11, 9, 14, 9, 14, 20, 11, 18, 7, 15], DARK)
	_poly(image, [8, 13, 12, 10, 14, 10, 14, 19, 11, 17, 8, 15], CRIMSON)
	_poly(image, [9, 13, 12, 11, 14, 11, 14, 17, 11, 16], RED)
	_rect(image, 12, 11, 2, 2, PINK)
	_rect(image, 12, 7, 2, 1, GOLD)
	_rect(image, 12, 20, 2, 1, BRONZE)
	return _mirror_left(image)


func _core_4(is_open: bool) -> Image:
	var image := _blank(36, 30)

	# 양 상태가 동일한 육각 틀과 볼트를 공유한다.
	_poly(image, [0, 9, 8, 0, 18, 0, 18, 30, 8, 30, 0, 21], JADE)
	_poly(image, [1, 10, 9, 1, 18, 1, 18, 29, 9, 29, 1, 20], STEEL)
	_poly(image, [2, 10, 9, 2, 18, 2, 18, 4, 10, 4, 3, 11], EDGE)
	_poly(image, [2, 20, 4, 20, 10, 26, 18, 26, 18, 28, 9, 28], MID)
	_rect(image, 3, 13, 2, 2, EDGE)
	_rect(image, 3, 17, 2, 2, EDGE)
	_ellipse(image, Vector2(17.5, 14.5), Vector2(13, 10.5), DARK)

	if is_open:
		_poly(image, [6, 14, 11, 7, 18, 6, 18, 24, 11, 22], TEAL)
		_poly(image, [7, 14, 12, 8, 18, 7, 18, 23, 12, 21], GREEN)
		_ellipse(image, Vector2(17.5, 14.5), Vector2(8.5, 7), MINT)
		_ellipse(image, Vector2(17.5, 14.5), Vector2(6, 5.5), LIME)
		_ellipse(image, Vector2(17.5, 14.5), Vector2(4.5, 4.3), YELLOW)
		_ellipse(image, Vector2(17.5, 14.5), Vector2(2.7, 2.9), WHITE)
		_poly(image, [5, 11, 8, 8, 10, 8, 8, 13, 8, 17, 10, 22, 8, 22, 5, 19], MID)
		_rect(image, 6, 12, 1, 3, EDGE)
	else:
		_poly(image, [6, 10, 11, 6, 18, 6, 18, 12, 15, 14, 12, 11, 9, 13], MID)
		_poly(image, [7, 10, 12, 7, 18, 7, 18, 8, 12, 8, 9, 11], EDGE)
		_poly(image, [6, 13, 10, 14, 12, 12, 15, 15, 12, 18, 9, 17, 6, 20], STEEL)
		_poly(image, [7, 20, 10, 18, 12, 19, 16, 16, 18, 18, 18, 24, 11, 24], MID)
		_poly(image, [9, 21, 12, 21, 16, 18, 17, 19, 13, 22, 10, 22], EDGE)
		_rect(image, 17, 12, 1, 5, JADE)
		_rect(image, 16, 14, 2, 1, MINT)
	return _mirror_left(image)


func _core_5(is_open: bool) -> Image:
	var image := _blank(36, 30)

	# 금테와 네 모서리 절삭면은 개폐에 관계없이 같은 자리에 둔다.
	_poly(image, [
		0, 11, 3, 7, 3, 5, 9, 0, 18, 0, 18, 30, 9, 30,
		3, 25, 3, 23, 0, 19,
	], WINE)
	_poly(image, [1, 11, 5, 6, 10, 1, 18, 1, 18, 29, 10, 29, 5, 24, 1, 19], BRONZE)
	_poly(image, [2, 11, 10, 2, 18, 2, 18, 5, 11, 5, 5, 12], GOLD)
	_poly(image, [2, 19, 5, 18, 11, 25, 18, 25, 18, 28, 10, 28], MID)
	_rect(image, 3, 13, 2, 4, STEEL)
	_rect(image, 3, 14, 1, 2, YELLOW)
	_ellipse(image, Vector2(17.5, 14.5), Vector2(12.5, 10.5), DARK)

	if is_open:
		_poly(image, [6, 14, 10, 9, 14, 6, 18, 5, 18, 25, 14, 24, 10, 21], CRIMSON)
		_poly(image, [7, 14, 13, 8, 18, 6, 18, 24, 13, 22], RED)
		_poly(image, [9, 14, 14, 9, 18, 8, 18, 22, 14, 21], PINK)
		_poly(image, [10, 14, 15, 10, 18, 9, 18, 21, 15, 20], GOLD)
		_ellipse(image, Vector2(17.5, 14.5), Vector2(5.6, 4.8), YELLOW)
		_ellipse(image, Vector2(17.5, 14.5), Vector2(3.1, 3.4), WHITE)
		_poly(image, [5, 12, 9, 8, 10, 9, 7, 14, 7, 16, 10, 21, 9, 22, 5, 18], MID)
		_rect(image, 6, 12, 1, 2, EDGE)
	else:
		_poly(image, [6, 12, 11, 7, 18, 6, 18, 12, 14, 14, 10, 11], MID)
		_poly(image, [8, 11, 12, 8, 18, 7, 18, 8, 13, 9, 10, 12], EDGE)
		_poly(image, [6, 13, 10, 12, 14, 15, 10, 18, 6, 17], STEEL)
		_poly(image, [6, 18, 10, 19, 14, 16, 18, 18, 18, 24, 11, 23], MID)
		_poly(image, [9, 20, 11, 20, 15, 17, 17, 18, 12, 22], EDGE)
		_rect(image, 16, 13, 2, 1, CRIMSON)
		_rect(image, 17, 14, 1, 3, RED)
		_rect(image, 17, 15, 1, 1, GOLD)
	return _mirror_left(image)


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


func _mirror_left(image: Image) -> Image:
	var width := image.get_width()
	for y in range(image.get_height()):
		for x in range(width >> 1):
			image.set_pixel(width - 1 - x, y, image.get_pixel(x, y))
	return image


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
	var palette := {}
	var opaque_count := 0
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
				continue
			if alpha != 255:
				return "partial alpha at (%d, %d)" % [x, y]

			var rgb: int = (pixels[offset] << 16) | (pixels[offset + 1] << 8) | pixels[offset + 2]
			palette[rgb] = true
			opaque_count += 2
			if first == -1:
				first = index

	if first == -1:
		return "empty image"
	if opaque_count == width * height:
		return "no transparent pixels"
	if palette.size() > 14:
		return "%d opaque colors, limit 14" % palette.size()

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

### 2. 그림마다 고른 방식

| 그림 | 방식 |
|---|---|
| `body_4` | 날개 끝을 아래로 감아 갈고리로 만들고, 사선 줄무늬를 날개 곡선을 따라 배치했다. 중앙의 넓고 낮은 단안 센서 아래에 어두운 소켓을 뒀다. |
| `part_4` | 둥근 단안 몸통 아래에서 벌어졌다가 안쪽 위로 굽는 집게 두 개를 뒀다. |
| `core_4_closed` | 육각 틀 안을 맞물린 강철판으로 덮고 중앙 틈에 민트색 빛을 넣었다. |
| `core_4_open` | 같은 육각 틀에 양쪽 덮개 끝을 남기고, 흰 중심에서 노랑과 연두를 거쳐 초록으로 이어지는 약점을 그렸다. |
| `body_5` | 왕관 이빨, 층을 이룬 V자 장갑, 양끝 대형 포대로 실루엣을 잡았다. 금색은 왕관 능선과 포대 테두리, 중앙 소켓의 고리에 집중했다. |
| `part_5` | 네 날개를 X자로 배치하고 금색 모서리와 어두운 총구를 넣었다. 중앙에는 각진 붉은 보석 눈을 뒀다. |
| `core_5_closed` | 모서리를 깎은 금테 안에 강철판을 맞물리고, 중앙 세로 틈에 붉은 빛과 작은 금색 점을 넣었다. |
| `core_5_open` | 같은 금테 안에 붉은 다각형 발광부를 드러냈다. 안쪽으로 갈수록 분홍, 금색, 연노랑, 흰색이 이어진다. |

### 3. 못 한 것 / 걱정되는 점

- **코드에 넣은 검사**는 크기, RGBA 좌우 일치, 투명 영역, 불투명 14색 제한, 8방향 연결이다. 그림마다 검사와 저장 결과를 따로 출력하도록 했다.
- **실제 화면·소리**는 확인하지 않았다.
- **확인하지 못한 것**은 Godot 파싱, PNG 저장, 검사 통과, 게임 내 배치다. 특히 보스 5의 왕관 끝이 상단 HUD에 가려지는 정도와 보스 4의 센서가 코어를 덮어 씌운 상태에서도 별개로 읽히는지는 게임 화면에서 확인이 필요하다.