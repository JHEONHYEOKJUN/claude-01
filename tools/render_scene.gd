extends SceneTree
## 씬을 띄워 몇 프레임 뒤 화면을 PNG로 저장한다. 그림 확인과 아트 루프 스냅샷에 쓴다.
## 화면을 실제로 그려야 하므로 --headless 없이 실행한다(창이 잠깐 떴다 닫힘).
##
## 예) godot --path . --script res://tools/render_scene.gd -- --scene res://main.tscn --out work/x/render.png --frames 90 --seed 1234

func _initialize() -> void:
	_render()


func _render() -> void:
	var args := _parse(OS.get_cmdline_user_args())
	var scene_path: String = args.get("scene", "res://main.tscn")
	var out_path: String = args.get("out", "render.png")
	var frames := int(args.get("frames", "60"))
	var seed_value := int(args.get("seed", "1234"))

	await process_frame
	var node: Node = load(scene_path).instantiate()
	if "fixed_seed" in node:
		node.fixed_seed = seed_value
	root.add_child(node)
	for i in frames:
		await process_frame
	await RenderingServer.frame_post_draw

	var img := root.get_texture().get_image()
	if not out_path.is_absolute_path() and not out_path.begins_with("res://"):
		out_path = ProjectSettings.globalize_path("res://").path_join(out_path)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_path).get_base_dir())
	var err := img.save_png(out_path)
	if err == OK:
		print("RENDER_OK ", ProjectSettings.globalize_path(out_path), " ", img.get_width(), "x", img.get_height())
		quit(0)
	else:
		print("RENDER_FAIL error=", err)
		quit(1)


func _parse(raw: PackedStringArray) -> Dictionary:
	var d := {}
	var i := 0
	while i < raw.size():
		var k := raw[i]
		if k.begins_with("--") and i + 1 < raw.size():
			d[k.substr(2)] = raw[i + 1]
			i += 2
		else:
			i += 1
	return d
