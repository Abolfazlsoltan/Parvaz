extends RefCounted

static func _outline(canvas: Node2D, poly: PackedVector2Array, col: Color, width: float = 2.0) -> void:
	var closed := poly.duplicate()
	closed.append(closed[0])
	canvas.draw_polyline(closed, col, width, true)

static func _draw_afterburner(canvas: Node2D, pos: Vector2, r: float, flame_len: float, primary: Color, thrust: float) -> void:
	canvas.draw_circle(pos, r * 0.24, Color(1.0, 0.55, 0.18, 0.30 * thrust))
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(pos.x, pos.y - r * 0.19),
		Vector2(pos.x - flame_len, pos.y),
		Vector2(pos.x, pos.y + r * 0.19)
	]), Color(1.0, 0.42, 0.12, 0.92))
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(pos.x - 1.0, pos.y - r * 0.11),
		Vector2(pos.x - flame_len * 0.72, pos.y),
		Vector2(pos.x - 1.0, pos.y + r * 0.11)
	]), primary)
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(pos.x - 2.0, pos.y - r * 0.05),
		Vector2(pos.x - flame_len * 0.40, pos.y),
		Vector2(pos.x - 2.0, pos.y + r * 0.05)
	]), Color(1.0, 0.98, 0.92, 0.95))

static func _draw_canopy(canvas: Node2D, pts: PackedVector2Array, glass_col: Color) -> void:
	canvas.draw_colored_polygon(pts, glass_col)
	_outline(canvas, pts, Color(1.0, 1.0, 1.0, 0.55), 1.3)
	if pts.size() >= 3:
		canvas.draw_line(pts[0] * 0.7 + pts[2] * 0.3, pts[1] * 0.65 + pts[0] * 0.35, Color(1.0, 1.0, 1.0, 0.85), 1.6)

