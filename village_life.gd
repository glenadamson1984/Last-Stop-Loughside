extends RefCounted

# A stop is (x, y, minutes after midnight). Repeated positions are visits.
# The same clock drives animation, interactions and the map, including after loading.
const ROUTES := {
	2: [Vector3(2160,-84,480), Vector3(2160,-63,484), Vector3(2300,-63,503),
		Vector3(2300,-63,510), Vector3(2160,-63,530), Vector3(2160,-84,534)],
	3: [Vector3(2390,-84,480), Vector3(2390,-44,485), Vector3(2330,-44,494),
		Vector3(2330,-44,500), Vector3(2460,-44,518), Vector3(2460,-44,525),
		Vector3(2390,-44,535), Vector3(2390,-84,540)],
	4: [Vector3(865,1048,480), Vector3(829,1052,486), Vector3(829,1124,496),
		Vector3(935,1124,512), Vector3(935,1124,522), Vector3(829,1124,538),
		Vector3(829,1052,548), Vector3(865,1048,554)],
	5: [Vector3(1804,231,480), Vector3(1804,284,487), Vector3(1522,284,522),
		Vector3(1522,284,536), Vector3(1804,284,571), Vector3(1804,231,578)]
}
const COUNTER := [Vector3(147,75,0), Vector3(178,75,4), Vector3(178,75,7),
	Vector3(246,75,15), Vector3(246,75,19), Vector3(147,75,30)]


static func pose(person: int, minutes: float) -> Array:
	var route: Array = COUNTER if person == 1 else ROUTES[person]
	var clock := fposmod(minutes,1440.0)
	if person == 1:
		clock = fposmod(clock,30.0)
	elif clock >= 480 and clock < 1200:
		clock = 480 + fposmod(clock - 480,120.0)
	var first: Vector3 = route[0]
	var distance := 0.0
	for i in range(1,route.size()):
		var last: Vector3 = route[i]
		var a := Vector2(first.x,first.y)
		var b := Vector2(last.x,last.y)
		if clock >= first.z and clock < last.z:
			if a == b:
				return [a,Vector2.DOWN,0.0]
			var t := inverse_lerp(first.z,last.z,clock)
			return [a.lerp(b,t).round(), a.direction_to(b), distance + t*a.distance_to(b)]
		distance += a.distance_to(b)
		first = last
	return [Vector2(first.x,first.y),Vector2.DOWN,0.0]
