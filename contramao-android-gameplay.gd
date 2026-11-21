extends Node3D

const PLAYER_GT = preload("res://assets/cupe-higgsfield.glb")
const PLAYER_SEDAN = preload("res://assets/seda-vinho.glb")
const PLAYER_CAR = preload("res://assets/sedan-sports-refinado.glb")
const POLICE_CAR = preload("res://assets/police-refinado.glb")
const RIVAL_RX7 = preload("res://assets/mazda-rx7.glb")
const PATROL_KAY = preload("res://assets/police-kay.glb")
const PINE = preload("res://assets/scots_pine.glb")
const OAK = preload("res://assets/atlantic_oak.glb")
const GREEN := Color("c6fa54")
const BLUE := Color("4de0ff")
const RED := Color("ff4b57")
const TRACK_RADIUS := 57.0
const LAPS := 2
const GATES := 8
const RAMP_ANGLES := [1.08, 3.84]
const HIGHWAY_WIDTH := 10.4

const TRACK_NAMES := ["BR-17", "Serra do Cedro", "Vale da Neblina", "Circuito procedural"]
const PAINT_COLORS := ["be3047", "259d89", "415fcc", "d79931", "c4cbd4"]
var track_choice := 0
var built_track := 0
var track_seed := 17
var built_seed := 17
var paint_choice := 0
var garage_car: Node3D
var garage_camera: Camera3D
var track_info: Label
var track_map: Control
var shuffle_track: Button
var city: Node3D
var action: Node3D
var car: CharacterBody3D
var camera: Camera3D
var marker: Node3D
var marker_beam: MeshInstance3D
var marker_ring: MeshInstance3D
var police: Array[Dictionary] = []
var net_snare := 0.0
var racers: Array[Dictionary] = []
var camera_heading := Vector3.FORWARD
var camera_look := Vector3.ZERO
var camera_roll := 0.0
var camera_jolt := 0.0
var skid: AudioStreamPlayer
const POLICE_RADIO: Array[AudioStream] = [
	preload("res://audio/radio_0.wav"),
	preload("res://audio/radio_1.wav"),
	preload("res://audio/radio_2.wav"),
	preload("res://audio/radio_3.wav"),
	preload("res://audio/radio_4.wav"),
	preload("res://audio/radio_5.wav"),
]
var police_radio: AudioStreamPlayer
var radio_index := 0
var radio_gap := 0.0
var music: AudioStreamPlayer
var rivals_audio: AudioStreamPlayer3D
var spotlight_pool: MeshInstance3D
var helicopter: Node3D
var tail_rotor: Node3D
var rotor: Node3D
var searchlight: SpotLight3D
var search_beam: MeshInstance3D
var tire_damage := 0.0
var speed := 0.0
var condition := 100.0
var boost := 100.0
var boost_recharge_delay := 0.0
var boost_empty := false
var nitro_jets: Array[CPUParticles3D] = []
var speed_dial: Control
var dial_speed := 0.0
var lap := 0
var last_angle := 0.0
var race_angle := 0.0
var jump_speed := 0.0
var airborne := false
var camera_load := 0.0
var start_countdown := 0.0
var countdown_label: Label
var race_message: Label
var message_time := 0.0
var race_position := 4
var brake_lamps: StandardMaterial3D
var steering_input := 0.0
var drift_blend := 0.0
var panels: Array[MeshInstance3D] = []
var panel_damage := [0.0, 0.0, 0.0, 0.0]
var checkpoint := 0
var elapsed := 0.0
var spawn_timer := 0.0
var playing := false
var impact_timer := 0.0
var chase_time := 0.0
var chassis: Node3D
var skid_marks: Array[Node3D] = []
var last_skid := Vector3.ZERO
var rubber: StandardMaterial3D
var wheel_nodes: Array[Node3D] = []
var engine: AudioStreamPlayer
var siren: AudioStreamPlayer
var rotor_sound: AudioStreamPlayer3D
var wind_sound: AudioStreamPlayer
var wind_streaks: CPUParticles3D
var cue: AudioStreamPlayer
var menu: Control
var hud: Control
var speed_label: Label
var speed_fx: Control
var boost_visual := 0.0
var mission_label: Label
var heat_label: Label
var health_bar: ProgressBar
var boost_bar: ProgressBar
var headline: Label
var intro_copy: Label
var play_button: Button
var compass: Label
var face_font := SystemFont.new()


func _ready() -> void:
	_setup_mobile_input()
	face_font.font_names = PackedStringArray(["Bahnschrift", "Segoe UI", "Arial"])
	_build_city()
	_build_interface()
	_build_audio()
	_prepare_run()
	_show_menu("CONTRAMÃO", "Prepare o GT e escolha onde correr.")


func _build_city() -> void:
	if is_instance_valid(city):
		remove_child(city)
		city.queue_free()
	city = Node3D.new()
	add_child(city)
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("030509")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("9ebbd7")
	environment.ambient_light_energy = 0.13
	environment.fog_enabled = true
	environment.fog_light_color = Color("0a111c")
	environment.fog_density = [0.024, 0.013, 0.035, 0.021][track_choice]
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	city.add_child(world_environment)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-50, -35, 0)
	light.light_color = Color("a5c7ff")
	light.light_energy = 0.17
	city.add_child(light)
	var ground := _material(Color("101b16"))
	var asphalt := _material(Color("adb7c7"))
	asphalt.roughness = 0.78
	asphalt.albedo_texture = preload("res://assets/asphalt_Diffuse.jpg")
	asphalt.normal_enabled = true
	asphalt.normal_texture = preload("res://assets/asphalt_nor_gl.jpg")
	asphalt.roughness_texture = preload("res://assets/asphalt_Rough.jpg")
	asphalt.uv1_scale = Vector3(5.0, 6.0, 1.0)
	var shoulder := asphalt.duplicate() as StandardMaterial3D
	shoulder.albedo_color = Color("777169")
	shoulder.roughness = 0.91
	var white := _material(Color("b2b5aa"), 0.15)
	var yellow := _material(Color("c8a84e"), 0.36)
	var rail := _material(Color("535c63"))
	var reflectors := _material(Color("ffd38a"), 0.85)
	_box(city, Vector3(220, 0.25, 220), Vector3(0, -0.27, 0), ground)
	_road_ribbon(13.2, 0.0, 0.026, shoulder)
	_road_ribbon(HIGHWAY_WIDTH, 0.0, 0.053, asphalt)
	_road_ribbon(0.10, -4.9, 0.059, white)
	_road_ribbon(0.10, 4.9, 0.059, white)
	for index in 80:
		var angle := TAU * index / 80.0
		_track_piece(angle, 0.12, 0.0, 0.069, 2.4, yellow)
		_track_piece(angle + 0.028, 0.11, 0.0, 0.076, 0.15, reflectors)
		for side in [-1.0, 1.0]:
			_track_piece(angle, 0.20, side * 6.2, 0.39, _track_point(angle - 0.04, side * 6.2).distance_to(_track_point(angle + 0.04, side * 6.2)) + 0.10, rail, true)
			_track_piece(angle, 0.14, side * 6.1, 0.59, 0.27, reflectors)
			if index % 2 == 0:
				var footing := _track_point(angle, side * 6.28)
				_box(city, Vector3(0.15, 0.76, 0.15), footing + Vector3.UP * 0.20, rail)
		if index % 10 == 4:
			_add_curve_sign(angle, white, rail)
	var dark := _material(Color("181c23"))
	for column in 12:
		for row in 2:
			_track_piece(0.0, 0.83, -4.565 + column * 0.83, 0.079 + row * 0.001,
				0.64, white if (row + column) % 2 == 0 else dark).position.z += row * 0.64 - 0.32
	for angle in _track_ramps():
		var ramp := _track_piece(angle, 2.85, -2.15, 0.47, 5.0, rail)
		ramp.rotation.x = -0.16
		_track_piece(angle + 0.095, 1.75, -2.15, 0.34, 0.85, yellow, true)
	_build_woods()
	_build_grass()
	if camera == null:
		camera = Camera3D.new()
		camera.fov = 58.0
		camera.far = 165.0
		add_child(camera)
		camera.make_current()
	built_track = track_choice
	built_seed = track_seed

func _add_curve_sign(angle: float, face: Material, post: Material) -> void:
	var sign := Node3D.new()
	sign.position = _track_point(angle, 7.4)
	sign.rotation.y = -angle
	city.add_child(sign)
	_box(sign, Vector3(0.08, 1.78, 0.08), Vector3(0, 0.77, 0), post)
	_box(sign, Vector3(0.78, 0.48, 0.06), Vector3(0, 1.64, 0), face)
	var arrow := Label3D.new()
	arrow.text = "‹‹"
	arrow.font_size = 90
	arrow.pixel_size = 0.005
	arrow.modulate = Color("20242a")
	arrow.outline_size = 0
	arrow.position = Vector3(0, 1.64, -0.034)
	arrow.rotation.y = PI
	sign.add_child(arrow)

func _track_angle(point: Vector3) -> float:
	return fposmod(atan2(point.z, point.x), TAU)


func _track_radius_at(angle: float) -> float:
	match track_choice:
		1:
			return 55.0 + 12.0 * cos(angle * 2.0) - 3.0 * cos(angle * 3.0)
		2:
			return 58.0 - 7.0 * cos(angle * 2.0) + 5.0 * cos(angle * 3.0)
		3:
			var long_bend := 8.5 + 3.5 * sin(float(track_seed) * 2.399963)
			var short_bend := 4.0 * sin(float(track_seed) * 1.414214)
			return 57.0 + long_bend * cos(angle * 2.0) + short_bend * cos(angle * 3.0)
	return TRACK_RADIUS


func _track_ramps() -> Array:
	match track_choice:
		1:
			return [0.68, 4.42]
		2:
			return [1.77, 5.10]
		3:
			var offset := sin(float(track_seed) * 0.81) * 0.29
			return [1.18 + offset, 4.10 - offset]
	return RAMP_ANGLES

func _track_heading(angle: float, lane := 0.0) -> float:
	var tangent := _track_point(angle + 0.002, lane) - _track_point(angle - 0.002, lane)
	return atan2(tangent.x, tangent.z)

func _track_point(angle: float, lane := 0.0) -> Vector3:
	return Vector3(cos(angle), 0.0, sin(angle)) * (_track_radius_at(angle) + lane)


