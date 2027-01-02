class_name DungeonStage
extends Control
## The dungeon on screen: a room with three gates, the fox with the lantern, and who lives there.

signal light_pressed
signal potion_pressed
signal struck
signal door_pressed(i: int)
signal start_pressed

const GATES := {"hall": [Vector2(0.27, 0.37), Vector2(0.5, 0.34), Vector2(0.735, 0.37)], "crystal": [Vector2(0.21, 0.32), Vector2(0.5, 0.31), Vector2(0.78, 0.32)], "fire": [Vector2(0.285, 0.35), Vector2(0.5, 0.33), Vector2(0.71, 0.35)], "camp": [Vector2(0.5, 0.42)]}
const DOOR_ART := {"chest": "chest", "spring": "potion", "oil": "oil"}
var game: DungeonGame
var font: Font
var _back := {}
var _who := {}
var _thing := {}
var _dark := ColorRect.new()
var _top := Control.new()
var _time := 0.0
var _float: Array = []
var _bits: Array = []
var _lunge := 0.0
var _foe_lunge := 0.0
var _hurt := 0.0
var _foe_hurt := 0.0
var _shake := 0.0
var _slash := 0.0
## The beaten creature that fades: {who, t, boss}
var _fading := {}
var _light_now := 1.0
var _hp_now := 1.0
var _foe_now := 1.0

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	for n in ["camp", "hall", "crystal", "fire"]:
		_back[n] = load("res://assets/places/%s.webp" % n)
	for n in ["hero", "slime", "bat", "mushroom", "stone", "wisp", "beetle", "imp", "moth", "shadow", "golem", "king"]:
		_who[n] = load("res://assets/creatures/%s.webp" % n)
	for n in ["lantern", "sword", "potion", "chest", "chest_open", "coins", "gem", "tent", "oil"]:
		_thing[n] = load("res://assets/things/%s.webp" % n)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/dark.gdshader")
	_dark.material = m
	for c in [_dark, _top]:
		c.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(c)
	_top.draw.connect(_draw_top)

func in_camp() -> bool:
	return game.mode == DungeonGame.CAMP

func scene() -> String:
	return "camp" if in_camp() else game.region().scene

func _map(p: Vector2) -> Vector2:
	var t: Texture2D = _back[scene()]
	var ts := t.get_size() * maxf(size.x / t.get_width(), size.y / t.get_height())
	return (size - ts) * 0.5 + p * ts

func gate_at(i: int) -> Vector2:
	var p := _map(GATES[scene()][i if not in_camp() else 0])
	p.x = clampf(p.x, size.x * 0.15, size.x * 0.85)
	return p

func unit() -> float:
	return minf(size.x * 0.46, size.y * 0.4)

func ground() -> float:
	return size.y * 0.79

func hero_at() -> Vector2:
	var calm := 1.0 if BT.motion() else 0.0
	var home := Vector2(size.x * 0.27, ground())
	match game.mode:
		DungeonGame.CAMP: return Vector2(size.x * 0.34, ground())
		DungeonGame.WALK:
			var u := clampf(game.time * game.haste() / float(game.cfg.walk), 0.0, 1.0)
			if u < 0.62:
				return home.lerp(gate_at(maxi(game.chosen, 0)) + Vector2(0, size.y * 0.13), ease(u / 0.62, -1.6))
			return Vector2(lerpf(-size.x * 0.2, home.x, ease((u - 0.62) / 0.38, 0.6)), home.y)
		DungeonGame.FIGHT: return home + Vector2(_lunge * size.x * 0.13 * calm, -sin(_lunge * PI) * 14.0 * calm)
	return home

func hero_size() -> float:
	if game.mode == DungeonGame.WALK:
		var u := clampf(game.time * game.haste() / float(game.cfg.walk), 0.0, 1.0)
		return unit() * (lerpf(1.0, 0.5, u / 0.62) if u < 0.62 else 1.0)
	return unit()

