extends Control
## 설정 화면: 음악·효과음 음량, 전체 화면, 조작 안내, 기록 지우기(한 번 더 확인).
## 로비와 일시정지 메뉴에서 같이 쓴다. BACK이나 ESC로 닫으면 저장하고 closed를 보낸다.

signal closed

@onready var music: HSlider = $Center/Panel/VBox/Grid/Music
@onready var music_value: Label = $Center/Panel/VBox/Grid/MusicValue
@onready var sfx: HSlider = $Center/Panel/VBox/Grid/Sfx
@onready var sfx_value: Label = $Center/Panel/VBox/Grid/SfxValue
@onready var fullscreen: CheckButton = $Center/Panel/VBox/Grid/Fullscreen
@onready var clear_btn: Button = $Center/Panel/VBox/ClearRecords
@onready var confirm: Control = $Center/Panel/VBox/Confirm
@onready var yes_btn: Button = $Center/Panel/VBox/Confirm/Yes
@onready var no_btn: Button = $Center/Panel/VBox/Confirm/No
@onready var status: Label = $Center/Panel/VBox/Status
@onready var back_btn: Button = $Center/Panel/VBox/Back

var settings = null
var records = null


func _ready() -> void:
	music.value_changed.connect(_on_music)
	sfx.value_changed.connect(_on_sfx)
	fullscreen.toggled.connect(_on_fullscreen)
	clear_btn.pressed.connect(ask_clear)
	yes_btn.pressed.connect(clear_records)
	no_btn.pressed.connect(cancel_clear)
	back_btn.pressed.connect(close)


func open(game_settings, recs) -> void:
	settings = game_settings
	records = recs
	music.set_value_no_signal(roundf(settings.music * 100.0))
	sfx.set_value_no_signal(roundf(settings.sfx * 100.0))
	fullscreen.set_pressed_no_signal(settings.fullscreen)
	confirm.hide()
	status.hide()
	clear_btn.show()
	_update_labels()
	show()
	music.grab_focus()


func close() -> void:
	settings.save_file()
	hide()
	closed.emit()


func _on_music(v: float) -> void:
	settings.music = v / 100.0
	settings.apply()
	_update_labels()


func _on_sfx(v: float) -> void:
	settings.sfx = v / 100.0
	settings.apply()
	_update_labels()


func _on_fullscreen(on: bool) -> void:
	settings.fullscreen = on
	settings.apply()


func ask_clear() -> void:
	status.hide()
	clear_btn.hide()
	confirm.show()
	no_btn.grab_focus()


func clear_records() -> void:
	records.clear()
	confirm.hide()
	clear_btn.show()
	status.show()
	clear_btn.grab_focus()


func cancel_clear() -> void:
	confirm.hide()
	clear_btn.show()
	clear_btn.grab_focus()


func _update_labels() -> void:
	music_value.text = "%d%%" % int(music.value)
	sfx_value.text = "%d%%" % int(sfx.value)


func _unhandled_input(event: InputEvent) -> void:
	if not visible or not event.is_action_pressed("ui_cancel"):
		return
	accept_event()
	if confirm.visible:
		cancel_clear()
	else:
		close()
