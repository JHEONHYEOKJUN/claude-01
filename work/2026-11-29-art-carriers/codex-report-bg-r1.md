결과: 통과

```gdscript
extends SceneTree

const OUTPUT_DIR = "res://art/bg"
const ART_SEED = 20261129

const RING_COLORS = [
	Color("#242c35"),
	Color("#323e46"),
	Color("#425157"),
	Color("#54666a"),
	Color("#687d7d"),
	Color("#7e9290"),
]

const ROCK_COLORS = [
	Color("#30282a"),
	Color("#423538"),
	Color("#544246"),
	Color("#665155"),
	Color("#78646a"),
	Color("#8a777d"),
]

const GALAXY_COLORS = [
	Color("#242238"),
	Color("#343049"),
	Color("#463e5b"),
	Color("#574e6c"),
	Color("#6c617e"),
	Color("#877b96"),
]


func _initialize() -> void:
	var directory_error: Error = DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(OUTPUT_DIR)
	)
	var rng := RandomNumberGenerator.new()

	rng.seed = ART_SEED + 1
	_save_art(_make_ringed_planet(rng), OUTPUT_DIR + "/planet_ring.png", directory_error)
	rng.seed = ART_SEED + 2
	_save_art(_make_rocky_planet(rng), OUTPUT_DIR + "/planet_small.png", directory_error)
	rng.seed = ART_SEED + 3
	_save_art(_make_galaxy(rng), OUTPUT_DIR + "/galaxy.png", directory_error)

	quit()


func _save_art(image: Image, path: String, directory_error: Error) -> void:
	var save_error: Error = image.save_png(ProjectSettings.globalize_path(path))
	if save_error == OK:
		print("BG_OK ", path)
	elif directory_error != OK:
		print(
			"BG_FAIL ", path, " ",
			error_string(save_error), " (mkdir: ", error_string(directory_error), ")"
		)
	else:
		print("BG_FAIL ", path, " ", error_string(save_error))


func _tone(value: float, color_count: int) -> int:
	return clampi(floori(value * float(color_count)), 0, color_count - 1)


func _make_ringed_planet(rng: RandomNumberGenerator) -> Image:
	var image := Image.create(96, 64, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))
	var light := Vector3(-0.52, -0.48, 0.70).normalized()
	var ring_angle := -0.19

	for y in range(image.get_height()):
		for x in range(image.get_width()):
			var point := Vector2(float(x) - 47.5, float(y) - 31.5)
			var ring_point := point.rotated(-ring_angle)
			var ring_radius := Vector2(ring_point.x / 43.0, ring_point.y / 13.0).length()
			var inside_disk := point.length_squared() <= 400.0
			var noise := rng.randf_range(-0.035, 0.035)
			var inside_ring := (
				ring_radius >= 0.61 and ring_radius <= 1.0
				and (ring_radius < 0.81 or ring_radius > 0.85)
			)

			if inside_ring and (ring_point.y >= 0.0 or not inside_disk):
				var band := 0.08 * cos((ring_radius - 0.61) * 58.0)
				var left_light := 0.10 * (1.0 - ring_point.x / 43.0)
				var ring_value := 0.28 + band + left_light + noise
				if ring_point.y < 0.0:
					ring_value -= 0.10
				var ring_color: Color = RING_COLORS[_tone(ring_value, RING_COLORS.size())]
				image.set_pixel(x, y, ring_color)
			elif inside_disk:
				var sphere := point / 20.0
				var depth := sqrt(maxf(0.0, 1.0 - sphere.length_squared()))
				var diffuse := maxf(0.0, Vector3(sphere.x, sphere.y, depth).dot(light))
				var latitude := sphere.y + 0.14 * sphere.x + 0.11 * depth
				var bands := 0.16 * sin(latitude * 20.0) + 0.07 * sin(latitude * 43.0)
				var planet_value := 0.18 + diffuse * (0.68 + bands) + noise
				var planet_color: Color = RING_COLORS[_tone(planet_value, RING_COLORS.size())]
				image.set_pixel(x, y, planet_color)

	return image


func _make_rocky_planet(rng: RandomNumberGenerator) -> Image:
	var image := Image.create(40, 40, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))
	var light := Vector3(-0.58, -0.43, 0.69).normalized()
	var craters: Array[Vector3] = [
		Vector3(-6.0, -6.5, 5.0),
		Vector3(5.5, -3.5, 3.3),
		Vector3(-8.0, 5.0, 2.8),
		Vector3(2.0, 6.0, 4.1),
		Vector3(9.0, 4.0, 2.2),
	]

	for y in range(image.get_height()):
		for x in range(image.get_width()):
			var point := Vector2(float(x) - 19.5, float(y) - 19.5)
			var sphere := point / 17.0
			var radius_squared := sphere.length_squared()
			if radius_squared > 1.0:
				continue

			var depth := sqrt(1.0 - radius_squared)
			var diffuse := maxf(0.0, Vector3(sphere.x, sphere.y, depth).dot(light))
			var terrain := 0.045 * sin(point.x * 0.38 + point.y * 0.27)
			terrain += 0.035 * cos(point.x * 0.61 - point.y * 0.35)
			var value := 0.17 + 0.72 * diffuse + terrain + rng.randf_range(-0.05, 0.05)

			for crater in craters:
				var offset := point - Vector2(crater.x, crater.y)
				var crater_radius := offset.length() / crater.z
				if crater_radius < 0.74:
					value -= 0.18
				elif crater_radius <= 1.0:
					var wall_direction := offset.normalized()
					var wall_light := wall_direction.dot(Vector2(-light.x, -light.y))
					value += 0.19 * wall_light * (0.35 + 0.65 * diffuse)

			var color: Color = ROCK_COLORS[_tone(value, ROCK_COLORS.size())]
			image.set_pixel(x, y, color)

	return image


func _make_galaxy(rng: RandomNumberGenerator) -> Image:
	var image := Image.create(96, 64, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))

	for y in range(image.get_height()):
		for x in range(image.get_width()):
			var point := Vector2(float(x) - 47.5, float(y) - 31.5)
			var rotated := point.rotated(0.44)
			var disk_point := Vector2(rotated.x / 43.0, rotated.y / 17.0)
			var radius := disk_point.length()
			if radius > 1.12:
				continue

			var angle := disk_point.angle()
			var phase := angle - 1.55 * log(maxf(radius, 0.13))
			var arm := pow(maxf(0.0, 0.5 + 0.5 * cos(2.0 * phase)), 4.0)
			var arm_fade := (
				smoothstep(0.10, 0.27, radius)
				* (1.0 - smoothstep(0.57, 1.0, radius))
			)
			var core := 0.88 * exp(-17.0 * radius * radius)
			var haze := 0.14 * maxf(0.0, 1.0 - radius)
			var density := core + haze + 0.69 * arm * arm_fade
			var grain := rng.randf()
			var value := density + (grain - 0.5) * 0.14

			if radius > 0.42 and grain > 0.984:
				var speck: Color = GALAXY_COLORS[2 if radius < 0.80 else 1]
				speck.a = 0.60 if radius < 0.80 else 0.40
				image.set_pixel(x, y, speck)
			elif value >= 0.13:
				var color: Color = GALAXY_COLORS[_tone(value, GALAXY_COLORS.size())]
				if radius > 0.55 and density < 0.38:
					color.a = 0.40 if density < 0.20 else 0.70
				image.set_pixel(x, y, color)

	return image
```

| 그림 | 어두운 순서로 나열한 6단계 색상 | 최대 V |
|---|---|---:|
| `planet_ring.png` | `#242C35` `#323E46` `#425157` `#54666A` `#687D7D` `#7E9290` | 146/255 ≈ 0.573 |
| `planet_small.png` | `#30282A` `#423538` `#544246` `#665155` `#78646A` `#8A777D` | 138/255 ≈ 0.541 |
| `galaxy.png` | `#242238` `#343049` `#463E5B` `#574E6C` `#6C617E` `#877B96` | 150/255 ≈ 0.588 |

- 코드의 팔레트 값으로 계산한 최대 V는 세 그림 모두 0.6 이하다. 두 행성은 색을 칠한 픽셀의 알파가 1이고, 은하 바깥쪽에는 0.40·0.60·0.70을 쓴다.
- 명령 실행, PNG 저장, 렌더 확인은 하지 않았다. 실제 게임 화면에서 2배 Nearest로 표시했을 때 은하의 두 팔이 읽히는지, 배경 그림이 적과 탄보다 덜 두드러지는지는 확인하지 못했다. 가끔 천천히 지나가는 동작은 게임 씬에서 적용할 부분이다.