extends BTShell
## Screen and controls of Dungeon Explorer.

const GEAR_ART := {"sword": "sword", "shield": "shield", "boots": "boots", "oil": "oil", "luck": "key", "flask": "potion", "keen": "gem", "rope": "chest"}
var game: DungeonGame
var view: DungeonStage
var _money: PanelContainer
var _coins: Label
var _gems: Label
var _where: PanelContainer
var _name: Label
var _room: Label
var _hint: Label
var _mode := -1

func _ready() -> void:
	tabs = ["run", "gear", "charms", "book", "more"]
	tab_icons = {"run": "things/lantern.webp", "gear": "things/sword.webp", "charms": "things/gem.webp", "book": "creatures/slime.webp", "more": "things/tent.webp"}
	save_name = "dungeon_explorer"
	save_version = DungeonGame.SAVE_VERSION
	stage_share = 0.57
	lively = true
	gift_icon = "things/chest.webp"
	goal_defs = [{"stat": "foes", "step": 4, "growth": 1.4}, {"stat": "buys", "step": 4, "growth": 1.2}, {"stat": "rooms", "step": 8, "growth": 1.35}, {"stat": "chests", "step": 2, "growth": 1.3}, {"stat": "bosses", "step": 1, "top": 4}]
	colors.merge({"paper": Color("2a2944"), "card": Color("3a3960"), "ink": Color("fbf1da"), "soft": Color("c9c3dc"), "line": Color("55527f"), "accent": Color("b4641a"), "good": Color("27794f"), "night": Color("10131f")}, true)
	for s in ["hit", "hurt", "loot", "step", "buy", "good", "no"]:
		BT.audio.register(s, "res://audio/%s.wav" % s)
	BT.audio.register("air", "res://audio/air.wav")
	start()
	BT.audio.music("air")

func _new_game() -> void:
	game = DungeonGame.new()
	_mode = -1
	game.achievement.connect(func(id: String) -> void:
		BT.audio.play("good")
		toast(BT.t("ach." + id)))
	game.hero_hit.connect(func(v: float, strong: bool) -> void:
		view.on_hero_hit(v, strong)
		BT.audio.play("hit", randf_range(0.9, 1.15) * (0.8 if strong else 1.0), 0.8 if strong else 0.45))
	game.foe_hit.connect(func(v: float) -> void:
		view.on_foe_hit(v)
		BT.audio.play("hurt", randf_range(0.9, 1.1), 0.5)
		BT.haptics.pulse(12))
	game.beaten.connect(func(f: Dictionary) -> void: view.on_beaten(f))
	game.got.connect(_on_got)
	game.boss_beaten.connect(_on_boss)
	game.trip_over.connect(_on_end)

func _on_got(kind: String, v: float) -> void:
	var p := Vector2(view.size.x * 0.7, view.ground() - view.unit() * 0.5)
	match kind:
		"coins":
			view.say(p, "+" + BTNumber.short(v), Color("ffe08a"), 34)
			fly_coins(p, 7)
			BT.audio.play("loot", randf_range(0.95, 1.1), 0.6)
		"gems":
			view.say(p - Vector2(0, 50), "+%d ◆" % int(v), Color("9adfff"), 36)
			view.burst(p, Color("7fd2ff"), 20)
		"heal":
			view.say(view.hero_at() - Vector2(0, view.unit()), BT.t("say.heal"), Color("a8ffb4"), 34)
			view.burst(view.hero_at() - Vector2(0, view.unit() * 0.5), Color("8cf09c"), 20)
			BT.audio.play("good", 1.3, 0.5)
		"oil":
			view.say(view.hero_at() - Vector2(0, view.unit()), BT.t("say.oil"), Color("ffe08a"), 34)
			view.burst(view.hero_at() - Vector2(0, view.unit() * 0.5), Color("ffcf5a"), 20)
			BT.audio.play("good", 1.1, 0.5)

func _on_boss(who: String, n: int) -> void:
	BT.audio.play("good", 0.8)
	BT.haptics.pulse(60)
	store()
	if n < 4:
		later(popup.bind(load("res://assets/creatures/%s.webp" % who), BT.t("foe." + who), BT.t("region.open"), BT.t("region.open.info", {"n": BT.t("region." + game.cfg.regions[n].id)})))
	else:
		later(popup.bind(load("res://assets/creatures/king.webp"), "", BT.t("win.title"), BT.t("win.info")))

func _on_end(fell: bool, room: int, v: float) -> void:
	BT.audio.play("no" if fell else "good", 0.8, 0.6)
	toast(BT.t("end.fell" if fell else "end.home") + ". " + BT.t("end.info", {"r": room, "n": BTNumber.short(v)}))
	store()

func _load_game(d: Dictionary) -> void:
	game.from_dict(d)

func _save_game() -> Dictionary:
	return game.to_dict()

