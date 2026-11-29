extends SceneTree
## 일회 제작 스크립트(이력). 다시 돌리지 않는다. AGENTS.md 0-2 참고.
## 스테이지용 소리 2개 → res://audio/warning.wav, res://audio/stage_clear.wav
## (author_sounds-once.gd와 같은 방식: 22050Hz 16비트 모노 8비트풍)
##   warning     : 높낮이가 번갈아 울리는 경보음 3번(약 1.5초)
##   stage_clear : 올라가는 아르페지오 + 마지막 음 길게(약 1.1초)

const RATE := 22050


func _initialize() -> void:
	_save("warning", _warning(), 0.75)
	_save("stage_clear", _clear(), 0.75)
	quit()


func _sq(phase: float, duty: float) -> float:
	return 1.0 if fposmod(phase, 1.0) < duty else -1.0


func _warning() -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for rep in 3:
		for half in 2:
			var f := 880.0 if half == 0 else 660.0
			var d := 0.22
			var phase := 0.0
			for i in int(d * RATE):
				var t := float(i) / RATE
				phase += f / RATE
				out.append(_sq(phase, 0.5) * minf(1.0, t / 0.004) * (1.0 if t < d - 0.01 else (d - t) / 0.01))
		for i in int(0.06 * RATE):
			out.append(0.0)
	return out


func _clear() -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var notes := [523.25, 659.26, 783.99, 1046.5, 1318.51]
	var lens := [0.09, 0.09, 0.09, 0.09, 0.6]
	for n in notes.size():
		var f: float = notes[n]
		var d: float = lens[n]
		var phase := 0.0
		for i in int(d * RATE):
			var t := float(i) / RATE
			phase += f / RATE
			var tri := 4.0 * absf(fposmod(phase, 1.0) - 0.5) - 1.0
			out.append((_sq(phase, 0.25) * 0.55 + tri * 0.45) * minf(1.0, t / 0.004) * (1.0 - t / d * 0.8))
	return out


func _save(name: String, samples: PackedFloat32Array, peak_target: float) -> void:
	var peak := 0.0
	for v in samples:
		peak = maxf(peak, absf(v))
	var gain := peak_target / peak
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(round(clampf(samples[i] * gain, -1.0, 1.0) * 32767.0)))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.data = bytes
	var err := s.save_to_wav(ProjectSettings.globalize_path("res://audio/%s.wav" % name))
	print("SOUND %s %.2fs %s" % [name, float(samples.size()) / RATE, "OK" if err == OK else "SAVE_ERROR %d" % err])
