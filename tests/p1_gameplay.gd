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
	await _test_bosses()
	await _test_powerups()
	await _test_drops()
	await _test_art()
	await _test_hud()
	await _test_unlock_order()
	await _test_cleanup()
	await _test_determinism()
	await _test_sounds()
	await _test_fx()
	await _test_subweapon()
	await _test_boss_backdrop_and_flash()
	await _test_orbit_and_boss_bgm()
	await _test_records()
	await _test_menus()
	finish()


## 포드가 우주선 둘레를 돈다(같은 간격), 유도탄은 그 순간 포드 위치에서 나간다. 보스 음악 전환.
func _test_orbit_and_boss_bgm() -> void:
	var main := _fresh()
	await wait_frames(1)
	var p: Area2D = main.player
	p.shot_level = 3
	p.update_pods()
	await wait_frames(1)
	var ok_radius := true
	for i in 3:
		if absf(p.pods[i].position.length() - p.orbit_radius) > 0.5:
			ok_radius = false
	check(ok_radius, "[P1] 포드 3개가 반지름 %.0f px 원 위에 있음" % p.orbit_radius)
	var a01: float = rad_to_deg(absf(wrapf(p.pods[0].position.angle() - p.pods[1].position.angle(), -PI, PI)))
	check(absf(a01 - 120.0) < 1.0, "[P1] 포드 3개는 120° 간격 (%.0f°)" % a01)
	var before: Vector2 = p.pods[0].position
	await wait_frames(int(p.orbit_period * 60 / 4))
	var turned: float = rad_to_deg(absf(wrapf(p.pods[0].position.angle() - before.angle(), -PI, PI)))
	check(absf(turned - 90.0) < 5.0, "[P1] 포드가 돈다 (%.1f초에 %.0f°, 한 바퀴 %.0f초)" % [p.orbit_period / 4.0, turned, p.orbit_period])
	p.shot_level = 2
	p.update_pods()
	await wait_frames(1)
	check(absf(p.pods[0].position.length() - p.orbit_radius) < 0.5 and not p.pods[1].visible, "[P1] 포드 1개일 때도 원 위를 돈다")
	# 유도탄은 쏘는 순간의 포드 위치에서 나간다
	p.shot_level = 3
	p.update_pods()
	var from_pod := true
	var checked := 0
	var seen := {}
	Input.action_press("fire")
	for i in 40:
		var pod_pos := []
		for k in 3:
			pod_pos.append(p.pods[k].global_position)
		await process_frame
		for b in main.player_bullets.get_children():
			if b.get_script() == load("res://homing_missile.gd") and not seen.has(b.get_instance_id()):
				seen[b.get_instance_id()] = true
				checked += 1
				var near := false
				for q in pod_pos:
					if b.position.distance_to(q + Vector2(0, -8)) < 20.0:
						near = true
				if not near:
					from_pod = false
	Input.action_release("fire")
	check(checked > 0 and from_pod, "[P1] 유도탄은 도는 포드 위치에서 나감 (%d발 확인)" % checked)
	# 보스 음악
	check(main.boss_bgm.stream != null and main.boss_bgm.stream.resource_path.ends_with("boss_bgm.wav"), "[P1] 보스 음악 파일 연결")
	var b2: Node = main.skip_to_boss()
	check(main.sound_log.back() == "BOSS_BGM" or main.sound_log.has("BOSS_BGM"), "[P1] 보스가 나오면 보스 음악")
	while b2.entering:
		await process_frame
	b2.take_hit(b2.hp)
	await wait_frames(2)
	var last_boss: int = main.sound_log.rfind("BOSS_BGM")
	check(main.sound_log.rfind("BOSS_BGM_END") > last_boss, "[P1] 보스를 잡으면 원래 음악으로")
	await _free(main)


