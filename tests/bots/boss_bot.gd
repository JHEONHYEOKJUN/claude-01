extends "res://tests/lib/test_case.gd"
## 보스(전투 구간)마다 봇이 화면 없이 싸운다.
## - 조작은 플레이어 입력(ui_left / ui_right)만 쓴다. 게임 내부 값은 바꾸지 않는다.
## - 판단에는 화면에 보이는 정보(블록 위치·크기·속도, 내 위치)만 쓴다.
## - 깼는지, 걸린 시간(게임 시간), 잃은 체력을 tests/results/bot_log.csv에 남긴다.
##
## 보스를 추가하면 ENCOUNTERS에 한 줄 넣는다.
##   scene: 띄울 씬 / goal_seconds: 이만큼 버티면 클리어 / max_hp: 최대 체력
##   seeds: 같은 조건으로 재현할 시드 목록

const ENCOUNTERS := [
	{"name": "sky_dodge_survival", "scene": "res://main.tscn", "goal_seconds": 60.0, "max_hp": 1, "seeds": [11, 22, 33]},
]
const LOG_PATH := "res://tests/results/bot_log.csv"
const SHIP_HALF_W := 22.0
const SHIP_HALF_H := 14.0
const SAFE_MARGIN := 8.0
const LOOKAHEAD := 1.2


func _run() -> void:
	var rows: Array[String] = []
	var cleared_all := true
	for enc in ENCOUNTERS:
		for seed_value in enc.seeds:
			var r := await _fight(enc, seed_value)
			var line := "%s,%s,%d,%s,%.2f,%d,%d" % [
				Time.get_datetime_string_from_system(), enc.name, seed_value,
				"cleared" if r.cleared else "failed", r.time, r.hp_lost, enc.max_hp]
			rows.append(line)
			print("BOT %s seed=%d -> %s  시간 %.2fs  잃은 체력 %d/%d" % [
				enc.name, seed_value, "클리어" if r.cleared else "실패", r.time, r.hp_lost, enc.max_hp])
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
	var hp_lost := 0
	while true:
		await process_frame
		if main.game_over:
			hp_lost = enc.max_hp
			break
		if main.elapsed >= enc.goal_seconds:
			break
		_steer(main)
	var result := {"cleared": not main.game_over, "time": main.elapsed, "hp_lost": hp_lost}
	Input.action_release("ui_left")
	Input.action_release("ui_right")
	main.queue_free()
	await process_frame
	return result


## 후보 위치마다 위험도를 매기고 가장 안전한 곳으로 이동한다.
func _steer(main: Node) -> void:
	var p: Vector2 = main.player.position
	var speed: float = main.player.speed
	var view_w: float = main.get_viewport_rect().size.x
	var half := SHIP_HALF_W + SAFE_MARGIN
	var best_x := p.x
	var best_cost := INF
	var x := half
	while x <= view_w - half:
		var cost := absf(x - p.x) * 0.002 + _danger(main, p, speed, half, x)
		if cost < best_cost:
			best_cost = cost
			best_x = x
		x += 8.0
	var dx := best_x - p.x
	Input.action_release("ui_left")
	Input.action_release("ui_right")
	if dx < -4.0:
		Input.action_press("ui_left")
	elif dx > 4.0:
		Input.action_press("ui_right")


func _danger(main: Node, p: Vector2, speed: float, half: float, x: float) -> float:
	var danger := 0.0
	var ship_top := p.y - SHIP_HALF_H
	var ship_bottom := p.y + SHIP_HALF_H
	for b in main.blocks.get_children():
		var size: Vector2 = b.get_node("Visual").size
		var top: float = b.position.y - size.y / 2.0
		var bottom: float = b.position.y + size.y / 2.0
		if top > ship_bottom:
			continue  # 이미 지나감
		var t_arrive: float = maxf(0.0, ship_top - bottom) / b.speed
		if t_arrive > LOOKAHEAD:
			continue
		var t_leave: float = (ship_bottom - top) / b.speed
		var left: float = b.position.x - size.x / 2.0 - half
		var right: float = b.position.x + size.x / 2.0 + half
		if x >= left and x <= right:
			danger += 1000.0 / (1.0 + t_arrive * 4.0)
			continue
		# 가는 길에 블록 기둥을 지나가는 시간이 블록이 내려오는 시간과 겹치는가
		var lo := minf(p.x, x)
		var hi := maxf(p.x, x)
		if hi >= left and lo <= right:
			var t_enter := maxf(0.0, minf(absf(left - p.x), absf(right - p.x))) / speed
			if p.x >= left and p.x <= right:
				t_enter = 0.0
			var t_exit := maxf(absf(left - p.x), absf(right - p.x)) / speed
			if t_enter <= t_leave and t_exit >= t_arrive:
				danger += 500.0
	return danger


func _append_log(rows: Array[String]) -> void:
	var path := ProjectSettings.globalize_path(LOG_PATH)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var is_new := not FileAccess.file_exists(path)
	var f := FileAccess.open(path, FileAccess.READ_WRITE if not is_new else FileAccess.WRITE)
	if f == null:
		print("FAIL 봇 기록 파일을 열 수 없음: ", path)
		fails += 1
		return
	if is_new:
		f.store_line("date,encounter,seed,result,time_s,hp_lost,max_hp")
	else:
		f.seek_end()
	for r in rows:
		f.store_line(r)
	f.close()
