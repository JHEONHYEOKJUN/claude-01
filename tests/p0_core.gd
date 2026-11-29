extends "res://tests/lib/test_case.gd"
## P0: 깨지면 게임이 안 되는 핵심 흐름.
## 발사 → 적 처치·점수 / 적 총알 → 체력 감소·무적 / 체력 0 → 결과창 → 이니셜 → 로비 → 새 판.


func _run() -> void:
	var main := make_main(1234)
	main.spawn_timer.stop()
	await wait_frames(2)
	check(not main.game_over, "[P0] 시작 시 게임 오버 아님")
	check(main.player.hp == 3, "[P0] 시작 체력 3")
	check(main.cells_filled(main.hp_cells) == 3, "[P0] 체력 칸 3개 표시")

	# 1) 발사해서 바로 위의 A형 적을 잡는다
	var e: Node = main._spawn_enemy("A", "straight")
	e.position = main.player.position - Vector2(0, 200)
	e.fire_cd = 999.0  # 이 테스트에서는 쏘지 않게
	e.speed = 0.0
	var score_before: float = main.score
	Input.action_press("fire")
	var frames := 0
	while is_instance_valid(e) and frames < 60:
		await process_frame
		frames += 1
	Input.action_release("fire")
	check(not is_instance_valid(e), "[P0] 발사로 적 처치 (%d프레임)" % frames)
	check(main.kills == 1, "[P0] 처치 수 1")
	check(main.score - score_before >= 100.0, "[P0] 처치 점수 +100 (%.0f)" % (main.score - score_before))
	# 떨어진 아이템(보호막 등)이 아래 피격 검사에 끼어들지 않게 치운다.
	for it in main.powerups.get_children():
		it.queue_free()
	await wait_frames(1)

	# 2) 적 총알에 맞으면 체력 1 감소, 무적 중에는 더 안 줄어든다
	var p: Area2D = main.player
	spawn_enemy_bullet(main, p.position - Vector2(0, 60), Vector2(0, 400))
	frames = 0
	while p.hp == 3 and frames < 60:
		await process_frame
		frames += 1
	check(p.hp == 2, "[P0] 적 총알에 맞으면 체력 2")
	check(p.invuln > 0.0, "[P0] 맞은 직후 무적")
	spawn_enemy_bullet(main, p.position - Vector2(0, 40), Vector2(0, 400))
	await wait_frames(20)
	check(p.hp == 2, "[P0] 무적 중에는 체력 그대로")

	# 3) 무적이 끝난 뒤 두 번 더 맞으면 게임 오버
	for i in 2:
		await wait_frames(int(p.invuln_time * 60) + 5)
		spawn_enemy_bullet(main, p.position - Vector2(0, 40), Vector2(0, 400))
		await wait_frames(20)
	check(p.hp == 0, "[P0] 세 번 맞으면 체력 0")
	check(main.cells_filled(main.hp_cells) == 0, "[P0] 체력 칸 0개 표시")
	check(main.game_over, "[P0] 체력 0이면 게임 오버")
	check(main.results.visible, "[P0] 게임 오버 화면 표시")
	check(main.enemies.process_mode == Node.PROCESS_MODE_DISABLED, "[P0] 게임 오버 시 적 멈춤")
	var score_at_over: float = main.score
	await wait_frames(30)
	check(is_equal_approx(main.score, score_at_over), "[P0] 게임 오버 후 점수 고정")

	# 4) 결과창 → 이니셜 → 로비 → 새 판 (실제 키 입력 경로)
	var res = main.results
	check(res.visible and res.title.text == "GAME OVER", "[P0] 결과창(GAME OVER) 표시")
	check(res.entering and res.rank == 1, "[P0] 빈 순위표에서 1위 → 이니셜 입력")
	await wait_frames(int(res.INPUT_DELAY * 60) + 2)
	await tap("ui_up")  # A → B
	for i in 3:
		await tap("ui_accept")
	check(not res.entering and main.records.entries.size() == 1 and main.records.entries[0].name == "BAA", "[P0] 이니셜 BAA로 기록 저장")
	check(FileAccess.file_exists(main.records_path), "[P0] 기록 파일 저장")
	await wait_frames(20)
	await tap("ui_accept")
	await wait_frames(1)
	check(main.screen == main.Screen.LOBBY and main.lobby.visible and not res.visible, "[P0] 결과창에서 Enter → 로비")
	check(not main.hud.visible and main.enemies.get_child_count() == 0, "[P0] 로비에서는 HUD 숨김, 판 비움")
	await tap("ui_accept")  # START에 초점
	await wait_frames(2)
	check(main.screen == main.Screen.PLAY and not main.game_over, "[P0] 로비 START → 새 판")
	check(main.player.hp == 3, "[P0] 새 판 체력 3")
	check(main.enemies.get_child_count() == 0 and main.enemy_bullets.get_child_count() == 0, "[P0] 새 판 적·총알 비움")
	check(main.best > 0.0, "[P0] 새 판에도 최고 점수 표시 (%d)" % int(main.best))
	check(main.banner.visible and main.banner.text == "STAGE 1", "[P0] 새 판은 STAGE 1 글자")
	await wait_frames(int(main.INTRO_TIME * 60) + 90)
	check(main.enemies.get_child_count() > 0, "[P0] 새 판에서 적 다시 생성")
	# 다음 판과 충돌(아이템 줍기)이 섞이지 않게 먼저 치운다
	main.queue_free()
	await wait_frames(1)
	await _stage_flow()
	finish()


