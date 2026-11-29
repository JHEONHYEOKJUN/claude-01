extends "res://tests/lib/test_case.gd"
## 보스(전투 구간)마다 봇이 화면 없이 싸운다.
## - 조작은 플레이어 입력(move_left/right/up/down, fire)만 쓴다. 게임 내부 값은 바꾸지 않는다.
## - 판단에는 화면에 보이는 정보(적·적 총알의 위치와 속도, 내 위치)만 쓴다.
## - 깼는지, 걸린 시간(게임 시간), 잃은 체력, 처치 수를 tests/results/bot_log.csv에 남긴다.
##
## 보스를 추가하면 ENCOUNTERS에 한 줄 넣는다.
##   scene: 띄울 씬 / goal_seconds: 이만큼 버티면 클리어 / seeds: 같은 조건으로 재현할 시드 목록

const ENCOUNTERS := [
	{"name": "shooter_survival", "scene": "res://main.tscn", "goal_seconds": 60.0, "seeds": [11, 22, 33]},
]
const LOG_PATH := "res://tests/results/bot_log.csv"
const LOG_HEADER := "date,encounter,seed,result,time_s,hp_lost,max_hp,kills,pickups,shot_lv,rate_lv"
const PLAYER_RADIUS := 14.0
const LOOK_TIMES := [0.08, 0.16, 0.25, 0.35, 0.5]
const DIRS := [
	Vector2.ZERO, Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN,
	Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1),
]


func _run() -> void:
	var rows: Array[String] = []
	var cleared_all := true
	for enc in ENCOUNTERS:
		for seed_value in enc.seeds:
			var r := await _fight(enc, seed_value)
			rows.append("%s,%s,%d,%s,%.2f,%d,%d,%d,%d,%d,%d" % [
				Time.get_datetime_string_from_system(), enc.name, seed_value,
				"cleared" if r.cleared else "failed", r.time, r.hp_lost, r.max_hp, r.kills,
				r.pickups, r.shot_lv, r.rate_lv])
			print("BOT %s seed=%d -> %s  시간 %.2fs  잃은 체력 %d/%d  처치 %d  아이템 %d  끝 단계 SHOT %d RATE %d" % [
				enc.name, seed_value, "클리어" if r.cleared else "실패", r.time, r.hp_lost, r.max_hp, r.kills,
				r.pickups, r.shot_lv, r.rate_lv])
			if not r.cleared:
				cleared_all = false
	_append_log(rows)
	if not cleared_all:
		print("WARN 봇이 못 깬 판이 있음 (밸런스 확인 필요, 테스트 실패는 아님)")
	finish()


func _fight(enc: Dictionary, seed_value: int) -> Dictionary:
	var main: Node = load(enc.scene).instantiate()
	main.fixed_seed = seed_value
	root.add_child(main)
	await process_frame
	Input.action_press("fire")
	while true:
		await process_frame
		if main.game_over or main.elapsed >= enc.goal_seconds:
			break
		_steer(main)
	var result := {
		"cleared": not main.game_over, "time": main.elapsed,
		"hp_lost": main.player.max_hp - maxi(main.player.hp, 0), "max_hp": main.player.max_hp,
		"kills": main.kills, "pickups": main.pickups,
		"shot_lv": main.player.shot_level, "rate_lv": main.player.rate_level,
	}
	InputSetup.release_all()
	main.queue_free()
	await process_frame
	return result


## 9방향(정지 포함)마다 앞으로 0.5초 동안 부딪힐 위험을 계산하고, 가장 안전한 쪽으로 간다.
## 위험이 비슷하면 아이템 쪽으로, 없으면 가장 가까운 적 아래(쏘기 좋은 자리)로 간다.
func _steer(main: Node) -> void:
	var p: Vector2 = main.player.position
	var spd: float = main.player.speed
	var half: Vector2 = main.player.half_size
	var view: Vector2 = main.get_viewport_rect().size

	var threats := []
	for b in main.enemy_bullets.get_children():
		threats.append([b.position, b.velocity, 6.0])
	var aim_x := view.x / 2.0
	var lowest := -INF
	for e in main.enemies.get_children():
		threats.append([e.position, e.velocity, e.half_width])
		if e.position.y > lowest and e.position.y < p.y - 80.0:
			lowest = e.position.y
			aim_x = e.position.x
	var home_y := view.y - 90.0
	# 화면 아래쪽 절반에 있는 가장 가까운 아이템을 목표로 삼는다(보이는 정보만 씀).
	var item_pos := Vector2.INF
	for it in main.powerups.get_children():
		if it.position.y > view.y * 0.4 and (item_pos == Vector2.INF or p.distance_to(it.position) < p.distance_to(item_pos)):
			item_pos = it.position
	if item_pos != Vector2.INF:
		aim_x = item_pos.x
		home_y = clampf(item_pos.y + 40.0, view.y * 0.5, view.y - half.y)

	var best_dir := Vector2.ZERO
	var best_cost := INF
	for d in DIRS:
		var dir: Vector2 = d.normalized()
		var cost := 0.0
		var pp := p
		for t in LOOK_TIMES:
			pp = p + dir * spd * t
			pp.x = clampf(pp.x, half.x, view.x - half.x)
			pp.y = clampf(pp.y, half.y, view.y - half.y)
			var weight: float = 1.0 / (1.0 + t * 6.0)
			for th in threats:
				var tp: Vector2 = th[0] + th[1] * t
				var r: float = th[2] + PLAYER_RADIUS
				var dist := pp.distance_to(tp)
				if dist < r:
					cost += 1000.0 * weight
				elif dist < r + 24.0:
					cost += 40.0 * weight
		cost += absf(pp.x - aim_x) * 0.03 + absf(pp.y - home_y) * 0.02
		if cost < best_cost:
			best_cost = cost
			best_dir = d

	for a in ["move_left", "move_right", "move_up", "move_down"]:
		Input.action_release(a)
	if best_dir.x < 0.0: Input.action_press("move_left")
	if best_dir.x > 0.0: Input.action_press("move_right")
	if best_dir.y < 0.0: Input.action_press("move_up")
	if best_dir.y > 0.0: Input.action_press("move_down")


func _append_log(rows: Array[String]) -> void:
	var path := ProjectSettings.globalize_path(LOG_PATH)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	# 기록 형식(첫 줄)이 바뀌었으면 옛 파일은 이름을 바꿔 보관하고 새로 시작한다.
	if FileAccess.file_exists(path):
		var old_header := FileAccess.get_file_as_string(path).get_slice("\n", 0).strip_edges()
		if old_header != LOG_HEADER:
			var stamp := Time.get_datetime_string_from_system().replace(":", "").replace("-", "")
			DirAccess.rename_absolute(path, path.get_basename() + "_until_%s.csv" % stamp)
	var is_new := not FileAccess.file_exists(path)
	var f := FileAccess.open(path, FileAccess.READ_WRITE if not is_new else FileAccess.WRITE)
	if f == null:
		print("FAIL 봇 기록 파일을 열 수 없음: ", path)
		fails += 1
		return
	if is_new:
		f.store_line(LOG_HEADER)
	else:
		f.seek_end()
	for r in rows:
		f.store_line(r)
	f.close()
