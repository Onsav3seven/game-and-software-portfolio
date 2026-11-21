extends CharacterBody3D

const WALK_SPEED := 3.6
const SPRINT_SPEED := 5.7
const MOUSE_SENSITIVITY := 0.0018
const REVOLVER_COOLDOWN := 0.58
const REVOLVER_RECOIL := 0.085
const REVOLVER_CYLINDER_SIZE := 6
const REVOLVER_RESERVE_SIZE := 24
const REVOLVER_MODEL_SCALE := 0.42
const REVOLVER_MUZZLE_POSITION := Vector3(0.0, 0.294, 0.602)
const FLASHLIGHT_BATTERY_DRAIN := 0.22
const STAMINA_DRAIN := 32.0
const STAMINA_RECOVERY := 21.0
const DISTRACTION_STONE_START := 4
const CHARACTER_SCENE = preload(
	"res://assets/characters/universal_base_characters/models/Superhero_Male_FullBody.gltf"
)
const HUMANOID_ANIMATION_SCENE = preload(
	"res://assets/animations/universal_animation_library/Unreal-Godot/UAL1_Standard.glb"
)
const FIRST_PERSON_ARMS_SCENE = preload(
	"res://assets/kenney_protagonist/kenney_fps_arms.glb"
)
const RIFLE_SCENE = preload("res://assets/guns_low_poly/rifle_akm.glb")
const RIFLE_HOME := Vector3(0.21, -0.265, -0.49)
const REVOLVER_PATH := "res://assets/guns_low_poly/cold_python_revolver.glb"
const MACHETE_SCENE = preload("res://assets/machete_creativetrio_cc0.glb")
const REVOLVER_SHOT_AUDIO = preload("res://assets/sounds/loud_gunshot.wav")
const MELEE_HIT_AUDIO = preload("res://assets/sounds/melee_impact.wav")
const FOOTSTEP_DIRT = preload("res://assets/sounds/footstep_dirt.wav")
const FOOTSTEP_GRASS = preload("res://assets/sounds/footstep_grass.wav")
const FIRST_PERSON_ARMS_SCALE := 0.4
const CAMERA_BASE_PITCH := 0.0
const DIZZY_DURATION := 1.1
const FALL_TAKE_DURATION := 0.55
const FALL_RISE_DURATION := 0.9
const HEAL_PULSE_DURATION := 0.95
const SPRAY_IMPACT := 0.72
const SPRAY_DURATION := 1.65
const DAMAGE_PULSE_DURATION := 0.5

var camera: Camera3D
var flashlight: SpotLight3D
var can_control := false
var _pitch := 0.0
var _recoil_pitch := 0.0
var _character_model: Node3D
var _character_skeleton: Skeleton3D
var _character_animation: AnimationPlayer
var _first_person_arms: Node3D
var _first_person_arms_animation: AnimationPlayer
var _view_hands: Node3D
var _view_palms: Array[Node3D] = []
var _view_sleeves: Array[MeshInstance3D] = []
var _view_hands_light: OmniLight3D
var _character_current_animation := ""
var _character_action_animation := ""
var _weapon_root: Node3D
var _rifle_model: Node3D
var _rifle_flash: OmniLight3D
var _has_rifle := false
var _rifle_equipped := false
var _rifle_before_abduction := false
var _rifle_ammo := 0
var _rifle_reserve := 0
var _rifle_damage_upgrade := false
var _rifle_capacity_upgrade := false
var _rifle_shot_timer := 0.0
var _rifle_reload_timer := 0.0
var _revolver_model: Node3D
var _machete_model: Node3D
var _alien_weapon_model: Node3D
var _alien_muzzle_flash: MeshInstance3D
var _alien_weapon_light: OmniLight3D
var _alien_weapon_audio: AudioStreamPlayer
var _alien_weapon_flash_time := 0.0
var _alien_weapon_cooldown := 0.0
var _alien_weapon_active := false
var _has_alien_weapon := false
var _abduction_disarmed := false
var _ship_blackout := false
var _ship_flashlight_was_visible := false
var _weapon_hud: Label
var _shot_audio: AudioStreamPlayer
var _melee_hit_audio: AudioStreamPlayer3D
var _revolver_ammo := REVOLVER_CYLINDER_SIZE
var _revolver_reserve := REVOLVER_RESERVE_SIZE
var _has_machete := false
var _machete_equipped := false
var _shot_cooldown := 0.0
var _machete_cooldown := 0.0
var _reload_time := 0.0
var _view_kick := 0.0
var _revolver_recoil_time := 0.3
var _pulse_recoil_time := 0.3
var _weapon_pose_aligned := false
var _revolver_rest_pose := Transform3D.IDENTITY
var _pulse_rest_pose := Transform3D.IDENTITY
var _muzzle_flash_time := 0.0
var _muzzle_light: OmniLight3D
var _muzzle_flash: MeshInstance3D
var _hit_marker: Label
var _hit_marker_timer := 0.0
var _hit_confirmation_audio: AudioStreamPlayer
var _character_corruption_layers: Array[ShaderMaterial] = []
var _footstep_audio: AudioStreamPlayer3D
var _footstep_timer := 0.2
var _warning_shove_velocity := Vector3.ZERO
var _warning_shove_time := 0.0
var _flashlight_battery := 100.0
var _stamina := 100.0
var _health := 100.0
var _hostile_invulnerability := 0.0
var _stamina_recovery_delay := 0.0
var _stamina_warning_shown := false
var _is_sprinting := false
var _is_crouching := false
var _crouch_blend := 0.0
var _distraction_stones := DISTRACTION_STONE_START
var _player_collider: CollisionShape3D
var _player_capsule: CapsuleShape3D
var _camera_home_position := Vector3(0.0, 1.64, 0.06)
var _hand_time := 0.0
var _threat_level := 0.0
var _survival_hud: Label
var _battery_bar: ProgressBar
var _stamina_bar: ProgressBar
var _battery_fill: StyleBoxFlat
var _stamina_fill: StyleBoxFlat
var _heartbeat_audio: AudioStreamPlayer
var _dizzy_time := 0.0
var _falling := false
var _fall_blend := 0.0
var _heal_pulse_time := 0.0
var _spray_elapsed := -1.0
var _spray_skeleton: Skeleton3D
var _spray_bones := PackedInt32Array()
var _spray_rest: Array[Transform3D] = []
var _spray_bottle: Node3D
var _spray_mist: CPUParticles3D
var _spray_audio: AudioStreamPlayer
var _spray_light: OmniLight3D
var _spray_apply: Callable
var _spray_weapon_was_visible := true
var _spray_arms_were_visible := true
var _spray_forearms: Array[MeshInstance3D] = []
var _spray_hands: Array[MeshInstance3D] = []
var _damage_pulse_time := 0.0
var _damage_flash_material: ShaderMaterial


func _ready() -> void:
	name = "Player"
	collision_layer = 1
	collision_mask = 1

	_player_collider = CollisionShape3D.new()
	_player_capsule = CapsuleShape3D.new()
	_player_capsule.radius = 0.34
	_player_capsule.height = 1.8
	_player_collider.shape = _player_capsule
	_player_collider.position.y = 0.9
	add_child(_player_collider)

	_build_character_model()

	camera = Camera3D.new()
	camera.name = "FirstPersonCamera"
	camera.position = _camera_home_position
	camera.rotation.x = CAMERA_BASE_PITCH
	camera.fov = 70.0
	camera.near = 0.05
	camera.current = true
	add_child(camera)
	_build_first_person_arms()

	flashlight = SpotLight3D.new()
	flashlight.name = "Flashlight"
	flashlight.light_color = Color("dce8ff")
	flashlight.light_energy = 3.2
	flashlight.spot_range = 28.0
	flashlight.spot_angle = 33.0
	flashlight.spot_angle_attenuation = 0.85
	flashlight.shadow_enabled = true
	flashlight.position = Vector3(0.16, -0.12, -0.08)
	camera.add_child(flashlight)
	_build_weapon_models()
	_build_weapon_hands()
	_build_weapon_hud()
	_build_shot_audio()
	_build_hit_confirmation()
	_build_footstep_audio()
	_build_heartbeat_audio()
	_build_screen_effects()


