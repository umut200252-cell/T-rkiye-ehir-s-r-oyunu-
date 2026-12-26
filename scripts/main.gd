extends Node3D
var car: CharacterBody3D
var speed := 0.0
var steering := 0.0
var speed_label: Label
var touch_left := false
var touch_right := false
var touch_gas := false
var touch_brake := false

func _ready() -> void:
	_build_world()
	_build_car()
	_build_ui()

func _build_world() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.65, 0.7, 0.8)
	env.ambient_light_energy = 0.8
	world_env.environment = env
	add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.2
	add_child(sun)
	_make_box("Road", Vector3(0, -0.15, -35), Vector3(12, 0.3, 120), Color(0.12, 0.13, 0.15))
	for side in [-1, 1]:
		_make_box("Sidewalk", Vector3(side * 7.2, 0.0, -35), Vector3(2.2, 0.35, 120), Color(0.42, 0.42, 0.4))
	for z in range(-90, 25, 10):
		_make_box("LaneMark", Vector3(0, 0.02, z), Vector3(0.18, 0.025, 4), Color(0.92, 0.88, 0.68))
	for i in range(12):
		var z := -i * 9.0
		for side in [-1, 1]:
			var h := 5.0 + float((i * 7) % 9)
			_make_box("Building", Vector3(side * (11.0 + float(i % 3) * 2.0), h * 0.5 - 0.1, z - 8), Vector3(5.0, h, 6.0), Color(0.34 + float(i % 3) * 0.04, 0.36, 0.39))

func _make_box(label: String, pos: Vector3, size: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = label
	body.position = pos
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mesh.material_override = mat
	body.add_child(mesh)
	var shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = size
	shape.shape = box_shape
	body.add_child(shape)
	add_child(body)

func _build_car() -> void:
	car = CharacterBody3D.new()
	car.position = Vector3(0, 0.65, 3)
	add_child(car)
	var shell := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.9, 0.65, 3.8)
	shell.mesh = mesh
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.28, 0.31, 0.35)
	paint.metallic = 0.65
	paint.roughness = 0.28
	shell.material_override = paint
	car.add_child(shell)
	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.55, 0.65, 1.8)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.08, 0.12, 0.16)
	cabin_mesh.material = glass
	cabin.mesh = cabin_mesh
	cabin.position = Vector3(0, 0.58, -0.15)
	car.add_child(cabin)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 4.2, 8.5)
	camera.rotation_degrees = Vector3(-17, 0, 0)
	camera.current = true
	car.add_child(camera)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 16)
	panel.custom_minimum_size = Vector2(300, 82)
	layer.add_child(panel)
	var vbox := VBoxContainer.new()
	panel.add_child(vbox)
	speed_label = Label.new()
	speed_label.text = "0 km/sa"
	speed_label.add_theme_font_size_override("font_size", 30)
	vbox.add_child(speed_label)
	var info := Label.new()
	info.text = "İSTANBUL • SÜRÜŞ PROTOTİPİ"
	vbox.add_child(info)
	var controls := HBoxContainer.new()
	controls.anchor_left = 0.5
	controls.anchor_top = 1.0
	controls.anchor_right = 0.5
	controls.anchor_bottom = 1.0
	controls.position = Vector2(-250, -95)
	controls.add_theme_constant_override("separation", 16)
	layer.add_child(controls)
	_add_hold_button(controls, "◀", "left")
	_add_hold_button(controls, "▶", "right")
	_add_hold_button(controls, "FREN", "brake")
	_add_hold_button(controls, "GAZ", "gas")

func _add_hold_button(parent: Control, caption: String, action: String) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(105, 62)
	button.button_down.connect(func(): _set_action(action, true))
	button.button_up.connect(func(): _set_action(action, false))
	parent.add_child(button)

func _set_action(action: String, pressed: bool) -> void:
	match action:
		"left": touch_left = pressed
		"right": touch_right = pressed
		"gas": touch_gas = pressed
		"brake": touch_brake = pressed

func _physics_process(delta: float) -> void:
	var gas := Input.get_action_strength("ui_accept")
	var brake := Input.get_action_strength("ui_down")
	if touch_gas: gas = 1.0
	if touch_brake: brake = 1.0
	if Input.is_action_pressed("ui_left") or touch_left:
		steering = move_toward(steering, -1.0, delta * 2.5)
	elif Input.is_action_pressed("ui_right") or touch_right:
		steering = move_toward(steering, 1.0, delta * 2.5)
	else:
		steering = move_toward(steering, 0.0, delta * 3.0)
	speed += gas * 13.0 * delta
	speed -= brake * 24.0 * delta
	if gas == 0.0 and brake == 0.0:
		speed = move_toward(speed, 0.0, 1.4 * delta)
	speed = clampf(speed, -4.0, 42.0)
	car.rotation.y -= steering * speed * 0.0018
	var forward := -car.global_transform.basis.z
	car.velocity = forward * speed
	car.velocity.y = -0.5
	car.move_and_slide()
	speed_label.text = str(roundi(absf(speed) * 3.6)) + " km/sa"
