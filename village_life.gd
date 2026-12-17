extends RefCounted

# Each stop stores foot position and time spent there in game minutes.
# Zero-duration corners let a walk turn without a stop or a new stride.
const ROUTES := {
	1: [Vector3(164,132,9),Vector3(145,149,0),Vector3(83,149,7),Vector3(105,137,0),Vector3(173,137,12)],
	2: [Vector3(2160,-84,0),Vector3(2160,-63,0),Vector3(2300,-63,18),Vector3(2160,-63,0),Vector3(2160,-84,10)],
	3: [Vector3(2390,-84,0),Vector3(2390,-44,0),Vector3(2330,-44,9),Vector3(2460,-44,12),Vector3(2390,-44,0),Vector3(2390,-84,6)],
	4: [Vector3(865,1048,0),Vector3(829,1052,0),Vector3(829,1124,0),Vector3(935,1124,16),Vector3(829,1124,0),Vector3(829,1052,0),Vector3(865,1048,10)],
	5: [Vector3(1804,231,0),Vector3(1804,284,0),Vector3(1522,284,17),Vector3(1804,284,0),Vector3(1804,231,12)],
	6: [Vector3(2057,-328,12),Vector3(2057,-316,0),Vector3(2096,-316,7),Vector3(2057,-316,0)],
	7: [Vector3(1462,325,10),Vector3(1462,299,0),Vector3(1498,299,8),Vector3(1462,299,0)],
	8: [Vector3(157,213,9),Vector3(157,254,6),Vector3(133,254,4),Vector3(157,254,0)],
	9: [Vector3(930,-979,6),Vector3(930,-958,0),Vector3(848,-958,10),Vector3(930,-958,0)],
	# Market stalls, Hazel Wood, west fields, the pier and Market Street.
	19: [Vector3(2270,790,4),Vector3(2270,816,0),Vector3(2354,816,0),Vector3(2354,777,11),Vector3(2354,816,0),Vector3(2270,816,0)],
	20: [Vector3(1880,790,7),Vector3(1880,830,0),Vector3(1746,830,0),Vector3(1746,782,13),Vector3(1746,830,0),Vector3(1880,830,0)],
	21: [Vector3(-648,55,3),Vector3(-648,-126,0),Vector3(-553,-126,12),Vector3(-648,-126,0),Vector3(-648,185,8)],
	22: [Vector3(-808,461,2),Vector3(-808,660,0),Vector3(-694,660,11),Vector3(-808,660,0),Vector3(-808,374,6)],
	23: [Vector3(255,278,0),Vector3(201,278,0),Vector3(190,267,0),Vector3(190,238,7),
		Vector3(190,283,0),Vector3(122,283,0),Vector3(115,353,7),Vector3(122,328,0),Vector3(122,294,0),Vector3(253,294,6),Vector3(255,278,4)],
	24: [Vector3(2024,822,0),Vector3(2114,822,0),Vector3(2114,779,10),Vector3(2114,822,0),Vector3(1955,822,0),Vector3(1955,742,8),Vector3(1955,822,0)]
}
const SPEED := 51.0


# Outings begin and end at the same spot as the ordinary circuit.
# The shared clock keeps the live map, dialogue and footsteps in sync.
const RAIN_ROUTES := {
	19:[Vector3(2270,790,14),Vector3(2270,815,0),Vector3(2113,815,0),Vector3(2113,774,32),Vector3(2113,815,0),Vector3(2270,815,0)],
	20:[Vector3(1880,790,25),Vector3(1880,818,0),Vector3(1955,818,10),Vector3(1880,818,0)],
	21:[Vector3(-648,55,10),Vector3(-648,282,0),Vector3(-518,282,0),Vector3(-518,253,0),Vector3(-532,253,31),Vector3(-518,253,0),Vector3(-518,282,0),Vector3(-648,282,0)],
	22:[Vector3(-808,461,9),Vector3(-808,288,0),Vector3(-658,288,20),Vector3(-808,288,0)],
	23:[Vector3(255,278,2),Vector3(192,278,0),Vector3(192,234,30),Vector3(192,278,0)],
	24:[Vector3(2024,822,4),Vector3(1744,822,0),Vector3(1744,772,32),Vector3(1744,822,0)]
}
const WEEKEND_ROUTES := {
	19:[Vector3(2270,790,6),Vector3(2270,814,0),Vector3(2041,814,0),Vector3(2041,787,12),Vector3(2041,814,0),Vector3(2270,814,0)],
	20:[Vector3(1880,790,8),Vector3(1880,835,0),Vector3(2115,835,0),Vector3(2115,776,18),Vector3(2115,835,0),Vector3(1880,835,0)],
	21:[Vector3(-648,55,6),Vector3(-648,-124,0),Vector3(-357,-124,16),Vector3(-648,-124,0)],
	22:[Vector3(-808,461,4),Vector3(-808,661,0),Vector3(-614,661,17),Vector3(-808,661,0)],
	23:[Vector3(255,278,4),Vector3(120,278,0),Vector3(120,218,0),Vector3(88,218,19),Vector3(120,218,0),Vector3(120,278,0)],
	24:[Vector3(2024,822,3),Vector3(2355,822,0),Vector3(2355,778,15),Vector3(2355,822,0)]
}
const RAIN_VISITS := ["the vets","Market Square","the cottage","Hazel Wood","Niall's shop","the Copper Hare"]
const WEEKEND_VISITS := ["the fountain","the vets","the north trail","Mill Burn","the net shed","the surgery"]
const DAILY_VISITS := ["the surgery","the Copper Hare","the hazels","the west fields","the mill","the vets"]