## 보조무기: 단계별 주무기 갈래·포드 수, 유도탄 발사, 유도, 명중, 맞으면 포드 감소
func _test_subweapon() -> void:
	var main := _fresh()
	await wait_frames(1)
	var p: Area2D = main.player
	var want := [[0, 1, 0], [1, 2, 0], [2, 2, 1], [3, 2, 3]]
	for w in want:
		p.shot_level = w[0]
		p.update_pods()
		var vis := 0
		for pod in p.pods:
			if pod.visible:
				vis += 1
		check(p.SHOT_PATTERNS[w[0]].size() == w[1] and vis == w[2], "[P1] %d단계: 주무기 %d갈래 + 포드 %d개" % [w[0], w[1], w[2]])
	check(p.pods[0].texture != null and p.pods[0].texture.resource_path.ends_with("pod.png"), "[P1] 포드 그림")

	# 포드 3개, 1.2초 동안 쏘면 유도탄이 약 6발(포드당 0.6초에 1발)
	p.shot_level = 3
	p.update_pods()
	var missiles := 0
	var seen := {}
	Input.action_press("fire")
	for i in 72:
		await process_frame
		for b in main.player_bullets.get_children():
			if b.get_script() == load("res://homing_missile.gd") and not seen.has(b.get_instance_id()):
				seen[b.get_instance_id()] = true
				missiles += 1
	Input.action_release("fire")
	check(missiles >= 5 and missiles <= 7, "[P1] 포드 3개 1.2초에 유도탄 %d발" % missiles)
	for b in main.player_bullets.get_children():
		b.queue_free()
	await wait_frames(1)

	# 유도: 옆에 있는 적을 향해 휘어 날아가 맞힌다
	var e: Node = main._spawn_enemy("C", "turret")
	e.set_process(false)
	e.position = Vector2(p.position.x + 300, p.position.y - 250)
	var hp0: int = e.hp
	var m: Node = main.HomingMissileScene.instantiate()
	m.position = p.position + Vector2(0, -20)
	main.player_bullets.add_child(m)
	var turned := false
	for i in 120:
		await process_frame
		if is_instance_valid(m) and m.velocity.x > 50.0:
			turned = true
		if not is_instance_valid(m):
			break
	check(turned, "[P1] 유도탄이 적 쪽으로 휨")
	check(not is_instance_valid(e) or e.hp < hp0, "[P1] 유도탄이 적에 명중 (체력 %d → %d)" % [hp0, e.hp if is_instance_valid(e) else 0])

	# 쫓던 적이 먼저 지워져도 오류 없이 다른 목표로 바뀐다(봇 실전에서 발견한 버그)
	var e1: Node = main._spawn_enemy("A", "straight")
	e1.set_process(false)
	e1.position = Vector2(p.position.x, p.position.y - 300)
	var e2: Node = main._spawn_enemy("A", "straight")
	e2.set_process(false)
	e2.position = Vector2(p.position.x + 250, p.position.y - 300)
	var m2: Node = main.HomingMissileScene.instantiate()
	m2.position = p.position + Vector2(0, -20)
	main.player_bullets.add_child(m2)
	await wait_frames(3)
	check(m2.target == e1, "[P1] (준비) 유도탄이 가까운 적을 노림")
	e1.free()  # 목표가 갑자기 사라짐
	await wait_frames(15)
	check(is_instance_valid(m2) and m2.target == e2, "[P1] 목표가 사라지면 다른 적으로 바꿔 쫓음")

	# 맞으면 1단계 내려가며 포드가 1개로
	p.god_mode = false
	p.invuln = 0.0
	spawn_enemy_bullet(main, p.position - Vector2(0, 40), Vector2(0, 400))
	await wait_frames(20)
	check(p.shot_level == 2 and p.pod_count() == 1 and p.pods[0].visible and not p.pods[1].visible, "[P1] 맞으면 2단계 → 포드 1개")
	await _free(main)


## 보스전 배경(경고 동안 나타남 → 처치 후 사라짐), 계속 맞아도 보이는 피격 깜빡임
func _test_boss_backdrop_and_flash() -> void:
	var main := make_main(2024, true)
	main.start_stage(4)
	main.skip_intro()
	main.spawn_timer.stop()
	check(main.boss_backdrop.modulate.a == 0.0, "[P1] 잡몹 구간에는 보스 배경 없음")
	main.stage_time = main.STAGE_LENGTH - 0.05
	await wait_frames(int(main.WARNING_TIME * 60 / 2))
	var mid: float = main.boss_backdrop.modulate.a
	check(mid > 0.2 and mid < 0.8, "[P1] 경고 동안 보스 배경이 서서히 나타남 (%.2f)" % mid)
	await wait_frames(int(main.WARNING_TIME * 60 / 2) + 10)
	check(is_equal_approx(main.boss_backdrop.modulate.a, 1.0) and main.boss_backdrop.texture.resource_path.ends_with("boss_bg_4.png"), "[P1] 보스 4 배경 표시")
	var b: Node = main.boss
	while b.entering:
		await process_frame
	# 매 프레임 맞아도 밝음↔원래가 번갈아 보여야 한다
	var bright := 0
	var normal := 0
	var switches := 0
	var last_bright := false
	for i in 60:
		if b.hp > 5:
			b.take_hit(1)
		await process_frame
		var now_bright: bool = b.modulate.r > 1.5
		if b.flash > 0.0:
			continue  # 단계 변화 깜빡임 중에는 세지 않음
		if now_bright:
			bright += 1
		else:
			normal += 1
		if now_bright != last_bright:
			switches += 1
		last_bright = now_bright
	check(bright > 3 and normal > 3 and switches >= 6, "[P1] 매 프레임 맞아도 깜빡임이 보임 (밝음 %d, 원래 %d, 바뀜 %d번)" % [bright, normal, switches])
	b.take_hit(b.hp)
	await wait_frames(int(main.BACKDROP_OUT_TIME * 60) + 5)
	check(main.boss_backdrop.modulate.a == 0.0, "[P1] 보스를 잡으면 배경이 사라짐")
	main.queue_free()
	await wait_frames(1)


