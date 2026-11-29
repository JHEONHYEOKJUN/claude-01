extends RefCounted
## 설정: 음악·효과음 음량(0~1), 전체 화면. 파일에 저장돼 다음 실행에도 남는다.
## 음량은 오디오 버스 Music·SFX(default_bus_layout.tres)에 적용한다.

var path := ""
var music := 1.0
var sfx := 1.0
var fullscreen := false


func _init(file_path: String) -> void:
	path = file_path
	load_file()


func load_file() -> void:
	var c := ConfigFile.new()
	if c.load(path) != OK:
		return
	music = clampf(float(c.get_value("audio", "music", music)), 0.0, 1.0)
	sfx = clampf(float(c.get_value("audio", "sfx", sfx)), 0.0, 1.0)
	fullscreen = bool(c.get_value("display", "fullscreen", fullscreen))


func save_file() -> void:
	var c := ConfigFile.new()
	c.set_value("audio", "music", music)
	c.set_value("audio", "sfx", sfx)
	c.set_value("display", "fullscreen", fullscreen)
	c.save(path)


func apply() -> void:
	set_bus_volume("Music", music)
	set_bus_volume("SFX", sfx)
	if DisplayServer.get_name() == "headless":
		return
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != mode:
		DisplayServer.window_set_mode(mode)


static func set_bus_volume(bus_name: String, value: float) -> void:
	var i := AudioServer.get_bus_index(bus_name)
	if i < 0:
		return
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(value, 0.0001)))
	AudioServer.set_bus_mute(i, value <= 0.0)