func _make_stage() -> Control:
	view = DungeonStage.new()
	view.game = game
	view.font = heading
	view.start_pressed.connect(func() -> void: game.begin())
	view.struck.connect(func() -> void: game.strike())
	view.potion_pressed.connect(func() -> void: game.drink())
	view.light_pressed.connect(_next_light)
	view.door_pressed.connect(func(i: int) -> void:
		if game.choose(i):
			BT.audio.play("step"))
	return view

func _next_light() -> void:
	# A hand on the lantern means that the player decides.
	_hand_light = 12.0
	game.light = (game.light + 1) % 3
	BT.audio.play("step", 1.3, 0.5)

var _hand_light := 0.0

func _worth() -> float:
	return game.worth()

func _auto() -> void:
	var light := game.light
	_hand_light -= 0.35
	var did := game.help(0.35)
	if _hand_light > 0.0:
		game.light = light
	if did == "door" or did == "begin":
		BT.audio.play("step", 1.0, 0.5)
	if auto_buy(game.gear, 1.0) or auto_buy(game.charms, 1.0):
		game.stats.add("buys")

func _make_hud() -> void:
	_money = dark_panel()
	hud.add_child(_money)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -10)
	_money.add_child(v)
	_coins = title("0", 38, Color("ffe08a"))
	v.add_child(_coins)
	_gems = BTUI.label("", 22, Color("a6e2ff"))
	v.add_child(_gems)
	_where = dark_panel()
	hud.add_child(_where)
	var w := VBoxContainer.new()
	w.add_theme_constant_override("separation", -6)
	_where.add_child(w)
	_name = title("", 27, Color.WHITE)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	w.add_child(_name)
	_room = BTUI.label("", 20, Color("d8d3ea"))
	_room.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	w.add_child(_room)
	_hint = title("", 25, Color("fff2b8"))
	_hint.add_theme_color_override("font_outline_color", col("night"))
	_hint.add_theme_constant_override("outline_size", 12)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud.add_child(_hint)

func _layout_hud(inset: float) -> void:
	_money.position = Vector2(14, 14 + inset)
	_where.position = Vector2(hud.size.x - _where.size.x - 14, 14 + inset)
	_hint.position = Vector2(20, 118 + inset)
	_hint.size = Vector2(hud.size.x - 40, 40)

func _tick(delta: float) -> void:
	game.tick(delta)

func _hint_now() -> String:
	if game.mode == DungeonGame.CAMP:
		return BT.t("hint.start")
	if game.mode == DungeonGame.DOORS and game.stats.value("rooms") < 4:
		return BT.t("hint.door")
	if game.mode == DungeonGame.FIGHT:
		if game.foe.boss:
			return BT.t("say.glow") if game.foe.who == "golem" and game.phase() else (BT.t("say.breath") if game.foe.who == "king" and game.phase() else BT.t("tip." + game.foe.who))
		if game.stats.value("strikes") < 5:
			return BT.t("hint.strike")
		if game.stats.value("rooms") < 12:
			return BT.t("hint.light")
	return BT.t("say.out") if game.oil <= 0.0 else ""

func _update() -> void:
	_coins.text = BTNumber.short(floorf(game.wallet.get_amount("coins")))
	_gems.text = "◆ %d" % int(game.wallet.get_amount("gems")) + ("   " + BT.t("hud.loot", {"n": BTNumber.short(floorf(game.bag))}) if game.bag > 0.0 else "")
	_money.reset_size()
	var camp := game.mode == DungeonGame.CAMP
	_name.text = BT.t("hud.camp") if camp else BT.t("region." + game.region().id)
	_room.text = BT.t("hud.best", {"n": int(game.stats.value("depth"))}) if camp else BT.t("hud.room", {"n": maxi(game.room, 1)})
	_where.reset_size()
	_where.position.x = hud.size.x - _where.size.x - 14
	_hint.text = _hint_now()
	air.kind = {"camp": "sparks", "hall": "motes", "crystal": "snow", "fire": "sparks"}[view.scene()]
	air.color = {"camp": Color("ffb35a"), "hall": Color("bfffae"), "crystal": Color("9ad8ff"), "fire": Color("ff8a3a")}[view.scene()]
	air.rays = 0.0
	if _mode != int(camp):
		_mode = int(camp)
		if tab == "run" and not is_busy():
			open_tab(tab)
	for p in [["gear", game.gear], ["charms", game.charms]]:
		var l: BTLevels = p[1]
		badge(p[0], l.defs.keys().any(func(id: String) -> bool: return not l.is_maxed(id) and game.wallet.get_amount(l.currency(id)) >= l.next_cost(id)))

func _fill_tab(id: String) -> void:
	match id:
		"run": _tab_run()
		"gear": _tab_levels(game.gear, "gear")
		"charms":
			list.add_child(BTUI.label(BT.t("charm.info"), 22, col("soft"), true))
			_tab_levels(game.charms, "charm")
		"book": _tab_book()
		"more": _tab_more()

