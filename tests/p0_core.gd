extends "res://tests/lib/test_case.gd"
## P0: 깨지면 게임이 안 되는 핵심 흐름. 충돌 → 게임 오버 → 재시작.


func _run() -> void:
	var main := make_main(1234)
	await wait_frames(5)
	check(not main.game_over, "[P0] 시작 시 게임 오버 아님")
	check(not main.game_over_panel.visible, "[P0] 시작 시 게임 오버 화면 숨김")

	# 플레이어 바로 위에 블록을 하나 떨어뜨린다.
	main.spawn_timer.stop()
	var b: Node = main.BlockScene.instantiate()
	b.setup(Vector2(60, 30), Color.RED, 400.0)
	b.position = main.player.position - Vector2(0, 120)
	main.blocks.add_child(b)

	var frames := 0
	while not main.game_over and frames < 200:
		await process_frame
		frames += 1
	check(main.game_over, "[P0] 블록에 맞으면 게임 오버 (%d프레임)" % frames)
	check(main.game_over_panel.visible, "[P0] 게임 오버 화면 표시")
	check(main.blocks.process_mode == Node.PROCESS_MODE_DISABLED, "[P0] 게임 오버 시 블록 멈춤")

	var score_at_over: float = main.score
	await wait_frames(30)
	check(is_equal_approx(main.score, score_at_over), "[P0] 게임 오버 후 점수 고정")

	main._reset()
	await wait_frames(2)
	check(not main.game_over, "[P0] 재시작하면 게임 오버 해제")
	check(main.blocks.get_child_count() == 0, "[P0] 재시작하면 블록 비움")
	check(main.best > 0.0, "[P0] 재시작해도 최고 점수 유지 (%d)" % int(main.best))
	await wait_frames(60)
	check(main.blocks.get_child_count() > 0, "[P0] 재시작 후 블록 다시 생성")
	finish()
