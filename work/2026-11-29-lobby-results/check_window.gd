extends "res://tests/lib/test_case.gd"
## 창 모드에서만 볼 수 있는 것: 설정의 전체 화면 켜기/끄기, 로비 QUIT 버튼으로 종료.
## 실행: godot --path . --fixed-fps 60 --script res://work/2026-11-29-lobby-results/check_window.gd


func _run() -> void:
	var main: Node = load(MAIN_SCENE).instantiate()
	use_test_files(main)
	root.add_child(main)
	await wait_frames(10)
	main.open_settings(main.lobby)
	await wait_frames(5)
	main.settings_menu.fullscreen.button_pressed = true  # 실제 버튼 값 → toggled 신호
	await wait_frames(30)
	var full := DisplayServer.window_get_mode()
	print("CHECK fullscreen_on mode=", full, " ok=", full == DisplayServer.WINDOW_MODE_FULLSCREEN)
	main.settings_menu.fullscreen.button_pressed = false
	await wait_frames(30)
	var win := DisplayServer.window_get_mode()
	print("CHECK fullscreen_off mode=", win, " ok=", win == DisplayServer.WINDOW_MODE_WINDOWED)
	main.settings_menu.close()
	await wait_frames(5)
	print("CHECK quit_button pressing")
	main.lobby.quit_btn.pressed.emit()
	await wait_frames(120)
	print("CHECK still_running_after_quit")  # 여기까지 오면 QUIT가 안 된 것
	finish()
