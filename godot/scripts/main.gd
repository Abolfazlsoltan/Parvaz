extends Node2D

# Parvaz 1.6 — playable, asset-free mobile aircraft game.
# All visuals are drawn in Godot so the main scene never depends on missing assets.

const BG := Color("#07101f")
const SKY_TOP := Color("#09172d")
const SKY_BOTTOM := Color("#142b45")
const PLAYER_COLOR := Color("#5ce1ff")
const ENEMY_COLOR := Color("#ff6b7a")
const BULLET_COLOR := Color("#ffe28a")
const MAX_ENEMIES := 18

var screen_size := Vector2(540, 960)
var state := "menu"
var player_pos := Vector2.ZERO
var player_target := Vector2.ZERO
var player_radius := 22.0
var player_hp := 3
var score := 0
var best_score := 0
var mission_time := 0.0
var spawn_timer := 0.0
var shoot_timer := 0.0
var dash_timer := 0.0
var dash_cooldown := 0.0
var invulnerable_timer := 0.0
var shake := 0.0
var stars: Array[Vector3] = []
var enemies: Array[Dictionary] = []
var bullets: Array[Dictionary] = []
var enemy_bullets: Array[Dictionary] = []
var particles: Array[Dictionary] = []
var touch_active := false
var paused_before := false

var layer: CanvasLayer
var ui_root: Control
var menu_panel: Panel
var hud: Control
var title_label: Label
var score_label: Label
var hp_label: Label
var time_label: Label
var hint_label: Label
var main_button: Button
var secondary_button: Button
var pause_button: Button
var dash_button: Button
var pause_panel: Panel
var pause_resume_button: Button
var pause_menu_button: Button

func _ready() -> void:
	randomize()
	screen_size = get_viewport_rect().size
	if screen_size.x < 100.0 or screen_size.y < 100.0:
		screen_size = Vector2(540, 960)
	_make_stars()
	_build_ui()
	_show_menu()
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_SIZE_CHANGED:
		call_deferred("_on_viewport_resized")

func _on_viewport_resized() -> void:
	screen_size = get_viewport_rect().size
	_layout_ui()
	queue_redraw()

func _make_stars() -> void:
	stars.clear()
	for i in range(90):
		stars.append(Vector3(randf_range(0, screen_size.x), randf_range(0, screen_size.y), randf_range(0.35, 1.0)))

func _build_ui() -> void:
	layer = CanvasLayer.new()
	add_child(layer)
	ui_root = Control.new()
	ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_PASS
	layer.add_child(ui_root)

	menu_panel = Panel.new()
	menu_panel.add_theme_stylebox_override("panel", _panel_style(Color("#101e35"), Color("#2a5477")))
	ui_root.add_child(menu_panel)

	title_label = Label.new()
	title_label.text = "PARVAZ"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 42)
	title_label.add_theme_color_override("font_color", Color("#7eeaff"))
	menu_panel.add_child(title_label)

	hint_label = Label.new()
	hint_label.text = "ARCADE FLIGHT"
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.add_theme_font_size_override("font_size", 17)
	hint_label.add_theme_color_override("font_color", Color("#c4d7ed"))
	menu_panel.add_child(hint_label)

	main_button = _make_button("START FLIGHT", Color("#167eaa"))
	main_button.pressed.connect(_start_game)
	menu_panel.add_child(main_button)

	secondary_button = _make_button("HOW TO PLAY", Color("#263d59"))
	secondary_button.pressed.connect(_on_secondary_pressed)
	menu_panel.add_child(secondary_button)

	hud = Control.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_PASS
	ui_root.add_child(hud)

	score_label = _make_label("SCORE  0", 22, HORIZONTAL_ALIGNMENT_LEFT)
	hud.add_child(score_label)
	hp_label = _make_label("HULL  ♥♥♥", 20, HORIZONTAL_ALIGNMENT_LEFT)
	hud.add_child(hp_label)
	time_label = _make_label("00:00", 18, HORIZONTAL_ALIGNMENT_CENTER)
	hud.add_child(time_label)

	pause_button = _make_button("Ⅱ", Color("#233a56"))
	pause_button.pressed.connect(_pause_game)
	hud.add_child(pause_button)

	dash_button = _make_button("DASH", Color("#166c9c"))
	dash_button.pressed.connect(_dash)
	hud.add_child(dash_button)

	pause_panel = Panel.new()
	pause_panel.add_theme_stylebox_override("panel", _panel_style(Color("#101e35"), Color("#2a5477")))
	ui_root.add_child(pause_panel)

	var pause_title := _make_label("PAUSED", 32, HORIZONTAL_ALIGNMENT_CENTER)
	pause_panel.add_child(pause_title)
	pause_resume_button = _make_button("RESUME", Color("#167eaa"))
	pause_resume_button.pressed.connect(_resume_game)
	pause_panel.add_child(pause_resume_button)
	pause_menu_button = _make_button("MAIN MENU", Color("#263d59"))
	pause_menu_button.pressed.connect(_show_menu)
	pause_panel.add_child(pause_menu_button)

	_layout_ui()

