class_name DungeonStage
extends BTStage3D
## The dungeon in 3D: a room with three gates that the player can turn, the fox whose lantern
## really lights it, and who lives there. Outside waits the camp with its fire and friends.

signal light_pressed
signal potion_pressed
signal struck
signal door_pressed(i: int)
signal start_pressed

const HALF := 4.5
const HOME := Vector3(-1.75, 0, 1.1)
const FOE := Vector3(1.75, 0, 0.5)
const FLIES := ["bat", "wisp", "moth", "shadow"]
const LOOK := {
	"hall": {"floor": "6e7a72", "floor2": "626e68", "wall": "ffffff", "torch": "ffb04a", "air": "10161c", "around": "9ab4b0", "stuff": ["barrel", "bones", "mush", "rock", "pillar"]},
	"crypt": {"floor": "6a6080", "floor2": "5e5474", "wall": "c8b4f0", "torch": "9aff8a", "air": "140f20", "around": "b09ad8", "stuff": ["bones", "mush", "pillar", "bones", "barrel"]},
	"crystal": {"floor": "5a78b0", "floor2": "4f6ca4", "wall": "ffffff", "torch": "8ae8ff", "air": "0c1630", "around": "8ab4f0", "stuff": ["shard", "rock", "shard", "mush", "shard"]},
	"fire": {"floor": "7a4a40", "floor2": "6c4038", "wall": "ffffff", "torch": "ff7a2a", "air": "200c0a", "around": "e09a84", "stuff": ["spike", "lava", "spike", "bones", "lava"]}}
var game: DungeonGame
var _who := {}
var _thing := {}
var _dark := ColorRect.new()
var _lantern := OmniLight3D.new()
var _room_light := OmniLight3D.new()
var _built := ""
var _lunge := 0.0
var _foe_lunge := 0.0
var _hurt := 0.0
var _foe_hurt := 0.0
var _shake := 0.0
var _slash := 0.0
## The beaten creature that fades: {who, t, w}
var _fading := {}
var _light_now := 1.0
var _hp_now := 1.0
var _foe_now := 1.0
var _puffs := 0.0

func _ready() -> void:
	super()
	models("res://assets/models.bin")
	for n in ["lantern", "potion"]:
		_thing[n] = load("res://assets/things/%s.webp" % n)
	idle_turn = 0.0
	idle_swing = 0.3
	yaw = 0.22
	pitch = 0.4
	fit = Vector2(8.6, 8.4)
	target = Vector3(0, 1.25, -0.7)
	turn_hint_at = 0.3
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/dark.gdshader")
	_dark.material = m
	_dark.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_dark)
	move_child(over, -1)
	_lantern.light_color = Color("ffb867")
	_lantern.omni_attenuation = 1.1
	view.add_child(_lantern)
	_room_light.omni_range = 9.0
	view.add_child(_room_light)

func in_camp() -> bool:
	return game.mode == DungeonGame.CAMP

func scene() -> String:
	return "camp" if in_camp() else game.region().scene

## How far the walk to the next room is, 0 to 1. At 0.62 the fox goes through the gate.
func _way() -> float:
	return clampf(game.time * game.haste() / float(game.cfg.walk), 0.0, 1.0) if game.mode == DungeonGame.WALK else 1.0

func _outside() -> bool:
	return in_camp() or (game.mode == DungeonGame.WALK and game.kind == "" and _way() < 0.62)

func gate_place(i: int) -> Vector3:
	return Vector3(0, 0, -HALF + 0.1) if _outside() else Vector3((i - 1) * 3.0, 0, -HALF + 0.1)

func gate_at(i: int) -> Vector2:
	var p := spot(gate_place(i) + Vector3(0, 1.5, 0))
	return p.clamp(Vector2(size.x * 0.12, size.y * 0.16), Vector2(size.x * 0.88, size.y * 0.8))

