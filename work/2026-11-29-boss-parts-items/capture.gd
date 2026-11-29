extends "res://tests/lib/test_case.gd"
## 확인용 캡처(창 모드, --fixed-fps 60). 인자: 스테이지 번호(기본 1), 파일 앞머리(기본 "shot")
## 대형 보스 등장 뒤 / 부위 하나 부순 뒤 / 코어 열림, 중간보스, 아이템 몹(빛 알갱이)·아이템 캡슐·방패를 찍는다.
## 실행: godot --path . --fixed-fps 60 --script res://work/2026-11-29-boss-parts-items/capture.gd -- 1 r0

const OUT := "res://work/2026-11-29-boss-parts-items/"


func _shot(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT + file_name))
	print("SHOT ", file_name)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var st := int(args[0]) if args.size() > 0 else 1
	var tag: String = args[1] if args.size() > 1 else "shot"
	var main := make_main(4242, true)
	main.start_stage(st, false)
	main.skip_intro()
	main.player.shot_level = 3
	main.player.update_pods()
	main.spawn_timer.stop()

	# 아이템 몹 3종(빛 알갱이) + 아이템 캡슐 3종 + 방패
	for i in 3:
		var e: Node = main.spawn_carrier({"kind": ["A", "B", "C"][i], "move": "straight", "x": 0.25 + 0.15 * i, "item": "W"})
		e.position.y = 200
		e.speed = 0.0
		e.fire_cd = 999.0
	var plain: Node = main._spawn_enemy("A", "straight")
	plain.position = Vector2(860, 200)
	plain.speed = 0.0
	plain.fire_cd = 999.0
	for i in 3:
		var p: Node = main.spawn_powerup(Vector2(420 + 90 * i, 330), ["W", "H", "S"][i])
		p.speed = 0.0
	main.player.position = Vector2(576, 520)
	main.player.apply_powerup("S")
	await wait_frames(20)
	await _shot("%s-items-stage%d.png" % [tag, st])
	main.start_stage(st, true)
	main.skip_intro()
	main.spawn_timer.stop()

	# 중간보스
	var mid: Node = main.skip_to_midboss()
	while mid.entering:
		await process_frame
	await wait_frames(60)
	await _shot("%s-midboss-stage%d.png" % [tag, st])
	mid.take_hit(mid.hp)
	await wait_frames(30)

	# 대형 보스
	for c in [main.enemy_bullets, main.enemies, main.powerups]:
		for n in c.get_children():
			n.queue_free()
	var b: Node = main.skip_to_boss()
	while b.entering:
		await process_frame
	main.player.position = Vector2(576, 560)
	Input.action_press("fire")
	await wait_frames(90)
	await _shot("%s-boss-stage%d.png" % [tag, st])
	var ps: Array = b.alive_parts()
	ps[0].take_hit(ps[0].hp)
	await wait_frames(20)
	await _shot("%s-boss-part-broken-stage%d.png" % [tag, st])
	b.debug_break_parts()
	await wait_frames(70)
	await _shot("%s-boss-core-open-stage%d.png" % [tag, st])
	Input.action_release("fire")
	finish()
