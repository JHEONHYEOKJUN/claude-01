extends SceneTree
## 일회 제작 스크립트(이력). 다시 돌리지 않는다. AGENTS.md 0-2 참고.
## 8비트 효과음 6종 + 배경음악 1곡을 합성해서 res://audio/*.wav로 저장한다.
## 22050Hz, 16비트, 모노. 각 소리를 만든 뒤 최댓값을 맞추고 길이·최댓값·RMS를 출력한다.

const RATE := 22050
const SEMI := {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}

var rng := RandomNumberGenerator.new()


func _initialize() -> void:
	rng.seed = 20261129
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://audio"))
	_save("shoot", _shoot(), 0.55)
	_save("enemy_hit", _enemy_hit(), 0.6)
	_save("explosion", _explosion(), 0.9)
	_save("player_hit", _player_hit(), 0.85)
	_save("game_over", _arp(["G4", "E4", "C4", "G3"], [0.16, 0.16, 0.16, 0.45], 0.5), 0.8)
	_save("restart", _arp(["C5", "E5", "G5", "C6"], [0.07, 0.07, 0.07, 0.16], 0.25), 0.7)
	_save("bgm", _bgm(), 0.8)
	print("SOUNDS_OK")
	quit()


# ---------- 파형 ----------
func _sq(phase: float, duty: float) -> float:
	return 1.0 if fposmod(phase, 1.0) < duty else -1.0


func _tri(phase: float) -> float:
	return 4.0 * absf(fposmod(phase, 1.0) - 0.5) - 1.0


func _freq(note: String) -> float:
	var midi: int = 12 * (int(note.substr(note.length() - 1)) + 1) + int(SEMI[note.substr(0, 1)])
	return 440.0 * pow(2.0, (midi - 69) / 12.0)


# ---------- 효과음 ----------
func _shoot() -> PackedFloat32Array:
	var d := 0.07
	var out := PackedFloat32Array()
	var phase := 0.0
	for i in int(d * RATE):
		var t := float(i) / RATE
		var f := 1400.0 * pow(600.0 / 1400.0, t / d)
		phase += f / RATE
		out.append(_sq(phase, 0.25) * pow(1.0 - t / d, 2.0))
	return out


func _enemy_hit() -> PackedFloat32Array:
	var d := 0.06
	var out := PackedFloat32Array()
	var phase := 0.0
	for i in int(d * RATE):
		var t := float(i) / RATE
		phase += lerpf(520.0, 300.0, t / d) / RATE
		out.append((_sq(phase, 0.5) * 0.7 + rng.randf_range(-1, 1) * 0.3) * (1.0 - t / d))
	return out


func _explosion() -> PackedFloat32Array:
	var d := 0.45
	var out := PackedFloat32Array()
	var hold := 0.0
	var held := 0.0
	var phase := 0.0
	for i in int(d * RATE):
		var t := float(i) / RATE
		# 노이즈를 점점 길게 붙잡아서 낮게 가라앉는 소리를 만든다
		var hold_len := lerpf(1.0, 14.0, t / d)
		hold += 1.0
		if hold >= hold_len:
			hold = 0.0
			held = rng.randf_range(-1, 1)
		phase += lerpf(120.0, 40.0, t / d) / RATE
		out.append((held * 0.75 + _sq(phase, 0.5) * 0.25) * pow(1.0 - t / d, 2.0))
	return out


func _player_hit() -> PackedFloat32Array:
	var d := 0.3
	var out := PackedFloat32Array()
	var phase := 0.0
	for i in int(d * RATE):
		var t := float(i) / RATE
		var f := lerpf(300.0, 70.0, t / d) * (1.0 + 0.06 * sin(TAU * 30.0 * t))
		phase += f / RATE
		out.append((_sq(phase, 0.5) * 0.8 + rng.randf_range(-1, 1) * 0.2) * (1.0 - t / d))
	return out


