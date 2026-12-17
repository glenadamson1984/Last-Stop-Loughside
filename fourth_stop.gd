extends RefCounted

# These values go into existing save slots. Append new steps at the end.
enum Step { QUIET, BROKEN, OVEN, SIGNAL, LETTER, ROUND, HOMEWARD, FLUE, REOPENED }
const UNA := Vector2(1804, 231)
const ISLAND := Rect2(456, 836, 746, 570)
const PIER := Rect2(810, 758, 38, 107)
const BERTH := Vector2(829, 735)
const BOARD := Vector2(829, 778)
const SHELTER := Vector2(758, 994)
const POSTBOX := Vector2(956, 1120)
const BOATHOUSE := Rect2(884, 963, 144, 74)
const ROSIE := Vector2(865, 1048)
const BELL := Vector2(743, 991)
const OLD_LANDING := "Willow Bank"
const LANDING_ART := preload("res://art/landing.png")
const SQUALL := preload("res://art/squall.png")
const TITLE := "The Fourth Stop"

# A beat holds the speaker, their line, and an optional camera or artwork cue.
const SCENES := {
	"council_notice":[
		["DISTRICT COUNCIL","Review of the island ferry. No passengers recorded on the morning service. The council proposes to withdraw it.","notice"],
		["THE SKIPPER","No passengers? Grandad wrote the names on the back of the page. They've only copied the front.","notice"],
		["ROSIE","Show them who needs her. Get the six weans at Eastshore to write it themselves. And keep three days of school bread receipts.","notice"],
		["ROSIE","They'll want the hull and engine signed off by Kelly's crew too. Bring it all back here. We'll make sure they read both sides.","notice"]
	],
	"seventh_passenger":[
		["SOPHIE","That's Ben's boat! He gave me his red pencil to do the stripe. But look, he's missed somebody out.","drawing"],
		["JOSHUA","I counted all six. Twice. Even the one being sick behind the wheelhouse.","drawing"],
		["SOPHIE","Cookie! She goes down to the pier every morning. She ought to get a go at steering too.","drawing"],
		["LAURA","There we are. Seven passengers. Put it up above the wee chest, love. Your grandad kept all your drawings in there.","drawing"]
	],
	"council_return":[
		["DISTRICT COUNCIL","Service renewed. The crossing will remain on the timetable. Please find enclosed one drawing of a ferry, returned as requested.","notice"],
		["ERIN","Look at the wee light in the kitchen window. Someone's waiting for us.","crossing"],
		["GRANDAD  /  A MEMORY","Our home will always be on this island. When you grow up, you'll always come back to see us, won't you?","crossing"],
		["{name}","I did, Grandad. And this time I'm steering.","crossing"],
		["THE FERRY LOG","Six passengers. Three school receipts. One drawing. On the other side of the page, there's room for tomorrow.","crossing"],
		["MAEVE","I was going to put up a sign saying 'Welcome home'. Then I thought, sure, who'd be baking the bread here all this time if you weren't home already?","crossing"],
		["THE END","","homecoming"]
	],
	"spare_chair":[
		["MAEVE","Twenty coins, as promised. Will you bring me the same every Sunday? There's somebody I want you to meet.","cafe_table"],
		["BERT","She means the chair. Your grandad kept it free on Sundays for whoever came off the ferry on their own.","cafe_table"],
		["MAEVE","First winter I was here, I sat there every week. Never paid a penny. Now it's my turn to put the kettle on.","cafe_table"]
	],
	"kitchen_secret":[
		["MAEVE","Three orders! I reckon I can trust you with your granny's secret. See the writing on this old jam label?","cafe_table"],
		["GRANNY'S RECIPE","A wee grated apple from the garden will stretch two measures of blackberries to a full jar. Leave the skins on.","cafe_table"],
		["MAEVE","Kate's agreed to drop the windfalls at your cottage. Two loads of berries per jar from now on. And the twenty coins are yours, as usual.","cafe_table"]
	],
	"tape_found":[
		["LEAH","Here, put these on. That's your grandad laughing at the end of side A. Then there's two wee bells. Hear them?","tape"],
		["LEAH","I thought it was the ferry, only the box says Hazel Wood. Ask Bert. He could tell you which boat was in by the squeak of her rope.","tape"]
	],
	"tape_copied":[
		["LEAH","That scrap fits the case exactly. Oh, would you look at the other side. That's your name in your granny's writing.","tape"],
		["LEAH","I've made you a copy. There's a player on your kitchen table. Take your time with it. I'll keep the original safe.","tape"]
	],
	"tape_play":[
		["SIDE B    /    WEST PIER","Water against the boards. Two high, thin rings. Someone drops a spoon.","tape"],
		["SIDE B    /    HAZEL WOOD","Rain patters on a sack. A page turns. In the case there's a note in Grandad's hand.","tape"],
		["GRANDAD'S NOTE","You asked if the island still sounded the same without you. We made a fair go at it. Couldn't get the kitchen right.","tape"],
		["GRANDAD'S NOTE","Turns out the sound we were missing was you coming through the door.","tape"]
	],
	"hollow_bells":[
		["ERIN","Five bells. Hold your breath after the last one. Sometimes the mountain answers.","festival"],
		["RONAN","There! That's six! Go on then, tell me how a wheelie bin learnt to play in tune.","festival"]
	],
	"harbour_bells":[
		["ERIN","Your grandad taught us this. Said the folk on the late boat deserved a carol too.","festival"],
		["LUCY","Look at them all flashing their torches back from the pier. Even the man who says he hates Christmas.","festival"]
	],
	"lamp_box":[
		["THE THIRD LAMP","‘And one for the one who waits up.’ Under the lid, folded round a spare wick, there's a little red flag.","fog"],
		["GRANNY'S HANDWRITING","I sewed a yellow stripe through it, {name}. There are seven red boats on this lough and I've waved at every blessed one of them.","fog"],
		["THE FOG LINE","As the flag goes up, three lights appear in the cottage window across the water. One. Two. Three.","fog"]
	],
	"may_letter":[
		["WILLOW BANK","A pansy falls from the folded paper. Behind it, in purple crayon, a ferry full of little faces.","may"],
		["AOIFE’S DRAWING  /  AGE SIX","Dear Mam, I put the pansies on the boat. They want to see where you work. Please mind nobody picks them.","may"],
		["MAY  /  MANY YEARS LATER","You were right, pet. The purple ones DO have wee faces. I grew a whole crowd to wave you home.","may"],
		["MAY","Look for me at the back. I'm the one with the big yellow hat. All my love, Mam.","may"]
	],
	"penny_burn":[
		["MILL BURN","The little hull turns in the current. Under the paint, two letters appear. They're your grandad's initials.","penny"],
		["OWEN","I made him one when I was six. He kept her on the dashboard for forty years. Said he'd need a spare if the big one sank.","penny"]
	],
	"penny_school":[
		["RONAN","Miss, it's the real one! Look, even the wee red stripe goes crooked at the back.","penny"],
		["ERIN","We'll need a timetable. First sailing after sums. Last one before the school bus.","penny"],
		["RONAN","Will you tell Owen we've a spare boat now? He can have a lift any time he likes.","penny"]
	],
	"bakers_dozen":[
		["MOIRA","Twelve marks, four in each bunch. That's the order for the pier. Then there's that one in red.","dozen"],
		["BERT","My first week on the night boat I hadn't the price of a sandwich. Your granny left a loaf in here. Told me she'd done her sums wrong.","dozen"],
		["BERT","Forty years keeping books for the mill and that was her only mistake. Made it every Friday, mind.","dozen"],
		["MOIRA","I'll put the first one in. For every twelve bags of flour you put through the bakery on paid orders, I'll leave another here.","dozen"]
	],
	"mill_burn":[
		["KATE","Your granny had a wheel that watered four beds at once. I took the pipes off to clean them before the flood. Knew I should've drawn a picture.","sluice"],
		["MILL BURN","Turn the bends to carry water from the wheel on the right, through all four numbers in order, to the fields on the left.","sluice"],
		["KATE","Listen to her go! That's the first drink sorted. Come back to the wheel when the blue drops appear and give the shoots another.","sluice"]
	],
	"seed_club":[
		["RONAN","Kate showed us your granny's book. We found our school stamp on the very last page. We owed her a packet from 1974.","sprouts"],
		["ERIN","Which of us grew the tallest shoot? There's a spare packet for you if you can pick the winner.","sprouts"],
		["TARA","","sprouts"],
		["KATE","I've brought three from my own store till the wee ones get a crop. Every week we'll put three packets in that box, even in the holidays.","sprouts"],
		["ERIN","You can borrow them forever. That's what makes it a library. You do have to read our diary, mind.","sprouts"]
	],
	"paper_bags":[
		["KATE'S NOTE","Your granny saved her best wheat in three paper bags. She'd make me write the labels because my writing was that bit bigger.","seed_book"],
		["KATE'S NOTE","One wet summer we lost the lot. She took down the second bag. I asked what we'd do next year. She said to keep an eye on the gate.","seed_book"],
		["KATE'S NOTE","Half the island came up the lane that evening, each with a wee paper bag in their hand. I've left you the book.   — Kate","seed_book"],
		["FOR A FRIEND","There's a packet inside the back cover. 'For the box to the right of the school door, Eastshore.' Underneath, in pencil, 'Don't forget to water.'","seed_book"]
	],
	"regatta_start":[
		["ERIN","It's the summer regatta! Red flags first, yellow next, mint last. I'll start the watch when you reach the red pair.","festival"],
		["ERIN","Joshua and the school built the Wee Rocket. Beat her nine seconds for a gold pennant. Every finisher gets twenty coins. Come back here before midnight.","festival"]
	],
	"regatta_end":[
		["ERIN","There we are! {time} from red to mint. Your best is {best}. Twenty coins and a flag for your mantelpiece.","festival"],
		["ERIN","I've kept your grandad's time on the board as well. Nobody else has finished a crossword on the way round.","festival"]
	],
	"tasting_start":[
		["ERIN","Welcome to the Spring Tasting! The grown-ups are barred from judging after last year's business with the brown envelope.","festival"],
		["CONOR","It was a sandwich. Anyway, bring me a loaf, then Tara a jar of jam and Ronan some fresh berries. Come back to Erin for the results.","festival"]
	],
	"tasting_end":[
		["ERIN","Nine, ten and... Ronan, it's out of ten! Ah well. Thirty points, thirty coins and the red ribbon!","festival"],
		["RONAN","I borrowed the point Conor didn't use. Here's your last slice. We saved it for the baker this year.","festival"]
	],
	"turnip_start":[
		["ERIN","Happy Halloween! We grew the turnips at school. Conor was meant to carve a giant. He's done the headmaster.","festival"],
		["ERIN","Light them in the order on this wee rhyme. A dog with a sore paw, a hare with a fiddle, a man with a plaster to put on the middle.","festival"]
	],
	"turnip_end":[
		["ERIN","Count them. Three up the street and one at your feet. Who lit that last one?","festival"],
		["CONOR","I saw a big hand come over the roof. Smelled of turf smoke. Left a thumbprint the size of my dinner plate.","festival"],
		["ERIN","Best take it home. If the giant comes asking for it, tell him Conor's away to his granny's.","festival"]
	],
	"blue_tin":[
		["BRÍD","Where did you get that? Una used to bring me my dinner in it when I was serving my time. I was the only girl in the place.","tin"],
		["BRÍD","First week, one of the lads told me to fetch a left-handed spanner. Una took him at his word. Made me one in the school metalwork room.","tin"],
		["BRÍD","It's still in here. See the wee L? I've been meaning to call round to her for months. It's only up the road, for goodness' sake.","tin"],
		["BRÍD","Tell her lunch is here tomorrow. Twelve coins a loaf from now on, if you'll keep bringing the bread. I'll sort the tea.","tin"]
	],
	"missing_bar":[
		["NIAMH","The last bar! I was eight when he taught me that tune. The horn went every time we got to the end. I thought he was doing it on purpose.","duet"],
		["NIAMH","I'll take the fiddle. You take the two bells. Left for the low one, right for the high one. No rush, love. I'll wait on you.","duet"],
		["NIAMH","It's the doorbell at our old house. Mam rang it like that when she came off the first boat. I haven't heard that sound since we moved.","duet"],
		["NIAMH","Would you play it on the first crossing each morning? I'll open the window for her. She's up at six anyway, counting the gulls.","duet"]
	],
	"stowaway":[
		["HUGH","You'd swear that basket was purring. Here, lift the corner of that towel.","laundry"],
		["HUGH","A wee ginger girl! Janet said the surgery cat had kittens. If she's staying she'll need a name. What do you reckon?","laundry"],
		["JANET  /  ON THE PHONE","{cat}? Aye, she's weaned. Your grandad brought her mother over on the ferry. Looks like you've a family business there.","laundry"],
		["HUGH","Right then, {cat}. I'll give you a bed by the range. In return, there's a gentleman under the skirting board I'd like you to meet.","laundry"]
	],
	"two_rings":[
		["BRÍD","Una heard the rattle before she saw the bike. Your grandad used to give two rings for bread. One for the post. Three if he'd spotted the school inspector.","handlebars"],
		["BRÍD","Look under the rust. That's his first winter on the ferry. I've time for a lick of paint while the bell's off. What colour?","handlebars"],
		["UNA","There it is! I heard that sound every morning for thirty years. Went straight to the drawer for the bread knife there.","handlebars"],
		["BRÍD","Your name on the crossbar now. We'll put two extra coins by for every loaf you bring either of us on that bike.","handlebars"]
	],
	"two_lights":[
		["SOPHIE","When they took the boards away I found a wee blue sweet wrapper stuck in the corner. Look what happens when I hold it up.","paper"],
		["SOPHIE","I've enough wrappers for two the same. One for here and one for the boat. Which will we make?","paper"],
		["LAURA","Your granny kept a light on till the ferry got in. I used to wonder how she knew which boat was his.","paper"],
		["SOPHIE","Now when I see yours coming round the point I can flash mine back. Twice means hurry up, your tea's out.","paper"]
	],
	"doorpost":[
		["LAURA","Kelly took the rotten trim off while he was fixing the leak. Look, under the paint. That's your name, love.","measure"],
		["JOSHUA","That's you? I'm taller than you! Well, taller than you were. Could we put our names beside yours?","measure"],
		["SOPHIE","I've taken my shoes off. Make Joshua take his off too. And his hair.","measure"],
		["LAURA","Your grandad marked it every season. Let's do that too. Four visits, then I'll put sweet peas along that bare fence.","measure"]
	],
	"another_mark":[
		["LAURA","Backs against the post. Feet flat, please. That goes for all four of yours too, Cookie.","measure"],
		["JOSHUA","I've kept the pencil in the biscuit tin so nobody would lose it. Didn't want to risk leaving the biscuits in there.","measure"],
		["SOPHIE","I've grown! Write it down quick before I get little again.","measure"],
		["LAURA","Another line on the old wood. Your grandad would have loved this.","measure"]
	],
	"garden_film":[
		["SOPHIE","Mum's lent us a sheet. Joshua's borrowed a projector from school. Cookie's eaten the tickets. Can we start?","projector"],
		["JOSHUA","There's no arrow on the reel. Which way does it go? Try it both ways and see.","projector"],
		["LAURA","There's your grandad on the pier! And look who's taking the postbag off him.","projector"],
		["SOPHIE","Grandad had a springer too! One brown sock, just like Cookie's. Look at the letters going straight into the water!","projector"],
		["JOSHUA","Granny's written on the last bit of film. 'First and last day on the post. Promoted to passenger.'","projector"],
		["SOPHIE","Let's leave the hooks up. We could have a picture house right here in our own back garden.","projector"]
	],
	"farls":[
		["COLM","Your granny paid me in soda bread for carrying the milk up the hill. She'd a line drawn on the jug. Aye, I found that out the hard way.","griddle"],
		["COLM","See the one lifting at the edge? Turn that one first. Use the direction marked on the bread. The others can wait.","griddle"],
		["COLM","A hot one for you. Three in the tea towel for home. Share a lunch with each of them and see what they dream up for the window bags.","griddle"]
	],
	"fold_dough":[
		["MOIRA","Got a pair of hands free? I'll show you how your grandad used to fold a loaf. He learnt it here before he ever took the ferry out.","dough"],
		["MOIRA","Bring the left edge into the middle. Nice and easy.","dough"],
		["MOIRA","Now the right edge, just over the first one.","dough"],
		["MOIRA","Heel of your hand down the seam. Give it a good press.","dough"],
		["MOIRA","There now. First time he tried that he forgot to roll his sleeves up. Took half the batch home in his cuffs.","dough"]
	],
	"shop_sign":[
		["LAURA","There's a nail above the door and two signs in the cart. Your children have been very busy.","sign"],
		["JOSHUA","Mine's Rising Tide. Bread rises, the tide rises. Sophie wants to name it after the only one in the house who's barred from the kitchen.","sign"],
		["SOPHIE","Up a wee bit on the left. There! Look behind the sign. There's a wee bag of coins tied to the nail.","sign"],
		["GRANDAD  /  IN PENCIL","Fifteen coins for the till. I started the ferry with less. Mind you, I had to borrow the boat.","sign"]
	],
	"bread_stamp":[
		["JOSHUA","We had two loaves cooling, and I thought, how will anybody know they're ours once they're in the bag? So we cut up two of Mum's spuds.","stamp"],
		["SOPHIE","Joshua did the ferry. I did Cookie's paw. She wouldn't sit for a portrait. Which one goes on the bags?","stamp"],
		["LAURA","Hold it steady now. Grandad stamped every ticket at this very table. Mind the ink on your cuffs, love.","stamp"],
		["JOSHUA","Niall wants one for the shop window every morning! Two extra coins for the first loaf you sell him each day.","stamp"]
	],
	"mug_song":[
		["LAURA","Hear the bells still? We worked out the tune on three mugs. Come on, love, give it a go before the spuds get cold.","mugs"],
		["JOSHUA","Start on my one. It's only a wee chip.","mugs"],
		["SOPHIE","Mum's next. Hit the side with the flowers!","mugs"],
		["JOSHUA","Now the high one. Mind the handle.","mugs"],
		["SOPHIE","Back to Mum. Cookie, that's my spoon!","mugs"],
		["LAURA","One more on Joshua's and we're home.","mugs"],
		["LAURA","There. All of us round the table, and the roasties are still hot. Same time next year, love?","mugs"]
	],
	"small_skipper":[
		["JOSHUA","You said I'd get a turn when I could see over the wheel. Stand back a wee bit. I've brought a biscuit tin to stand on.","seal"],
		["JOSHUA","Keep your hand on the wheel with mine. There's a seal with a star on its head out by those rocks. Nobody at school believes me.","seal"]
	],
	"library_card":[
		["INSIDE THE COVER","Three stamps tied together with a bootlace. Underneath, a note in Grandad's writing. ‘No fines. A story in the back will do.’","library"],
		["THE BOOK BOX","Match the three ferry stops on the card, starting at the top. Each stamp goes on the next blank line.","library"],
		["A TENNER IN THE BINDING","Mabel left ten coins for the skipper. She's written the first page. The school wants another story every week from someone on the round.","library"]
	],
	"early_shift":[
		["LAURA","Do you mind our first flat? We had one good mug and one with a chip in it. You always turned the chipped bit away from me.","early"],
		["LAURA","These days you slip out before I wake and there's a cold cup sitting here by itself. I miss the ten minutes we had before the bus came.","early"],
		["LAURA","What if I take the first bake? We'll set the flour and yeast out at bedtime. You put the kettle on. Two cups, mind.","early"],
		["THE EARLY SHIFT","At the bed, press left or right to choose a batch for the morning. Sleep to use those ingredients. Collect the bread from the oven.","early"]
	],
	"good_for_it":[
		["NIALL","Twelve loaves and more. That's long enough to know you'll turn up. Have a look at the first page of my da's ledger.","ledger"],
		["NIALL","Your granda never had enough for flour on a Monday. Da took it off Friday's takings. The pair of them kept that up for twenty years.","ledger"],
		["NIALL","And who's the wee lad getting free sweets? Me. Da made your granda take a packet over on the boat so I'd think they came from America.","ledger"],
		["NIALL","Pay your crew first. From your next shift I'll take the supplies out of the delivery money. Same price. And don't tell my youngsters about the sweets.","ledger"]
	],
	"three_home":[
		["THE LANTERN ROOM","A little hand mirror hangs beside the big lens. On its back, in Grandad's writing, ‘Two from the kitchen. Three from the boat. Means I'm on my way.’","lookout"],
		["THE LANTERN ROOM","Find the paper lamp Sophie made for the kitchen window. Send three flashes back with the mirror.","lookout"],
		["THE KITCHEN WINDOW","Two flashes. Then a dozen more, all over the place. Someone very small is jumping up and down on a chair.","lookout"],
		["THREE FOR HOME","Out on the lough, follow the little paper light beside your ferry. It points to West Pier, wherever you sail.","lookout"]
	],
	"extension":[
		["THE RED BOX","A ten pence piece rattles into the tray. Someone's wrapped it in a scrap of paper. 'Your turn to ring me. M.'","phone"],
		["BEACON EXCHANGE","Dial the year on the ferry receipt. The exchange holds each correct digit for you.","phone"],
		["MALACHY","I was the wee lad on the bike. First night on shift. Chain came off and I sat on the kerb, crying my eyes out.","phone"],
		["MALACHY","Your granda put the bike on his boat. Told the foreman the tide was late. Imagine blaming the whole Atlantic to save me a telling off.","phone"],
		["MALACHY","He wouldn't take a penny off me. So here's the deal. Every loaf you bring, I'll send a bag of malt flour back with you. On top of your pay.","phone"]
	],
	"white_star":[
		["JOSHUA","There are three of them! Try the other rocks with the binoculars. Look for a white star between the eyes.","seal"],
		["JOSHUA","There! I knew it. Hold the boat still while I draw it. We'll take the picture back to West Pier.","seal"]
	],
	"seal_log":[
		["JOSHUA","Look what I found under the biscuit tin. Your grandad wrote your height on the wheelhouse door, same as Mum did for us.","seal"],
		["JOSHUA","I've marked mine beside it. I'm a wee bit taller. Well, the height of a biscuit tin. I'll put the drawing up at school.","seal"]
	],
	"birthday_card":[
		["FAMILY","A birthday at home.","cards"],
		["BIRTHDAY CARD","Pick a picture.","cards"],
		["FAMILY","A card to keep.","cards"]
	],
	"wind_globe":[
		["JOSHUA","Let me have a go after you. Tilt it to the right till she gets to Eastshore. Mind the houses!","snowglass"],
		["SOPHIE","It's snowing inside! Come back to the left. I'll leave the light on so you know which house is ours.","snowglass"],
		["LAURA","I was wondering how the two of them were getting on so well. You've got them taking turns on the ferry. Clever boy.","snowglass"]
	],
	"parcel_start":[
		["ERIN","Every Christmas your grandad took a parcel round to the folk who'd be working while we opened ours.","festival"],
		["ERIN","We've got a hat for Dr Dev, a blanket for Grace and biscuits for Seamus. Will you do his round? I'll wait by the fountain.","festival"]
	],
	"parcel_end":[
		["ERIN","There's writing inside the tin. 'For the one doing the delivering.' That's you!","festival"],
		["GRANDAD'S HANDWRITING","I was always last in for Christmas dinner. Your granny kept mine warm and sat down for a second helping so I'd have company.","festival"],
		["ERIN","Mam says there's a plate for you at ours. And if you're late, I'll have two dinners. It's tradition.","festival"]
	],
	"pub_reel":[
		["SEAMUS","Two loaves and a pound of butter. That'll keep the band going till half ten. Sixteen coins for yourself.","reel"],
		["NIAMH","Your grandad used to whistle this coming in through the fog. Never did hear the last bar. The ferry horn always drowned him out.","reel"],
		["HUGH","He'd no last bar. He'd run out of breath by the buoy. I was the one on the horn.","reel"],
		["NIAMH","Well then, Hugh, you're in the band. Same time every Friday. And we'll need another two loaves.","reel"]
	],
	"bell_theft":[
		["CONSTABLE KERR","The school bell's gone, {name}. Brass, two stone, last heard at three yesterday. Half the town slept in.","theft"],
		["CONSTABLE KERR","Your grandad knew every bit of rope on the lough. Would ye have a look at the blue bit by the school gate?","theft"]
	],
	"bell_found":[
		["WEST PIER  /  THE NET SHED","A corner of tarpaulin lifts. There's the bell, with the school crest on it. The blue rope fits the cut end at the gate.","theft"],
		["A MAN IN A FLAT CAP","I paid good money for that haddock. I mean... ah, away on.","theft"],
		["THE SKIPPER","That's Davy Cole from the scrap yard. Funny thing is, the tag's still in my pocket. I haven't shown it to a soul.","theft"]
	],
	"eleven_yards":[
		["THE CAIRN","The wind drops. A stone rolls off the top of the cairn. Then the hill clears its throat.","boot"],
		["A VOICE IN THE MIST","Mind your toes down there. I've a stone in my boot. One of the smaller mountains, I think.","boot"],
		["THE SKIPPER","What do you ask the stranger?","boot"],
		["A VOICE IN THE MIST","Eleven. Aye, I know what you're thinking. That's not so big. Eleven yards, mind.","boot"],
		["A VOICE IN THE MIST","Take that red rope back to Etta, would ye? Tell her Finn says thanks. And that her tent's still up. Last I looked.","boot"]
	],
	"roll_call":[
		["ERIN","That's the new rope. Give it three good pulls. We're doing an experiment. Miss says it's acoustics. Ronan says it's a man.","echo"],
		["CONOR","One. Hear it going over the roofs?","echo"],
		["LUCY","Two. The gulls are away.","echo"],
		["RONAN","Three. Now listen towards the Mournes.","echo"],
		["A VOICE FROM THE RIDGE","PRESENT, MISS! Sorry I'm late. I couldn't get the other boot on.","echo"],
		["ERIN","Put him down for a school dinner, would ye? Better tell Etta at the ridge tent. She's been up there for weeks looking for him.","echo"]
	],
	"bell_award":[
		["CONSTABLE KERR","Ye were right about the haddock, {name}. Davy admitted writing the tag. Says he was only borrowing the bell till the price of brass went up.","theft"],
		["EASTSHORE PRIMARY","The children take turns ringing the bell. By the sixth go, half the village is outside with their coats on.","theft"],
		["CONSTABLE KERR","For service to the islands, {name}. Your grandad would be proud. There's a wee something towards the repairs as well.","theft"]
	],
	"rowan_log": [
		["WEST PIER", "The plank under the flour sacks rocks on one nail. Beneath it, wrapped in oilcloth, is Grandad's first ferry log.", "log"],
		["GRANDAD'S LOG  /  SPRING", "Rowan Bank. Last evacuation. Twenty-three aboard. Twenty-two ashore.", "log"],
		["THE MARGIN", "One name has been scored out. R. K. A line in blue pencil runs from the missing island to Beacon pier.", "log"],
		["GRANDAD", "In summer, when the lough drops, you can see her schoolbag caught under the steps. I wish I'd gone back for it.", "log"]
	],
	"rowan_catch": [
		["BEACON PIER", "Your hook catches on a leather strap. The stitching gives, and a little brass luggage tag lands at your feet.", "strap"],
		["THE BRASS TAG", "R. K.   •   ROWAN BANK SCHOOL. On the back, a child has scratched a crooked picture of a postbox.", "strap"],
		["THE FERRY LOG", "Beside the initials is a drawing of a rowan leaf. Rosie might know who drew it.", "strap"]
	],
	"rowan_rosie": [
		["ROSIE", "Where in under heaven did you get that? My ma sewed that strap on with fishing line.", "rosie"],
		["ROSIE", "Rose Kelly. Aye, I'm your missing passenger. I got off at Beacon before the head count. I'd heard the school bell ringing out on the water.", "rosie"],
		["ROSIE", "Your grandad came after me. We saw a hand lift the bell clear of the flood. Then the mist came down and the whole island went with it.", "rosie"],
		["ROSIE", "Give us your chart. I'll mark the turns in green. Mind the tip of West Pier on your way back. I still know the way to school.", "rosie"]
	],
	"rowan_school": [
		["ROWAN BANK  /  THE SCHOOL", "Twenty-three coat hooks. Twenty-two are bare. A small red scarf hangs from the last one.", "hooks"],
		["THE SCHOOL REGISTER", "Rose Kelly, present. A thumbprint the size of a saucer has pressed a rowan leaf into the page.", "hooks"],
		["A CHILD'S HANDWRITING", "If the water comes again, meet at the spiral stone. Go down the lane and turn west.", "hooks"]
	],
	"rowan_stone": [
		["THE SPIRAL STONE", "Under the moss a boat is carved into the stone. Beside it, a giant kneels to shelter a flame.", "carving"],
		["THE OLD PROMISE", "While the water rises, I will hide your homes. When the bread comes back, ring once and I will light the way.", "carving"],
		["GRANDAD'S LOG", "I tried the bell every winter. Took me years to realise what I'd left behind. Nobody had baked here since the flood.", "carving"]
	],
	"rowan_promise": [
		["ROSIE", "Hold that loaf a minute, %s. I've been waiting a brave while to ring this bell.", "lantern"],
		["FINN McCOOL", "Rosie Kelly. You're late for school.", "lantern"],
		["ROSIE", "And whose fault was that? You hid the place that well even the post couldn't find it.", "lantern"],
		["FINN McCOOL", "I promised your people a safe place till they could come home. I kept the lamp lit. Your skipper here brought the bread.", "lantern"],
		["ROSIE", "Give us the lamp, Finn. We'll take it from here.", "lantern"],
		["THE FERRY LOG", "Rosie draws a line through the old head count. Twenty-three safe. Under tomorrow's date she writes the first order for the schoolhouse.", "lantern"]
	],
	"mailbag": [
		["WILLOW BANK", "Rosie tips out the old postbag. Something rustles in the lining. Four stamped letters slip out through a torn seam.", "envelope"],
		["ROSIE", "See that one for Maeve? Her wee lad wrote it on his first day at sea. He gave it to me the day they stopped collecting here.", "rosie"],
		["ROSIE", "I turned the place upside down looking for those. All that time I was carrying them about with me.", "rosie"],
		["ROSIE", "Would you take the bag to Niall? He's still got the date stamp in the shop.", "mail"]
	],
	"postmark": [
		["NIALL", "Well, if it isn't the Friday post. Here, give us your hand with this drawer.", "shop"],
		["THE SHOP", "Niall turns the brass wheels to today's date. He tests the stamp on the back of a receipt.", "shop"],
		["NIALL", "That'll do rightly. I'll take the three for this side. You get that blue one over to Maeve.", "shop"]
	],
	"blue_letter": [
		["MAEVE", "That's our Conor's writing. I'd know that back-to-front S anywhere.", "counter"],
		["CONOR", "Dear Ma,\nI got the job. I've a bunk by\na porthole. I can see our\nchimney when we go past.\n\nLeave a light on for me\non Friday.\n\nLove, Conor", "counter"],
		["MAEVE", "All those Fridays. And me thinking he was looking out for the lighthouse.", "counter"],
		["MAEVE", "Tell Rosie I'll pay for the bags. If you'll carry them, we can have the post back. Ring the shelter bell and give her the news.", "counter"]
	],
	"post_run": [
		["ROSIE", "I thought I'd never hear that bell go for the post again.", "ring"],
		["ROSIE", "Your grandad did the run for a cup of tea. You'll get eight coins. Don't tell him I said that.", "company"],
		["THE FERRY LOG", "Willow Bank is back on the postal route. Every Friday a new bag will be waiting in the red box for Niall.", "shelter"]
	],
	"tea": [
		["ROSIE", "A wee loaf, a pot of bramble jam and the good china. Will you ring that bell for me, %s?", "rosie"],
		["FINN McCOOL", "I heard the lid come off the jam from the far side of the lough.", "tea"],
		["ROSIE", "That's your grandad's cup he's got there. Mind the handle, Finn. It's been glued twice.", "tea"],
		["FINN McCOOL", "Was he ever after telling you what he called this place?", "tea"],
		["ROSIE", "Willow Bank. Same as everybody else.", "tea"],
		["FINN McCOOL", "Last stop, Loughside, he'd say. Then he'd turn off the engine and sit here till the stars came out.", "tea"],
		["ROSIE", "Aye. We've time for another cup, haven't we?", "tea"],
		["THE FERRY LOG", "Below the three names you pencil in a fourth. Finn McCool. One loaf, cut thick.", "tea"]
	],
	"storm": [
		["EASTSHORE  /  THE CAFÉ", "A drop of rain lands on your nose. Maeve reaches for the washing. Then the ferry bell rings all by itself.", "westward"],
		["MAEVE", "That's no way to tie a boat, %s. Where's the other end of your rope?", "rope"],
		["THE LOUGH", "The rope goes tight. A hand the size of a hay shed comes up out of the water.", "hand"],
		["FINN McCOOL", "Easy there, wee boat. I've got ye.", "catch"],
		["THE LOUGH", "There's a crack like a tree splitting. Half the chimney lands in the cabbage patch.", "crash"],
		["FINN McCOOL", "Ah. Was that yours?", "giant"],
		["MAEVE", "The boat? No. The chimney? Aye.", "crash"],
		["FINN McCOOL", "I'll set it right. Only, I can't see the old landing in this weather. Where's the light gone?", "giant"],
		["MAEVE", "Well, that's the oven out. Find Bríd up at the garage. She's a head on her when the rest of us are flapping.", "ruin"],
	],
	"garage": [
		["BRÍD", "I've just had a man in here asking for a ladder. He was looking in through the skylight.", "workshop"],
		["BRÍD", "The old flue's cracked. There's a spare at the boat shed on Willow Bank. Your grandad made two of everything.", "tools"],
		["BRÍD", "While I get the tools together, bake a loaf in your cottage for Una. She knows the way over.", "workshop"],
		["BRÍD", "Here, a bag of flour and a bit of yeast. Mind you keep the heel on it. She'll take the head off me if you don't.", "gift"],
	],
	"una": [
		["UNA", "Would you look at that crust. Just the way he did it.", "bread"],
		["UNA", "Every Friday he'd leave two here. I paid for one. The other was wrapped in a page of the paper with the crossword left blank.", "doorstep"],
		["UNA", "That one went to Rosie, our postwoman. She'd row over from Willow Bank to collect it. Said she liked the exercise.", "letter"],
		["UNA", "After her hands got bad he took the ferry to her instead. Never put it on the timetable. She'd have paid him if he had.", "doorstep"],
		["UNA", "There's a brass plate inside the lighthouse door. Hold it up to the lamp. You'll see where to go.", "bread"],
	],
	"signal": [
		["BEACON ISLAND", "Soot wipes away beneath your thumb. A second set of bearings is scratched into the brass.", "plate"],
		["GRANDAD'S LOG", "South, past the two white stones. One bell for the post. Two if you're staying for tea.", "beam"],
		["THE LOUGH", "A light answers from beneath the willows. A fourth stop appears on your chart.", "distant"],
	],
	"willow": [
		["WILLOW BANK", "An empty post bag hangs from the shelter. Someone has put fresh flowers in both pots.", "shelter"],
		["ROSIE", "You're the spit of him, standing there wondering which way the wind's going to go.", "rosie"],
		["ROSIE", "The spare flue? Aye, I know where it is. I've a delivery for you first. That red box at the end of the path.", "mail"],
		["ROSIE", "Go on. It's addressed to you.", "rosie"],
	],
	"post": [
		["A LETTER IN PENCIL", "Dear %s, if you've found this, Rosie's probably put you to work already.", "envelope"],
		["GRANDAD", "I always said I went fishing on Fridays. Truth is, I got lonely after your granny died.", "memory"],
		["GRANDAD", "Rosie knew. She'd make a terrible hash of the crossword so I'd have to come in and help.", "memory"],
		["GRANDAD", "Sell the boat if you want to. Just call in and see her now and then. She'll be stuck on seven across.", "memory"],
		["ROSIE", "Seven letters. Somewhere a boat comes to rest. Starts with H.", "rosie"],
		["ROSIE", "I knew the answer. I just didn't want him going home yet.", "rosie"],
	],
	"bell": [
		["WILLOW BANK", "You pull the bell rope. Once for the post. Then, after a moment, once more.", "ring"],
		["FINN McCOOL", "Two! I know that one. I'll have mine with a drop of milk.", "company"],
		["ROSIE", "You can have the whole churn if you shift that flue for us.", "company"],
		["THE BOATSHED", "The flue fits the ferry deck with an inch to spare. Finn takes the chimney pots under one arm.", "flue"],
		["ROSIE", "Tell Maeve I'll be over on Friday. If there's still a boat, that is.", "rosie"],
	],
	"return": [
		["MAEVE", "There's a giant on my roof and Bríd's up there giving him orders through a funnel.", "counter"],
		["BRÍD", "Half an inch to your left, Finn. Your other left. There. Hold her there.", "repair"],
		["FINN McCOOL", "Would you ever keep me a wee bap for the road?", "repair"],
		["MAEVE", "I've put the whole tray aside for you. Mind the gutter on your way down.", "relit"],
		["EASTSHORE", "A thread of smoke curls past the new chimney pot. Someone has pinned a timetable to the door.", "relit"],
		["MAEVE", "Willow Bank. Fridays. Two for tea. Shall I put your name down as skipper, %s?", "counter"],
		["THE FOURTH STOP", "You take the FOR SALE card out of the wheelhouse window. On the back, you write the first three names on your bread round.", "timetable"],
	]
}

