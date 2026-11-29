extends SceneTree
## 픽셀아트 그림 검사(Codex 결과 검증용). 그림마다 한 줄씩 결과를 낸다.
##   크기(기대값과 같은지), 좌우 대칭, 한 덩어리(8방향 연결), 외딴 점(잡티) 수, 쓴 색 수(투명 제외)
##
## 예) godot --headless --path . --script res://tools/sprite_check.gd -- <png>=<폭>x<높이> [<png>=<폭>x<높이> ...]
## 출력: "CHECK_OK <경로> ..." 또는 "CHECK_FAIL <경로> <이유들>"


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		var parts := arg.split("=")
		var path := parts[0]
		var want := Vector2i.ZERO
		if parts.size() > 1:
			var wh := parts[1].split("x")
			want = Vector2i(int(wh[0]), int(wh[1]))
		_check(path, want)
	quit()


func _check(path: String, want: Vector2i) -> void:
	var abs_path := ProjectSettings.globalize_path(path) if path.begins_with("res://") else path
	var img := Image.load_from_file(abs_path)
	if img == null or img.is_empty():
		print("CHECK_FAIL ", path, " 파일 없음")
		return
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	var problems := PackedStringArray()
	if want != Vector2i.ZERO and Vector2i(w, h) != want:
		problems.append("크기 %dx%d(기대 %dx%d)" % [w, h, want.x, want.y])

	var asym := 0
	var colors := {}
	for y in h:
		for x in w:
			var c := img.get_pixel(x, y)
			if c.a > 0.0:
				colors[c.to_html()] = true
			if x < w / 2 and c != img.get_pixel(w - 1 - x, y):
				asym += 1
	if asym > 0:
		problems.append("비대칭 %d칸" % asym)

	var comps := _components(img)
	var specks := 0
	for a in comps:
		if a <= 2:
			specks += 1
	if comps.size() != 1:
		problems.append("덩어리 %d개(크기 %s)" % [comps.size(), str(comps)])
	if specks > 0:
		problems.append("외딴 점 %d개" % specks)

	var info := "%dx%d 색 %d개 덩어리 %d" % [w, h, colors.size(), comps.size()]
	if problems.is_empty():
		print("CHECK_OK ", path, " ", info)
	else:
		print("CHECK_FAIL ", path, " ", info, " | ", ", ".join(problems))


## 불투명 픽셀의 8방향 연결 덩어리 크기 목록
func _components(img: Image) -> Array:
	var w := img.get_width()
	var h := img.get_height()
	var seen := PackedByteArray()
	seen.resize(w * h)
	var sizes := []
	for i in w * h:
		if seen[i] == 1 or img.get_pixel(i % w, i / w).a <= 0.0:
			continue
		var stack := PackedInt32Array([i])
		seen[i] = 1
		var n := 0
		while not stack.is_empty():
			var idx := stack[stack.size() - 1]
			stack.remove_at(stack.size() - 1)
			n += 1
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					var nx := idx % w + dx
					var ny := idx / w + dy
					if nx < 0 or ny < 0 or nx >= w or ny >= h:
						continue
					var j := ny * w + nx
					if seen[j] == 0 and img.get_pixel(nx, ny).a > 0.0:
						seen[j] = 1
						stack.append(j)
		sizes.append(n)
	return sizes