func foe_at() -> Vector2:
	var calm := 1.0 if BT.motion() else 0.0
	return Vector2(size.x * 0.73 - _foe_lunge * size.x * 0.12 * calm, ground())

func foe_size() -> float:
	return unit() * (1.45 if game.foe.get("boss", false) else (1.12 if game.foe.get("elite", false) else 0.84))

func say(at: Vector2, text: String, color: Color, big := 30) -> void:
	_float.append({"p": at + Vector2(randf_range(-16, 16), 0), "text": text, "c": color, "t": 0.0, "s": big})

func burst(at: Vector2, color: Color, n := 12) -> void:
	if BT.motion():
		for i in n:
			_bits.append({"p": at, "v": Vector2.from_angle(randf() * TAU) * randf_range(80, 330) - Vector2(0, 90), "t": 0.0, "c": color, "s": randf_range(3, 8)})

func on_hero_hit(v: float, strong: bool) -> void:
	_lunge = 1.0
	_foe_hurt = 1.0
	_slash = 1.0
	var p := foe_at() - Vector2(0, foe_size() * 0.55)
	say(p - Vector2(0, 30), BTNumber.short(v), Color("ffd84a") if strong else Color.WHITE, 42 if strong else 29)
	burst(p, Color("ffe7a0"), 12 if strong else 5)
	if strong:
		_shake = 1.0

func on_foe_hit(v: float) -> void:
	_foe_lunge = 1.0
	_hurt = 1.0
	_shake = maxf(_shake, 0.6)
	say(hero_at() - Vector2(0, unit() * 0.95), "-" + BTNumber.short(v), Color("ff9b8a"))

func on_beaten(f: Dictionary) -> void:
	_fading = {"who": f.who, "t": 0.0, "w": foe_size()}
	burst(foe_at() - Vector2(0, foe_size() * 0.5), Color("c9b6ff"), 40 if f.boss else 18)

func _process(delta: float) -> void:
	_time += delta
	_lunge = maxf(_lunge - delta * 4.5, 0.0)
	_foe_lunge = maxf(_foe_lunge - delta * 4.0, 0.0)
	_hurt = maxf(_hurt - delta * 3.0, 0.0)
	_foe_hurt = maxf(_foe_hurt - delta * 5.0, 0.0)
	_shake = maxf(_shake - delta * 4.0, 0.0)
	_slash = maxf(_slash - delta * 5.0, 0.0)
	_light_now = lerpf(_light_now, float(game.shine()), minf(delta * 5.0, 1.0))
	_hp_now = lerpf(_hp_now, game.hp / game.max_hp(), minf(delta * 8.0, 1.0))
	_foe_now = lerpf(_foe_now, maxf(float(game.foe.get("hp", 0.0)) / float(game.foe.get("max", 1.0)), 0.0), minf(delta * 9.0, 1.0))
	if not _fading.is_empty():
		_fading.t += delta * 1.6
		if _fading.t >= 1.0:
			_fading = {}
	for f in _float:
		f.t += delta / Engine.time_scale
	_float = _float.filter(func(f: Dictionary) -> bool: return f.t < 1.0)
	for b in _bits:
		b.t += delta
		b.p += b.v * delta
		b.v.y += 420.0 * delta
	_bits = _bits.filter(func(b: Dictionary) -> bool: return b.t < 0.8)
	_dark.size = size
	_top.size = size
	var m: ShaderMaterial = _dark.material
	var h := hero_at()
	var s := hero_size()
	m.set_shader_parameter("size", size)
	m.set_shader_parameter("at", h + Vector2(s * 0.32, -s * 0.42))
	m.set_shader_parameter("reach", size.length() * (0.33 + 0.17 * _light_now))
	m.set_shader_parameter("dark", 0.28 if in_camp() else 0.93 - 0.14 * _light_now)
	m.set_shader_parameter("flicker", 1.0 if BT.motion() else 0.0)
	queue_redraw()
	_top.queue_redraw()

