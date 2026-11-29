extends SceneTree
## 일회 제작 스크립트(이력). 다시 돌리지 않는다. AGENTS.md 0-2 참고.
## 파워업 먹는 소리 1개 → res://audio/powerup.wav (author_sounds-once.gd와 같은 방식: 22050Hz 16비트 모노)
## 짧게 올라가는 아르페지오(E5 G5 B5 E6) + 끝에 반짝임.

const RATE := 22050


func _initialize() -> void:
	var out := PackedFloat32Array()
	var notes := [659.26, 783.99, 987.77, 1318.51]
	var lens := [0.045, 0.045, 0.045, 0.12]
	for n in notes.size():
		var f: float = notes[n]
		var d: float = lens[n]
		var phase := 0.0
		for i in int(d * RATE):
			var t := float(i) / RATE
			phase += f / RATE
			var sq := 1.0 if fposmod(phase, 1.0) < 0.25 else -1.0
			var tri := 4.0 * absf(fposmod(phase * 2.0, 1.0) - 0.5) - 1.0
			out.append((sq * 0.6 + tri * 0.4) * minf(1.0, t / 0.003) * (1.0 - t / d * 0.7))
	var peak := 0.0
	for v in out:
		peak = maxf(peak, absf(v))
	var gain := 0.7 / peak
	var bytes := PackedByteArray()
	bytes.resize(out.size() * 2)
	for i in out.size():
		bytes.encode_s16(i * 2, int(round(clampf(out[i] * gain, -1.0, 1.0) * 32767.0)))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.data = bytes
	var err := s.save_to_wav(ProjectSettings.globalize_path("res://audio/powerup.wav"))
	print("SOUND powerup %.2fs peak 0.70 %s" % [float(out.size()) / RATE, "OK" if err == OK else "SAVE_ERROR %d" % err])
	quit()
