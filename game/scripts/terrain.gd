extends RefCounted
## World x is measured along the fixed horizontal axis. Rising and descending
## flights start on stride boundaries, so stance anchors stay on the treads.
const STEP := 104.0
const HALF := STEP * 0.5
const RISE := 24.0
const STEPS := 8
const FLIGHT := HALF * STEPS
const UP := 82.0 * STEP
const DOWN := 89.0 * STEP
const FLOOR := 622.0
const SIZE := STEP / 136.0

# Reuse the bridge's descending flight in local coordinates. The offset
# between the lower landings is an even number of strides (including the
# bridge's extra treads), so the legs rejoin the street in the same phase.
const LANDING:=1820.
const FIRST:=19.*STEP
const BOTTOM:=FIRST+FLIGHT

static func footing(x:float)->float:
	return DOWN+x-FIRST if x>=LANDING and x<BOTTOM+2.*STEP else x

static func stair(x: float) -> bool:
	return (x >= UP and x < UP + FLIGHT) or (x >= DOWN and x < DOWN + FLIGHT)

static func level(x: float) -> float:
	return clampf((x - UP) / HALF, 0, STEPS) - clampf((x - DOWN) / HALF, 0, STEPS)

static func height(x: float) -> float:
	return -RISE * (floorf(clampf((x - UP) / HALF, 0, STEPS)) - floorf(clampf((x - DOWN) / HALF, 0, STEPS)))

static func phase(x: float) -> float:
	return (x + clampf(x - UP, 0, FLIGHT) + clampf(x - DOWN, 0, FLIGHT)) / STEP

static func anchor(index: int) -> float:
	var p := (index + 0.5) * STEP
	var a := clampf(p - UP, 0, 2.0 * FLIGHT) * 0.5
	var b := clampf(p - DOWN - FLIGHT, 0, 2.0 * FLIGHT) * 0.5
	return p - a - b