func _panel_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(24)
	style.content_margin_left = 22
	style.content_margin_right = 22
	style.content_margin_top = 18
	style.content_margin_bottom = 18
	return style

func _make_button(text_value: String, color_value: Color) -> Button:
	var button := Button.new()
	button.text = text_value
	button.add_theme_font_size_override("font_size", 20)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color("#d7f7ff"))
	var normal := StyleBoxFlat.new()
	normal.bg_color = color_value
	normal.set_corner_radius_all(14)
	normal.content_margin_top = 12
	normal.content_margin_bottom = 12
	normal.content_margin_left = 14
	normal.content_margin_right = 14
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate()
	hover.bg_color = color_value.lightened(0.12)
	button.add_theme_stylebox_override("hover", hover)
	var pressed := normal.duplicate()
	pressed.bg_color = color_value.darkened(0.15)
	button.add_theme_stylebox_override("pressed", pressed)
	button.focus_mode = Control.FOCUS_NONE
	return button

func _make_label(text_value: String, font_size: int, alignment: int) -> Label:
	var label := Label.new()
	label.text = text_value
	label.horizontal_alignment = alignment
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("#e8f4ff"))
	label.add_theme_color_override("font_shadow_color", Color("#050a12"))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 2)
	return label

func _layout_ui() -> void:
	if not is_instance_valid(ui_root):
		return
	var w := screen_size.x
	var h := screen_size.y
	menu_panel.position = Vector2(w * 0.08, h * 0.27)
	menu_panel.size = Vector2(w * 0.84, h * 0.46)
	title_label.position = Vector2(0, 32)
	title_label.size = Vector2(menu_panel.size.x - 44, 64)
	hint_label.position = Vector2(0, 104)
	hint_label.size = Vector2(menu_panel.size.x - 44, 36)
	main_button.position = Vector2(18, 166)
	main_button.size = Vector2(menu_panel.size.x - 80, 62)
	secondary_button.position = Vector2(18, 244)
	secondary_button.size = Vector2(menu_panel.size.x - 80, 56)

	score_label.position = Vector2(18, 16)
	score_label.size = Vector2(w * 0.48, 34)
	hp_label.position = Vector2(18, 50)
	hp_label.size = Vector2(w * 0.55, 32)
	time_label.position = Vector2(w * 0.38, 18)
	time_label.size = Vector2(w * 0.24, 30)
	pause_button.position = Vector2(w - 76, 16)
	pause_button.size = Vector2(58, 52)
	dash_button.position = Vector2(w - 138, h - 128)
	dash_button.size = Vector2(112, 62)

	pause_panel.position = Vector2(w * 0.12, h * 0.34)
	pause_panel.size = Vector2(w * 0.76, h * 0.32)
	var children := pause_panel.get_children()
	if children.size() >= 3:
		children[0].position = Vector2(0, 24)
		children[0].size = Vector2(pause_panel.size.x - 44, 54)
		pause_resume_button.position = Vector2(18, 100)
		pause_resume_button.size = Vector2(pause_panel.size.x - 80, 56)
		pause_menu_button.position = Vector2(18, 170)
		pause_menu_button.size = Vector2(pause_panel.size.x - 80, 52)

