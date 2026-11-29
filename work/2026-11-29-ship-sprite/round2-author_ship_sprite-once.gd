extends SceneTree

const PALETTE := {
	".": Color(0.0, 0.0, 0.0, 0.0),
	"K": Color("#101522"),
	"S": Color("#59D9FF"),
	"L": Color("#A8EEFF"),
	"D": Color("#258AB8"),
	"C": Color("#D9FAFF"),
	"O": Color("#FFB45E"),
	"F": Color("#FF7048"),
}

const HALF := [
	"..........K",
	".........KS",
	"........KSS",
	".......KSSL",
	"......KSSLL",
	".....KSSLLS",
	"....KSSLLSS",
	"...KSSLLSSS",
	"..KSSLLSSSS",
	".KSSLLSSSSS",
	"KSSLLSSSSSS",
	"KSSLLSSSSSS",
	"KSSLLSSSSSS",
	"..KSSLOFSSK",
]

func _initialize() -> void:
	if HALF.size() != 14:
		push_error("HALF must contain 14 rows.")
		quit(1)
		return

	var rows: Array[String] = []
	for y in range(HALF.size()):
		var row: String = HALF[y] + HALF[y].reverse()
		if row.length() != 22:
			push_error("Expanded row %d must contain 22 characters." % y)
			quit(1)
			return
		rows.append(row)

	var image := Image.create(22, 14, false, Image.FORMAT_RGBA8)
	for y in range(14):
		for x in range(22):
			var symbol: String = rows[y].substr(x, 1)
			if not PALETTE.has(symbol):
				push_error("Unknown palette symbol '%s' at (%d, %d)." % [symbol, x, y])
				quit(1)
				return
			image.set_pixel(x, y, PALETTE[symbol])

	var output_dir := ProjectSettings.globalize_path("res://art/sprites")
	var err := DirAccess.make_dir_recursive_absolute(output_dir)
	if err != OK:
		push_error("Could not create sprite directory: %s" % output_dir)
		quit(1)
		return

	var save_err := image.save_png(ProjectSettings.globalize_path("res://art/sprites/ship.png"))
	if save_err != OK:
		push_error("Could not save ship sprite. Error: %d" % save_err)
		quit(1)
		return

	quit()
