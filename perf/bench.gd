extends "res://perf/scenario.gd"
## 함수별 프레임 시간 측정(헤드리스, --fixed-fps 60).
## 엔진이 대신 불러 주던 _process를 끄고, 같은 순서로 직접 불러서 함수마다 시간을 잰다.
## 출력: 표 + "BENCH_JSON {...}" 한 줄.

const WARMUP := 120
const FRAMES := 1800
const DT := 1.0 / 60.0

var samples := {}  # 함수 이름 -> 프레임별 µs 배열


func _record(key: String, usec: int) -> void:
	if not samples.has(key):
		samples[key] = PackedInt64Array()
	samples[key].append(usec)


func _run() -> void:
	var main := make_scenario()
	main.set_process(false)
	main.player.set_process(false)
	main.spawn_timer.stop()
	main.spawn_timer.timeout.disconnect(main._spawn_block)

	var spawn_acc := 0.0
	var block_counts := PackedInt32Array()
	var physics_ms := PackedFloat64Array()

	for i in WARMUP + FRAMES:
		await process_frame
		var measuring := i >= WARMUP
		var t0 := Time.get_ticks_usec()
		var t := t0

		main._process(DT)
		var t1 := Time.get_ticks_usec()
		if measuring: _record("main.gd:_process", t1 - t)

		t = t1
		main.player._process(DT)
		t1 = Time.get_ticks_usec()
		if measuring: _record("player.gd:_process", t1 - t)

		t = t1
		spawn_acc += DT
		if spawn_acc >= main.spawn_timer.wait_time:
			spawn_acc -= main.spawn_timer.wait_time
			main._spawn_block()
		t1 = Time.get_ticks_usec()
		if measuring: _record("main.gd:_spawn_block", t1 - t)

		var blocks: Array = main.blocks.get_children()
		for b in blocks:
			b.set_process(false)
		t = Time.get_ticks_usec()
		for b in blocks:
			b._process(DT)
		t1 = Time.get_ticks_usec()
		if measuring:
			_record("block.gd:_process (전체)", t1 - t)
			_record("스크립트 합계", t1 - t0)
			block_counts.append(blocks.size())
			physics_ms.append(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0)

	var total_avg := _avg(samples["스크립트 합계"])
	var rows := []
	for key in samples.keys():
		if key == "스크립트 합계":
			continue
		var arr: PackedInt64Array = samples[key]
		var avg := _avg(arr)
		rows.append({"name": key, "avg_us": avg, "max_us": _max(arr), "share": avg / total_avg * 100.0 if total_avg > 0 else 0.0})
	rows.sort_custom(func(a, b): return a.avg_us > b.avg_us)

	var max_blocks := 0
	var sum_blocks := 0
	for c in block_counts:
		max_blocks = maxi(max_blocks, c)
		sum_blocks += c
	var phys_avg := 0.0
	for v in physics_ms:
		phys_avg += v
	phys_avg /= maxf(1.0, physics_ms.size())

	print("함수별 프레임 시간 (%d프레임, 시드 %d, 시작 %.0f초)" % [FRAMES, SEED, START_ELAPSED])
	for r in rows:
		print("  %-28s 평균 %7.1f µs   최대 %6d µs   비중 %5.1f%%" % [r.name, r.avg_us, r.max_us, r.share])
	print("  스크립트 합계 평균 %.1f µs (60FPS 한 프레임 예산 16667 µs)" % total_avg)
	print("  블록 수 평균 %.1f / 최대 %d" % [float(sum_blocks) / block_counts.size(), max_blocks])
	print("BENCH_JSON ", JSON.stringify({
		"frames": FRAMES, "seed": SEED, "start_elapsed": START_ELAPSED,
		"functions": rows, "script_total_avg_us": total_avg, "physics_avg_ms": phys_avg,
		"blocks_avg": float(sum_blocks) / block_counts.size(), "blocks_max": max_blocks,
		"bottleneck": rows[0].name if rows.size() > 0 else ""}))
	finish()


func _avg(arr: PackedInt64Array) -> float:
	if arr.is_empty():
		return 0.0
	var s := 0
	for v in arr:
		s += v
	return float(s) / arr.size()


func _max(arr: PackedInt64Array) -> int:
	var m := 0
	for v in arr:
		m = maxi(m, v)
	return m
