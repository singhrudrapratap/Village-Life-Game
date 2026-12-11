extends Node
## Automated headless smoke test scene script for Phase 1 + Basic Playable Village.
## Run via: Godot_v4.6.2-stable_win64_console.exe --headless --path . res://tests/smoke_test.tscn

var _failures: Array[String] = []


func _ready() -> void:
	call_deferred("_run_tests")


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		printerr("[FAIL] ", msg)
	else:
		print("[PASS] ", msg)


func _step_frames(count: int) -> void:
	for _i in range(count):
		await get_tree().process_frame
		await get_tree().physics_frame


func _run_tests() -> void:
	print("=== Starting Village Life Phase 1 Smoke Tests ===")

	var game_state := get_tree().root.get_node_or_null("GameState")
	_assert(game_state != null, "GameState autoload is active")

	# 1. Load main scene
	var main_packed: PackedScene = load("res://scenes/main.tscn")
	_assert(main_packed != null, "Main scene loads cleanly")
	if main_packed == null or game_state == null:
		_finish()
		return

	var main_instance := main_packed.instantiate()
	get_tree().root.add_child(main_instance)
	await _step_frames(4)

	var player: PlayerController = main_instance.get_node_or_null("Player") as PlayerController
	var cam_rig: TopDownCamera = main_instance.get_node_or_null("TopDownCameraRig") as TopDownCamera
	var hud: HUDController = main_instance.get_node_or_null("HUD") as HUDController
	var pause_menu: PauseMenu = main_instance.get_node_or_null("PauseMenu") as PauseMenu
	var village: Node3D = main_instance.get_node_or_null("WorldContainer/Village") as Node3D

	_assert(player != null, "Player node exists in Main")
	_assert(cam_rig != null, "TopDownCameraRig node exists in Main")
	_assert(hud != null, "HUD node exists in Main")
	_assert(pause_menu != null, "PauseMenu node exists in Main")
	_assert(village != null, "Village scene loaded into WorldContainer")

	if player == null or cam_rig == null or village == null:
		_finish()
		return

	# 2. Check animations
	var animator: PlayerAnimator = player.get_node_or_null("PlayerAnimator") as PlayerAnimator
	var anim_player: AnimationPlayer = player.get_node_or_null("VisualRoot/AnimationPlayer") as AnimationPlayer
	_assert(animator != null and anim_player != null, "PlayerAnimator and AnimationPlayer exist")
	if anim_player != null:
		_assert(anim_player.has_animation("idle"), "Player has 'idle' animation")
		_assert(anim_player.has_animation("walk"), "Player has 'walk' animation")
		_assert(anim_player.has_animation("run"), "Player has 'run' animation")
		_assert(animator.get_current_state() == "idle", "Initial animation state is 'idle'")

	# 3. Check player spawns on floor and camera is following player
	await _step_frames(6)
	_assert(player.is_on_floor(), "Player rests on ground floor collider")
	var start_pos := player.global_position
	var cam_dist_xz := Vector2(cam_rig.global_position.x - start_pos.x, cam_rig.global_position.z - start_pos.z).length()
	_assert(cam_dist_xz < 1.0, "TopDownCameraRig follows player focus closely")

	# 4. Simulate walking north (forward) using virtual joystick hook
	GameState.virtual_move_vector = Vector2(0.0, -1.0)
	GameState.virtual_run_held = false
	await _step_frames(25)
	var walked_pos := player.global_position
	var walk_delta := walked_pos - start_pos
	_assert(walk_delta.z < -0.5, "Player moves north/forward smoothly (dz=%.2f)" % walk_delta.z)
	if animator != null:
		_assert(animator.get_current_state() == "walk", "Animation switches to 'walk' while walking")

	# 5. Simulate running
	GameState.virtual_run_held = true
	await _step_frames(25)
	var run_pos := player.global_position
	var run_dist := (run_pos - walked_pos).length()
	var walk_dist := (walked_pos - start_pos).length()
	_assert(run_dist > walk_dist, "Running moves faster than walking (run=%.2f, walk=%.2f)" % [run_dist, walk_dist])
	if animator != null:
		_assert(animator.get_current_state() == "run", "Animation switches to 'run' while sprinting")

	# 6. Stop moving -> returns to idle, camera caught up
	GameState.virtual_move_vector = Vector2.ZERO
	GameState.virtual_run_held = false
	await _step_frames(35)
	if animator != null:
		_assert(animator.get_current_state() == "idle", "Animation returns to 'idle' after stopping")
	var cam_after_move := Vector2(cam_rig.global_position.x - player.global_position.x, cam_rig.global_position.z - player.global_position.z).length()
	_assert(cam_after_move < 0.75, "Camera smoothly caught up to player after movement")

	# 7. Collision detection test against VillageWell at (-3.2, 0, -2.0)
	player.global_position = Vector3(-3.2, 0.1, 0.8)
	player.velocity = Vector3.ZERO
	await _step_frames(3)
	GameState.virtual_move_vector = Vector2(0.0, -1.0)
	await _step_frames(45)
	GameState.virtual_move_vector = Vector2.ZERO
	_assert(player.global_position.z > -1.35, "Collision stops player from walking through VillageWell (z=%.2f)" % player.global_position.z)

	# 8. Interaction test at VillageWell
	await _step_frames(4)
	var active_inter := player.get_active_interactable()
	_assert(active_inter != null, "Player detects nearby VillageWell interactable")
	var prev_count := GameState.inspected_interactables.size()
	player.trigger_interact()
	await _step_frames(2)
	_assert(GameState.inspected_interactables.size() == prev_count + 1, "Interacting records inspection in GameState")

	# 9. Pause toggle test
	GameState.set_paused(true)
	_assert(get_tree().paused == true and GameState.is_paused == true, "GameState pauses SceneTree cleanly")
	GameState.set_paused(false)
	_assert(get_tree().paused == false and GameState.is_paused == false, "GameState resumes SceneTree cleanly")

	_finish()


func _finish() -> void:
	print("=== Smoke Tests Complete: %d failure(s) ===" % _failures.size())
	get_tree().quit(1 if _failures.size() > 0 else 0)