func _unhandled_input(event: InputEvent) -> void:
	if not can_control or is_using_healing_spray():
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var motion := event as InputEventMouseMotion
		rotate_y(-motion.relative.x * MOUSE_SENSITIVITY)
		_pitch = clampf(_pitch - motion.relative.y * MOUSE_SENSITIVITY, -1.3, 1.3)
		camera.rotation.x = CAMERA_BASE_PITCH + _pitch + _recoil_pitch
	elif event is InputEventKey and event.pressed and not event.echo:
		var key := event as InputEventKey
		if key.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		elif key.keycode == KEY_F:
			if _ship_blackout:
				_show_weapon_status("A escuridão da nave engole a luz da lanterna.", 2.0)
			elif flashlight.visible:
				flashlight.visible = false
			elif _flashlight_battery > 0.0:
				flashlight.visible = true
			else:
				_show_weapon_status("A bateria da lanterna acabou.", 2.0)
		elif key.keycode == KEY_E:
			get_viewport().set_input_as_handled()
			get_parent().inspect_nearest(camera.global_position, -camera.global_basis.z)
		elif key.keycode == KEY_J:
			get_viewport().set_input_as_handled()
			get_parent().call("open_notebook")
		elif key.keycode == KEY_1:
			_equip_revolver()
		elif key.keycode == KEY_2:
			_equip_machete()
		elif key.keycode == KEY_3:
			_equip_alien_weapon()
		elif key.keycode == KEY_4:
			_equip_rifle()
		elif key.keycode == KEY_R:
			if _rifle_equipped:
				_reload_rifle()
			else:
				_reload_revolver()
	elif event is InputEventMouseButton and event.pressed:
		var button := event as InputEventMouseButton
		if button.button_index == MOUSE_BUTTON_LEFT and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			get_viewport().set_input_as_handled()
			_use_weapon()
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	_update_effect_timers(delta)
	if is_using_healing_spray():
		_update_healing_spray(delta)
		velocity = Vector3.ZERO
		return
	if not can_control:
		velocity = Vector3.ZERO
		if _falling:
			_fall_blend = minf(_fall_blend + delta / FALL_TAKE_DURATION, 1.0)
			_apply_fall_camera()
		return
	_weapon_hud.visible = true
	_hostile_invulnerability = maxf(_hostile_invulnerability - delta, 0.0)
	_shot_cooldown = maxf(_shot_cooldown - delta, 0.0)
	_rifle_shot_timer = maxf(_rifle_shot_timer - delta, 0.0)
	var was_reloading := _rifle_reload_timer > 0.0
	_rifle_reload_timer = maxf(_rifle_reload_timer - delta, 0.0)
	if was_reloading and _rifle_reload_timer == 0.0:
		var loaded := mini(_rifle_capacity() - _rifle_ammo, _rifle_reserve)
		_rifle_ammo += loaded
		_rifle_reserve -= loaded
		_refresh_weapon_hud()
	_machete_cooldown = maxf(_machete_cooldown - delta, 0.0)
	_reload_time = maxf(_reload_time - delta, 0.0)
	_warning_shove_time = maxf(_warning_shove_time - delta, 0.0)
	_recoil_pitch = move_toward(_recoil_pitch, 0.0, delta * 0.62)
	_view_kick = move_toward(_view_kick, 0.0, delta * 1.8)
	_revolver_recoil_time += delta
	_pulse_recoil_time += delta
	_hand_time += delta
	_update_survival(delta)
	_is_crouching = Input.is_action_pressed("crouch")
	if not _is_crouching and _crouch_blend > 0.0 and not _can_stand_up():
		_is_crouching = true
	_crouch_blend = move_toward(
		_crouch_blend, 1.0 if _is_crouching else 0.0, delta * 5.0
	)
	_player_capsule.height = lerpf(1.8, 1.12, _crouch_blend)
	_player_collider.position.y = _player_capsule.height * 0.5
	_muzzle_flash_time = maxf(_muzzle_flash_time - delta, 0.0)
	_muzzle_flash.visible = _muzzle_flash_time > 0.0
	_muzzle_light.visible = _muzzle_flash_time > 0.0
	_alien_weapon_cooldown = maxf(_alien_weapon_cooldown - delta, 0.0)
	_alien_weapon_flash_time = maxf(_alien_weapon_flash_time - delta, 0.0)
	_alien_muzzle_flash.visible = _alien_weapon_flash_time > 0.0
	_alien_weapon_light.visible = _alien_weapon_flash_time > 0.0
	_hit_marker_timer = maxf(_hit_marker_timer - delta, 0.0)
	if _hit_marker != null:
		_hit_marker.visible = _hit_marker_timer > 0.0
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	var movement_weight := clampf(horizontal_speed / SPRINT_SPEED, 0.0, 1.0)
	var camera_bob := movement_weight * (0.024 if not _is_sprinting else 0.045)
	var idle_sway := 0.0025 + (1.0 - _flashlight_battery / 100.0) * 0.004
	camera.position = _camera_home_position - Vector3(0.0, 0.56 * _crouch_blend, 0.0) + Vector3(
		sin(_hand_time * 8.2) * (idle_sway + camera_bob * 0.28),
		absf(sin(_hand_time * 8.2)) * camera_bob,
		0.0
	)
	camera.rotation.x = CAMERA_BASE_PITCH + _pitch + _recoil_pitch
	camera.fov = 70.0 + movement_weight * (2.6 if _is_sprinting else 0.0) + _view_kick * 3.0
	_update_weapon_pose()
	var input_direction := Input.get_vector(
		"move_left", "move_right", "move_forward", "move_back"
	)
	var move_direction := global_basis * Vector3(input_direction.x, 0.0, input_direction.y)
	var wants_to_sprint := (
		Input.is_action_pressed("sprint")
		and not _is_crouching
		and input_direction.length_squared() > 0.01
		and _stamina > 0.0
	)
	_is_sprinting = wants_to_sprint
	var max_speed := (
		SPRINT_SPEED if wants_to_sprint else (2.0 if _is_crouching else WALK_SPEED)
	)
	if wants_to_sprint:
		_stamina = maxf(_stamina - STAMINA_DRAIN * delta, 0.0)
		_stamina_recovery_delay = 1.1
		if _stamina <= 0.0 and not _stamina_warning_shown:
			_stamina_warning_shown = true
			_show_weapon_status("Você está sem fôlego. Caminhe para recuperar.", 2.5)
			wants_to_sprint = false
			max_speed = WALK_SPEED
	_is_sprinting = wants_to_sprint
	velocity.x = move_direction.x * max_speed
	velocity.z = move_direction.z * max_speed
	if not is_on_floor():
		velocity.y -= 9.8 * delta
	else:
		velocity.y = 0.0
	if _warning_shove_time > 0.0:
		var shove_weight := clampf(_warning_shove_time / 0.32, 0.0, 1.0)
		velocity.x += _warning_shove_velocity.x * shove_weight
		velocity.z += _warning_shove_velocity.z * shove_weight
		velocity.y = maxf(velocity.y, _warning_shove_velocity.y * shove_weight)
		_warning_shove_velocity = _warning_shove_velocity.move_toward(
			Vector3.ZERO, delta * 16.0
		)
	move_and_slide()
	_update_character_animation()
	_update_footsteps(delta)
	_update_survival_hud()
	_apply_camera_effects(delta)
	if Input.is_action_just_pressed("throw_distraction"):
		_throw_distraction()


func _update_survival(delta: float) -> void:
	if flashlight.visible:
		_flashlight_battery = maxf(_flashlight_battery - FLASHLIGHT_BATTERY_DRAIN * delta, 0.0)
		if _flashlight_battery <= 0.0:
			flashlight.visible = false
			_show_weapon_status("A lanterna apagou: bateria esgotada.", 3.0)
	if _stamina_recovery_delay > 0.0:
		_stamina_recovery_delay = maxf(_stamina_recovery_delay - delta, 0.0)
	elif _stamina < 100.0:
		_stamina = minf(_stamina + STAMINA_RECOVERY * delta, 100.0)
		if _stamina > 20.0:
			_stamina_warning_shown = false
	var fatigue := 1.0 - _stamina / 100.0
	var stress := maxf(_threat_level, fatigue * 0.8)
	if _heartbeat_audio != null:
		_heartbeat_audio.volume_db = lerpf(-38.0, -17.0, stress)
	var low_battery := 1.0 - _flashlight_battery / 100.0
	if flashlight.visible:
		flashlight.light_energy = 3.2 * (
			1.0 - low_battery * 0.12
			+ sin(_hand_time * 17.0) * low_battery * 0.045
		)


func _update_survival_hud() -> void:
	if _survival_hud == null:
		return
	_survival_hud.visible = true
	_battery_bar.visible = true
	_stamina_bar.visible = true
	var health_state := "VIDA  %03d%%" % int(round(_health))
	var lantern_state := "LANTERNA  %02d%%" % int(round(_flashlight_battery))
	var stamina_state := "FÔLEGO  %02d%%" % int(round(_stamina))
	_survival_hud.text = health_state + "   ·   " + lantern_state + "   ·   " + stamina_state
	if _is_crouching:
		_survival_hud.text += "   ·   AGACHADO"
	_battery_bar.value = _flashlight_battery
	_stamina_bar.value = _stamina
	if _flashlight_battery < 20.0:
		_battery_fill.bg_color = Color("e49a79")
	else:
		_battery_fill.bg_color = Color("d8c99a")
	_stamina_fill.bg_color = Color("cf9a72") if _stamina < 25.0 else Color("aab98a")


func get_fatigue_ratio() -> float:
	return 1.0 - _stamina / 100.0


func get_threat_level() -> float:
	return _threat_level


func is_crouching() -> bool:
	return _is_crouching


func is_sprinting() -> bool:
	return _is_sprinting


func _can_stand_up() -> bool:
	var standing_capsule := CapsuleShape3D.new()
	standing_capsule.radius = 0.34
	standing_capsule.height = 1.8
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = standing_capsule
	query.transform = global_transform * Transform3D(Basis.IDENTITY, Vector3.UP * 0.9)
	query.exclude = [get_rid()]
	query.collision_mask = collision_mask
	query.collide_with_areas = false
	return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()


func get_save_data() -> Dictionary:
	return {
		"flashlight_battery": _flashlight_battery,
		"stamina": _stamina,
		"health": _health,
		"revolver_ammo": _revolver_ammo,
		"revolver_reserve": _revolver_reserve,
		"has_machete": _has_machete,
		"machete_equipped": _machete_equipped,
		"has_alien_weapon": _has_alien_weapon,
		"has_rifle": _has_rifle,
		"rifle_equipped": _rifle_equipped,
		"rifle_ammo": _rifle_ammo,
		"rifle_reserve": _rifle_reserve,
		"rifle_damage_upgrade": _rifle_damage_upgrade,
		"rifle_capacity_upgrade": _rifle_capacity_upgrade,
		"distraction_stones": _distraction_stones,
	}


func apply_save_data(data: Dictionary) -> void:
	_flashlight_battery = clampf(float(data.get("flashlight_battery", 100.0)), 0.0, 100.0)
	_stamina = clampf(float(data.get("stamina", 100.0)), 0.0, 100.0)
	_health = clampf(float(data.get("health", 100.0)), 1.0, 100.0)
	_revolver_ammo = clampi(
		int(data.get("revolver_ammo", data.get("shotgun_ammo", REVOLVER_CYLINDER_SIZE))),
		0,
		REVOLVER_CYLINDER_SIZE
	)
	_revolver_reserve = maxi(
		int(data.get("revolver_reserve", data.get("shotgun_reserve", REVOLVER_RESERVE_SIZE))),
		0
	)
	_has_machete = bool(data.get("has_machete", false))
	_machete_equipped = _has_machete and bool(data.get("machete_equipped", false))
	_has_alien_weapon = bool(data.get("has_alien_weapon", false))
	_has_rifle = bool(data.get("has_rifle", false))
	_rifle_damage_upgrade = _has_rifle and bool(data.get("rifle_damage_upgrade", false))
	_rifle_capacity_upgrade = _has_rifle and bool(data.get("rifle_capacity_upgrade", false))
	_rifle_ammo = clampi(int(data.get("rifle_ammo", 0)), 0, _rifle_capacity())
	_rifle_reserve = maxi(int(data.get("rifle_reserve", 0)), 0)
	_rifle_equipped = _has_rifle and bool(data.get("rifle_equipped", false))
	_alien_weapon_active = _has_alien_weapon and not _rifle_equipped
	_distraction_stones = clampi(
		int(data.get("distraction_stones", DISTRACTION_STONE_START)),
		0,
		DISTRACTION_STONE_START
	)
	flashlight.visible = _flashlight_battery > 0.0
	_update_survival_hud()
	_update_weapon_pose()
	_update_character_animation()
	_refresh_weapon_hud()