func _shade(at: Vector2, w: float) -> void:
	draw_set_transform(at, 0.0, Vector2(w * 0.5, w * 0.12))
	draw_circle(Vector2.ZERO, 1.0, Color(0, 0, 0, 0.35))
	draw_set_transform(Vector2.ZERO)

func _put(t: Texture2D, at: Vector2, w: float, turn := 0.0, st := Vector2.ONE, tint := Color.WHITE) -> void:
	draw_set_transform(at, turn, st)
	draw_texture_rect(t, Rect2(-w * 0.5, -w * 0.98, w, w), false, tint)
	draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	var calm := 1.0 if BT.motion() else 0.0
	var t: Texture2D = _back[scene()]
	var k := maxf(size.x / t.get_width(), size.y / t.get_height())
	# While the fox walks, the room comes closer.
	var zoom := 1.0
	if game.mode == DungeonGame.WALK:
		var u := clampf(game.time * game.haste() / float(game.cfg.walk), 0.0, 1.0)
		zoom = 1.0 + calm * (0.28 * (u / 0.62) * (u / 0.62) if u < 0.62 else 0.06 * (1.0 - u) / 0.38)
	var ts := t.get_size() * k * (zoom + 0.02)
	var jog := Vector2(sin(_time * 70.0), cos(_time * 57.0)) * 9.0 * _shake * calm
	draw_texture_rect(t, Rect2((size - ts) * 0.5 + jog, ts), false)
	if in_camp():
		_shade(Vector2(size.x * 0.74, ground() - 6), unit() * 0.9)
		_put(_thing.tent, Vector2(size.x * 0.74, ground()), unit() * 0.95)
		for i in 3:
			var a := fmod(_time * 0.5 + i * 0.33, 1.0)
			draw_arc(gate_at(0) + Vector2(0, size.y * 0.03), 30.0 + 70.0 * a, 0, TAU, 40, Color(1.0, 0.8, 0.4, 0.6 * (1.0 - a) * calm), 4.0, true)
	if game.mode == DungeonGame.ROOM and game.kind == "chest" or (game.mode == DungeonGame.DOORS and game.kind == "chest"):
		_shade(Vector2(size.x * 0.72, ground()), unit() * 0.6)
		var pop := 1.0 + 0.2 * maxf(0.3 - game.time, 0.0) * 3.0 * calm
		_put(_thing.chest if game.mode == DungeonGame.ROOM and game.time < 0.15 else _thing.chest_open, Vector2(size.x * 0.72, ground()), unit() * 0.68 * pop)
	if game.mode == DungeonGame.FIGHT:
		var w := foe_size()
		var p := foe_at() + jog
		var who: String = game.foe.who
		var fly := who in ["bat", "wisp", "moth", "shadow"]
		var rise := minf(game.time * 3.0, 1.0)
		var up := (w * 0.16 + sin(_time * 4.0) * w * 0.05 * calm) if fly else 0.0
		var breath := Vector2(1.0 - 0.02 * sin(_time * 4.5) * calm, 1.0 + 0.035 * sin(_time * 4.5) * calm)
		if who == "bat":
			breath = Vector2(1.0, 1.0 + 0.16 * sin(_time * 18.0) * calm)
		elif who == "slime":
			breath = Vector2(1.0 - 0.1 * sin(_time * 6.0) * calm, 1.0 + 0.1 * sin(_time * 6.0) * calm)
		_shade(p, w * 0.7)
		if game.phase():
			for i in 3:
				draw_circle(p - Vector2(0, w * 0.48), w * (0.3 + 0.12 * i), Color(0.35, 0.8, 1.0, 0.16) if who == "golem" else Color(1.0, 0.45, 0.1, 0.16))
			if who == "king":
				_fire(p - Vector2(w * 0.35, w * 0.6), calm)
		var tint := Color.WHITE.lerp(Color(2.2, 1.9, 1.7), _foe_hurt * 0.55)
		_put(_who[who], p - Vector2(0, up), w * lerpf(0.5, 1.0, rise), (0.1 * sin(_time * 40.0) * _foe_hurt + 0.03 * sin(_time * 3.0)) * calm, breath, tint)
		if _slash > 0.0:
			var c := p - Vector2(0, w * 0.5)
			draw_arc(c, w * 0.34, -2.4 + (1.0 - _slash) * 1.6, -1.2 + (1.0 - _slash) * 2.4, 24, Color(1, 1, 0.9, _slash), 10.0 * _slash + 2.0, true)
	if not _fading.is_empty():
		_put(_who[_fading.who], Vector2(size.x * 0.73, ground() - _fading.t * 60.0), _fading.w * (1.0 - 0.4 * _fading.t), _fading.t * 0.6, Vector2.ONE, Color(1.4, 1.3, 1.6, 1.0 - _fading.t))
	var h := hero_at()
	var s := hero_size()
	var step := sin(_time * 14.0) * calm if game.mode == DungeonGame.WALK else 0.0
	_shade(h, s * 0.6)
	var fallen := game.mode == DungeonGame.END and game.hp <= 0.0
	_put(_who.hero, h - Vector2(0, absf(step) * s * 0.06), s, (1.2 if fallen else step * 0.06 + 0.1 * _lunge), Vector2(1.0, 1.0 + 0.015 * sin(_time * 3.0) * calm), Color.WHITE.lerp(Color(1.6, 0.6, 0.5), _hurt * 0.6))