## 적 죽는 폭발, 보스 연쇄 폭발, 화면 흔들림, 경고음 크기
func _test_fx() -> void:
	var main := _fresh()
	await wait_frames(1)
	check(ResourceLoader.exists("res://art/fx/explosion.png"), "[P1] 폭발 그림 있음")
	var e: Node = main._spawn_enemy("C", "turret")
	e.fire_cd = 999.0
	var pos: Vector2 = e.position
	e.take_hit(); e.take_hit(); e.take_hit(); e.take_hit()
	await wait_frames(1)
	var fxs: Array = main.effects.get_children()
	check(fxs.size() == 1 and fxs[0].position.is_equal_approx(pos), "[P1] 적이 죽은 자리에 폭발 (%d개)" % fxs.size())
	check(fxs.size() == 1 and is_equal_approx(fxs[0].scale.x, 3.0), "[P1] C형 폭발은 3배")
	var fx: Sprite2D = fxs[0]
	await wait_frames(8)
	check(is_instance_valid(fx) and fx.frame >= 1, "[P1] 폭발 장면이 넘어감 (frame %d)" % (fx.frame if is_instance_valid(fx) else -1))
	await wait_frames(20)
	check(not is_instance_valid(fx), "[P1] 폭발은 약 0.36초 뒤 사라짐")

	# 내가 맞으면 약하게 흔들림
	var p: Area2D = main.player
	p.god_mode = false
	spawn_enemy_bullet(main, p.position - Vector2(0, 40), Vector2(0, 400))
	var max_off := 0.0
	for i in 20:
		await process_frame
		max_off = maxf(max_off, main.camera.offset.length())
	check(max_off > 0.5 and max_off <= main.SHAKE_HIT[0] * 1.5, "[P1] 맞으면 화면이 약하게 흔들림 (최대 %.1f px)" % max_off)
	await wait_frames(30)
	check(main.camera.offset == Vector2.ZERO, "[P1] 흔들림은 짧게 끝남")
	p.god_mode = true

	# 보스: 연쇄 폭발 + 세게 흔들림
	var b: Node = main.skip_to_boss()
	while b.entering:
		await process_frame
	b.take_hit(b.hp)
	await wait_frames(1)
	check(main.effects.get_child_count() == main.BOSS_FX_COUNT + 1, "[P1] 보스 연쇄 폭발 %d개" % main.effects.get_child_count())
	var delayed := 0
	for f in main.effects.get_children():
		if f.delay > 0.0 and not f.visible:
			delayed += 1
	check(delayed >= main.BOSS_FX_COUNT - 1, "[P1] 연쇄 폭발은 시간차로 터짐 (대기 %d개)" % delayed)
	max_off = 0.0
	for i in 20:
		await process_frame
		max_off = maxf(max_off, main.camera.offset.length())
	check(max_off > main.SHAKE_HIT[0], "[P1] 보스 처치 때는 더 세게 흔들림 (최대 %.1f px)" % max_off)
	await wait_frames(int((main.BOSS_FX_COUNT + 1) * main.BOSS_FX_GAP * 60) + 40)
	check(main.effects.get_child_count() == 0, "[P1] 보스 폭발도 다 끝나면 사라짐")
	check(is_equal_approx(main.audio.get_node("Warning").volume_db, -10.0), "[P1] 경고음 -10 dB")
	await _free(main)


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


## 스테이지마다 적 종류·움직임이 늘어난다.
func _test_move_unlock() -> void:
	var main := _fresh()
	await wait_frames(1)
	var want := [
		[1, ["A"], ["straight", "sway"], []],
		[2, ["A", "B"], ["straight", "sway", "side"], ["aimed"]],
		[3, ["A", "B", "C"], ["straight", "sway", "side"], ["aimed"]],
		[4, ["A", "B", "C"], ["straight", "sway", "side"], ["aimed", "dive"]],
		[5, ["A", "B", "C"], ["straight", "sway", "side"], ["aimed", "dive"]],
	]
	for w in want:
		main.start_stage(w[0])
		var kinds: Array = main.available_kinds()
		kinds.sort()
		check(kinds == w[1], "[P1] 스테이지 %d 적 종류 %s" % [w[0], str(kinds)])
		check(main.available_moves("A") == w[2], "[P1] 스테이지 %d A형 움직임 %s" % [w[0], str(main.available_moves("A"))])
		check(main.available_moves("B") == w[3], "[P1] 스테이지 %d B형 움직임 %s" % [w[0], str(main.available_moves("B"))])
	main.start_stage(5)
	main.skip_intro()
	var a: Node = main._spawn_enemy("A", "straight")
	check(is_equal_approx(a.speed, 140.0 * 1.2) and is_equal_approx(a.bullet_speed, 300.0 * 1.2), "[P1] 스테이지 5: 적·적 총알 1.2배 (속도 %.0f)" % a.speed)
	await _free(main)