func _show_menu() -> void:
	state = "menu"
	title_label.text = "PARVAZ"
	hint_label.text = "ARCADE FLIGHT"
	main_button.text = "START FLIGHT"
	secondary_button.text = "HOW TO PLAY"
	secondary_button.disabled = false
	menu_panel.visible = true
	hud.visible = false
	pause_panel.visible = false
	queue_redraw()

func _show_instructions() -> void:
	title_label.text = "HOW TO PLAY"
	hint_label.text = "Drag to steer • Auto fire • Dash to evade"
	main_button.text = "START FLIGHT"
	secondary_button.text = "BACK"
	secondary_button.disabled = false

func _on_secondary_pressed() -> void:
	if state == "over" or title_label.text == "HOW TO PLAY":
		_show_menu()
	else:
		_show_instructions()

func _start_game() -> void:
	state = "playing"
	menu_panel.visible = false
	hud.visible = true
	pause_panel.visible = false
	score = 0
	player_hp = 3
	mission_time = 0.0
	spawn_timer = 0.5
	shoot_timer = 0.0
	dash_timer = 0.0
	dash_cooldown = 0.0
	invulnerable_timer = 1.2
	enemies.clear()
	bullets.clear()
	enemy_bullets.clear()
	particles.clear()
	player_pos = Vector2(screen_size.x * 0.5, screen_size.y * 0.78)
	player_target = player_pos
	_update_hud()
	queue_redraw()

func _pause_game() -> void:
	if state != "playing":
		return
	state = "paused"
	pause_panel.visible = true

func _resume_game() -> void:
	if state == "paused":
		state = "playing"
		pause_panel.visible = false

func _dash() -> void:
	if state != "playing" or dash_cooldown > 0.0:
		return
	dash_timer = 0.22
	dash_cooldown = 2.2
	invulnerable_timer = maxf(invulnerable_timer, 0.28)
	var direction := player_target - player_pos
	if direction.length() < 12.0:
		direction = Vector2.UP
	player_pos += direction.normalized() * 110.0
	player_pos.x = clampf(player_pos.x, 34.0, screen_size.x - 34.0)
	player_pos.y = clampf(player_pos.y, 100.0, screen_size.y - 42.0)
	_emit_particles(player_pos, PLAYER_COLOR, 14)
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if state != "playing":
		return
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			touch_active = true
			player_target = touch.position
		else:
			touch_active = false
	elif event is InputEventScreenDrag:
		player_target = (event as InputEventScreenDrag).position
	elif event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.button_index == MOUSE_BUTTON_LEFT:
			touch_active = mouse.pressed
			if mouse.pressed:
				player_target = mouse.position
	elif event is InputEventMouseMotion and touch_active:
		player_target = (event as InputEventMouseMotion).position
	elif event is InputEventKey and event.pressed:
		var key := event as InputEventKey
		if key.keycode == KEY_SPACE:
			_dash()
		elif key.keycode == KEY_ESCAPE:
			_pause_game()

