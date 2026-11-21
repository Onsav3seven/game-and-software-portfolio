extends Node3D

var world: Node3D
var house: Node3D
var door: MeshInstance3D
var animation_player: AnimationPlayer
var animation_name: StringName
var prompt: Label3D
var door_open := false

func setup(world_node: Node3D, house_node: Node3D, prefix: String) -> bool:
	world = world_node
	house = house_node
	door = house.find_child(prefix + "_house_door_leaf", true, false) as MeshInstance3D
	animation_player = house.find_child("AnimationPlayer", true, false) as AnimationPlayer
	animation_name = StringName(prefix + "_house_door_leafAction")
	if door == null:
		push_error("House is missing its animated door: " + prefix)
		return false
	if animation_player == null or not animation_player.has_animation(animation_name):
		push_error("House is missing its door animation: " + String(animation_name))
		return false
	var area := Area3D.new()
	area.name = "HouseDoorInteraction"
	area.collision_layer = 1
	area.collision_mask = 0
	area.input_ray_pickable = true
	area.add_to_group("house_door_interaction")
	door.add_child(area)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = door.get_aabb().size + Vector3(0.35, 0.3, 0.55)
	shape.shape = box
	shape.position = door.get_aabb().get_center()
	area.add_child(shape)
	prompt = Label3D.new()
	prompt.name = "InteracaoPorta"
	prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	prompt.font_size = 26
	prompt.outline_size = 6
	prompt.modulate = Color("f5e5bd")
	prompt.hide()
	add_child(prompt)
	set_process(true)
	return true

func _process(_delta: float) -> void:
	var player := world.get("player") as Node3D
	if player == null or not bool(world.get("playing")):
		prompt.hide()
		return
	var nearby := flat_distance(player.global_position, door.global_position) < 3.8
	prompt.visible = nearby
	if nearby:
		prompt.text = "Porta da casa · E ou clique para " + ("fechar" if door_open else "abrir")
		prompt.global_position = door.global_position + Vector3.UP * 1.75

func interact_nearby() -> bool:
	var player := world.get("player") as Node3D
	if player == null or flat_distance(player.global_position, door.global_position) >= 2.8:
		return false
	toggle_door()
	return true

func interact_with_click(screen_position: Vector2) -> bool:
	var player := world.get("player") as Node3D
	var camera := world.get("camera") as Camera3D
	if player == null or camera == null:
		return false
	var origin := camera.project_ray_origin(screen_position)
	var end := origin + camera.project_ray_normal(screen_position) * 10.0
	var query := PhysicsRayQueryParameters3D.create(origin, end, 1, [player.get_rid()])
	query.collide_with_areas = true
	var hit := world.get_world_3d().direct_space_state.intersect_ray(query)
	var collider := hit.get("collider") as Node if not hit.is_empty() else null
	if collider == null or not collider.is_in_group("house_door_interaction"):
		return false
	toggle_door()
	return true

func toggle_door() -> void:
	if animation_player.is_playing():
		return
	door_open = not door_open
	if door_open:
		animation_player.play(animation_name, 0.12)
	else:
		animation_player.play_backwards(animation_name, 0.12)

func flat_distance(first: Vector3, second: Vector3) -> float:
	return Vector2(first.x - second.x, first.z - second.z).length()
