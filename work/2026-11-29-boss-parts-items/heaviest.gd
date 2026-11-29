extends "res://perf/scenario.gd"
## 어느 장면이 가장 무거운지(적 총알 수) 잰다: 대형 보스 5 부위 단계 vs 코어 열림(화남). 각 20초.


func _run() -> void:
	for mode in [true, false]:
		parts_phase = mode
		var main := make_scenario()
		await wait_frames(60)
		var total := 0
		var most := 0
		for i in 1200:
			await process_frame
			var n: int = main.enemy_bullets.get_child_count()
			total += n
			most = maxi(most, n)
		print("HEAVY %s 평균 %.1f 최대 %d" % ["부위 단계" if mode else "코어 화남", total / 1200.0, most])
		main.queue_free()
		await wait_frames(2)
	finish()