## 보스 5종: 등장, 쏘기, 체력에 따른 단계 변화, 체력 막대, 총알 색, 처치
func _test_bosses() -> void:
	for id in range(1, 6):
		var main := _fresh(7000 + id)
		await wait_frames(1)
		main.start_stage(id)
		var b: Node = main.skip_to_boss()
		check(b.boss_id == id and b.max_hp == b.BOSSES[id].hp, "[P1] 보스 %d 등장 (체력 %d)" % [id, b.max_hp])
		check(b.get_node("Visual").visible and b.get_node("Visual").texture != null, "[P1] 보스 %d 그림 표시" % id)
		var frames := 0
		while b.entering and frames < 400:
			await process_frame
			frames += 1
		check(not b.entering and is_equal_approx(b.position.y, b.enter_y), "[P1] 보스 %d 자리 잡음 (%d프레임)" % [id, frames])
		var before: int = main.enemy_bullets.get_child_count()
		await wait_frames(150)
		var shot: int = main.enemy_bullets.get_child_count() - before
		check(shot > 0, "[P1] 보스 %d 1단계 공격 (%d발)" % [id, shot])
		var tinted := true
		for eb in main.enemy_bullets.get_children():
			if eb.modulate != main.BOSS_BULLET_TINT:
				tinted = false
		check(tinted, "[P1] 보스 %d 총알은 분홍빛" % id)
		var thresholds: Array = b.BOSSES[id].phases
		for p in range(1, thresholds.size()):
			var target_hp := int(floor(b.max_hp * thresholds[p]))
			b.take_hit(b.hp - target_hp)
			check(b.phase == p and b.flash > 0.0, "[P1] 보스 %d 체력 %d%% 이하 → %d단계" % [id, int(thresholds[p] * 100), p + 1])
			await wait_frames(2)
			check(absf(main.boss_bar_fill.size.x / main.boss_bar.size.x - b.hp_ratio()) < 0.02, "[P1] 보스 %d 체력 막대 %.0f%%" % [id, b.hp_ratio() * 100])
			var nb: int = main.enemy_bullets.get_child_count()
			await wait_frames(120)
			check(main.enemy_bullets.get_child_count() != nb or main.sound_log.size() > 0, "[P1] 보스 %d %d단계 공격" % [id, p + 1])
		b.take_hit(b.hp)
		await wait_frames(2)
		check(main.phase == main.Phase.CLEAR and not is_instance_valid(b), "[P1] 보스 %d 처치" % id)
		check(main.enemy_bullets.get_child_count() == 0, "[P1] 보스 %d 처치 시 총알 정리" % id)
		await _free(main)
	# 패턴 확인: 보스 1의 2단계 원형 탄막은 한 번에 12발
	var m := _fresh(99)
	await wait_frames(1)
	var b1: Node = m.skip_to_boss()
	while b1.entering:
		await process_frame
	b1.take_hit(b1.hp - int(b1.max_hp * 0.6))
	var counts := []
	var last: int = m.enemy_bullets.get_child_count()
	for i in 200:
		await process_frame
		var now: int = m.enemy_bullets.get_child_count()
		if now - last >= 12:
			counts.append(now - last)
		last = now
	check(counts.size() > 0 and counts.has(12), "[P1] 보스 1 원형 탄막 12발 %s" % str(counts))
	await _free(m)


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
	var mains := 0
	for b in main.player_bullets.get_children():
		if b.get_script() == load("res://player_bullet.gd"):
			mains += 1
	check(mains == 2, "[P1] 3단계도 주무기는 2갈래 (%d발)" % mains)
	check(p.pod_count() == 3 and p.pods[0].visible and p.pods[1].visible and p.pods[2].visible, "[P1] 3단계 = 보조무기 포드 3개")
	# 연사는 초당 10발 고정: 1초(60프레임) 동안 누르고 있으면 10번 쏜다.
	await wait_frames(10)
	var shots_before: int = main.sound_log.count("Shoot")
	Input.action_press("fire")
	await wait_frames(60)
	Input.action_release("fire")
	var volleys: int = main.sound_log.count("Shoot") - shots_before
	check(volleys >= 9 and volleys <= 11 and is_equal_approx(p.fire_interval(), 0.1), "[P1] 연사 초당 10발 고정 (1초에 %d번)" % volleys)
	check(not main.DROP_WEIGHT.has("R") and p.apply_powerup("R") == "unknown", "[P1] 연사 아이템(R) 없음")

	p.god_mode = false
	spawn_enemy_bullet(main, p.position - Vector2(0, 40), Vector2(0, 400))
	await wait_frames(20)
	check(p.hp == 2 and p.shot_level == 2, "[P1] 맞으면 체력 -1, 탄 갈래 1단계↓")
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


