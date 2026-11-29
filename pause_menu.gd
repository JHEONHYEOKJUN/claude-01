extends Control
## 일시정지 메뉴(게임 중 ESC): RESUME / SETTINGS / QUIT TO LOBBY. ESC를 한 번 더 누르면 계속한다.
## 트리가 멈춘 동안에도 돌아야 해서 부모(Menus)는 process_mode = ALWAYS다.

signal resume_requested
signal settings_requested
signal quit_requested

@onready var resume_btn: Button = $Center/VBox/Resume
@onready var settings_btn: Button = $Center/VBox/Settings
@onready var lobby_btn: Button = $Center/VBox/Lobby


func _ready() -> void:
	resume_btn.pressed.connect(func(): resume_requested.emit())
	settings_btn.pressed.connect(func(): settings_requested.emit())
	lobby_btn.pressed.connect(func(): quit_requested.emit())


func open() -> void:
	show()
	resume_btn.grab_focus()


## 설정 화면에서 돌아왔을 때
func refocus_settings() -> void:
	show()
	settings_btn.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel")):
		accept_event()
		resume_requested.emit()
