extends "res://tests/lib/test_case.gd"
## P1: 게임 전반. HUD, 난이도 상승, 화면 밖 정리, 이동 범위, 재현성.


func _run() -> void:
	await _test_hud_and_difficulty()
	await _test_offscreen_cleanup()
	await _test_player_bounds()
	await _test_determinism()
	finish()


func _test_hud_and_difficulty() -> void:
	var main := make_main(1234, true)
	await wait_frames(120)
	check(main.score_label.text == "SCORE  %d" % int(main.score), "[P1] 점수 표시 갱신 (%s)" % main.score_label.text)
	check(main.spawn_timer.wait_time < 0.6, "[P1] 시간이 지나면 생성 간격 줄어듦 (%.3f)" % main.spawn_timer.wait_time)
	main.elapsed = 100.0
	await wait_frames(1)
	check(is_equal_approx(main.spawn_timer.wait_time, 0.12), "[P1] 생성 간격 하한 0.12초")
	main.queue_free()
	await wait_frames(1)


func _test_offscreen_cleanup() -> void:
	var main := make_main(1234, true)
	main.spawn_timer.stop()
	var b: Node = main.BlockScene.instantiate()
	b.setup(Vector2(40, 20), Color.WHITE, 300.0)
	b.position = Vector2(100, main.get_viewport_rect().size.y + 100)
	main.blocks.add_child(b)
	await wait_frames(3)
	check(not is_instance_valid(b), "[P1] 화면 밖 블록 삭제")
	main.queue_free()
	await wait_frames(1)


func _test_player_bounds() -> void:
	var main := make_main(1234, true)
	main.spawn_timer.stop()
	var half: float = main.player.half_width
	var view_w: float = main.get_viewport_rect().size.x
	Input.action_press("ui_left")
	await wait_frames(180)
	Input.action_release("ui_left")
	check(is_equal_approx(main.player.position.x, half), "[P1] 왼쪽 끝에서 멈춤 (x=%.1f)" % main.player.position.x)
	Input.action_press("ui_right")
	await wait_frames(240)
	Input.action_release("ui_right")
	check(is_equal_approx(main.player.position.x, view_w - half), "[P1] 오른쪽 끝에서 멈춤 (x=%.1f)" % main.player.position.x)
	main.queue_free()
	await wait_frames(1)


func _test_determinism() -> void:
	var a := make_main(4242, true)
	var b := make_main(4242, true)
	var c := make_main(999, true)
	await wait_frames(300)
	var sa := state_signature(a)
	check(sa == state_signature(b), "[P1] 같은 시드면 같은 판")
	check(sa != state_signature(c), "[P1] 다른 시드면 다른 판")
	for m in [a, b, c]:
		m.queue_free()
	await wait_frames(1)
