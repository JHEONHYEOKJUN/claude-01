extends SceneTree
## 일회 제작 스크립트(이력). 다시 돌리지 않는다. AGENTS.md 0-2 참고.
## 보스전 배경음악 1곡 → res://audio/boss_bgm.wav (22050Hz 16비트 모노, author_sounds-once.gd와 같은 방식)
## 2026-11-29 사용자: 곡 수 "보스 공통 1곡", 분위기 "묵직하고 위협적이게"
## D단조, 100BPM, 8마디(8분음표 0.3초 × 64 = 19.2초) 반복.
##   베이스: 낮은 사각파, 마디마다 근음 반복 + 마지막에 반음 위로 긁어 올리는 불안한 움직임
##   화음: 낮은 삼각파로 길게 깔림(Dm | Dm | Bb | A | Dm | Gm | Eb | A)
##   멜로디: 사각파로 느리고 띄엄띄엄(반음 진행 위주)
##   북: 1·3박 낮은 킥, 2·4박 노이즈 스네어

const RATE := 22050
const STEP := 0.3  # 8분음표(100BPM)
const SEMI := {"C": 0, "C#": 1, "D": 2, "Eb": 3, "E": 4, "F": 5, "F#": 6, "G": 7, "G#": 8, "A": 9, "Bb": 10, "B": 11}

const BASS_ROOTS := ["D2", "D2", "Bb1", "A1", "D2", "G1", "Eb2", "A1"]
const BASS_PATTERN := [0, 0, 12, 0, 0, 0, 12, 1]
const CHORDS := [
	["D3", "F3", "A3"], ["D3", "F3", "A3"], ["Bb2", "D3", "F3"], ["A2", "C#3", "E3"],
	["D3", "F3", "A3"], ["G2", "Bb2", "D3"], ["Eb3", "G3", "Bb3"], ["A2", "C#3", "E3"],
]
## 마디마다 [음, 8분음표 길이] (합이 8)
const MELODY := [
	[["A4", 4], ["Bb4", 4]],
	[["A4", 8]],
	[["F4", 4], ["D4", 4]],
	[["C#4", 4], ["E4", 4]],
	[["D5", 4], ["C5", 4]],
	[["Bb4", 8]],
	[["G4", 4], ["Bb4", 4]],
	[["A4", 6], ["G#4", 2]],
]

var rng := RandomNumberGenerator.new()


func _initialize() -> void:
	rng.seed = 20261129
	var step_n := int(STEP * RATE)
	var total := step_n * 8 * BASS_ROOTS.size()
	var out := PackedFloat32Array()
	out.resize(total)
	out.fill(0.0)
	for bar in BASS_ROOTS.size():
		var bar_start := bar * 8 * step_n
		# 베이스
		var root := _midi(BASS_ROOTS[bar])
		for s in 8:
			var f := _freq(root + int(BASS_PATTERN[s]))
			_add_tone(out, bar_start + s * step_n, step_n, f, "square", 0.34, 0.30, 0.9)
		# 화음(마디 전체)
		for n in CHORDS[bar]:
			_add_tone(out, bar_start, step_n * 8, _freq(_midi(n)), "tri", 0.11, 0.5, 1.0)
		# 멜로디
		var pos := 0
		for note in MELODY[bar]:
			var len_steps: int = note[1]
			_add_tone(out, bar_start + pos * step_n, step_n * len_steps, _freq(_midi(note[0])), "square", 0.16, 0.5, 0.92)
			pos += len_steps
		# 북
		for beat in 4:
			var at := bar_start + beat * 2 * step_n
			if beat % 2 == 0:
				_add_kick(out, at)
			else:
				_add_snare(out, at)
	_save("boss_bgm", out, 0.8)
	quit()


func _midi(note: String) -> int:
	var octave := int(note.substr(note.length() - 1))
	var name := note.substr(0, note.length() - 1)
	return 12 * (octave + 1) + int(SEMI[name])


func _freq(midi: int) -> float:
	return 440.0 * pow(2.0, (midi - 69) / 12.0)


## 음 하나를 더한다. hold = 길이 중 소리가 나는 비율(끝에 짧게 끊어 리듬감을 만든다)
func _add_tone(out: PackedFloat32Array, start: int, length: int, f: float, wave: String, amp: float, duty: float, hold: float) -> void:
	var phase := 0.0
	var on := int(length * hold)
	for i in on:
		if start + i >= out.size():
			return
		phase += f / RATE
		var t := float(i) / RATE
		var env := minf(1.0, t / 0.005) * (1.0 if i < on - 200 else float(on - i) / 200.0)
		var v := 0.0
		if wave == "square":
			v = 1.0 if fposmod(phase, 1.0) < duty else -1.0
		else:
			v = 4.0 * absf(fposmod(phase, 1.0) - 0.5) - 1.0
		out[start + i] += v * amp * env


func _add_kick(out: PackedFloat32Array, start: int) -> void:
	var n := int(0.14 * RATE)
	var phase := 0.0
	for i in n:
		if start + i >= out.size():
			return
		var t := float(i) / RATE
		phase += lerpf(90.0, 38.0, t / 0.14) / RATE
		out[start + i] += sin(TAU * phase) * 0.5 * pow(1.0 - t / 0.14, 2.0)


func _add_snare(out: PackedFloat32Array, start: int) -> void:
	var n := int(0.1 * RATE)
	for i in n:
		if start + i >= out.size():
			return
		var t := float(i) / RATE
		out[start + i] += rng.randf_range(-1, 1) * 0.17 * (1.0 - t / 0.1)


func _save(name: String, samples: PackedFloat32Array, peak_target: float) -> void:
	var peak := 0.0
	for v in samples:
		peak = maxf(peak, absf(v))
	var gain := peak_target / peak
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	var sum_sq := 0.0
	for i in samples.size():
		var v := clampf(samples[i] * gain, -1.0, 1.0)
		sum_sq += v * v
		bytes.encode_s16(i * 2, int(round(v * 32767.0)))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.data = bytes
	var err := s.save_to_wav(ProjectSettings.globalize_path("res://audio/%s.wav" % name))
	print("SOUND %s %.2fs peak %.2f rms %.3f %s" % [name, float(samples.size()) / RATE, peak_target, sqrt(sum_sq / samples.size()), "OK" if err == OK else "SAVE_ERROR %d" % err])