func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	_update_stars(delta)
	if state == "playing":
		mission_time += delta
		spawn_timer -= delta
		shoot_timer -= delta
		dash_cooldown = maxf(0.0, dash_cooldown - delta)
		dash_timer = maxf(0.0, dash_timer - delta)
		invulnerable_timer = maxf(0.0, invulnerable_timer - delta)
		shake = maxf(0.0, shake - delta * 24.0)

		var movement := player_target - player_pos
		player_pos += movement * minf(1.0, delta * 8.5)
		player_pos.x = clampf(player_pos.x, 30.0, screen_size.x - 30.0)
		player_pos.y = clampf(player_pos.y, 96.0, screen_size.y - 42.0)

		if shoot_timer <= 0.0:
			shoot_timer = 0.20
			_fire_player_bullet()

		if spawn_timer <= 0.0 and enemies.size() < MAX_ENEMIES:
			spawn_timer = maxf(0.38, 1.15 - mission_time * 0.008)
			_spawn_enemy()

		_update_bullets(delta)
		_update_enemy_bullets(delta)
		_update_enemies(delta)
		_update_particles(delta)
		_check_collisions()
		_update_hud()
	elif state == "menu":
		mission_time += delta * 0.25
		player_pos = Vector2(screen_size.x * 0.5 + sin(mission_time * 1.2) * 26.0, screen_size.y * 0.68)
	_update_stars(delta)
	queue_redraw()

func _update_stars(delta: float) -> void:
	for i in range(stars.size()):
		var star: Vector3 = stars[i]
		star.y += (100.0 + star.z * 250.0) * delta
		if star.y > screen_size.y + 4.0:
			star.y = -4.0
			star.x = randf_range(0.0, screen_size.x)
		stars[i] = star

func _fire_player_bullet() -> void:
	bullets.append({"p": player_pos + Vector2(0, -26), "v": Vector2(0, -680), "r": 5.0, "damage": 1})
	if score > 100:
		bullets.append({"p": player_pos + Vector2(-13, -16), "v": Vector2(-28, -640), "r": 4.0, "damage": 1})
		bullets.append({"p": player_pos + Vector2(13, -16), "v": Vector2(28, -640), "r": 4.0, "damage": 1})

func _spawn_enemy() -> void:
	var hp := 1
	var kind := "scout"
	if mission_time > 22.0 and randf() < 0.28:
		kind = "heavy"
		hp = 3
	var x := randf_range(42.0, screen_size.x - 42.0)
	var speed := randf_range(115.0, 190.0) + mission_time * 1.5
	enemies.append({"p": Vector2(x, -50), "v": Vector2(randf_range(-32.0, 32.0), speed), "hp": hp, "max_hp": hp, "r": 22.0 if hp == 1 else 30.0, "phase": randf() * TAU, "kind": kind, "fire": randf_range(1.0, 2.8)})

func _update_bullets(delta: float) -> void:
	for i in range(bullets.size() - 1, -1, -1):
		var b: Dictionary = bullets[i]
		b.p += b.v * delta
		if b.p.y < -30.0 or b.p.x < -30.0 or b.p.x > screen_size.x + 30.0:
			bullets.remove_at(i)
		else:
			bullets[i] = b

func _update_enemy_bullets(delta: float) -> void:
	for i in range(enemy_bullets.size() - 1, -1, -1):
		var b: Dictionary = enemy_bullets[i]
		b.p += b.v * delta
		if b.p.y > screen_size.y + 30.0 or b.p.x < -30.0 or b.p.x > screen_size.x + 30.0:
			enemy_bullets.remove_at(i)
		else:
			enemy_bullets[i] = b

func _update_enemies(delta: float) -> void:
	for i in range(enemies.size() - 1, -1, -1):
		var e: Dictionary = enemies[i]
		e.phase += delta * 1.8
		e.p += e.v * delta
		e.p.x += sin(e.phase) * 45.0 * delta
		e.fire -= delta
		if e.fire <= 0.0 and e.p.y > 50.0 and e.p.y < screen_size.y * 0.62:
			e.fire = randf_range(1.7, 3.2)
			var direction: Vector2 = (player_pos - e.p).normalized()
			enemy_bullets.append({"p": e.p + Vector2(0, 18), "v": direction * (210.0 + mission_time * 1.2), "r": 7.0})
		if e.p.y > screen_size.y + 60.0:
			enemies.remove_at(i)
			score += 1
		else:
			enemies[i] = e

