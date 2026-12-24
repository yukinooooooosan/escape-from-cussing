extends Node2D
func _ready():
 var a = Animation.new()
 a.length = 0.7
 var t = a.add_track(Animation.TYPE_VALUE)
 a.track_set_path(t, NodePath("Head:rotation_degrees"))
 a.track_insert_key(t,0.0,0.0)
 a.track_insert_key(t,0.7,30.0)
 var lib = AnimationLibrary.new()
 lib.add_animation("turn",a)
 var ap = $AnimationPlayer
 ap.add_animation_library("",lib)
 ap.play("turn")
 for n in [0,1,2]:
  ap.seek(0.35*n,true)
  print("t=",0.35*n," angle=",$Head.rotation_degrees)
  if not is_equal_approx($Head.rotation_degrees,15.0*n):
   get_tree().quit(1)
   return
 print("PASS")
 get_tree().quit()
