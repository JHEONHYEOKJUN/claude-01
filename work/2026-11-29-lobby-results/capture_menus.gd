extends "res://tests/lib/test_case.gd"
## 확인용 캡처(창 모드, --fixed-fps 60): 로비, 기록 보기, 설정, 일시정지, 결과창(이니셜 입력 중·확정 뒤·순위 밖).
## 순위표는 테스트 파일(user://test_records.json)에 예시 기록을 넣어 쓴다(실제 기록은 건드리지 않음).
## 실행: godot --path . --fixed-fps 60 --script res://work/2026-11-29-lobby-results/capture_menus.gd

const OUT := "res://work/2026-11-29-lobby-results/"


func _shot(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT + file_name))
	print("SHOT ", file_name)


func _run() -> void:
	var main: Node = load(MAIN_SCENE).instantiate()
	main.fixed_seed = 2024
	use_test_files(main)
	root.add_child(main)
	await wait_frames(5)
	var names := ["ACE", "JHK", "ZAP", "MAX", "SKY", "NOV", "RAY", "BOB", "KIM"]
	for i in names.size():
		main.records.add({"name": names[i], "score": 42000 - i * 4100, "stage": 5 - i / 2, "kills": 300 - i * 25, "time": "05:00", "cleared": i == 0})
	main.lobby.open(main.records)
	await wait_frames(30)
	await _shot("1-lobby.png")
	main.lobby.show_records()
	await wait_frames(20)
	await _shot("2-records.png")
	main.lobby.back_to_menu()
	main.open_settings(main.lobby)
	await wait_frames(20)
	await _shot("3-settings.png")
	main.settings_menu.close()

	main.start_game()
	main.skip_intro()
	main.player.god_mode = true
	Input.action_press("fire")
	await wait_frames(240)
	Input.action_release("fire")
	main.score = 23456.0
	main.pause_game()
	await wait_frames(10)
	await _shot("4-pause.png")
	main.quit_to_lobby()
	await wait_frames(50)
	var res = main.results
	res.letters = [9, 7, 10]  # J H K
	res.slot = 2
	res._refresh_entry()
	await wait_frames(4)
	await _shot("5-results-entry.png")
	res._confirm()
	await wait_frames(4)
	await _shot("6-results-saved.png")
	res.hide()
	main.show_lobby()

	main.start_game()
	main.skip_intro()
	main.score = 777.0
	main._on_player_died()
	await wait_frames(50)
	await _shot("7-results-unranked.png")
	finish()