var step := Step.QUIET
var scene := ""
var beat := 0
var elapsed := 0.0

func serialise() -> Dictionary:
	return {"step": step, "scene": scene, "beat": beat, "elapsed": elapsed}


func restore(data: Dictionary) -> void:
	step = clampi(data.get("step", 0), Step.QUIET, Step.REOPENED)
	scene = data.get("scene", "")
	if not SCENES.has(scene):
		scene = ""
	beat = clampi(data.get("beat", 0), 0, SCENES[scene].size() - 1) if playing() else 0
	elapsed = maxf(data.get("elapsed", 0.0), 0.0)


func playing() -> bool:
	return not scene.is_empty()


func start(key: String) -> void:
	assert(SCENES.has(key))
	scene = key
	beat = 0
	elapsed = 0.0


func current() -> Array:
	return SCENES[scene][beat]


func advance(skip: bool) -> String:
	elapsed = 0.0
	beat += 1
	if not skip and beat < SCENES[scene].size():
		return ""
	var finished := scene
	scene = ""
	beat = 0
	return finished


func unlocked() -> bool:
	return step >= Step.LETTER


func damaged() -> bool:
	return step >= Step.BROKEN and step < Step.REOPENED


func objective(g) -> String:
	match step:
		Step.QUIET:
			return "Call in at Maeve's café"
		Step.BROKEN:
			return "Find Bríd at the garage"
		Step.OVEN:
			if g.loaves>0:
				return "Deliver a loaf to Una"
			if g.cupboard.stock.get("loaves",0)>0:
				return "Get Una's loaf from storage"
			if g.kitchen.batch>0:
				return "Collect Una's loaf" if g.minutes>=g.kitchen.bread_at else g.kitchen.oven_hint(g)
			if g.cupboard.batch(g)>0:
				return "Bake Una's loaf at home"
			var flour: bool = g.flour_bags+g.cupboard.stock.get("flour_bags",0)>0
			var yeast: bool = g.yeast+g.cupboard.stock.get("yeast",0)>0
			return "Buy yeast at Niall's" if flour else "Find flour for Una" if yeast else "Find flour and yeast"
		Step.SIGNAL:
			return "Read the lighthouse plate" if g.beacon_lit else "Light the beacon"
		Step.LETTER:
			return "Visit Rosie at Willow Bank"
		Step.ROUND:
			return "Read the letter in the red box"
		Step.HOMEWARD:
			return "Ring the shelter bell twice"
		Step.FLUE:
			return "Take the flue to Maeve"
	return "The Friday bread round"


