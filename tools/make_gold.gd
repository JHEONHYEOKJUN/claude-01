extends SceneTree
## 적 그림의 색만 금색 계열로 바꾼 그림을 만든다(모양은 그대로). 아이템을 가진 적(금색 적)에 쓴다.
## 각 픽셀의 밝기를 금색 단계(어두운 갈색 → 금색 → 밝은 노랑)에 대응시키고, 투명도는 유지한다.
## 원본 그림이 바뀌면 다시 돌려도 된다(원본에서 만들어지는 파생 그림이라 일회 스크립트가 아니다).
##
## 예) godot --headless --path . --script res://tools/make_gold.gd -- res://art/sprites/enemies/a_straight.png ...
##     인자가 없으면 res://art/sprites/enemies/ 안의 _gold가 아닌 png를 모두 처리한다.

const RAMP := [
	Color("#4A2A0A"),  # 가장 어두움(외곽선)
	Color("#8A5A12"),
	Color("#C9921E"),
	Color("#F2C230"),  # 금색 주색
	Color("#FFE57A"),
	Color("#FFF8D0"),  # 가장 밝음
]
const DIR := "res://art/sprites/enemies"


func _initialize() -> void:
	var paths: Array[String] = []
	for a in OS.get_cmdline_user_args():
		paths.append(a)
	if paths.is_empty():
		for f in DirAccess.get_files_at(ProjectSettings.globalize_path(DIR)):
			if f.ends_with(".png") and not f.ends_with("_gold.png"):
				paths.append(DIR + "/" + f)
	for p in paths:
		_make(p)
	quit()


func _make(src_path: String) -> void:
	var img := Image.load_from_file(ProjectSettings.globalize_path(src_path))
	if img == null or img.is_empty():
		print("GOLD_FAIL ", src_path)
		return
	img.convert(Image.FORMAT_RGBA8)
	# 그림 안 밝기 범위를 단계 전체에 펼친다(그림마다 명암 단계가 살아 있게).
	var lo := 1.0
	var hi := 0.0
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.0:
				lo = minf(lo, c.get_luminance())
				hi = maxf(hi, c.get_luminance())
	var span := maxf(hi - lo, 0.001)
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a <= 0.0:
				continue
			var t := (c.get_luminance() - lo) / span
			var i := clampi(int(round(t * (RAMP.size() - 1))), 0, RAMP.size() - 1)
			var g: Color = RAMP[i]
			img.set_pixel(x, y, Color(g.r, g.g, g.b, c.a))
	var out := src_path.get_basename() + "_gold.png"
	var err := img.save_png(ProjectSettings.globalize_path(out))
	print("GOLD_OK " if err == OK else "GOLD_FAIL ", out)