func hero_place() -> Vector3:
	match game.mode:
		DungeonGame.CAMP: return Vector3(-1.5, 0, 0.7)
		DungeonGame.WALK:
			var u := _way()
			var from := Vector3(-1.5, 0, 0.7) if _outside() else HOME
			if u < 0.62:
				return from.lerp(gate_place(maxi(game.chosen, 0)) + Vector3(0, 0, 0.3), ease(u / 0.62, -1.4))
			return Vector3(-0.4, 0, 5.6).lerp(HOME, ease((u - 0.62) / 0.38, 0.6))
		DungeonGame.FIGHT: return HOME + (FOE - HOME) * 0.42 * sin(_lunge * PI) * float(BT.motion()) + Vector3(0, 0.5 * sin(_lunge * PI), 0) * float(BT.motion())
	return HOME

func hero_head() -> Vector3:
	return hero_place() + Vector3(0, 2.1, 0)

func loot_place() -> Vector3:
	return FOE + Vector3(0, 1.2, 0)

func foe_grow() -> float:
	return 1.95 if game.foe.get("boss", false) else (1.5 if game.foe.get("elite", false) else 1.18)

func on_hero_hit(v: float, strong: bool) -> void:
	_lunge = 1.0
	_foe_hurt = 1.0
	_slash = 1.0
	var p := FOE + Vector3(0, foe_grow() * 0.9, 0.3)
	say(p + Vector3(0, 0.5, 0), BTNumber.short(v), Color("ffd84a") if strong else Color.WHITE, 42 if strong else 29)
	burst(p, Color("ffe7a0"), 16 if strong else 6, 3.0)
	if strong:
		_shake = 1.0

func on_foe_hit(v: float) -> void:
	_foe_lunge = 1.0
	_hurt = 1.0
	_shake = maxf(_shake, 0.6)
	say(hero_head(), "-" + BTNumber.short(v), Color("ff9b8a"))

func on_beaten(f: Dictionary) -> void:
	_fading = {"who": f.who, "t": 0.0, "w": foe_grow()}
	burst(FOE + Vector3(0, foe_grow() * 0.8, 0), Color("c9b6ff"), 44 if f.boss else 22, 4.0)

# ---- places ----
func _build() -> void:
	var r := game.room + (1 if game.mode == DungeonGame.WALK and _way() >= 0.62 else 0)
	var id: String = "camp" if _outside() else game.cfg.regions[game.region_number(r) % game.cfg.regions.size()].id
	var key := "%s %d" % [id, 0 if id == "camp" else r]
	if key == _built:
		return
	_built = key
	clear_still()
	if id == "camp":
		_camp()
	else:
		var l: Dictionary = LOOK[id]
		air(Color(l.air).darkened(0.5), Color(l.air), Color(l.air), 0.0)
		light(Vector3(-58, 24, 0), Color("ffe6c4"), 0.34, Color(l.around), 0.44)
		slab(Vector3(0, -0.22, 0), Vector3(9.4, 0.8, 9.4), Color(l.air).lightened(0.16))
		var rng := RandomNumberGenerator.new()
		rng.seed = r * 77 + 5
		for x in 6:
			for z in 6:
				var c := Color(l.floor if (x + z) % 2 else l.floor2).lightened(rng.randf() * 0.02)
				still("tile", Vector3(-3.75 + x * 1.5, -0.03 * rng.randf(), -3.75 + z * 1.5), (rng.randi() % 4) * PI * 0.5, 1.53, c)
		# Every room has other things along its walls.
		for i in 4:
			var what: String = l.stuff[rng.randi() % 5]
			var side := rng.randi() % 3
			var along := rng.randf_range(-3.6, 2.2)
			var p := Vector3(-3.9, 0, along) if side == 0 else (Vector3(3.9, 0, along) if side == 1 else Vector3(-1.5 + 3.0 * (rng.randi() % 2), 0, -3.9))
			still(what, p, rng.randf() * TAU, rng.randf_range(0.8, 1.25) * (0.75 if what == "lava" else 1.0))
		_room_light.light_color = Color(l.torch)
		_room_light.position = Vector3(0, 3.0, -3.2)
	keep()