func _arp(notes: Array, lens: Array, duty: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for n in notes.size():
		var f := _freq(notes[n])
		var d: float = lens[n]
		var phase := 0.0
		for i in int(d * RATE):
			var t := float(i) / RATE
			phase += f / RATE
			var env := minf(1.0, t / 0.005) * (1.0 - t / d)
			out.append((_sq(phase, duty) * 0.7 + _tri(phase) * 0.3) * env)
	return out


# ---------- 배경음악: C장조 150BPM, 8마디, 8분음표 ----------
const MELODY := [
	"E4 G4 C5 G4 E4 G4 A4 G4",  # C
	"D4 G4 B4 G4 D4 G4 A4 B4",  # G
	"C5 B4 A4 E4 A4 B4 C5 E5",  # Am
	"C5 A4 F4 A4 C5 D5 C5 A4",  # F
	"E4 G4 C5 E5 D5 C5 G4 E4",  # C
	"D4 G4 B4 D5 B4 G4 D4 G4",  # G
	"A4 C5 F5 C5 A4 C5 D5 C5",  # F
	"B4 D5 G5 D5 B4 A4 G4 -",   # G
]
const BASS_ROOTS := ["C2", "G2", "A2", "F2", "C2", "G2", "F2", "G2"]


func _bgm() -> PackedFloat32Array:
	var step := 60.0 / 150.0 / 2.0  # 8분음표 = 0.2초
	var step_n := int(step * RATE)
	var out := PackedFloat32Array()
	out.resize(step_n * 8 * MELODY.size())
	out.fill(0.0)
	var idx := 0
	for bar in MELODY.size():
		var notes: PackedStringArray = MELODY[bar].split(" ")
		var root := _freq(BASS_ROOTS[bar])
		for s in 8:
			var base := idx * step_n
			var mel_f := 0.0 if notes[s] == "-" else _freq(notes[s])
			var bass_f := root * (2.0 if s % 2 == 1 else 1.0)
			var mp := 0.0
			var bp := 0.0
			for i in step_n:
				var t := float(i) / RATE
				var frac := float(i) / step_n
				var v := 0.0
				if mel_f > 0.0:
					mp += mel_f / RATE
					var menv := minf(1.0, t / 0.004) * lerpf(1.0, 0.55, frac) * (1.0 if frac < 0.85 else (1.0 - frac) / 0.15)
					v += _sq(mp, 0.25) * 0.28 * menv
				bp += bass_f / RATE
				var benv := minf(1.0, t / 0.004) * (1.0 if frac < 0.9 else (1.0 - frac) / 0.1)
				v += _tri(bp) * 0.38 * benv
				# 뒷박(홀수 8분음표)에 짧은 하이햇
				if s % 2 == 1 and t < 0.03:
					v += rng.randf_range(-1, 1) * 0.10 * (1.0 - t / 0.03)
				out[base + i] = v
			idx += 1
	return out


# ---------- 저장 ----------
func _save(name: String, samples: PackedFloat32Array, peak_target: float) -> void:
	var peak := 0.0
	for v in samples:
		peak = maxf(peak, absf(v))
	var gain := peak_target / peak if peak > 0.0 else 1.0
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	var sum_sq := 0.0
	var clipped := 0
	for i in samples.size():
		var v := samples[i] * gain
		if absf(v) > 1.0:
			clipped += 1
		v = clampf(v, -1.0, 1.0)
		sum_sq += v * v
		bytes.encode_s16(i * 2, int(round(v * 32767.0)))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	stream.data = bytes
	var path := ProjectSettings.globalize_path("res://audio/%s.wav" % name)
	var err := stream.save_to_wav(path)
	print("SOUND %-11s %6.2fs  peak %.2f  rms %.3f  clipped %d  %s" % [
		name, float(samples.size()) / RATE, peak * gain, sqrt(sum_sq / maxf(1.0, samples.size())), clipped,
		"OK" if err == OK else "SAVE_ERROR %d" % err])
