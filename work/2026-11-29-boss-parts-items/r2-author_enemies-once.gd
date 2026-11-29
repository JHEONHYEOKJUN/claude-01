extends SceneTree

const WIDTH = 28
const HEIGHT = 16
const OUTPUT_PATH = "res://work/2026-11-29-boss-parts-items/out/c_turret.png"

func _initialize() -> void:
	var palette = {
		"#": Color("#242438"),
		"d": Color("#49334f"),
		"m": Color("#78465f"),
		"l": Color("#ae6275"),
		"h": Color("#e48a8a"),
		"g": Color("#ffe0aa"),
	}
	var left_rows = [
		"..............",
		"...........###",
		"..........#hll",
		"..........#lmm",
		"......##..#lmm",
		".....#ml###lmm",
		"....#mhlmm#lmm",
		"...#mhllmm#lmg",
		"..#mllmmdd#lmg",
		"..#llmmddd#lmm",
		"..#mmdd##ddmmm",
		"...#dd#..#dmmm",
		"....##....#dmm",
		"...........###",
		"..............",
		"..............",
	]

	if left_rows.size() != HEIGHT:
		printerr("SPRITE_FAIL c_turret height %d, expected %d" % [left_rows.size(), HEIGHT])
		quit(1)
		return

	var sprite = Image.create(WIDTH, HEIGHT, false, Image.FORMAT_RGBA8)
	sprite.fill(Color.TRANSPARENT)

	for y in range(HEIGHT):
		var left: String = left_rows[y]
		var row := left + left.reverse()
		if row.length() != WIDTH:
			printerr("SPRITE_FAIL c_turret row %d width %d, expected %d" % [y, row.length(), WIDTH])
			quit(1)
			return
		for x in range(WIDTH):
			var pixel := row.substr(x, 1)
			if pixel != ".":
				sprite.set_pixel(x, y, palette[pixel])

	var directory_error := DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(OUTPUT_PATH.get_base_dir())
	)
	if directory_error != OK:
		printerr("SPRITE_FAIL c_turret mkdir: %s" % error_string(directory_error))
		quit(1)
		return

	var save_error := sprite.save_png(OUTPUT_PATH)
	if save_error != OK:
		printerr("SPRITE_FAIL c_turret save: %s" % error_string(save_error))
		quit(1)
		return

	print("SPRITE_OK c_turret")
	quit(0)
