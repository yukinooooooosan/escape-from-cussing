extends SceneTree
## Compare the decoded pixels and the GPU upload against each source.
## Use --original only for the phase-5 build with the old importer.
func _initialize():
	call_deferred("test")

func test():
	var total:=0
	var mismatches:=0
	var work:=0
	var native:=0
	var dir:="res://art/back/"
	var essential:=preload("res://scripts/stage.gd").WALLS.duplicate()
	essential.append_array(["coach","front","stairwell","izakaya","dial","last_stop","menu_g","menu_c"])
	essential.append_array(preload("res://scripts/terminal_view.gd").WALLS)
	for name in essential:
		if not FileAccess.file_exists(dir+name+".webp"): printerr("Missing ",name);mismatches+=1
	var files:=DirAccess.get_files_at(dir)
	for name in files:
		if not name.ends_with(".webp"): continue
		var stamp:=Time.get_ticks_usec()
		var src:=FileAccess.get_file_as_bytes(dir+name)
		var original:=Image.new()
		var decoded:=original.load_webp_from_buffer(src)
		if decoded!=OK:
			printerr("decode failed ",name)
			mismatches+=1
			continue
		var to_gpu:=ImageTexture.create_from_image(original)
		var read_back:=to_gpu.get_image()
		work+=Time.get_ticks_usec()-stamp
		stamp=Time.get_ticks_usec()
		var tex:Texture2D
		if not OS.get_cmdline_user_args().has("--original"):
			tex=load("res://scripts/plates.gd").picture(name.trim_suffix(".webp"))
		else:
			tex=load(dir+name)
		var imported:=tex.get_image()
		native+=Time.get_ticks_usec()-stamp
		for im:Image in [original,imported,read_back]:
			if im.has_mipmaps(): im.clear_mipmaps()
			im.convert(Image.FORMAT_RGBA8)
		if original.get_data()!=imported.get_data() or read_back.get_data()!=imported.get_data():
			mismatches+=1
			print(name," difference")
		total+=1
	print("plates=",total," different=",mismatches," read + upload + readback in ms ",work/1000," compared to ",native/1000)
	quit(int(mismatches>0 or total!=59))
