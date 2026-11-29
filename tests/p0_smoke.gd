extends "res://tests/lib/test_case.gd"
## P0: 메인 씬이 오류 없이 뜨고 돌아가는가.
## (스크립트 오류는 실행기(run.ps1)가 출력에서 따로 잡는다.)


func _run() -> void:
	var main := make_main(1234)
	check(main.is_inside_tree(), "[P0] 메인 씬 로드")
	check(main.player != null and main.enemies != null and main.enemy_bullets != null and main.player_bullets != null, "[P0] 필수 노드 존재")
	for action in ["move_left", "move_right", "move_up", "move_down", "fire", "mute", "pause"]:
		check(InputMap.has_action(action), "[P0] 입력 동작 등록: %s" % action)
	await wait_frames(300)
	check(is_instance_valid(main), "[P0] 300프레임 동안 살아 있음")
	check(main.score > 0.0, "[P0] 게임 진행됨 (score %d)" % int(main.score))
	check(main.enemies.get_child_count() > 0, "[P0] 적 등장 (%d)" % main.enemies.get_child_count())
	main.queue_free()
	await wait_frames(1)

	# 실제 게임처럼 로비로 시작 → START
	var game: Node = load(MAIN_SCENE).instantiate()
	use_test_files(game)
	root.add_child(game)
	await wait_frames(2)
	check(game.screen == game.Screen.LOBBY and game.lobby.visible, "[P0] 실행하면 로비")
	game.lobby.start_btn.pressed.emit()
	await wait_frames(150)
	check(game.screen == game.Screen.PLAY and game.score > 0.0, "[P0] 로비 START → 게임 진행 (score %d)" % int(game.score))
	finish()
