extends "res://perf/scenario.gd"
## FPS 평균과 1% 저점 측정. 화면을 실제로 그려야 하므로 --headless 없이 창을 띄워 돌린다.
## 같은 조건: 시드 고정, 같은 시작 시점, 창 크기 1152x648, vsync 끔, 프레임 제한 없음.
## 출력: "FPS_JSON {...}" 한 줄.

const WARMUP_SEC := 2.0
const MEASURE_SEC := 10.0


func _run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	DisplayServer.window_set_size(Vector2i(1152, 648))
	make_scenario()

	var start := Time.get_ticks_usec()
	var last := start
	var frame_us := PackedInt64Array()
	while true:
		await process_frame
		var now := Time.get_ticks_usec()
		var since := (now - start) / 1_000_000.0
		if since > WARMUP_SEC:
			frame_us.append(now - last)
		last = now
		if since > WARMUP_SEC + MEASURE_SEC:
			break

	var total := 0
	for v in frame_us:
		total += v
	var avg_fps := frame_us.size() / (total / 1_000_000.0)
	var sorted := frame_us.duplicate()
	sorted.sort()
	var n := maxi(1, int(sorted.size() * 0.01))
	var worst := 0
	for i in n:
		worst += sorted[sorted.size() - 1 - i]
	var low1_fps := 1_000_000.0 / (float(worst) / n)

	print("FPS 평균 %.1f / 1%% 저점 %.1f (%d프레임, %.0f초)" % [avg_fps, low1_fps, frame_us.size(), MEASURE_SEC])
	print("FPS_JSON ", JSON.stringify({
		"avg_fps": avg_fps, "low1_fps": low1_fps, "frames": frame_us.size(),
		"measure_sec": MEASURE_SEC, "seed": SEED, "start_elapsed": START_ELAPSED,
		"renderer": RenderingServer.get_video_adapter_name()}))
	finish()