func add_revolver_ammo(amount: int) -> int:
	var previous_total := _revolver_ammo + _revolver_reserve
	_revolver_reserve += maxi(amount, 0)
	_refresh_weapon_hud()
	return _revolver_ammo + _revolver_reserve - previous_total


func is_using_healing_spray() -> bool:
	return _spray_elapsed >= 0.0


func start_healing_spray(apply_treatment: Callable) -> void:
	if _first_person_arms_animation == null or _spray_skeleton == null or _spray_bones.size() != 6:
		apply_treatment.call()
		return
	_first_person_arms_animation.play("FALSE_Idle")
	_first_person_arms_animation.seek(0.0, true)
	_first_person_arms_animation.pause()
	_spray_skeleton.force_update_all_bone_transforms()
	_spray_rest.clear()
	for bone in _spray_bones:
		_spray_rest.append(_spray_skeleton.get_bone_global_pose(bone))
	_spray_apply = apply_treatment
	_spray_elapsed = 0.0
	_spray_weapon_was_visible = _weapon_root.visible
	_weapon_root.hide()
	_rifle_model.hide()
	_view_hands.hide()
	_spray_arms_were_visible = _first_person_arms.visible
	_first_person_arms.hide()


func _update_healing_spray(delta: float) -> void:
	var previous := _spray_elapsed
	_spray_elapsed += delta
	var lift := smoothstep(0.0, 0.53, _spray_elapsed)
	var lower := 1.0 - smoothstep(1.17, SPRAY_DURATION, _spray_elapsed)
	var weight := lift * lower
	var left_hand := Vector3(0.045, -0.22, -0.56)
	var right_hand := Vector3(0.15, -0.14, -0.42)
	_pose_spray_arm(0, Vector3(-0.22, -0.28, -0.57), left_hand, weight)
	_pose_spray_arm(3, Vector3(0.25, -0.28, -0.51), right_hand, weight)
	for side in 2:
		var elbow := _spray_joint_in_camera(side * 3 + 1)
		var wrist := _spray_joint_in_camera(side * 3 + 2)
		var arm := _spray_forearms[side]
		arm.position = (elbow + wrist) * 0.5
		arm.quaternion = Quaternion(Vector3.UP, (wrist - elbow).normalized())
		arm.visible = weight > 0.16
		var hand := _spray_hands[side]
		hand.position = wrist + (wrist - elbow).normalized() * 0.035
		hand.quaternion = arm.quaternion
		hand.visible = arm.visible
	var hand_position := _spray_skeleton.to_global(
		_spray_skeleton.get_bone_global_pose(_spray_bones[5]).origin
	)
	_spray_bottle.position = camera.to_local(hand_position) + Vector3(-0.032, 0.031, -0.025)
	_spray_bottle.rotation.z = -0.30 - weight * 0.37
	_spray_bottle.visible = weight > 0.2
	_spray_light.light_energy = weight * 0.72
	if previous < SPRAY_IMPACT and _spray_elapsed >= SPRAY_IMPACT:
		var forearm := _spray_skeleton.to_global(
			_spray_skeleton.get_bone_global_pose(_spray_bones[1]).origin
		)
		var wrist := _spray_skeleton.to_global(
			_spray_skeleton.get_bone_global_pose(_spray_bones[2]).origin
		)
		_spray_mist.position = _spray_bottle.position + Vector3(-0.037, 0.051, 0)
		_spray_mist.direction = _spray_mist.position.direction_to(camera.to_local(forearm.lerp(wrist, 0.68)))
		_spray_mist.restart()
		_spray_mist.emitting = true
		_spray_audio.play()
		_spray_apply.call()
		_spray_apply = Callable()
	if _spray_elapsed >= SPRAY_DURATION:
		_spray_elapsed = -1.0
		_spray_bottle.hide()
		_spray_light.light_energy = 0.0
		_weapon_root.visible = _spray_weapon_was_visible
		_update_weapon_pose()
		_first_person_arms.visible = _spray_arms_were_visible
		for side in 2:
			_spray_forearms[side].hide()
			_spray_hands[side].hide()
		_first_person_arms_animation.play("FALSE_Idle", 0.12)
	_update_survival_hud()


func _spray_joint_in_camera(index: int) -> Vector3:
	var pose := _spray_skeleton.get_bone_global_pose(_spray_bones[index])
	return camera.to_local(_spray_skeleton.to_global(pose.origin))


func _pose_spray_arm(first: int, elbow: Vector3, wrist: Vector3, weight: float) -> void:
	var shoulder := _spray_rest[first].origin
	var rest_elbow := _spray_rest[first + 1].origin
	var rest_wrist := _spray_rest[first + 2].origin
	var target_elbow := _spray_skeleton.to_local(camera.to_global(elbow))
	var target_wrist := _spray_skeleton.to_local(camera.to_global(wrist))
	var upper_direction := (rest_elbow - shoulder).normalized().slerp(
		(target_elbow - shoulder).normalized(), weight
	)
	var elbow_position := shoulder + upper_direction * shoulder.distance_to(rest_elbow)
	var fore_direction := (rest_wrist - rest_elbow).normalized().slerp(
		(target_wrist - elbow_position).normalized(), weight
	)
	var wrist_position := elbow_position + fore_direction * rest_elbow.distance_to(rest_wrist)
	var upper_turn := Quaternion((rest_elbow - shoulder).normalized(), upper_direction)
	var fore_turn := Quaternion((rest_wrist - rest_elbow).normalized(), fore_direction)
	_spray_skeleton.set_bone_global_pose(_spray_bones[first],
		Transform3D(Basis(upper_turn) * _spray_rest[first].basis, shoulder))
	_spray_skeleton.set_bone_global_pose(_spray_bones[first + 1],
		Transform3D(Basis(fore_turn) * _spray_rest[first + 1].basis, elbow_position))
	_spray_skeleton.set_bone_global_pose(_spray_bones[first + 2],
		Transform3D(Basis(fore_turn) * _spray_rest[first + 2].basis, wrist_position))


func restore_health(amount: float) -> float:
	var previous_health := _health
	_health = minf(_health + maxf(amount, 0.0), 100.0)
	_update_survival_hud()
	var healed := _health - previous_health
	if healed > 0.0:
		_heal_pulse_time = HEAL_PULSE_DURATION
	return healed


func get_health() -> float:
	return _health


func _build_screen_effects() -> void:
	var layer := CanvasLayer.new()
	layer.name = "EfeitosDeDanoELeitura"
	layer.layer = 6
	add_child(layer)
	var overlay := ColorRect.new()
	overlay.name = "PulsoDeDanoELeitura"
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;

