extends RefCounted

# One family birthday per season. Indexed in the same order as Family.NAMES.
const DATES := [64,109,17,50]
const NAMES := ["Laura","Joshua","Sophie","Cookie"]
const TITLES := ["Sweet peas","Two mugs","Rocket","Ferry","Pink kite","Ladybird","Tennis ball","Paw prints"]
const GREETINGS := [
	"The children have sent me out of the kitchen. Every time I go near the door somebody shouts 'It's only the wind!'",
	"A birthday the day after Christmas means everybody keeps the wrapping paper. I recognise the bit with the gravy on it.",
	"Joshua says I'm too wee to have a birthday that lasts all day. Tell him, will you?",
	"Cookie has turned up with the post, a sock and the end of a very long piece of string."]
const THANKS := [
	"Sweet peas! You remembered the wee bunch you gave me at the bus stop. I found one in a book last week, still purple.",
	"Our two mugs. I still make two cups when you're on the early boat. Sit with me a minute, love.",
	"Is that the Wee Rocket? You've even drawn the dent. We told the teacher it was there when we got it.",
	"That's me up at the wheel! I'll put this over my bed. Can I take her out someday when the water's like glass?",
	"That's my kite! Can we put the card up really high so it'll still be flying when I'm asleep?",
	"There's a ladybird just like that behind the curtain. I called her Patricia. Don't tell Mum.",
	"Cookie sets a very damp tennis ball on the card. She seems to think this is a request.",
	"Cookie adds a muddy paw print. A fair likeness, apart from the bit on the tablecloth."]
const INK := ["#2d8967","#bd493a","#366185","#965139","#d44874","#bf342e","#679430","#854635"]
const DESIGNS := [
	["...pp.....","..pyp..pp.","...p..pyp.","....x..p..",".pp.x.x...","pyp.x.x...",".p.x.x..xx","..x.xx.xx.","...xxx....",".....x...."],
	["..x....x..",".x....x...","..x....x..","..........","xxx..xxx..","xwxxyywyxx","xxx.xyyy.x","xxx.xyyyxx",".xx..yyy..",".........."],
	[".....x....","....xxx...","...xxwxx..","...xyyyx..","...xywyx..","...xxxxx..","..xxxxxxx.",".xxxyyyxxx","...y.y.y..",".....y...."],
	["..xx......","..yy..xx..","..xx..yy..",".xxxxxxxx.","..xwxwxwx.","..xwxwxwx.","yyyyyyyyyy",".xxxxxxxx.","..xxxxxx..","ww..ww..ww"],
	["....x.....","...xxx....","..xxxyx...",".xxxxyyy..","..xxyyy...","...xyy....","....x.....",".....x.pp.","...pp.x...","......x..."],
	["...x..x...","...xxxx...","..xxwwxx..",".pxxwwxxp.","pxxxwwxxxp","pxwxwwxwxp","pxxxwwxxxp",".pxxwwxxp.","..pxwwxp..","...pppp..."],
	["...xxxx...","..wxxxxw..",".xxwxxwxx.","xxxwxxwxxx","xxxwxxwxxx","xxwxxxxwxx","xwxxxxxxwx",".wxxxxxxw.","..xxxxxx..","...xxxx..."],
	["..xx..xx..","..xx..xx..","x........x","xx......xx","xx..xx..xx","...xxxx...","..xxxxxx..",".xxxxxxxx.",".xxx..xxx.",".........."]]

var cards := {}
var person := 0
var choice := 0
var replay := false

func read(g,i: int) -> void:
	if i<0 or not cards.has(NAMES[i]) or g.chapter.playing():
		return
	replay=true
	person=i
	choice=cards[NAMES[i]]%2
	g.chapter.start("birthday_card")
	g.chapter.beat=2

func start(g,i: int) -> void:
	person=i
	choice=1 if cards.get(NAMES[i],-1)==2*i else 0
	g._start_scene("birthday_card")

