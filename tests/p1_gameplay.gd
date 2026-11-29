extends "res://tests/lib/test_case.gd"
## P1: 게임 전반. 이동 범위, 적 종류별 체력·패턴, 등장 순서, 정리, 재현성.


func _run() -> void:
	await _test_movement_bounds()
	await _test_enemy_hp()
	await _test_straight_and_aimed()
	await _test_turret()
	await _test_unlock_order()
	await _test_cleanup()
	await _test_determinism()
	finish()


func _fresh(seed_value: int = 1234) -> Node:
	var main := make_main(seed_value, true)
	main.spawn_timer.stop()
	return main


func _free(main: Node) -> void:
	main.queue_free()
	await wait_frames(1)


func _test_movement_bounds() -> void:
	var main := _fresh()
	await wait_frames(1)
	var p: Area2D = main.player
	var view: Vector2 = main.get_viewport_rect().size
	var cases := [
		["move_left", "x", p.half_size.x],
		["move_up", "y", p.half_size.y],
		["move_right", "x", view.x - p.half_size.x],
		["move_down", "y", view.y - p.half_size.y],
	]
	for c in cases:
		Input.action_press(c[0])
		await wait_frames(200)
		Input.action_release(c[0])
		var v: float = p.position.x if c[1] == "x" else p.position.y
		check(is_equal_approx(v, c[2]), "[P1] %s 끝에서 멈춤 (%s=%.1f)" % [c[0], c[1], v])
	await _free(main)


func _test_enemy_hp() -> void:
	var main := _fresh()
	await wait_frames(1)
	for row in [["A", 1], ["B", 2], ["C", 4]]:
		var e: Node = main._spawn_enemy(row[0])
		e.fire_cd = 999.0
		for i in row[1] - 1:
			e.take_hit()
		check(not e.dead, "[P1] %s형 %d발까지 버팀" % [row[0], row[1] - 1])
		e.take_hit()
		check(e.dead, "[P1] %s형 %d발에 처치" % [row[0], row[1]])
	await wait_frames(1)
	check(main.score >= 800.0, "[P1] 처치 점수 합 100+200+500 (%.0f)" % main.score)
	await _free(main)


func _test_straight_and_aimed() -> void:
	var main := _fresh()
	await wait_frames(1)
	var p: Area2D = main.player
	p.position = Vector2(200, 560)
	var a: Node = main._spawn_enemy("A")
	a.position = Vector2(800, 100)
	a.fire_cd = 0.0
	var b: Node = main._spawn_enemy("B")
	b.position = Vector2(900, 100)
	b.fire_cd = 0.0
	await wait_frames(2)
	var a_dir := Vector2.ZERO
	var b_dir := Vector2.ZERO
	for eb in main.enemy_bullets.get_children():
		if absf(eb.position.x - 800.0) < 2.0:
			a_dir = eb.velocity.normalized()
		elif absf(eb.position.x - 900.0) < 20.0:
			b_dir = eb.velocity.normalized()
	check(a_dir.is_equal_approx(Vector2.DOWN), "[P1] A형은 아래로 쏨 %s" % str(a_dir))
	var want: Vector2 = (p.global_position - Vector2(900, 100)).normalized()
	check(b_dir.dot(want) > 0.98, "[P1] B형은 플레이어 쪽으로 쏨 (dot %.3f)" % b_dir.dot(want))
	await _free(main)


func _test_turret() -> void:
	var main := _fresh()
	await wait_frames(1)
	var c: Node = main._spawn_enemy("C")
	c.position.x = 576.0
	var frames := 0
	while c.state == c.State.DESCEND and frames < 300:
		await process_frame
		frames += 1
	check(c.state == c.State.STRAFE, "[P1] C형 내려와 멈춤 (y=%.0f)" % c.position.y)
	check(c.position.y >= c.stop_y_range.x and c.position.y <= c.stop_y_range.y, "[P1] C형 멈춘 높이 80~200")
	var x0: float = c.position.x
	var bullets_before: int = main.enemy_bullets.get_child_count()
	c.fire_cd = 0.0
	await wait_frames(2)
	check(main.enemy_bullets.get_child_count() - bullets_before == 3, "[P1] C형 한 번에 3발")
	await wait_frames(30)
	check(absf(c.position.x - x0) > 20.0, "[P1] C형 좌우 이동")
	await wait_frames(int(c.stay_time * 60) + 10)
	check(c.state == c.State.LEAVE, "[P1] C형 %d초 뒤 떠남" % int(c.stay_time))
	frames = 0
	while is_instance_valid(c) and frames < 300:
		await process_frame
		frames += 1
	check(not is_instance_valid(c), "[P1] C형 화면 위로 나가면 삭제")
	await _free(main)


func _test_unlock_order() -> void:
	var main := _fresh()
	await wait_frames(1)
	var seen := {}
	for t in [[5.0, ["A"]], [25.0, ["A", "B"]], [50.0, ["A", "B", "C"]]]:
		main.elapsed = t[0]
		seen.clear()
		for i in 300:
			seen[main._pick_kind()] = true
		var got := seen.keys()
		got.sort()
		check(got == t[1], "[P1] %.0f초에 나오는 적 %s" % [t[0], str(got)])
	main.elapsed = 100.0
	await wait_frames(1)
	check(is_equal_approx(main.spawn_timer.wait_time, 0.5), "[P1] 생성 간격 하한 0.5초")
	await _free(main)


func _test_cleanup() -> void:
	var main := _fresh()
	await wait_frames(1)
	var view: Vector2 = main.get_viewport_rect().size
	var eb := spawn_enemy_bullet(main, Vector2(100, view.y + 20), Vector2(0, 300))
	var e: Node = main._spawn_enemy("A")
	e.position = Vector2(300, view.y + 55)
	e.fire_cd = 999.0
	Input.action_press("fire")
	await wait_frames(2)
	Input.action_release("fire")
	await wait_frames(60)
	check(not is_instance_valid(eb), "[P1] 화면 밖 적 총알 삭제")
	check(not is_instance_valid(e), "[P1] 화면 밖 적 삭제")
	check(main.player_bullets.get_child_count() == 0, "[P1] 화면 밖 내 총알 삭제")
	await _free(main)


func _test_determinism() -> void:
	var sigs := []
	for s in [4242, 4242, 999]:
		var m := make_main(s, true)
		m.elapsed = 50.0  # 세 종류가 모두 나오는 구간
		await wait_frames(600)
		sigs.append(state_signature(m))
		m.queue_free()
		await wait_frames(1)
	check(sigs[0] == sigs[1], "[P1] 같은 시드면 같은 판")
	check(sigs[0] != sigs[2], "[P1] 다른 시드면 다른 판")
