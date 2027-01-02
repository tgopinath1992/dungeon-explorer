extends Node
## Opens the real game without a screen and uses every tab and pop-up.
func _ready() -> void:
	var main: BTShell = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	main.game.wallet.add("coins", 5e5)
	main.game.wallet.add("gems", 50)
	for i in 4000:
		if i % 4 == 0:
			play(main)
		main._process(0.1)
		main.view._process(0.1)
		main.air._process(0.1)
		if i % 7 == 0:
			main.close_popup()
	main._queue.clear()
	main.close_popup()
	print("     ", main.game.stats.values, " goals ", main.goals.number)
	var ok: bool = main.game.bosses > 1 and main.game.stats.value("buys") > 5 and main.goals.number > 1
	main.air._gift = {}
	# The view turns when it is dragged.
	var yaw: float = main.view.yaw
	main.view.press(Vector2(20, 300))
	main.view.move(Vector2(60, 300))
	main.view.move(Vector2(150, 305))
	main.view.release(Vector2(150, 305))
	ok = ok and absf(main.view.yaw - yaw) > 0.1 and main.view.has_turned
	main.air.bring_gift()
	ok = ok and main.air.touch(main.air.gift_place())
	main.set_speed(4)
	main.set_speed(1)
	# By hand: start at the gate, pick a door, strike, change the light, and go home.
	main.game.mode = DungeonGame.CAMP
	main.view.touch(Vector2(300, 300))
	ok = ok and main.game.mode == DungeonGame.WALK
	main.game._deal_doors()
	main.game._set_mode(DungeonGame.DOORS)
	main.view.touch(main.view.gate_at(2))
	ok = ok and main.game.chosen == 2
	var light: int = main.game.light
	main.view.touch(main.view.light_at())
	ok = ok and main.game.light != light
	for who in ["moth", "shadow", "golem", "king"]:
		main.game.foe = {"who": who, "hp": 1e9, "max": 1e9, "hit": 0.0, "boss": true, "elite": false, "wait": 9.0}
		main.game._set_mode(DungeonGame.FIGHT)
		main.game.time = 3.6
		main.game._strike_wait = 0.0
		main._key(KEY_SPACE)
		main._update()
		main.view._process(0.1)
		await get_tree().process_frame
	main._key(KEY_L)
	ok = ok and main.game.foe.hp < 1e9 and main.game.go_home()
	main._queue.clear()
	main.close_popup()
	for t in main.tabs:
		main.open_tab(t)
		main._update()
		await get_tree().process_frame
		ok = ok and main.list.get_child_count() > 0
	main._came_back(4000.0)
	main.ask_reset()
	await get_tree().process_frame
	main.close_popup()
	BT.settings.set_value("high_contrast", true)
	BT.settings.set_value("large_text", true)
	BT.settings.set_value("reduced_motion", true)
	await get_tree().process_frame
	await get_tree().process_frame
	main.view._process(0.1)
	main.open_tab("more")
	ok = ok and main.list.get_child_count() > 4
	print("SMOKE ", "ok" if ok else "FAILED")
	get_tree().quit(0 if ok else 1)

## A steady player: one small step at a time, only things a player can do.
func play(main: BTShell) -> void:
	main.game.help(0.4)
	buy(main, main.game.gear, 1.0)
	buy(main, main.game.charms, 1.0)
	if main.goals.is_done():
		main.take_goal()

## Buys the cheapest upgrade, as a player would, when it costs at most this share of the purse.
func buy(main: BTShell, levels: BTLevels, share: float) -> void:
	var best := ""
	for id in levels.defs:
		if not levels.is_maxed(id) and (best == "" or levels.next_cost(id) < levels.next_cost(best)):
			best = id
	if best != "" and levels.next_cost(best) <= main.game.wallet.get_amount("coins") * share and levels.buy(best, main.game.wallet):
		main.game.stats.add("buys")