func _update_particles(delta: float) -> void:
	for i in range(particles.size() - 1, -1, -1):
		var p: Dictionary = particles[i]
		p.p += p.v * delta
		p.life -= delta
		if p.life <= 0.0:
			particles.remove_at(i)
		else:
			particles[i] = p

func _check_collisions() -> void:
	for bi in range(bullets.size() - 1, -1, -1):
		var b: Dictionary = bullets[bi]
		var hit := false
		for ei in range(enemies.size() - 1, -1, -1):
			var e: Dictionary = enemies[ei]
			if b.p.distance_to(e.p) < float(b.r) + float(e.r):
				e.hp -= int(b.damage)
				bullets.remove_at(bi)
				hit = true
				_emit_particles(b.p, BULLET_COLOR, 3)
				if e.hp <= 0:
					score += 12 if e.kind == "scout" else 30
					_emit_particles(e.p, ENEMY_COLOR, 18)
					enemies.remove_at(ei)
				else:
					enemies[ei] = e
				break
		if hit:
			continue

	if invulnerable_timer <= 0.0:
		for ei in range(enemies.size() - 1, -1, -1):
			var e: Dictionary = enemies[ei]
			if player_pos.distance_to(e.p) < player_radius + float(e.r) * 0.72:
				enemies.remove_at(ei)
				_damage_player()
				break
		for bi in range(enemy_bullets.size() - 1, -1, -1):
			var b: Dictionary = enemy_bullets[bi]
			if player_pos.distance_to(b.p) < player_radius + float(b.r):
				enemy_bullets.remove_at(bi)
				_damage_player()
				break

func _damage_player() -> void:
	player_hp -= 1
	invulnerable_timer = 1.35
	shake = 8.0
	_emit_particles(player_pos, Color("#ff657e"), 24)
	if player_hp <= 0:
		best_score = maxi(best_score, score)
		state = "over"
		menu_panel.visible = true
		hud.visible = false
		pause_panel.visible = false
		title_label.text = "FLIGHT ENDED"
		hint_label.text = "SCORE  %d     BEST  %d" % [score, best_score]
		main_button.text = "FLY AGAIN"
		secondary_button.text = "MAIN MENU"
		secondary_button.disabled = false
		_layout_ui()

func _emit_particles(pos: Vector2, color_value: Color, count: int) -> void:
	for i in range(count):
		var angle := randf() * TAU
		var speed := randf_range(40.0, 250.0)
		particles.append({"p": pos, "v": Vector2(cos(angle), sin(angle)) * speed, "life": randf_range(0.18, 0.55), "max": 0.55, "c": color_value, "r": randf_range(2.0, 5.0)})

func _update_hud() -> void:
	score_label.text = "SCORE  %06d" % score
	hp_label.text = "HULL  " + "♥".repeat(maxi(0, player_hp))
	var seconds := int(mission_time)
	time_label.text = "%02d:%02d" % [seconds / 60, seconds % 60]
	dash_button.disabled = dash_cooldown > 0.0
	dash_button.text = "DASH" if dash_cooldown <= 0.0 else "%.1f" % dash_cooldown

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, screen_size), BG)
	draw_rect(Rect2(0, 0, screen_size.x, screen_size.y), SKY_TOP, false, 2.0)
	for star in stars:
		var pos := Vector2(star.x, star.y)
		var length := 3.0 + star.z * 8.0
		draw_line(pos, pos + Vector2(0, length), Color(0.62, 0.82, 1.0, 0.22 + star.z * 0.55), 1.0 + star.z * 1.3)
	_draw_nebula()
	if state == "menu":
		_draw_aircraft(player_pos, PLAYER_COLOR, 1.45)
	elif state == "playing" or state == "paused" or state == "over":
		for b in bullets:
			draw_rect(Rect2(b.p - Vector2(2.5, 9), Vector2(5, 18)), BULLET_COLOR)
			draw_circle(b.p, 4.0, Color("#fff4c2"))
		for b in enemy_bullets:
			draw_circle(b.p, float(b.r), Color("#ff7a91"))
			draw_circle(b.p, 3.0, Color("#ffd4dc"))
		for e in enemies:
			_draw_enemy(e)
		for p in particles:
			var alpha := clampf(float(p.life) / float(p.max), 0.0, 1.0)
			draw_circle(p.p, float(p.r) * alpha, Color(p.c, alpha))
		if invulnerable_timer <= 0.0 or int(invulnerable_timer * 18.0) % 2 == 0:
			_draw_aircraft(player_pos, PLAYER_COLOR, 1.0)
		if dash_cooldown > 0.0:
			var width := 1.0 - dash_cooldown / 2.2
			draw_arc(player_pos, 34.0 + width * 10.0, 0.0, TAU, 48, Color(0.25, 0.85, 1.0, 0.45), 2.0)

