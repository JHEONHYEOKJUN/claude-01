extends "res://tests/lib/test_case.gd"
## P1: 게임 전반. 이동 범위, 적 종류별 체력·패턴·움직임, 편대, 파워업, 화면 표시, 등장 순서,
## 정리, 재현성, 소리.


func _run() -> void:
	await _test_movement_bounds()
	await _test_enemy_hp()
	await _test_straight_and_aimed()
	await _test_turret()
	await _test_sway()
	await _test_side()
	await _test_dive()
	await _test_formation()
	await _test_move_unlock()
	await _test_powerups()
	await _test_drops()
	await _test_hud()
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
	var a: Node = main._spawn_enemy("A", "straight")
	a.position = Vector2(800, 100)
	a.fire_cd = 0.0
	var b: Node = main._spawn_enemy("B", "aimed")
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


func _test_sway() -> void:
	var main := _fresh()
	await wait_frames(1)
	var e: Node = main._spawn_enemy("A", "sway")
	var y0: float = e.position.y
	var min_x := INF
	var max_x := -INF
	for i in 150:
		await process_frame
		if not is_instance_valid(e):
			break
		min_x = minf(min_x, e.position.x)
		max_x = maxf(max_x, e.position.x)
	check(max_x - min_x > 150.0, "[P1] S자: 좌우로 흔들림 (폭 %.0f)" % (max_x - min_x))
	check(is_instance_valid(e) and e.position.y - y0 > 250.0, "[P1] S자: 계속 아래로 내려감")
	check(main.enemy_bullets.get_child_count() > 0, "[P1] S자: 내려오며 쏨")
	var frames := 0
	while is_instance_valid(e) and frames < 400:
		await process_frame
		frames += 1
	check(not is_instance_valid(e), "[P1] S자: 아래로 사라짐")
	await _free(main)


func _test_side() -> void:
	var main := _fresh()
	await wait_frames(1)
	var view: Vector2 = main.get_viewport_rect().size
	var e: Node = main._spawn_enemy("A", "side")
	var x0: float = e.position.x
	check(x0 < 0.0 or x0 > view.x, "[P1] 옆 등장: 화면 밖 옆에서 시작 (x=%.0f)" % x0)
	check(e.position.y >= 90.0 and e.position.y <= 260.0, "[P1] 옆 등장: 위쪽 높이")
	await wait_frames(60)
	var moved: float = (e.position.x - x0) * e.side_dir
	check(moved > 150.0, "[P1] 옆 등장: 가로지름 (%.0f px)" % moved)
	var frames := 0
	var max_bullets := 0
	while is_instance_valid(e) and frames < 600:
		await process_frame
		frames += 1
		max_bullets = maxi(max_bullets, main.enemy_bullets.get_child_count())
	check(not is_instance_valid(e), "[P1] 옆 등장: 반대쪽으로 나가면 삭제")
	check(max_bullets > 0, "[P1] 옆 등장: 지나가며 쏨")
	await _free(main)


func _test_dive() -> void:
	var main := _fresh()
	await wait_frames(1)
	var p: Area2D = main.player
	p.position = Vector2(300, 560)
	var e: Node = main._spawn_enemy("B", "dive")
	e.position.x = 800.0
	var frames := 0
	while e.state != e.State.WINDUP and frames < 300:
		await process_frame
		frames += 1
	check(e.state == e.State.WINDUP, "[P1] 돌진: 내려오다 멈춤 (y=%.0f)" % e.position.y)
	var y_stop: float = e.position.y
	await wait_frames(10)
	check(is_equal_approx(e.position.y, y_stop), "[P1] 돌진: 준비 중에는 제자리")
	frames = 0
	while e.state != e.State.DASH and frames < 120:
		await process_frame
		frames += 1
	check(e.state == e.State.DASH, "[P1] 돌진: 준비 후 돌진 시작")
	var want: Vector2 = (p.global_position - e.global_position).normalized()
	check(e.velocity.normalized().dot(want) > 0.95, "[P1] 돌진: 내 쪽으로 (dot %.2f)" % e.velocity.normalized().dot(want))
	check(e.velocity.length() > 400.0, "[P1] 돌진: 빠름 (%.0f)" % e.velocity.length())
	frames = 0
	while is_instance_valid(e) and frames < 300:
		await process_frame
		frames += 1
	check(not is_instance_valid(e), "[P1] 돌진: 지나가면 삭제")
	await _free(main)


