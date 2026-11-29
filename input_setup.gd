extends RefCounted
## 입력 동작 등록. 게임과 테스트(봇)가 같은 동작 이름을 쓴다.
## 봇은 Input.action_press("move_up") 처럼 플레이어와 같은 입력만 쓴다.

const BINDINGS := {
	"move_left": [KEY_LEFT, KEY_A],
	"move_right": [KEY_RIGHT, KEY_D],
	"move_up": [KEY_UP, KEY_W],
	"move_down": [KEY_DOWN, KEY_S],
	"fire": [KEY_SPACE, KEY_Z],
	"mute": [KEY_M],
	"pause": [KEY_ESCAPE],
}


static func ensure() -> void:
	for action in BINDINGS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key in BINDINGS[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key
			InputMap.action_add_event(action, ev)


static func release_all() -> void:
	for action in BINDINGS:
		Input.action_release(action)
