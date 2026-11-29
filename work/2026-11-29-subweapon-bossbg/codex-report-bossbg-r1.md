결과: 못 돌림

## 1. GDScript 전체

```gdscript
extends SceneTree

const WIDTH: int = 288
const HEIGHT: int = 162
const FOLDER: String = "res://art/bg"
const SEED: int = 291129
const BASE: Color = Color("#121421")


func _initialize() -> void:
	var folder_error: Error = DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("res://art/bg")
	)

	for boss in range(1, 6):
		var path: String = "%s/boss_bg_%d.png" % [FOLDER, boss]
		if folder_error != OK:
			print("BG_FAIL ", path, " ", error_string(folder_error))
			continue

		var image: Image = _make_background(boss)
		if image == null or image.is_empty():
			print("BG_FAIL ", path, " 이미지 생성 실패")
			continue

		var save_error: Error = image.save_png(ProjectSettings.globalize_path(path))
		if save_error == OK:
			print("BG_OK ", path)
		else:
			print("BG_FAIL ", path, " ", error_string(save_error))

	quit()


func _make_background(boss: int) -> Image:
	# 각 그림의 난수열을 독립적으로 고정한다.
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED + boss

	var noise := FastNoiseLite.new()
	noise.seed = rng.randi_range(1, 2147483647)
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.018
	noise.fractal_type = FastNoiseLite.FRACTAL_NONE

	var palette: PackedColorArray = _palette(boss)
	var image: Image = Image.create_empty(WIDTH, HEIGHT, false, Image.FORMAT_RGB8)
	if image == null or image.is_empty():
		return image

	for py in range(HEIGHT):
		var y: float = (float(py) + 0.5) / float(HEIGHT) * 2.0 - 1.0
		for px in range(WIDTH):
			var x: float = (float(px) + 0.5) / float(WIDTH) * 2.0 - 1.0
			var wide_noise: float = noise.get_noise_2d(float(px), float(py))
			var fine_noise: float = noise.get_noise_2d(
				float(px) * 2.6 + 317.0, float(py) * 2.6 - 109.0
			)
			var cloud: float = wide_noise * 0.75 + fine_noise * 0.25
			var tone: float = _tone(boss, x, y, wide_noise, cloud)

			# 단계 경계에서만 두 색이 교차하도록 약한 체크 디더링을 쓴다.
			var dither: float = -0.16 if ((px + py) & 1) == 0 else 0.16
			var top: int = palette.size() - 1
			var index: int = clampi(
				floori(clampf(tone, 0.0, 1.0) * float(top) + 0.5 + dither),
				0, top
			)
			image.set_pixel(px, py, palette[index])

	return image


func _palette(boss: int) -> PackedColorArray:
	match boss:
		1:
			return PackedColorArray([
				BASE, Color("#1C1524"), Color("#281728"), Color("#361A2A"),
				Color("#3F1D2D"), Color("#542330"), Color("#662B36"),
			])
		2:
			return PackedColorArray([
				BASE, Color("#1C1720"), Color("#281B20"), Color("#34211F"),
				Color("#3F2A20"), Color("#583723"), Color("#704626"),
			])
		3:
			return PackedColorArray([
				Color("#0B0D16"), Color("#10121D"), BASE, Color("#201B33"),
				Color("#2C2240"), Color("#3C2C54"), Color("#52396A"),
			])
		4:
			return PackedColorArray([
				BASE, Color("#141D24"), Color("#172825"), Color("#19362E"),
				Color("#1D3F34"), Color("#285541"), Color("#32684D"),
			])
		_:
			return PackedColorArray([
				Color("#080910"), BASE, Color("#221521"), Color("#341924"),
				Color("#3F2029"), Color("#582431"), Color("#5E4227"),
				Color("#72512C"),
			])


func _tone(boss: int, x: float, y: float, wide_noise: float, cloud: float) -> float:
	match boss:
		1:
			# 서로 비스듬히 겹치는 성운으로 중심부에만 붉은 층을 만든다.
			var diagonal: float = y + x * 0.30
			var haze: float = exp(-2.3 * x * x - 3.2 * diagonal * diagonal)
			var knot_y: float = y + 0.10 - 0.29 * x
			var knot: float = exp(-14.0 * x * x - 21.0 * knot_y * knot_y)
			return 0.04 + haze * (0.64 + 0.24 * cloud) + 0.25 * knot

		2:
			# 반지름에 따라 각도를 감아 넓은 가스 띠 두 갈래를 만든다.
			var sx: float = x + 0.18
			var sy: float = (y - 0.02) * 1.13
			var radius: float = sqrt(sx * sx + sy * sy)
			var angle: float = atan2(sy, sx)
			var spiral: float = 0.5 + 0.5 * cos(
				2.0 * angle + 8.6 * radius + 1.7 * wide_noise
			)
			var taper: float = smoothstep(0.04, 0.21, radius)
			var envelope: float = taper * exp(-1.75 * radius * radius)
			return 0.10 + envelope * (
				0.27 + 0.61 * spiral * spiral + 0.14 * cloud
			)

		3:
			return _station_tone(x, y, cloud)

		4:
			# 녹색 쪽 팔레트로 폭과 높이가 다른 수평 오로라 띠를 그린다.
			var crest: float = -0.16 + 0.20 * sin(2.9 * x + 0.4)
			crest += 0.07 * sin(6.3 * x) + 0.095 * wide_noise
			var offset: float = y - crest
			var ridge: float = exp(-95.0 * offset * offset)
			var tail_offset: float = offset + 0.15
			var curtain: float = exp(-23.0 * tail_offset * tail_offset)
			var lower: float = y - 0.43 - 0.10 * sin(3.7 * x - 0.8)
			var echo: float = exp(-105.0 * lower * lower)
			var fade: float = exp(-0.93 * x * x)
			return 0.08 + fade * (
				0.67 * ridge + 0.22 * curtain + 0.29 * echo + 0.12 * cloud
			)

		_:
			return _black_hole_tone(x, y, wide_noise, cloud)


func _station_tone(x: float, y: float, cloud: float) -> float:
	var haze_y: float = y + 0.20 * x + 0.18
	var haze: float = exp(-1.75 * x * x - 2.7 * haze_y * haze_y)
	var knot_x: float = x + 0.43
	var knot_y: float = y + 0.37
	var knot: float = exp(-19.0 * knot_x * knot_x - 27.0 * knot_y * knot_y)
	var nebula: float = 0.36 + haze * (0.38 + 0.18 * cloud) + 0.23 * knot

	# 오른쪽 위에 기울어진 도킹 링과 중심 허브를 둔다.
	var dx: float = x - 0.32
	var dy: float = (y + 0.26) * float(HEIGHT) / float(WIDTH)
	var u: float = 0.966 * dx - 0.259 * dy
	var v: float = 0.259 * dx + 0.966 * dy
	var outer: float = (u / 0.43) * (u / 0.43) + (v / 0.131) * (v / 0.131)
	var inner: float = (u / 0.355) * (u / 0.355) + (v / 0.086) * (v / 0.086)
	var ring: bool = outer <= 1.0 and inner >= 1.0
	var bridge: bool = absf(u) < 0.39 and absf(v) < 0.020
	var mast: bool = absf(u) < 0.026 and v > -0.208 and v < 0.154
	var hub: bool = absf(u) / 0.105 + absf(v) / 0.116 < 1.0

	if hub or mast:
		return 0.035
	if ring or bridge:
		return 0.17 if v < -0.035 else 0.035
	return nebula


func _black_hole_tone(x: float, y: float, wide_noise: float, cloud: float) -> float:
	# 화면 픽셀 비율을 보정해 검은 중심과 금빛 고리를 원형으로 그린다.
	var dx: float = x - 0.05
	var dy: float = (y + 0.11) * float(HEIGHT) / float(WIDTH)
	var radius: float = sqrt(dx * dx + dy * dy)
	if radius < 0.179:
		return 0.0

	var angle: float = atan2(dy, dx)
	var orbit: float = 0.205 + 0.005 * wide_noise
	var ring_offset: float = (radius - orbit) / 0.020
	var ring: float = exp(-ring_offset * ring_offset)
	var arc: float = 0.5 + 0.5 * cos(angle + 1.18)
	var gold: float = 0.86 + 0.14 * arc

	# 붉은 성운의 바깥 띠는 원과 다른 각도로 화면을 가로지른다.
	var belt_y: float = y + 0.11 + 0.42 * dx
	var belt: float = exp(-2.2 * dx * dx - 4.1 * belt_y * belt_y)
	var exterior: float = smoothstep(0.177, 0.29, radius)
	var red: float = 0.16 + exterior * belt * (0.52 + 0.14 * cloud)
	return lerpf(red, gold, ring)
```