static func wet_day(day: int) -> bool:
	return day%112<84 and day%4==2


static func schedule(person: int, minutes: float) -> String:
	var day := floori(minutes/1440.0)
	var i := person-19
	if wet_day(day):
		return "09:00 – 15:00    Rain route to "+RAIN_VISITS[i]
	if day%7 in [1,2]:
		return "10:00 – 14:00    Weekend visit to "+WEEKEND_VISITS[i]
	return "08:00 – 20:00    Regular calls at "+DAILY_VISITS[i]


static func follow(route: Array, minutes: float, speed: float, rest_facing := Vector2.DOWN, outing := Vector2.ZERO) -> Array:
	var clock := fposmod(minutes,1440.0)-480.0
	var home := Vector2(route[0].x,route[0].y)
	if clock<0 or clock>=720:
		return [home,rest_facing,0.0]
	# Three four-hour shifts. Reverse the run after lunch and linger
	# longer at each stop in the evening. Return to base between shifts.
	var shift := floori(clock/240.0)
	var wait_scale := [1.0,1.35,1.8][shift] as float
	var span := 240.0
	if outing!=Vector2.ZERO:
		var period := 0 if clock<outing.x else (1 if clock<outing.y else 2)
		var bounds := [0.0,outing.x,outing.y,720.0]
		span=bounds[period+1]-bounds[period]
		clock-=bounds[period]
		shift=period
		wait_scale=1.0 if period!=2 else 1.6
	else:
		clock=fposmod(clock,span)
	var duration := 0.0
	for i in route.size():
		var a: Vector3 = route[i]
		var b: Vector3 = route[(i+1)%route.size()]
		duration+=a.z*wait_scale+Vector2(a.x-b.x,a.y-b.y).length()/speed
	# Finish the last circuit before closing, even after a save or time skip.
	if clock>=floorf(span/duration)*duration:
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


const Festivals := preload("res://festivals.gd")
# Leave the fountain and the children's line clear on market days.
const MARKET_ROUTES := {
	19:[Vector3(2270,793,8),Vector3(2270,840,0),Vector3(2354,840,0),Vector3(2354,777,11),Vector3(2354,840,0),Vector3(2270,840,0)],
	20:[Vector3(1880,790,9),Vector3(1880,842,0),Vector3(1800,842,0),Vector3(1800,781,12),Vector3(1800,842,0),Vector3(1880,842,0)],
	24:[Vector3(1975,787,9),Vector3(1975,850,0),Vector3(2054,850,11),Vector3(1975,850,0)]
}


static func pose(person: int, minutes: float) -> Array:
	var speed := 39.0 if person==1 else SPEED + float(person%5-2)*2.0
	var day := floori(minutes/1440.0)
	var clock := fposmod(minutes,1440.0)
	if MARKET_ROUTES.has(person) and day%112 in Festivals.DATES:
		return follow(MARKET_ROUTES[person],minutes,speed)
	if RAIN_ROUTES.has(person) and wet_day(day):
		var wet := clock>=540 and clock<900
		return follow(RAIN_ROUTES[person] if wet else ROUTES[person],minutes,speed,Vector2.DOWN,Vector2(60,420))
	if WEEKEND_ROUTES.has(person) and day%7 in [1,2]:
		var visiting := clock>=600 and clock<840
		return follow(WEEKEND_ROUTES[person] if visiting else ROUTES[person],minutes,speed,Vector2.DOWN,Vector2(120,360))
	return follow(ROUTES[person],minutes,speed)
