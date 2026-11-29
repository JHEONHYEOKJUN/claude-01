extends SceneTree
# args: out.png scale png1 png2 ... -> 배경색 위에 한 줄씩(최대 5개) 확대해서 늘어놓는다.
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var out_path := a[0]
	var s := int(a[1])
	var imgs := []
	for i in range(2, a.size()):
		var p: String = a[i]
		var img := Image.load_from_file(ProjectSettings.globalize_path(p) if p.begins_with("res://") else p)
		if img:
			img.convert(Image.FORMAT_RGBA8)
			img.resize(img.get_width() * s, img.get_height() * s, Image.INTERPOLATE_NEAREST)
			imgs.append(img)
	var cols := 5
	var cell := Vector2i(0, 0)
	for im in imgs:
		cell.x = maxi(cell.x, im.get_width())
		cell.y = maxi(cell.y, im.get_height())
	cell += Vector2i(24, 24)
	var rows := int(ceil(imgs.size() / float(cols)))
	var sheet := Image.create(cell.x * mini(cols, imgs.size()), cell.y * rows, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.07, 0.08, 0.13))
	for i in imgs.size():
		var im: Image = imgs[i]
		var pos := Vector2i((i % cols) * cell.x + (cell.x - im.get_width()) / 2, (i / cols) * cell.y + (cell.y - im.get_height()) / 2)
		sheet.blend_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), pos)
	sheet.save_png(out_path)
	quit()
