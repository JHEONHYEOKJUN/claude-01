extends SceneTree
## 테스트 공용 도구. 각 테스트는 이 파일을 extends 하고 _run()을 구현한다.
## 실행: godot --headless --path . --fixed-fps 60 --script res://tests/xxx.gd

const MAIN_SCENE := "res://main.tscn"

var passes := 0
var fails := 0


func _initialize() -> void:
	_start()


func _start() -> void:
	# _initialize 시점에는 트리가 아직 준비 전이라, 한 프레임 기다린 뒤 시작한다.
	await process_frame
	_run()


## 각 테스트가 덮어쓴다. 끝나면 finish()를 부른다.
func _run() -> void:
	finish()


func check(cond: bool, msg: String) -> void:
	if cond:
		passes += 1
		print("PASS ", msg)
	else:
		fails += 1
		print("FAIL ", msg)


func finish() -> void:
	Input.action_release("ui_left")
	Input.action_release("ui_right")
	print("RESULT passes=%d fails=%d" % [passes, fails])
	quit(1 if fails > 0 else 0)


## 시드를 고정한 메인 씬을 띄운다.
func make_main(seed_value: int = 1234, invincible: bool = false) -> Node:
	var main: Node = load(MAIN_SCENE).instantiate()
	main.fixed_seed = seed_value
	root.add_child(main)
	if invincible:
		main.player.hit.disconnect(main._on_player_hit)
	return main


func wait_frames(n: int) -> void:
	for i in n:
		await process_frame


## 같은 판인지 비교하기 위한 상태 요약 문자열.
func state_signature(main: Node) -> String:
	var parts := PackedStringArray()
	parts.append("score=%.2f" % main.score)
	parts.append("over=%s" % str(main.game_over))
	parts.append("player=%.1f" % main.player.position.x)
	for b in main.blocks.get_children():
		parts.append("%.1f,%.1f,%.1f" % [b.position.x, b.position.y, b.speed])
	return "|".join(parts)
