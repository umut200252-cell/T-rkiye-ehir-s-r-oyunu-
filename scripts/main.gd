extends Node3D

class PedalControl extends Control:
	signal pressed_changed(value: bool)
	var pedal_label := "GAZ"
	var active_touch := -1
	var mouse_down := false

	func _ready() -> void:
		custom_minimum_size = Vector2(92, 118)
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var points := PackedVector2Array([
			Vector2(w * 0.22, 5), Vector2(w * 0.78, 5),
			Vector2(w * 0.96, h - 8), Vector2(w * 0.04, h - 8)
		])
		draw_colored_polygon(points, Color(0.10, 0.12, 0.15, 0.94))
		draw_polyline(PackedVector2Array([points[0], points[1], points[2], points[3], points[0]]), Color(0.72, 0.76, 0.8), 3.0, true)
		for i in range(4):
			var y := h * 0.30 + float(i) * h * 0.13
			draw_line(Vector2(w * 0.25, y), Vector2(w * 0.75, y), Color(0.48, 0.52, 0.57), 4.0, true)
		draw_string(ThemeDB.fallback_font, Vector2(w * 0.5 - 18, h - 17), pedal_label, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)

	func _input(event: InputEvent) -> void:
		var inv := get_global_transform_with_canvas().affine_inverse()
		if event is InputEventScreenTouch:
			var p: Vector2 = inv * event.position
			if event.pressed and active_touch == -1 and Rect2(Vector2.ZERO, size).has_point(p):
				active_touch = event.index
				pressed_changed.emit(true)
			elif not event.pressed and event.index == active_touch:
				active_touch = -1
				pressed_changed.emit(false)
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			var p: Vector2 = inv * event.position
			if event.pressed and Rect2(Vector2.ZERO, size).has_point(p):
				mouse_down = true
				pressed_changed.emit(true)
			elif not event.pressed and mouse_down:
				mouse_down = false
				pressed_changed.emit(false)