uniform float damage : hint_range(0.0, 1.0) = 0.0;
uniform float heal : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 centered = SCREEN_UV * 2.0 - 1.0;
	float edge = smoothstep(0.06, 1.1, dot(centered, centered));
	float total = damage + heal;
	vec3 color = mix(
		vec3(0.58, 0.06, 0.05),
		vec3(0.15, 0.66, 0.30),
		heal / max(total, 0.0001)
	);
	float strength = clamp(total, 0.0, 1.0);
	COLOR = vec4(color, edge * strength * 0.72);
}
"""
	_damage_flash_material = ShaderMaterial.new()
	_damage_flash_material.shader = shader
	overlay.material = _damage_flash_material
	layer.add_child(overlay)


func _update_effect_timers(delta: float) -> void:
	_dizzy_time = maxf(_dizzy_time - delta, 0.0)
	_heal_pulse_time = maxf(_heal_pulse_time - delta, 0.0)
	_damage_pulse_time = maxf(_damage_pulse_time - delta, 0.0)
	if _damage_flash_material == null:
		return
	_damage_flash_material.set_shader_parameter(
		"damage", _damage_pulse_time / DAMAGE_PULSE_DURATION
	)
	_damage_flash_material.set_shader_parameter("heal", _heal_pulse_curve())


func _apply_fall_camera() -> void:
	var eased := smoothstep(0.0, 1.0, _fall_blend)
	camera.position = (
		_camera_home_position - Vector3(0.0, 0.56 * _crouch_blend, 0.0)
		+ Vector3(0.0, -1.02 * eased, 0.0) + _dizzy_shake()
	)
	camera.rotation.x = CAMERA_BASE_PITCH + _pitch - 0.92 * eased
	camera.rotation.z = 0.32 * eased + _dizzy_roll()
	camera.fov = 70.0


func _apply_camera_effects(delta: float) -> void:
	if _fall_blend > 0.0:
		_fall_blend = maxf(_fall_blend - delta / FALL_RISE_DURATION, 0.0)
	var eased := smoothstep(0.0, 1.0, _fall_blend)
	camera.position += Vector3(0.0, -1.02 * eased, 0.0) + _dizzy_shake()
	camera.rotation.x += -0.92 * eased
	camera.rotation.z = 0.32 * eased + _dizzy_roll()
	camera.fov += 7.0 * _heal_pulse_curve()


func _dizzy_roll() -> float:
	if _dizzy_time <= 0.0:
		return 0.0
	var strength := clampf(_dizzy_time / DIZZY_DURATION, 0.0, 1.0)
	return sin(_dizzy_time * 16.0) * 0.05 * strength


func _dizzy_shake() -> Vector3:
	if _dizzy_time <= 0.0:
		return Vector3.ZERO
	var strength := clampf(_dizzy_time / DIZZY_DURATION, 0.0, 1.0)
	return Vector3(
		sin(_dizzy_time * 23.0), cos(_dizzy_time * 19.0), 0.0
	) * 0.014 * strength


func _heal_pulse_curve() -> float:
	if _heal_pulse_time <= 0.0:
		return 0.0
	var progress := 1.0 - _heal_pulse_time / HEAL_PULSE_DURATION
	return sin(progress * PI)


func has_alien_weapon() -> bool:
	return _has_alien_weapon


func set_threat_level(level: float) -> void:
	_threat_level = clampf(level, 0.0, 1.0)


func receive_warning_shove(from_position: Vector3) -> void:
	var away := global_position - from_position
	away.y = 0.0
	if away.length_squared() < 0.001:
		away = -global_basis.z
	away = away.normalized()
	_warning_shove_velocity = away * 4.2 + Vector3.UP * 1.25
	_warning_shove_time = 0.32


func receive_hostile_attack(damage: int, from_position: Vector3) -> void:
	if not can_control or _hostile_invulnerability > 0.0:
		return
	_health = maxf(_health - float(damage), 0.0)
	_damage_pulse_time = DAMAGE_PULSE_DURATION
	receive_warning_shove(from_position)
	_show_weapon_status("O agressor acertou você. Vida: %d%%." % int(_health), 2.0)
	_update_survival_hud()
	if _health > 0.0:
		_dizzy_time = DIZZY_DURATION
		return
	can_control = false
	_falling = true
	_show_weapon_status("Você caiu. Recuperando o fôlego...", 2.2)
	await get_tree().create_timer(2.2).timeout
	if not is_inside_tree():
		return
	_health = 55.0
	_falling = false
	_heal_pulse_time = HEAL_PULSE_DURATION
	_hostile_invulnerability = 2.5
	_warning_shove_time = 0.0
	_warning_shove_velocity = Vector3.ZERO
	velocity = Vector3.ZERO
	can_control = true
	_show_weapon_status("Você recobra a consciência no mesmo lugar.", 3.0)
	_update_survival_hud()


func _build_character_model() -> void:
	_character_model = CHARACTER_SCENE.instantiate() as Node3D
	if _character_model == null:
		push_error("O modelo humanoide não pôde ser instanciado.")
		return
	_character_model.name = "ProtagonistaCompleto"
	_character_model.rotation.y = PI
	add_child(_character_model)
	_character_skeleton = _character_model.find_child(
		"Skeleton3D", true, false
	) as Skeleton3D
	if _character_skeleton == null:
		push_error("O personagem não contém um Skeleton3D.")
		return

	var animation_scene := HUMANOID_ANIMATION_SCENE.instantiate() as Node3D
	if animation_scene == null:
		push_error("A biblioteca de animações humanoides não pôde ser instanciada.")
		return
	var source_skeleton := animation_scene.find_child(
		"Skeleton3D", true, false
	) as Skeleton3D
	var source_animation := animation_scene.find_child(
		"AnimationPlayer", true, false
	) as AnimationPlayer
	if source_skeleton == null or source_animation == null:
		push_error("A biblioteca não contém o esqueleto ou AnimationPlayer esperados.")
		animation_scene.free()
		return
	if not _skeletons_match(_character_skeleton, source_skeleton):
		push_error("O rig do personagem não corresponde ao rig das animações.")
		animation_scene.free()
		return

	var animation_library := AnimationLibrary.new()
	for animation_name in source_animation.get_animation_list():
		var animation := source_animation.get_animation(animation_name).duplicate(true) as Animation
		if animation == null:
			push_error("Não foi possível copiar a animação %s." % animation_name)
			animation_scene.free()
			return
		var add_error := animation_library.add_animation(animation_name, animation)
		if add_error != OK:
			push_error("Não foi possível registrar a animação %s." % animation_name)
			animation_scene.free()
			return

	var animation_player := AnimationPlayer.new()
	animation_player.name = "AnimacoesDoProtagonista"
	animation_player.root_node = NodePath("..")
	_character_model.add_child(animation_player)
	var library_error := animation_player.add_animation_library("", animation_library)
	if library_error != OK:
		push_error("Não foi possível ligar as animações ao personagem.")
		animation_scene.free()
		return
	_character_animation = animation_player
	_character_animation.animation_finished.connect(_on_character_animation_finished)
	for animation_name in [
		"Idle", "Walk", "Jog_Fwd", "Sprint", "Pistol_Idle", "Sword_Idle",
	]:
		if _character_animation.has_animation(animation_name):
			_character_animation.get_animation(animation_name).loop_mode = Animation.LOOP_LINEAR
	animation_scene.free()
	_add_character_corruption_overlay(_character_model)
	for mesh_node in _character_model.find_children("*", "MeshInstance3D", true, false):
		(mesh_node as MeshInstance3D).visible = false
	_set_character_animation("Pistol_Idle")


func _skeletons_match(target: Skeleton3D, source: Skeleton3D) -> bool:
	if target.get_bone_count() != source.get_bone_count():
		return false
	for bone_index in target.get_bone_count():
		if (target.get_bone_name(bone_index) != source.get_bone_name(bone_index)
				or target.get_bone_parent(bone_index) != source.get_bone_parent(bone_index)):
			return false
	return true


func _build_first_person_arms() -> void:
	_first_person_arms = FIRST_PERSON_ARMS_SCENE.instantiate() as Node3D
	if _first_person_arms == null:
		push_error("O modelo de braços em primeira pessoa não pôde ser instanciado.")
		return
	_first_person_arms.name = "BracosEmPrimeiraPessoa"
	_first_person_arms.scale = Vector3(
		-FIRST_PERSON_ARMS_SCALE, FIRST_PERSON_ARMS_SCALE, FIRST_PERSON_ARMS_SCALE
	)
	_first_person_arms.position = Vector3(0.0, -1.34, -0.65)
	camera.add_child(_first_person_arms)
	_first_person_arms_animation = _first_person_arms.find_child(
		"AnimationPlayer", true, false
	) as AnimationPlayer
	if _first_person_arms_animation == null:
		push_error("Os braços em primeira pessoa não contêm AnimationPlayer.")
		return
	for animation_name in ["FALSE_Idle", "FALSE_Run"]:
		if not _first_person_arms_animation.has_animation(animation_name):
			push_error("A animação %s não está no modelo de braços." % animation_name)
			return
		_first_person_arms_animation.get_animation(animation_name).loop_mode = Animation.LOOP_LINEAR
	_first_person_arms_animation.play("FALSE_Idle")
	for node in _first_person_arms.find_children("*", "MeshInstance3D", true, false):
		(node as MeshInstance3D).hide()
	_build_healing_spray()


func _build_healing_spray() -> void:
	_spray_skeleton = _first_person_arms.find_child("Skeleton3D", true, false) as Skeleton3D
	if _spray_skeleton == null:
		return
	for name in ["LeftArm", "LeftForeArm", "LeftHand", "RightArm", "RightForeArm", "RightHand"]:
		var bone := _spray_skeleton.find_bone(name)
		if bone < 0:
			_spray_bones.clear()
			return
		_spray_bones.append(bone)

	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color("a9785b")
	skin.roughness = 0.92
	skin.emission_enabled = true
	skin.emission = Color("533327")
	skin.emission_energy_multiplier = 0.32
	for side in 2:
		var forearm := CylinderMesh.new()
		forearm.top_radius = 0.025
		forearm.bottom_radius = 0.041
		forearm.height = 0.215
		forearm.radial_segments = 7
		forearm.material = skin
		var arm_mesh := MeshInstance3D.new()
		arm_mesh.mesh = forearm
		camera.add_child(arm_mesh)
		arm_mesh.hide()
		_spray_forearms.append(arm_mesh)

		var palm := BoxMesh.new()
		palm.size = Vector3(0.053, 0.078, 0.043)
		palm.material = skin
		var hand_mesh := MeshInstance3D.new()
		hand_mesh.mesh = palm
		camera.add_child(hand_mesh)
		hand_mesh.hide()
		_spray_hands.append(hand_mesh)

	_spray_bottle = Node3D.new()
	_spray_bottle.name = "SprayMedico"
	camera.add_child(_spray_bottle)
	_spray_bottle.hide()
	for part in [[0.021, 0.098, 0.0, Color("a4b2a7")],
			[0.022, 0.035, 0.0, Color("384d43")],
			[0.014, 0.026, 0.059, Color("323b3a")]]:
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = part[0]
		cylinder.bottom_radius = part[0]
		cylinder.height = part[1]
		cylinder.radial_segments = 10
		var material := StandardMaterial3D.new()
		material.albedo_color = part[3]
		material.roughness = 0.6
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		cylinder.material = material
		var mesh := MeshInstance3D.new()
		mesh.mesh = cylinder
		mesh.position.y = part[2]
		_spray_bottle.add_child(mesh)

	_spray_light = OmniLight3D.new()
	_spray_light.position = Vector3(0.0, -0.04, -0.27)
	_spray_light.light_color = Color("d0e4dc")
	_spray_light.omni_range = 0.8
	_spray_light.light_energy = 0.0
	camera.add_child(_spray_light)

	_spray_mist = CPUParticles3D.new()
	_spray_mist.emitting = false
	_spray_mist.one_shot = true
	_spray_mist.amount = 40
	_spray_mist.lifetime = 0.42
	_spray_mist.local_coords = true
	_spray_mist.gravity = Vector3.ZERO
	_spray_mist.spread = 12.0
	_spray_mist.initial_velocity_min = 0.45
	_spray_mist.initial_velocity_max = 0.9
	var drop := SphereMesh.new()
	drop.radius = 0.008
	drop.height = 0.016
	drop.radial_segments = 6
	drop.rings = 3
	var vapor := StandardMaterial3D.new()
	vapor.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	vapor.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	vapor.albedo_color = Color(0.8, 0.92, 0.87, 0.42)
	drop.material = vapor
	_spray_mist.mesh = drop
	camera.add_child(_spray_mist)

	_spray_audio = AudioStreamPlayer.new()
	_spray_audio.volume_db = -17.0
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	var samples := PackedByteArray()
	samples.resize(16000)
	var rng := RandomNumberGenerator.new()
	rng.seed = 83
	var previous := 0.0
	for index in 8000:
		var noise := rng.randf_range(-1.0, 1.0)
		var envelope := sin(PI * float(index) / 8000.0)
		samples.encode_s16(index * 2, int((noise - previous) * envelope * 8500.0))
		previous = noise
	stream.data = samples
	_spray_audio.stream = stream
	add_child(_spray_audio)


func _build_weapon_models() -> void:
	_weapon_root = Node3D.new()
	_weapon_root.name = "ArmasDoProtagonista"
	camera.add_child(_weapon_root)
	_weapon_root.position = Vector3(0.25, -0.34, -0.61)
	_weapon_root.rotation.y = PI
	_weapon_root.scale = Vector3.ONE * FIRST_PERSON_ARMS_SCALE
	_revolver_model = Node3D.new()
	_revolver_model.name = "Revolver"
	_weapon_root.add_child(_revolver_model)
	var gltf_document := GLTFDocument.new()
	var gltf_state := GLTFState.new()
	var import_error := gltf_document.append_from_file(REVOLVER_PATH, gltf_state)
	if import_error != OK:
		push_error("Não foi possível carregar o revólver GLB: %s." % error_string(import_error))
		return
	var revolver_scene := gltf_document.generate_scene(gltf_state)
	if revolver_scene == null:
		push_error("Não foi possível gerar a cena do revólver.")
		return
	revolver_scene.name = "ModeloColtPython"
	revolver_scene.scale = Vector3.ONE * REVOLVER_MODEL_SCALE / FIRST_PERSON_ARMS_SCALE
	_revolver_model.add_child(revolver_scene)
	_tone_down_weapon_materials(revolver_scene)
	_muzzle_flash = MeshInstance3D.new()
	var flash_mesh := SphereMesh.new()
	flash_mesh.radius = 0.035
	flash_mesh.height = 0.07
	_muzzle_flash.mesh = flash_mesh
	_muzzle_flash.material_override = _material(Color("ffc76c"), 0.2, Color("ff9c36"), 4.0)
	_muzzle_flash.visible = false
	_revolver_model.add_child(_muzzle_flash)
	_muzzle_light = OmniLight3D.new()
	_muzzle_light.position = _muzzle_flash.position
	_muzzle_light.light_color = Color("ffc477")
	_muzzle_light.light_energy = 1.1
	_muzzle_light.omni_range = 1.5
	_muzzle_light.visible = false
	_revolver_model.add_child(_muzzle_light)

	_machete_model = Node3D.new()
	_machete_model.name = "Facao"
	_weapon_root.add_child(_machete_model)
	var machete_model := MACHETE_SCENE.instantiate() as Node3D
	machete_model.name = "ModeloFacaoCreativeTrio"
	machete_model.scale = Vector3.ONE * (0.45 / FIRST_PERSON_ARMS_SCALE)
	_machete_model.add_child(machete_model)
	_machete_model.visible = false
	_build_alien_weapon()
	_build_rifle()
	call_deferred("_align_revolver_to_pose")


## Escurece os materiais do modelo importado para combinar com a cena noturna.
func _tone_down_weapon_materials(root: Node) -> void:
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := node as MeshInstance3D
		if mesh_instance == null:
			continue
		for surface_index in mesh_instance.get_surface_override_material_count():
			var source := mesh_instance.get_surface_override_material(surface_index)
			if (
				source == null and mesh_instance.mesh != null
				and surface_index < mesh_instance.mesh.get_surface_count()
			):
				source = mesh_instance.mesh.surface_get_material(surface_index)
			if source is BaseMaterial3D:
				var material := (source as BaseMaterial3D).duplicate() as BaseMaterial3D
				material.albedo_color = material.albedo_color.darkened(0.62)
				material.metallic = minf(material.metallic, 0.35)
				material.roughness = maxf(material.roughness, 0.55)
				mesh_instance.set_surface_override_material(surface_index, material)


func _build_weapon_hands() -> void:
	_view_hands = Node3D.new()
	_view_hands.name = "MaosDoMarcos"
	camera.add_child(_view_hands)
	var skin := _material(Color("ad826b"), 0.82, Color("765144"), 0.24)
	var fabric := _material(Color("4c4c40"), 0.97, Color("33382e"), 0.12)
	for side in [-1.0, 1.0]:
		var sleeve := MeshInstance3D.new()
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = 0.041
		cylinder.bottom_radius = 0.066
		cylinder.height = 1.0
		cylinder.radial_segments = 8
		cylinder.material = fabric
		sleeve.mesh = cylinder
		sleeve.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_view_hands.add_child(sleeve)
		_view_sleeves.append(sleeve)
		var hand := Node3D.new()
		_view_hands.add_child(hand)
		_view_palms.append(hand)
		_add_box("Palma", Vector3(0.064, 0.078, 0.056), Vector3.ZERO, skin, hand)
		for digit in 4:
			var finger := _add_box("Dedo", Vector3(0.016, 0.048 - absf(digit - 1.0) * 0.005, 0.031),
				Vector3((digit - 1.5) * 0.016, 0.025, -0.025), skin, hand)
			finger.rotation.x = -0.54
		var thumb := _add_box("Polegar", Vector3(0.022, 0.046, 0.032),
			Vector3(side * 0.031, 0.012, 0.009), skin, hand)
		thumb.rotation.z = side * 0.54
		for child in hand.get_children():
			(child as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add_character_corruption_overlay(_view_hands)
	_view_hands_light = OmniLight3D.new()
	_view_hands_light.position = Vector3(0.08, -0.15, -0.43)
	_view_hands_light.omni_range = 0.85
	_view_hands_light.light_color = Color("d5dce8")
	_view_hands_light.light_energy = 0.6
	_view_hands.add_child(_view_hands_light)
	_update_weapon_hands()


func _update_weapon_hands() -> void:
	if _view_hands == null:
		return
	_view_hands.visible = not is_using_healing_spray()
	if not _view_hands.visible:
		return
	var left := Vector3(-0.24, -0.36, -0.48)
	var right := Vector3(0.26, -0.36, -0.49)
	if _rifle_equipped and not _abduction_disarmed:
		left = camera.to_local(_rifle_model.to_global(Vector3(0.036, -0.018, 0.29)))
		right = camera.to_local(_rifle_model.to_global(Vector3(-0.037, -0.055, 0.018)))
	elif _alien_weapon_active:
		left = camera.to_local(_alien_weapon_model.to_global(Vector3(0.11, -0.15, 0.15)))
		right = camera.to_local(_alien_weapon_model.to_global(Vector3(-0.09, -0.16, 0.10)))
	elif _machete_equipped and not _abduction_disarmed:
		right = camera.to_local(_machete_model.to_global(Vector3(0.0, 0.0, 0.035)))
	elif not _abduction_disarmed:
		left = camera.to_local(_revolver_model.to_global(Vector3(0.11, 0.11, 0.06)))
		right = camera.to_local(_revolver_model.to_global(Vector3(-0.088, 0.14, -0.015)))
	var sway := sin(_hand_time * 8.0) * 0.004
	_place_weapon_hand(0, left + Vector3(0, sway, 0), Vector3(-0.36, -0.59, -0.19))
	_place_weapon_hand(1, right + Vector3(0, sway, 0), Vector3(0.44, -0.57, -0.18))


func _place_weapon_hand(index: int, wrist: Vector3, elbow: Vector3) -> void:
	var sleeve := _view_sleeves[index]
	var offset := wrist - elbow
	var orientation := Quaternion(Vector3.UP, offset.normalized())
	sleeve.position = (wrist + elbow) * 0.5
	sleeve.quaternion = orientation
	sleeve.scale.y = offset.length()
	_view_palms[index].position = wrist
	_view_palms[index].quaternion = orientation


func _build_rifle() -> void:
	_rifle_model = Node3D.new()
	_rifle_model.name = "Rifle"
	camera.add_child(_rifle_model)
	_rifle_model.hide()
	var model := RIFLE_SCENE.instantiate() as Node3D
	model.scale = Vector3.ONE * 0.38
	_rifle_model.add_child(model)
	_rifle_flash = OmniLight3D.new()
	_rifle_flash.position = Vector3(0.0, 0.10, 0.51)
	_rifle_flash.light_color = Color("ffc781")
	_rifle_flash.light_energy = 1.4
	_rifle_flash.omni_range = 2.0
	_rifle_flash.hide()
	_rifle_model.add_child(_rifle_flash)


func _rifle_capacity() -> int:
	return 10 if _rifle_capacity_upgrade else 6


func buy_rifle_item(item: String) -> bool:
	if item == "rifle":
		if _has_rifle:
			return false
		_has_rifle = true
		_rifle_ammo = _rifle_capacity()
		_rifle_reserve = 12
		_equip_rifle()
		return true
	if not _has_rifle:
		return false
	match item:
		"rifle_ammo":
			_rifle_reserve += 12
		"rifle_damage":
			if _rifle_damage_upgrade:
				return false
			_rifle_damage_upgrade = true
		"rifle_capacity":
			if _rifle_capacity_upgrade:
				return false
			_rifle_capacity_upgrade = true
		_:
			return false
	_refresh_weapon_hud()
	return true


func _equip_rifle() -> void:
	if _abduction_disarmed:
		return
	if not _has_rifle:
		_show_weapon_status("O rifle está à venda no posto de trocas.", 2.0)
		return
	_rifle_equipped = true
	_alien_weapon_active = false
	_machete_equipped = false
	_refresh_weapon_hud()
	_update_weapon_pose()


func _fire_rifle() -> void:
	if _rifle_shot_timer > 0.0 or _rifle_reload_timer > 0.0:
		return
	if _rifle_ammo == 0:
		_show_weapon_status("Rifle vazio. Pressione R para recarregar.", 2.0)
		return
	_rifle_ammo -= 1
	_rifle_shot_timer = 0.32
	_recoil_pitch = minf(_recoil_pitch + 0.105, 0.28)
	_shot_audio.pitch_scale = randf_range(0.76, 0.82)
	_shot_audio.play()
	_play_character_action("Pistol_Shoot")
	_fire_revolver_ray(32 if _rifle_damage_upgrade else 22)
	_refresh_weapon_hud()


func _reload_rifle() -> void:
	if _rifle_reload_timer > 0.0 or _rifle_ammo >= _rifle_capacity():
		return
	if _rifle_reserve <= 0:
		_show_weapon_status("Sem munição de rifle na reserva.", 2.0)
		return
	_rifle_reload_timer = 1.3
	_play_character_action("Pistol_Reload")
	_show_weapon_status("Recarregando rifle…", 1.3)


func _build_alien_weapon() -> void:
	_alien_weapon_model = Node3D.new()
	_alien_weapon_model.name = "PistolaDePlasmaAlienigena"
	_alien_weapon_model.visible = false
	_weapon_root.add_child(_alien_weapon_model)
	var alloy := _material(Color("25313a"), 0.3)
	var glow := _material(Color("4acbde"), 0.22, Color("40dff5"), 2.8)
	_add_box("NucleoDaArma", Vector3(0.17, 0.19, 0.48),
		Vector3(0.0, -0.01, 0.0), alloy, _alien_weapon_model)
	_add_box("EmpunhaduraAlienigena", Vector3(0.13, 0.22, 0.18),
		Vector3(0.0, -0.17, 0.12), alloy, _alien_weapon_model)
	_add_box("EmissorDePlasma", Vector3(0.11, 0.12, 0.2),
		Vector3(0.0, 0.015, 0.29), glow, _alien_weapon_model)
	_alien_muzzle_flash = MeshInstance3D.new()
	_alien_muzzle_flash.name = "FlashDePlasma"
	var flash_mesh := SphereMesh.new()
	flash_mesh.radius = 0.08
	flash_mesh.height = 0.16
	_alien_muzzle_flash.mesh = flash_mesh
	_alien_muzzle_flash.position = Vector3(0.0, 0.015, 0.4)
	_alien_muzzle_flash.material_override = glow
	_alien_muzzle_flash.visible = false
	_alien_weapon_model.add_child(_alien_muzzle_flash)
	_alien_weapon_light = OmniLight3D.new()
	_alien_weapon_light.name = "LuzDoDisparoPlasma"
	_alien_weapon_light.position = _alien_muzzle_flash.position
	_alien_weapon_light.light_color = Color("5ce4ff")
	_alien_weapon_light.light_energy = 2.0
	_alien_weapon_light.omni_range = 2.2
	_alien_weapon_light.visible = false
	_alien_weapon_model.add_child(_alien_weapon_light)

	var sample_rate := 22050
	var sample_count := int(sample_rate * 0.16)
	var bytes := PackedByteArray()
	bytes.resize(sample_count * 2)
	for index in sample_count:
		var time := float(index) / float(sample_rate)
		var frequency := 760.0 * exp(-time * 9.0)
		var envelope := exp(-time * 17.0)
		var sample := sin(TAU * frequency * time) * envelope
		bytes.encode_s16(index * 2, int(sample * 8200.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = bytes
	_alien_weapon_audio = AudioStreamPlayer.new()
	_alien_weapon_audio.name = "DisparoDaArmaAlienigena"
	_alien_weapon_audio.stream = stream
	_alien_weapon_audio.volume_db = -8.0
	add_child(_alien_weapon_audio)


func _align_revolver_to_pose() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_inside_tree() or not is_instance_valid(_revolver_model):
		return
	_alien_weapon_model.transform = _revolver_model.transform
	_revolver_rest_pose = _revolver_model.transform
	_pulse_rest_pose = _alien_weapon_model.transform
	_weapon_pose_aligned = true
	_machete_model.rotation = Vector3(-0.17, PI, -0.12)
	_muzzle_flash.position = (
		REVOLVER_MUZZLE_POSITION * REVOLVER_MODEL_SCALE / FIRST_PERSON_ARMS_SCALE
	)
	_muzzle_light.position = _muzzle_flash.position


func _add_character_corruption_overlay(character_model: Node3D) -> void:
	var overlay_shader := Shader.new()
	overlay_shader.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled;

uniform float corruption_strength : hint_range(0.0, 1.0) = 0.0;
varying vec2 character_uv;

float hash_uv(vec2 point) {
	return fract(sin(dot(point, vec2(127.1, 311.7))) * 43758.5453);
}

float noise_uv(vec2 point) {
	vec2 cell = floor(point);
	vec2 local_uv = fract(point);
	local_uv = local_uv * local_uv * (3.0 - 2.0 * local_uv);
	float lower = mix(hash_uv(cell), hash_uv(cell + vec2(1.0, 0.0)), local_uv.x);
	float upper = mix(
		hash_uv(cell + vec2(0.0, 1.0)),
		hash_uv(cell + vec2(1.0, 1.0)),
		local_uv.x
	);
	return mix(lower, upper, local_uv.y);
}

void vertex() {
	character_uv = UV;
}

void fragment() {
	float main_vein = abs(character_uv.x - (0.48 + 0.13 * sin(character_uv.y * 8.0)));
	float branch_left = abs(character_uv.x - (0.24 + 0.10 * sin(character_uv.y * 11.0 + 1.4)));
	float branch_right = abs(character_uv.x - (0.77 - 0.08 * sin(character_uv.y * 9.0 + 0.8)));
	float veins = max(
		1.0 - smoothstep(0.008, 0.027, main_vein),
		max(
			1.0 - smoothstep(0.006, 0.021, branch_left),
			1.0 - smoothstep(0.006, 0.021, branch_right)
		)
	);
	float blotches = smoothstep(
		0.72, 0.92, noise_uv(character_uv * vec2(9.0, 15.0))
	);
	float mark = max(veins * 0.46, blotches * 0.3);
	ALBEDO = vec3(0.24, 0.035, 0.025);
	ROUGHNESS = 0.9;
	ALPHA = mark * corruption_strength;
}
"""
	var overlay := ShaderMaterial.new()
	overlay.shader = overlay_shader
	for node in character_model.find_children("*", "MeshInstance3D", true, false):
		var character_mesh := node as MeshInstance3D
		if character_mesh.mesh == null:
			continue
		for surface_index in character_mesh.mesh.get_surface_count():
			var source_material := character_mesh.get_active_material(surface_index)
			if source_material == null:
				continue
			var character_material := source_material.duplicate() as Material
			character_material.next_pass = overlay
			character_mesh.set_surface_override_material(surface_index, character_material)
	_character_corruption_layers.append(overlay)


