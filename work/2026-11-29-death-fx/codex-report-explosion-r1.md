결과: 못 돌림

```gdscript
extends SceneTree

const FRAME_SIZE: int = 24
const FRAME_COUNT: int = 6
const CENTER: Vector2i = Vector2i(12, 12)
const OUTPUT_DIR: String = "res://art/fx"
const OUTPUT_FILE: String = "res://art/fx/explosion.png"

const WHITE: Color = Color("#FFFFFF")
const PALE_YELLOW: Color = Color("#FFF2A8")
const YELLOW: Color = Color("#FFD23F")
const ORANGE: Color = Color("#FF8A2A")
const RED: Color = Color("#E0402A")
const DARK_RED: Color = Color("#8A2A2A")
const SMOKE: Color = Color("#5A5A6A")
const FAINT_SMOKE: Color = Color("#3A3A48")


func _initialize() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 572917

	var image: Image = Image.create(
		FRAME_SIZE * FRAME_COUNT, FRAME_SIZE, false, Image.FORMAT_RGBA8
	)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))

	var phase: float = rng.randf_range(0.0, TAU)
	_paint_fireball(image, 0, 2.9, 0.35, phase, [PALE_YELLOW, WHITE], [0.63])
	_paint_fireball(
		image, 1, 5.8, 0.56, phase,
		[ORANGE, YELLOW, PALE_YELLOW, WHITE], [0.76, 0.54, 0.30]
	)
	_paint_fireball(
		image, 2, 8.7, 1.08, phase,
		[RED, ORANGE, YELLOW, PALE_YELLOW], [0.81, 0.56, 0.28]
	)
	_paint_debris(image, rng)

	var dir_error: Error = DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(OUTPUT_DIR)
	)
	if dir_error != OK:
		print("FX_FAIL mkdir ", error_string(dir_error))
		quit(1)
		return

	var save_error: Error = image.save_png(ProjectSettings.globalize_path(OUTPUT_FILE))
	if save_error != OK:
		print("FX_FAIL save_png ", error_string(save_error))
		quit(1)
		return

	print("FX_OK ", OUTPUT_FILE)
	quit()


func _paint_fireball(
	image: Image,
	frame: int,
	radius: float,
	roughness: float,
	phase: float,
	colors: Array[Color],
	band_limits: Array[float]
) -> void:
	for y in range(FRAME_SIZE):
		for x in range(FRAME_SIZE):
			var offset: Vector2 = Vector2(Vector2i(x, y) - CENTER)
			var angle: float = offset.angle()
			var edge: float = radius + roughness * (
				sin(angle * 5.0 + phase) + 0.45 * sin(angle * 9.0 - phase)
			)
			var distance_ratio: float = offset.length() / edge
			if distance_ratio > 1.0:
				continue

			var band: int = 0
			for limit in band_limits:
				if distance_ratio <= limit:
					band += 1
			_put_pixel(image, frame, Vector2i(x, y), colors[band])


func _paint_debris(image: Image, rng: RandomNumberGenerator) -> void:
	for index in range(8):
		var angle: float = TAU * float(index) / 8.0 + rng.randf_range(-0.15, 0.15)
		var outward: Vector2 = Vector2.from_angle(angle)
		var tangent: Vector2 = outward.orthogonal()
		var radius: float = rng.randf_range(5.8, 7.5)
		var chunk: Vector2i = CENTER + Vector2i((outward * radius).round())

		# Keep a transparent center and break the silhouette into separate chunks.
		_put_pixel(image, 3, chunk, ORANGE)
		_put_pixel(image, 3, chunk + Vector2i(outward.round()), RED)
		_put_pixel(image, 3, chunk + Vector2i(tangent.round()), RED)
		if index % 3 != 1:
			_put_pixel(image, 3, chunk - Vector2i(tangent.round()), ORANGE)
		if index % 3 == 0:
			_put_pixel(
				image, 3, CENTER + Vector2i((outward * (radius + 2.8)).round()), RED
			)

		if index == 2 or index == 5:
			continue

		var cooling_chunk: Vector2i = CENTER + Vector2i((outward * (radius + 1.7)).round())
		if index % 2 == 0:
			_put_pixel(image, 4, cooling_chunk, DARK_RED)
			_put_pixel(image, 4, cooling_chunk - Vector2i(tangent.round()), SMOKE)
		else:
			_put_pixel(image, 4, cooling_chunk, SMOKE)
		if index == 1 or index == 4:
			_put_pixel(image, 4, cooling_chunk + Vector2i(outward.round()), ORANGE)

		if index == 0 or index == 3 or index == 6:
			var smoke: Vector2i = CENTER + Vector2i((outward * (radius + 3.0)).round())
			_put_pixel(image, 5, smoke, FAINT_SMOKE)
			if index == 3:
				_put_pixel(image, 5, smoke + Vector2i(tangent.round()), FAINT_SMOKE)


func _put_pixel(image: Image, frame: int, pixel: Vector2i, color: Color) -> void:
	if pixel.x < 0 or pixel.x >= FRAME_SIZE or pixel.y < 0 or pixel.y >= FRAME_SIZE:
		return
	image.set_pixel(frame * FRAME_SIZE + pixel.x, pixel.y, color)
```

### 장면별 구성

1. **섬광** — 중심 `(12, 12)`에 지름 약 6px의 흰 섬광을 그리고 연노랑으로 테두리를 둘렀다.
2. **팽창** — 지름 약 12px로 키우고 흰 중심에서 연노랑, 노랑, 주황 순서로 색을 끊었다.
3. **최대 폭발** — 지름 약 18px의 불덩이다. 빨간 외곽선의 반지름을 각도에 따라 흔들어 가장자리를 울퉁불퉁하게 했다.
4. **파편** — 중심을 비우고 주황·빨강 조각을 여덟 방향으로 흩었다. 조각마다 거리와 모양이 조금씩 다르다.
5. **잔불** — 남은 조각을 바깥으로 더 밀면서 어두운 빨강과 회색으로 식혔다. 두 곳에 주황 불씨를 남겼다.
6. **연기** — 앞 장면에서 이어지는 세 위치에 낮은 대비의 회색 픽셀 네 개를 남겼다.

### 확인하지 못한 것

Godot 실행, PNG 저장, 게임 화면의 Nearest 확대 재생은 확인하지 못했다. 마지막 장면의 `#3A3A48` 연기가 어두운 배경에서 얼마나 보이는지는 실제 재생에서 확인할 부분이다.