func _tab_run() -> void:
	if game.mode == DungeonGame.CAMP:
		list.add_child(title(BT.t("run.camp"), 25, col("ink")))
		for i in range(mini(game.bosses, 3), -1, -1):
			var r: Dictionary = game.cfg.regions[i]
			var h := card()
			h.add_child(BTUI.icon(load("res://assets/creatures/%s.webp" % r.boss), 88))
			words(h, BT.t("run.from", {"n": BT.t("region." + r.id), "r": i * 10 + 1}), BT.t("foe." + r.boss) + ("  ·  " + BT.t("ui.done") if i < game.bosses else ""))
			side_button(h, BT.t("run.start"), col("good"), func() -> void: game.begin(i))
		return
	var h := card()
	h.add_child(BTUI.icon(load("res://assets/things/coins.webp"), 80))
	var w := words(h, "", BT.t("run.home.info") + "\n" + BT.t("run.lose.info", {"n": roundi(game.kept() * 100)}))
	live.append(func() -> void: w[0].text = BT.t("run.loot", {"n": BTNumber.short(floorf(game.bag))}))
	side_button(h, BT.t("run.home"), col("good"), func() -> void: game.go_home())
	for i in 3:
		var c := card()
		c.add_child(BTUI.icon(load("res://assets/things/lantern.webp"), 60 + 12 * i))
		words(c, BT.t("light.%d" % i), BT.t("light.%d.info" % i))
		var b := side_button(c, "", col("accent"), func() -> void:
			_hand_light = 12.0
			game.light = i)
		live.append(func() -> void:
			b.text = BT.t("light.on") if game.light == i else BT.t("light.%d" % i)
			b.disabled = game.light == i)

func _tab_levels(l: BTLevels, kind: String) -> void:
	for id: String in l.defs:
		var h := card()
		h.add_child(BTUI.icon(load("res://assets/things/%s.webp" % GEAR_ART[id]), 84))
		var w := words(h, "")
		var gem := kind == "charm"
		var b := side_button(h, "", col("accent"), func() -> void: pass, load("res://assets/things/gem.webp") if gem else load("res://addons/bt_engine/art/coin.webp"))
		b.pressed.connect(func() -> void:
			if l.buy(id, game.wallet):
				game.stats.add("buys")
				BT.audio.play("buy")
				bounce(b))
		live.append(func() -> void:
			var n := l.level(id)
			var full := l.is_maxed(id)
			w[0].text = "%s · %s" % [BT.t(kind + "." + id), BT.t("ui.level", {"n": n})]
			w[1].text = BT.t("%s.%s.info" % [kind, id], {"n": {"sword": BTNumber.short(game.hit()), "shield": BTNumber.short(game.max_hp()), "boots": n * 8, "oil": roundi(game.max_oil()), "luck": n * 20, "flask": game.max_potions(), "keen": roundi(game.keen() * 100), "rope": roundi(game.kept() * 100)}[id]})
			b.text = BT.t("ui.max") if full else BTNumber.short(l.next_cost(id))
			b.disabled = full or game.wallet.get_amount(l.currency(id)) < l.next_cost(id))

func _tab_book() -> void:
	var seen := []
	for r in game.cfg.regions:
		for who in r.foes + [r.boss]:
			if seen.has(who):
				continue
			seen.append(who)
			var n: int = game.met.get(who, 0)
			var h := card()
			var i := BTUI.icon(load("res://assets/creatures/%s.webp" % who), 92)
			h.add_child(i)
			if not game.met.has(who):
				i.modulate = Color(0, 0, 0, 0.55)
				words(h, "?", BT.t("book.unknown"))
			else:
				words(h, BT.t("foe." + who), (BT.t("tip." + who) + "\n" if who == r.boss else "") + BT.t("book.count", {"n": n}))

func _tab_more() -> void:
	list.add_child(title("%s  %d/%d" % [BT.t("more.achievements"), game.achievements.count(), game.cfg.achievements.size()], 26, col("ink")))
	var flow := HFlowContainer.new()
	flow.mouse_filter = MOUSE_FILTER_PASS
	list.add_child(flow)
	for a in game.cfg.achievements:
		var got := game.achievements.done.has(a.id)
		var p := PanelContainer.new()
		p.mouse_filter = MOUSE_FILTER_PASS
		p.add_theme_stylebox_override("panel", BTUI.box(col("good") if got else Color(col("line"), 0.6), 22, 12))
		p.add_child(BTUI.label(BT.t("ach." + a.id), 20, Color.WHITE if got else col("soft")))
		flow.add_child(p)
	fill_settings()

func _came_back(seconds: float) -> void:
	var v := game.apply_offline(seconds)
	if v > 0.0:
		later(popup.bind(load("res://assets/things/coins.webp"), "", BT.t("offline.title"), BT.t("offline.info", {"t": BTNumber.duration(seconds), "n": BTNumber.short(v)})))

func _key(code: Key) -> void:
	match code:
		KEY_SPACE:
			if game.mode == DungeonGame.CAMP:
				game.begin()
			else:
				game.strike()
		KEY_L: _next_light()
		KEY_H: game.drink()
		KEY_LEFT: game.choose(0)
		KEY_UP: game.choose(1)
		KEY_RIGHT: game.choose(2)