func set_hand_corruption(strength: float) -> void:
	var safe_strength := clampf(strength, 0.0, 1.0)
	for layer in _character_corruption_layers:
		layer.set_shader_parameter("corruption_strength", safe_strength)


func _build_footstep_audio() -> void:
	_footstep_audio = AudioStreamPlayer3D.new()
	_footstep_audio.name = "PassosDoJogador"
	_footstep_audio.volume_db = -7.0
	_footstep_audio.unit_size = 2.0
	_footstep_audio.max_distance = 22.0
	_footstep_audio.position.y = 0.08
	add_child(_footstep_audio)


func _update_character_animation() -> void:
	var moving := Vector2(velocity.x, velocity.z).length() > 0.35
	var arms_animation := "FALSE_Run" if _is_sprinting and moving else "FALSE_Idle"
	if (_first_person_arms_animation != null
			and _first_person_arms_animation.has_animation(arms_animation)
			and _first_person_arms_animation.current_animation != arms_animation):
		_first_person_arms_animation.play(arms_animation, 0.2)
	if _character_animation == null or not _character_action_animation.is_empty():
		return
	var animation_name := "Pistol_Idle" if not moving else "Walk"
	if _is_sprinting:
		animation_name = "Sprint"
	elif moving and Vector2(velocity.x, velocity.z).length() > 2.5:
		animation_name = "Jog_Fwd"
	elif _machete_equipped and not moving:
		animation_name = "Sword_Idle"
	_set_character_animation(animation_name)


