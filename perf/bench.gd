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


func _manual(nodes: Array, key: String, measuring: bool) -> int:
	for n in nodes:
		n.set_process(false)
	var t := Time.get_ticks_usec()
	for n in nodes:
		if is_instance_valid(n):
			n._process(DT)
	var dt_us := Time.get_ticks_usec() - t
	if measuring:
		_record(key, dt_us)
	return dt_us


func _run() -> void:
	var main := make_scenario()
	main.set_process(false)
	main.player.set_process(false)
	main.spawn_timer.stop()
	main.spawn_timer.timeout.disconnect(main._spawn_enemy)

	var spawn_acc := 0.0
	var enemy_counts := PackedInt32Array()
	var bullet_counts := PackedInt32Array()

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
		# 잡몹은 잡몹 구간에서만 나온다(보스전에는 생성 타이머가 멈춰 있음).
		if main.phase == main.Phase.MOBS:
			spawn_acc += DT
			if spawn_acc >= main.spawn_timer.wait_time:
				spawn_acc -= main.spawn_timer.wait_time
				main._spawn_enemy()
		t1 = Time.get_ticks_usec()
		if measuring: _record("main.gd:_spawn_enemy", t1 - t)

		# 대형 보스는 본체(big_boss.gd)와 부위·코어(boss_part.gd, "boss" 그룹)를 같이 잰다.
		var boss_nodes: Array = main.bosses.get_children()
		for bn in get_nodes_in_group("boss"):
			if not boss_nodes.has(bn):
				boss_nodes.append(bn)
		_manual(boss_nodes, "보스 본체·부위·코어 _process (탄막 포함)", measuring)
		var enemies: Array = main.enemies.get_children()
		_manual(enemies, "enemy.gd:_process (전체, 발사 포함)", measuring)
		var ebs: Array = main.enemy_bullets.get_children()
		_manual(ebs, "enemy_bullet.gd:_process (전체)", measuring)
		_manual(main.player_bullets.get_children(), "player_bullet.gd:_process (전체)", measuring)
		if measuring:
			_record("스크립트 합계", Time.get_ticks_usec() - t0)
			enemy_counts.append(enemies.size())
			bullet_counts.append(ebs.size())

	var total_avg := _avg(samples["스크립트 합계"])
	var rows := []
	for key in samples.keys():
		if key == "스크립트 합계":
			continue
		var arr: PackedInt64Array = samples[key]
		var avg := _avg(arr)
		rows.append({"name": key, "avg_us": avg, "max_us": _max(arr), "share": avg / total_avg * 100.0 if total_avg > 0 else 0.0})
	rows.sort_custom(func(a, b): return a.avg_us > b.avg_us)

	var e_avg := _avg_i(enemy_counts)
	var b_avg := _avg_i(bullet_counts)
	print("함수별 프레임 시간 (%d프레임, 시드 %d, 대형 보스 5 코어 화남, 플레이어 무적·발사 안 함)" % [FRAMES, SEED])
	for r in rows:
		print("  %-36s 평균 %7.1f µs   최대 %6d µs   비중 %5.1f%%" % [r.name, r.avg_us, r.max_us, r.share])
	print("  스크립트 합계 평균 %.1f µs (60FPS 한 프레임 예산 16667 µs)" % total_avg)
	print("  적 수 평균 %.1f / 최대 %d, 적 총알 수 평균 %.1f / 최대 %d" % [e_avg, _max_i(enemy_counts), b_avg, _max_i(bullet_counts)])
	print("BENCH_JSON ", JSON.stringify({
		"frames": FRAMES, "seed": SEED, "start_elapsed": START_ELAPSED,
		"functions": rows, "script_total_avg_us": total_avg,
		"enemies_avg": e_avg, "enemies_max": _max_i(enemy_counts),
		"enemy_bullets_avg": b_avg, "enemy_bullets_max": _max_i(bullet_counts),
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


func _avg_i(arr: PackedInt32Array) -> float:
	if arr.is_empty():
		return 0.0
	var s := 0
	for v in arr:
		s += v
	return float(s) / arr.size()


func _max_i(arr: PackedInt32Array) -> int:
	var m := 0
	for v in arr:
		m = maxi(m, v)
	return m