func _track_piece(angle: float, width: float, lane: float, height: float,
		length: float, material: Material, solid := false) -> MeshInstance3D:
	var piece := _box(city, Vector3(width, 0.68 if solid else 0.04, length),
		_track_point(angle, lane) + Vector3.UP * height, material, solid)
	piece.rotation.y = _track_heading(angle, lane)
	return piece


func _road_ribbon(width: float, offset: float, elevation: float, material: Material) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for index in 241:
		var angle := TAU * index / 240.0
		for side in [-1.0, 1.0]:
			surface.set_normal(Vector3.UP)
			surface.set_tangent(Plane(Vector3(cos(angle), 0.0, sin(angle)), 1.0))
			surface.set_uv(Vector2((side + 1.0) * 0.5, index * 0.12))
			surface.add_vertex(_track_point(angle, offset + side * width * 0.5) + Vector3.UP * elevation)
	var ribbon := MeshInstance3D.new()
	ribbon.mesh = surface.commit()
	ribbon.material_override = material
	(material as BaseMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	city.add_child(ribbon)


func _build_woods() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = track_seed if track_choice == 3 else 17 + track_choice * 11
	var pines: Array[Transform3D] = []
	var oaks: Array[Transform3D] = []
	for index in 156:
		var angle := TAU * index / 156.0 + random.randf_range(-0.016, 0.016)
		var lane := random.randf_range(10.0, 25.0) * (1.0 if index % 2 == 0 else -1.0)
		var tree_scale := random.randf_range(0.65, 1.18)
		var pose := Transform3D(Basis(Vector3.UP, random.randf_range(0.0, TAU)).scaled(Vector3.ONE * tree_scale),
			_track_point(angle, lane))
		if index % 3 == 0:
			oaks.append(pose)
		else:
			pines.append(pose)
	_batch_tree_scene(PINE, pines)
	_batch_tree_scene(OAK, oaks)

func _batch_tree_scene(scene: PackedScene, placements: Array[Transform3D]) -> void:
	var source := scene.instantiate() as Node3D
	add_child(source)
	for node in source.find_children("*", "MeshInstance3D", true, false):
		var part := node as MeshInstance3D
		var local := source.global_transform.affine_inverse() * part.global_transform
		var transforms: Array[Transform3D] = []
		for placement in placements:
			transforms.append(placement * local)
		_forest_batch(part.mesh, transforms)
	source.queue_free()

func _build_grass() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = track_seed if track_choice == 3 else 17 + track_choice * 112
	for shade in [Color("354a29"), Color("53623a")]:
		var material := _material(shade)
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for blade in 5:
			var yaw := random.randf_range(0.0, TAU)
			var width := Vector3(cos(yaw), 0, sin(yaw)) * random.randf_range(0.025, 0.048)
			var root := Vector3(random.randf_range(-0.22, 0.22), 0, random.randf_range(-0.22, 0.22))
			surface.add_vertex(root - width)
			surface.add_vertex(root + width)
			surface.add_vertex(root + width * 1.5 + Vector3.UP * random.randf_range(0.22, 0.55))
		surface.generate_normals()
		surface.set_material(material)
		var placements: Array[Transform3D] = []
		for index in 1400:
			var angle := TAU * index / 1400.0 + random.randf_range(-0.012, 0.012)
			var lane := random.randf_range(6.85, 13.7) * (-1.0 if index % 2 == 0 else 1.0)
			var scale_factor := random.randf_range(0.65, 1.30)
			var basis := Basis(Vector3.UP, random.randf_range(0.0, TAU)).scaled(Vector3.ONE * scale_factor)
			placements.append(Transform3D(basis, _track_point(angle, lane) + Vector3.DOWN * 0.14))
		_forest_batch(surface.commit(), placements)

func _forest_batch(mesh: Mesh, transforms: Array[Transform3D]) -> void:
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = mesh
	batch.instance_count = transforms.size()
	for index in transforms.size():
		batch.set_instance_transform(index, transforms[index])
	var renderer := MultiMeshInstance3D.new()
	renderer.multimesh = batch
	city.add_child(renderer)


func _material(color: Color, emission := 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.6
	if emission > 0:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = emission
	return material


func _box(parent: Node3D, size: Vector3, position: Vector3, material: Material,
		solid := false) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var geometry := BoxMesh.new()
	geometry.size = size
	mesh.mesh = geometry
	mesh.material_override = material
	mesh.position = position
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mesh)
	if solid:
		var body := StaticBody3D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		mesh.add_child(body)
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = size
		shape.shape = box
		body.add_child(shape)
	return mesh


func _car_finish(atlas: Texture2D, tint: Color, metallic: float, kind: int) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = preload("res://assets/car_finish.gdshader")
	if atlas != null:
		material.set_shader_parameter("atlas", atlas)
		material.set_shader_parameter("material_mask", atlas)
	material.set_shader_parameter("paint_color", tint)
	material.set_shader_parameter("paint_metallic", metallic)
	material.set_shader_parameter("surface_kind", kind)
	return material

func _make_car(scene: PackedScene, police_car: bool, tint := Color.TRANSPARENT, metallic := 0.34) -> CharacterBody3D:
	var body := CharacterBody3D.new()
	body.motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	body.collision_layer = 2
	body.collision_mask = 3
	action.add_child(body)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.65, 0.84, 3.0)
	shape.position.y = 0.49
	shape.shape = box
	body.add_child(shape)
	var model := scene.instantiate() as Node3D
	if scene == PLAYER_GT:
		box.size = Vector3(1.85, 0.84, 4.35)
	elif scene == PLAYER_SEDAN:
		model.rotation.y = PI
		box.size = Vector3(1.82, 0.84, 3.22)
	elif scene == RIVAL_RX7:
		box.size = Vector3(1.75, 0.84, 4.10)
	elif scene == PATROL_KAY:
		model.scale = Vector3(3.9, 3.9, 3.9)
		model.position.y = 0.238
		box.size = Vector3(1.60, 0.84, 3.55)
	else:
		model.scale = Vector3(1.42, 1.27, 1.50)
	_prepare_wheels(model, scene)
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		var kind := 1 if String(mesh.name).begins_with("wheel-") else (0 if tint.a > 0.0 else 2)
		for index in mesh.mesh.get_surface_count():
			var original := mesh.get_active_material(index) as StandardMaterial3D
			if scene == PATROL_KAY:
				pass  # liveria original da viatura preservada
			elif scene == RIVAL_RX7 and tint.a > 0.0 and original != null and original.resource_name.begins_with("Body_paint"):
				var paint := original.duplicate() as StandardMaterial3D
				paint.albedo_color = tint
				paint.metallic = metallic
				paint.roughness = 0.32
				mesh.set_surface_override_material(index, paint)
			elif scene == RIVAL_RX7 and original != null and original.albedo_texture != null:
				var finish_kind := 1 if String(mesh.name).begins_with("wheel-") else 4
				mesh.set_surface_override_material(index, _car_finish(original.albedo_texture, tint, metallic, finish_kind))
			elif scene == PLAYER_GT and tint.a > 0.0 and original != null and original.resource_name == "Competition_Paint":
				var painted := original.duplicate() as StandardMaterial3D
				painted.albedo_color = tint
				painted.metallic = metallic
				mesh.set_surface_override_material(index, painted)
			elif (scene == PLAYER_SEDAN or scene == PLAYER_GT) and tint.a > 0.0 and original != null and original.albedo_texture != null:
				mesh.set_surface_override_material(index, _car_finish(original.albedo_texture, tint, metallic, 4))
			elif scene != PLAYER_SEDAN and scene != PLAYER_GT and original != null and original.albedo_texture != null:
				mesh.set_surface_override_material(index, _car_finish(original.albedo_texture, tint, metallic, kind))
	var visual := Node3D.new()
	visual.name = "Chassis"
	body.add_child(visual)
	visual.add_child(model)
	var rear_shift := 0.0
	var front_shift := 0.0
	if scene == PLAYER_GT or scene == RIVAL_RX7 or scene == PATROL_KAY:
		var bounds := _local_bounds(body)
		rear_shift = bounds.position.z + 1.625
		front_shift = bounds.end.z - 1.625
	_add_headlights(body, not police_car, true, front_shift)
	_add_rear_details(visual, not police_car, tint, rear_shift)
	if not police_car:
		chassis = visual
		for node in model.find_children("wheel-*", "Node3D", true, false):
			wheel_nodes.append(node as Node3D)
	return body


func _add_rear_details(visual: Node3D, player: bool, tint: Color, rear_shift := 0.0) -> void:
	var lens := _material(Color("be1531"), 1.15)
	if player:
		brake_lamps = lens
	var trim := _material(Color("201d24"))
	for side in [-1.0, 1.0]:
		var x: float = side * 0.56
		var housing := _box(visual, Vector3(0.40, 0.115, 0.064), Vector3(x, 0.55, -1.58 + rear_shift), trim)
		housing.rotation.y = side * 0.14
		var light := _box(visual, Vector3(0.36, 0.085, 0.026), Vector3(x, 0.55, -1.62 + rear_shift), lens)
		light.rotation.y = side * 0.14
	var plate := _box(visual, Vector3(0.39, 0.13, 0.027), Vector3(0, 0.38, -1.65 + rear_shift),
		_material(Color("dfe5e5"), 0.25))
	var lettering := Label3D.new()
	lettering.text = "BR17-01" if player else ["BR17-22", "BR17-35", "BR17-47", "BR17-09"][absi(tint.to_html().hash()) % 4]
	lettering.font_size = 40
	lettering.pixel_size = 0.00155
	lettering.outline_size = 0
	lettering.modulate = Color("141820")
	lettering.position = Vector3(0, 0, -0.015)
	lettering.rotation.y = PI
	plate.add_child(lettering)

func _add_headlights(body: Node3D, player: bool, integrated_lens: bool, front_shift := 0.0) -> void:
	var lens := _material(Color("e1ecff"), 2.0)
	for side in [-1.0, 1.0]:
		var lamp_position := Vector3(side * 0.56, 0.55, 1.65 + front_shift)
		if not integrated_lens:
			_box(body, Vector3(0.31, 0.11, 0.05), lamp_position, lens)
		var beam := SpotLight3D.new()
		beam.position = lamp_position + Vector3(0, 0, 0.05)
		beam.rotation = Vector3(-0.09, PI, 0)
		beam.light_color = Color("e1ecff")
		beam.light_energy = 5.8 if player else 1.7
		beam.spot_range = 46.0 if player else 26.0
		beam.spot_angle = 29.0
		body.add_child(beam)