func _set_character_animation(animation_name: String) -> void:
	if _character_animation == null or _character_current_animation == animation_name:
		return
	if not _character_animation.has_animation(animation_name):
		push_error("A animação %s não está na biblioteca do protagonista." % animation_name)
		return
	_character_animation.play(animation_name, 0.2)
	_character_current_animation = animation_name


func _play_character_action(animation_name: String) -> void:
	if _character_animation == null or not _character_animation.has_animation(animation_name):
		push_error("A ação %s não está na biblioteca do protagonista." % animation_name)
		return
	_character_action_animation = animation_name
	_character_current_animation = animation_name
	_character_animation.play(animation_name, 0.08)


func _on_character_animation_finished(animation_name: StringName) -> void:
	if String(animation_name) != _character_action_animation:
		return
	_character_action_animation = ""
	_character_current_animation = ""
	_update_character_animation()


func _update_footsteps(delta: float) -> void:
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	if not is_on_floor() or horizontal_speed < 0.35:
		_footstep_timer = 0.12
		return
	_footstep_timer -= delta
	if _footstep_timer > 0.0:
		return
	_footstep_audio.stream = FOOTSTEP_DIRT if absf(global_position.x) < 5.2 else FOOTSTEP_GRASS
	_footstep_audio.pitch_scale = randf_range(0.94, 1.06)
	_footstep_audio.volume_db = -13.0 if _is_crouching else -7.0
	_footstep_audio.max_distance = (
		7.0 if _is_crouching else (28.0 if _is_sprinting else 22.0)
	)
	var game_root := get_parent()
	if game_root.has_method("get_footstep_bus_for_position"):
		_footstep_audio.bus = game_root.call(
			"get_footstep_bus_for_position", global_position
		)
	_footstep_audio.play()
	if game_root.has_method("report_player_noise"):
		var noise_radius := (
			4.0 if _is_crouching else (21.0 if _is_sprinting else 10.0)
		)
		game_root.call("report_player_noise", global_position, noise_radius)
	_footstep_timer = (
		0.82 if _is_crouching else (0.32 if _is_sprinting else 0.54)
	)