## 금색 적(아이템을 가진 적): 나올 때 정해지고, 금색으로 보이고, 금색만 떨군다.
func _test_drops() -> void:
	var main := _fresh()
	await wait_frames(1)
	for row in [["A", "straight", 200, 8, 35], ["C", "turret", 60, 30, 55]]:
		var carriers := []
		var normals := []
		for i in row[2]:
			var e: Node = main._spawn_enemy(row[0], row[1])
			e.fire_cd = 999.0
			(carriers if e.carrier else normals).append(e)
		check(carriers.size() >= row[3] and carriers.size() <= row[4], "[P1] %s형 금색 비율 (%d마리 중 %d)" % [row[0], row[2], carriers.size()])
		var gold_look := true
		for e in carriers:
			var v: Sprite2D = e.get_node("Visual")
			if not (v.texture.resource_path.ends_with("_gold.png") or v.self_modulate == main.GOLD_TINT):
				gold_look = false
		for e in normals:
			var v: Sprite2D = e.get_node("Visual")
			if v.texture.resource_path.ends_with("_gold.png") or v.self_modulate != Color.WHITE:
				gold_look = false
		check(gold_look, "[P1] %s형: 금색 적만 금색으로 보임" % row[0])
		var before: int = main.powerups.get_child_count()
		for e in normals:
			for h in e.max_hp:
				e.take_hit()
		await wait_frames(1)  # 아이템은 다음 순간에 추가된다(call_deferred)
		check(main.powerups.get_child_count() == before, "[P1] %s형: 보통 색 적은 안 떨굼" % row[0])
		for e in carriers:
			for h in e.max_hp:
				e.take_hit()
		await wait_frames(1)
		check(main.powerups.get_child_count() - before == carriers.size(), "[P1] %s형: 금색 적은 반드시 떨굼 (%d개)" % [row[0], main.powerups.get_child_count() - before])
	var kinds := {}
	for p in main.powerups.get_children():
		kinds[p.kind] = true
	var got := kinds.keys()
	got.sort()
	check(got == ["H", "S", "W"], "[P1] 아이템은 W·H·S 3종 %s" % str(got))
	await _free(main)


## 움직임마다 다른 그림, 아이템 그림, 배경 행성·은하
func _test_art() -> void:
	var main := _fresh()
	await wait_frames(1)
	var seen := {}
	for key in main.ENEMY_LOOKS:
		var kind: String = key.split(":")[0]
		var move: String = key.split(":")[1]
		var e: Node = main._spawn_enemy(kind, move)
		var v: Sprite2D = e.get_node("Visual")
		var want: String = "res://art/sprites/enemies/%s%s.png" % [main.ENEMY_LOOKS[key], "_gold" if e.carrier else ""]
		if ResourceLoader.exists(want):
			check(v.texture.resource_path == want, "[P1] %s 그림 연결" % key)
		else:
			print("WARN 그림 없음: ", want)
		seen[v.texture.resource_path.replace("_gold", "")] = true
	check(seen.size() == main.ENEMY_LOOKS.size(), "[P1] 움직임 %d종이 모두 다른 그림 (%d종)" % [main.ENEMY_LOOKS.size(), seen.size()])
	for k in ["W", "H", "S"]:
		var it: Node = main.spawn_powerup(Vector2(100, 100), k)
		await wait_frames(1)
		var has_icon := ResourceLoader.exists("res://art/sprites/items/item_%s.png" % k.to_lower())
		check(not has_icon or (it.get_node("Icon").visible and not it.get_node("Letter").visible), "[P1] 아이템 %s 그림 표시" % k)
	var deep: Node = main.get_node("DeepSpace")
	check(deep.textures.size() == 3, "[P1] 배경 행성·은하 그림 3종 (%d)" % deep.textures.size())
	var used := {}
	for i in 3:
		var t: Sprite2D = deep.spawn()
		used[t.texture.resource_path] = true
		t.queue_free()
	check(used.size() == 3, "[P1] 행성·은하 3종이 돌아가며 나옴 (%d종)" % used.size())
	var s: Sprite2D = deep.spawn()
	var y0: float = s.position.y
	await wait_frames(60)
	var moved: float = s.position.y - y0
	check(moved > 8.0 and moved < 16.0, "[P1] 행성·은하는 별보다 느리게 내려감 (1초에 %.1f px)" % moved)
	await _free(main)


