extends "res://tests/lib/test_case.gd"
## 성능 측정용 판: 화면에 적 총알이 제일 많은 장면을 시드 고정으로 재현한다.
##
## 대형 보스 5의 코어가 열려 화난 상태(부위를 다 부수고 코어 체력 40%)가 가장 무겁다.
## 2026-11-29 실측(대형 보스 추가 때): 부위 4개가 다 살아 있을 때보다 적 총알이 많다(PERF_LOG 참고).
## 보스를 바로 자리 잡게 하고, 측정 중 게임 오버로 끊기지 않게 플레이어는 무적, 보스가 죽지 않게 발사하지 않는다.
## (이전: 옛 보스 5의 3단계 → 2026-11-29 대형 보스로 바꿈)

const SEED := 777
const STAGE := 5
const CORE_HP_RATIO := 0.4
const START_ELAPSED := 0.0  # 기록용(예전 이름 유지)
## true면 부위를 부수지 않고 부위 단계로 잰다(무거운 장면 비교용)
var parts_phase := false


func make_scenario() -> Node:
	var main := make_main(SEED, true)
	main.start_stage(STAGE, false)
	main.player.god_mode = true
	var b: Node = main.skip_to_boss()
	b.arrive_now()
	if not parts_phase:
		b.debug_break_parts()
		b.core.take_hit(b.core.hp - int(b.core.max_hp * CORE_HP_RATIO))
	return main
