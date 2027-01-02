class_name DungeonGame
## All rules of Dungeon Explorer. No drawing and no input here, so tests can play it.
## Camp, walk, room, doors, and deeper. The lantern decides what you see and what sees you.

signal achievement(id: String)
signal hero_hit(amount: float, strong: bool)
signal foe_hit(amount: float)
signal got(kind: String, amount: float)
signal beaten(foe: Dictionary)
signal boss_beaten(id: String, number: int)
signal trip_over(fell: bool, room: int, coins: float)

const SAVE_VERSION := 1
enum { CAMP, WALK, ROOM, DOORS, FIGHT, END }
const DIM := 0
const WARM := 1
const BRIGHT := 2
var cfg: Dictionary
var wallet := BTWallet.new()
var gear: BTLevels
var charms: BTLevels
var stats := BTStats.new()
var achievements: BTAchievements
var mode := CAMP
## How long this mode has lasted.
var time := 0.0
var room := 0
## Guardians beaten in order: this many regions can be a start.
var bosses := 0
var start := 0
var hp := 1.0
var oil := 1.0
var light := WARM
var bag := 0.0
var bag_gems := 0
var potions := 0
var doors: Array = []
var chosen := -1
var kind := ""
var foe := {}
var met := {}
var _hero_wait := 0.0
var _strike_wait := 0.0
var _think := 0.0

func _init() -> void:
	cfg = JSON.parse_string(FileAccess.get_file_as_string("res://configurations/game.json"))
	gear = BTLevels.new(cfg.gear)
	charms = BTLevels.new(cfg.charms)
	achievements = BTAchievements.new(cfg.achievements)
	achievements.unlocked.connect(func(id: String) -> void: achievement.emit(id))

func max_hp() -> float:
	return float(cfg.hero_hp) * pow(1.16, gear.level("shield"))

func hit() -> float:
	return float(cfg.hero_hit) * pow(1.16, gear.level("sword"))

func haste() -> float:
	return 1.0 + 0.08 * gear.level("boots")

func max_oil() -> float:
	return float(cfg.oil) * (1.0 + 0.25 * gear.level("oil"))

func luck() -> float:
	return 1.0 + 0.2 * gear.level("luck")

func max_potions() -> int:
	return 1 + charms.level("flask")

func keen() -> float:
	return 0.06 + 0.05 * charms.level("keen")

func kept() -> float:
	return 0.5 + 0.1 * charms.level("rope")

func region_number(r: int) -> int:
	@warning_ignore("integer_division")
	return maxi(r - 1, 0) / 10

func region() -> Dictionary:
	return cfg.regions[region_number(room) % cfg.regions.size()]

## Without oil only the dim glow is left.
func shine() -> int:
	return light if oil > 0.0 else DIM

func can_start(r: int) -> bool:
	return r >= 0 and r <= mini(bosses, cfg.regions.size() - 1)

func begin(from := -1) -> bool:
	if mode != CAMP:
		return false
	if from >= 0 and can_start(from):
		start = from
	room = start * 10
	hp = max_hp()
	oil = max_oil()
	potions = max_potions()
	bag = 0.0
	bag_gems = 0
	kind = ""
	_deal_doors()
	chosen = 1
	_set_mode(WALK)
	return true

func _set_mode(m: int) -> void:
	mode = m
	time = 0.0
	_think = 0.0

func is_boss_next() -> bool:
	return (room + 1) % 10 == 0

func _deal_doors() -> void:
	doors = []
	if is_boss_next():
		for i in 3:
			doors.append({"kind": "boss", "seen": true})
		return
	var total := 0.0
	for k in cfg.doors:
		total += float(cfg.doors[k])
	for i in 3:
		var x := randf() * total
		for k in cfg.doors:
			x -= float(cfg.doors[k])
			if x <= 0.0:
				doors.append({"kind": k, "seen": false})
				break
	# Never three times the same.
	if doors[0].kind == doors[1].kind and doors[1].kind == doors[2].kind:
		doors[randi() % 3].kind = "foe" if doors[0].kind != "foe" else "chest"
	doors[randi() % 3]["first"] = true

func sees(i: int) -> bool:
	return doors[i].seen or shine() == BRIGHT or (shine() == WARM and doors[i].get("first", false))

func choose(i: int) -> bool:
	if mode != DOORS or i < 0 or i > 2:
		return false
	chosen = i
	_set_mode(WALK)
	return true

