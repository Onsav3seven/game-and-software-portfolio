extends Node3D

const DROP_COUNT := 420
const CYCLE_SECONDS := 102.0
var drops := MultiMesh.new()
var seeds := PackedVector3Array()
var sky_material := ShaderMaterial.new()
var clock := 0.0
var rain := 0.0

func setup(environment: Environment) -> void:
	sky_material.shader = preload("res://art/aurora_sky.gdshader")
	var sky := Sky.new()
	sky.process_mode = Sky.PROCESS_MODE_REALTIME
	sky.radiance_size = Sky.RADIANCE_SIZE_32
	sky.sky_material = sky_material
	environment.sky = sky
	environment.background_mode = Environment.BG_SKY
	environment.fog_enabled = true
	environment.fog_sky_affect = 0.0
	environment.fog_aerial_perspective = 0.0
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.albedo_color = Color(0.68, 0.81, 0.94, 0.30)
	var streak := QuadMesh.new()
	streak.size = Vector2(0.017, 0.56)
	streak.material = material
	drops.transform_format = MultiMesh.TRANSFORM_3D
	drops.mesh = streak
	drops.instance_count = DROP_COUNT
	drops.visible_instance_count = 0
	var volume := MultiMeshInstance3D.new()
	volume.multimesh = drops
	volume.custom_aabb = AABB(Vector3(-13, -7, -13), Vector3(26, 18, 26))
	volume.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(volume)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4297
	for index in DROP_COUNT:
		seeds.append(Vector3(rng.randf_range(-12, 12), rng.randf_range(0, 16), rng.randf_range(-12, 12)))

func advance(delta: float, camera: Camera3D) -> void:
	clock += delta
	var phase := fposmod(clock, CYCLE_SECONDS)
	rain = smoothstep(9.0, 21.0, phase) * (1.0 - smoothstep(49.0, 65.0, phase))
	var active := roundi(rain * DROP_COUNT)
	drops.visible_instance_count = active
	if active == 0:
		return
	global_position = camera.global_position
	var yaw := camera.global_rotation.y
	var tilt := Basis(Vector3.UP, yaw) * Basis(Vector3.FORWARD, 0.17)
	for index in active:
		var seed := seeds[index]
		var offset := Vector3(
			wrapf(seed.x + clock * 2.1 - global_position.x, -12.0, 12.0),
			wrapf(seed.y - clock * (12.0 + index % 5) - global_position.y, -6.0, 10.0),
			wrapf(seed.z - global_position.z, -12.0, 12.0))
		drops.set_instance_transform(index, Transform3D(tilt, offset))

func light(environment: Environment, sun: DirectionalLight3D, dusk: float) -> void:
	sky_material.set_shader_parameter("dusk", dusk)
	sky_material.set_shader_parameter("rain", rain)
	sky_material.set_shader_parameter("sun_direction", sun.global_transform.basis.z.normalized())
	environment.fog_light_color = Color("93afbb").lerp(Color("777581"), dusk).lerp(Color("647787"), rain)
	environment.fog_density = lerpf(0.0018, 0.009, rain)
	environment.ambient_light_color = Color("fff0d7").lerp(Color("b7b6e5"), dusk).lerp(Color("b2c8e1"), rain)
	environment.ambient_light_energy = lerpf(0.75, 0.48, dusk) * lerpf(1.0, 0.78, rain)
	sun.light_color = Color.WHITE.lerp(Color("f4a064"), dusk).lerp(Color("c0d3e6"), rain)
	sun.light_energy = lerpf(1.0, 0.37, dusk) * lerpf(1.0, 0.34, rain)