func _camp() -> void:
	air(Color("0e1638"), Color("3a4a86"), Color("1c3038"), 0.15, 1.0)
	light(Vector3(-44, 40, 0), Color("b8ccff"), 0.42, Color("8aa0dc"), 0.46)
	slab(Vector3(0, -0.16, 0), Vector3(120, 1, 120), Color("2f5a4a"))
	for d in [[5.4, "3a6a54", -0.05], [3.4, "8a7a5a", -0.02]]:
		still_t("disc", Transform3D(Basis.from_scale(Vector3(d[0], 0.3, d[0])), Vector3(0, d[2], 0.3)), Color(d[1]))
	for i in 54:
		var a := i * 2.4
		var r := 6.4 + 0.2 * i
		var p := Vector3(sin(a) * r, -0.16, cos(a) * r)
		if p.z > 3.0 and absf(p.x) < 6.0 or p.z < -2.0 and absf(p.x) < 4.6 and r < 9.0:
			continue
		still(["pine", "pine", "bush", "flower", "pine", "rock", "grass"][i % 7], p, a, [2.0, 1.7, 1.2, 1.0, 2.3, 1.1, 1.2][i % 7])
	still("tent", Vector3(3.0, 0, -1.2), -0.5, 1.35)
	still("fire", Vector3(0.9, 0, 0.9), 0.0, 1.0)
	still("barrel", Vector3(-3.2, 0, -1.4), 0.0, 1.0)
	still("chest", Vector3(4.0, 0, 0.9), -0.9, 0.7)
	_room_light.light_color = Color("ff9a3a")
	_room_light.position = Vector3(0.9, 1.1, 0.9)

func _walls(calm: float) -> void:
	var r := game.room + (1 if game.mode == DungeonGame.WALK and _way() >= 0.62 else 0)
	var reg: Dictionary = game.cfg.regions[game.region_number(r) % game.cfg.regions.size()]
	var l: Dictionary = LOOK[reg.id]
	var c := Color(l.wall)
	for s in 4:
		var a := s * PI * 0.5
		var out := Vector3(-sin(a), 0, -cos(a))
		# Like a doll's house: a wall between the player and the room is left away.
		if out.dot(cam.basis.z) > 0.03:
			continue
		for i in 3:
			var p: Vector3 = out * HALF + Vector3(cos(a), 0, -sin(a)) * (i - 1) * 3.0
			put(("gate_" if s == 0 else "wall_") + reg.scene, p, a, 1.0, Color(0, 0, 0, 0), c)
		for k in [-1.5, 1.5]:
			var p: Vector3 = out * (HALF - 0.12) + Vector3(cos(a), 0, -sin(a)) * k + Vector3(0, 1.55, 0)
			put("torch", p, a, 1.15 + 0.06 * sin(_clock * 13.0 + k + s) * calm, Color(_clock + k, 0, 0.1, 0), Color(l.torch))
	# Somebody always moves up under the roof.
	if calm > 0.0 and reg.scene != "fire":
		for i in 2:
			var w := _clock * (0.7 + 0.2 * i) + i * 2.4
			put("bat", Vector3(sin(w) * 3.0, 2.9 + 0.3 * sin(w * 3.0), -2.4 + cos(w) * 1.3), w + PI * 0.5, 0.34, Color(_clock * 9.0, 1, 0, 0))

