extends SceneTree
## 그림에서 셀 수 있는 결함을 센다(아트 루프용). 사람 판단을 대신하지 않는다.
##   specks    잡티: 아주 작은 외딴 점 (면적 <= speck-max 픽셀)
##   fragments 끊긴 선 조각: 선이 끊겨 생긴 짧은 조각으로 보이는 작은 덩어리 (speck-max < 면적 <= frag-max)
##   components 전체 덩어리 수 / ink_ratio 그림이 칠해진 비율
## 배경은 투명이면 알파로, 아니면 네 모서리에서 가장 흔한 색으로 판단한다.
##
## 예) godot --headless --path . --script res://tools/art_metrics.gd -- --image art/x.png [--speck-max 6] [--frag-max 60] [--threshold 0.15]
## 출력: "METRICS_JSON {...}" 한 줄

func _initialize() -> void:
	var args := _parse(OS.get_cmdline_user_args())
	var path: String = args.get("image", "")
	if path == "":
		print("METRICS_FAIL --image 필요")
		quit(2)
		return
	if not path.is_absolute_path() and not path.begins_with("res://"):
		path = ProjectSettings.globalize_path("res://").path_join(path)
	var speck_max := int(args.get("speck-max", "6"))
	var frag_max := int(args.get("frag-max", "60"))
	var threshold := float(args.get("threshold", "0.15"))

	var img := Image.load_from_file(path)
	if img == null or img.is_empty():
		print("METRICS_FAIL 이미지를 열 수 없음: ", path)
		quit(2)
		return
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()

	# 배경 판단
	var corners := [img.get_pixel(0, 0), img.get_pixel(w - 1, 0), img.get_pixel(0, h - 1), img.get_pixel(w - 1, h - 1)]
	var transparent_bg := false
	for c in corners:
		if c.a < 0.5:
			transparent_bg = true
	var bg: Color = corners[0]
	var best_count := 0
	for c in corners:
		var n := 0
		for d in corners:
			if _dist(c, d) < 0.02:
				n += 1
		if n > best_count:
			best_count = n
			bg = c

	# 잉크(그림) 마스크
	var ink := PackedByteArray()
	ink.resize(w * h)
	var ink_count := 0
	for y in h:
		for x in w:
			var p := img.get_pixel(x, y)
			var is_ink := p.a >= 0.5 if transparent_bg else (p.a >= 0.5 and _dist(p, bg) > threshold)
			if is_ink:
				ink[y * w + x] = 1
				ink_count += 1

	# 8방향 연결 덩어리
	var seen := PackedByteArray()
	seen.resize(w * h)
	var specks := 0
	var fragments := 0
	var components := 0
	var stack := PackedInt32Array()
	for i in w * h:
		if ink[i] == 0 or seen[i] == 1:
			continue
		components += 1
		var area := 0
		stack.clear()
		stack.append(i)
		seen[i] = 1
		while not stack.is_empty():
			var idx := stack[stack.size() - 1]
			stack.remove_at(stack.size() - 1)
			area += 1
			var cx := idx % w
			var cy := idx / w
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					var nx := cx + dx
					var ny := cy + dy
					if nx < 0 or ny < 0 or nx >= w or ny >= h:
						continue
					var j := ny * w + nx
					if ink[j] == 1 and seen[j] == 0:
						seen[j] = 1
						stack.append(j)
		if area <= speck_max:
			specks += 1
		elif area <= frag_max:
			fragments += 1

	var result := {
		"image": path, "width": w, "height": h,
		"specks": specks, "fragments": fragments, "components": components,
		"ink_ratio": float(ink_count) / (w * h),
		"params": {"speck_max": speck_max, "frag_max": frag_max, "threshold": threshold, "transparent_bg": transparent_bg},
	}
	print("잡티 %d / 끊긴 선 조각 %d / 덩어리 %d / 칠 비율 %.3f" % [specks, fragments, components, result.ink_ratio])
	print("METRICS_JSON ", JSON.stringify(result))
	quit(0)


func _dist(a: Color, b: Color) -> float:
	return maxf(absf(a.r - b.r), maxf(absf(a.g - b.g), absf(a.b - b.b)))


func _parse(raw: PackedStringArray) -> Dictionary:
	var d := {}
	var i := 0
	while i < raw.size():
		var k := raw[i]
		if k.begins_with("--") and i + 1 < raw.size():
			d[k.substr(2)] = raw[i + 1]
			i += 2
		else:
			i += 1
	return d