func _fire(from: Vector2, calm: float) -> void:
	for i in 22:
		var u := fmod(_time * 1.6 + i / 22.0, 1.0)
		var p := from.lerp(hero_at() - Vector2(0, unit() * 0.4), u) + Vector2(0, sin(u * 9.0 + i) * 22.0 * u * calm)
		draw_circle(p, 9.0 + 24.0 * u, Color(1.0, 0.75 - 0.5 * u, 0.15, 0.6 * (1.0 - u * 0.7)))

func _bar(at: Vector2, w: float, v: float, c: Color, h := 16.0) -> void:
	_top.draw_style_box(BTUI.box(Color(0.03, 0.03, 0.08, 0.85), int(h * 0.5), 0), Rect2(at, Vector2(w, h)))
	if v > 0.02:
		_top.draw_style_box(BTUI.box(c, int(h * 0.5), 0), Rect2(at + Vector2(2, 2), Vector2(maxf((w - 4) * v, h - 4), h - 4)))

func _word(at: Vector2, text: String, s: int, c := Color.WHITE) -> void:
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x
	var p := Vector2(clampf(at.x - w * 0.5, 6, size.x - w - 6), at.y)
	_top.draw_string_outline(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, s, 10, Color(0.04, 0.04, 0.1, c.a))
	_top.draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, s, c)

func round_size() -> float:
	return minf(size.x * 0.085, 52.0)

func light_at() -> Vector2:
	return Vector2(size.x - round_size() * 1.25, size.y - round_size() * 1.3 - 24.0)

func potion_at() -> Vector2:
	return light_at() - Vector2(round_size() * 2.3, 0)

func _round(at: Vector2, art: Texture2D, ring: float, c: Color, on := true) -> void:
	var r := round_size()
	_top.draw_circle(at, r, Color(0.06, 0.07, 0.15, 0.88))
	_top.draw_arc(at, r, -PI * 0.5, -PI * 0.5 + TAU * clampf(ring, 0.0, 1.0), 48, c, 7.0, true)
	_top.draw_texture_rect(art, Rect2(at - Vector2(r, r) * 0.68, Vector2(r, r) * 1.36), false, Color(1, 1, 1, 1.0 if on else 0.35))

