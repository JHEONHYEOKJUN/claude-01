extends "res://tests/lib/test_case.gd"
## 성능 측정용 판: 적이 제일 많은 장면을 시드 고정으로 재현한다.
##
## 생성 간격이 하한(0.5초)에 닿는 게임 시간 70초부터는 세 종류(A·B·C)가 모두 나온다.
## C형은 8초 동안 머물기 때문에, 이 구간에서 화면 위 적과 적 총알이 가장 많다.
## 측정 중 게임 오버로 끊기지 않게 플레이어는 무적으로 두고, 적 수가 줄지 않게 발사하지 않는다.
## (2026-11-29 슈팅 게임 전환 때 블록 판(40초)에서 바꿈)

const SEED := 777
const START_ELAPSED := 70.0


func make_scenario() -> Node:
	var main := make_main(SEED, true)
	main.elapsed = START_ELAPSED
	return main
