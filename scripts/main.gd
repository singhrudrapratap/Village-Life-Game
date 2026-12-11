extends Node3D
class_name MainGame
## Coordinates world scene loading, player spawning, camera binding, and pause reset.

@export var initial_world_scene: PackedScene = preload("res://scenes/world/village.tscn")

@onready var _world_container: Node3D = $WorldContainer
@onready var _player: PlayerController = $Player
@onready var _camera_rig: TopDownCamera = $TopDownCameraRig
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _transition_overlay: TransitionOverlay = $TransitionOverlay

var _current_world: Node3D = null


func _ready() -> void:
	TeleportManager.register_main_game(self, _transition_overlay)
	if _pause_menu != null:
		_pause_menu.reset_player_requested.connect(_place_player_at_spawn)

	if initial_world_scene != null:
		load_world(initial_world_scene, "village", "Oakwood Village")
	if _camera_rig != null and _player != null:
		_camera_rig.set_target(_player)


func load_world(
	world_scene: PackedScene,
	location_id: String,
	location_name: String,
	custom_spawn: Variant = null,
	custom_rot_y: Variant = null
) -> void:
	if _current_world != null and is_instance_valid(_current_world):
		_world_container.remove_child(_current_world)
		_current_world.queue_free()
		_current_world = null

	if _player != null:
		_player.clear_nearby_interactables()

	var instance := world_scene.instantiate()
	if instance is Node3D:
		_current_world = instance as Node3D
		_world_container.add_child(_current_world)
		GameState.set_location(location_id, location_name)
		if _camera_rig != null:
			if _current_world.has_meta("bounds"):
				var bounds_val: Variant = _current_world.get_meta("bounds")
				if bounds_val is AABB:
					_camera_rig.set_bounds(bounds_val as AABB, true)
			else:
				_camera_rig.use_bounds = false

		if custom_spawn is Vector3:
			_place_player_at_position(custom_spawn as Vector3, float(custom_rot_y) if custom_rot_y != null else 0.0)
		else:
			_place_player_at_spawn()


func _place_player_at_spawn() -> void:
	if _player == null or _current_world == null:
		return
	var spawn := _current_world.get_node_or_null("PlayerSpawn") as Node3D
	if spawn != null:
		_place_player_at_position(spawn.global_position, spawn.rotation.y)
	else:
		_place_player_at_position(Vector3(0.0, 0.1, 8.5), 0.0)


func _place_player_at_position(pos: Vector3, rot_y: float) -> void:
	if _player == null:
		return
	_player.global_position = pos
	_player.rotation.y = rot_y
	_player.velocity = Vector3.ZERO
	if _camera_rig != null:
		_camera_rig.set_target(_player)
