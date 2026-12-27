extends Node3D
class_name CityBuilder
## Prosedürel şehir oluşturucu (Kartal-Pendik esintili)

func build() -> void:
	_build_environment()
	_build_roads()
	_build_buildings()
	_build_decorations()
	_add_safety_ground()

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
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
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 90.0
	add_child(sun)

func _build_roads() -> void:
	var road_color := Color(0.12, 0.13, 0.15)
	
	# Ana caddeler
	for z in range(-120, 121, 40):
		_make_box("AnaCadde", Vector3(0, 0.025, float(z)), Vector3(14, 0.05, 40), road_color, false)
	
	# Ara sokaklar
	for x in range(-100, 101, 40):
		_make_box("AraSokak", Vector3(float(x), 0.025, 0), Vector3(40, 0.05, 10), road_color, false)
	
	# Yol çizgileri
	for z in range(-115, 121, 10):
		_make_box("SeritCizgisi", Vector3(0, 0.025, float(z)), Vector3(0.18, 0.03, 4.5), Color(0.95, 0.88, 0.62), false)
	for x in range(-95, 101, 10):
		_make_box("SeritCizgisi", Vector3(float(x), 0.025, 0), Vector3(4.5, 0.03, 0.18), Color(0.95, 0.88, 0.62), false)
	
	# Yaya geçitleri
	for z in range(-80, 121, 40):
		for x in [-7.0, 7.0]:
			for stripe in range(5):
				_make_box("YayaGecidi", Vector3(x, 0.035, float(z + stripe * 1.4 - 3)), Vector3(1.5, 0.035, 0.75), Color(0.9, 0.9, 0.86), false)

func _build_buildings() -> void:
	for block_x in range(-2, 3):
		for block_z in range(-3, 4):
			var bx := float(block_x * 40 + 20)
			var bz := float(block_z * 40 + 20)
			
			for side in [-1, 1]:
				var height := 8.0 + float(abs(block_x * 3 + block_z * 5 + int(side)) % 5) * 2.2
				var building_color := Color(0.66, 0.59, 0.49) if (block_x + block_z) % 2 == 0 else Color(0.43, 0.51, 0.57)
				var building_x := bx + float(side) * 10.5
				
				_make_box("Apartman", Vector3(building_x, height * 0.5, bz), Vector3(9, height, 13), building_color)
				
				# Pencereler
				for floor_y in range(1, int(height / 2.4)):
					for window_x in [-2.8, 0.0, 2.8]:
						_make_box("CamPencere", Vector3(building_x + window_x, 1.35 + float(floor_y) * 2.2, bz - 6.56), Vector3(1.65, 1.15, 0.045), Color(0.12, 0.22, 0.30), false)
						_make_box("PencereCerceve", Vector3(building_x + window_x, 1.35 + float(floor_y) * 2.2, bz - 6.59), Vector3(1.78, 0.07, 0.06), Color(0.72, 0.70, 0.64), false)
				
				# Balkon
				if height > 10.0 and (block_x + block_z + int(side)) % 2 == 0:
					_make_box("BalkonZemini", Vector3(building_x, 3.0, bz - 7.0), Vector3(2.5, 0.12, 0.9), Color(0.42, 0.43, 0.42), false)
					_make_box("BalkonKorkuluk", Vector3(building_x, 3.45, bz - 7.38), Vector3(2.4, 0.78, 0.07), Color(0.16, 0.18, 0.20), false)
				
				_make_box("CatiSeridi", Vector3(building_x, height + 0.12, bz), Vector3(9.25, 0.24, 13.25), Color(0.28, 0.30, 0.32), false)
			
			# Dükkanlar
			_make_box("Dukkan", Vector3(bx, 2.0, bz + 11.0), Vector3(12, 4, 5), Color(0.38, 0.31, 0.26))
			_make_box("DukkanVitrin", Vector3(bx, 1.75, bz + 8.43), Vector3(8.5, 2.1, 0.06), Color(0.10, 0.22, 0.29), false)
			_make_box("DukkanTabela", Vector3(bx, 3.45, bz + 8.35), Vector3(8.8, 0.42, 0.16), Color(0.72, 0.12, 0.055), false)

func _build_decorations() -> void:
	# Ağaçlar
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
	
	# Sokak lambaları
	for z in range(-110, 121, 20):
		for side in [-1, 1]:
			_make_box("SokakLambasi", Vector3(float(side) * 10.0, 3.0, float(z)), Vector3(0.18, 6.0, 0.18), Color(0.18, 0.19, 0.2))
			_make_box("Lamba", Vector3(float(side) * 10.0, 6.1, float(z)), Vector3(1.2, 0.18, 0.35), Color(0.95, 0.83, 0.55))
	
	# Tabela
	_make_box("TabelaDiregi", Vector3(-10.5, 2.0, 10), Vector3(0.15, 4, 0.15), Color(0.22, 0.22, 0.22))
	_make_box("KartalPendikTabela", Vector3(-10.5, 3.5, 10), Vector3(3.8, 1.0, 0.18), Color(0.08, 0.32, 0.18))

func _add_safety_ground() -> void:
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