func _test_formation() -> void:
	var main := _fresh()
	await wait_frames(1)
	var g: int = main.start_formation(0)
	await wait_frames(int(main.FORMATION_GAP * 60 * main.FORMATION_SIZE) + 30)
	var members := []
	for e in main.enemies.get_children():
		if e.formation_group == g:
			members.append(e)
	check(members.size() == main.FORMATION_SIZE, "[P1] 편대: %d대 등장" % members.size())
	var curve: Curve2D = main.formation_paths.get_child(0).curve
	var on_path := true
	for e in members:
		if e.position.distance_to(curve.get_closest_point(e.position)) > 2.0:
			on_path = false
	check(on_path, "[P1] 편대: 모두 같은 곡선 위")
	var before: int = main.powerups.get_child_count()
	for e in members:
		e.take_hit()
	await wait_frames(1)
	check(main.powerups.get_child_count() > before, "[P1] 편대 전멸 시 아이템 확정")
	check(not main.formations.has(g), "[P1] 편대 기록 정리")

	# 마지막 한 대는 실제 총알로 잡는다: 충돌 처리 중에 아이템이 생겨도 오류가 없어야 한다.
	var g2: int = main.start_formation(1)
	await wait_frames(int(main.FORMATION_GAP * 60 * main.FORMATION_SIZE) + 30)
	var m2 := []
	for e in main.enemies.get_children():
		if e.formation_group == g2:
			m2.append(e)
	for i in m2.size() - 1:
		m2[i].take_hit()
	var last: Node = m2[m2.size() - 1]
	last.path_speed = 0.0
	last.fire_cd = 999.0
	var items_before: int = main.powerups.get_child_count()
	main.player.position = last.position + Vector2(0, 220)
	Input.action_press("fire")
	var frames := 0
	while is_instance_valid(last) and frames < 90:
		await process_frame
		frames += 1
	Input.action_release("fire")
	await wait_frames(2)
	check(not is_instance_valid(last), "[P1] 편대 마지막 한 대를 총알로 처치")
	check(main.powerups.get_child_count() > items_before, "[P1] 총알로 잡아도 아이템 생성(충돌 중 추가 오류 없음)")
	await _free(main)


func _test_move_unlock() -> void:
	var main := _fresh()
	await wait_frames(1)
	main.elapsed = 5.0
	check(main.available_moves("A") == ["straight", "sway"], "[P1] 5초: A형 직선·S자")
	main.elapsed = 12.0
	check(main.available_moves("A").has("side"), "[P1] 10초부터: 옆 등장")
	main.elapsed = 25.0
	check(not main.available_moves("B").has("dive"), "[P1] 25초: 돌진 아직")
	main.elapsed = 35.0
	check(main.available_moves("B").has("dive"), "[P1] 30초부터: 돌진")
	await _free(main)


func _pickup(main: Node, kind: String) -> void:
	main.spawn_powerup(main.player.position, kind)
	await wait_frames(3)


