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
	await _test_sounds()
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


## 소리가 들리는지는 확인할 수 없다. 언제 어떤 소리를 재생했는지만 확인한다.
func _test_sounds() -> void:
	var main := make_main(1234)
	main.spawn_timer.stop()
	await wait_frames(1)
	var log: Array[String] = main.sound_log
	check(log.has("BGM"), "[P1] 시작하면 배경음악")
	for n in ["Shoot", "EnemyHit", "Explosion", "PlayerHit", "GameOver", "Restart", "BGM"]:
		var p: AudioStreamPlayer = main.audio.get_node_or_null(n)
		check(p != null and p.stream != null, "[P1] 소리 노드·파일 연결: %s" % n)

	Input.action_press("fire")
	await wait_frames(2)
	Input.action_release("fire")
	check(log.has("Shoot"), "[P1] 발사음")

	var e: Node = main._spawn_enemy("B")
	e.fire_cd = 999.0
	e.take_hit()
	check(log.has("EnemyHit") and not log.has("Explosion"), "[P1] 적이 맞으면 피격음(아직 안 죽음)")
	e.take_hit()
	check(log.has("Explosion"), "[P1] 적이 죽으면 폭발음")

	var p: Area2D = main.player
	spawn_enemy_bullet(main, p.position - Vector2(0, 40), Vector2(0, 400))
	await wait_frames(20)
	check(log.has("PlayerHit"), "[P1] 내가 맞으면 피격음")
	for i in 2:
		await wait_frames(int(p.invuln_time * 60) + 5)
		spawn_enemy_bullet(main, p.position - Vector2(0, 40), Vector2(0, 400))
		await wait_frames(20)
	check(main.game_over, "[P1] (준비) 게임 오버 도달")
	check(log.count("PlayerHit") == 2, "[P1] 마지막 피격은 피격음 대신 게임오버음 (PlayerHit %d번)" % log.count("PlayerHit"))
	check(log.has("GameOver") and log.has("BGM_STOP"), "[P1] 게임 오버 시 게임오버음 + 배경음악 정지")
	check(log.find("Restart") == -1, "[P1] 첫 시작에는 재시작음 없음")
	main._reset()
	check(log.has("Restart") and log.count("BGM") == 2, "[P1] 재시작하면 재시작음 + 배경음악 다시")

	var before := AudioServer.is_bus_mute(0)
	Input.action_press("mute")
	await wait_frames(1)
	Input.action_release("mute")
	await wait_frames(1)
	check(AudioServer.is_bus_mute(0) != before and main.mute_label.visible, "[P1] M키로 음소거 + 표시")
	Input.action_press("mute")
	await wait_frames(1)
	Input.action_release("mute")
	await wait_frames(1)
	check(AudioServer.is_bus_mute(0) == before and not main.mute_label.visible, "[P1] M키 다시 누르면 소리 켜짐")
	main.queue_free()
	await wait_frames(1)
