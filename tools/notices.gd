extends SceneTree
## Copy engine and third-party notices from the local export version.
## Run using the same Godot version as the one used for packaging.
func _init():
	var folder:=ProjectSettings.globalize_path("res://../licenses")
	DirAccess.make_dir_recursive_absolute(folder)
	var f:=FileAccess.open(folder+"/GODOT.txt",FileAccess.WRITE)
	f.store_line("Godot Engine "+Engine.get_version_info().string+"   https://godotengine.org/")
	f.store_line(Engine.get_license_text()+"\n")
	f.store_line("Third-party components bundled with Godot")
	for entry in Engine.get_copyright_info():
		f.store_line("\n"+entry.name)
		for part in entry.parts:
			f.store_line("    License: "+part.license)
			for credit in part.copyright:
				f.store_line("    "+credit)
	var licenses:=Engine.get_license_info()
	var keys:=licenses.keys()
	keys.sort()
	for key in keys:
		f.store_line("\n--------------------------------------------\n"+key+"\n\n"+licenses[key].strip_edges())
	f.close()
	print("Engine notices ",keys.size())
	quit()