func finish(g) -> void:
	var who: String=NAMES[person]
	cards[who]=2*person+choice
	g.book.wishes[who]=g._day()
	g.sound.play("bell",0.4,1.35)
	g._show_notice("Card kept   •   "+who+"'s birthday in Calendar")
	if person==1 and g.seals.ready(g):
		g._show_notice("Joshua wants a turn   •   Meet at West Pier")

func icon(g,o,at: Vector2,id: int,size: float) -> void:
	o.draw_set_transform(at.round(),0,Vector2.ONE*size)
	g._sprite_pixels(o,Vector2.ZERO,DESIGNS[id],{"x":Color(INK[id]),"p":Color("#dc628a"),"y":Color("#f29d29"),"w":Color("#fffafa")},false)
	o.draw_set_transform(Vector2.ZERO)

func gift(o,p: Vector2,scale_factor: float) -> void:
	o.draw_set_transform(p.round(),0,Vector2.ONE*scale_factor)
	o.draw_rect(Rect2(-7,-4,14,11),Color("#362839"))
	o.draw_rect(Rect2(-6,-3,12,9),Color("#e55958"))
	o.draw_rect(Rect2(-1,-3,2,9),Color("#ffca6c"))
	o.draw_rect(Rect2(-6,-1,12,2),Color("#ffca6c"))
	for x in [-3,3]:
		o.draw_circle(Vector2(x,-5),2,Color("#ffe8a9"))
	o.draw_set_transform(Vector2.ZERO)

func draw_date(g,at: Vector2,i: int) -> void:
	var name: String=NAMES[i]
	var o=g.overlay
	if cards.has(name):
		icon(g,o,at+Vector2(23,31),cards[name],3)
	else:
		gift(o,at+Vector2(38,45),2)

func film(g) -> void:
	var o=g.overlay
	var beat: int=g.chapter.beat
	var who: String=NAMES[person]
	o.draw_texture_rect_region(g.INTERIORS,Rect2(0,0,960,380),Rect2(320,0,716,310))
	o.draw_rect(Rect2(0,0,960,380),Color("#23162ab0"))
	for i in 12:
		var at := Vector2(38+i*80,17+roundf(9*sin(i*0.8)))
		o.draw_colored_polygon(PackedVector2Array([at-Vector2(25,0),at+Vector2(25,0),at+Vector2(0,34)]),Color(INK[i%8]))
	o.draw_rect(Rect2(51,66,268,268),g.INK)
	o.draw_rect(Rect2(55,70,260,260),g.GOLD)
	g.Family.portrait(g,person,Vector2(59,74),7.0)
	o.draw_set_transform(Vector2.ZERO)
	for i in 2:
		if beat==2 and choice!=i:
			continue
		var at := Vector2(609 if beat==2 else 452+i*266,188)
		var active := choice==i and beat>0
		var id := 2*person+i
		o.draw_rect(Rect2(at-Vector2(111,121),Vector2(229,266)),g.INK)
		o.draw_rect(Rect2(at-Vector2(115,125),Vector2(230,264)),g.GOLD if active else Color("#bb9176"))
		o.draw_rect(Rect2(at-Vector2(107,117),Vector2(214,248)),Color("#ffeabd"))
		o.draw_string(ThemeDB.fallback_font,at-Vector2(99,79),"For "+who,HORIZONTAL_ALIGNMENT_CENTER,198,24,g.INK)
		icon(g,o,at-Vector2(65,63),id,13)
		o.draw_string(ThemeDB.fallback_font,at+Vector2(-99,106),TITLES[id],HORIZONTAL_ALIGNMENT_CENTER,198,21,g.INK)
		if active and beat==1:
			o.draw_colored_polygon(PackedVector2Array([at+Vector2(-15,163),at+Vector2(15,163),at+Vector2(0,143)]),g.GOLD)
	if beat==1:
		g._draw_story("BIRTHDAY CARD","Choose a picture for "+who+". You'll find the card on the calendar after the party.")
	else:
		g._draw_story(who.to_upper(),GREETINGS[person] if beat==0 else THANKS[person*2+choice])