func _friends(calm: float) -> void:
	put("mouth", Vector3(0, -0.1, -HALF - 0.6), 0.0, 1.15)
	for j in 4:
		put("flame", Vector3(0.9 + sin(j * 1.57) * 0.12, 0.06, 0.9 + cos(j * 1.57) * 0.12), _clock + j, 1.5 + 0.35 * sin(_clock * 10.0 + j * 2.0) * calm)
	put("pot", Vector3(0.9, 0, 0.9), 0.3, 1.0)
	for i in mini(2 + game.bosses, 4):
		var at: Vector3 = [Vector3(2.5, 0, 1.5), Vector3(0.3, 0, -0.6), Vector3(-3.0, 0, -0.4), Vector3(2.2, 0, 2.8)][i]
		var hop := 0.16 * absf(sin(_clock * 4.0 + i)) * calm * (1.0 if i != 2 else 0.3)
		put(["bard", "cook", "smith", "mapper"][i], at + Vector3(0, hop, 0), atan2(0.9 - at.x, 2.4 - at.z) + 0.2 * sin(_clock * 2.0 + i), 0.95, Color(_clock * (6.0 if i < 2 else 3.0), 0.55 * calm, 0, 0))
	for i in 12:
		var w := _clock * 0.25 + i * 2.1
		put("bit", Vector3(sin(w) * (2.0 + i % 4), 0.9 + 0.7 * sin(w * 1.7 + i), cos(w * 0.8) * 3.0 - 1.0), w, 0.4, Color(0, 0, 1.0 + sin(_clock * 3.0 + i), 0), Color("e8ff8a"))
	# The gate calls with rings of light.
	for i in 3:
		var a := fmod(_clock * 0.5 + i * 0.33, 1.0)
		put("ring", Vector3(0, 0.05 + a * 1.9, -HALF + 0.35), 0.0, sin(a * PI) * 0.9, Color(0, 0, 0, 0), Color("ffcf70"))

func _scene(real: float) -> void:
	var calm := 1.0 if BT.motion() else 0.0
	_lunge = maxf(_lunge - real * 3.6, 0.0)
	_foe_lunge = maxf(_foe_lunge - real * 3.4, 0.0)
	_hurt = maxf(_hurt - real * 3.0, 0.0)
	_foe_hurt = maxf(_foe_hurt - real * 5.0, 0.0)
	_shake = maxf(_shake - real * 4.0, 0.0)
	_slash = maxf(_slash - real * 4.0, 0.0)
	_light_now = lerpf(_light_now, float(game.shine()), minf(real * 5.0, 1.0))
	_hp_now = lerpf(_hp_now, game.hp / game.max_hp(), minf(real * 8.0, 1.0))
	_foe_now = lerpf(_foe_now, maxf(float(game.foe.get("hp", 0.0)) / float(game.foe.get("max", 1.0)), 0.0), minf(real * 9.0, 1.0))
	target = Vector3(sin(_clock * 70.0), cos(_clock * 57.0), 0) * 0.07 * _shake * calm + Vector3(0, 1.25, -0.7)
	# While the fox walks to a gate, the player comes a little closer.
	var u := _way()
	var near := (u / 0.62 if u < 0.62 else (1.0 - u) / 0.38 * 0.4) if game.mode == DungeonGame.WALK else 0.0
	fit = Vector2(8.6, 8.4) * (1.0 - 0.2 * near * near * calm)
	_build()
	var out := _outside()
	if out:
		_friends(calm)
	else:
		_walls(calm)
	_hero(calm, real)
	if game.mode == DungeonGame.DOORS:
		_gates(calm)
	if game.mode in [DungeonGame.ROOM, DungeonGame.DOORS]:
		_find(calm)
	if game.mode == DungeonGame.FIGHT:
		_foe(calm, real)
	if not _fading.is_empty():
		_fading.t += real * 1.6
		var t: float = _fading.t
		if t >= 1.0:
			_fading = {}
		else:
			var w: float = _fading.w
			put(_fading.who, FOE + Vector3(0, t * 1.2, 0), t * 7.0 - 0.9, w * (1.0 - t), Color(_clock * 9.0, 1, t, 0), Color(1, 1, 1).lerp(Color("c9b6ff"), t))
	var flick := 1.0 + calm * (0.06 * sin(_clock * 9.0) + 0.04 * sin(_clock * 23.0))
	_lantern.position = hero_place() + Vector3(0.7, 1.0, 0.7)
	_lantern.omni_range = 5.0 + 2.6 * _light_now
	_lantern.light_energy = (0.5 + 0.75 * _light_now) * flick * (0.5 if out else 1.0)
	_room_light.light_energy = (1.5 if out else 0.55) * flick
	_dark.size = size
	var m: ShaderMaterial = _dark.material
	m.set_shader_parameter("size", size)
	m.set_shader_parameter("at", spot(hero_place() + Vector3(0.6, 0.9, 0)))
	m.set_shader_parameter("reach", size.length() * (0.42 + 0.2 * _light_now))
	m.set_shader_parameter("dark", 0.12 if out else 0.72 - 0.2 * _light_now)
	m.set_shader_parameter("flicker", calm)

