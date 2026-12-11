extends CharacterBody3D
class_name PlayerController
## Smooth 3D top-down player movement, stamina management, directional rotation,
## collision detection, surface detection, animation switching, and interaction.

@export_group("Movement")
@export var walk_speed: float = 4.0
@export var run_speed: float = 7.2
@export var acceleration: float = 16.0
@export var deceleration: float = 18.0
@export var rotation_speed: float = 12.0
@export var gravity_scale: float = 1.0

@export_group("Stamina")
@export var max_stamina: float = 100.0
@export var stamina_drain_per_sec: float = 22.0
@export var stamina_regen_idle: float = 24.0
@export var stamina_regen_walk: float = 12.0
@export var stamina_regen_delay: float = 0.65
@export var exhausted_recovery_threshold: float = 20.0

@onready var _animator: PlayerAnimator = $PlayerAnimator
@onready var _interaction_area: Area3D = $InteractionArea
@onready var _surface_ray: RayCast3D = $SurfaceRayCast

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 24.0)
var _nearby_interactables: Array[Node] = []
var _active_interactable: Node = null

var current_stamina: float = 100.0
var is_exhausted: bool = false
var _regen_cooldown: float = 0.0
var _current_surface: String = "grass"


func _ready() -> void:
	add_to_group("player")
	GameState.register_player(self)
	floor_max_angle = deg_to_rad(46.0)
	floor_snap_length = 0.25

	current_stamina = max_stamina
	GameState.update_stamina(current_stamina, max_stamina, is_exhausted)

	if _interaction_area != null:
		_interaction_area.area_entered.connect(_on_interaction_area_entered)
		_interaction_area.area_exited.connect(_on_interaction_area_exited)


func _physics_process(delta: float) -> void:
	if GameState.is_movement_blocked():
		if not GameState.is_paused:
			velocity.x = 0.0
			velocity.z = 0.0
			_update_animation(0.0, false)
		return

	_apply_gravity(delta)
	var move_input := _get_move_input()
	var move_dir := _camera_relative_direction(move_input)
	var wants_run := _wants_to_run(move_input)
	var is_running := _update_stamina(delta, wants_run, move_dir.length_squared() > 0.001)
	var target_speed := run_speed if is_running else walk_speed

	var horiz_vel := Vector3(velocity.x, 0.0, velocity.z)
	if move_dir.length_squared() > 0.001:
		var target_vel := move_dir * target_speed
		var blend := 1.0 - exp(-acceleration * delta)
		horiz_vel = horiz_vel.lerp(target_vel, blend)

		# Rotate character so -Z faces movement direction smoothly.
		var target_yaw := atan2(-move_dir.x, -move_dir.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, 1.0 - exp(-rotation_speed * delta))
	else:
		var stop_blend := 1.0 - exp(-deceleration * delta)
		horiz_vel = horiz_vel.lerp(Vector3.ZERO, stop_blend)
		if horiz_vel.length() < 0.04:
			horiz_vel = Vector3.ZERO

	velocity.x = horiz_vel.x
	velocity.z = horiz_vel.z
	move_and_slide()

	_update_surface()
	_update_animation(horiz_vel.length(), is_running)
	_refresh_active_interactable()


func _unhandled_input(event: InputEvent) -> void:
	if GameState.is_movement_blocked():
		return
	if event.is_action_pressed("interact"):
		trigger_interact()


func clear_nearby_interactables() -> void:
	_nearby_interactables.clear()
	_active_interactable = null
	GameState.set_interaction_prompt("")


func trigger_interact() -> void:
	_refresh_active_interactable()
	if _active_interactable != null and _active_interactable.has_method("interact"):
		_active_interactable.interact(self)


func get_active_interactable() -> Node:
	return _active_interactable


func get_current_surface() -> String:
	return _current_surface


func set_stamina(value: float) -> void:
	current_stamina = clampf(value, 0.0, max_stamina)
	is_exhausted = current_stamina <= 0.0
	GameState.update_stamina(current_stamina, max_stamina, is_exhausted)


func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * gravity_scale * delta
	elif velocity.y < 0.0:
		velocity.y = -0.1


func _get_move_input() -> Vector2:
	var keyboard_input := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	if keyboard_input.length_squared() > 0.01:
		return keyboard_input.limit_length(1.0)
	if GameState.virtual_move_vector.length_squared() > 0.01:
		return GameState.virtual_move_vector.limit_length(1.0)
	return Vector2.ZERO


