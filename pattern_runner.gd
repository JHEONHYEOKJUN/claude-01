extends RefCounted
## 탄막 패턴 실행기. 중간보스(boss.gd), 대형 보스 부위·코어(boss_part.gd), 대형 보스 몸통 포(big_boss.gd)가 같이 쓴다.
## 패턴 하나는 딕셔너리다.
##   aimed  : every초마다 count발을 gap초 간격으로 플레이어 쪽에 쏜다(조준 연사)
##   fan    : every초마다 플레이어 쪽을 가운데로 count발을 spread도 부채꼴로
##   ring   : every초마다 count발을 원형으로. 쏠 때마다 rot도씩 돌린다. double이면 반 칸 엇갈린 원을 한 번 더
##   spiral : every초마다 arms발을 같은 간격으로. 쏠 때마다 rot도씩 돌아 나선이 된다(rot<0이면 반대 방향)
##   down   : every초마다 아래쪽을 가운데로 count발을 spread도 부채꼴로(조준 안 함)
## 공통: speed(px/s). 선택: start(처음 쏘기 전 기다리는 시간, 기본 0.8초), angle(ring·spiral 시작 각도)

var pats: Array = []
var timers: Array = []
var angles: Array = []
var queue: Array = []  ## [남은 시간, 속도] 조준 연사에서 대기 중인 발
## 1보다 크면 더 자주 쏜다(코어가 화났을 때)
var rate := 1.0


func set_patterns(list: Array, delay: float = 0.8) -> void:
	pats = list
	timers.clear()
	angles.clear()
	for pat in pats:
		timers.append(float(pat.get("start", delay)))
		angles.append(float(pat.get("angle", 0.0)))
	queue.clear()


## muzzle: 총알이 나오는 곳(전역 좌표) / emit_fn: func(pos, velocity)
func update(delta: float, muzzle: Vector2, target: Node2D, speed_mult: float, emit_fn: Callable) -> void:
	for i in pats.size():
		var pat: Dictionary = pats[i]
		timers[i] -= delta
		if timers[i] > 0.0:
			continue
		timers[i] += float(pat.every) / rate
		var spd: float = pat.speed * speed_mult
		match pat.type:
			"aimed":
				for k in int(pat.count):
					queue.append([k * float(pat.gap), spd])
			"fan":
				_fan(muzzle, aim_dir(muzzle, target), pat, spd, emit_fn)
			"down":
				_fan(muzzle, Vector2.DOWN, pat, spd, emit_fn)
			"ring":
				_ring(muzzle, pat.count, angles[i], spd, emit_fn)
				if pat.get("double", false):
					_ring(muzzle, pat.count, angles[i] + 180.0 / float(pat.count), spd * 0.8, emit_fn)
				angles[i] += float(pat.rot)
			"spiral":
				var arms: int = pat.arms
				for k in arms:
					emit_fn.call(muzzle, Vector2.DOWN.rotated(deg_to_rad(angles[i] + 360.0 * k / arms)) * spd)
				angles[i] += float(pat.rot)
	# 조준 연사: 기다리던 발을 시간이 되면 쏜다(쏠 때마다 다시 조준)
	var keep := []
	for q in queue:
		q[0] -= delta
		if q[0] <= 0.0:
			emit_fn.call(muzzle, aim_dir(muzzle, target) * float(q[1]))
		else:
			keep.append(q)
	queue = keep


static func aim_dir(from: Vector2, target: Node2D) -> Vector2:
	if is_instance_valid(target):
		return (target.global_position - from).normalized()
	return Vector2.DOWN


func _fan(origin: Vector2, base: Vector2, pat: Dictionary, spd: float, emit_fn: Callable) -> void:
	var n: int = pat.count
	var spread: float = pat.spread
	for k in n:
		var a: float = -spread / 2.0 + spread * k / maxf(1.0, n - 1)
		emit_fn.call(origin, base.rotated(deg_to_rad(a)) * spd)


func _ring(origin: Vector2, count: int, offset_deg: float, spd: float, emit_fn: Callable) -> void:
	for k in count:
		emit_fn.call(origin, Vector2.DOWN.rotated(deg_to_rad(offset_deg + 360.0 * k / count)) * spd)
