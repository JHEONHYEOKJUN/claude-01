extends "res://tests/lib/test_case.gd"
## 성능 측정용 판: 적(블록)이 제일 많은 장면을 시드 고정으로 재현한다.
##
## 화면 위 블록 수 ≈ 떨어지는 시간 / 생성 간격.
## 생성 간격이 하한(0.12초)에 닿는 게임 시간 40초 무렵이 최대다(약 10~11개).
## 그 이후에는 낙하 속도가 계속 빨라져서 화면에 머무는 블록이 줄어든다.
## 측정 중 게임 오버로 끊기지 않게 플레이어는 무적으로 둔다.

const SEED := 777
const START_ELAPSED := 40.0


func make_scenario() -> Node:
	var main := make_main(SEED, true)
	main.elapsed = START_ELAPSED
	return main