func _wants_to_run(move_input: Vector2) -> bool:
	if move_input.length_squared() < 0.01:
		return false
	return Input.is_action_pressed("run") or GameState.virtual_run_held


func _update_stamina(delta: float, wants_run: bool, is_moving: bool) -> bool:
	var prev_stamina := current_stamina
	var prev_exhausted := is_exhausted
	var actually_running := wants_run and is_moving and (not is_exhausted) and current_stamina > 0.0

	if actually_running:
		current_stamina = maxf(0.0, current_stamina - stamina_drain_per_sec * delta)
		_regen_cooldown = stamina_regen_delay
		if current_stamina <= 0.0:
			is_exhausted = true
			actually_running = false
	else:
		if _regen_cooldown > 0.0:
			_regen_cooldown = maxf(0.0, _regen_cooldown - delta)
		elif current_stamina < max_stamina:
			var regen_rate := stamina_regen_walk if is_moving else stamina_regen_idle
			current_stamina = minf(max_stamina, current_stamina + regen_rate * delta)
			if is_exhausted and current_stamina >= exhausted_recovery_threshold:
				is_exhausted = false

	if not is_equal_approx(prev_stamina, current_stamina) or prev_exhausted != is_exhausted:
		GameState.update_stamina(current_stamina, max_stamina, is_exhausted)

	return actually_running


func _camera_relative_direction(input_vec: Vector2) -> Vector3:
	if input_vec.length_squared() < 0.001:
		return Vector3.ZERO

	var cam := get_viewport().get_camera_3d() if get_viewport() else null
	if cam == null:
		return Vector3(input_vec.x, 0.0, input_vec.y).normalized()

	var cam_basis := cam.global_transform.basis
	var forward := -cam_basis.z
	forward.y = 0.0
	if forward.length_squared() < 0.0001:
		forward = Vector3.FORWARD
	else:
		forward = forward.normalized()

	var right := cam_basis.x
	right.y = 0.0
	if right.length_squared() < 0.0001:
		right = Vector3.RIGHT
	else:
		right = right.normalized()

	# input_vec.y is negative when pressing forward (W), positive when pressing backward (S).
	var dir := (right * input_vec.x) + (forward * -input_vec.y)
	return dir.normalized() if dir.length_squared() > 0.0001 else Vector3.ZERO


func _update_surface() -> void:
	if _surface_ray == null:
		return
	_surface_ray.force_raycast_update()
	if _surface_ray.is_colliding():
		var collider := _surface_ray.get_collider()
		if collider != null and collider.has_meta("surface_type"):
			_current_surface = str(collider.get_meta("surface_type"))
			return
	_current_surface = "grass"


func _update_animation(horiz_speed: float, is_running: bool) -> void:
	if _animator == null:
		return
	if horiz_speed < 0.25:
		_animator.play_state("idle", 1.0)
	elif is_running and horiz_speed > walk_speed * 0.85:
		var run_scale := clampf(horiz_speed / run_speed, 0.85, 1.25)
		_animator.play_state("run", run_scale)
	else:
		var walk_scale := clampf(horiz_speed / walk_speed, 0.75, 1.2)
		_animator.play_state("walk", walk_scale)


func _on_interaction_area_entered(area: Area3D) -> void:
	if area != null and area.has_method("interact"):
		if not _nearby_interactables.has(area):
			_nearby_interactables.append(area)
		_refresh_active_interactable()


func _on_interaction_area_exited(area: Area3D) -> void:
	if area != null:
		_nearby_interactables.erase(area)
		_refresh_active_interactable()


func _refresh_active_interactable() -> void:
	var best: Node = null
	var best_dist_sq := INF
	var valid_list: Array[Node] = []

	for candidate in _nearby_interactables:
		if not is_instance_valid(candidate):
			continue
		if candidate.has_method("can_interact") and not candidate.can_interact(self):
			continue
		valid_list.append(candidate)
		if candidate is Node3D:
			var d_sq := global_position.distance_squared_to((candidate as Node3D).global_position)
			if d_sq < best_dist_sq:
				best_dist_sq = d_sq
				best = candidate

	_nearby_interactables = valid_list
	if best != _active_interactable:
		_active_interactable = best
		var prompt := ""
		if _active_interactable != null and _active_interactable.has_method("get_prompt_text"):
			prompt = _active_interactable.get_prompt_text()
		GameState.set_interaction_prompt(prompt)