func _prepare_wheels(model: Node3D, scene: PackedScene) -> void:
	if scene != RIVAL_RX7 and scene != PATROL_KAY:
		return
	for node in model.find_children("*", "Node3D", true, false):
		var wheel := node as Node3D
		var renamed := _wheel_name(scene, String(wheel.name))
		if renamed.is_empty():
			continue
		var ancestor := wheel.get_parent()
		while ancestor != null and ancestor != model and String(ancestor.name) != renamed:
			ancestor = ancestor.get_parent()
		if ancestor != null and String(ancestor.name) == renamed:
			continue
		wheel.name = renamed
	for node in model.find_children("wheel-*", "Node3D", true, false):
		var wheel := node as Node3D
		wheel.set_meta("spin_axis", _spin_axis(model, wheel))


func _wheel_name(scene: PackedScene, original: String) -> String:
	if scene == RIVAL_RX7:
		match original:
			"FL": return "wheel-front-left"
			"FR": return "wheel-front-right"
			"RL": return "wheel-rear-left"
			"RR": return "wheel-rear-right"
	elif scene == PATROL_KAY:
		match original:
			"car_police_wheel_front_left": return "wheel-front-left"
			"car_police_wheel_front_right": return "wheel-front-right"
			"car_police_wheel_rear_left": return "wheel-rear-left"
			"car_police_wheel_rear_right": return "wheel-rear-right"
	return ""


func _spin_axis(model: Node3D, wheel: Node3D) -> Vector3:
	# Eixo local da roda que corresponde ao eixo do aro no espaço do carro.
	var box := AABB()
	var has_box := false
	if wheel is MeshInstance3D:
		box = (wheel as MeshInstance3D).get_aabb()
		has_box = true
	else:
		for node in wheel.find_children("*", "MeshInstance3D", true, false):
			var mesh := node as MeshInstance3D
			var local_box := _relative_xf(wheel, mesh) * mesh.get_aabb()
			if has_box:
				box = box.merge(local_box)
			else:
				box = local_box
				has_box = true
	if not has_box:
		return Vector3.RIGHT
	var thin := Vector3.RIGHT
	var smallest := box.size.x
	if box.size.y < smallest:
		smallest = box.size.y
		thin = Vector3.UP
	if box.size.z < smallest:
		thin = Vector3.BACK
	var axle := (_relative_xf(model, wheel).basis * thin).normalized()
	if axle.x < 0.0:
		thin = -thin
	return thin


func _relative_xf(root: Node, node: Node) -> Transform3D:
	var xf := Transform3D.IDENTITY
	if node is Node3D:
		xf = (node as Node3D).transform
	var runner := node.get_parent()
	while runner != null and runner != root:
		if runner is Node3D:
			xf = (runner as Node3D).transform * xf
		runner = runner.get_parent()
	return xf


func _local_bounds(root: Node3D) -> AABB:
	var result := AABB()
	var has_result := false
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		var box := _relative_xf(root, mesh) * mesh.get_aabb()
		if has_result:
			result = result.merge(box)
		else:
			result = box
			has_result = true
	return result


func _spin_wheel(wheel: Node3D, angle: float) -> void:
	var axis: Vector3 = wheel.get_meta("spin_axis", Vector3.RIGHT)
	wheel.rotate_object_local(axis, angle)


func _prepare_run() -> void:
	boost_visual = 0.0
	skid_marks.clear()
	last_skid = Vector3.ZERO
	rubber = _material(Color("101218"))
	if action != null:
		action.queue_free()
	action = Node3D.new()
	add_child(action)
	police.clear()
	racers.clear()
	tire_damage = 0.0
	net_snare = 0.0
	wheel_nodes.clear()
	panels.clear()
	panel_damage = [0.0, 0.0, 0.0, 0.0]
	car = _make_car(PLAYER_GT, false, _selected_paint())
	car.position = _track_point(0.0, -1.8)
	car.rotation.y = 0.0
	for name in ["panel-front", "panel-rear", "panel-right", "panel-left"]:
		var panel := chassis.find_child(name, true, false) as MeshInstance3D
		panel.set_meta("rest_height", panel.position.y)
		panels.append(panel)
	_build_nitro()
	_build_wind()
	_build_helicopter()
	_spawn_racers()
	camera_heading = car.basis.z
	camera_look = car.position + camera_heading * 4.1 + Vector3.UP * 0.75
	camera.position = car.position - camera_heading * 3.55 + Vector3.UP * 1.97
	camera_roll = 0.0
	camera_jolt = 0.0
	marker = Node3D.new()
	action.add_child(marker)
	var torus := TorusMesh.new()
	torus.inner_radius = 2.1
	torus.outer_radius = 2.4
	torus.rings = 20
	torus.ring_segments = 10
	marker_ring = MeshInstance3D.new()
	marker_ring.mesh = torus
	marker_ring.position.y = 0.22
	marker.add_child(marker_ring)
	marker_beam = _box(marker, Vector3(0.13, 5.1, 0.13),
		Vector3(0, 2.6, 0), _material(GREEN, 0.8))
	speed = 0
	condition = 100
	boost = 100
	boost_empty = false
	boost_recharge_delay = 0.0
	dial_speed = 0.0
	lap = 0
	last_angle = _track_angle(car.position)
	race_angle = 0.0
	jump_speed = 0.0
	airborne = false
	camera_load = 0.0
	steering_input = 0.0
	drift_blend = 0.0
	Engine.time_scale = 1.0
	checkpoint = 0
	elapsed = 0
	spawn_timer = 1.4
	impact_timer = 0
	chase_time = 0
	_update_marker()
	_camera_step(1.0)


func _start_grid() -> void:
	_start_run()
	start_countdown = 3.0
	countdown_label.text = "3"
	countdown_label.show()
	cue.play()


func _start_run() -> void:
	if built_track != track_choice or (track_choice == 3 and built_seed != track_seed):
		_build_city()
	start_countdown = 0.0
	message_time = 0.0
	race_position = 4
	countdown_label.hide()
	race_message.hide()
	_prepare_run()
	menu.hide()
	hud.show()
	playing = true
	engine.play()
	siren.play()
	rotor_sound = AudioStreamPlayer3D.new()
	rotor_sound.stream = _wave(1.0, true, "rotor")
	rotor_sound.unit_size = 17.0
	rotor_sound.max_distance = 100.0
	rotor_sound.volume_db = -8.0
	helicopter.add_child(rotor_sound)
	rotor_sound.play()
	wind_sound.play()
	skid.play()
	radio_index = 0
	radio_gap = 0.9
	music.play()


func _physics_process(delta: float) -> void:
	if not playing:
		return
	if start_countdown > 0.0:
		var previous := ceili(start_countdown)
		start_countdown = maxf(0.0, start_countdown - delta)
		chase_time += delta
		_update_helicopter(delta)
		_update_hud()
		if ceili(start_countdown) != previous:
			cue.play()
			countdown_label.text = str(ceili(start_countdown))
		if start_countdown == 0.0:
			countdown_label.hide()
			_race_notice("VAI!")
		return
	message_time = maxf(0.0, message_time - delta)
	race_message.visible = message_time > 0.0
	elapsed += delta
	chase_time += delta
	impact_timer = maxf(0.0, impact_timer - delta)
	var throttle := maxf(float(_held(KEY_W, KEY_UP)), Input.get_action_strength("mobile_gas")) - maxf(float(_held(KEY_S, KEY_DOWN)), Input.get_action_strength("mobile_brake"))
	var steering_target := clampf(float(_held(KEY_A, KEY_LEFT)) - float(_held(KEY_D, KEY_RIGHT)) - Input.get_axis("mobile_left", "mobile_right"), -1.0, 1.0)
	var steer_rate := lerpf(7.5, 4.8, clampf(absf(speed) / 30.0, 0.0, 1.0))
	steering_input = move_toward(steering_input, steering_target, delta * steer_rate)
	var steer := steering_input
	var accelerating := throttle > 0.0
	brake_lamps.emission_energy_multiplier = 3.3 if throttle < 0.0 and speed > 0.6 else 1.15
	var using_boost := accelerating and (Input.is_physical_key_pressed(KEY_SHIFT) or Input.is_action_pressed("mobile_nitro")) and boost > 0.0 and not boost_empty and not airborne
	var drifting := (Input.is_physical_key_pressed(KEY_CTRL) or Input.is_action_pressed("mobile_drift")) and absf(speed) > 7.0
	drift_blend = move_toward(drift_blend, float(drifting), delta * (4.2 if drifting else 2.8))
	camera_roll = lerpf(camera_roll, -steer * (0.065 if drifting else 0.036), minf(delta * 5.0, 1.0))
	var slip := absf(car.velocity.dot(car.basis.x))
	var squeal := clampf((slip - 1.2) / 7.0, 0.0, 1.0)
	if drifting:
		squeal = maxf(squeal, absf(steer) * 0.55)
	skid.volume_db = lerpf(skid.volume_db, lerpf(-65.0, -15.0, squeal), minf(delta * 9.0, 1.0))
	skid.pitch_scale = 0.75 + absf(speed) * 0.015
	var on_shoulder := absf(Vector2(car.position.x, car.position.z).length() - _track_radius_at(_track_angle(car.position))) > 5.4
	tire_damage = maxf(0.0, tire_damage - delta)
	var forward := car.basis.z
	var longitudinal := car.velocity.dot(forward)
	var lateral := car.velocity.dot(car.basis.x)
	var pace := absf(longitudinal)
	var drive := 0.0
	if accelerating:
		drive = (20.0 if using_boost else 12.8) * clampf(1.0 - longitudinal / 48.0, 0.0, 1.0)
	elif throttle < 0.0:
		drive = -18.0 if longitudinal > 0.35 else -4.5 * clampf(1.0 + longitudinal / 7.0, 0.0, 1.0)
	if net_snare > 0.0 and using_boost:
		net_snare = 0.0
		_race_notice("REDE SOLTA!")
		cue.play()
	var drag := (0.27 if on_shoulder else 0.07) + (0.22 if tire_damage > 0.0 else 0.0)
	if net_snare > 0.0:
		drag += 1.8
		drive *= 0.48
	longitudinal += drive * delta
	longitudinal = move_toward(longitudinal, 0.0, (0.30 + pace * drag + pace * pace * 0.005 + (3.2 if drifting else 0.0)) * delta)
	if using_boost:
		boost = maxf(0.0, boost - 32.0 * delta)
		boost_recharge_delay = 0.85
		boost_empty = is_zero_approx(boost)
	else:
		boost_recharge_delay = maxf(0.0, boost_recharge_delay - delta)
		if boost_recharge_delay == 0.0:
			boost = minf(100.0, boost + 13.0 * delta)
			if boost >= 18.0:
				boost_empty = false
	boost_visual = lerpf(boost_visual, float(using_boost), 1.0 - exp(-delta * 9.0))
	for jet in nitro_jets:
		jet.emitting = using_boost
	dial_speed = lerpf(dial_speed, absf(speed) * 3.6, 1.0 - exp(-delta * 12.0))
	var max_steer := lerpf(0.52, 0.14, smoothstep(5.0, 30.0, pace))
	var yaw := longitudinal * tan(steer * max_steer) / 2.65
	var grip := (12.8 if not on_shoulder else 5.0) * lerpf(1.0, 0.31, drift_blend)
	if tire_damage > 0.0 or airborne:
		grip *= 0.48
	var yaw_limit := lerpf(grip * 0.86, 18.5, drift_blend) / maxf(pace, 4.0)
	yaw = clampf(yaw, -yaw_limit, yaw_limit)
	if airborne:
		yaw *= 0.12
	car.rotation.y += yaw * delta
	var momentum := forward * longitudinal + forward.cross(Vector3.UP) * -lateral
	var side := car.basis.x
	var lateral_speed := momentum.dot(side)
	car.velocity = momentum + side * (move_toward(lateral_speed, 0.0, grip * delta) - lateral_speed)
	speed = car.velocity.dot(car.basis.z)
	_update_jump(delta)
	var before_impact := car.velocity
	car.move_and_slide()
	if car.get_slide_collision_count() > 0 and impact_timer <= 0.0:
		var hit := car.get_slide_collision(0)
		var relative_speed := (before_impact - hit.get_collider_velocity()).dot(-hit.get_normal())
		if relative_speed > 3.5:
			_crumple(car.to_local(hit.get_position()), relative_speed)
	if not airborne and car.position.y != 0.0:
		car.position.y = 0.0
	camera_load = lerpf(camera_load, drive / 18.0, 1.0 - exp(-delta * 5.0))
	_update_chassis(delta, drive, yaw)
	for wheel in wheel_nodes:
		_spin_wheel(wheel, speed * delta * 2.5)
	_update_racers(delta)
	_update_police(delta)
	_update_police_radio(delta)
	_update_helicopter(delta)
	_update_progress()
	_update_race_position()
	_camera_step(delta)
	_update_hud()
	engine.pitch_scale = 0.64 + absf(speed) / 28.0 + (0.10 if accelerating else 0.0)
	engine.volume_db = lerpf(engine.volume_db, -13.0 if accelerating else -22.0, minf(delta * 5.0, 1.0))
	if playing and condition <= 0:
		_show_menu("CARRO QUEBRADO", "Reinicie para tentar completar o circuito.")