func _test_hud() -> void:
	var main := _fresh()
	await wait_frames(1)
	check(main.time_label.text.begins_with("STAGE 1") and main.time_label.text.ends_with("01:00"), "[P1] 위 가운데: 스테이지와 보스까지 남은 시간 (%s)" % main.time_label.text)
	main.stage_time = 36.6
	await wait_frames(1)
	check(main.time_label.text.ends_with("00:24"), "[P1] 남은 시간 줄어듦 (%s)" % main.time_label.text)
	main.elapsed = 83.4
	check(main.time_text() == "01:23", "[P1] 총 플레이 시간 (%s)" % main.time_text())
	var stars: Node = main.get_node("Starfield")
	var layers := 0
	for c in stars.get_children():
		if c is CPUParticles2D and c.emitting:
			layers += 1
	check(layers == 3, "[P1] 별 배경 3겹")
	check(not main.has_node("HUD/PowerPanel/RateRow"), "[P1] RATE 칸 없음")
	await _free(main)


## 스테이지별로 실제로 뽑히는 적 종류, 생성 간격(시작 → 60초), 편대 유무
func _test_unlock_order() -> void:
	var main := _fresh()
	await wait_frames(1)
	var seen := {}
	for t in [[1, ["A"]], [2, ["A", "B"]], [3, ["A", "B", "C"]]]:
		main.start_stage(t[0])
		main.skip_intro()
		seen.clear()
		for i in 300:
			seen[main._pick_kind()] = true
		var got := seen.keys()
		got.sort()
		check(got == t[1], "[P1] 스테이지 %d에서 뽑히는 적 %s" % [t[0], str(got)])
	for s in [1, 5]:
		main.start_stage(s)
		main.skip_intro()
		main.spawn_timer.stop()
		var sp: Array = main.STAGES[s - 1].spawn
		check(is_equal_approx(main.spawn_timer.wait_time, sp[0]), "[P1] 스테이지 %d 생성 간격 시작 %.1f초" % [s, sp[0]])
		main.stage_time = main.STAGE_LENGTH - 0.5
		await wait_frames(1)
		check(absf(main.spawn_timer.wait_time - sp[1]) < 0.01, "[P1] 스테이지 %d 생성 간격 끝 %.1f초 (%.2f)" % [s, sp[1], main.spawn_timer.wait_time])
	main.start_stage(1)
	main.skip_intro()
	main.stage_time = 45.0
	await wait_frames(2)
	check(main.formation_queue.is_empty() and main.formations.is_empty(), "[P1] 스테이지 1은 편대 없음")
	main.start_stage(2)
	main.skip_intro()
	main.stage_time = 20.5
	await wait_frames(2)
	check(not main.formations.is_empty(), "[P1] 스테이지 2는 20초에 편대")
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
		m.start_stage(5)  # 모든 종류·움직임이 나오는 스테이지
		m.skip_intro()
		m.stage_time = 30.0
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
	for n in ["Shoot", "EnemyHit", "Explosion", "PlayerHit", "GameOver", "Restart", "PowerUp", "Warning", "StageClear", "BGM", "BossBGM"]:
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
	check(log.find("Restart") == -1, "[P1] 로비 없이 바로 시작(테스트)할 때는 시작음 없음")
	main.show_lobby()
	check(log.count("BGM") == 2, "[P1] 로비에서 배경음악")
	main.start_game()
	check(log.has("Restart") and log.count("BGM") == 3, "[P1] 로비에서 START → 시작음 + 배경음악 다시")
	check(main.bgm.bus == &"Music" and main.boss_bgm.bus == &"Music" and main.audio.get_node("Shoot").bus == &"SFX", "[P1] 음악은 Music 버스, 효과음은 SFX 버스")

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


