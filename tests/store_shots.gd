extends Node
## Real gameplay pictures for the website and stores. Needs a window:
## BT_GALLERY=out_folder godot --path . res://tests/store_shots.tscn
const POPUPS := [4]
var main: BTShell

func _ready() -> void:
	var out := OS.get_environment("BT_GALLERY")
	seed(8)
	for s in [["desktop", Vector2i(1600, 1000)], ["phone", Vector2i(720, 1480)]]:
		DisplayServer.window_set_size(s[1])
		for i in 6:
			if main:
				main.queue_free()
				await get_tree().process_frame
			main = load("res://scenes/main.tscn").instantiate()
			add_child(main)
			await get_tree().process_frame
			await scene(i)
			if "achievements" in main.game:
				main._tick(0.001)
			if not (i in POPUPS):
				main._queue.clear()
				main.close_popup()
			for c in main.hud.get_children():
				if c.get_meta("toast", false):
					c.free()
			await get_tree().create_timer(0.5).timeout
			RenderingServer.force_draw(false)
			get_viewport().get_texture().get_image().save_png("%s/screen-%s%s.png" % [out, s[0], "" if i == 0 else "-%d" % (i + 1)])
	get_tree().quit()

func scene(i: int) -> void:
	var g: DungeonGame = main.game
	main.auto = false
	g.bosses = [0, 1, 2, 4, 1, 0][i]
	g.gear.levels = {"sword": i * 7 + 2, "shield": i * 7 + 2, "boots": i, "oil": i, "luck": i} if i < 5 else {}
	g.charms.levels = {"flask": 2, "keen": i} if i < 5 else {}
	if i < 5:
		for who in ["slime", "bat", "moth", "mushroom", "wisp"]:
			g.met[who] = 12
		g.stats.values.merge({"rooms": 60, "strikes": 90, "foes": 44, "depth": [7, 18, 24, 40, 12][i], "buys": 20, "chests": 9}, true)
		g.wallet.add("coins", [85.0, 1400.0, 21000.0, 3.1e5, 2600.0][i])
		g.wallet.add("gems", i * 4 + 1)
		g.begin(mini(g.bosses, 3))
		g.room = [6, 13, 24, 39, 11][i]
		g.bag = [140.0, 2200.0, 33000.0, 5.2e5, 900.0][i]
		g.light = [1, 2, 1, 0, 2][i]
		if i in [0, 2, 3]:
			if i == 2:
				g.room = 29
			g.kind = "boss" if i > 1 else "foe"
			g.doors = [{"kind": g.kind, "seen": true}, {"kind": g.kind, "seen": true}, {"kind": g.kind, "seen": true}]
			g._arrive()
			g.time = [1.0, 2.3, 2.3, 3.1][i]
			g.foe.wait = 9.0
			g._hero_wait = 0.25
			g.foe.hp *= 0.7
		else:
			g._deal_doors()
			g.doors = [{"kind": "chest", "seen": true}, {"kind": "elite", "seen": true}, {"kind": "spring", "seen": true}]
			g._set_mode(DungeonGame.DOORS)
	main._mode = -1
	main.open_tab(["gear", "run", "charms", "book", "run", "run"][i])
	await get_tree().create_timer(0.1).timeout
	if i == 4:
		main._on_boss("moth", 1)