func _draw_top() -> void:
	var calm := 1.0 if BT.motion() else 0.0
	if game.mode == DungeonGame.DOORS:
		for i in 3:
			var p := gate_at(i)
			var sees := game.sees(i)
			var kind: String = game.doors[i].kind
			var r := minf(size.x * 0.098, 58.0) * (1.0 + 0.05 * sin(_time * 4.0 + i * 1.3) * calm)
			_top.draw_circle(p, r, Color(0.06, 0.07, 0.15, 0.82))
			_top.draw_arc(p, r, 0, TAU, 40, Color("ffcf70"), 4.0, true)
			if not sees:
				_word(p + Vector2(0, r * 0.42), "?", int(r * 1.1), Color("ffe3a6"))
			else:
				var art: Texture2D = _thing[DOOR_ART[kind]] if DOOR_ART.has(kind) else _who[game.region().boss if kind == "boss" else game.region().foes[0 if kind == "foe" else 1]]
				_top.draw_texture_rect(art, Rect2(p - Vector2(r, r) * 0.74, Vector2(r, r) * 1.48), false)
			_word(p + Vector2(0, r + 27), BT.t("door." + (kind if sees else "unknown")) if sees else "", 23)
	if game.mode == DungeonGame.FIGHT:
		var w := minf(foe_size() * 0.9, size.x * 0.42)
		var p := Vector2(clampf(foe_at().x, w * 0.5 + 8, size.x - w * 0.5 - 8), maxf(ground() - foe_size() * (1.2 if game.foe.who in ["bat", "moth", "wisp", "shadow"] else 1.06), size.y * 0.25))
		_word(p - Vector2(0, 12), BT.t("foe." + game.foe.who), 27 if game.foe.boss else 23, Color("ffb9a8") if game.foe.boss else Color.WHITE)
		_bar(p - Vector2(w * 0.5, 0), w, _foe_now, Color("e5553d"), 18 if game.foe.boss else 13)
	if not in_camp():
		var w := size.x * 0.42
		_bar(Vector2(18, size.y - 78), w, _hp_now, Color("58c46a") if _hp_now > 0.35 else Color("ef5b45"), 24)
		_word(Vector2(18 + w * 0.5, size.y - 59), "%s / %s" % [BTNumber.short(ceilf(game.hp)), BTNumber.short(ceilf(game.max_hp()))], 20)
		_round(light_at(), _thing.lantern, game.oil / game.max_oil(), [Color("7f93d8"), Color("ffb13d"), Color("fff2a0")][game.shine()])
		_word(light_at() - Vector2(0, round_size() + 10), BT.t("light.%d" % game.shine()), 22)
		_round(potion_at(), _thing.potion, 1.0 if game.potions else 0.0, Color("ff6a7c"), game.potions > 0)
		_word(potion_at() + Vector2(round_size() * 0.7, round_size() * 0.9), str(game.potions), 26)
	for b in _bits:
		_top.draw_circle(b.p, b.s * (1.0 - b.t / 0.8), Color(b.c, 1.0 - b.t / 0.8))
	for f in _float:
		_word(f.p - Vector2(0, f.t * 80.0), f.text, int(f.s * (1.0 + 0.5 * maxf(0.15 - f.t, 0.0) * 6.0)), Color(f.c, clampf((1.0 - f.t) * 3.0, 0.0, 1.0)))
	# A short blink of darkness between two rooms.
	if game.mode == DungeonGame.WALK:
		var u := clampf(game.time * game.haste() / float(game.cfg.walk), 0.0, 1.0)
		_top.draw_rect(Rect2(Vector2.ZERO, size), Color(0.01, 0.01, 0.04, clampf(1.0 - absf(u - 0.62) * 7.0, 0.0, 1.0)))

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		touch(event.position)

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
			if absf(at.x - gate_at(i).x) < absf(at.x - gate_at(best).x):
				best = i
		door_pressed.emit(best)
	elif game.mode == DungeonGame.FIGHT:
		struck.emit()
