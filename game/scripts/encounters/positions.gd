extends RefCounted
## World coordinates shared by triggers, animation and the camera.
const STALL:=13060.0
const STALL_OPEN:=STALL-208
const STALL_END:=STALL+34
const SWITCH_SHOES:=2.73
const STALL_SAFE:=3.84
const SEAT:=15516.0
const DOOR_FILM:=10.5
const RESEAT:=.5
const KEY_FRAME:=13.5
const KEY_CATCH:=.81
const LIMIT:=17.6
const BATH:=19072.0
const BED_EMPTY:=6.48
const BED_RETURN:=9.31
const BED_REPEAT:=9.93
const BENCH:=8032.0
const FIRST_FOOTSTEP:=9630.0

# Screen-space crops and world-space destinations for moving scenery.
const STALL_DOOR=Rect2(STALL-77,177,191,373)
const STALL_SOURCE=Rect2(663,180,186,367)
const GLASS=Rect2(BATH-323.53,97.40,495.0,444.08)
const GLASS_SOURCE=Rect2(47,101,480,438)
const SHOTS=[
	[Vector4(12330,12840,13103,13609),12320.0],
	[Vector4(14961,15421,15525,15974),14880.0],
	[Vector4(18548,19018,19092,19574),18720.0]
]