class GearShifter extends Control:
	signal gear_changed(value: String)
	var options: Array[String] = []
	var selected := "D"
	var active_touch := -1
	var dragging := false
	func _ready() -> void:
		custom_minimum_size = Vector2(104, 190)
		mouse_filter = Control.MOUSE_FILTER_STOP
	func set_options(values: Array[String], initial: String) -> void:
		options = values
		selected = initial
		queue_redraw()
	func _draw() -> void:
		var cx := size.x * 0.34
		draw_rect(Rect2(2, 2, size.x - 4, size.y - 4), Color(0.015, 0.022, 0.032, 0.97), true)
		draw_rect(Rect2(2, 2, size.x - 4, size.y - 4), Color(0.55, 0.62, 0.7), false, 2.0)
		draw_string(ThemeDB.fallback_font, Vector2(10, 20), "VİTES", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.75, 0.82, 0.9))
		var top := 34.0
		var bottom := size.y - 16.0
		var step := (bottom - top) / maxf(1.0, float(options.size() - 1))
		draw_line(Vector2(cx, top), Vector2(cx, bottom), Color(0.55, 0.62, 0.7), 5.0, true)
		for i in range(options.size()):
			var y := top + float(i) * step
			var active := options[i] == selected
			if active:
				draw_rect(Rect2(7, y - 15, size.x - 14, 30), Color(0.72, 0.055, 0.10, 0.95), true)
			draw_circle(Vector2(cx, y), 9.0 if active else 5.0, Color(1.0, 0.82, 0.35) if active else Color(0.55, 0.62, 0.7))
			draw_string(ThemeDB.fallback_font, Vector2(cx + 23, y + 6), options[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color.WHITE if active else Color(0.82, 0.86, 0.92))
	func _input(event: InputEvent) -> void:
		var inv := get_global_transform_with_canvas().affine_inverse()
		if event is InputEventScreenTouch:
			var p: Vector2 = inv * event.position
			if event.pressed and active_touch == -1 and Rect2(Vector2.ZERO, size).has_point(p):
				active_touch = event.index
				_select_at(p.y)
			elif not event.pressed and event.index == active_touch:
				active_touch = -1
		elif event is InputEventScreenDrag and event.index == active_touch:
			_select_at((inv * event.position).y)
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			var p: Vector2 = inv * event.position
			if event.pressed and Rect2(Vector2.ZERO, size).has_point(p):
				dragging = true
				_select_at(p.y)
			elif not event.pressed:
				dragging = false
		elif event is InputEventMouseMotion and dragging:
			_select_at((inv * event.position).y)
	func _select_at(y: float) -> void:
		if options.is_empty():
			return
		var top := 34.0
		var bottom := size.y - 16.0
		var step := (bottom - top) / maxf(1.0, float(options.size() - 1))
		var idx := clampi(roundi((y - top) / maxf(1.0, step)), 0, options.size() - 1)
		var next := options[idx]
		if next != selected:
			selected = next
			queue_redraw()
			gear_changed.emit(selected)

class SteeringWheel extends Control:
	signal steer_changed(value: float)
	var dragging := false
	var active_touch := -1
	var start_angle := 0.0
	var wheel_angle := 0.0
	var target_angle := 0.0

	func _ready() -> void:
		custom_minimum_size = Vector2(250, 250)
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _process(delta: float) -> void:
		wheel_angle = move_toward(wheel_angle, target_angle, delta * 5.0)
		queue_redraw()

	func _draw() -> void:
		var center := size * 0.5
		var radius := minf(size.x, size.y) * 0.5 - 9.0
		draw_circle(center, radius, Color(0.035, 0.04, 0.05, 0.92))
		draw_arc(center, radius, 0.0, TAU, 72, Color(0.72, 0.75, 0.78), 9.0, true)
		draw_arc(center, radius - 7.0, 0.0, TAU, 72, Color(0.18, 0.2, 0.23), 2.0, true)
		draw_set_transform(center, wheel_angle)
		draw_line(Vector2(0, -radius + 8.0), Vector2(0, -13), Color(0.88, 0.9, 0.92), 8.0, true)
		draw_line(Vector2(0, 13), Vector2(-radius * 0.68, radius * 0.48), Color(0.88, 0.9, 0.92), 8.0, true)
		draw_line(Vector2(0, 13), Vector2(radius * 0.68, radius * 0.48), Color(0.88, 0.9, 0.92), 8.0, true)
		draw_set_transform(Vector2.ZERO, 0.0)
		draw_circle(center, 15.0, Color(0.12, 0.14, 0.17))
		draw_arc(center, 15.0, 0.0, TAU, 40, Color(0.85, 0.86, 0.88), 3.0, true)

	func _input(event: InputEvent) -> void:
		var inverse := get_global_transform_with_canvas().affine_inverse()
		if event is InputEventScreenTouch:
			var local_pos: Vector2 = inverse * event.position
			if event.pressed:
				if active_touch == -1 and Rect2(Vector2.ZERO, size).has_point(local_pos):
					active_touch = event.index
					_begin_turn(local_pos, size * 0.5)
			elif event.index == active_touch:
				active_touch = -1
				_end_turn()
		elif event is InputEventScreenDrag and event.index == active_touch:
			_update_turn(inverse * event.position, size * 0.5)
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			var local_pos: Vector2 = inverse * event.position
			if event.pressed and Rect2(Vector2.ZERO, size).has_point(local_pos):
				dragging = true
				_begin_turn(local_pos, size * 0.5)
			elif not event.pressed and dragging:
				_end_turn()
		elif event is InputEventMouseMotion and dragging:
			_update_turn(inverse * event.position, size * 0.5)

	func _begin_turn(pos: Vector2, center: Vector2) -> void:
		dragging = true
		start_angle = (pos - center).angle()
		target_angle = 0.0

	func _update_turn(pos: Vector2, center: Vector2) -> void:
		var current := (pos - center).angle()
		target_angle = clampf(wrapf(current - start_angle, -PI, PI), -1.35, 1.35)
		steer_changed.emit(target_angle / 1.35)

	func _end_turn() -> void:
		dragging = false
		target_angle = 0.0
		steer_changed.emit(0.0)
var car: CharacterBody3D
var speed := 0.0
var steering := 0.0
var speed_label: Label
var rpm_label: Label
var city_label: Label
var score_label: Label
var score_points := 0.0
var rpm := 850.0
var touch_left := false
var touch_right := false
var touch_gas := false
var touch_brake := false
var touch_clutch := false
var touch_handbrake := false

func _ready() -> void:
	_build_world()
	_build_traffic()
	_build_weather()
	_build_engine_audio()
	_build_car()
	_build_ui()
	_build_start_menu()

func _build_start_menu() -> void:
	var menu_layer := CanvasLayer.new()
	menu_layer.layer = 10
	add_child(menu_layer)

	var screen := Control.new()
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_STOP
	menu_layer.add_child(screen)

	var background := TextureRect.new()
	background.texture = load("res://assets/start_screen.svg") as Texture2D
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(background)

	# Alt bölümde sinematik, yarı saydam karşılama paneli.
	var shade := ColorRect.new()
	shade.anchor_left = 0.0
	shade.anchor_right = 1.0
	shade.anchor_top = 0.68
	shade.anchor_bottom = 1.0
	shade.color = Color(0.025, 0.035, 0.055, 0.78)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(shade)

	var welcome := Label.new()
	welcome.text = "ŞEHRİN SENİN. YOL SENİN."
	welcome.anchor_left = 0.5
	welcome.anchor_right = 0.5
	welcome.anchor_top = 0.705
	welcome.anchor_bottom = 0.705
	welcome.offset_left = -330
	welcome.offset_right = 330
	welcome.offset_top = -2
	welcome.offset_bottom = 42
	welcome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	welcome.add_theme_font_size_override("font_size", 30)
	welcome.add_theme_color_override("font_color", Color(1.0, 0.94, 0.84))
	welcome.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	welcome.add_theme_constant_override("shadow_offset_x", 2)
	welcome.add_theme_constant_override("shadow_offset_y", 3)
	screen.add_child(welcome)

	var description := Label.new()
	description.text = "İSTANBUL SOKAKLARINDA ÖZGÜRCE SÜRÜŞ KEYFİ"
	description.anchor_left = 0.5
	description.anchor_right = 0.5
	description.anchor_top = 0.765
	description.anchor_bottom = 0.765
	description.offset_left = -360
	description.offset_right = 360
	description.offset_top = 0
	description.offset_bottom = 30
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description.add_theme_font_size_override("font_size", 17)
	description.add_theme_color_override("font_color", Color(0.78, 0.84, 0.9))
	screen.add_child(description)

	var transmission_choice := OptionButton.new()
	transmission_choice.add_item("OTOMATİK VİTES", 0)
	transmission_choice.add_item("MANUEL VİTES (DEBRİYAJLI)", 1)
	transmission_choice.anchor_left = 0.5
	transmission_choice.anchor_right = 0.5
	transmission_choice.anchor_top = 0.805
	transmission_choice.anchor_bottom = 0.805
	transmission_choice.offset_left = -170
	transmission_choice.offset_right = 170
	transmission_choice.offset_top = -18
	transmission_choice.offset_bottom = 22
	transmission_choice.item_selected.connect(func(index: int):
		manual_mode = index == 1
		gear = 1
		reverse_gear = false
		transmission_position = "D"
		_apply_transmission_mode()
	)
	screen.add_child(transmission_choice)

	var start_button := Button.new()
	start_button.text = "SÜRÜŞE BAŞLA     ▶"
	start_button.anchor_left = 0.5
	start_button.anchor_right = 0.5
	start_button.anchor_top = 0.89
	start_button.anchor_bottom = 0.89
	start_button.offset_left = -190
	start_button.offset_right = 190
	start_button.offset_top = -34
	start_button.offset_bottom = 34
	start_button.add_theme_font_size_override("font_size", 25)
	start_button.add_theme_color_override("font_color", Color.WHITE)
	start_button.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.88))
	start_button.add_theme_color_override("font_pressed_color", Color(1.0, 0.85, 0.8))
	var normal_style := StyleBoxFlat.new()
	normal_style.bg_color = Color(0.72, 0.055, 0.10, 0.98)
	normal_style.corner_radius_top_left = 14
	normal_style.corner_radius_top_right = 14
	normal_style.corner_radius_bottom_left = 14
	normal_style.corner_radius_bottom_right = 14
	normal_style.border_width_left = 2
	normal_style.border_width_top = 2
	normal_style.border_width_right = 2
	normal_style.border_width_bottom = 2
	normal_style.border_color = Color(1.0, 0.58, 0.48)
	normal_style.shadow_color = Color(0, 0, 0, 0.45)
	normal_style.shadow_size = 12
	normal_style.content_margin_top = 12
	normal_style.content_margin_bottom = 12
	var hover_style := normal_style.duplicate() as StyleBoxFlat
	hover_style.bg_color = Color(0.88, 0.08, 0.13, 1.0)
	var pressed_style := normal_style.duplicate() as StyleBoxFlat
	pressed_style.bg_color = Color(0.48, 0.035, 0.07, 1.0)
	start_button.add_theme_stylebox_override("normal", normal_style)
	start_button.add_theme_stylebox_override("hover", hover_style)
	start_button.add_theme_stylebox_override("pressed", pressed_style)
	start_button.add_theme_stylebox_override("focus", normal_style)
	start_button.pressed.connect(func():
		menu_layer.visible = false
	)
	screen.add_child(start_button)

	var footer := Label.new()
	footer.text = "SERBEST SÜRÜŞ  •  TÜRKİYE"
	footer.anchor_left = 0.5
	footer.anchor_right = 0.5
	footer.anchor_top = 0.955
	footer.anchor_bottom = 0.955
	footer.offset_left = -220
	footer.offset_right = 220
	footer.offset_top = -15
	footer.offset_bottom = 15
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 13)
	footer.add_theme_color_override("font_color", Color(0.65, 0.72, 0.8, 0.9))
	screen.add_child(footer)