func _build_weapon_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "WeaponHUD"
	add_child(layer)
	var reticle := Label.new()
	reticle.text = "+"
	reticle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reticle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	reticle.anchor_left = 0.48
	reticle.anchor_right = 0.52
	reticle.anchor_top = 0.47
	reticle.anchor_bottom = 0.53
	reticle.add_theme_font_size_override("font_size", 18)
	reticle.add_theme_color_override("font_color", Color(0.89, 0.91, 0.89, 0.72))
	layer.add_child(reticle)
	_hit_marker = Label.new()
	_hit_marker.name = "MarcadorDeAcerto"
	_hit_marker.text = "×"
	_hit_marker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hit_marker.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hit_marker.anchor_left = 0.48
	_hit_marker.anchor_right = 0.52
	_hit_marker.anchor_top = 0.46
	_hit_marker.anchor_bottom = 0.54
	_hit_marker.add_theme_font_size_override("font_size", 30)
	_hit_marker.add_theme_color_override("font_color", Color("f5e6ce"))
	_hit_marker.add_theme_color_override("font_shadow_color", Color(0.08, 0.02, 0.015, 0.9))
	_hit_marker.add_theme_constant_override("shadow_offset_x", 1)
	_hit_marker.add_theme_constant_override("shadow_offset_y", 1)
	_hit_marker.visible = false
	layer.add_child(_hit_marker)
	_weapon_hud = Label.new()
	_weapon_hud.anchor_left = 0.72
	_weapon_hud.anchor_right = 0.98
	_weapon_hud.anchor_top = 0.9
	_weapon_hud.anchor_bottom = 0.99
	_weapon_hud.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_weapon_hud.add_theme_font_size_override("font_size", 17)
	_weapon_hud.add_theme_color_override("font_color", Color("e4ded2"))
	_weapon_hud.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	_weapon_hud.add_theme_constant_override("shadow_offset_x", 1)
	_weapon_hud.add_theme_constant_override("shadow_offset_y", 1)
	_weapon_hud.visible = false
	layer.add_child(_weapon_hud)
	_survival_hud = Label.new()
	_survival_hud.anchor_left = 0.025
	_survival_hud.anchor_right = 0.46
	_survival_hud.anchor_top = 0.84
	_survival_hud.anchor_bottom = 0.88
	_survival_hud.add_theme_font_size_override("font_size", 14)
	_survival_hud.add_theme_color_override("font_color", Color("d7d1c5"))
	_survival_hud.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.9))
	_survival_hud.add_theme_constant_override("shadow_offset_x", 1)
	_survival_hud.add_theme_constant_override("shadow_offset_y", 1)
	_survival_hud.visible = false
	layer.add_child(_survival_hud)

	var bar_background := StyleBoxFlat.new()
	bar_background.bg_color = Color(0.02, 0.025, 0.025, 0.82)
	bar_background.corner_radius_top_left = 2
	bar_background.corner_radius_top_right = 2
	bar_background.corner_radius_bottom_left = 2
	bar_background.corner_radius_bottom_right = 2
	_battery_fill = StyleBoxFlat.new()
	_battery_fill.bg_color = Color("d8c99a")
	_stamina_fill = StyleBoxFlat.new()
	_stamina_fill.bg_color = Color("aab98a")
	_battery_bar = ProgressBar.new()
	_battery_bar.name = "BateriaDaLanterna"
	_battery_bar.min_value = 0.0
	_battery_bar.max_value = 100.0
	_battery_bar.show_percentage = false
	_battery_bar.anchor_left = 0.025
	_battery_bar.anchor_right = 0.22
	_battery_bar.anchor_top = 0.885
	_battery_bar.anchor_bottom = 0.905
	_battery_bar.add_theme_stylebox_override("background", bar_background)
	_battery_bar.add_theme_stylebox_override("fill", _battery_fill)
	_battery_bar.visible = false
	layer.add_child(_battery_bar)
	_stamina_bar = ProgressBar.new()
	_stamina_bar.name = "FolegoDoJogador"
	_stamina_bar.min_value = 0.0
	_stamina_bar.max_value = 100.0
	_stamina_bar.show_percentage = false
	_stamina_bar.anchor_left = 0.025
	_stamina_bar.anchor_right = 0.22
	_stamina_bar.anchor_top = 0.915
	_stamina_bar.anchor_bottom = 0.935
	_stamina_bar.add_theme_stylebox_override("background", bar_background)
	_stamina_bar.add_theme_stylebox_override("fill", _stamina_fill)
	_stamina_bar.visible = false
	layer.add_child(_stamina_bar)
	_refresh_weapon_hud()


func _build_shot_audio() -> void:
	_shot_audio = AudioStreamPlayer.new()
	_shot_audio.stream = REVOLVER_SHOT_AUDIO
	_shot_audio.volume_db = -10.0
	add_child(_shot_audio)
	_melee_hit_audio = AudioStreamPlayer3D.new()
	_melee_hit_audio.name = "ImpactoDoMelee"
	_melee_hit_audio.stream = MELEE_HIT_AUDIO
	_melee_hit_audio.volume_db = -8.0
	_melee_hit_audio.unit_size = 2.0
	_melee_hit_audio.max_distance = 18.0
	_melee_hit_audio.position.y = 0.9
	add_child(_melee_hit_audio)


func _build_hit_confirmation() -> void:
	_hit_confirmation_audio = AudioStreamPlayer.new()
	_hit_confirmation_audio.name = "ConfirmaçãoDeAcerto"
	_hit_confirmation_audio.stream = MELEE_HIT_AUDIO
	_hit_confirmation_audio.volume_db = -20.0
	add_child(_hit_confirmation_audio)


