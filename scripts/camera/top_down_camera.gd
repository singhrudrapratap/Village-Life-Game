extends Node3D
class_name TopDownCamera
## Smooth angled 3D top-down camera that keeps the player visible and centered.

@export var target_path: NodePath
@export var base_offset: Vector3 = Vector3(2.4, 12.2, 10.6)
@export var target_height_offset: float = 1.0
@export var follow_smoothing: float = 7.5
@export var look_ahead_distance: float = 1.0
@export var zoom_step: float = 0.08
@export var min_zoom: float = 0.75
@export var max_zoom: float = 1.35

@onready var _camera: Camera3D = $Camera3D

var _target: Node3D = null
var _zoom_factor: float = 1.0
var _smoothed_focus: Vector3 = Vector3.ZERO
var _initialized: bool = false


func _ready() -> void:
	_resolve_target()
	if _camera != null:
		_camera.make_current()
	if _target != null:
		_snap_to_target()


func _process(delta: float) -> void:
	if _target == null or not is_instance_valid(_target):
		_resolve_target()
		if _target == null:
			return

	var focus_target := _target.global_position + Vector3(0.0, target_height_offset, 0.0)
	if _target is CharacterBody3D:
		var vel := (_target as CharacterBody3D).velocity
		var flat_vel := Vector3(vel.x, 0.0, vel.z)
		if flat_vel.length() > 0.35:
			focus_target += flat_vel.normalized() * minf(flat_vel.length() / 7.4, 1.0) * look_ahead_distance

	if not _initialized:
		_smoothed_focus = focus_target
		_initialized = true
	else:
		var blend := 1.0 - exp(-follow_smoothing * delta)
		_smoothed_focus = _smoothed_focus.lerp(focus_target, blend)

	global_position = _smoothed_focus
	if _camera != null:
		_camera.position = base_offset * _zoom_factor
		_camera.look_at(_smoothed_focus, Vector3.UP)


func _unhandled_input(event: InputEvent) -> void:
	if GameState.is_paused:
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom_factor = clampf(_zoom_factor - zoom_step, min_zoom, max_zoom)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom_factor = clampf(_zoom_factor + zoom_step, min_zoom, max_zoom)


func set_target(node: Node3D) -> void:
	_target = node
	if _target != null:
		_snap_to_target()


func _resolve_target() -> void:
	if not target_path.is_empty():
		_target = get_node_or_null(target_path) as Node3D
	if _target == null:
		var players := get_tree().get_nodes_in_group("player")
		if players.size() > 0 and players[0] is Node3D:
			_target = players[0] as Node3D


func _snap_to_target() -> void:
	if _target == null:
		return
	_smoothed_focus = _target.global_position + Vector3(0.0, target_height_offset, 0.0)
	_initialized = true
	global_position = _smoothed_focus
	if _camera != null:
		_camera.position = base_offset * _zoom_factor
		_camera.look_at(_smoothed_focus, Vector3.UP)