static func draw_player_ship(canvas: Node2D, cfg: Dictionary, player: Vector2, shake: Vector2, aim_angle: float, bank: float, velocity: Vector2, dash_time: float, dash_dir: Vector2, muzzle_flash: float, shield: bool, invuln: float, overdrive_time: float, cyan: Color) -> void:
	var r := float(cfg.size)
	var primary: Color = cfg.primary
	var secondary: Color = cfg.secondary
	var dark_hull := Color(secondary.r * 0.55, secondary.g * 0.55, secondary.b * 0.62, 1.0)
	var trim := Color(minf(1.0, primary.r + 0.25), minf(1.0, primary.g + 0.25), minf(1.0, primary.b + 0.25), 0.95)
	var t := Time.get_ticks_msec() / 1000.0
	var thrust := clampf(velocity.length() / 460.0, 0.30, 1.0)
	var flicker := 1.0 + 0.24 * sin(t * 28.0)
	var id := str(cfg.id)

	# Elevated drop shadow
	canvas.draw_set_transform(player + shake + Vector2(18.0, 26.0), aim_angle + PI / 2.0, Vector2.ONE)
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(0, -r * 1.32), Vector2(r * 0.95, r * 0.45), Vector2(0, r * 0.78), Vector2(-r * 0.95, r * 0.45)
	]), Color(0.01, 0.02, 0.06, 0.36))

	# Main aircraft transform with banking tilt
	var bank_scale_x := clampf(1.0 - absf(bank) * 0.14, 0.84, 1.0)
	canvas.draw_set_transform(player + shake, aim_angle + PI / 2.0 + bank * 0.16, Vector2(bank_scale_x, 1.0))

	# Engine nozzles & afterburners
	var engines: Array[float] = [-r * 0.28, r * 0.28]
	if id == "titan":
		engines = [-r * 0.42, 0.0, r * 0.42]
	elif id == "phantom":
		engines = [-r * 0.22, r * 0.22]
	elif id == "nova":
		engines = [-r * 0.34, r * 0.34]
	for side in engines:
		var flame_len := r * (1.45 if dash_time > 0.0 else 1.05) * flicker * thrust
		_draw_afterburner(canvas, Vector2(-r * 0.72, side), r, flame_len, primary, thrust)

	# Banking wingtip vapor trails
	if absf(bank) > 0.26:
		var vapor := Color(0.85, 0.95, 1.0, 0.22 + absf(bank) * 0.14)
		canvas.draw_line(Vector2(r * 0.95, r * 0.32), Vector2(r * 1.45, r * 0.62), vapor, 2.0)
		canvas.draw_line(Vector2(-r * 0.95, r * 0.32), Vector2(-r * 1.45, r * 0.62), vapor, 2.0)

	# 8 Distinct Aircraft Silhouettes
	match id:
		"interceptor":
			# SOLAR FALCON: Forward-swept wings + golden solar panels
			var main_wing := PackedVector2Array([
				Vector2(0, -r * 1.42), Vector2(r * 0.22, -r * 0.45), Vector2(r * 1.18, -r * 0.12),
				Vector2(r * 0.96, r * 0.38), Vector2(r * 0.32, r * 0.36), Vector2(r * 0.24, r * 0.82),
				Vector2(0, r * 0.66), Vector2(-r * 0.24, r * 0.82), Vector2(-r * 0.32, r * 0.36),
				Vector2(-r * 0.96, r * 0.38), Vector2(-r * 1.18, -r * 0.12), Vector2(-r * 0.22, -r * 0.45)
			])
			canvas.draw_colored_polygon(main_wing, secondary)
			for s in [-1.0, 1.0]:
				var solar := PackedVector2Array([
					Vector2(s * r * 0.32, -r * 0.22), Vector2(s * r * 1.02, -r * 0.05),
					Vector2(s * r * 0.86, r * 0.26), Vector2(s * r * 0.30, r * 0.18)
				])
				canvas.draw_colored_polygon(solar, Color(primary.r, primary.g, primary.b, 0.45))
				_outline(canvas, solar, trim, 1.4)
			var spine := PackedVector2Array([Vector2(0, -r * 1.35), Vector2(r * 0.18, r * 0.52), Vector2(0, r * 0.68), Vector2(-r * 0.18, r * 0.52)])
			canvas.draw_colored_polygon(spine, dark_hull)
			_outline(canvas, main_wing, primary, 2.2)
		"valkyrie":
			# VALKYRIE X: Wide swing-wing strike fighter + twin missile pods
			var v_wing := PackedVector2Array([
				Vector2(0, -r * 1.38), Vector2(r * 0.24, -r * 0.50), Vector2(r * 1.24, r * 0.18),
				Vector2(r * 1.08, r * 0.56), Vector2(r * 0.46, r * 0.42), Vector2(r * 0.34, r * 0.86),
				Vector2(0, r * 0.64), Vector2(-r * 0.34, r * 0.86), Vector2(-r * 0.46, r * 0.42),
				Vector2(-r * 1.08, r * 0.56), Vector2(-r * 1.24, r * 0.18), Vector2(-r * 0.24, -r * 0.50)
			])
			canvas.draw_colored_polygon(v_wing, secondary)
			for s in [-1.0, 1.0]:
				canvas.draw_rect(Rect2(s * r * 0.72 - r * 0.08, -r * 0.12, r * 0.16, r * 0.52), dark_hull)
				canvas.draw_circle(Vector2(s * r * 0.72, -r * 0.14), r * 0.10, primary)
				canvas.draw_line(Vector2(s * r * 0.26, -r * 0.42), Vector2(s * r * 0.96, r * 0.36), trim, 1.8)
			_outline(canvas, v_wing, primary, 2.2)
		"phantom":
			# VOID PHANTOM: Faceted stealth flying-wing + twin rail channels
			var stealth := PackedVector2Array([
				Vector2(0, -r * 1.44), Vector2(r * 0.44, -r * 0.52), Vector2(r * 1.28, r * 0.38),
				Vector2(r * 0.78, r * 0.66), Vector2(r * 0.36, r * 0.42), Vector2(0, r * 0.74),
				Vector2(-r * 0.36, r * 0.42), Vector2(-r * 0.78, r * 0.66), Vector2(-r * 1.28, r * 0.38),
				Vector2(-r * 0.44, -r * 0.52)
			])
			canvas.draw_colored_polygon(stealth, dark_hull)
			var inner_stealth := PackedVector2Array([
				Vector2(0, -r * 1.10), Vector2(r * 0.28, -r * 0.28), Vector2(r * 0.74, r * 0.32),
				Vector2(0, r * 0.46), Vector2(-r * 0.74, r * 0.32), Vector2(-r * 0.28, -r * 0.28)
			])
			canvas.draw_colored_polygon(inner_stealth, secondary)
			for s in [-1.0, 1.0]:
				canvas.draw_line(Vector2(s * r * 0.26, -r * 1.02), Vector2(s * r * 0.26, r * 0.48), trim, 2.4)
			_outline(canvas, stealth, primary, 2.4)
		"titan":
			# AEGIS TITAN: Heavy armored cruiser + 5 cannon mounts + reactor core
			var cruiser := PackedVector2Array([
				Vector2(0, -r * 1.28), Vector2(r * 0.38, -r * 0.78), Vector2(r * 0.52, -r * 0.28),
				Vector2(r * 1.22, r * 0.14), Vector2(r * 1.12, r * 0.62), Vector2(r * 0.56, r * 0.56),
				Vector2(r * 0.46, r * 0.84), Vector2(0, r * 0.72), Vector2(-r * 0.46, r * 0.84),
				Vector2(-r * 0.56, r * 0.56), Vector2(-r * 1.12, r * 0.62), Vector2(-r * 1.22, r * 0.14),
				Vector2(-r * 0.52, -r * 0.28), Vector2(-r * 0.38, -r * 0.78)
			])
			canvas.draw_colored_polygon(cruiser, secondary)
			var armor_plate := PackedVector2Array([
				Vector2(0, -r * 1.02), Vector2(r * 0.34, -r * 0.30), Vector2(r * 0.42, r * 0.48),
				Vector2(0, r * 0.60), Vector2(-r * 0.42, r * 0.48), Vector2(-r * 0.34, -r * 0.30)
			])
			canvas.draw_colored_polygon(armor_plate, dark_hull)
			_outline(canvas, armor_plate, trim, 1.6)
			for mx in [-0.76, -0.38, 0.0, 0.38, 0.76]:
				canvas.draw_line(Vector2(mx * r, -r * 0.20), Vector2(mx * r, -r * 0.62), Color.WHITE, 2.2)
				canvas.draw_circle(Vector2(mx * r, -r * 0.62), r * 0.07, primary)
			_outline(canvas, cruiser, primary, 2.5)
		"raptor":
			# RAPTOR X: Cranked-arrow delta + twin angled tail fins
			var raptor_hull := PackedVector2Array([
				Vector2(0, -r * 1.46), Vector2(r * 0.24, -r * 0.55), Vector2(r * 1.12, r * 0.25),
				Vector2(r * 0.94, r * 0.58), Vector2(r * 0.36, r * 0.42), Vector2(r * 0.42, r * 0.88),
				Vector2(r * 0.14, r * 0.68), Vector2(0, r * 0.76), Vector2(-r * 0.14, r * 0.68),
				Vector2(-r * 0.42, r * 0.88), Vector2(-r * 0.36, r * 0.42), Vector2(-r * 0.94, r * 0.58),
				Vector2(-r * 1.12, r * 0.25), Vector2(-r * 0.24, -r * 0.55)
			])
			canvas.draw_colored_polygon(raptor_hull, secondary)
			for s in [-1.0, 1.0]:
				canvas.draw_colored_polygon(PackedVector2Array([
					Vector2(s * r * 0.18, -r * 0.50), Vector2(s * r * 0.92, r * 0.28),
					Vector2(s * r * 0.42, r * 0.34)
				]), Color(primary.r, primary.g, primary.b, 0.38))
				canvas.draw_line(Vector2(s * r * 0.22, r * 0.25), Vector2(s * r * 0.38, r * 0.82), trim, 2.2)
			_outline(canvas, raptor_hull, primary, 2.2)
		"nova":
			# NOVA WARDEN: Ring-wing orbital interceptor + forward energy prongs
			canvas.draw_arc(Vector2(0, r * 0.08), r * 0.94, -PI * 0.88, -PI * 0.12, 28, secondary, 7.0)
			canvas.draw_arc(Vector2(0, r * 0.08), r * 0.94, -PI * 0.88, -PI * 0.12, 28, primary, 2.2)
			var nova_core := PackedVector2Array([
				Vector2(0, -r * 1.42), Vector2(r * 0.26, -r * 0.42), Vector2(r * 0.54, r * 0.15),
				Vector2(r * 0.34, r * 0.72), Vector2(0, r * 0.55), Vector2(-r * 0.34, r * 0.72),
				Vector2(-r * 0.54, r * 0.15), Vector2(-r * 0.26, -r * 0.42)
			])
			canvas.draw_colored_polygon(nova_core, dark_hull)
			for s in [-1.0, 1.0]:
				canvas.draw_line(Vector2(s * r * 0.46, -r * 0.18), Vector2(s * r * 0.46, -r * 1.05), primary, 2.6)
				canvas.draw_circle(Vector2(s * r * 0.46, -r * 1.06), r * 0.09, Color.WHITE)
			canvas.draw_circle(Vector2(0, r * 0.12), r * 0.22, Color(primary.r, primary.g, primary.b, 0.55 + 0.25 * sin(t * 9.0)))
			_outline(canvas, nova_core, primary, 2.2)
		"oracle":
			# ORACLE-7: Cybernetic dart + dorsal rotating radar disc
			var oracle_hull := PackedVector2Array([
				Vector2(0, -r * 1.48), Vector2(r * 0.20, -r * 0.55), Vector2(r * 1.15, r * 0.10),
				Vector2(r * 0.95, r * 0.46), Vector2(r * 0.30, r * 0.34), Vector2(0, r * 0.78),
				Vector2(-r * 0.30, r * 0.34), Vector2(-r * 0.95, r * 0.46), Vector2(-r * 1.15, r * 0.10),
				Vector2(-r * 0.20, -r * 0.55)
			])
			canvas.draw_colored_polygon(oracle_hull, secondary)
			canvas.draw_circle(Vector2(0, r * 0.18), r * 0.36, dark_hull)
			canvas.draw_arc(Vector2(0, r * 0.18), r * 0.36, t * 2.5, t * 2.5 + PI * 1.4, 24, primary, 2.2)
			canvas.draw_circle(Vector2(0, r * 0.18), r * 0.12, trim)
			_outline(canvas, oracle_hull, primary, 2.2)
		_:
			# VIPER MK-I: Supersonic twin-tail fighter with forward canards
			var viper_hull := PackedVector2Array([
				Vector2(0, -r * 1.42), Vector2(r * 0.18, -r * 0.78), Vector2(r * 0.46, -r * 0.52),
				Vector2(r * 0.24, -r * 0.32), Vector2(r * 1.12, r * 0.24), Vector2(r * 0.92, r * 0.54),
				Vector2(r * 0.34, r * 0.38), Vector2(r * 0.28, r * 0.82), Vector2(0, r * 0.62),
				Vector2(-r * 0.28, r * 0.82), Vector2(-r * 0.34, r * 0.38), Vector2(-r * 0.92, r * 0.54),
				Vector2(-r * 1.12, r * 0.24), Vector2(-r * 0.24, -r * 0.32), Vector2(-r * 0.46, -r * 0.52),
				Vector2(-r * 0.18, -r * 0.78)
			])
			canvas.draw_colored_polygon(viper_hull, secondary)
			var viper_stripe := PackedVector2Array([
				Vector2(0, -r * 1.18), Vector2(r * 0.18, -r * 0.25), Vector2(r * 0.14, r * 0.55),
				Vector2(0, r * 0.62), Vector2(-r * 0.14, r * 0.55), Vector2(-r * 0.18, -r * 0.25)
			])
			canvas.draw_colored_polygon(viper_stripe, dark_hull)
			for s in [-1.0, 1.0]:
				canvas.draw_line(Vector2(s * r * 0.35, -r * 0.10), Vector2(s * r * 0.35, -r * 0.65), trim, 2.0)
				canvas.draw_line(Vector2(s * r * 0.92, r * 0.26), Vector2(s * r * 0.42, r * 0.08), Color(0.75, 0.98, 1.0, 0.7), 1.6)
			_outline(canvas, viper_hull, primary, 2.2)

	# Sleek armored glass canopy + nose strobe + nav lights
	_draw_canopy(canvas, PackedVector2Array([
		Vector2(0, -r * 0.82), Vector2(r * 0.17, -r * 0.22),
		Vector2(0, r * 0.06), Vector2(-r * 0.17, -r * 0.22)
	]), Color(0.68, 0.96, 1.0, 0.92))

	var blink := 1.0 if int(t * 1000.0) % 700 < 180 else 0.35
	canvas.draw_circle(Vector2(-r * 0.88, r * 0.34), maxf(2.0, r * 0.09), Color(1.0, 0.22, 0.3, blink))
	canvas.draw_circle(Vector2(r * 0.88, r * 0.34), maxf(2.0, r * 0.09), Color(0.25, 1.0, 0.55, blink))

	if muzzle_flash > 0.0:
		var flash_strength := clampf(muzzle_flash / 0.07, 0.0, 1.0)
		var flash_radius := r * 0.24 * float(cfg.damage)
		canvas.draw_circle(Vector2(0, -r * 1.44), flash_radius * 1.8, Color(1.0, 0.72, 0.35, 0.24 * flash_strength))
		canvas.draw_circle(Vector2(0, -r * 1.44), flash_radius, Color(1.0, 0.96, 0.72, 0.78 * flash_strength))

	canvas.draw_set_transform(shake, 0.0, Vector2.ONE)
	if shield:
		var shield_r := r * 1.68 + 2.5 * sin(t * 9.0)
		canvas.draw_arc(player, shield_r, 0.0, TAU, 48, cyan, 2.2)
		canvas.draw_arc(player, shield_r + 4.0, 0.0, TAU, 48, Color(0.14, 0.51, 0.71, 0.6), 1.2)
	if invuln > 0.0 and int(invuln * 12.0) % 2 == 0:
		canvas.draw_arc(player, r + 8.0, 0.0, TAU, 32, Color(1.0, 1.0, 1.0, 0.65), 2.0)
	if overdrive_time > 0.0:
		canvas.draw_arc(player, r + 12.0, 0.0, TAU, 40, Color(primary, 0.45 + 0.2 * sin(t * 8.0)), 2.2)
	if dash_time > 0.0:
		canvas.draw_line(player, player - dash_dir * 48.0, Color(primary, 0.62), r * 0.72)