func _hero(calm: float, _real: float) -> void:
	var p := hero_place()
	var turn := atan2(FOE.x - HOME.x, FOE.z - HOME.z) - 0.55
	var walk := 0.0
	match game.mode:
		DungeonGame.CAMP: turn = 0.5 + 0.2 * sin(_clock * 0.6)
		DungeonGame.WALK:
			walk = calm
			var to := gate_place(maxi(game.chosen, 0)) - HOME if _way() < 0.62 else Vector3(-1.3, 0, -4.5)
			turn = atan2(to.x, to.z)
			p.y += absf(sin(_clock * 9.0)) * 0.1 * calm
		DungeonGame.DOORS: turn = PI - 0.6 + 0.5 * sin(_clock * 0.9) * calm
		DungeonGame.ROOM: p.y += absf(sin(_clock * 8.0)) * 0.35 * calm
	var b := Basis(Vector3.UP, turn)
	if game.mode == DungeonGame.END and game.hp <= 0.0:
		b = b * Basis(Vector3.RIGHT, -PI * 0.5 * minf(game.time * 3.0, 1.0))
		p.y += 0.25
	elif _lunge > 0.0:
		b = b * Basis(Vector3.UP, sin(_lunge * TAU) * 0.7 * calm) * Basis(Vector3.RIGHT, 0.3 * sin(_lunge * PI) * calm)
	put_t("hero", Transform3D(b.scaled(Vector3.ONE * 1.12 * Vector3(1, 1.0 + 0.015 * sin(_clock * 3.0) * calm, 1)), p), Color(_clock * (11.0 if walk > 0.0 else 9.0), walk if walk > 0.0 else (1.0 * _lunge + 0.06) * calm, 0.0, 0), Color.WHITE.lerp(Color(1.6, 0.5, 0.4), _hurt * 0.6))

## What waits behind a gate stands in it, as far as the lantern shows it.
func _gates(calm: float) -> void:
	for i in 3:
		var p := gate_place(i)
		var a := 0.6 + 0.4 * sin(_clock * 4.0 + i * 1.3) * calm
		put("ring", p + Vector3(0, 0.06, 0.85), 0.0, 0.8 + 0.12 * a, Color(0, 0, 0, 0), Color("ffcf70"))
		if not game.sees(i):
			continue
		var kind: String = game.doors[i].kind
		var who: String = {"chest": "chest", "spring": "spring", "oil": "oil"}.get(kind, game.region().boss if kind == "boss" else game.region().foes[0 if kind == "foe" else 1])
		var hop := 0.12 * absf(sin(_clock * 3.0 + i)) * calm
		put(who, p + Vector3(0, hop, 0.5), 0.35 * sin(_clock + i), {"chest": 0.95, "spring": 0.8, "oil": 1.3, "boss": 1.15}.get(kind, 0.95), Color(_clock * 6.0, 0.6 * calm, 0.12, 0))

func _find(calm: float) -> void:
	var p := FOE + Vector3(0, 0, -0.2)
	var t := game.time if game.mode == DungeonGame.ROOM else 9.0
	match game.kind:
		"chest":
			put("chest" if t < 0.15 else "chest_open", p, -0.6, 1.25 * (1.0 + 0.3 * maxf(0.3 - t, 0.0) * 3.0 * calm))
			if t >= 0.15:
				for i in 5:
					var u := fmod(_clock * 0.9 + i * 0.2, 1.0)
					put("coin", p + Vector3(sin(i * 2.4) * 0.5 * u, 0.9 + 1.3 * u, cos(i * 2.4) * 0.5 * u), _clock * 4.0 + i, 0.8 * (1.0 - u), Color(0, 0, 0.3, 0))
		"spring":
			put("spring", p, 0.0, 1.2)
			for i in 9:
				var u := fmod(_clock * 1.1 + i / 9.0, 1.0)
				var a := i * 2.4
				put("puff", p + Vector3(sin(a) * 0.6 * u, 1.0 + 1.1 * u - 1.9 * u * u, cos(a) * 0.6 * u), a, 0.28, Color(0, 0, 0, 0), Color("8af0ff"))
		"oil":
			put("oil", p + Vector3(0, 0.5 + 0.12 * sin(_clock * 3.0) * calm, 0), _clock * 1.4 * calm, 1.7)
			put("ring", p + Vector3(0, 0.06, 0), 0.0, 0.8, Color(0, 0, 0, 0), Color("ffb02a"))