func _update_chassis(delta: float, drive: float, yaw: float) -> void:
	var weight := 1.0 - exp(-delta * 7.0)
	chassis.rotation.x = lerpf(chassis.rotation.x, clampf(-drive * 0.0035, -0.07, 0.08), weight)
	chassis.rotation.z = lerpf(chassis.rotation.z, clampf(yaw * speed * 0.009, -0.12, 0.12), weight)
	var sliding := absf(car.velocity.dot(car.basis.x)) > 1.6
	if airborne or not sliding or absf(speed) < 6.0:
		last_skid = Vector3.ZERO
		return
	var previous := last_skid
	if previous != Vector3.ZERO and previous.distance_to(car.position) < 0.45:
		return
	last_skid = car.position
	if previous == Vector3.ZERO:
		return
	var direction := previous.direction_to(car.position)
	for side in [-1.0, 1.0]:
		var center: Vector3 = (previous + car.position) * 0.5 + car.basis.x * side * 0.69 - car.basis.z * 1.0
		center.y = 0.071
		var mark := _box(action, Vector3(0.14, 0.004, previous.distance_to(car.position) + 0.09), center, rubber)
		mark.rotation.y = atan2(direction.x, direction.z)
		skid_marks.append(mark)
	if skid_marks.size() > 360:
		skid_marks.pop_front().queue_free()


func _held(key: Key, alternate: Key) -> bool:
	return Input.is_physical_key_pressed(key) or Input.is_physical_key_pressed(alternate)


func _camera_step(delta: float) -> void:
	var pace := clampf(absf(speed) / 37.0, 0.0, 1.0)
	camera_heading = camera_heading.lerp(car.basis.z, 1.0 - exp(-delta * 4.7)).normalized()
	if camera_heading.is_zero_approx():
		camera_heading = car.basis.z
	var lateral := Vector3.UP.cross(camera_heading)
	var target := car.position + camera_heading * lerpf(3.5, 7.5, pace) + Vector3.UP * 0.72
	target += lateral * steering_input * lerpf(0.35, 1.60, pace)
	camera_look = camera_look.lerp(target, 1.0 - exp(-delta * 9.0))
	camera_jolt = move_toward(camera_jolt, 0.0, delta * 3.2)
	var shake := Vector3(sin(chase_time * 63), cos(chase_time * 51), 0) * camera_jolt * 0.21
	var view := (car.position - camera_heading * (lerpf(3.55, 4.70, pace) + camera_load * 0.55)
		+ Vector3.UP * (lerpf(1.97, 1.90, pace) + (0.5 if airborne else 0.0)) + lateral * (0.34 - steering_input * pace * 0.58 + camera_roll * 3.0) + shake)
	var origin := car.position + Vector3.UP * 1.25
	var query := PhysicsRayQueryParameters3D.create(origin, view, 1)
	var obstruction := get_world_3d().direct_space_state.intersect_ray(query)
	if not obstruction.is_empty():
		view = obstruction.position + obstruction.normal * 0.32
	camera.position = camera.position.lerp(view, 1.0 - exp(-delta * 8.2))
	camera.look_at(camera_look)
	camera.rotate_object_local(Vector3.FORWARD, camera_roll)
	camera.fov = lerpf(57.0, 70.0, pace) + camera_load * 3.5 + boost_visual * 11.0

func _update_jump(delta: float) -> void:
	if not airborne and speed > 10.0:
		var angle := _track_angle(car.position)
		var lane := Vector2(car.position.x, car.position.z).length() - _track_radius_at(_track_angle(car.position))
		for ramp in _track_ramps():
			if absf(wrapf(angle - ramp, -PI, PI)) < 0.028 and absf(lane + 2.15) < 1.38:
				airborne = true
				jump_speed = clampf(speed * 0.32, 4.8, 8.4)
				Engine.time_scale = 0.44
				break
	if not airborne:
		return
	jump_speed -= 13.0 * delta
	if jump_speed < 0.0 and car.position.y + jump_speed * delta <= 0.0:
		airborne = false
		Engine.time_scale = 1.0
		camera_jolt = 0.48
		return
	car.velocity.y = jump_speed


func _crumple(local_hit: Vector3, severity: float) -> void:
	var index := 0 if local_hit.z > 0.0 else 1
	if absf(local_hit.x) > absf(local_hit.z) * 0.8:
		index = 2 if local_hit.x < 0.0 else 3
	var panel := panels[index]
	panel_damage[index] = minf(panel_damage[index] + severity * 0.032, 1.0)
	var damage: float = panel_damage[index]
	panel.rotation.y = damage * (0.52 if index % 2 == 0 else -0.52)
	panel.position.y = float(panel.get_meta("rest_height")) - damage * 0.17
	panel.scale.x = 1.0 - damage * 0.32
	if damage > 0.78 and panel.visible:
		var debris := MeshInstance3D.new()
		debris.mesh = panel.mesh
		debris.material_override = panel.material_override
		action.add_child(debris)
		debris.global_transform = panel.global_transform
		var fall := create_tween().set_parallel(true)
		fall.tween_property(debris, "position", debris.position - car.basis.z * 2.5 + Vector3.DOWN * 0.18, 0.48)
		fall.tween_property(debris, "rotation:z", 1.9, 0.48)
		fall.chain().tween_callback(debris.queue_free).set_delay(2.0)
		panel.hide()
	if index >= 2 and severity > 9.0:
		tire_damage = maxf(tire_damage, damage * 6.0)
	condition = maxf(0.0, condition - severity * 0.78)
	impact_timer = 0.30
	camera_jolt = clampf(severity * 0.095, 0.25, 1.25)
	_sparks(car.to_global(local_hit), Color("ffb35c"), 11)


func _update_marker() -> void:
	marker.position = _track_point(TAU * (checkpoint + 1) / GATES)
	marker.visible = false


func _update_progress() -> void:
	var angle := _track_angle(car.position)
	var step := wrapf(angle - last_angle, -PI, PI)
	last_angle = angle
	race_angle += step
	var next_gate := TAU * (lap * GATES + checkpoint + 1) / GATES
	if race_angle + 0.0001 < next_gate:
		return
	checkpoint += 1
	if checkpoint == GATES:
		lap += 1
		checkpoint = 0
		cue.play()
		if lap == LAPS:
			_update_race_position()
			_show_menu("LINHA DE CHEGADA", "%d voltas em %.1f s  •  %dº lugar" % [LAPS, elapsed, race_position])
			return
	_update_marker()

func _spawn_racers() -> void:
	for index in 3:
		var tint: Color = [Color("259d89"), Color("415fcc"), Color("d79931")][index]
		var finish: float = [0.56, 0.12, 0.41][index]
		var body := _make_car(PLAYER_GT, true, tint, finish)
		var wing := body.find_child("aerofolio", true, false) as Node3D
		if wing != null:
			wing.visible = index != 0
			if index == 1:
				wing.scale.y *= 0.75
		body.axis_lock_linear_y = true
		var lane := -2.45 if index % 2 == 0 else 2.38
		var angle := 0.065 + index * 0.085
		body.position = _track_point(angle, lane)
		body.rotation.y = _track_heading(angle)
		racers.append({"body": body, "lane": lane, "pace": 18.8 + index * 1.5, "progress": angle, "credited": false, "wheels": body.find_children("wheel-*", "Node3D", true, false)})
	rivals_audio = AudioStreamPlayer3D.new()
	rivals_audio.stream = engine.stream
	rivals_audio.unit_size = 5.0
	rivals_audio.max_distance = 24.0
	rivals_audio.volume_db = -17.0
	action.add_child(rivals_audio)
	rivals_audio.play()