## 순위표: 높은 순, 10위까지, 같은 점수는 먼저 낸 기록이 위, 0점 제외, 파일로 다시 읽힘, 지우기.
func _test_records() -> void:
	var path := "user://test_records_unit.json"
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var records_script: GDScript = load("res://records.gd")
	var r = records_script.new(path)
	check(r.entries.is_empty() and r.best() == 0, "[P1] 기록: 처음엔 비어 있음")
	check(r.rank_for(0) == 0 and r.add({"name": "ZER", "score": 0}) == 0, "[P1] 기록: 0점은 남기지 않음")
	for i in 12:
		r.add({"name": "P%02d" % i, "score": (i + 1) * 100, "stage": 1, "kills": 0, "time": "00:00", "cleared": false})
	check(r.entries.size() == 10 and int(r.entries[0].score) == 1200 and int(r.entries[9].score) == 300, "[P1] 기록: 10위까지, 높은 순")
	check(r.rank_for(250) == 0 and r.rank_for(300) == 0 and r.rank_for(301) == 10, "[P1] 기록: 10위 밖 판정(같은 점수면 아래)")
	var rank: int = r.add({"name": "TIE", "score": 800, "stage": 2, "kills": 0, "time": "00:00", "cleared": false})
	check(rank == 6 and r.entries[4].name == "P07" and r.entries[5].name == "TIE", "[P1] 기록: 같은 점수는 먼저 낸 기록이 위")
	var r2 = records_script.new(path)
	check(r2.entries.size() == 10 and r2.entries[5].name == "TIE" and r2.best() == 1200, "[P1] 기록: 파일에서 다시 읽힘")
	var prev: Array = r2.preview({"name": "NEW", "score": 5000})
	check(prev.size() == 10 and prev[0].name == "NEW" and r2.entries[0].name == "P11", "[P1] 기록: 미리 보기는 저장하지 않음")
	r2.clear()
	var r3 = records_script.new(path)
	check(r3.entries.is_empty(), "[P1] 기록: 지우면 파일도 비워짐")


