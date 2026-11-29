extends RefCounted
## 순위표(상위 10위). JSON 파일에 저장돼 껐다 켜도 남는다.
## 기록 하나: {name, score, stage, kills, time, cleared}

const MAX_ENTRIES := 10

var path := ""
var entries: Array = []  ## 점수가 높은 순


func _init(file_path: String) -> void:
	path = file_path
	load_file()


func load_file() -> void:
	entries = []
	if not FileAccess.file_exists(path):
		return
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return
	var data: Variant = JSON.parse_string(f.get_as_text())
	if not data is Array:
		return
	for e in data:
		if e is Dictionary and e.has("score"):
			entries.append(e)
	entries.sort_custom(func(a, b): return int(a.score) > int(b.score))
	if entries.size() > MAX_ENTRIES:
		entries.resize(MAX_ENTRIES)


func save_file() -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(entries, "  "))


## 이 점수가 들어갈 순위(1부터). 순위 밖이거나 0점이면 0. 같은 점수면 먼저 낸 기록이 위.
func rank_for(score: int) -> int:
	if score <= 0:
		return 0
	var r := 1
	for e in entries:
		if int(e.score) >= score:
			r += 1
	return r if r <= MAX_ENTRIES else 0


## 순위표에 넣고 저장한다. 들어간 순위(밖이면 0)를 돌려준다.
func add(entry: Dictionary) -> int:
	var r := rank_for(int(entry.score))
	if r == 0:
		return 0
	entries.insert(r - 1, entry)
	if entries.size() > MAX_ENTRIES:
		entries.resize(MAX_ENTRIES)
	save_file()
	return r


## 이 기록을 넣었을 때의 표(저장하지 않음). 이니셜 입력 중 미리 보기용.
func preview(entry: Dictionary) -> Array:
	var list := entries.duplicate()
	var r := rank_for(int(entry.score))
	if r > 0:
		list.insert(r - 1, entry)
		if list.size() > MAX_ENTRIES:
			list.resize(MAX_ENTRIES)
	return list


func best() -> int:
	return int(entries[0].score) if not entries.is_empty() else 0


func clear() -> void:
	entries.clear()
	save_file()
