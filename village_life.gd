extends RefCounted

# Each stop stores foot position and time spent there in game minutes.
# Zero-duration corners let a walk turn without a stop or a new stride.
const ROUTES := {
	1: [Vector3(147,75,8),Vector3(206,75,6),Vector3(251,75,12),Vector3(178,75,7)],
	2: [Vector3(2160,-84,0),Vector3(2160,-63,0),Vector3(2300,-63,18),Vector3(2160,-63,0),Vector3(2160,-84,10)],
	3: [Vector3(2390,-84,0),Vector3(2390,-44,0),Vector3(2330,-44,9),Vector3(2460,-44,12),Vector3(2390,-44,0),Vector3(2390,-84,6)],
	4: [Vector3(865,1048,0),Vector3(829,1052,0),Vector3(829,1124,0),Vector3(935,1124,16),Vector3(829,1124,0),Vector3(829,1052,0),Vector3(865,1048,10)],
	5: [Vector3(1804,231,0),Vector3(1804,284,0),Vector3(1522,284,17),Vector3(1804,284,0),Vector3(1804,231,12)],
	6: [Vector3(2057,-328,12),Vector3(2057,-316,0),Vector3(2096,-316,7),Vector3(2057,-316,0)],
	7: [Vector3(1462,325,10),Vector3(1462,299,0),Vector3(1498,299,8),Vector3(1462,299,0)],
	8: [Vector3(157,213,9),Vector3(157,254,6),Vector3(133,254,4),Vector3(157,254,0)],
	9: [Vector3(930,-979,6),Vector3(930,-958,0),Vector3(848,-958,10),Vector3(930,-958,0)],
	# Market stalls, Hazel Wood, west fields, the pier and Market Street.
	19: [Vector3(2270,790,4),Vector3(2270,816,0),Vector3(2390,816,0),Vector3(2390,777,11),Vector3(2390,816,0),Vector3(2270,816,0)],
	20: [Vector3(1880,790,7),Vector3(1880,830,0),Vector3(1780,830,0),Vector3(1780,782,13),Vector3(1780,830,0),Vector3(1880,830,0)],
	21: [Vector3(-648,55,3),Vector3(-648,-126,0),Vector3(-553,-126,12),Vector3(-648,-126,0),Vector3(-648,185,8)],
	22: [Vector3(-808,461,2),Vector3(-808,660,0),Vector3(-694,660,11),Vector3(-808,660,0),Vector3(-808,374,6)],
	23: [Vector3(255,278,0),Vector3(201,278,0),Vector3(190,267,0),Vector3(190,238,7),
		Vector3(190,283,0),Vector3(122,283,0),Vector3(115,353,7),Vector3(122,328,0),Vector3(122,294,0),Vector3(253,294,6),Vector3(255,278,4)],
	24: [Vector3(2024,822,0),Vector3(2150,822,0),Vector3(2150,779,10),Vector3(2150,822,0),Vector3(1955,822,0),Vector3(1955,742,8),Vector3(1955,822,0)]
}
const SPEED := 32.0


static func follow(route: Array, minutes: float, speed: float, rest_facing := Vector2.DOWN) -> Array:
	var clock := fposmod(minutes,1440.0)-480.0
	var home := Vector2(route[0].x,route[0].y)
	if clock<0 or clock>=720:
		return [home,rest_facing,0.0]
	# Three four-hour shifts. Reverse the run after lunch and linger
	# longer at each stop in the evening. Return to base between shifts.
	var shift := floori(clock/240.0)
	var wait_scale := [1.0,1.35,1.8][shift] as float
	clock=fposmod(clock,240.0)
	var duration := 0.0
	for i in route.size():
		var a: Vector3 = route[i]
		var b: Vector3 = route[(i+1)%route.size()]
		duration+=a.z*wait_scale+Vector2(a.x-b.x,a.y-b.y).length()/speed
	# Finish the last circuit before closing, even after a save or time skip.
	if clock>=floorf(240.0/duration)*duration:
		return [home,rest_facing,0.0]
	clock=fposmod(clock,duration)
	var stride := 0.0
	for i in route.size():
		var direction := -1 if shift==1 else 1
		var stop: Vector3 = route[i*direction]
		var next: Vector3 = route[((i+1)%route.size())*direction]
		var a := Vector2(stop.x,stop.y)
		var b := Vector2(next.x,next.y)
		if clock<stop.z*wait_scale:
			return [a,rest_facing,0.0]
		if stop.z>0:
			stride=0.0
		clock-=stop.z*wait_scale
		var distance := a.distance_to(b)
		if clock*speed<distance:
			return [a.move_toward(b,clock*speed).round(),a.direction_to(b),stride+clock*speed]
		clock-=distance/speed
		stride+=distance
	return [home,rest_facing,0.0]


static func pose(person: int, minutes: float) -> Array:
	var speed := SPEED + float(person%5-2)*2.0
	return follow(ROUTES[person],minutes,speed)