func _race_notice(message: String) -> void:
	race_message.text = message
	race_message.show()
	message_time = 1.7


func _update_race_position() -> void:
	race_position = 1
	for rival in racers:
		if rival.progress > race_angle:
			race_position += 1
		elif playing and not rival.credited and race_angle > rival.progress + 0.035:
			rival.credited = true
			boost = minf(100.0, boost + 15.0)
			_race_notice("ULTRAPASSAGEM  +15 NITRO")

func _update_racers(delta: float) -> void:
	var nearest := INF
	for index in racers.size():
		var racer := racers[index]
		var body: CharacterBody3D = racer.body
		var lane: float = racer.lane
		var angle := _track_angle(body.position)
		var pace: float = racer.pace + sin(chase_time * 0.72 + index) * 2.0
		var gap := wrapf(angle - _track_angle(car.position), -PI, PI) * TRACK_RADIUS
		if gap < -36.0:
			pace += 6.0
		elif gap > 50.0:
			pace -= 7.0
		var target_angle := angle + 0.12
		var player_lane := Vector2(car.position.x, car.position.z).length() - _track_radius_at(_track_angle(car.position))
		if gap < -2.8 and gap > -15.0 and absf(player_lane - lane) < 1.8:
			lane = 2.45 if player_lane < 0.0 else -2.45
		for ramp in _track_ramps():
			if absf(wrapf(target_angle - ramp, -PI, PI)) < 0.19:
				lane = maxf(lane, 0.75)
		var target := _track_point(target_angle, lane + sin(chase_time * 0.48 + index) * 0.45)
		var direction := body.position.direction_to(target)
		body.rotation.y = lerp_angle(body.rotation.y, atan2(direction.x, direction.z), minf(delta * 5.1, 1.0))
		body.velocity = body.basis.z * pace
		body.move_and_slide()
		body.position.y = target.y
		racer.progress += wrapf(_track_angle(body.position) - angle, -PI, PI)
		for wheel in racer.wheels:
			_spin_wheel(wheel, body.velocity.length() * delta * 2.5)
		var distance := body.position.distance_to(car.position)
		if distance < nearest:
			nearest = distance
			rivals_audio.position = body.position
			rivals_audio.pitch_scale = 0.75 + pace / 31.0
	siren.volume_db = -23.0 if not police.is_empty() else -50.0


func _update_police(delta: float) -> void:
	spawn_timer -= delta
	if police.is_empty() and spawn_timer <= 0.0:
		_spawn_patrol()
	for patrol in police:
		var body: CharacterBody3D = patrol.body
		var angle := _track_angle(body.position)
		var gap := wrapf(_track_angle(car.position) - angle, -PI, PI)
		var lane: float = patrol.lane
		var player_lane := Vector2(car.position.x, car.position.z).length() - _track_radius_at(_track_angle(car.position))
		if gap > 0.0 and gap < 0.28:
			lane = clampf(player_lane, -3.6, 3.6)
		var direction := body.position.direction_to(_track_point(angle + 0.12, lane))
		body.rotation.y = lerp_angle(body.rotation.y, atan2(direction.x, direction.z), minf(delta * 5.0, 1.0))
		body.velocity = body.basis.z * clampf(20.0 + gap * 25.0, 9.0, 33.0)
		body.move_and_slide()
		for wheel in patrol.wheels:
			_spin_wheel(wheel, body.velocity.length() * delta * 2.5)
		var blink := fposmod(chase_time, 0.42) < 0.21
		patrol.red.visible = blink
		patrol.blue.visible = not blink
		_update_patrol_net(patrol, delta)


func _spawn_patrol() -> void:
	var angle := _track_angle(car.position) - 0.31
	var body := _make_car(PLAYER_GT, true, Color("192c46"), 0.28)
	body.position = _track_point(angle, 2.15)
	body.rotation.y = _track_heading(angle)
	var bounds := _local_bounds(body)
	var top := bounds.end.y
	var half_w := bounds.end.x
	var red := _box(body, Vector3(0.43, 0.12, 0.24), Vector3(-0.23, top + 0.06, 0), _material(RED, 1.6))
	var blue := _box(body, Vector3(0.43, 0.12, 0.24), Vector3(0.23, top + 0.06, 0), _material(BLUE, 1.6))
	for side in [-1.0, 1.0]:
		var plate := _box(body, Vector3(0.92, 0.23, 0.024), Vector3(side * (half_w + 0.012), 0.72, 0.0),
			_material(Color("122945")))
		var badge := Label3D.new()
		badge.text = "POLÍCIA"
		badge.font_size = 56
		badge.pixel_size = 0.0033
		badge.outline_size = 0
		badge.position.z = 0.016
		plate.rotation.y = side * PI * 0.5
		plate.add_child(badge)
	var net := Node3D.new()
	action.add_child(net)
	net.hide()
	net.add_child(preload("res://assets/rede-nylon.glb").instantiate())
	var net_light := OmniLight3D.new()
	net_light.position = Vector3(0.18, 0.35, 0)
	net_light.light_color = Color("ffb966")
	net_light.light_energy = 1.15
	net_light.omni_range = 1.2
	net_light.hide()
	net.add_child(net_light)
	police.append({"body": body, "red": red, "blue": blue, "lane": 2.15,
		"wheels": body.find_children("wheel-*", "Node3D", true, false), "net": net,
		"net_time": 0.0, "cooldown": 2.0, "attached": false, "net_light": net_light})


func _update_patrol_net(patrol: Dictionary, delta: float) -> void:
	var body: CharacterBody3D = patrol.body
	var net: Node3D = patrol.net
	if patrol.attached:
		var trapped_wheel: Node3D = patrol.trapped_wheel
		net.global_position = trapped_wheel.global_position
		net.global_basis = trapped_wheel.global_basis.orthonormalized() * Basis(Vector3.FORWARD, PI * 0.5).scaled(Vector3(0.42, 0.45, 0.42))
		if net_snare <= 0.0:
			patrol.attached = false
			patrol.net_light.hide()
			var release := net.create_tween().set_parallel()
			release.tween_property(net, "global_position", net.global_position - car.basis.z * 3.4 + Vector3.DOWN * 0.35, 0.28)
			release.tween_property(net, "scale", Vector3.ONE * 0.18, 0.28)
			release.chain().tween_callback(net.hide)
		return
	if patrol.net_time > 0.0:
		patrol.net_time = maxf(0.0, patrol.net_time - delta)
		var progress: float = 1.0 - patrol.net_time / 0.55
		net.position = (patrol.origin as Vector3).lerp(patrol.destination, progress)
		net.position.y += sin(progress * PI) * 0.55
		net.scale = Vector3.ONE * lerpf(0.12, 1.22, smoothstep(0.0, 0.85, progress))
		if progress >= 0.76 and net_snare == 0.0 and not airborne and net.position.distance_to(car.to_global(Vector3(0, 0.40, -1.5))) < 1.45:
			patrol.attached = true
			patrol.net_light.show()
			patrol.net_time = 0.0
			var closest := wheel_nodes[0]
			for wheel in wheel_nodes:
				if wheel.global_position.distance_squared_to(net.global_position) < closest.global_position.distance_squared_to(net.global_position):
					closest = wheel
			patrol.trapped_wheel = closest
			net_snare = 1.0
			_race_notice("REDE NA RODA · ACELERE + SHIFT")
			cue.play()
		elif patrol.net_time == 0.0:
			net.hide()
		return
	patrol.cooldown = maxf(0.0, patrol.cooldown - delta)
	var offset := car.position - body.position
	var ahead := offset.dot(body.basis.z)
	if patrol.cooldown > 0.0 or airborne or ahead < 4.0 or ahead > 12.0 or absf(offset.dot(body.basis.x)) > 2.1:
		return
	patrol.cooldown = 11.0
	patrol.net_time = 0.55
	patrol.origin = body.to_global(Vector3(0, 0.47, 1.55))
	patrol.destination = car.to_global(Vector3(0, 0.4, -1.5)) + car.velocity * 0.47
	net.position = patrol.origin
	net.rotation.y = body.rotation.y
	net.scale = Vector3.ONE * 0.12
	net.show()
	_race_notice("REDE A CAMINHO!")

func _helicopter_shell(rings: Array[Vector4], paint: Material, glass: Material = null) -> void:
	var mesh := ArrayMesh.new()
	for surface_index in (2 if glass != null else 1):
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for row in range(rings.size() - 1):
			for segment in 24:
				var windshield := row == 5 and (segment < 7 or segment >= 17)
				var side_window := row in [1, 3] and segment in [4, 5, 6, 7, 16, 17, 18, 19]
				var glazed := glass != null and (windshield or side_window)
				if glazed != (surface_index == 1):
					continue
				for corner in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 0),
						Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
					var ring: Vector4 = rings[row + corner.x]
					var angle: float = TAU * (segment + corner.y) / 24.0
					surface.add_vertex(Vector3(sin(angle) * ring.z,
						ring.y + cos(angle) * ring.w, ring.x))
		surface.generate_normals()
		surface.set_material(paint if surface_index == 0 else glass)
		surface.commit(mesh)
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	helicopter.add_child(instance)