func _build_world() -> void:
	var world_env := WorldEnvironment.new()
	world_env_ref = world_env
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.10, 0.27, 0.48)
	sky_material.sky_horizon_color = Color(0.62, 0.73, 0.82)
	sky_material.ground_bottom_color = Color(0.12, 0.14, 0.16)
	sky_material.ground_horizon_color = Color(0.48, 0.54, 0.58)
	sky_material.sun_angle_max = 18.0
	sky_material.sun_curve = 0.18
	sky.sky_material = sky_material
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.65, 0.7, 0.8)
	env.ambient_light_energy = 0.72
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.08
	env.fog_enabled = true
	env.fog_light_color = Color(0.58, 0.66, 0.76)
	env.fog_density = 0.00125
	env.ssao_enabled = true
	env.ssao_radius = 2.0
	env.ssao_intensity = 1.35
	env.glow_enabled = true
	env.glow_intensity = 0.32
	env.glow_strength = 0.55
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun_light = sun
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 90.0
	add_child(sun)

	_add_safety_ground()

	# Kartal-Pendik esintili ilk oynanabilir şehir bölgesi.
	# Ana caddeler ve bunları bağlayan ara sokaklar.
	var road_color := Color(0.12, 0.13, 0.15)
	for z in range(-120, 121, 40):
		_make_box("AnaCadde", Vector3(0, 0.025, float(z)), Vector3(14, 0.05, 40), road_color, false)
	for x in range(-100, 101, 40):
		_make_box("AraSokak", Vector3(float(x), 0.025, 0), Vector3(40, 0.05, 10), road_color, false)

	# Yol çizgileri: ana caddelerde kesikli şeritler.
	for z in range(-115, 121, 10):
		_make_box("SeritCizgisi", Vector3(0, 0.025, float(z)), Vector3(0.18, 0.03, 4.5), Color(0.95, 0.88, 0.62), false)
	for x in range(-95, 101, 10):
		_make_box("SeritCizgisi", Vector3(float(x), 0.025, 0), Vector3(4.5, 0.03, 0.18), Color(0.95, 0.88, 0.62), false)

	# Kavşak geçitleri ve yaya çizgileri.
	for z in range(-80, 121, 40):
		for x in [-7.0, 7.0]:
			for stripe in range(5):
				_make_box("YayaGecidi", Vector3(x, 0.035, float(z + stripe * 1.4 - 3)), Vector3(1.5, 0.035, 0.75), Color(0.9, 0.9, 0.86), false)

	# Mahalle bloklari: cephe detayli apartmanlar ve dukkanlar.
	for block_x in range(-2, 3):
		for block_z in range(-3, 4):
			var bx := float(block_x * 40 + 20)
			var bz := float(block_z * 40 + 20)
			for side in [-1, 1]:
				var height := 8.0 + float(abs(block_x * 3 + block_z * 5 + int(side)) % 5) * 2.2
				var building_color := Color(0.66, 0.59, 0.49) if (block_x + block_z) % 2 == 0 else Color(0.43, 0.51, 0.57)
				var building_x := bx + float(side) * 10.5
				_make_box("Apartman", Vector3(building_x, height * 0.5, bz), Vector3(9, height, 13), building_color)
				for floor_y in range(1, int(height / 2.4)):
					for window_x in [-2.8, 0.0, 2.8]:
						_make_box("CamPencere", Vector3(building_x + window_x, 1.35 + float(floor_y) * 2.2, bz - 6.56), Vector3(1.65, 1.15, 0.045), Color(0.12, 0.22, 0.30), false)
						_make_box("PencereCerceve", Vector3(building_x + window_x, 1.35 + float(floor_y) * 2.2, bz - 6.59), Vector3(1.78, 0.07, 0.06), Color(0.72, 0.70, 0.64), false)
				if (height > 10.0 and (block_x + block_z + int(side)) % 2 == 0):
					_make_box("BalkonZemini", Vector3(building_x, 3.0, bz - 7.0), Vector3(2.5, 0.12, 0.9), Color(0.42, 0.43, 0.42), false)
					_make_box("BalkonKorkuluk", Vector3(building_x, 3.45, bz - 7.38), Vector3(2.4, 0.78, 0.07), Color(0.16, 0.18, 0.20), false)
					_make_box("KlimaDisUnite", Vector3(building_x + 3.4, 2.0, bz - 6.9), Vector3(0.75, 0.48, 0.35), Color(0.72, 0.74, 0.74), false)
				_make_box("CatiSeridi", Vector3(building_x, height + 0.12, bz), Vector3(9.25, 0.24, 13.25), Color(0.28, 0.30, 0.32), false)
			_make_box("Dukkan", Vector3(bx, 2.0, bz + 11.0), Vector3(12, 4, 5), Color(0.38, 0.31, 0.26))
			_make_box("DukkanVitrin", Vector3(bx, 1.75, bz + 8.43), Vector3(8.5, 2.1, 0.06), Color(0.10, 0.22, 0.29), false)
			_make_box("DukkanTabela", Vector3(bx, 3.45, bz + 8.35), Vector3(8.8, 0.42, 0.16), Color(0.72, 0.12, 0.055), false)

	# Agaclar surus seridinin disinda, yol kenarindaki bos alanlarda.
	for z in range(-110, 121, 30):
		for side in [-1, 1]:
			var tree_x := float(side) * 16.0
			_make_box("AgacGovdesi", Vector3(tree_x, 1.2, float(z)), Vector3(0.38, 2.4, 0.38), Color(0.25, 0.15, 0.09), false)
			var crown := MeshInstance3D.new()
			var crown_mesh := SphereMesh.new()
			crown_mesh.radius = 1.55
			crown_mesh.height = 3.1
			crown.mesh = crown_mesh
			crown.position = Vector3(tree_x, 3.4, float(z))
			var crown_mat := StandardMaterial3D.new()
			crown_mat.albedo_color = Color(0.12, 0.30, 0.16)
			crown_mat.roughness = 0.9
			crown.material_override = crown_mat
			add_child(crown)

	# Sokak lambaları, ana caddelerin kenarlarında.
	for z in range(-110, 121, 20):
		for side in [-1, 1]:
			_make_box("SokakLambasi", Vector3(float(side) * 10.0, 3.0, float(z)), Vector3(0.18, 6.0, 0.18), Color(0.18, 0.19, 0.2))
			_make_box("Lamba", Vector3(float(side) * 10.0, 6.1, float(z)), Vector3(1.2, 0.18, 0.35), Color(0.95, 0.83, 0.55))
			_make_box("LambaAltligi", Vector3(float(side) * 10.0, 5.96, float(z)), Vector3(0.32, 0.12, 0.42), Color(0.24, 0.25, 0.27), false)

	# Şehir tabelaları.
	_make_box("TabelaDiregi", Vector3(-10.5, 2.0, 10), Vector3(0.15, 4, 0.15), Color(0.22, 0.22, 0.22))
	_make_box("KartalPendikTabela", Vector3(-10.5, 3.5, 10), Vector3(3.8, 1.0, 0.18), Color(0.08, 0.32, 0.18))

func _build_traffic() -> void:
	# Hafif trafikte dekoratif araçlar; yol çizgileri ve oyuncu aracının alanı açık kalır.
	for i in range(6):
		var traffic_car := Node3D.new()
		traffic_car.name = "TrafikAraci"
		var lane := -3.8 if i % 2 == 0 else 3.8
		var direction := 1.0 if i % 2 == 0 else -1.0
		traffic_car.position = Vector3(lane, 0.0, -95.0 + float(i) * 31.0)
		traffic_car.rotation.y = PI if direction > 0.0 else 0.0
		var body := MeshInstance3D.new()
		var body_mesh := BoxMesh.new()
		body_mesh.size = Vector3(1.65, 0.52, 3.15)
		body.mesh = body_mesh
		var body_mat := StandardMaterial3D.new()
		var colors := [Color(0.08,0.28,0.62), Color(0.72,0.72,0.68), Color(0.12,0.14,0.16), Color(0.62,0.08,0.06)]
		body_mat.albedo_color = colors[i % colors.size()]
		body_mat.metallic = 0.55
		body_mat.roughness = 0.3
		body.material_override = body_mat
		traffic_car.add_child(body)
		var cabin := MeshInstance3D.new()
		var cabin_mesh := BoxMesh.new()
		cabin_mesh.size = Vector3(1.35, 0.48, 1.5)
		cabin.mesh = cabin_mesh
		cabin.position = Vector3(0, 0.46, 0.05)
		var glass_mat := StandardMaterial3D.new()
		glass_mat.albedo_color = Color(0.055,0.09,0.13)
		glass_mat.roughness = 0.18
		cabin.material_override = glass_mat
		traffic_car.add_child(cabin)
		add_child(traffic_car)
		traffic_cars.append(traffic_car)
		traffic_speeds.append(5.0 + float(i % 3) * 1.4)

