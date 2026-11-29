extends "res://tests/lib/test_case.gd"
## 성능 측정용 판: 화면에 적 총알이 제일 많은 장면을 시드 고정으로 재현한다.
##
## 보스 5의 3단계(원형 20발 + 3갈래 나선 + 조준 5연발)가 가장 무겁다.
## 2026-11-29 실측: 적 총알 평균 113개·최대 153개(스테이지 5 잡몹 구간은 평균 9개).
## 보스를 바로 자리 잡게 하고 체력을 30%로 맞춰 3단계에서 시작한다.
## 측정 중 게임 오버로 끊기지 않게 플레이어는 무적으로 두고, 보스가 죽지 않게 발사하지 않는다.
## (2026-11-29 스테이지·보스 추가 때 "잡몹 70초 구간"에서 바꿈)

const SEED := 777
const STAGE := 5
const BOSS_HP_RATIO := 0.3
const START_ELAPSED := 0.0  # 기록용(예전 이름 유지)


func make_scenario() -> Node:
	var main := make_main(SEED, true)
	main.start_stage(STAGE, false)
	main.player.god_mode = true
	var b: Node = main.skip_to_boss()
	b.entering = false
	b.position.y = b.enter_y
	b.take_hit(b.hp - int(b.max_hp * BOSS_HP_RATIO))
	return main
