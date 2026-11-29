extends Control
## 로비: START / RECORDS / SETTINGS / QUIT. RECORDS는 이 화면 안에서 순위표를 보여 준다.
## 방향키·Enter(또는 마우스)로 고른다. 순위표에서 ESC나 BACK이면 메뉴로.

signal start_requested
signal settings_requested

@onready var menu: Control = $Menu
@onready var best_label: Label = $Menu/VBox/Best
@onready var start_btn: Button = $Menu/VBox/Start
@onready var records_btn: Button = $Menu/VBox/Records
@onready var settings_btn: Button = $Menu/VBox/Settings
@onready var quit_btn: Button = $Menu/VBox/Quit
@onready var records_panel: Control = $RecordsPanel
@onready var table: Node = $RecordsPanel/Panel/VBox/Table
@onready var back_btn: Button = $RecordsPanel/Panel/VBox/Back

var records = null


func _ready() -> void:
	start_btn.pressed.connect(func(): start_requested.emit())
	records_btn.pressed.connect(show_records)
	settings_btn.pressed.connect(func(): settings_requested.emit())
	quit_btn.pressed.connect(func(): get_tree().quit())
	back_btn.pressed.connect(back_to_menu)


func open(recs) -> void:
	records = recs
	show()
	records_panel.hide()
	menu.show()
	best_label.text = "BEST  %d" % records.best()
	start_btn.grab_focus()


func show_records() -> void:
	menu.hide()
	records_panel.show()
	table.show_records(records.entries)
	back_btn.grab_focus()


func back_to_menu() -> void:
	records_panel.hide()
	menu.show()
	records_btn.grab_focus()


## 설정 화면에서 돌아왔을 때
func refocus_settings() -> void:
	show()
	settings_btn.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if visible and records_panel.visible and event.is_action_pressed("ui_cancel"):
		accept_event()
		back_to_menu()