static func draw_enemy_ship(canvas: Node2D, enemy: Dictionary, spec: Dictionary, player_pos: Vector2, shake: Vector2, world_time: float, boss_accent: Color) -> void:
	var kind := str(enemy.kind)
	var col: Color = Color.WHITE if float(enemy.flash) > 0.0 else (boss_accent if kind == "boss" else spec.color)
	if kind == "boss" and enemy.get("boss_dying", false):
		col = Color(1.0, 0.35, 0.42, 0.35 + 0.65 * absf(sin(float(enemy.boss_death_timer) * 18.0)))
	var r := float(enemy.r)
	var t := Time.get_ticks_msec() / 1000.0
	var hp_frac := clampf(float(enemy.hp) / float(maxi(1, int(enemy.max_hp))), 0.0, 1.0)
	var critical: bool = kind == "boss" and hp_frac < 0.45
	if critical and float(enemy.flash) <= 0.0:
		col = Color(1.0, 0.22, 0.30)
	var hull_angle := float(enemy.aim)
	if kind == "gunship":
		hull_angle = float(enemy.get("hull_angle", PI / 2.0))

	# Sniper targeting laser before transform
	if kind == "sniper" and float(enemy.shoot_cd) < 0.85 and float(enemy.shoot_cd) > 0.05:
		var pulse := 0.35 + 0.45 * absf(sin(t * 24.0))
		canvas.draw_set_transform(shake, 0.0, Vector2.ONE)
		var dir: Vector2 = (player_pos - Vector2(enemy.pos)).normalized()
		canvas.draw_line(enemy.pos, enemy.pos + dir * 680.0, Color(1.0, 0.22, 0.28, pulse), 1.6)

	canvas.draw_set_transform(Vector2(enemy.pos) + shake + Vector2(14.0, 20.0), hull_angle + PI / 2.0, Vector2.ONE)
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(0, -r), Vector2(r * 0.72, r * 0.45), Vector2(0, r * 0.65), Vector2(-r * 0.72, r * 0.45)
	]), Color(0.01, 0.02, 0.07, 0.40))

	canvas.draw_set_transform(Vector2(enemy.pos) + shake, hull_angle + PI / 2.0, Vector2.ONE)
	var flame_len := r * (0.70 + 0.24 * sin(t * 18.0 + float(enemy.uid)))

	match kind:
		"scout":
			_draw_afterburner(canvas, Vector2(-r * 0.72, 0.0), r * 0.85, flame_len, col, 0.85)
			var s_hull := PackedVector2Array([
				Vector2(0, -r * 1.15), Vector2(r * 0.32, -r * 0.45), Vector2(r * 0.92, -r * 0.08),
				Vector2(r * 0.72, r * 0.68), Vector2(r * 0.25, r * 0.44), Vector2(0, r * 0.62),
				Vector2(-r * 0.25, r * 0.44), Vector2(-r * 0.72, r * 0.68), Vector2(-r * 0.92, -r * 0.08),
				Vector2(-r * 0.32, -r * 0.45)
			])
			canvas.draw_colored_polygon(s_hull, Color(0.20, 0.06, 0.14))
			_outline(canvas, s_hull, col, 2.4)
			canvas.draw_circle(Vector2(0, -r * 0.15), r * 0.22, Color(1.0, 0.80, 0.88))
		"interceptor":
			for side in [-1.0, 1.0]:
				_draw_afterburner(canvas, Vector2(-r * 0.62, side * r * 0.24), r * 0.75, flame_len * 1.3, col, 0.95)
			var i_hull := PackedVector2Array([
				Vector2(0, -r * 1.32), Vector2(r * 0.26, -r * 0.25), Vector2(r * 1.05, r * 0.48),
				Vector2(r * 0.55, r * 0.36), Vector2(0, r * 0.78), Vector2(-r * 0.55, r * 0.36),
				Vector2(-r * 1.05, r * 0.48), Vector2(-r * 0.26, -r * 0.25)
			])
			canvas.draw_colored_polygon(i_hull, Color(0.22, 0.15, 0.04))
			_outline(canvas, i_hull, col, 2.4)
			_draw_canopy(canvas, PackedVector2Array([Vector2(0, -r * 0.65), Vector2(r * 0.15, -r * 0.12), Vector2(0, r * 0.1), Vector2(-r * 0.15, -r * 0.12)]), Color(1.0, 0.86, 0.45))
		"gunship":
			for side in [-1.0, 1.0]:
				_draw_afterburner(canvas, Vector2(-r * 0.75, side * r * 0.44), r * 0.8, flame_len, col, 0.8)
			var g_hull := PackedVector2Array([
				Vector2(0, -r * 1.05), Vector2(r * 0.48, -r * 0.50), Vector2(r * 1.24, r * 0.22),
				Vector2(r * 0.88, r * 0.82), Vector2(0, r * 0.65), Vector2(-r * 0.88, r * 0.82),
				Vector2(-r * 1.24, r * 0.22), Vector2(-r * 0.48, -r * 0.50)
			])
			canvas.draw_colored_polygon(g_hull, Color(0.11, 0.15, 0.30))
			_outline(canvas, g_hull, col, 2.8)
			var track: Vector2 = (player_pos - Vector2(enemy.pos)).normalized()
			for side in [-1.0, 1.0]:
				var mount := Vector2(r * 0.10, side * r * 0.58)
				canvas.draw_circle(mount, r * 0.23, Color(0.08, 0.06, 0.16))
				canvas.draw_arc(mount, r * 0.23, 0.0, TAU, 20, col, 2.0)
				canvas.draw_line(mount, mount + track * r * 0.52, Color.WHITE, 2.8)
		"swarmer":
			var sw := PackedVector2Array([
				Vector2(0, -r * 1.28), Vector2(r * 0.85, r * 0.48), Vector2(0, r * 0.18), Vector2(-r * 0.85, r * 0.48)
			])
			canvas.draw_colored_polygon(sw, Color(0.16, 0.05, 0.26))
			_outline(canvas, sw, col, 2.2)
			canvas.draw_circle(Vector2(0, -r * 0.18), r * 0.20, Color.WHITE)
		"sniper":
			var sn := PackedVector2Array([
				Vector2(0, -r * 1.38), Vector2(r * 0.42, -r * 0.18), Vector2(r * 0.96, r * 0.10),
				Vector2(r * 0.36, r * 0.56), Vector2(0, r * 1.08), Vector2(-r * 0.36, r * 0.56),
				Vector2(-r * 0.96, r * 0.10), Vector2(-r * 0.42, -r * 0.18)
			])
			canvas.draw_colored_polygon(sn, Color(0.05, 0.16, 0.10))
			_outline(canvas, sn, col, 2.4)
			canvas.draw_line(Vector2(0, -r * 1.75), Vector2(0, r * 0.28), col, 2.0)
			canvas.draw_arc(Vector2(0, r * 0.28), r * 0.24, 0.0, TAU, 16, col, 1.6)
		"kamikaze":
			_draw_afterburner(canvas, Vector2(-r * 0.65, 0.0), r * 0.95, flame_len * 1.5, Color(1.0, 0.55, 0.1), 1.0)
			var km := PackedVector2Array([
				Vector2(0, -r * 1.32), Vector2(r * 0.74, r * 0.58), Vector2(0, r * 0.26), Vector2(-r * 0.74, r * 0.58)
			])
			canvas.draw_colored_polygon(km, Color(0.26, 0.08, 0.02))
			_outline(canvas, km, col, 2.5)
			canvas.draw_circle(Vector2(0, -r * 0.45), r * 0.22, Color(1.0, 0.85, 0.3))
		"shielder":
			var hex := PackedVector2Array()
			for i in range(6):
				hex.append(Vector2(cos(float(i) * TAU / 6.0), sin(float(i) * TAU / 6.0)) * r)
			canvas.draw_colored_polygon(hex, Color(0.05, 0.16, 0.24))
			_outline(canvas, hex, col, 2.6)
			canvas.draw_circle(Vector2.ZERO, r * 0.34, col)
			var sf := clampf(float(enemy.get("shield_hp", 0.0)) / 4.0, 0.0, 1.0)
			if sf > 0.0:
				canvas.draw_arc(Vector2.ZERO, r + 6.5, 0.0, TAU * sf, 28, Color(0.35, 0.90, 1.0, 0.82), 2.8)
		"splitter":
			var sp := PackedVector2Array()
			for i in range(6):
				sp.append(Vector2(cos(float(i) * TAU / 6.0), sin(float(i) * TAU / 6.0)) * r)
			canvas.draw_colored_polygon(sp, Color(0.20, 0.05, 0.16))
			_outline(canvas, sp, col, 2.5)
			for side in [-1.0, 1.0]:
				canvas.draw_circle(Vector2(side * r * 0.38, 0.0), r * 0.22, Color(1.0, 0.75, 0.92))
		"boss":
			for side in [-1.0, 1.0]:
				_draw_afterburner(canvas, Vector2(-r * 0.84, side * r * 0.82), r * 0.58, flame_len * 1.1, col, 1.0)
			var b_hull := PackedVector2Array([
				Vector2(0, -r * 1.48), Vector2(r * 0.46, -r * 0.55), Vector2(r * 1.32, r * 0.35),
				Vector2(r * 1.05, r * 0.85), Vector2(r * 0.55, r * 0.75), Vector2(0, r * 0.54),
				Vector2(-r * 0.55, r * 0.75), Vector2(-r * 1.05, r * 0.85), Vector2(-r * 1.32, r * 0.35),
				Vector2(-r * 0.46, -r * 0.55)
			])
			canvas.draw_colored_polygon(b_hull, Color(0.16, 0.06, 0.16))
			_outline(canvas, b_hull, col, 3.8)
			var rot := float(enemy.rot) * (1.8 if critical else 1.0)
			var core := PackedVector2Array()
			for i in range(6):
				core.append(Vector2(cos(rot + float(i) * TAU / 6.0), sin(rot + float(i) * TAU / 6.0)) * r * 0.38)
			_outline(canvas, core, Color(1.0, 0.43, 0.43) if critical else Color(1.0, 0.82, 0.94), 2.5)
			canvas.draw_circle(Vector2.ZERO, r * 0.14, Color.WHITE)
			var track2: Vector2 = (player_pos - Vector2(enemy.pos)).normalized()
			for side in [-1.0, 1.0]:
				var mount2 := Vector2(r * 0.08, side * r * 0.58)
				canvas.draw_arc(mount2, r * 0.15, 0.0, TAU, 20, col, 2.0)
				canvas.draw_line(mount2, mount2 + track2 * r * 0.38, Color.WHITE, 3.0)

	canvas.draw_set_transform(shake, 0.0, Vector2.ONE)
	if kind == "boss":
		canvas.draw_arc(enemy.pos, r + 18.0, -PI / 2.0, -PI / 2.0 + TAU * maxf(0.03, hp_frac), 64, col, 4.0)
		if float(enemy.get("boss_telegraph", 0.0)) > 0.0:
			var pulse2 := 1.0 + sin(world_time * 40.0) * 0.28
			canvas.draw_arc(enemy.pos, r * 1.48 * pulse2, 0.0, TAU, 32, Color(1.0, 0.18, 0.18, 0.82), 3.0)
		if float(enemy.get("boss_invuln", 0.0)) > 0.0:
			canvas.draw_arc(enemy.pos, r * 1.68, 0.0, TAU, 32, Color(1.0, 1.0, 1.0, 0.55), 2.0)
	elif float(enemy.hp) < float(enemy.max_hp):
		var bw := r * 1.55
		canvas.draw_rect(Rect2(enemy.pos.x - bw * 0.5, enemy.pos.y - r - 11.0, bw, 4.0), Color(0.14, 0.08, 0.20))
		canvas.draw_rect(Rect2(enemy.pos.x - bw * 0.5, enemy.pos.y - r - 11.0, bw * hp_frac, 4.0), col):
	var closed := poly.duplicate()
	closed.append(closed[0])
	canvas.draw_polyline(closed, col, width, true)