func _foe(calm: float, real: float) -> void:
	var who: String = game.foe.who
	var w := foe_grow()
	var rise := minf(game.time * 3.0, 1.0)
	var p := FOE + (HOME - FOE) * 0.34 * sin(_foe_lunge * PI) * calm
	if who in FLIES:
		p.y += 0.35 + 0.16 * sin(_clock * 3.4) * calm
	var turn := atan2(HOME.x - FOE.x, HOME.z - FOE.z) + 0.6 + 0.12 * sin(_clock * 1.6) * calm + 0.15 * sin(_clock * 42.0) * _foe_hurt * calm
	var tall := 1.0 + (0.1 * sin(_clock * 6.0) if who == "slime" else 0.03 * sin(_clock * 4.5)) * calm
	var b := Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, (0.35 * sin(_foe_lunge * PI) - 0.25 * _foe_hurt) * calm)
	var hot := 0.5 * _foe_hurt + (0.35 + 0.15 * sin(_clock * 9.0) if game.phase() else 0.0)
	put_t(who, Transform3D(b.scaled_local(Vector3(2.0 - tall, tall, 2.0 - tall) * w * lerpf(0.3, 1.0, rise)), p), Color(_clock * (9.0 if who in FLIES else 5.0), (0.5 + 0.8 * _foe_lunge) * calm, hot, 0), Color.WHITE.lerp(Color(1.6, 1.4, 1.3), _foe_hurt * 0.6))
	if _slash > 0.0:
		var s := Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, 1.4 - _slash * 2.4)
		put_t("slash", Transform3D(s.scaled(Vector3.ONE * (0.75 + 0.3 * w) * (1.2 - 0.3 * _slash)), p + Vector3(0, w * 0.8, 0) + cam.basis.z * 0.9), Color(0, 0, 0.3, 0), Color(1, 1, 1))
	if not game.phase():
		return
	if who == "golem":
		for i in 3:
			var a := fmod(_clock * 0.8 + i * 0.33, 1.0)
			put("ring", p + Vector3(0, 0.1 + 0.2 * i, 0), 0.0, 0.4 + 1.7 * a, Color(0, 0, 0.3, 0), Color("5ae0ff"))
	elif who == "king" and calm > 0.0:
		_puffs += real
		while _puffs > 0.016:
			_puffs -= 0.016
			var from := p + Vector3(-0.5, 2.5, 0.35)
			var v := (hero_place() + Vector3(0, 0.8, 0) - from) * 1.5 + Vector3(randf_range(-0.7, 0.7), randf_range(-0.4, 0.8), randf_range(-0.7, 0.7))
			_bits.append({"p": from, "v": v, "t": randf() * 0.15, "c": [Color("ffcf4a"), Color("ff8a1e"), Color("ff4a1a")].pick_random(), "s": randf_range(1.6, 3.4), "g": 0.0})

# ---- words and buttons over the picture ----
func _bar(at: Vector2, w: float, v: float, c: Color, h := 16.0) -> void:
	over.draw_style_box(BTUI.box(Color(0.03, 0.03, 0.08, 0.85), int(h * 0.5), 0), Rect2(at, Vector2(w, h)))
	if v > 0.02:
		over.draw_style_box(BTUI.box(c, int(h * 0.5), 0), Rect2(at + Vector2(2, 2), Vector2(maxf((w - 4) * v, h - 4), h - 4)))

func round_size() -> float:
	return minf(size.x * 0.085, 52.0)

func light_at() -> Vector2:
	return Vector2(size.x - round_size() * 1.25, size.y - round_size() * 1.3 - 24.0)