func _build_weather() -> void:
	rain_particles = GPUParticles3D.new()
	rain_particles.name = "Yagmur"
	rain_particles.amount = 280
	rain_particles.lifetime = 1.15
	rain_particles.emitting = false
	rain_particles.position = Vector3(0, 9, 0)
	var process_material := ParticleProcessMaterial.new()
	process_material.direction = Vector3(0.0, -1.0, 0.0)
	process_material.initial_velocity_min = 18.0
	process_material.initial_velocity_max = 24.0
	process_material.gravity = Vector3(0.0, -9.8, 0.0)
	process_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process_material.emission_box_extents = Vector3(18.0, 8.0, 28.0)
	rain_particles.process_material = process_material
	var drop := QuadMesh.new()
	drop.size = Vector2(0.025, 0.65)
	var drop_mat := StandardMaterial3D.new()
	drop_mat.albedo_color = Color(0.65, 0.78, 0.9, 0.55)
	drop_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	drop.material = drop_mat
	rain_particles.draw_pass_1 = drop
	car.add_child(rain_particles)

func _build_engine_audio() -> void:
	engine_audio = AudioStreamPlayer.new()
	var generator := AudioStreamGenerator.new()
	generator.mix_rate = 22050.0
	generator.buffer_length = 0.18
	engine_audio.stream = generator
	engine_audio.volume_db = -17.0
	add_child(engine_audio)
	engine_audio.play()
	engine_playback = engine_audio.get_stream_playback() as AudioStreamGeneratorPlayback

func _process(delta: float) -> void:
	# Otomatik gündüz-gece döngüsü.
	day_clock = fmod(day_clock + delta * 0.0022, 1.0)
	var sun_angle := day_clock * TAU
	if sun_light:
		sun_light.rotation_degrees = Vector3(-35.0 - sin(sun_angle) * 42.0, -28.0, 0.0)
		sun_light.light_energy = 0.12 + maxf(0.0, sin(sun_angle)) * 1.25
	if world_env_ref and world_env_ref.environment:
		var daylight := clampf(sin(sun_angle) * 0.5 + 0.5, 0.12, 1.0)
		world_env_ref.environment.ambient_light_energy = 0.22 + daylight * 0.58
		world_env_ref.environment.background_energy_multiplier = 0.35 + daylight * 0.65
	# Trafik araçları kendi şeritlerinde döngüsel ilerler.
	for i in range(traffic_cars.size()):
		var traffic := traffic_cars[i]
		traffic.position.z += traffic_speeds[i] * delta * (1.0 if i % 2 == 0 else -1.0)
		if traffic.position.z > 125.0:
			traffic.position.z = -125.0
		elif traffic.position.z < -125.0:
			traffic.position.z = 125.0
	if rain_particles and car:
		rain_particles.global_position = car.global_position + Vector3(0, 9, 0)
	if engine_playback:
		var frames := engine_playback.get_frames_available()
		var rpm_tone := 52.0 + absf(speed) * 5.2
		for frame in range(frames):
			engine_phase += TAU * rpm_tone / 22050.0
			var pulse := sin(engine_phase) * (0.025 + minf(absf(speed) / 42.0, 1.0) * 0.07)
			engine_playback.push_frame(Vector2(pulse, pulse))

func _toggle_rain(button: Button) -> void:
	rain_enabled = not rain_enabled
	if rain_particles:
		rain_particles.emitting = rain_enabled
	button.text = "YAĞMUR: AÇIK" if rain_enabled else "YAĞMUR: KAPALI"

func _add_safety_ground() -> void:
	# Yol parçalarının arasındaki boşlukları kapatan görünmez, kesintisiz zemin.
	var ground := StaticBody3D.new()
	ground.name = "GizliGuvenlikZemini"
	ground.position = Vector3(0, -0.5, 0)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(260, 1.0, 320)
	collision.shape = shape
	ground.add_child(collision)
	add_child(ground)

func _make_box(label: String, pos: Vector3, size: Vector3, color: Color, solid: bool = true) -> void:
	var body := StaticBody3D.new()
	body.name = label
	body.position = pos
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.88
	if label == "AnaCadde" or label == "AraSokak":
		mat.roughness = 0.98
		mat.metallic = 0.02
	elif label == "CamPencere" or label == "DukkanVitrin":
		mat.roughness = 0.16
		mat.metallic = 0.28
	elif label == "Lamba":
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = 0.35
	mesh.material_override = mat
	body.add_child(mesh)
	if solid:
		var shape := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = size
		shape.shape = box_shape
		body.add_child(shape)
	add_child(body)

