extends RefCounted
## Painted plates are shipped as the original WebP byte streams. Godot's
## default lossless re-encoding adds 18 MiB to the download. Do not change
## the Keep import mode or remove art/back/*.webp from the export filters.
static func picture(name:String,folder:="back",mips:=false) -> ImageTexture:
	var path:="res://art/"+folder+"/"+name+".webp"
	var bytes:=FileAccess.get_file_as_bytes(path)
	var picture_data:=Image.new()
	var err:=picture_data.load_webp_from_buffer(bytes)
	if err!=OK:
		push_error("Cannot open "+path+" "+error_string(err))
		return null
	if mips:picture_data.generate_mipmaps()
	return ImageTexture.create_from_image(picture_data)