func potion_at() -> Vector2:
	return light_at() - Vector2(round_size() * 2.3, 0)

func _round(at: Vector2, art: Texture2D, ring: float, c: Color, on := true) -> void:
	var r := round_size()
	over.draw_circle(at, r, Color(0.06, 0.07, 0.15, 0.88))
	over.draw_arc(at, r, -PI * 0.5, -PI * 0.5 + TAU * clampf(ring, 0.0, 1.0), 48, c, 7.0, true)
	over.draw_texture_rect(art, Rect2(at - Vector2(r, r) * 0.68, Vector2(r, r) * 1.36), false, Color(1, 1, 1, 1.0 if on else 0.35))

func _over() -> void:
	var calm := 1.0 if BT.motion() else 0.0
	if game.mode == DungeonGame.DOORS:
		for i in 3:
			var p := gate_at(i)
			if game.sees(i):
				word(spot(gate_place(i) + Vector3(0, 3.1, 0)).clamp(Vector2(0, size.y * 0.2), size), BT.t("door." + game.doors[i].kind), 25)
			else:
				var r := minf(size.x * 0.07, 44.0) * (1.0 + 0.06 * sin(_clock * 4.0 + i * 1.3) * calm)
				over.draw_circle(p, r, Color(0.06, 0.07, 0.15, 0.82))
				over.draw_arc(p, r, 0, TAU, 40, Color("ffcf70"), 4.0, true)
				word(p + Vector2(0, r * 0.42), "?", int(r * 1.1), Color("ffe3a6"))
	if game.mode == DungeonGame.FIGHT:
		var w := minf(size.x * 0.34, 260.0)
		var p := spot(FOE + Vector3(0, foe_grow() * 1.75 + (0.4 if game.foe.who in FLIES else 0.15), 0)).clamp(Vector2(w * 0.5 + 8, size.y * 0.24), Vector2(size.x - w * 0.5 - 8, size.y))
		word(p - Vector2(0, 12), BT.t("foe." + game.foe.who), 27 if game.foe.boss else 23, Color("ffb9a8") if game.foe.boss else Color.WHITE)
		_bar(p - Vector2(w * 0.5, 0), w, _foe_now, Color("e5553d"), 18 if game.foe.boss else 13)
	if not in_camp():
		var w := size.x * 0.42
		_bar(Vector2(18, size.y - 78), w, _hp_now, Color("58c46a") if _hp_now > 0.35 else Color("ef5b45"), 24)
		word(Vector2(18 + w * 0.5, size.y - 59), "%s / %s" % [BTNumber.short(ceilf(game.hp)), BTNumber.short(ceilf(game.max_hp()))], 20)
		_round(light_at(), _thing.lantern, game.oil / game.max_oil(), [Color("7f93d8"), Color("ffb13d"), Color("fff2a0")][game.shine()])
		word(light_at() - Vector2(0, round_size() + 10), BT.t("light.%d" % game.shine()), 22)
		_round(potion_at(), _thing.potion, 1.0 if game.potions else 0.0, Color("ff6a7c"), game.potions > 0)
		word(potion_at() + Vector2(round_size() * 0.7, round_size() * 0.9), str(game.potions), 26)
	# A short blink of darkness between two rooms.
	if game.mode == DungeonGame.WALK:
		over.draw_rect(Rect2(Vector2.ZERO, size), Color(0.01, 0.01, 0.04, clampf(1.0 - absf(_way() - 0.62) * 7.0, 0.0, 1.0)))

func _tap(at: Vector2) -> void:
	touch(at)

func touch(at: Vector2) -> void:
	if in_camp():
		start_pressed.emit()
	elif at.distance_to(light_at()) < round_size() * 1.15:
		light_pressed.emit()
	elif at.distance_to(potion_at()) < round_size() * 1.15:
		potion_pressed.emit()
	elif game.mode == DungeonGame.DOORS:
		var best := 0
		for i in 3:
			if at.distance_to(gate_at(i)) < at.distance_to(gate_at(best)):
				best = i
		door_pressed.emit(best)
	elif game.mode == DungeonGame.FIGHT:
		struck.emit()
