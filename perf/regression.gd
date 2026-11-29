extends "res://perf/scenario.gd"
## 회귀 테스트: 성능을 고치기 전과 후의 게임 결과가 같은지 비교한다.
## 같은 시드·같은 고정 프레임으로 1800프레임을 돌리고, 60프레임마다 상태를 요약해서 해시를 만든다.
## 기준은 perf/baseline_state.json. 기준을 일부러 바꿀 때만: -- --update-baseline

const FRAMES := 1800
const CHECK_EVERY := 60
const BASELINE := "res://perf/baseline_state.json"


func _run() -> void:
	var main := make_scenario()
	var sigs := PackedStringArray()
	for i in FRAMES:
		await process_frame
		if (i + 1) % CHECK_EVERY == 0:
			sigs.append(state_signature(main))
	var digest := "\n".join(sigs).sha256_text()
	var path := ProjectSettings.globalize_path(BASELINE)
	var update := OS.get_cmdline_user_args().has("--update-baseline")

	if update or not FileAccess.file_exists(path):
		var f := FileAccess.open(path, FileAccess.WRITE)
		f.store_string(JSON.stringify({
			"seed": SEED, "start_elapsed": START_ELAPSED, "frames": FRAMES,
			"hash": digest, "checkpoints": sigs.size(),
			"first_checkpoint": sigs[0], "created": Time.get_datetime_string_from_system()}, "  "))
		f.close()
		print("BASELINE 기준을 새로 저장함 (%s)" % digest.substr(0, 12))
		check(true, "[회귀] 기준 생성")
		finish()
		return

	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	check(data.hash == digest, "[회귀] 바꾸기 전과 결과가 같음 (기준 %s / 지금 %s)" % [str(data.hash).substr(0, 12), digest.substr(0, 12)])
	if data.hash != digest:
		print("  기준 첫 체크포인트: ", data.get("first_checkpoint", ""))
		print("  지금 첫 체크포인트: ", sigs[0])
	finish()