func foe_hp(r: int) -> float:
	return float(cfg.foe_hp) * pow(float(cfg.hp_growth), r - 1)

func coins(r: int) -> float:
	return float(cfg.foe_coins) * pow(float(cfg.coin_growth), r - 1) * luck() * float(cfg.loot[shine()])

func _arrive() -> void:
	room += 1
	kind = doors[chosen].kind
	stats.raise_to("depth", room)
	stats.add("rooms")
	if kind in ["foe", "elite", "boss"]:
		var boss := kind == "boss"
		var strong := 4.5 if boss else (2.0 if kind == "elite" else 1.0)
		var who: String = region().boss if boss else region().foes.pick_random()
		var h := foe_hp(room) * strong
		foe = {"who": who, "hp": h, "max": h, "hit": float(cfg.foe_hit) * pow(float(cfg.hit_growth), room - 1) * (1.25 if boss else (1.3 if kind == "elite" else 1.0)), "boss": boss, "elite": kind == "elite", "wait": 1.5}
		met[who] = int(met.get(who, 0))
		_hero_wait = 0.5
		_set_mode(FIGHT)
		return
	match kind:
		"chest":
			_loot(coins(room) * 2.2)
			stats.add("chests")
		"spring":
			hp = minf(hp + max_hp() * 0.45, max_hp())
			got.emit("heal", 0.0)
		"oil":
			oil = minf(oil + max_oil() * 0.45, max_oil())
			got.emit("oil", 0.0)
	_set_mode(ROOM)

func _loot(v: float) -> void:
	bag += v
	got.emit("coins", v)

## The guardians follow their own rules. Returns how well you hit and how hard you are hit.
func boss_rule() -> Array:
	if not foe.get("boss", false):
		return [1.0, float(cfg.danger[shine()])]
	match foe.who:
		"moth": return [[1.5, 0.8], [1.0, 1.0], [0.6, 1.5]][shine()]
		"shadow": return [[0.25, 1.4], [0.7, 1.1], [1.5, 0.8]][shine()]
		"golem": return [2.4 if phase() else 0.5, float(cfg.danger[shine()])]
		"king": return [1.0, (0.3 if shine() == DIM else 2.2) if phase() else 0.9]
	return [1.0, 1.0]

## The golem's heart glows, or the king breathes fire.
func phase() -> bool:
	match foe.get("who", ""):
		"golem": return fmod(time, 4.0) > 2.2
		"king": return fmod(time, 5.0) > 3.0
	return false

func _strike(power: float) -> void:
	var strong := randf() < keen()
	var v := hit() * power * (3.0 if strong else 1.0) * float(boss_rule()[0])
	foe.hp -= v
	hero_hit.emit(v, strong)
	if foe.hp <= 0.0:
		_win()

## A tap. Quick fingers help, but only so much.
func strike() -> bool:
	if mode != FIGHT or _strike_wait > 0.0:
		return false
	_strike_wait = 0.24 / haste()
	stats.add("strikes")
	_strike(0.45)
	return true

func drink() -> bool:
	if potions < 1 or hp >= max_hp() or mode in [CAMP, END]:
		return false
	potions -= 1
	hp = minf(hp + max_hp() * 0.6, max_hp())
	got.emit("heal", 0.0)
	return true

func _win() -> void:
	var f := foe
	stats.add("foes")
	met[f.who] = int(met.get(f.who, 0)) + 1
	_loot(coins(room) * (7.0 if f.boss else (3.0 if f.elite else 1.0)))
	if f.boss or f.elite:
		var n := 3 if f.boss else 1
		bag_gems += n
		got.emit("gems", n)
	beaten.emit(f)
	hp = minf(hp + max_hp() * (0.5 if f.boss else 0.04), max_hp())
	if f.boss and region_number(room) == bosses and bosses < 4:
		bosses += 1
		stats.raise_to("bosses", bosses)
		start = mini(bosses, cfg.regions.size() - 1)
		boss_beaten.emit(f.who, bosses)
	_set_mode(ROOM)

func go_home() -> bool:
	if mode in [CAMP, END]:
		return false
	_end(false)
	return true