## 로비·기록 보기·설정·일시정지·결과창(이니셜, 순위 밖 YOU 줄). 실제 키 입력 경로로 누른다.
func _test_menus() -> void:
	var main: Node = load(MAIN_SCENE).instantiate()
	main.fixed_seed = 77
	use_test_files(main)
	root.add_child(main)
	await wait_frames(2)
	var lob = main.lobby
	check(main.screen == main.Screen.LOBBY and lob.visible and not main.hud.visible, "[P1] 로비로 시작, HUD 숨김")
	check(lob.start_btn.has_focus(), "[P1] 로비: START에 초점")
	check(not main.player.visible and main.sound_log.has("BGM"), "[P1] 로비: 우주선 숨김, 배경음악")
	await tap("pause")
	await wait_frames(60)
	check(not paused and main.enemies.get_child_count() == 0 and main.score == 0.0, "[P1] 로비에서는 게임이 진행되지 않음(ESC도 무시)")

	# 기록 보기
	main.records.add({"name": "ZZZ", "score": 5000, "stage": 3, "kills": 10, "time": "01:00", "cleared": false})
	await tap("ui_down")
	check(lob.records_btn.has_focus(), "[P1] 로비: ↓로 RECORDS")
	await tap("ui_accept")
	check(lob.records_panel.visible and lob.table.row_texts(0) == PackedStringArray(["1", "ZZZ", "5000", "ST 3"]), "[P1] 기록 보기: 1위 줄 %s" % str(lob.table.row_texts(0)))
	check(lob.table.row_texts(1)[1] == "---", "[P1] 기록 보기: 빈 순위는 ---")
	await tap("ui_cancel")
	check(lob.menu.visible and not lob.records_panel.visible and lob.records_btn.has_focus(), "[P1] 기록 보기: ESC로 메뉴")

	# 설정(로비에서)
	await tap("ui_down")
	await tap("ui_accept")
	var sm = main.settings_menu
	check(sm.visible and not lob.visible and sm.music.has_focus(), "[P1] 설정 열림(음악 막대에 초점)")
	await tap("ui_left")
	await tap("ui_left")
	var music_bus := AudioServer.get_bus_index("Music")
	check(is_equal_approx(main.settings.music, 0.9) and absf(AudioServer.get_bus_volume_db(music_bus) - linear_to_db(0.9)) < 0.01, "[P1] 설정: ←로 음악 90%%, Music 버스에 적용 (%.2f dB)" % AudioServer.get_bus_volume_db(music_bus))
	sm.sfx.value = 0.0
	check(AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")), "[P1] 설정: 효과음 0%면 SFX 버스 음소거")
	sm.sfx.value = 100.0
	check(not AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")) and sm.sfx_value.text == "100%", "[P1] 설정: 효과음 100% 복구")
	sm.clear_btn.pressed.emit()
	check(sm.confirm.visible and sm.no_btn.has_focus(), "[P1] 설정: 기록 지우기는 한 번 더 확인(NO에 초점)")
	await tap("ui_cancel")
	check(not sm.confirm.visible and main.records.entries.size() == 1 and sm.visible, "[P1] 설정: 취소하면 기록 그대로")
	sm.clear_btn.pressed.emit()
	sm.yes_btn.pressed.emit()
	check(main.records.entries.is_empty() and sm.status.visible, "[P1] 설정: YES면 기록 지움")
	await tap("ui_cancel")
	check(not sm.visible and lob.visible and lob.settings_btn.has_focus(), "[P1] 설정: ESC로 로비 복귀")
	check(lob.best_label.text == "BEST  0", "[P1] 기록을 지우면 로비 BEST도 0")
	var saved := ConfigFile.new()
	check(saved.load(main.settings_path) == OK and is_equal_approx(float(saved.get_value("audio", "music", 0.0)), 0.9), "[P1] 설정 파일 저장")
	var reread = main.GameSettings.new(main.settings_path)
	check(is_equal_approx(reread.music, 0.9) and is_equal_approx(reread.sfx, 1.0), "[P1] 설정: 다시 읽어도 그대로")

	# 시작 → 일시정지
	lob.start_btn.grab_focus()
	await tap("ui_accept")
	await wait_frames(2)
	check(main.screen == main.Screen.PLAY and main.hud.visible and main.player.visible and main.stage == 1 and not lob.visible, "[P1] START → 1스테이지")
	main.skip_intro()
	await wait_frames(30)
	await tap("pause")
	var pm = main.pause_menu
	check(paused and pm.visible and pm.resume_btn.has_focus(), "[P1] ESC → 일시정지(RESUME에 초점)")
	var t0: float = main.elapsed
	await wait_frames(30)
	check(main.elapsed == t0, "[P1] 일시정지 중에는 시간이 멈춤")
	await tap("pause")
	check(not paused and not pm.visible, "[P1] ESC 한 번 더 → 계속")
	await wait_frames(5)
	check(main.elapsed > t0, "[P1] 계속하면 다시 진행")
	await tap("pause")
	await tap("ui_down")
	await tap("ui_accept")
	check(sm.visible and paused and not pm.visible, "[P1] 일시정지 → 설정")
	await tap("ui_cancel")
	check(pm.visible and pm.settings_btn.has_focus() and paused, "[P1] 설정 닫으면 일시정지 메뉴로")

	# 로비로 나가기 → 결과창(그때까지 점수) → 이니셜
	await tap("ui_down")
	await tap("ui_accept")
	var res = main.results
	check(not paused and res.visible and main.game_over and res.title.text == "GAME OVER", "[P1] QUIT TO LOBBY → 결과창")
	var sc: int = main.run_info().score
	check(sc > 0 and res.score_label.text == str(sc) and res.stage_label.text == "ST 1", "[P1] 결과창: 이번 점수·스테이지 (%d)" % sc)
	check(res.entering and res.rank == 1, "[P1] 결과창: 1위 → 이니셜 입력")
	check(res.table.row_texts(0)[1] == "AAA" and res.table.row_texts(0)[2] == str(sc), "[P1] 결과창: 입력 중 표에 내 자리 미리 보기")
	await tap("ui_accept")
	check(res.slot == 0, "[P1] 결과창: 뜨자마자 누른 키는 무시")
	await wait_frames(int(res.INPUT_DELAY * 60) + 2)
	await tap("ui_down")
	check(res.initials() == ".AA", "[P1] 이니셜: ↓ 글자 뒤로(A → .)")
	await tap("ui_right")
	await tap("ui_up")
	await tap("move_up")
	check(res.initials() == ".CA" and res.slot == 1, "[P1] 이니셜: → 칸 이동, ↑·W 글자 앞으로 (%s)" % res.initials())
	await tap("ui_left")
	check(res.slot == 0, "[P1] 이니셜: ← 칸 이동")
	for i in 3:
		await tap("ui_accept")
	check(not res.entering and main.records.entries[0].name == ".CA", "[P1] 이니셜 확정 → 저장")
	check(res.table.highlight == res.table.rows[0] and res.hint.visible, "[P1] 결과창: 내 줄 강조 + PRESS ENTER")
	await wait_frames(20)
	await tap("fire")
	check(lob.visible and not res.visible and main.screen == main.Screen.LOBBY, "[P1] 결과창 → 로비(발사 키로도)")
	check(lob.best_label.text == "BEST  %d" % sc, "[P1] 로비 BEST에 새 기록")

	# 순위 밖이면 표 아래 YOU 줄, 저장 안 함
	for i in 10:
		main.records.add({"name": "TOP", "score": 900000 + i, "stage": 5, "kills": 0, "time": "00:00", "cleared": true})
	main.start_game()
	main.skip_intro()
	main.score = 50.0
	main.quit_to_lobby()
	check(not res.entering and res.table.you_row.visible, "[P1] 순위 밖: 이니셜 입력 없이 YOU 줄")
	check(res.table.row_texts(-1) == PackedStringArray(["--", "YOU", "50", "ST 1"]), "[P1] 순위 밖: YOU 줄 %s" % str(res.table.row_texts(-1)))
	check(res.table.row_texts(0) == PackedStringArray(["1", "TOP", "900009", "ALL"]), "[P1] 순위표 1위(다 깬 기록은 ALL)")
	check(main.records.entries.size() == 10 and main.records.entries[9].name == "TOP", "[P1] 순위 밖 기록은 저장 안 함")
	await _free(main)
