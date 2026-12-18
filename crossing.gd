extends RefCounted

const DAWN := preload("res://art/dawn.png")
const BOAT := preload("res://art/boat.png")
const LINE_COUNT := 3
const CAP := ["..##########...",".#bbbbbbbbbb#..","#bBBbbbbbbbbb#.","#bbbbbbbbbbbb#.","#YYYYYYYYYYYY#.","###############"]
const BEARD := ["......S....#","......SS###.","......SSSSS#",".......#SSS#","........###."]
var elapsed := 0.0
var shot := 0.0
var replay_line := -1


func replay() -> void:
	replay_line=0
	elapsed=0.0
	shot=0.0


func play_replay(g, delta: float, cancel: bool) -> void:
	elapsed+=delta
	shot+=delta
	if cancel:
		replay_line=-1
	elif Input.is_action_just_pressed("interact"):
		replay_line+=1
		shot=0.0
		if replay_line==LINE_COUNT:
			g.sound.play("bell",0.55)
			replay_line=-1


func advance(g) -> void:
	g.dialogue_line += 1
	shot = 0.0
	if g.dialogue_line == LINE_COUNT:
		g.sound.play("bell",0.55)


func draw(g, returning := false) -> void:
	var o = g.overlay
	var t: float = g.chapter.elapsed+3.0 if returning else elapsed
	var line: int = g.chapter.beat if returning else g.dialogue_line
	if replay_line>=0:
		line=replay_line
	var memory_shot := returning and line==2
	var skipper := returning and not memory_shot
	var wide := line==0 or (returning and line>=4)
	# Two camera setups. The water, ferry, birds and distant shore move independently.
	var width := 444.0 if wide else 729.0
	var left := roundf(-54+359*(1-exp(-t/4))) if wide else roundf(40+32*sin(t*0.19))
	var baseline := 346+roundf(2.5*sin(t*2.15))
	var height := roundf(width*BOAT.get_height()/BOAT.get_width())
	var boat := Rect2(left,baseline-height,width,height)
	var pan := -roundf(80*(1-exp(-t/15)))
	o.draw_texture_rect(DAWN,Rect2(pan,-42,1040,585),false)
	for i in 5:
		var x := fposmod(920+i*41-t*(22+i),1100.0)-70
		var y := 66.0+sin(i*12.3)*21+sin(t+i)*4
		var wing := sin(t*4.5+i*0.7)*5
		for side in [-1,1]:
			o.draw_line(Vector2(x,y),Vector2(x+side*5,y-3),Color("#58384d"),2)
			o.draw_line(Vector2(x+side*5,y-3),Vector2(x+side*11,y-3+wing),Color("#58384d"),2)
	for i in 100:
		var p := Vector2(fposmod(i*129.0-t*(15+i%52),995)-35,251+i*71%118)
		o.draw_rect(Rect2(p,Vector2(4+i%29,2)),Color(1.0,0.84,0.63,0.16+0.12*sin(t*3+i)))
	for i in 11:
		var age := fposmod(t*0.65+i/11.0,1.0)
		var p := boat.position+Vector2(width*0.12-93*age,height*0.28-age*48)
		o.draw_circle(p,3+age*10,Color(0.39,0.27,0.38,0.42*(1-age)))
	var deck := roundf(baseline-height*0.245)
	var grandad := Vector2(roundf(left+width*(0.43 if returning and wide else 0.53)),deck)
	var child := Vector2(roundf(left+width*0.67),deck)
	var size := 3.0 if wide else 5.0
	o.draw_set_transform(grandad,0,Vector2.ONE*size)
	g._draw_avatar(Vector2.ZERO,Vector2.RIGHT,0.0,o,0 if skipper else 7)
	g._sprite_pixels(o,Vector2(-7,-27),CAP,{"#":Color("#302538"),"B":Color("#566986"),"b":Color("#283a58"),"Y":Color("#edb652")},false)
	if not skipper:
		g._sprite_pixels(o,Vector2(-6,-15),BEARD,{"#":Color("#483446"),"S":Color("#e6d9bb")},false)
	if line==0:
		o.draw_line(Vector2(0,-8),Vector2(9,-12),Color("#39854c"),3)
		o.draw_circle(Vector2(10,-12),1.6,Color("#ffcb94"))
	if returning and wide:
		for i in 6:
			var passenger := Vector2(roundf(left+width*(0.52+i*0.069)),deck)
			o.draw_set_transform(passenger,0,Vector2.ONE*2)
			g._draw_avatar(Vector2.ZERO,Vector2.LEFT if i<4 else Vector2.RIGHT,0,o,25+i)
	else:
		o.draw_set_transform(child,0,Vector2.ONE*(size-1))
		g._draw_avatar(Vector2.ZERO,Vector2.RIGHT if line==0 and t<2.1 else Vector2.LEFT,0,o,25 if skipper else 0)
	o.draw_set_transform(Vector2.ZERO)
	o.draw_texture_rect(BOAT,boat,false)
	for i in 74:
		var age := fposmod(t*0.83+i*0.317,1.0)
		var x := left-214*age+18+(i*29)%40
		var y := baseline+age*12+(i%11)-8
		o.draw_rect(Rect2(x,y,6+i%15,3),Color(1,0.97,0.81,0.95-age*0.9))
	for i in 42:
		var x := left+width*0.95-fposmod(t*92+i*47,width*0.92)
		o.draw_rect(Rect2(x,baseline-4+i%7,11+i%20,2),Color("#b2e0d9b8"))
	o.draw_rect(Rect2(0,0,960,39),Color("#172334e5"))
	if returning:
		var beat: Array = g.chapter.current()
		g._label(Vector2(32,26),"LOUGHSIDE    /    SUMMER 1974" if memory_shot else "LOUGHSIDE    /    THE MORNING CROSSING",16,g.GOLD)
		g._draw_story(beat[0].replace("{name}",g.player_name.to_upper()),beat[1])
		return
	g._label(Vector2(32,26),"LOUGHSIDE    /    SUMMER 1974",16,g.GOLD)
	var address := "my girl" if g.character_style==0 else "my boy"
	var lines := ["See the wee light in the kitchen window? Your granny leaves it on till she sees us coming round the point.",
		"Our home will always be on this island. When you grow up, you'll always come back to see us, won't you, %s?" % address,
		"I will, Grandad. And next time I'm steering."]
	g._draw_story("GRANDAD" if line<2 else g.player_name.to_upper()+"  /  AGE EIGHT",lines[line])
	if shot<0.38:
		o.draw_rect(Rect2(0,0,960,540),Color(0.04,0.08,0.15,(1.0-smoothstep(0.0,0.38,shot))*(1.0 if line==0 else 0.42)))