func _test_powerups() -> void:
	var main := _fresh()
	await wait_frames(1)
	var p: Area2D = main.player
	var score0: float = main.score
	for i in 4:
		await _pickup(main, "W")
	check(p.shot_level == 3, "[P1] 탄 갈래 3단계에서 멈춤")
	check(main.cells_filled(main.shot_cells) == 3, "[P1] SHOT 칸 3개")
	check(main.pickups == 4 and main.sound_log.count("PowerUp") == 4, "[P1] 먹을 때마다 소리·기록")
	check(main.score - score0 >= 200.0, "[P1] 먹을 때마다 +50점")
	for b in main.player_bullets.get_children():
		b.queue_free()
	await wait_frames(1)
	Input.action_press("fire")
	await wait_frames(1)
	Input.action_release("fire")
	check(main.player_bullets.get_child_count() == 5, "[P1] 3단계면 5갈래 (%d발)" % main.player_bullets.get_child_count())
	var spread_x := []
	for b in main.player_bullets.get_children():
		spread_x.append(signf(b.velocity.x))
	check(spread_x.has(-1.0) and spread_x.has(1.0), "[P1] 5갈래는 좌우로 퍼짐")
	for i in 3:
		await _pickup(main, "R")
	check(p.rate_level == 3 and is_equal_approx(p.fire_interval(), 1.0 / 15.0), "[P1] 연사 3단계 = 초당 15발")
	check(main.cells_filled(main.rate_cells) == 3, "[P1] RATE 칸 3개")

	p.god_mode = false
	spawn_enemy_bullet(main, p.position - Vector2(0, 40), Vector2(0, 400))
	await wait_frames(20)
	check(p.hp == 2 and p.shot_level == 2 and p.rate_level == 2, "[P1] 맞으면 체력 -1, 탄·연사 각각 1단계↓")
	check(main.cells_filled(main.hp_cells) == 2 and main.cells_filled(main.shot_cells) == 2, "[P1] 칸 표시도 같이 줄어듦")
	await _pickup(main, "H")
	check(p.hp == 3, "[P1] 체력 회복")
	var s1: float = main.score
	await _pickup(main, "H")
	check(p.hp == 3 and main.score - s1 >= 250.0, "[P1] 체력이 꽉 차면 보너스 점수 (+%.0f)" % (main.score - s1))
	await wait_frames(int(p.invuln_time * 60) + 5)
	await _pickup(main, "S")
	check(p.shield > 0.0 and p.shield_vis.visible, "[P1] 보호막 켜짐·보임")
	var eb := spawn_enemy_bullet(main, p.position - Vector2(0, 40), Vector2(0, 400))
	await wait_frames(20)
	check(p.hp == 3 and not is_instance_valid(eb), "[P1] 보호막이 총알을 막음")
	await wait_frames(int(p.shield_time * 60) + 5)
	check(p.shield <= 0.0 and not p.shield_vis.visible, "[P1] 보호막 %d초 뒤 꺼짐" % int(p.shield_time))
	await _free(main)


func _test_drops() -> void:
	var main := _fresh()
	await wait_frames(1)
	var counts := {}
	for row in [["A", 200], ["C", 60]]:
		var before: int = main.powerups.get_child_count()
		for i in row[1]:
			var e: Node = main._spawn_enemy(row[0], "straight" if row[0] == "A" else "turret")
			e.fire_cd = 999.0
			for h in e.max_hp:
				e.take_hit()
		await wait_frames(1)  # 아이템은 다음 순간에 추가된다(call_deferred)
		counts[row[0]] = main.powerups.get_child_count() - before
	check(counts["A"] >= 8 and counts["A"] <= 35, "[P1] A형 드롭 약 10%% (200마리 중 %d)" % counts["A"])
	check(counts["C"] >= 30 and counts["C"] <= 55, "[P1] C형 드롭 약 70%% (60마리 중 %d)" % counts["C"])
	var kinds := {}
	for p in main.powerups.get_children():
		kinds[p.kind] = true
	check(kinds.size() == 4, "[P1] 아이템 4종 모두 나옴 %s" % str(kinds.keys()))
	await _free(main)


func _test_hud() -> void:
	var main := _fresh()
	await wait_frames(1)
	check(main.time_label.text == "00:00", "[P1] 생존 시간 시작 00:00")
	main.elapsed = 83.4
	await wait_frames(1)
	check(main.time_label.text == "01:23", "[P1] 생존 시간 표시 (%s)" % main.time_label.text)
	var stars: Node = main.get_node("Starfield")
	var layers := 0
	for c in stars.get_children():
		if c is CPUParticles2D and c.emitting:
			layers += 1
	check(layers == 3, "[P1] 별 배경 3겹")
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
	var e: Node = main._spawn_enemy("A", "straight")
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
	for n in ["Shoot", "EnemyHit", "Explosion", "PlayerHit", "GameOver", "Restart", "PowerUp", "BGM"]:
		var p: AudioStreamPlayer = main.audio.get_node_or_null(n)
		check(p != null and p.stream != null, "[P1] 소리 노드·파일 연결: %s" % n)

	Input.action_press("fire")
	await wait_frames(2)
	Input.action_release("fire")
	check(log.has("Shoot"), "[P1] 발사음")

	var e: Node = main._spawn_enemy("B", "aimed")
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