func _build_car() -> void:
	car = CharacterBody3D.new()
	# Yol yüzeyi y=0.05; tekerlek altı yerel y=0.055 olacak şekilde gövde yere oturur.
	car.position = Vector3(0, 0.0, 3)
	car.floor_snap_length = 0.8
	car.floor_max_angle = deg_to_rad(50.0)
	add_child(car)
	# Fiziksel gövde: araç artık yolun içinden düşmez.
	var car_collision := CollisionShape3D.new()
	var car_shape := BoxShape3D.new()
	car_shape.size = Vector3(1.9, 1.0, 3.8)
	car_collision.shape = car_shape
	car_collision.position = Vector3(0, 0.5, 0)
	car.add_child(car_collision)
	var shell := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.9, 0.65, 3.8)
	shell.mesh = mesh
	shell.position.y = 0.35
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.78, 0.035, 0.025)
	paint.metallic = 0.72
	paint.roughness = 0.22
	shell.material_override = paint
	car.add_child(shell)
	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.55, 0.65, 1.8)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.08, 0.12, 0.16)
	cabin_mesh.material = glass
	cabin.mesh = cabin_mesh
	cabin.position = Vector3(0, 0.93, -0.15)
	car.add_child(cabin)
	# GTI tarzı sportif hatchback dış tasarım detayları.
	_make_cockpit_box(car, "GTI_Tavan", Vector3(0, 1.02, -0.12), Vector3(1.48, 0.10, 1.42), Color(0.72, 0.025, 0.018))
	_make_cockpit_box(car, "GTI_OnTampon", Vector3(0, 0.22, -1.94), Vector3(1.88, 0.30, 0.20), Color(0.12, 0.13, 0.14))
	_make_cockpit_box(car, "GTI_ArkaTampon", Vector3(0, 0.22, 1.94), Vector3(1.88, 0.30, 0.20), Color(0.12, 0.13, 0.14))
	_make_cockpit_box(car, "GTI_OnIzgara", Vector3(0, 0.48, -1.925), Vector3(1.12, 0.20, 0.035), Color(0.018, 0.022, 0.025))
	_make_cockpit_box(car, "GTI_AltIzgara", Vector3(0, 0.27, -2.045), Vector3(1.24, 0.10, 0.035), Color(0.025, 0.03, 0.035))
	_make_cockpit_box(car, "GTI_OnLip", Vector3(0, 0.105, -2.02), Vector3(1.82, 0.055, 0.22), Color(0.025, 0.028, 0.032))
	for side in [-1.0, 1.0]:
		_make_cockpit_box(car, "GTI_OnFar", Vector3(side * 0.68, 0.61, -1.94), Vector3(0.42, 0.17, 0.045), Color(0.82, 0.91, 1.0))
		_make_cockpit_box(car, "GTI_SisFari", Vector3(side * 0.70, 0.30, -2.045), Vector3(0.22, 0.07, 0.025), Color(0.95, 0.78, 0.42))
		_make_cockpit_box(car, "GTI_Stop", Vector3(side * 0.69, 0.61, 1.94), Vector3(0.42, 0.20, 0.05), Color(0.72, 0.012, 0.018))
		_make_cockpit_box(car, "GTI_YanCam", Vector3(side * 0.785, 0.76, -0.12), Vector3(0.025, 0.38, 1.15), Color(0.055, 0.12, 0.16))
		_make_cockpit_box(car, "GTI_YanEtek", Vector3(side * 0.94, 0.20, 0.05), Vector3(0.10, 0.12, 2.45), Color(0.10, 0.11, 0.12))
		_make_cockpit_box(car, "GTI_Ayna", Vector3(side * 0.94, 0.91, -0.72), Vector3(0.18, 0.12, 0.25), Color(0.72, 0.025, 0.018))
		# Dört sportif lastik ve metalik jant yüzleri.
		for axle_z in [-1.22, 1.22]:
			var tire := MeshInstance3D.new()
			tire.name = "GTI_PerformansLastigi"
			var tire_mesh := CylinderMesh.new()
			tire_mesh.top_radius = 0.39
			tire_mesh.bottom_radius = 0.39
			tire_mesh.height = 0.22
			tire.mesh = tire_mesh
			tire.position = Vector3(side * 0.98, 0.30, axle_z)
			tire.rotation_degrees.z = 90
			var tire_mat := StandardMaterial3D.new()
			tire_mat.albedo_color = Color(0.018, 0.02, 0.022)
			tire_mat.roughness = 0.92
			tire.material_override = tire_mat
			car.add_child(tire)
			var rim := MeshInstance3D.new()
			var rim_mesh := CylinderMesh.new()
			rim_mesh.top_radius = 0.245
			rim_mesh.bottom_radius = 0.245
			rim_mesh.height = 0.235
			rim.mesh = rim_mesh
			rim.position = Vector3(side * 1.105, 0.30, axle_z)
			rim.rotation_degrees.z = 90
			var rim_mat := StandardMaterial3D.new()
			rim_mat.albedo_color = Color(0.58, 0.61, 0.65)
			rim_mat.metallic = 0.88
			rim_mat.roughness = 0.24
			rim.material_override = rim_mat
			car.add_child(rim)
		_make_cockpit_box(car, "GTI_KapiKolu", Vector3(side * 0.91, 0.70, 0.35), Vector3(0.035, 0.045, 0.22), Color(0.62, 0.64, 0.66))
	_make_cockpit_box(car, "GTI_ArkaSpoiler", Vector3(0, 1.04, 1.60), Vector3(1.35, 0.07, 0.25), Color(0.08, 0.085, 0.09))
	_make_cockpit_box(car, "GTI_CiftEgzozSol", Vector3(-0.55, 0.17, 2.02), Vector3(0.18, 0.12, 0.08), Color(0.52, 0.55, 0.58))
	_make_cockpit_box(car, "GTI_CiftEgzozSag", Vector3(0.55, 0.17, 2.02), Vector3(0.18, 0.12, 0.08), Color(0.52, 0.55, 0.58))
	# Sürücü kokpiti: gösterge paneli, ön konsol ve gerçekçi direksiyon.
	var dashboard := MeshInstance3D.new()
	var dash_mesh := BoxMesh.new()
	dash_mesh.size = Vector3(1.72, 0.22, 0.48)
	dashboard.mesh = dash_mesh
	dashboard.position = Vector3(0, 0.67, -0.82)
	var dash_mat := StandardMaterial3D.new()
	dash_mat.albedo_color = Color(0.055, 0.065, 0.075)
	dash_mat.roughness = 0.72
	dashboard.material_override = dash_mat
	car.add_child(dashboard)
	var instrument := MeshInstance3D.new()
	var instrument_mesh := BoxMesh.new()
	instrument_mesh.size = Vector3(0.62, 0.19, 0.12)
	instrument.mesh = instrument_mesh
	instrument.position = Vector3(-0.48, 0.83, -0.91)
	var instrument_mat := StandardMaterial3D.new()
	instrument_mat.albedo_color = Color(0.015, 0.025, 0.035)
	instrument.material_override = instrument_mat
	car.add_child(instrument)
	var wheel_mesh := TorusMesh.new()
	wheel_mesh.inner_radius = 0.30
	wheel_mesh.outer_radius = 0.38
	var cockpit_wheel := MeshInstance3D.new()
	cockpit_wheel.mesh = wheel_mesh
	cockpit_wheel.position = Vector3(-0.48, 0.91, -0.48)
	cockpit_wheel.rotation_degrees.x = 90
	var wheel_mat := StandardMaterial3D.new()
	wheel_mat.albedo_color = Color(0.025, 0.03, 0.035)
	wheel_mat.metallic = 0.35
	cockpit_wheel.material_override = wheel_mat
	car.add_child(cockpit_wheel)
	# Sürücü kokpitini gerçek otomobil düzenine yaklaştıran iç donanımlar.
	# Gösterge yuvası ve iki analog gösterge.
	_make_cockpit_box(car, "GostergeSiperligi", Vector3(-0.48, 0.91, -0.94), Vector3(0.78, 0.24, 0.22), Color(0.035, 0.042, 0.05))
	_make_cockpit_gauge(car, "HizGostergesi", Vector3(-0.68, 0.91, -1.065), 0.115)
	_make_cockpit_gauge(car, "DevirGostergesi", Vector3(-0.40, 0.91, -1.065), 0.115)
	_make_cockpit_box(car, "OrtaBilgiEkrani", Vector3(0.22, 0.91, -1.055), Vector3(0.34, 0.16, 0.035), Color(0.015, 0.12, 0.16))
	# Orta konsol, multimedya ekranı, havalandırma ve klima kumandaları.
	_make_cockpit_box(car, "OrtaKonsol", Vector3(0.34, 0.62, -0.60), Vector3(0.58, 0.56, 0.48), Color(0.055, 0.063, 0.07))
	_make_cockpit_box(car, "MultimedyaEkrani", Vector3(0.34, 0.79, -0.855), Vector3(0.34, 0.19, 0.035), Color(0.025, 0.16, 0.20))
	for vent_x in [0.20, 0.48]:
		_make_cockpit_box(car, "Havalandirma", Vector3(vent_x, 0.65, -0.855), Vector3(0.20, 0.055, 0.025), Color(0.20, 0.22, 0.24))
	for knob_x in [0.20, 0.34, 0.48]:
		_make_cockpit_cylinder(car, "KlimaDugmesi", Vector3(knob_x, 0.49, -0.85), 0.035, 0.035, Color(0.32, 0.34, 0.36))
	# Otomatik vites kolu ve tabanı.
	_make_cockpit_box(car, "VitesTabani", Vector3(0.34, 0.29, -0.30), Vector3(0.25, 0.12, 0.34), Color(0.025, 0.03, 0.035))
	_make_cockpit_cylinder(car, "VitesKolu", Vector3(0.34, 0.43, -0.30), 0.025, 0.25, Color(0.13, 0.14, 0.16))
	_make_cockpit_sphere(car, "VitesTopuzu", Vector3(0.34, 0.55, -0.30), 0.065, Color(0.045, 0.05, 0.055))
	# Direksiyon kolonunun iki yanında sinyal ve silecek kolları.
	_make_cockpit_cylinder(car, "SinyalKolu", Vector3(-0.79, 0.91, -0.48), 0.018, 0.34, Color(0.045, 0.05, 0.055))
	_make_cockpit_cylinder(car, "SilecekKolu", Vector3(-0.14, 0.91, -0.48), 0.018, 0.30, Color(0.045, 0.05, 0.055))
	_make_cockpit_box(car, "FarKumandaPaneli", Vector3(-0.91, 0.76, -0.72), Vector3(0.16, 0.12, 0.10), Color(0.07, 0.08, 0.085))
	_make_cockpit_cylinder(car, "FarDugmesi", Vector3(-0.91, 0.77, -0.79), 0.035, 0.025, Color(0.30, 0.32, 0.34))
	# Dikiz aynası ve iki yan ayna; cam yüzeyleri açık gri-mavi.
	_make_cockpit_box(car, "DikizAynaAyagi", Vector3(0.0, 1.43, -0.98), Vector3(0.035, 0.20, 0.035), Color(0.06, 0.065, 0.07))
	_make_cockpit_box(car, "DikizAynasi", Vector3(0.0, 1.52, -0.99), Vector3(0.42, 0.13, 0.055), Color(0.34, 0.43, 0.48))
	_make_cockpit_box(car, "SolAynaAyagi", Vector3(-0.91, 1.05, -0.60), Vector3(0.22, 0.035, 0.035), Color(0.07, 0.075, 0.08))
	_make_cockpit_box(car, "SolYanAyna", Vector3(-1.08, 1.08, -0.60), Vector3(0.22, 0.14, 0.10), Color(0.34, 0.43, 0.48))
	_make_cockpit_box(car, "SagAynaAyagi", Vector3(0.91, 1.05, -0.60), Vector3(0.22, 0.035, 0.035), Color(0.07, 0.075, 0.08))
	_make_cockpit_box(car, "SagYanAyna", Vector3(1.08, 1.08, -0.60), Vector3(0.22, 0.14, 0.10), Color(0.34, 0.43, 0.48))
	# Kapı içleri, kolçaklar ve ön koltuklar.
	_make_cockpit_box(car, "SolKapiIci", Vector3(-0.82, 0.45, -0.05), Vector3(0.12, 0.62, 1.25), Color(0.045, 0.052, 0.06))
	_make_cockpit_box(car, "SagKapiIci", Vector3(0.82, 0.45, -0.05), Vector3(0.12, 0.62, 1.25), Color(0.045, 0.052, 0.06))
	_make_cockpit_box(car, "SolKoltuk", Vector3(-0.48, 0.35, 0.78), Vector3(0.62, 0.72, 0.55), Color(0.07, 0.075, 0.08))
	_make_cockpit_box(car, "SagKoltuk", Vector3(0.48, 0.35, 0.78), Vector3(0.62, 0.72, 0.55), Color(0.07, 0.075, 0.08))
	var cabin_camera := Camera3D.new()
	cabin_camera.name = "IcKamera"
	cabin_camera.position = Vector3(-0.48, 1.12, -0.18)
	cabin_camera.rotation_degrees = Vector3(-2, 0, 0)
	car.add_child(cabin_camera)
	var outside_camera := Camera3D.new()
	outside_camera.name = "DisKamera"
	outside_camera.position = Vector3(4.8, 3.2, 6.2)
	outside_camera.rotation_degrees = Vector3(-16, -34, 0)
	car.add_child(outside_camera)
	var rear_camera := Camera3D.new()
	rear_camera.name = "ArkaKamera"
	rear_camera.position = Vector3(0, 4.2, 8.5)
	rear_camera.rotation_degrees = Vector3(-17, 0, 0)
	car.add_child(rear_camera)
	cabin_camera.current = true
	camera_mode = 0
	cameras = [cabin_camera, outside_camera, rear_camera]