## 2. 그림별 구성과 최대 팔레트 색

| 그림 | 구성 | 최대 팔레트 색과 V |
|---|---|---|
| `boss_bg_1.png` | 비스듬히 겹친 붉은 성운 두 층을 중앙에 모으고 가장자리를 남색 바탕으로 어둡게 처리 | `#662B36` · 0.400 |
| `boss_bg_2.png` | 반지름에 따라 감기는 주황·갈색 가스 띠 두 갈래. 중심과 바깥에서 띠가 옅어짐 | `#704626` · 0.439 |
| `boss_bg_3.png` | 보라 성운 앞 오른쪽 위에 기울어진 도킹 링, 가로 연결부, 중심 허브의 어두운 실루엣 | `#52396A` · 0.416 |
| `boss_bg_4.png` | 녹색에 가까운 청록 능선과 얇은 아래쪽 띠가 좌우로 흐르는 오로라 | `#32684D` · 0.408 |
| `boss_bg_5.png` | 붉은 성운 위 검은 원반을 두르고 한쪽이 조금 더 밝아지는 가는 금빛 고리 | `#72512C` · 0.447 |

## 3. 못 한 것 / 걱정되는 점

- **코드로 확인한 것** — 팔레트의 RGB 최댓값으로 계산한 V 상한은 `114/255 ≈ 0.447`이다. 7~8색 팔레트와 불투명 RGB8 형식을 썼고, 별 점은 생성하지 않는다.
- **확인하지 못한 것** — Godot 파싱·실행, PNG 저장, 실제 출력에서 V 0.25 이하 픽셀의 비율은 확인하지 못했다.
- **실제 화면에서 확인하지 못한 것** — 4배 Nearest 확대 화면에서 탄과 아이템이 충분히 잘 보이는지, 특히 2번 소용돌이와 5번 금빛 고리 위에서 주황 탄이 또렷한지는 확인하지 못했다.