## 스테이지 흐름: 60초 → 경고 → 보스 → 클리어(체력 회복, 탄 갈래 유지) → 다음 스테이지,
## 게임 오버 → 결과창(이어하기 없음, 새 판은 1스테이지·점수 0·탄 갈래 0), 마지막 보스 → 엔딩(ALL CLEAR 결과창).
func _stage_flow() -> void:
	var main := make_main(4321, true)
	# 잡몹 30초 → 중간보스(잡몹 멈춤) → 처치하면 W 1개 + 잡몹 구간 다시
	main.stage_time = main.MIDBOSS_AT - 0.05
	await wait_frames(5)
	check(main.phase == main.Phase.MIDBOSS and is_instance_valid(main.boss) and main.spawn_timer.is_stopped(), "[P0] 잡몹 30초에 중간보스 등장")
	var mb: Node = main.boss
	while mb.entering:
		await process_frame
	mb.take_hit(mb.max_hp)
	await wait_frames(2)
	check(main.phase == main.Phase.MOBS and main.mid_done and not main.spawn_timer.is_stopped(), "[P0] 중간보스 처치 → 잡몹 구간 다시")
	check(main.powerups.get_child_count() == 1 and main.powerups.get_child(0).kind == "W", "[P0] 중간보스 처치 → W 1개")
	for it in main.powerups.get_children():
		it.queue_free()
	main.stage_time = main.STAGE_LENGTH - 0.05
	await wait_frames(3)
	check(main.phase == main.Phase.WARNING and main.banner.text == "WARNING", "[P0] 60초가 지나면 경고")
	check(main.spawn_timer.is_stopped(), "[P0] 경고 중에는 잡몹 생성 멈춤")
	check(main.sound_log.has("Warning"), "[P0] 경고음")
	await wait_frames(int(main.WARNING_TIME * 60) + 5)
	check(main.phase == main.Phase.BOSS and is_instance_valid(main.boss), "[P0] 경고 뒤 보스 등장")
	check(main.boss_bar.visible, "[P0] 보스 체력 막대 표시")
	var b: Node = main.boss
	var frames := 0
	while b.entering and frames < 300:
		await process_frame
		frames += 1
	main.player.shot_level = 2
	main.player.hp = 1
	main.player.god_mode = false
	var score0: float = main.score
	b.take_hit(b.max_hp)
	await wait_frames(2)
	check(main.phase == main.Phase.CLEAR and main.banner.text == "STAGE CLEAR", "[P0] 보스 처치 → STAGE CLEAR")
	check(main.score - score0 >= 2000.0, "[P0] 보스 처치 점수 (+%.0f)" % (main.score - score0))
	check(main.player.hp == 3, "[P0] 클리어하면 체력 가득")
	await wait_frames(int(main.CLEAR_TIME * 60) + 5)
	check(main.stage == 2 and main.phase == main.Phase.INTRO and main.banner.text == "STAGE 2", "[P0] 다음 스테이지(2) 시작")
	check(main.player.shot_level == 3, "[P0] 다음 스테이지에서 탄 갈래 유지(보스가 떨군 W까지 먹어 2 → 3, 지금 %d, 먹은 아이템 %d, 체력 %d)" % [main.player.shot_level, main.pickups, main.player.hp])

	# 2스테이지에서 게임 오버 → 결과창(스테이지 2) → 새 판은 1스테이지부터
	main.skip_intro()
	main.player.god_mode = false
	main.player.hp = 1
	main.player.invuln = 0.0
	spawn_enemy_bullet(main, main.player.position - Vector2(0, 40), Vector2(0, 400))
	await wait_frames(20)
	check(main.game_over and main.results.visible, "[P0] (준비) 2스테이지 게임 오버 → 결과창")
	check(main.run_info().stage == 2 and main.results.stage_label.text == "ST 2", "[P0] 결과창에 도달 스테이지 2")
	main.show_lobby()
	main.start_game()
	await wait_frames(1)
	check(main.stage == 1 and main.banner.text == "STAGE 1", "[P0] 이어하기 없음: 새 판은 1스테이지부터")
	check(main.score < 1.0 and main.player.shot_level == 0 and main.player.hp == 3, "[P0] 새 판: 점수 0, 탄 갈래 0, 체력 3")

	# 마지막 보스 → 엔딩 → 1스테이지부터
	main.start_stage(main.STAGES.size())
	main.player.god_mode = true
	var last: Node = main.skip_to_boss()
	frames = 0
	while last.entering and frames < 300:
		await process_frame
		frames += 1
	last.take_hit(last.max_hp)
	await wait_frames(2)
	check(main.banner.text == "ALL CLEAR", "[P0] 마지막 보스 처치 → ALL CLEAR")
	await wait_frames(int(main.CLEAR_TIME * 60) + 5)
	check(main.game_over and main.all_clear and main.results.title.text == "ALL CLEAR" and main.results.visible, "[P0] 엔딩 결과창(ALL CLEAR)")
	check(main.results.stage_label.text == "ALL", "[P0] 엔딩 결과창 스테이지 ALL")
	main.show_lobby()
	main.start_game()
	await wait_frames(1)
	check(main.stage == 1 and not main.all_clear, "[P0] 엔딩 뒤 새 판은 1스테이지부터")
	main.queue_free()
	await wait_frames(1)
