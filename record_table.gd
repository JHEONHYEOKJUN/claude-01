extends VBoxContainer
## 순위표 보기: 머리줄 + 10줄(Rows/R1~R10) + 순위 밖 이번 기록 줄(You).
## 강조할 줄(이번 기록)은 노란색으로 깜빡인다.

const NORMAL := Color(0.9, 0.93, 1.0)
const EMPTY := Color(1, 1, 1, 0.25)
const HIGHLIGHT := Color(1.0, 0.88, 0.35)
const BLINK_PERIOD := 0.5

@onready var rows: Array[Node] = $Rows.get_children()
@onready var gap: Control = $Gap
@onready var you_row: Control = $You

var highlight: Control = null
var _blink := 0.0


## entries: 점수 높은 순 기록들. highlight_rank: 강조할 순위(0이면 없음).
## you: 순위 밖 이번 기록(비우면 안 보임).
func show_records(entries: Array, highlight_rank: int = 0, you: Dictionary = {}) -> void:
	highlight = null
	for i in rows.size():
		var row := rows[i] as Control
		row.modulate.a = 1.0
		if i < entries.size():
			_fill(row, str(i + 1), entries[i], HIGHLIGHT if i + 1 == highlight_rank else NORMAL)
			if i + 1 == highlight_rank:
				highlight = row
		else:
			_fill(row, str(i + 1), {"name": "---", "score": -1, "stage": 0}, EMPTY)
	var show_you := not you.is_empty()
	gap.visible = show_you
	you_row.visible = show_you
	you_row.modulate.a = 1.0
	if show_you:
		_fill(you_row, "--", you, HIGHLIGHT)
		highlight = you_row


## 기록 하나의 스테이지 글자: 다 깼으면 ALL, 아니면 도달한 스테이지.
static func stage_text(e: Dictionary) -> String:
	if e.get("cleared", false):
		return "ALL"
	if int(e.get("stage", 0)) <= 0:
		return "-"
	return "ST %d" % int(e.stage)


func _fill(row: Control, rank: String, e: Dictionary, color: Color) -> void:
	var score := int(e.get("score", 0))
	var texts := [rank, str(e.get("name", "???")), "-" if score < 0 else str(score), stage_text(e)]
	for i in 4:
		var l := row.get_child(i) as Label
		l.text = texts[i]
		l.add_theme_color_override("font_color", color)


func _process(delta: float) -> void:
	if highlight == null:
		return
	_blink = fposmod(_blink + delta, BLINK_PERIOD * 2.0)
	highlight.modulate.a = 1.0 if _blink < BLINK_PERIOD else 0.35


## 줄의 글자들(테스트용): ["1", "ABC", "1234", "ST 3"]
func row_texts(index: int) -> PackedStringArray:
	var row: Node = you_row if index < 0 else rows[index]
	var out := PackedStringArray()
	for i in 4:
		out.append((row.get_child(i) as Label).text)
	return out