var settings_panel: PanelContainer
var gear_label: Label
var steering_wheel_mode := true
var manual_mode := false
var reverse_gear := false
var transmission_position := "D"
var gear := 1
var gear_shifter: GearShifter
var clutch_pedal: PedalControl
var steering_wheel: SteeringWheel
var cameras: Array[Camera3D] = []
var camera_mode := 0
var camera_button: Button
var world_env_ref: WorldEnvironment
var sun_light: DirectionalLight3D
var day_clock := 0.28
var rain_particles: GPUParticles3D
var rain_enabled := false
var traffic_cars: Array[Node3D] = []
var traffic_speeds: Array[float] = []
var engine_audio: AudioStreamPlayer
var engine_playback: AudioStreamGeneratorPlayback
var engine_phase := 0.0

func _make_cockpit_box(parent: Node3D, label: String, pos: Vector3, dimensions: Vector3, color: Color) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = label
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	part.mesh = mesh
	part.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.48
	part.material_override = material
	parent.add_child(part)
	return part

func _make_cockpit_cylinder(parent: Node3D, label: String, pos: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = label
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	part.mesh = mesh
	part.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	part.material_override = material
	parent.add_child(part)
	return part

func _make_cockpit_sphere(parent: Node3D, label: String, pos: Vector3, radius: float, color: Color) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = label
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	part.mesh = mesh
	part.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	part.material_override = material
	parent.add_child(part)
	return part

func _make_cockpit_gauge(parent: Node3D, label: String, pos: Vector3, radius: float) -> void:
	var face := _make_cockpit_cylinder(parent, label, pos, radius, 0.025, Color(0.008, 0.014, 0.02))
	face.rotation_degrees.x = 90.0
	var ring := MeshInstance3D.new()
	ring.name = label + "Cerçeve"
	var torus := TorusMesh.new()
	torus.inner_radius = radius * 0.82
	torus.outer_radius = radius
	ring.mesh = torus
	ring.position = pos + Vector3(0, 0, -0.018)
	ring.rotation_degrees.x = 90.0
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.52, 0.56, 0.60)
	ring.material_override = metal
	parent.add_child(ring)
	var needle := _make_cockpit_box(parent, label + "Ibresi", pos + Vector3(0, 0, -0.035), Vector3(0.012, radius * 1.15, 0.008), Color(0.9, 0.22, 0.12))
	needle.rotation_degrees.z = -28.0

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var info_panel := PanelContainer.new()
	info_panel.position = Vector2(16, 14)
	info_panel.custom_minimum_size = Vector2(230, 118)
	layer.add_child(info_panel)
	var info_box := VBoxContainer.new()
	info_box.add_theme_constant_override("separation", 3)
	info_panel.add_child(info_box)
	city_label = Label.new()
	city_label.text = "ŞEHİR: İSTANBUL"
	city_label.add_theme_font_size_override("font_size", 15)
	city_label.add_theme_color_override("font_color", Color(0.96, 0.82, 0.48))
	info_box.add_child(city_label)
	speed_label = Label.new()
	speed_label.text = "0 km/sa"
	speed_label.add_theme_font_size_override("font_size", 28)
	info_box.add_child(speed_label)
	var gear_panel := PanelContainer.new()
	gear_panel.position = Vector2(258, 14)
	gear_panel.custom_minimum_size = Vector2(142, 44)
	layer.add_child(gear_panel)
	gear_label = Label.new()
	gear_label.text = "VİTES: D"
	gear_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gear_label.add_theme_font_size_override("font_size", 20)
	gear_panel.add_child(gear_label)
	rpm_label = Label.new()
	rpm_label.text = "DEVİR: 850 d/d"
	rpm_label.add_theme_font_size_override("font_size", 17)
	info_box.add_child(rpm_label)
	score_label = Label.new()
	score_label.text = "SKOR: 0"
	score_label.add_theme_font_size_override("font_size", 16)
	info_box.add_child(score_label)

	var settings_button := Button.new()
	settings_button.text = "⚙ AYARLAR"
	settings_button.anchor_left = 1.0
	settings_button.anchor_right = 1.0
	settings_button.offset_left = -142
	settings_button.offset_right = -16
	settings_button.offset_top = 16
	settings_button.offset_bottom = 66
	settings_button.pressed.connect(func(): settings_panel.visible = not settings_panel.visible)
	layer.add_child(settings_button)

	camera_button = Button.new()
	camera_button.text = "KAMERA: İÇ"
	camera_button.anchor_left = 1.0
	camera_button.anchor_right = 1.0
	camera_button.offset_left = -142
	camera_button.offset_right = -16
	camera_button.offset_top = 382
	camera_button.offset_bottom = 430
	camera_button.pressed.connect(_cycle_camera)
	layer.add_child(camera_button)

	settings_panel = PanelContainer.new()
	settings_panel.anchor_left = 0.5
	settings_panel.anchor_right = 0.5
	settings_panel.anchor_top = 0.5
	settings_panel.anchor_bottom = 0.5
	settings_panel.offset_left = -165
	settings_panel.offset_right = 165
	settings_panel.offset_top = -125
	settings_panel.offset_bottom = 125
	settings_panel.visible = false
	layer.add_child(settings_panel)
	var settings_box := VBoxContainer.new()
	settings_panel.add_child(settings_box)
	var settings_title := Label.new()
	settings_title.text = "SÜRÜŞ AYARLARI"
	settings_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	settings_box.add_child(settings_title)
	var rain_button := Button.new()
	rain_button.text = "YAĞMUR: KAPALI"
	rain_button.pressed.connect(func(): _toggle_rain(rain_button))
	settings_box.add_child(rain_button)
	var transmission_button := Button.new()
	transmission_button.text = "Vites modu: " + ("MANUEL" if manual_mode else "OTOMATİK")
	transmission_button.pressed.connect(func():
		manual_mode = not manual_mode
		gear = 1
		reverse_gear = false
		transmission_position = "D"
		_apply_transmission_mode()
		transmission_button.text = "Vites modu: " + ("MANUEL" if manual_mode else "OTOMATİK")
	)
	settings_box.add_child(transmission_button)
	var left_button: Button
	var right_button: Button
	var steering_button := Button.new()
	steering_button.text = "Direksiyon: OKLAR"
	steering_button.pressed.connect(func():
		steering_wheel_mode = not steering_wheel_mode
		steering_button.text = "Direksiyon: DOKUNMATİK" if steering_wheel_mode else "Direksiyon: OKLAR"
		if steering_wheel:
			steering_wheel.visible = steering_wheel_mode
		left_button.visible = not steering_wheel_mode
		right_button.visible = not steering_wheel_mode
	)
	settings_box.add_child(steering_button)
	var close_button := Button.new()
	close_button.text = "KAPAT"
	close_button.pressed.connect(func(): settings_panel.visible = false)
	settings_box.add_child(close_button)

	left_button = Button.new()
	left_button.text = "◀"
	left_button.anchor_left = 0.02
	left_button.anchor_right = 0.02
	left_button.anchor_top = 1.0
	left_button.anchor_bottom = 1.0
	left_button.offset_left = 0
	left_button.offset_right = 82
	left_button.offset_top = -94
	left_button.offset_bottom = -18
	left_button.button_down.connect(func(): _set_action("left", true))
	left_button.button_up.connect(func(): _set_action("left", false))
	left_button.visible = false
	layer.add_child(left_button)

	right_button = Button.new()
	right_button.text = "▶"
	right_button.anchor_left = 0.02
	right_button.anchor_right = 0.02
	right_button.anchor_top = 1.0
	right_button.anchor_bottom = 1.0
	right_button.offset_left = 88
	right_button.offset_right = 170
	right_button.offset_top = -94
	right_button.offset_bottom = -18
	right_button.button_down.connect(func(): _set_action("right", true))
	right_button.button_up.connect(func(): _set_action("right", false))
	right_button.visible = false
	layer.add_child(right_button)

	steering_wheel = SteeringWheel.new()
	steering_wheel.anchor_left = 0.02
	steering_wheel.anchor_top = 1.0
	steering_wheel.anchor_bottom = 1.0
	steering_wheel.offset_left = 8
	steering_wheel.offset_top = -264
	steering_wheel.offset_right = 258
	steering_wheel.offset_bottom = -14
	steering_wheel.steer_changed.connect(func(value: float): steering = value)
	layer.add_child(steering_wheel)

	clutch_pedal = PedalControl.new()
	clutch_pedal.pedal_label = "DEBR."
	clutch_pedal.anchor_left = 1.0
	clutch_pedal.anchor_right = 1.0
	clutch_pedal.anchor_top = 1.0
	clutch_pedal.anchor_bottom = 1.0
	clutch_pedal.offset_left = -310
	clutch_pedal.offset_right = -212
	clutch_pedal.offset_top = -132
	clutch_pedal.offset_bottom = -8
	clutch_pedal.pressed_changed.connect(func(value: bool): _set_action("clutch", value))
	clutch_pedal.visible = manual_mode
	layer.add_child(clutch_pedal)

	var brake_pedal := PedalControl.new()
	brake_pedal.pedal_label = "FREN"
	brake_pedal.anchor_left = 1.0
	brake_pedal.anchor_right = 1.0
	brake_pedal.anchor_top = 1.0
	brake_pedal.anchor_bottom = 1.0
	brake_pedal.offset_left = -210
	brake_pedal.offset_right = -112
	brake_pedal.offset_top = -132
	brake_pedal.offset_bottom = -8
	brake_pedal.pressed_changed.connect(func(value: bool): _set_action("brake", value))
	layer.add_child(brake_pedal)

	var gas_pedal := PedalControl.new()
	gas_pedal.pedal_label = "GAZ"
	gas_pedal.anchor_left = 1.0
	gas_pedal.anchor_right = 1.0
	gas_pedal.anchor_top = 1.0
	gas_pedal.anchor_bottom = 1.0
	gas_pedal.offset_left = -104
	gas_pedal.offset_right = -6
	gas_pedal.offset_top = -132
	gas_pedal.offset_bottom = -8
	gas_pedal.pressed_changed.connect(func(value: bool): _set_action("gas", value))
	layer.add_child(gas_pedal)

	var handbrake_button := Button.new()
	handbrake_button.text = "╱"
	handbrake_button.anchor_left = 1.0
	handbrake_button.anchor_right = 1.0
	handbrake_button.anchor_top = 1.0
	handbrake_button.anchor_bottom = 1.0
	handbrake_button.offset_left = -112
	handbrake_button.offset_right = -4
	handbrake_button.offset_top = -188
	handbrake_button.offset_bottom = -132
	handbrake_button.add_theme_font_size_override("font_size", 30)
	handbrake_button.button_down.connect(func(): _set_action("handbrake", true))
	handbrake_button.button_up.connect(func(): _set_action("handbrake", false))
	layer.add_child(handbrake_button)

	gear_shifter = GearShifter.new()
	gear_shifter.anchor_left = 1.0
	gear_shifter.anchor_right = 1.0
	gear_shifter.anchor_top = 0.0
	gear_shifter.anchor_bottom = 0.0
	gear_shifter.offset_left = -142
	gear_shifter.offset_right = -8
	gear_shifter.offset_top = 78
	gear_shifter.offset_bottom = 310
	gear_shifter.set_options(["1", "2", "3", "4", "5", "6", "R"] if manual_mode else ["D", "R", "N", "P"], "1" if manual_mode else "D")
	gear_shifter.gear_changed.connect(_on_gear_selected)
	layer.add_child(gear_shifter)

