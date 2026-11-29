extends Control
## 결과창(오락실식): 왼쪽에 이번 판(점수·스테이지·처치·시간), 오른쪽에 상위 10위.
## 10위 안이면 이니셜 3글자를 받는다(↑↓ 글자, ←→ 칸, Enter/Space/Z 다음 칸·확정). 입력 중에는 표에 그 자리가 미리 보인다.
## 10위 밖이면 표 아래 "--" 줄에 이번 기록을 보여 준다. 끝나면 Enter로 closed(로비로).

signal closed

const RecordTable := preload("res://record_table.gd")
const LETTERS := "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789."
## 창이 뜨자마자 누르고 있던 키로 넘어가지 않게 잠깐 입력을 받지 않는다.
const INPUT_DELAY := 0.6
const SLOT_ON := Color(1.0, 0.88, 0.35)
const SLOT_OFF := Color(0.9, 0.93, 1.0)
const CLEAR_COLOR := Color(0.55, 1.0, 0.65)
const OVER_COLOR := Color(1.0, 0.45, 0.5)

@onready var title: Label = $Center/HBox/Left/Title
@onready var score_label: Label = $Center/HBox/Left/Summary/Score
@onready var stage_label: Label = $Center/HBox/Left/Summary/Stage
@onready var kills_label: Label = $Center/HBox/Left/Summary/Kills
@onready var time_label: Label = $Center/HBox/Left/Summary/Time
@onready var entry: Control = $Center/HBox/Left/Entry
@onready var prompt: Label = $Center/HBox/Left/Entry/Prompt
@onready var slots: Array[Node] = $Center/HBox/Left/Entry/Letters.get_children()
@onready var hint: Label = $Center/HBox/Left/Hint
@onready var table: Node = $Center/HBox/Right/VBox/Table

var records = null
var run := {}  ## {score, stage, kills, time, cleared}
var rank := 0  ## 이번 기록이 들어갈 순위(0이면 순위 밖)
var entering := false
var letters := [0, 0, 0]
var slot := 0
var wait := 0.0
var _blink := 0.0


func open(run_info: Dictionary, recs) -> void:
	records = recs
	run = run_info
	wait = INPUT_DELAY
	var cleared: bool = run.get("cleared", false)
	title.text = "ALL CLEAR" if cleared else "GAME OVER"
	title.add_theme_color_override("font_color", CLEAR_COLOR if cleared else OVER_COLOR)
	score_label.text = str(int(run.score))
	stage_label.text = RecordTable.stage_text(run)
	kills_label.text = str(int(run.kills))
	time_label.text = str(run.time)
	rank = records.rank_for(int(run.score))
	entering = rank > 0
	letters = [0, 0, 0]
	slot = 0
	entry.visible = entering
	hint.visible = not entering
	if entering:
		prompt.text = "NEW RECORD!  RANK %d" % rank
		_refresh_entry()
	else:
		table.show_records(records.entries, 0, _entry("YOU"))
	show()


func initials() -> String:
	var s := ""
	for i in 3:
		s += LETTERS[letters[i]]
	return s


func _entry(entry_name: String) -> Dictionary:
	var e := run.duplicate()
	e["name"] = entry_name
	return e


func _refresh_entry() -> void:
	for i in 3:
		(slots[i] as Label).text = LETTERS[letters[i]]
	table.show_records(records.preview(_entry(initials())), rank)


func _confirm() -> void:
	records.add(_entry(initials()))
	entering = false
	entry.hide()
	hint.show()
	table.show_records(records.entries, rank)
	wait = 0.3


func _process(delta: float) -> void:
	if not visible:
		return
	wait = maxf(wait - delta, 0.0)
	_blink = fposmod(_blink + delta, 0.6)
	if entering:
		for i in 3:
			var l := slots[i] as Label
			var on := i == slot
			l.add_theme_color_override("font_color", SLOT_ON if on else SLOT_OFF)
			l.modulate.a = (1.0 if _blink < 0.3 else 0.3) if on else 1.0
	else:
		hint.modulate.a = 1.0 if _blink < 0.4 else 0.35


static func _pressed(event: InputEvent, actions: Array, echo: bool = false) -> bool:
	for a in actions:
		if event.is_action_pressed(a, echo):
			return true
	return false


func _unhandled_input(event: InputEvent) -> void:
	if not visible or wait > 0.0:
		return
	if entering:
		var n := LETTERS.length()
		if _pressed(event, ["ui_up", "move_up"], true):
			letters[slot] = (letters[slot] + 1) % n
		elif _pressed(event, ["ui_down", "move_down"], true):
			letters[slot] = posmod(letters[slot] - 1, n)
		elif _pressed(event, ["ui_left", "move_left", "ui_cancel"]):
			slot = maxi(slot - 1, 0)
		elif _pressed(event, ["ui_right", "move_right"]):
			slot = mini(slot + 1, 2)
		elif _pressed(event, ["ui_accept", "fire"]):
			if slot < 2:
				slot += 1
			else:
				_confirm()
		else:
			return
		accept_event()
		if entering:
			_refresh_entry()
	elif _pressed(event, ["ui_accept", "fire"]):
		accept_event()
		hide()
		closed.emit()
