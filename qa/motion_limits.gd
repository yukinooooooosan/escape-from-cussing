extends SceneTree
## Measure order, continuity and eventual recovery for every possible
## release tick in the first second. Keep going during a second press.
const Motion=preload("res://scripts/motion.gd")
var errors:=0
var peak:={}
func check(value:bool,what:String):
	if not value:
		errors+=1
		if errors<7: printerr(what)
func _init():
	for rate in [30,60,120]:
		var dt:float=1.0/rate
		for duration in range(1,rate+1):
			for rebound in [false,true]:
				var m:=Motion.new()
				m.reset(duration%2==0)
				var stamp:={}
				var unwind:={}
				for i in range(rate*4):
					var input:bool=i<duration or (rebound and i>=duration+4 and i<duration+10)
					var old:=[m.look,m.shoulder,m.waist,m.sight]
					m.tick(dt,input,i*dt*4.6,duration%2==0,0.)
					if input: check(m.walk_speed==0.0,"walked during hold")
					var next:=[m.look,m.shoulder,m.waist,m.sight]
					for j in 4:
						var diff:float=absf(next[j]-old[j])
						peak[rate]=maxf(peak.get(rate,0.),diff)
						check(diff<dt*4.2,"angular jump")
						check(next[j]>=0.0 and next[j]<=1.0,"turn bounds")
						if next[j]>=.5 and j not in stamp: stamp[j]=float(i+1)*dt
					if m.sight>=.98 and 4 not in stamp: stamp[4]=float(i+1)*dt
					if i>=duration and duration==rate and not rebound:
						var keys:=[m.eyes,m.look,m.shoulder,m.waist]
						for j in 4:
							if keys[j]<.5 and j not in unwind:unwind[j]=(i+1-duration)*dt
					check(m.drive_off>=0. and m.drive_off<=1.,"push range")
					check(is_finite(m.hair+m.skirt+m.purse+m.ribbon),"settle")
				if duration==rate and not rebound:
					print("half face/shoulder/waist/light, then 98% light at ",rate," Hz ",stamp)
					check(stamp.size()==5 and stamp[0]<stamp[1] and stamp[1]<stamp[2],"sequence")
					check(stamp[4]>.5 and stamp[4]<.87,"light time")
					check(unwind.size()==4 and unwind[0]<unwind[1] and unwind[1]<unwind[2] and unwind[2]<unwind[3],"face leads release")
					print("release eyes/face/shoulder/waist at ",rate," Hz ",unwind)
				check(m.walk_speed==1.0 and m.look<.001 and m.sight<.001 and m.waist<.001,"did not return")
	print("transition cases=420 peak deltas=",peak," errors=",errors)
	quit(int(errors>0))