func _build_helicopter() -> void:
	helicopter = Node3D.new()
	action.add_child(helicopter)
	var metal := _material(Color("303842"))
	metal.roughness = 0.36
	metal.cull_mode = BaseMaterial3D.CULL_DISABLED
	var glass := _material(Color("233d50"), 0.12)
	glass.roughness = 0.19
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	_helicopter_shell([
		Vector4(-1.44, 0.09, 0.04, 0.04), Vector4(-1.15, 0.04, 0.63, 0.64),
		Vector4(-0.57, 0.03, 0.81, 0.73), Vector4(-0.47, 0.03, 0.83, 0.74),
		Vector4(0.39, 0.04, 0.83, 0.74), Vector4(0.51, 0.03, 0.80, 0.72),
		Vector4(1.22, -0.13, 0.65, 0.43), Vector4(1.50, -0.21, 0.42, 0.24),
		Vector4(1.60, -0.22, 0.02, 0.02)
	], metal, glass)
	_helicopter_shell([
		Vector4(-3.55, 0.26, 0.01, 0.01), Vector4(-3.47, 0.26, 0.13, 0.17),
		Vector4(-1.62, 0.12, 0.24, 0.24), Vector4(-1.00, 0.03, 0.36, 0.31)
	], metal)
	_helicopter_shell([
		Vector4(-0.94, 0.63, 0.02, 0.02), Vector4(-0.75, 0.74, 0.43, 0.26),
		Vector4(0.43, 0.74, 0.43, 0.26), Vector4(0.68, 0.63, 0.02, 0.02)
	], metal)
	var fin := _box(helicopter, Vector3(0.12, 0.98, 0.37), Vector3(0, 0.61, -3.39), metal)
	fin.rotation.x = -0.23
	var skid_metal := _material(Color("454f59"))
	for side in [-1.0, 1.0]:
		var x: float = side * 0.76
		_box(helicopter, Vector3(0.085, 0.085, 2.52), Vector3(x, -0.94, 0.05), skid_metal)
		var tip := _box(helicopter, Vector3(0.085, 0.085, 0.36), Vector3(x, -0.87, 1.46), skid_metal)
		tip.rotation.x = -0.42
		for z in [-0.69, 0.69]:
			var strut := _box(helicopter, Vector3(0.078, 0.50, 0.078), Vector3(x * 0.83, -0.72, z), skid_metal)
			strut.rotation.z = side * 0.31
	_box(helicopter, Vector3(0.20, 0.24, 0.20), Vector3(0, 1.04, 0.05), skid_metal)
	for side in [-1.0, 1.0]:
		var marking := Label3D.new()
		marking.text = "POLÍCIA"
		marking.font_size = 54
		marking.pixel_size = 0.004
		marking.outline_size = 0
		marking.modulate = Color("c9d2db")
		marking.position = Vector3(side * 0.79, -0.19, -0.08)
		marking.rotation.y = side * PI * 0.5
		helicopter.add_child(marking)
		var beacon_color := Color("ff4545") if side < 0.0 else Color("45f49a")
		_box(helicopter, Vector3(0.08, 0.06, 0.13), Vector3(side * 0.81, -0.20, -0.55),
			_material(beacon_color, 2.1))
	rotor = Node3D.new()
	rotor.position = Vector3(0, 1.17, 0.05)
	helicopter.add_child(rotor)
	_box(rotor, Vector3(7.4, 0.048, 0.21), Vector3.ZERO, metal)
	_box(rotor, Vector3(0.21, 0.048, 7.4), Vector3.ZERO, metal)
	tail_rotor = Node3D.new()
	tail_rotor.position = Vector3(-0.15, 0.46, -3.42)
	helicopter.add_child(tail_rotor)
	_box(tail_rotor, Vector3(0.048, 1.20, 0.13), Vector3.ZERO, metal)
	_box(tail_rotor, Vector3(0.048, 0.13, 1.20), Vector3.ZERO, metal)
	searchlight = SpotLight3D.new()
	searchlight.position = Vector3(0.35, -0.64, 0.76)
	searchlight.light_color = Color("d2e5ff")
	searchlight.light_energy = 8.5
	searchlight.spot_range = 27.0
	searchlight.spot_angle = 12.5
	helicopter.add_child(searchlight)
	_box(helicopter, Vector3(0.18, 0.10, 0.18), searchlight.position, _material(Color("cce9ff"), 2.0))
	_build_search_beam()
	spotlight_pool = MeshInstance3D.new()
	var circle := PlaneMesh.new()
	circle.size = Vector2(5.3, 5.3)
	var glow := ShaderMaterial.new()
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
void fragment() {
	float edge = length((UV - vec2(0.5)) * 2.0);
	ALBEDO = vec3(0.49, 0.71, 0.92);
	ALPHA = (1.0 - smoothstep(0.20, 0.98, edge)) * 0.17;
}
"""
	glow.shader = shader
	spotlight_pool.mesh = circle
	spotlight_pool.material_override = glow
	action.add_child(spotlight_pool)
	helicopter.position = _helicopter_target()
	helicopter.rotation.y = _track_heading(_track_angle(helicopter.position))
	_aim_searchlight()


func _build_search_beam() -> void:
	var cone := CylinderMesh.new()
	cone.top_radius = 0.025
	cone.bottom_radius = 1.0
	cone.height = 1.0
	cone.radial_segments = 32
	cone.cap_top = false
	cone.cap_bottom = false
	search_beam = MeshInstance3D.new()
	search_beam.mesh = cone
	search_beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
varying float cone_height;
void vertex() {
	cone_height = VERTEX.y;
}
void fragment() {
	float edge = smoothstep(0.12, 0.90, abs(dot(normalize(NORMAL), normalize(VIEW))));
	ALBEDO = vec3(0.55, 0.75, 1.0);
	ALPHA = edge * smoothstep(-0.50, -0.19, cone_height) * 0.13;
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	search_beam.material_override = material
	searchlight.add_child(search_beam)


func _helicopter_target() -> Vector3:
	var angle := _track_angle(car.position) + 0.21
	var target := _track_point(angle, 2.0 + sin(chase_time * 0.65) * 2.0)
	target.y = 4.4 + sin(chase_time * 0.85) * 0.30
	return target


func _aim_searchlight() -> void:
	var aim := Vector3(car.position.x, 0.10, car.position.z)
	searchlight.look_at(aim, Vector3.UP)
	var distance := searchlight.global_position.distance_to(aim)
	var radius := tan(deg_to_rad(searchlight.spot_angle)) * distance
	search_beam.position.z = -distance * 0.50
	search_beam.rotation.x = PI * 0.5
	search_beam.scale = Vector3(radius, distance, radius)
	spotlight_pool.position = aim - Vector3.UP * 0.025


func _update_helicopter(delta: float) -> void:
	wind_streaks.emitting = absf(speed) > 24.0 or boost_visual > 0.3
	wind_sound.volume_db = lerpf(-43.0, -15.0, clampf(absf(speed) / 38.0, 0.0, 1.0))
	var target := _helicopter_target()
	helicopter.position = helicopter.position.lerp(target, 1.0 - exp(-delta * 3.4))
	var yaw := _track_heading(_track_angle(helicopter.position))
	helicopter.rotation.y = lerp_angle(helicopter.rotation.y, yaw, 1.0 - exp(-delta * 4.5))
	rotor.rotate_y(delta * 34.0)
	tail_rotor.rotate_x(delta * 58.0)
	_aim_searchlight()

func _build_wind() -> void:
	wind_streaks = CPUParticles3D.new()
	wind_streaks.emitting = false
	wind_streaks.amount = 28
	wind_streaks.lifetime = 0.42
	wind_streaks.local_coords = true
	wind_streaks.position = Vector3(0, 0.8, 5.0)
	wind_streaks.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	wind_streaks.emission_box_extents = Vector3(5.8, 1.2, 1.0)
	wind_streaks.direction = Vector3.FORWARD
	wind_streaks.spread = 4.0
	wind_streaks.gravity = Vector3.ZERO
	wind_streaks.initial_velocity_min = 15.0
	wind_streaks.initial_velocity_max = 27.0
	var streak := BoxMesh.new()
	streak.size = Vector3(0.018, 0.016, 0.55)
	streak.material = _material(Color("879db2"), 0.18)
	wind_streaks.mesh = streak
	car.add_child(wind_streaks)


func _build_nitro() -> void:
	nitro_jets.clear()
	for side in [-1.0, 1.0]:
		for core in [false, true]:
			var jet := CPUParticles3D.new()
			jet.emitting = false
			jet.amount = 28 if core else 36
			jet.lifetime = 0.13 if core else 0.22
			jet.local_coords = true
			jet.direction = Vector3.FORWARD
			jet.spread = 3.0 if core else 7.0
			jet.gravity = Vector3.ZERO
			jet.initial_velocity_min = 3.8
			jet.initial_velocity_max = 6.8
			jet.scale_amount_min = 0.68
			jet.scale_amount_max = 1.0
			var taper := Curve.new()
			taper.add_point(Vector2(0.0, 0.78))
			taper.add_point(Vector2(0.23, 1.0))
			taper.add_point(Vector2(1.0, 0.05))
			jet.scale_amount_curve = taper
			var flame := SphereMesh.new()
			flame.radial_segments = 6
			flame.rings = 3
			flame.radius = 0.055 if core else 0.093
			flame.height = flame.radius * 2.0
			jet.particle_flag_align_y = true
			var material := _material(Color("a6f6ff") if core else Color("1873ff"), 2.4)
			material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			flame.material = material
			jet.mesh = flame
			jet.position = Vector3(side * 0.49, 0.22, -1.64)
			chassis.add_child(jet)
			nitro_jets.append(jet)

func _sparks(position: Vector3, color: Color, amount: int) -> void:
	var particles := CPUParticles3D.new()
	particles.emitting = false
	particles.amount = amount
	particles.lifetime = 0.37
	particles.explosiveness = 1.0
	particles.direction = Vector3.UP
	particles.spread = 70
	particles.initial_velocity_min = 3.0
	particles.initial_velocity_max = 11.0
	particles.gravity = Vector3(0, -10, 0)
	particles.position = position
	var fleck := BoxMesh.new()
	fleck.size = Vector3(0.07, 0.07, 0.18)
	fleck.material = _material(color, 2.0)
	particles.mesh = fleck
	action.add_child(particles)
	particles.emitting = true
	get_tree().create_timer(0.45).timeout.connect(particles.queue_free)


func _show_menu(title: String, description: String) -> void:
	Engine.time_scale = 1.0
	playing = false
	engine.stop()
	siren.stop()
	if is_instance_valid(rotor_sound):
		rotor_sound.stop()
	wind_sound.stop()
	skid.stop()
	police_radio.stop()
	music.stop()
	if is_instance_valid(rivals_audio):
		rivals_audio.stop()
	hud.hide()
	menu.show()
	headline.text = title
	intro_copy.text = description
	play_button.text = "  LARGAR EM %s  " % TRACK_NAMES[track_choice] if title == "CONTRAMÃO" else "  CORRER DE NOVO  "
	play_button.grab_focus()


func _setup_mobile_input() -> void:
	var axes := {"mobile_left": [JOY_AXIS_LEFT_X, -1.0], "mobile_right": [JOY_AXIS_LEFT_X, 1.0],
		"mobile_gas": [JOY_AXIS_TRIGGER_RIGHT, 1.0], "mobile_brake": [JOY_AXIS_TRIGGER_LEFT, 1.0]}
	for action in axes:
		InputMap.add_action(action, 0.22 if action in ["mobile_left", "mobile_right"] else 0.08)
		var event := InputEventJoypadMotion.new()
		event.axis = axes[action][0]
		event.axis_value = axes[action][1]
		InputMap.action_add_event(action, event)
	var buttons := {"mobile_nitro": JOY_BUTTON_A, "mobile_drift": JOY_BUTTON_X, "mobile_garage": JOY_BUTTON_START}
	for action in buttons:
		InputMap.add_action(action)
		var event := InputEventJoypadButton.new()
		event.button_index = buttons[action]
		InputMap.action_add_event(action, event)


func _build_touch_controls() -> void:
	var specs := [
		["‹", "mobile_left", Vector2(32, -132), false],
		["›", "mobile_right", Vector2(152, -132), false],
		["FREIO", "mobile_brake", Vector2(-250, -132), true],
		["ACELERAR", "mobile_gas", Vector2(-130, -132), true],
		["DRIFT", "mobile_drift", Vector2(-250, -226), true],
		["NITRO", "mobile_nitro", Vector2(-130, -226), true],
	]
	for spec in specs:
		var anchor := Control.new()
		anchor.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud.add_child(anchor)
		anchor.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT if spec[3] else Control.PRESET_BOTTOM_LEFT)
		anchor.position += spec[2]
		var touch := TouchScreenButton.new()
		var texture := GradientTexture2D.new()
		texture.width = 106
		texture.height = 78
		texture.gradient = Gradient.new()
		texture.gradient.colors = PackedColorArray([Color("124052d9"), Color("091827d9")])
		touch.texture_normal = texture
		touch.action = spec[1]
		anchor.add_child(touch)
		var caption := _label(spec[0], 18, Color("e8f7ff"))
		caption.size = Vector2(106, 78)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		anchor.add_child(caption)
		touch.pressed.connect(func(): touch.modulate = Color("a1edff"))
		touch.released.connect(func(): touch.modulate = Color.WHITE)
	var garage := Button.new()
	garage.text = "GARAGEM"
	hud.add_child(garage)
	garage.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	garage.position += Vector2(-142, 90)
	garage.size = Vector2(112, 52)
	garage.pressed.connect(_return_to_garage)


func _return_to_garage() -> void:
	for action in ["mobile_left", "mobile_right", "mobile_gas", "mobile_brake", "mobile_nitro", "mobile_drift"]:
		Input.action_release(action)
	_show_menu("CONTRAMÃO", "Prepare o GT e escolha onde correr.")


func _input(event: InputEvent) -> void:
	if playing and event.is_action_pressed("mobile_garage"):
		_return_to_garage()
		get_viewport().set_input_as_handled()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.pressed or event.is_echo():
		return
	if event.physical_keycode == KEY_ESCAPE and playing:
		_show_menu("CONTRAMÃO", "Prepare o GT e escolha onde correr.")
	elif event.physical_keycode == KEY_R:
		_start_run()


func _selected_paint() -> Color:
	return Color.TRANSPARENT if paint_choice == 0 else Color(PAINT_COLORS[paint_choice])


func _build_garage() -> void:
	var backdrop := ColorRect.new()
	backdrop.color = Color("0b121d")
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu.add_child(backdrop)
	var preview := SubViewportContainer.new()
	preview.stretch = true
	menu.add_child(preview)
	preview.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preview.anchor_left = 0.39
	var viewport := SubViewport.new()
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	preview.add_child(viewport)
	var room := Node3D.new()
	viewport.add_child(room)
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("111b27")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("c6dcf5")
	environment.ambient_light_energy = 0.42
	var world := WorldEnvironment.new()
	world.environment = environment
	room.add_child(world)
	var concrete := _material(Color("414852"))
	concrete.albedo_texture = preload("res://assets/asphalt_Diffuse.jpg")
	concrete.uv1_scale = Vector3(5, 5, 1)
	var steel := _material(Color("26313c"))
	var wall_panel := _material(Color("384450"))
	var light_strip := _material(Color("81d8ff"), 2.2)
	var stripe := _material(Color("d2a949"))
	_box(room, Vector3(16, 0.18, 16), Vector3(0, -0.18, 0), concrete)
	_box(room, Vector3(4.1, 0.09, 5.3), Vector3(0, -0.045, 0), steel)
	for side in [-1.0, 1.0]:
		_box(room, Vector3(0.055, 0.015, 5.3), Vector3(side * 2.02, 0.009, 0), stripe)
		_box(room, Vector3(0.20, 5.0, 15.0), Vector3(side * 7.0, 2.4, 0), steel)
	for bay in [-4.5, -1.5, 1.5, 4.5]:
		_box(room, Vector3(0.17, 3.65, 2.76), Vector3(-6.86, 1.84, bay), wall_panel)
		_box(room, Vector3(0.20, 0.07, 2.36), Vector3(-6.75, 2.88, bay), light_strip)
	for wall_z in [-7.0, 7.0]:
		_box(room, Vector3(14.0, 5.0, 0.20), Vector3(0, 2.4, wall_z), steel)
		for bar in 12:
			_box(room, Vector3(5.0, 0.042, 0.075), Vector3(0, 0.20 + bar * 0.24, wall_z * 0.977), concrete)
	for x in [-3.1, 0.0, 3.1]:
		_box(room, Vector3(0.14, 0.08, 5.2), Vector3(x, 3.65, 0), light_strip)
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(x, 3.33, 0.65)
		lamp.light_color = Color("ffd7b4") if x < 0.0 else Color("c4e5ff")
		lamp.light_energy = 1.45
		lamp.omni_range = 8.5
		room.add_child(lamp)
	garage_car = PLAYER_GT.instantiate() as Node3D
	room.add_child(garage_car)
	_repaint_garage(paint_choice)
	garage_camera = Camera3D.new()
	garage_camera.fov = 42.0
	room.add_child(garage_camera)
	garage_camera.make_current()
	_orbit_garage(0.0)


func _orbit_garage(offset: float) -> void:
	var angle := float(garage_camera.get_meta("orbit", 0.83)) + offset
	garage_camera.set_meta("orbit", angle)
	garage_camera.position = Vector3(sin(angle) * 5.4, 1.95, cos(angle) * 5.4)
	garage_camera.look_at(Vector3.UP * 0.58)


func _repaint_garage(index: int) -> void:
	paint_choice = index
	var color := _selected_paint()
	for node in garage_car.find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		for surface in mesh.mesh.get_surface_count():
			mesh.set_surface_override_material(surface, null)
			var original := mesh.get_active_material(surface) as StandardMaterial3D
			if color.a > 0.0 and original != null and original.resource_name == "Competition_Paint":
				var painted := original.duplicate() as StandardMaterial3D
				painted.albedo_color = color
				mesh.set_surface_override_material(surface, painted)

func _garage_option(parent: VBoxContainer, title: String, options: Array[String]) -> OptionButton:
	parent.add_child(_label(title, 15, Color("9bb5cb")))
	var selector := OptionButton.new()
	selector.custom_minimum_size = Vector2(365, 36)
	selector.add_theme_font_override("font", face_font)
	selector.add_theme_font_size_override("font_size", 18)
	for item in options:
		selector.add_item(item)
	parent.add_child(selector)
	return selector


func _build_garage_controls(parent: VBoxContainer) -> void:
	var choices := VBoxContainer.new()
	choices.add_theme_constant_override("separation", 6)
	parent.add_child(choices)
	var paint := _garage_option(choices, "PINTURA", ["Vermelho GT", "Verde-petróleo", "Azul cobalto", "Dourado", "Prata"])
	paint.item_selected.connect(_repaint_garage)
	var circuit := _garage_option(choices, "PISTA", ["BR-17", "Serra do Cedro", "Vale da Neblina", "Circuito procedural"])
	circuit.item_selected.connect(_select_track)
	track_map = Control.new()
	track_map.custom_minimum_size = Vector2(200, 74)
	track_map.draw.connect(_draw_track_map)
	choices.add_child(track_map)
	track_info = _label("", 15, Color("a6bdcf"))
	choices.add_child(track_info)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	choices.add_child(actions)
	for direction in [-1.0, 1.0]:
		var turn := Button.new()
		turn.text = "‹" if direction < 0.0 else "›"
		turn.tooltip_text = "Girar câmera da garagem"
		turn.custom_minimum_size = Vector2(39, 32)
		turn.pressed.connect(_orbit_garage.bind(direction * 0.42))
		actions.add_child(turn)
	shuffle_track = Button.new()
	shuffle_track.text = "Gerar outro traçado"
	shuffle_track.pressed.connect(_generate_track)
	actions.add_child(shuffle_track)
	_select_track(0)


func _select_track(index: int) -> void:
	track_choice = index
	var details := ["Duas voltas · curvas abertas", "Duas voltas · curvas mais fechadas",
		"Duas voltas · neblina densa", "Duas voltas · traçado %d" % track_seed]
	track_info.text = details[index]
	shuffle_track.disabled = index != 3
	if play_button != null and headline.text == "CONTRAMÃO":
		play_button.text = "  LARGAR EM %s  " % TRACK_NAMES[track_choice]
	track_map.queue_redraw()


func _generate_track() -> void:
	track_seed += 1
	_select_track(3)


func _draw_track_map() -> void:
	var points := PackedVector2Array()
	for segment in 81:
		var point := _track_point(TAU * segment / 80.0)
		points.append(Vector2(72 + point.x * 0.52, 37 + point.z * 0.49))
	track_map.draw_polyline(points, Color("253c50"), 7.0, true)
	track_map.draw_polyline(points, Color("84b7d5"), 2.0, true)
	track_map.draw_circle(points[0], 3.5, GREEN)

func _build_interface() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	menu = Control.new()
	menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(menu)
	_build_garage()
	var stack := VBoxContainer.new()
	stack.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	stack.position += Vector2(39, -290)
	stack.add_theme_constant_override("separation", 15)
	menu.add_child(stack)
	var track_tag := _label("GARAGEM   /   CORRIDAS CLANDESTINAS", 16, Color("90b0c8"))
	stack.add_child(track_tag)
	var accent := ColorRect.new()
	accent.color = GREEN
	accent.custom_minimum_size = Vector2(82, 3)
	accent.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_child(accent)
	headline = _label("", 49, Color("f1f7fb"))
	headline.add_theme_constant_override("outline_size", 5)
	headline.add_theme_color_override("font_outline_color", Color("061019"))
	stack.add_child(headline)
	intro_copy = _label("", 17, Color("e3edf2"))
	intro_copy.custom_minimum_size.x = 365
	intro_copy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(intro_copy)
	_build_garage_controls(stack)
	play_button = Button.new()
	play_button.add_theme_font_override("font", face_font)
	play_button.add_theme_font_size_override("font_size", 24)
	play_button.add_theme_color_override("font_color", Color("15210c"))
	play_button.add_theme_color_override("font_focus_color", Color("15210c"))
	play_button.add_theme_color_override("font_hover_color", Color("15210c"))
	play_button.add_theme_color_override("font_pressed_color", Color("15210c"))
	for state in ["normal", "hover", "pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = GREEN if state == "normal" else Color("d8ff94")
		style.set_content_margin_all(12)
		style.set_corner_radius_all(2)
		play_button.add_theme_stylebox_override(state, style)
	play_button.pressed.connect(_start_grid)
	play_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	stack.add_child(play_button)
	stack.add_child(_label("RT/LT  ACELERAR/FREAR    A  NITRO    X  DERRAPAR", 16, Color("c0d0dd")))

	hud = Control.new()
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(hud)
	speed_fx = Control.new()
	speed_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	speed_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.add_child(speed_fx)
	speed_fx.draw.connect(_draw_speed_fx)
	countdown_label = _label("", 104, Color("eaffba"))
	countdown_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	countdown_label.position += Vector2(-120, -100)
	countdown_label.custom_minimum_size.x = 240
	countdown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud.add_child(countdown_label)
	countdown_label.hide()
	race_message = _label("", 22, Color("eaffba"))
	race_message.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	race_message.position += Vector2(-210, 119)
	race_message.custom_minimum_size.x = 420
	race_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud.add_child(race_message)
	race_message.hide()
	var top := HBoxContainer.new()
	top.position = Vector2(28, 24)
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	top.position = Vector2(28, 24)
	top.add_theme_constant_override("separation", 18)
	hud.add_child(top)
	mission_label = _label("", 24, GREEN)
	top.add_child(mission_label)
	heat_label = _label("", 19, RED)
	top.add_child(heat_label)
	compass = _label("", 24, GREEN)
	compass.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	compass.position += Vector2(-62, 76)
	hud.add_child(compass)
	var instrument := Panel.new()
	hud.add_child(instrument)
	instrument.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	instrument.position += Vector2(22, -228)
	if OS.has_feature("android"):
		instrument.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
		instrument.position += Vector2(-122, -212)
		instrument.scale = Vector2(0.9, 0.9)
	instrument.size = Vector2(244, 194)
	instrument.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shell := StyleBoxFlat.new()
	shell.bg_color = Color(0.026, 0.047, 0.074, 0.90)
	shell.border_color = Color("37516b")
	shell.set_border_width_all(1)
	shell.set_corner_radius_all(16)
	instrument.add_theme_stylebox_override("panel", shell)
	speed_dial = Control.new()
	speed_dial.size = Vector2(244, 130)
	speed_dial.mouse_filter = Control.MOUSE_FILTER_IGNORE
	instrument.add_child(speed_dial)
	speed_dial.draw.connect(_draw_speed_dial)
	speed_label = _label("000 km/h", 34, Color("eff9ff"))
	speed_label.position = Vector2(0, 78)
	speed_label.custom_minimum_size.x = 244
	speed_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	instrument.add_child(speed_label)
	var telemetry := VBoxContainer.new()
	telemetry.position = Vector2(15, 132)
	telemetry.add_theme_constant_override("separation", 7)
	instrument.add_child(telemetry)
	health_bar = _bar(telemetry, "CARRO", RED)
	boost_bar = _bar(telemetry, "NITRO", Color("38baff"))
	var controls := _label("SHIFT  NITRO    ·    CTRL  DERRAPAR    ·    R  REINICIAR", 15, Color("b6cad5"))
	hud.add_child(controls)
	if OS.has_feature("android"):
		controls.hide()
		_build_touch_controls()
	controls.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	controls.position += Vector2(-24, -19)


func _label(value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", face_font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color("0b111b"))
	label.add_theme_constant_override("shadow_offset_y", 2)
	return label


func _bar(parent: VBoxContainer, title: String, color: Color) -> ProgressBar:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	parent.add_child(row)
	var label := _label(title, 14, Color("cad8e1"))
	label.custom_minimum_size.x = 60
	row.add_child(label)
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(146, 9)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	var background := StyleBoxFlat.new()
	background.bg_color = Color("293440")
	bar.add_theme_stylebox_override("fill", fill)
	bar.add_theme_stylebox_override("background", background)
	row.add_child(bar)
	return bar


func _draw_speed_dial() -> void:
	var center := Vector2(122, 104)
	var start := PI * 1.08
	var sweep := PI * 0.84
	var fraction := clampf(dial_speed / 160.0, 0.0, 1.0)
	speed_dial.draw_arc(center, 76, start, start + sweep, 48, Color("293f56"), 8.0, true)
	if fraction > 0.002:
		speed_dial.draw_arc(center, 76, start, start + sweep * fraction, 48, Color("38baff"), 8.0, true)
	for tick in 9:
		var direction := Vector2.from_angle(start + sweep * tick / 8.0)
		speed_dial.draw_line(center + direction * 59, center + direction * 65, Color("8ca9bf"), 1.5, true)
	var needle := Vector2.from_angle(start + sweep * fraction)
	speed_dial.draw_line(center + needle * 35, center + needle * 68, Color("e3f7ff"), 3.0, true)

func _draw_speed_fx() -> void:
	var intensity := maxf(boost_visual, smoothstep(24.0, 44.0, absf(speed)) * 0.42)
	if intensity < 0.01:
		return
	var center := speed_fx.size * Vector2(0.5, 0.48)
	for index in 18:
		var angle := TAU * index / 18.0 + sin(float(index) * 9.1) * 0.1
		var edge := Vector2(cos(angle), sin(angle)) * speed_fx.size * 0.62
		var phase := fposmod(chase_time * 3.6 + float(index) * 0.619, 1.0)
		var start := center + edge * lerpf(0.66, 1.04, phase)
		var finish := start + edge * lerpf(0.05, 0.15, intensity)
		speed_fx.draw_line(start, finish, Color(0.54, 0.82, 1.0, intensity * 0.54 * sin(phase * PI)), 2.0, true)


func _update_hud() -> void:
	speed_fx.queue_redraw()
	speed_label.modulate = Color.WHITE.lerp(Color("b3f2ff"), boost_visual)
	mission_label.text = "VOLTA  %d/%d     ·     %dº/%d" % [mini(lap + 1, LAPS), LAPS, race_position, racers.size() + 1]
	heat_label.text = "REDE PRESA · ACELERE + SHIFT" if net_snare > 0.0 else "PNEUS DANIFICADOS" if tire_damage > 0.0 else "HELICÓPTERO NA COLA" if police.is_empty() else "POLÍCIA  %d" % police.size()
	speed_label.text = "%03d km/h" % int(absf(speed) * 3.6)
	speed_dial.queue_redraw()
	health_bar.value = condition
	boost_bar.value = boost
	var local := car.to_local(marker.position)
	var side := "↑"
	if absf(local.x) > absf(local.z) * 0.55:
		side = "←" if local.x > 0.0 else "→"
	elif local.z < 0:
		side = "↓"
	compass.text = "CÂMERA LENTA" if airborne else "%s  %d m" % [side, int(local.length())]


func _build_audio() -> void:
	var soundtrack := preload("res://audio/chase_protocol.mp3").duplicate() as AudioStreamMP3
	soundtrack.loop = true
	music = _sound(soundtrack, -18.0)
	police_radio = _sound(POLICE_RADIO[0], -2.0)
	engine = _sound(_wave(1.0, true, "engine"), -16.0)
	siren = _sound(_wave(2.0, true, "siren"), -26.0)
	wind_sound = _sound(_wave(2.0, true, "wind"), -45.0)
	skid = _sound(_wave(1.0, true, "skid"), -65.0)
	cue = _sound(_wave(0.19, false, "cue"), -13.0)


func _sound(stream: AudioStream, volume: float) -> AudioStreamPlayer:
	var node := AudioStreamPlayer.new()
	node.stream = stream
	node.volume_db = volume
	add_child(node)
	return node


func _wave(duration: float, loop: bool, kind: String) -> AudioStreamWAV:
	var rate := 16000
	var frames := int(rate * duration)
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	for index in frames:
		var t := float(index) / rate
		var sample := 0.0
		match kind:
			"wind":
				sample = sin(TAU * 83.0 * t + 7.0 * sin(TAU * 11.5 * t)) * sin(TAU * 113.5 * t) * 0.16
				sample += sin(TAU * 177.0 * t + 5.0 * sin(TAU * 31.0 * t)) * sin(TAU * 269.5 * t) * 0.08
			"skid":
				sample = (sin(TAU * 492.0 * t + 3.4 * sin(TAU * 19.0 * t))
					* sin(TAU * 739.0 * t) * 0.31 + sin(TAU * 1571.0 * t) * 0.09)
			"engine":
				sample = sin(TAU * 55 * t) * 0.30 + sin(TAU * 110 * t) * 0.16 + sin(TAU * 165 * t) * 0.07
			"siren":
				sample = sin(TAU * 610.0 * t + sin(TAU * 0.5 * t) * 55.0) * 0.45
			"rotor":
				sample = sin(TAU * 42.0 * t) * pow(0.5 + 0.5 * sin(TAU * 14.0 * t), 3.0) * 0.42
			"pulse":
				sample = (sin(TAU * 105 * t) * 0.65 + sin(TAU * 741 * t) * sin(TAU * 1933 * t) * 0.35) * exp(-29 * t)
			"cue":
				sample = sin(TAU * 780 * t) * sin(PI * t / duration) * 0.42
		bytes.encode_s16(index * 2, int(sample * 28000))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.data = bytes
	if loop:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = frames
	return stream


func _update_police_radio(delta: float) -> void:
	var speaking := police_radio.playing
	music.volume_db = move_toward(music.volume_db, -27.0 if speaking else -18.0, delta * 35.0)
	if speaking or police.is_empty() or radio_index >= POLICE_RADIO.size():
		return
	radio_gap -= delta
	if radio_gap > 0.0:
		return
	police_radio.stream = POLICE_RADIO[radio_index]
	police_radio.play()
	radio_index += 1
	radio_gap = 0.85