func guidance(g) -> String:
	if step==Step.SIGNAL:
		return "Sail to Beacon Island and follow the path north to the lighthouse. Look for Grandad's bearings on the brass plate inside the door."
	if step==Step.OVEN:
		if g.loaves>0:
			return "Una walks between the café and her house on Eastshore. You can leave bread at her door for 10 coins."
		if g.cupboard.stock.get("loaves",0)>0:
			return "Take a loaf from the cottage cupboard or storage bin. You can use bread you baked earlier."
		if g.kitchen.batch>0:
			return "The oven bell rings when the bread is ready. Leave room in your bag, then use the oven again."
		return "The cottage oven uses one flour and one yeast, including stored supplies. Niall sells both. You can also mill wheat for flour."
	return "Chimney repairs and Grandad's missing ferry route."


func draw_landing(world: Node2D, restored: bool) -> void:
	world.draw_texture_rect_region(LANDING_ART, Rect2(878, 906, 155, 134), Rect2(20, 18, 519, 475))
	world.draw_texture_rect_region(LANDING_ART, Rect2(705, 891, 113, 95), Rect2(562, 65, 513, 424))
	world.draw_texture_rect_region(LANDING_ART, Rect2(943, 1064, 28, 55), Rect2(1186, 20, 242, 483))
	world.draw_texture_rect_region(LANDING_ART, Rect2(854, 819, 32, 33), Rect2(547, 546, 426, 444))
	if restored:
		world.draw_texture_rect_region(LANDING_ART, Rect2(761, 962, 32, 26), Rect2(1037, 583, 463, 408))