func _draw_nebula() -> void:
	for i in range(4):
		var x := screen_size.x * (0.18 + float(i) * 0.23) + sin(mission_time * 0.12 + i) * 35.0
		draw_circle(Vector2(x, screen_size.y * (0.24 + i * 0.16)), 95.0 + i * 12.0, Color(0.10, 0.25, 0.42, 0.045))

func _draw_aircraft(pos: Vector2, color_value: Color, scale_value: float) -> void:
	var s := scale_value
	var points := PackedVector2Array([
		pos + Vector2(0, -34) * s,
		pos + Vector2(10, -5) * s,
		pos + Vector2(29, 13) * s,
		pos + Vector2(28, 21) * s,
		pos + Vector2(6, 14) * s,
		pos + Vector2(5, 30) * s,
		pos + Vector2(14, 35) * s,
		pos + Vector2(0, 32) * s,
		pos + Vector2(-14, 35) * s,
		pos + Vector2(-5, 30) * s,
		pos + Vector2(-6, 14) * s,
		pos + Vector2(-28, 21) * s,
		pos + Vector2(-29, 13) * s,
		pos + Vector2(-10, -5) * s
	])
	draw_colored_polygon(points, color_value)
	draw_colored_polygon(PackedVector2Array([pos + Vector2(0, -25) * s, pos + Vector2(5, 6) * s, pos + Vector2(0, 12) * s, pos + Vector2(-5, 6) * s]), Color("#eafaff"))
	draw_circle(pos + Vector2(0, 3) * s, 5.0 * s, Color("#14324b"))
	draw_circle(pos + Vector2(0, 3) * s, 2.5 * s, Color("#a8f4ff"))
	draw_circle(pos + Vector2(0, 39) * s, 5.0 * s, Color(1.0, 0.45, 0.12, 0.8))

func _draw_enemy(e: Dictionary) -> void:
	var p: Vector2 = e.p
	var scale_value := 1.0 if e.kind == "scout" else 1.3
	var points := PackedVector2Array([
		p + Vector2(0, 29) * scale_value,
		p + Vector2(8, 2) * scale_value,
		p + Vector2(30, -14) * scale_value,
		p + Vector2(27, -22) * scale_value,
		p + Vector2(6, -13) * scale_value,
		p + Vector2(4, -28) * scale_value,
		p + Vector2(0, -24) * scale_value,
		p + Vector2(-4, -28) * scale_value,
		p + Vector2(-6, -13) * scale_value,
		p + Vector2(-27, -22) * scale_value,
		p + Vector2(-30, -14) * scale_value,
		p + Vector2(-8, 2) * scale_value
	])
	draw_colored_polygon(points, ENEMY_COLOR if e.kind == "scout" else Color("#ffad55"))
	draw_circle(p + Vector2(0, -8), 5.0 * scale_value, Color("#401b35"))
	if int(e.max_hp) > 1:
		draw_rect(Rect2(p + Vector2(-22, -38), Vector2(44, 5)), Color("#401b35"))
		draw_rect(Rect2(p + Vector2(-22, -38), Vector2(44.0 * float(e.hp) / float(e.max_hp), 5)), Color("#ffd16b"))