func _end(fell: bool) -> void:
	var share := kept() if fell else 1.0
	var v := bag * share
	wallet.add("coins", v)
	if bag_gems > 0:
		wallet.add("gems", bag_gems)
		stats.add("gems", bag_gems)
	bag = 0.0
	bag_gems = 0
	trip_over.emit(fell, room, v)
	_set_mode(END)

func tick(delta: float) -> void:
	time += delta
	_strike_wait = maxf(_strike_wait - delta, 0.0)
	if mode in [WALK, FIGHT, DOORS]:
		oil = maxf(oil - float(cfg.burn[light]) * delta * (0.35 if mode == DOORS else 1.0), 0.0)
	match mode:
		WALK:
			if time >= float(cfg.walk) / haste():
				_arrive()
		ROOM:
			if time >= 0.9 / haste():
				_deal_doors()
				_set_mode(DOORS)
		FIGHT:
			_hero_wait -= delta
			if _hero_wait <= 0.0:
				_hero_wait = 0.8 / haste()
				_strike(1.0)
			if mode == FIGHT:
				foe.wait -= delta
				if foe.wait <= 0.0:
					foe.wait = 1.25
					var v: float = foe.hit * float(boss_rule()[1])
					hp -= v
					foe_hit.emit(v)
					if hp <= 0.0:
						hp = 0.0
						_end(true)
		END:
			if time >= 1.6:
				_set_mode(CAMP)
	achievements.check(stats)

## What the last trips brought in each second. Goals and surprises are measured by it.
func worth() -> float:
	return coins(maxi(start * 10 + 5, 1)) * 0.25 / float(cfg.loot[shine()])

## The autopilot explores like a careful player. It never goes home by itself before it must.
func help(seconds: float) -> String:
	_think += seconds
	match mode:
		CAMP:
			if _think > 2.2:
				begin()
				return "begin"
		DOORS:
			if _think > 1.1:
				var best := 0
				var top := -1.0
				for i in 3:
					var v := 2.0 + randf()
					if sees(i):
						v = {"foe": 2.0, "chest": 4.0, "boss": 1.0, "spring": 9.0 if hp < max_hp() * 0.55 else 0.5, "oil": 7.0 if oil < max_oil() * 0.35 else 0.8, "elite": 3.5 if hp > max_hp() * 0.7 else 0.3}[doors[i].kind]
					if v > top:
						top = v
						best = i
				choose(best)
				return "door"
		FIGHT:
			if hp < max_hp() * 0.35 and drink():
				return "drink"
			if _think > 0.6:
				_think = 0.0
				strike()
	_set_light()
	return ""

func _set_light() -> void:
	var want := BRIGHT if oil > max_oil() * 0.55 else (WARM if oil > max_oil() * 0.15 else DIM)
	if mode == FIGHT and foe.get("boss", false):
		want = {"moth": DIM, "shadow": BRIGHT, "golem": WARM, "king": DIM if phase() else WARM}[foe.who]
	light = want

func apply_offline(seconds: float) -> float:
	var v := worth() * seconds * 0.3 if bosses > 0 or stats.value("rooms") > 5 else 0.0
	wallet.add("coins", v)
	return v

func to_dict() -> Dictionary:
	# A trip is not saved: whoever leaves in the middle finds the bag at the camp.
	return {"wallet": wallet.to_dict(), "bag": bag, "bag_gems": bag_gems, "gear": gear.to_dict(), "charms": charms.to_dict(), "stats": stats.values.duplicate(), "done": achievements.done.duplicate(), "bosses": bosses, "start": start, "light": light, "met": met.duplicate()}

func from_dict(d: Dictionary) -> void:
	wallet.from_dict(d.get("wallet", {}))
	gear.from_dict(d.get("gear", {}))
	charms.from_dict(d.get("charms", {}))
	for k in d.get("stats", {}):
		stats.values[k] = float(d.stats[k])
	achievements.from_dict(d.get("done", {}))
	bosses = clampi(int(d.get("bosses", 0)), 0, 4)
	start = clampi(int(d.get("start", 0)), 0, mini(bosses, cfg.regions.size() - 1))
	light = clampi(int(d.get("light", WARM)), 0, 2)
	wallet.add("coins", maxf(float(d.get("bag", 0.0)), 0.0))
	if int(d.get("bag_gems", 0)) > 0:
		wallet.add("gems", int(d.bag_gems))
	met = {}
	for k in d.get("met", {}):
		met[k] = maxi(int(d.met[k]), 0)
