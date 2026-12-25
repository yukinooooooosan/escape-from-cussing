extends RefCounted
## A single sleeve chain. Angles are relative to down. An angled line of
## action can be blended with an exact wrist mark on a prop. The elbow
## stays on the same side of the line across the +/-PI boundary.
const UPPER=76.
const LOWER=68.
var origin:=Vector2.ZERO
var upper:=0.
var lower:=0.
var elbow:=Vector2.ZERO
var wrist:=Vector2.ZERO
var hand:=""
var angle:=0.

func set_angles(start:Vector2,a:float,b:float):
	origin=start
	upper=a
	lower=b
	elbow=start+Vector2.DOWN.rotated(upper)*UPPER
	wrist=elbow+Vector2.DOWN.rotated(lower)*LOWER
	hand=""
	angle=0.

static func aim(d:Vector2)->Vector2:
	var span:=clampf(d.length(),UPPER-LOWER+.01,UPPER+LOWER-.01)
	var along:=(UPPER*UPPER-LOWER*LOWER+span*span)/(2.*span)
	var a:=d.angle()+acos(clampf(along/UPPER,-1.,1.))
	var forearm:=Vector2.from_angle(d.angle())*span-Vector2.from_angle(a)*UPPER
	return Vector2(wrapf(a-PI*.5,-PI,PI),wrapf(forearm.angle()-PI*.5,-1.5*PI,.5*PI))

func pose(name:String,tilt:float):
	hand=name
	angle=tilt

# Folding in depth shortens the *projected* bones. The unseen depth of
# the elbow accounts for the remaining length. The palm itself stays
# on the moving mark and never changes sides when the arm straightens.
func pin(start:Vector2,target:Vector2,plane:float=1.):
	var delta:=target-start
	var span:=clampf(delta.length(),UPPER-LOWER+.01,UPPER+LOWER-.01)
	var axis:=delta.normalized() if delta.length_squared()>.001 else Vector2.DOWN
	var along:=(UPPER*UPPER-LOWER*LOWER+span*span)/(2.*span)
	var bend:=sqrt(maxf(.0,UPPER*UPPER-along*along))*plane
	origin=start
	wrist=start+axis*span
	elbow=start+axis*along+Vector2(-axis.y,axis.x)*bend
	upper=(elbow-start).angle()-PI*.5
	lower=(wrist-elbow).angle()-PI*.5

# Local key poses for the few gestures where both the palm and the
# elbow change sides. Interpolate projected points through the fold.
func arc(to_elbow:Vector2,to_wrist:Vector2,weight:float):
	elbow=elbow.lerp(to_elbow,weight)
	wrist=wrist.lerp(to_wrist,weight)
	upper=(elbow-origin).angle()-PI*.5
	lower=(wrist-elbow).angle()-PI*.5