func _apply_transmission_mode() -> void:
	if gear_shifter:
		gear_shifter.set_options(["1", "2", "3", "4", "5", "6", "R"] if manual_mode else ["P", "R", "N", "D"], "1" if manual_mode else "D")
	if clutch_pedal:
		clutch_pedal.visible = manual_mode
	if gear_label:
		gear_label.text = "VİTES: " + ("1" if manual_mode else "D")

func _on_gear_selected(value: String) -> void:
	if manual_mode:
		if not touch_clutch:
			if gear_shifter:
				gear_shifter.selected = "R" if reverse_gear else str(gear)
				gear_shifter.queue_redraw()
			return
		if value == "R":
			if absf(speed) < 0.8:
				reverse_gear = true
				transmission_position = "R"
		else:
			gear = int(value)
			reverse_gear = false
			transmission_position = value
	else:
		if absf(speed) > 0.8 and value != "D":
			return
		transmission_position = value
		reverse_gear = value == "R"
	if gear_shifter:
		gear_shifter.selected = transmission_position if (not manual_mode or reverse_gear) else str(gear)
		gear_shifter.queue_redraw()

func _cycle_camera() -> void:
	if cameras.is_empty():
		return
	camera_mode = (camera_mode + 1) % cameras.size()
	cameras[camera_mode].make_current()
	var names := ["İÇ", "DIŞ", "ARKA"]
	camera_button.text = "KAMERA: " + names[camera_mode]