func _build_heartbeat_audio() -> void:
	var sample_rate := 22050
	var sample_count := int(sample_rate * 1.2)
	var bytes := PackedByteArray()
	bytes.resize(sample_count * 2)
	for index in sample_count:
		var time := float(index) / float(sample_rate)
		var phase := fmod(time, 1.2)
		var first := exp(-phase * 28.0)
		var second := exp(-maxf(phase - 0.19, 0.0) * 32.0) if phase >= 0.19 else 0.0
		var envelope := first + second * 0.72
		var sample := sin(TAU * 54.0 * time) * envelope
		bytes.encode_s16(index * 2, int(sample * 7000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = bytes
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = sample_count
	_heartbeat_audio = AudioStreamPlayer.new()
	_heartbeat_audio.name = "BatimentoCardiaco"
	_heartbeat_audio.stream = stream
	_heartbeat_audio.volume_db = -38.0
	add_child(_heartbeat_audio)
	_heartbeat_audio.play()


func _update_weapon_pose() -> void:
	if _weapon_root == null:
		return
	_rifle_model.visible = _rifle_equipped and not _abduction_disarmed and not is_using_healing_spray()
	var rifle_kick := _shot_pose_weight(0.32 - _rifle_shot_timer, 0.23)
	var reload_dip := sin(PI * _rifle_reload_timer / 1.3)
	_rifle_model.position = RIFLE_HOME + Vector3(0.0, -reload_dip * 0.22, rifle_kick * 0.07)
	_rifle_model.rotation = Vector3(rifle_kick * 0.21 - reload_dip * 0.25, PI, reload_dip * 0.23)
	_rifle_flash.visible = _rifle_shot_timer > 0.265
	if _weapon_pose_aligned:
		var revolver_kick := _shot_pose_weight(_revolver_recoil_time, 0.24)
		var pulse_kick := _shot_pose_weight(_pulse_recoil_time, 0.19)
		_revolver_model.transform = _revolver_rest_pose * Transform3D(
			Basis.from_euler(Vector3(-0.19, 0.0, 0.045) * revolver_kick),
			Vector3(0.0, 0.0, -0.095 * revolver_kick)
		)
		_alien_weapon_model.transform = _pulse_rest_pose * Transform3D(
			Basis(Vector3.RIGHT, -0.09 * pulse_kick), Vector3(0.0, 0.0, -0.06 * pulse_kick)
		)
	if _abduction_disarmed and not _alien_weapon_active:
		_revolver_model.visible = false
		_machete_model.visible = false
		_alien_weapon_model.visible = false
	elif _rifle_equipped:
		_revolver_model.visible = false
		_machete_model.visible = false
		_alien_weapon_model.visible = false
	elif _alien_weapon_active:
		_revolver_model.visible = false
		_machete_model.visible = false
		_alien_weapon_model.visible = true
	elif _machete_equipped:
		_revolver_model.visible = false
		_machete_model.visible = true
		_alien_weapon_model.visible = false
	else:
		_revolver_model.visible = true
		_machete_model.visible = false
		_alien_weapon_model.visible = false
	_update_weapon_hands()


func _shot_pose_weight(elapsed: float, recovery: float) -> float:
	if elapsed < 0.033:
		return smoothstep(0.0, 0.033, elapsed)
	return 1.0 - smoothstep(0.033, recovery, elapsed)


func _use_weapon() -> void:
	if _abduction_disarmed and not _alien_weapon_active:
		_show_weapon_status("Você está desarmado. Procure algo que possa usar.", 2.0)
	elif _rifle_equipped and not _abduction_disarmed:
		_fire_rifle()
	elif _alien_weapon_active:
		_fire_alien_weapon()
	elif _machete_equipped:
		_swing_machete()
	else:
		_fire_revolver()


func _fire_revolver() -> void:
	if _shot_cooldown > 0.0 or _reload_time > 0.0:
		return
	if _revolver_ammo <= 0:
		_show_weapon_status("Revólver vazio — pressione R para recarregar.", 2.0)
		return
	_revolver_ammo -= 1
	_shot_cooldown = REVOLVER_COOLDOWN
	_recoil_pitch = minf(_recoil_pitch + REVOLVER_RECOIL, 0.28)
	_view_kick = 0.18
	_revolver_recoil_time = 0.0
	_muzzle_flash_time = 0.065
	_play_character_action("Pistol_Shoot")
	_shot_audio.pitch_scale = randf_range(0.97, 1.03)
	_shot_audio.play()
	_fire_revolver_ray()
	_refresh_weapon_hud()


func _fire_revolver_ray(damage: int = 8) -> void:
	var space := get_world_3d().direct_space_state
	var random := RandomNumberGenerator.new()
	random.randomize()
	var spread := Vector2(random.randf_range(-0.006, 0.006), random.randf_range(-0.006, 0.006))
	var direction := (-camera.global_basis.z + camera.global_basis.x * spread.x
		+ camera.global_basis.y * spread.y).normalized()
	var query := PhysicsRayQueryParameters3D.create(camera.global_position,
		camera.global_position + direction * 45.0)
	query.exclude = [get_rid()]
	query.collide_with_areas = true
	var hit := space.intersect_ray(query)
	if not hit.is_empty():
		_apply_weapon_hit(hit.get("collider"), damage)


func _fire_alien_weapon() -> void:
	if _alien_weapon_cooldown > 0.0:
		return
	_alien_weapon_cooldown = 0.42
	_alien_weapon_flash_time = 0.09
	_alien_weapon_audio.pitch_scale = randf_range(0.94, 1.06)
	_alien_weapon_audio.play()
	_view_kick = 0.1
	_pulse_recoil_time = 0.0
	_fire_revolver_ray(28)


func _swing_machete() -> void:
	if _machete_cooldown > 0.0:
		return
	_machete_cooldown = 0.72
	_play_character_action("Sword_Attack")
	var query := PhysicsRayQueryParameters3D.create(camera.global_position,
		camera.global_position - camera.global_basis.z * 1.9)
	query.exclude = [get_rid()]
	query.collide_with_areas = true
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		_apply_weapon_hit(hit.get("collider"), 2)
	_show_weapon_status("O facão corta o silêncio da noite.", 1.4)


func _apply_weapon_hit(collider: Object, damage: int) -> void:
	if not collider is Node:
		return
	var target := collider as Node
	var hit_zone := String(target.get_meta("hit_zone", "body"))
	if target.has_meta("damage_target"):
		target = target.get_meta("damage_target") as Node
	if is_instance_valid(target) and target.has_method("receive_shot"):
		var applied_damage := damage
		if target.has_meta("hostile_npc"):
			applied_damage = 12 if _machete_equipped else (damage if _rifle_equipped else (28 if _alien_weapon_active else 16))
			if hit_zone == "head":
				applied_damage = int(round(float(applied_damage) * 1.6))
			elif hit_zone == "arm" or hit_zone == "leg":
				applied_damage = int(round(float(applied_damage) * 0.65))
		var defeated: bool = target.call("receive_shot", applied_damage) == true
		if target.has_meta("hostile_npc"):
			_show_hit_confirmation(defeated)
		if _machete_equipped:
			_melee_hit_audio.pitch_scale = randf_range(0.96, 1.04)
			_melee_hit_audio.play()


func _show_hit_confirmation(defeated: bool) -> void:
	_hit_marker_timer = 0.24 if not defeated else 0.48
	if _hit_marker != null:
		_hit_marker.text = "×" if not defeated else "✕"
		_hit_marker.add_theme_color_override(
			"font_color", Color("f5e6ce") if not defeated else Color("e87458")
		)
		_hit_marker.visible = true
	if _hit_confirmation_audio != null and not _machete_equipped:
		_hit_confirmation_audio.pitch_scale = randf_range(0.94, 1.06)
		_hit_confirmation_audio.play()


func _reload_revolver() -> void:
	if _machete_equipped or _reload_time > 0.0 or _revolver_ammo >= REVOLVER_CYLINDER_SIZE:
		return
	if _revolver_reserve <= 0:
		_show_weapon_status("Sem munição reserva.", 1.8)
		return
	_reload_time = 1.45
	_play_character_action("Pistol_Reload")
	var loaded := mini(REVOLVER_CYLINDER_SIZE - _revolver_ammo, _revolver_reserve)
	_revolver_ammo += loaded
	_revolver_reserve -= loaded
	_refresh_weapon_hud()


func get_equipped_weapon_label() -> String:
	if _alien_weapon_active:
		return "ARMA DE PULSO"
	if _abduction_disarmed:
		return "DESARMADO"
	if _rifle_equipped:
		return "RIFLE"
	return "FACÃO" if _machete_equipped else "REVÓLVER"


func equip_from_weapon_case(slot: int) -> bool:
	match slot:
		0:
			_equip_revolver()
			return get_equipped_weapon_label() == "REVÓLVER"
		1:
			_equip_machete()
			return get_equipped_weapon_label() == "FACÃO"
		2:
			_equip_alien_weapon()
			return get_equipped_weapon_label() == "ARMA DE PULSO"
		3:
			_equip_rifle()
			return get_equipped_weapon_label() == "RIFLE"
	return false


func _equip_revolver() -> void:
	if _abduction_disarmed:
		return
	_alien_weapon_active = false
	_machete_equipped = false
	_rifle_equipped = false
	_rifle_reload_timer = 0.0
	_refresh_weapon_hud()
	_update_weapon_pose()
	_update_character_animation()


func _equip_machete() -> void:
	if _abduction_disarmed:
		return
	if not _has_machete:
		_show_weapon_status("O facão está guardado junto ao silo.", 2.0)
		return
	_machete_equipped = true
	_alien_weapon_active = false
	_rifle_equipped = false
	_rifle_reload_timer = 0.0
	_refresh_weapon_hud()
	_update_weapon_pose()
	_update_character_animation()


func collect_machete() -> void:
	_has_machete = true
	_machete_equipped = true
	_rifle_equipped = false
	_rifle_reload_timer = 0.0
	_refresh_weapon_hud()
	_update_weapon_pose()
	_update_character_animation()


func begin_abduction() -> void:
	_rifle_before_abduction = _rifle_equipped
	_rifle_equipped = false
	_abduction_disarmed = true
	_rifle_reload_timer = 0.0
	_alien_weapon_active = false
	_update_weapon_pose()
	_refresh_weapon_hud()


func acquire_alien_weapon() -> void:
	_has_alien_weapon = true
	_alien_weapon_active = true
	_update_weapon_pose()
	_rifle_equipped = false
	_rifle_reload_timer = 0.0
	_refresh_weapon_hud()


func end_abduction() -> void:
	_abduction_disarmed = false
	_rifle_equipped = _rifle_before_abduction and _has_rifle
	_alien_weapon_active = _has_alien_weapon and not _rifle_equipped
	_update_weapon_pose()
	_refresh_weapon_hud()


func _equip_alien_weapon() -> void:
	if _abduction_disarmed:
		return
	if not _has_alien_weapon:
		_show_weapon_status("A arma de pulso ainda não foi adquirida.", 2.0)
		return
	_alien_weapon_active = true
	_machete_equipped = false
	_rifle_equipped = false
	_rifle_reload_timer = 0.0
	_refresh_weapon_hud()
	_update_weapon_pose()
	_update_character_animation()


func set_ship_blackout(enabled: bool) -> void:
	if enabled:
		if not _ship_blackout and flashlight != null:
			_ship_flashlight_was_visible = flashlight.visible
		_ship_blackout = true
		if flashlight != null:
			flashlight.visible = false
		return
	if _ship_blackout and _ship_flashlight_was_visible and flashlight != null:
		flashlight.visible = _flashlight_battery > 0.0
	_ship_flashlight_was_visible = false
	_ship_blackout = false


func reset_view() -> void:
	_pitch = 0.0
	_recoil_pitch = 0.0
	if camera != null:
		camera.rotation.x = CAMERA_BASE_PITCH


func begin_free_fall() -> void:
	_falling = false
	_fall_blend = 0.0
	camera.rotation.z = 0.0


func set_free_fall_view(progress: float) -> void:
	camera.rotation.x = -0.30 * smoothstep(0.0, 1.0, progress)


func land_free_fall() -> void:
	_falling = false
	_fall_blend = 0.48
	_dizzy_time = 1.0
	_apply_fall_camera()


func _refresh_weapon_hud() -> void:
	if _weapon_hud == null:
		return
	if _abduction_disarmed and _alien_weapon_active:
		_weapon_hud.text = "PISTOLA ALIENÍGENA  ·  CLIQUE PARA ATIRAR"
	elif _abduction_disarmed:
		_weapon_hud.text = "DESARMADO  ·  Encontre uma arma"
	elif _rifle_equipped:
		_weapon_hud.text = "RIFLE  %d/%d  ·  R recarregar" % [_rifle_ammo, _rifle_reserve]
	elif _machete_equipped:
		_weapon_hud.text = "FACÃO  ·  PEDRAS %d  ·  G distrair" % _distraction_stones
	elif _has_machete:
		_weapon_hud.text = "REVÓLVER  %d/%d  ·  PEDRAS %d  ·  G  ·  2 facão" % [
			_revolver_ammo, _revolver_reserve, _distraction_stones
		]
	else:
		_weapon_hud.text = "REVÓLVER  %d/%d  ·  PEDRAS %d  ·  G" % [
			_revolver_ammo, _revolver_reserve, _distraction_stones
		]


func _throw_distraction() -> void:
	if _abduction_disarmed:
		return
	if _distraction_stones <= 0:
		_show_weapon_status("Você não tem mais pedras para distrair os homens.", 2.4)
		return
	var game_root := get_parent()
	if not game_root.has_method("spawn_distraction_stone"):
		push_error("A cena principal não disponibiliza o lançamento de distrações.")
		return
	var direction := (-camera.global_basis.z + camera.global_basis.y * 0.14).normalized()
	var origin := camera.global_position + direction * 0.42
	var launched: bool = game_root.call(
		"spawn_distraction_stone", origin, direction, self
	)
	if not launched:
		return
	_distraction_stones -= 1
	_refresh_weapon_hud()
	_show_weapon_status("Pedra lançada. Os homens vão investigar o impacto.", 1.8)


func _show_weapon_status(message: String, duration: float) -> void:
	var game_root := get_parent()
	if game_root.has_method("_show_status"):
		game_root.call("_show_status", message, duration)


func _add_box(
	node_name: String, size: Vector3, local_position: Vector3,
	material: Material, parent: Node3D
) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.position = local_position
	instance.material_override = material
	parent.add_child(instance)
	return instance


func _add_cylinder(
	node_name: String, radius: float, length: float, local_position: Vector3,
	material: Material, parent: Node3D
) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = length
	mesh.radial_segments = 12
	instance.mesh = mesh
	instance.position = local_position
	instance.rotation.x = PI * 0.5
	instance.material_override = material
	parent.add_child(instance)
	return instance


func _material(
	color: Color, roughness := 0.8, emission := Color.BLACK, emission_energy := 0.0
) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	if emission_energy > 0.0:
		material.emission_enabled = true
		material.emission = emission
		material.emission_energy_multiplier = emission_energy
	return material
