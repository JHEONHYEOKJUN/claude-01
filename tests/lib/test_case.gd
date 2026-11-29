extends SceneTree
## 테스트 공용 도구. 각 테스트는 이 파일을 extends 하고 _run()을 구현한다.
## 실행: godot --headless --path . --fixed-fps 60 --script res://tests/xxx.gd

const MAIN_SCENE := "res://main.tscn"
const InputSetup := preload("res://input_setup.gd")
## 실제 게임 창 크기. --headless에서는 창이 1152x1152로 잡히므로 맞춰 준다.
const GAME_SIZE := Vector2i(1152, 648)

var passes := 0
var fails := 0


func _initialize() -> void:
	_start()


func _start() -> void:
	# _initialize 시점에는 트리가 아직 준비 전이라, 한 프레임 기다린 뒤 시작한다.
	# 창 크기는 첫 프레임 뒤에 정해야 덮어써지지 않는다.
	await process_frame
	root.size = GAME_SIZE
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
	InputSetup.release_all()
	print("RESULT passes=%d fails=%d" % [passes, fails])
	# 씬(재생 중인 소리 포함)을 먼저 정리한 뒤 끝내야 종료 시 자원 누수 경고가 나지 않는다.
	# 헤드리스(더미 오디오)에서는 노드를 지워도 재생 중인 소리가 남으므로 먼저 멈춘다.
	for p in root.find_children("*", "AudioStreamPlayer", true, false):
		p.stop()
	for c in root.get_children():
		c.queue_free()
	await process_frame
	await process_frame
	quit(1 if fails > 0 else 0)


## 시드를 고정한 메인 씬을 띄운다. invincible이면 플레이어가 피해를 받지 않는다.
## 스테이지 시작 글자(2초)는 건너뛰고 바로 잡몹 구간에서 시작한다(skip_intro=false면 그대로).
func make_main(seed_value: int = 1234, invincible: bool = false, skip_intro: bool = true) -> Node:
	var main: Node = load(MAIN_SCENE).instantiate()
	main.fixed_seed = seed_value
	use_test_files(main)
	main.start_in_lobby = false
	root.add_child(main)
	if invincible:
		main.player.god_mode = true
	if skip_intro:
		main.skip_intro()
	return main


## 테스트용 순위표·설정 파일(실제 기록을 건드리지 않게, 매번 빈 파일에서 시작)
const TEST_RECORDS := "user://test_records.json"
const TEST_SETTINGS := "user://test_settings.cfg"


func use_test_files(main: Node) -> void:
	for f in [TEST_RECORDS, TEST_SETTINGS]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	main.records_path = TEST_RECORDS
	main.settings_path = TEST_SETTINGS


## 키 입력 하나를 실제 입력 경로로 보낸다(눌렀다 뗌). 메뉴·결과창 테스트용.
func tap(action: String) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	Input.parse_input_event(ev)
	await process_frame
	var up := InputEventAction.new()
	up.action = action
	up.pressed = false
	Input.parse_input_event(up)
	await process_frame


func wait_frames(n: int) -> void:
	for i in n:
		await process_frame


## 적 총알 하나를 원하는 위치·속도로 만든다.
func spawn_enemy_bullet(main: Node, pos: Vector2, vel: Vector2) -> Node:
	var b: Node = main.EnemyBulletScene.instantiate()
	b.position = pos
	b.velocity = vel
	main.enemy_bullets.add_child(b)
	return b


## 같은 판인지 비교하기 위한 상태 요약 문자열.
func state_signature(main: Node) -> String:
	var parts := PackedStringArray()
	parts.append("stage=%d,%d,%.2f" % [main.stage, main.phase, main.stage_time])
	parts.append("score=%.2f" % main.score)
	parts.append("kills=%d" % main.kills)
	parts.append("over=%s" % str(main.game_over))
	parts.append("hp=%d" % main.player.hp)
	parts.append("lv=%d" % main.player.shot_level)
	parts.append("pickups=%d" % main.pickups)
	parts.append("player=%.1f,%.1f" % [main.player.position.x, main.player.position.y])
	for e in main.enemies.get_children():
		parts.append("%s:%.1f,%.1f,%d,%s" % [e.kind, e.position.x, e.position.y, e.hp, "G" if e.carrier else "-"])
	for b in main.enemy_bullets.get_children():
		parts.append("eb:%.1f,%.1f" % [b.position.x, b.position.y])
	for p in main.powerups.get_children():
		parts.append("pu:%s:%.1f,%.1f" % [p.kind, p.position.x, p.position.y])
	for b in main.bosses.get_children():
		# 중간보스는 단계(phase), 대형 보스는 부위 수·코어 열림으로 상태를 적는다.
		var extra := str(b.get("phase"))
		if b.get("parts") != null:
			extra = "parts%d,core%s" % [b.alive_parts().size(), "closed" if b.core.shielded else "open"]
		parts.append("boss%d:%.1f,%.1f,%d,%s" % [b.boss_id, b.position.x, b.position.y, b.hp, extra])
	return "|".join(parts)