func _set_action(action: String, pressed: bool) -> void:
	match action:
		"left": touch_left = pressed
		"right": touch_right = pressed
		"gas": touch_gas = pressed
		"brake": touch_brake = pressed
		"clutch": touch_clutch = pressed
		"handbrake":
			touch_handbrake = pressed
			if pressed:
				speed = 0.0

func _physics_process(delta: float) -> void:
	var gas := Input.get_action_strength("ui_accept")
	var brake := Input.get_action_strength("ui_down")
	if touch_gas: gas = 1.0
	if touch_brake: brake = 1.0
	if touch_handbrake:
		gas = 0.0
		brake = 0.0
		speed = 0.0

	if not steering_wheel_mode:
		if Input.is_action_pressed("ui_left") or touch_left:
			steering = move_toward(steering, -1.0, delta * 2.5)
		elif Input.is_action_pressed("ui_right") or touch_right:
			steering = move_toward(steering, 1.0, delta * 2.5)
		else:
			steering = move_toward(steering, 0.0, delta * 3.0)

	var acceleration := 13.0
	var max_speed := 42.0
	if manual_mode:
		acceleration = 8.0 + float(gear) * 1.8
		max_speed = 12.0 + float(gear) * 7.0
		if reverse_gear:
			max_speed = 10.0
	else:
		gear = clampi(int(absf(speed) / 9.0) + 1, 1, 5)

	if not manual_mode and (transmission_position == "P" or transmission_position == "N"):
		gas = 0.0
	if not touch_handbrake:
		if brake > 0.0:
			# Fren pedalı yalnızca aracı yavaşlatır; geri vitese geçirmez.
			speed = move_toward(speed, 0.0, 24.0 * delta)
		elif gas > 0.0 and not (manual_mode and touch_clutch):
			var direction := -1.0 if reverse_gear else 1.0
			speed += direction * gas * acceleration * delta
		else:
			speed = move_toward(speed, 0.0, 1.4 * delta)
	else:
		speed = 0.0
	speed = clampf(speed, -4.0, max_speed)
	car.rotation.y -= steering * speed * 0.0018
	var forward := -car.global_transform.basis.z
	car.velocity = forward * speed
	car.velocity.y = -2.0
	car.move_and_slide()
	var shown_speed := roundi(absf(speed) * 3.6)
	speed_label.text = str(shown_speed) + " km/sa"
	# Sürüş mesafesi ilerledikçe skor artar.
	score_points += absf(speed) * delta * 0.25
	if score_label:
		score_label.text = "SKOR: " + str(roundi(score_points))
	# Motor devri gaz, hız ve seçili vitese göre değişir.
	var rpm_target := 850.0 + gas * 3900.0
	if manual_mode:
		if touch_clutch:
			rpm_target = 850.0 + gas * 3900.0
		else:
			var gear_limit := maxf(max_speed, 1.0)
			var load := clampf(absf(speed) / gear_limit, 0.0, 1.0)
			rpm_target = 850.0 + load * 5200.0 + gas * 650.0
	elif transmission_position == "P" or transmission_position == "N":
		rpm_target = 850.0 + gas * 1800.0
	else:
		var auto_load := clampf(absf(speed) / 42.0, 0.0, 1.0)
		rpm_target = 850.0 + auto_load * 4700.0 + gas * 900.0
	rpm = move_toward(rpm, clampf(rpm_target, 850.0, 6500.0), delta * 5200.0)
	rpm_label.text = "DEVİR: " + str(roundi(rpm)) + " d/d"
	gear_label.text = "VİTES: " + (transmission_position if not manual_mode else ("R" if reverse_gear else str(gear)))
	# Kokpitteki analog ibreler de canlı hız ve devir değerini takip eder.
	var speed_needle := car.get_node_or_null("HizGostergesiIbresi") as Node3D
	var rpm_needle := car.get_node_or_null("DevirGostergesiIbresi") as Node3D
	if speed_needle:
		speed_needle.rotation.z = lerpf(deg_to_rad(-125.0), deg_to_rad(125.0), clampf(shown_speed / 240.0, 0.0, 1.0))
	if rpm_needle:
		rpm_needle.rotation.z = lerpf(deg_to_rad(-125.0), deg_to_rad(125.0), clampf((rpm - 850.0) / 5650.0, 0.0, 1.0))
