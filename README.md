# Last Stop, Loughside

A small Northern Irish island life game built with Godot 4.8 and GDScript. Developed by Modern Software.

![Last Stop, Loughside](art/morning.png)

## First crossing

Import `project.godot` in the standard Godot 4.8 editor and press **F5**. No add-ons, downloaded music or .NET SDK are needed. Choose one of four local saves. In an empty slot, pick a name and appearance. The default name is Glenn.

Your grandad's ferry is up for sale. Maeve has left a note under the key asking you to bring flour across the lough. Pick up the sack at West Pier, board at the end of the pier, sail east and brake near the gold ring. Dock at low speed. Walk into the café, approach Maeve's counter, then leave by the red mat. The weather will turn.

If a previous save already has the café open, interact at the café entrance or leave through its red mat to start **The Fourth Stop**. The ferry log shows the current objective. Cutscenes use written dialogue. Skipping a scene still applies its outcome.

## Controls

| Action | Keyboard | Controller |
| --- | --- | --- |
| Walk, cycle, drive or steer | WASD | Left stick |
| Interact, advance dialogue, confirm | E or Space | A |
| Equip or stow watering can | Up | D-pad up |
| Equip or stow axe | Down | D-pad down |
| Equip or stow fishing rod | Left | D-pad left |
| Equip or stow wheelbarrow | Right | D-pad right |
| Backpack | B or I | B |
| Ferry chart outdoors | M | Back |
| Ferry log | J | X |
| Ride or stow the basket bike | R | RB |
| Brake the ferry | Hold Shift | Hold LB |
| Skip the opening or a chapter scene | X | Y |
| Pause and save | Esc | Start |
| Choose in menus and on the chart | Arrow keys or WASD | D-pad or left stick |

Press a direction to equip a tool, then interact to use it. Press the same direction again to put the tool away. The four quick tools stay available when all 20 backpack slots are full. The wheelbarrow separately carries 20 loads of berries. The flour consignment and repair parts travel as story cargo.

## The Friday Post

After sharing tea with Rosie and Finn McCool, visit the red postbox on Willow Bank. Trace the missing letters through Niall's shop and Maeve's café, then return to the shelter bell. This restores the weekly mail service. On subsequent Fridays, collect the post from the red box and take it to Niall for eight coins. You can finish a collection on a later day.

Mint dots on the ferry chart show villagers outdoors. Una, Bríd and Rosie accept bread along their walking routes and at their usual drop-offs. Finn at Eastshore Motors is a different character from Finn McCool.

## The Lost Island

After restoring the Friday Post, lift the loose board halfway along West Pier. Follow Grandad's log with **J**. Fish off Beacon Island in summer and visit Rosie in autumn. Once Rowan Bank appears on the chart, sail north between Home Island and Beacon Island, then west to its pier. On the way home, steer east around the tip of West Pier before docking. Finish the winter story to unlock a daily schoolhouse order worth 14 coins.

Clues stay available after their season starts. When waiting for a clue, press **T** or controller **Y** at the cottage bed to skip to its season. Confirm with **E** or **A**, or cancel with **Esc** or controller **B**. This skips intervening delivery days. Interact normally for one night's sleep.

## Island life

- **Wood and warmth** — Use the axe five times near a tree to add one log to your backpack. Each tree remembers your swings across saves. Split logs at the woodlot. Felled trees regrow after three days when the player and van are clear. Feed the stove inside your cottage. Each log lasts 90 seconds of play. A cold autumn night or winter weather drains health while the burner is out. Warm up at the lit stove or inside the café. Low health slows walking. At 22:00 you get tired and walk 15% slower until you sleep. Walk to the bed on the left inside your cottage and press E, Space or A to wake rested at the next 07:00. Sleeping after midnight but before 07:00 wakes you that same morning.
- **Bread** — Buy flour and yeast for four coins at Niall's shop, then bake a loaf at the cottage. Alternatively buy wheat seed, sow it south of the cottage, water it twice when prompted, harvest and grind the wheat at the mill. Niall pays seven coins for bread.
- **Fishing and berries** — Cast from a pier, wait for the bobber to splash and interact within two seconds. Stow the rod before boarding. Niall pays five coins per trout and two per load of blackberries. Pick ripe bushes with the wheelbarrow. Berries return in 6–24 game hours.
- **Deliveries** — After reopening the bakery, use the log to check daily orders. Deliver one loaf per customer before midnight. Finish a full round to earn a tea invitation. The basket bike costs 24 coins. It travels with you when stowed. Eastshore Motors sells a van for 45 coins. Park before approaching Bríd at the garage for a three-coin repair.
- **Navigation** — The chart shows your position in white, berths in gold and your selected destination in coral. After the first delivery, choose a destination and confirm to pin it. Follow the arrow to the pier, sail to the indicated berth and continue on foot. Choose **Follow story** to cancel a pin.
- **Calendar** — Two game minutes pass per second. Each season lasts 28 days and a year lasts 112 days. Dialogue, menus, the backpack, chart, log and cutscenes suspend the calendar.

## Saves and audio

Use **Save game** or **Save & return to slots** on the pause menu. Progress after creating a slot is saved manually. Each slot stores the current story beat, tools, stock, vehicles, orders, health, regrowth and location. Existing inventories above the new limits are preserved. Spend or sell excess items to make room.

The pause menu has separate music and effects controls shared between slots. The original daytime theme *Two for Tea* fades into *The Last Light* at dusk. Waves change with shoreline distance and ferry speed. The soundtrack and effects are included as WAVs. To regenerate them from the original score and synthesis code, run `node tools/soundscape.cjs` from the project folder. This is optional.

## Regression playtest

Run the following from the project folder using the Godot editor binary. On Windows the console executable prints the test results.

```sh
godot --headless --import
godot --headless --script res://tests/playthrough.gd
```

The playtest writes its own temporary slots under `user://playtest` or the directory set by `LOUGHSIDE_TEST_SAVE_PATH`. It checks actual input, capacity, tree collision, fishing, planting, old saves, chapter transitions, all four ferry stops, the bread round, the bike, sleep, weather and shore audio. Look for `PASS complete` and a zero exit code.

The startup mark comes from [Modern Software](https://www.modern-software.co.uk/brand/mark.svg). The game uses local art and works offline.
