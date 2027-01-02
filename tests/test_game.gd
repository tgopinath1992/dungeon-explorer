extends BTTest

func _fight(g: DungeonGame, who: String, boss := true) -> void:
	g.mode = DungeonGame.FIGHT
	g.time = 0.0
	g.room = 10
	g.foe = {"who": who, "hp": 1e9, "max": 1e9, "hit": 1.0, "boss": boss, "elite": false, "wait": 99.0}

func test_a_trip() -> void:
	seed(1)
	var g := DungeonGame.new()
	ok(not g.choose(0), "no doors at the camp")
	ok(g.begin(), "goes in")
	ok(not g.begin(), "only once")
	for i in 200:
		g.tick(0.1)
		if g.mode == DungeonGame.DOORS:
			break
	eq(g.mode, DungeonGame.DOORS)
	eq(g.doors.size(), 3)
	ok(g.room == 1, "one room done")
	g.bag = 100.0
	ok(g.go_home(), "may leave at any time")
	near(g.wallet.get_amount("coins"), 100.0, 0.01, "and keeps the whole bag")

func test_falling_keeps_half() -> void:
	var g := DungeonGame.new()
	g.begin()
	_fight(g, "slime", false)
	g.bag = 100.0
	g.bag_gems = 2
	g.hp = 0.5
	g.foe.wait = 0.0
	g.tick(0.01)
	eq(g.mode, DungeonGame.END)
	near(g.wallet.get_amount("coins"), 50.0, 0.01)
	eq(g.wallet.get_amount("gems"), 2.0)
	g.tick(2.0)
	eq(g.mode, DungeonGame.CAMP)

func test_lantern() -> void:
	var g := DungeonGame.new()
	g.begin()
	g.mode = DungeonGame.DOORS
	g.light = DungeonGame.BRIGHT
	ok(g.sees(0) and g.sees(1) and g.sees(2), "bright shows every door")
	g.light = DungeonGame.WARM
	eq([0, 1, 2].filter(g.sees).size(), 1, "warm shows one")
	g.light = DungeonGame.DIM
	eq([0, 1, 2].filter(g.sees).size(), 0, "dim shows none")
	g.light = DungeonGame.BRIGHT
	g.oil = 0.0
	eq(g.shine(), DungeonGame.DIM, "no oil, no light")

func test_guardians() -> void:
	var g := DungeonGame.new()
	g.begin()
	_fight(g, "moth")
	g.light = 0
	ok(g.boss_rule()[0] > 1.0, "the moth is weak in the dark")
	g.light = 2
	ok(g.boss_rule()[0] < 1.0, "and strong in the light")
	_fight(g, "shadow")
	ok(g.boss_rule()[0] > 1.0, "the shadow fears light")
	g.light = 0
	ok(g.boss_rule()[0] < 0.5, "but not the dark")
	_fight(g, "golem")
	ok(g.boss_rule()[0] < 1.0, "hard stone")
	g.time = 3.0
	ok(g.boss_rule()[0] > 2.0, "a glowing heart")
	_fight(g, "king")
	g.time = 4.0
	ok(g.boss_rule()[1] < 0.5, "hidden from the fire")
	g.light = 1
	ok(g.boss_rule()[1] > 2.0, "seen by the king")

func test_taps_have_a_limit() -> void:
	var g := DungeonGame.new()
	g.begin()
	_fight(g, "slime", false)
	ok(g.strike(), "first")
	ok(not g.strike(), "not in the same moment")
	g.tick(0.3)
	ok(g.strike(), "a little later")

func test_every_tenth_room_has_a_guardian() -> void:
	var g := DungeonGame.new()
	g.begin()
	g.room = 9
	g._deal_doors()
	eq(g.doors[0].kind, "boss")
	g.room = 8
	for i in 50:
		g._deal_doors()
		ok(g.doors.all(func(d: Dictionary) -> bool: return d.kind != "boss"), "not before")
		ok(not (g.doors[0].kind == g.doors[1].kind and g.doors[1].kind == g.doors[2].kind), "a real choice")

func test_potion() -> void:
	var g := DungeonGame.new()
	g.begin()
	ok(not g.drink(), "not when healthy")
	g.hp = 1.0
	ok(g.drink(), "drinks")
	eq(g.potions, 0)
	ok(not g.drink(), "the belt is empty")

func test_save() -> void:
	var g := DungeonGame.new()
	g.bosses = 2
	g.start = 1
	g.wallet.add("gems", 4)
	g.gear.levels["sword"] = 6
	g.begin()
	g.bag = 40.0
	var h := DungeonGame.new()
	h.from_dict(JSON.parse_string(JSON.stringify(g.to_dict())))
	eq(h.mode, DungeonGame.CAMP)
	near(h.wallet.get_amount("coins"), 40.0, 0.01, "the bag is not lost")
	near(h.hit(), g.hit(), 0.01)
	var odd := DungeonGame.new()
	odd.from_dict({"bosses": 77, "start": 9, "light": -5, "bag": -10})
	eq(odd.bosses, 4)
	eq(odd.start, 3)
	eq(odd.wallet.get_amount("coins"), 0.0)

## Only the careful player, who also buys, at normal speed.
func test_pacing() -> void:
	seed(6)
	var g := DungeonGame.new()
	var t := 0.0
	var clock := [0.0]
	var marks := []
	var trips := [0]
	g.boss_beaten.connect(func(_id: String, _n: int) -> void: marks.append(snappedf(clock[0] / 60.0, 0.1)))
	g.trip_over.connect(func(_f: bool, _r: int, _v: float) -> void: trips[0] += 1)
	while t < 7200.0 and g.bosses < 4:
		t += 0.1
		clock[0] = t
		g.tick(0.1)
		g.help(0.1)
		if fmod(t, 0.5) < 0.1:
			for b in [g.gear, g.charms]:
				var best := ""
				for id in b.defs:
					if not b.is_maxed(id) and (best == "" or b.next_cost(id) < b.next_cost(best)):
						best = id
				if best != "" and g.wallet.get_amount(b.currency(best)) >= b.next_cost(best):
					b.buy(best, g.wallet)
	print("     guardians at minutes: ", marks, "  trips ", trips[0], "  levels ", g.gear.levels)
	eq(marks.size(), 4, "beats all four guardians")
	if marks.size() == 4:
		ok(marks[0] < 12.0, "first guardian at %.1f" % marks[0])
		ok(marks[3] > 25.0 and marks[3] < 90.0, "king at %.1f" % marks[3])
