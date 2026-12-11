extends Node
class_name PlayerAnimator
## Drives idle, walk, and run animations on an AnimationPlayer with smooth blending.
## Supports both articulated elbow/knee placeholder rigs and single-joint NPC rigs,
## and seamlessly uses imported GLB clips when swapped.

@export var animation_player_path: NodePath = NodePath("../VisualRoot/AnimationPlayer")
@export var rig_root_path: NodePath = NodePath("../VisualRoot/RigRoot")
@export var blend_time: float = 0.2

var _anim_player: AnimationPlayer = null
var _current_state: String = ""


func _ready() -> void:
	_anim_player = get_node_or_null(animation_player_path) as AnimationPlayer
	if _anim_player == null:
		_anim_player = _find_animation_player(get_parent())
	if _anim_player == null:
		push_warning("PlayerAnimator: No AnimationPlayer found.")
		return

	_ensure_placeholder_animations()
	play_state("idle", 1.0)


func play_state(state_name: String, speed_scale: float = 1.0) -> void:
	if _anim_player == null:
		return
	var resolved := _resolve_animation_name(state_name)
	if resolved.is_empty():
		return

	_anim_player.speed_scale = speed_scale
	if _current_state == resolved and _anim_player.is_playing():
		return
	_current_state = resolved
	_anim_player.play(resolved, blend_time)


func get_current_state() -> String:
	return _current_state


func _resolve_animation_name(desired: String) -> String:
	if _anim_player.has_animation(desired):
		return desired
	var capitalized := desired.capitalize()
	if _anim_player.has_animation(capitalized):
		return capitalized
	return ""


func _find_animation_player(root: Node) -> AnimationPlayer:
	if root == null:
		return null
	for child in root.get_children():
		if child is AnimationPlayer:
			return child
		var nested := _find_animation_player(child)
		if nested != null:
			return nested
	return null


func _ensure_placeholder_animations() -> void:
	var rig_root := get_node_or_null(rig_root_path)
	if rig_root == null:
		return

	var has_articulated := rig_root.get_node_or_null("Pelvis/Torso/LeftShoulder/LeftElbow") != null

	var library: AnimationLibrary
	if _anim_player.has_animation_library(""):
		library = _anim_player.get_animation_library("")
	else:
		library = AnimationLibrary.new()
		_anim_player.add_animation_library("", library)

	if not library.has_animation("idle"):
		library.add_animation("idle", _build_idle_animation(has_articulated))
	if not library.has_animation("walk"):
		library.add_animation("walk", _build_locomotion_animation(false, has_articulated))
	if not library.has_animation("run"):
		library.add_animation("run", _build_locomotion_animation(true, has_articulated))


func _build_idle_animation(has_articulated: bool) -> Animation:
	var anim := Animation.new()
	anim.length = 2.4
	anim.loop_mode = Animation.LOOP_LINEAR

	_add_vec3_track(anim, "RigRoot/Pelvis:position", [
		[0.0, Vector3(0.0, 0.92, 0.0)],
		[1.2, Vector3(0.0, 0.938, 0.0)],
		[2.4, Vector3(0.0, 0.92, 0.0)],
	])
	_add_vec3_track(anim, "RigRoot/Pelvis/Torso:rotation_degrees", [
		[0.0, Vector3(0.0, -1.0, 0.0)],
		[1.2, Vector3(-2.0, 1.0, 0.0)],
		[2.4, Vector3(0.0, -1.0, 0.0)],
	])
	_add_vec3_track(anim, "RigRoot/Pelvis/Torso/Head:rotation_degrees", [
		[0.0, Vector3(0.0, 1.5, 0.0)],
		[1.2, Vector3(1.5, -1.5, 0.0)],
		[2.4, Vector3(0.0, 1.5, 0.0)],
	])
	_add_vec3_track(anim, "RigRoot/Pelvis/Torso/LeftShoulder:rotation_degrees", [
		[0.0, Vector3(2.0, 0.0, 5.0)],
		[1.2, Vector3(-2.0, 0.0, 6.5)],
		[2.4, Vector3(2.0, 0.0, 5.0)],
	])
	_add_vec3_track(anim, "RigRoot/Pelvis/Torso/RightShoulder:rotation_degrees", [
		[0.0, Vector3(-2.0, 0.0, -5.0)],
		[1.2, Vector3(2.0, 0.0, -6.5)],
		[2.4, Vector3(-2.0, 0.0, -5.0)],
	])
	_add_vec3_track(anim, "RigRoot/Pelvis/LeftHip:rotation_degrees", [
		[0.0, Vector3.ZERO],
		[2.4, Vector3.ZERO],
	])
	_add_vec3_track(anim, "RigRoot/Pelvis/RightHip:rotation_degrees", [
		[0.0, Vector3.ZERO],
		[2.4, Vector3.ZERO],
	])

	if has_articulated:
		_add_vec3_track(anim, "RigRoot/Pelvis/Torso/LeftShoulder/LeftElbow:rotation_degrees", [
			[0.0, Vector3(10.0, 0.0, 0.0)],
			[1.2, Vector3(14.0, 0.0, 0.0)],
			[2.4, Vector3(10.0, 0.0, 0.0)],
		])
		_add_vec3_track(anim, "RigRoot/Pelvis/Torso/RightShoulder/RightElbow:rotation_degrees", [
			[0.0, Vector3(10.0, 0.0, 0.0)],
			[1.2, Vector3(14.0, 0.0, 0.0)],
			[2.4, Vector3(10.0, 0.0, 0.0)],
		])
		_add_vec3_track(anim, "RigRoot/Pelvis/LeftHip/LeftKnee:rotation_degrees", [
			[0.0, Vector3.ZERO],
			[2.4, Vector3.ZERO],
		])
		_add_vec3_track(anim, "RigRoot/Pelvis/RightHip/RightKnee:rotation_degrees", [
			[0.0, Vector3.ZERO],
			[2.4, Vector3.ZERO],
		])
	return anim


func _build_locomotion_animation(is_run: bool, has_articulated: bool) -> Animation:
	var anim := Animation.new()
	var dur := 0.42 if is_run else 0.80
	anim.length = dur
	anim.loop_mode = Animation.LOOP_LINEAR

	var q1 := dur * 0.25
	var half := dur * 0.5
	var q3 := dur * 0.75

	var leg_swing := 48.0 if is_run else 28.0
	var arm_swing := 54.0 if is_run else 24.0
	var bob := 0.075 if is_run else 0.03
	var lean := -16.0 if is_run else -4.0
	var twist := 9.0 if is_run else 5.0
	var base_y := 0.88 if is_run else 0.91

	_add_vec3_track(anim, "RigRoot/Pelvis:position", [
		[0.0, Vector3(0.0, base_y, 0.0)],
		[q1, Vector3(0.0, base_y + bob, 0.0)],
		[half, Vector3(0.0, base_y, 0.0)],
		[q3, Vector3(0.0, base_y + bob, 0.0)],
		[dur, Vector3(0.0, base_y, 0.0)],
	])
	_add_vec3_track(anim, "RigRoot/Pelvis/Torso:rotation_degrees", [
		[0.0, Vector3(lean, twist, 0.0)],
		[q1, Vector3(lean - 1.5, 0.0, 0.0)],
		[half, Vector3(lean, -twist, 0.0)],
		[q3, Vector3(lean - 1.5, 0.0, 0.0)],
		[dur, Vector3(lean, twist, 0.0)],
	])
	_add_vec3_track(anim, "RigRoot/Pelvis/Torso/Head:rotation_degrees", [
		[0.0, Vector3(-lean * 0.65, -twist * 0.5, 0.0)],
		[half, Vector3(-lean * 0.65, twist * 0.5, 0.0)],
		[dur, Vector3(-lean * 0.65, -twist * 0.5, 0.0)],
	])
	_add_vec3_track(anim, "RigRoot/Pelvis/LeftHip:rotation_degrees", [
		[0.0, Vector3(leg_swing, 0.0, 0.0)],
		[q1, Vector3(0.0, 0.0, 0.0)],
		[half, Vector3(-leg_swing, 0.0, 0.0)],
		[q3, Vector3(0.0, 0.0, 0.0)],
		[dur, Vector3(leg_swing, 0.0, 0.0)],
	])
	_add_vec3_track(anim, "RigRoot/Pelvis/RightHip:rotation_degrees", [
		[0.0, Vector3(-leg_swing, 0.0, 0.0)],
		[q1, Vector3(0.0, 0.0, 0.0)],
		[half, Vector3(leg_swing, 0.0, 0.0)],
		[q3, Vector3(0.0, 0.0, 0.0)],
		[dur, Vector3(-leg_swing, 0.0, 0.0)],
	])
	_add_vec3_track(anim, "RigRoot/Pelvis/Torso/LeftShoulder:rotation_degrees", [
		[0.0, Vector3(-arm_swing, 0.0, 6.0)],
		[q1, Vector3(0.0, 0.0, 7.0)],
		[half, Vector3(arm_swing, 0.0, 6.0)],
		[q3, Vector3(0.0, 0.0, 7.0)],
		[dur, Vector3(-arm_swing, 0.0, 6.0)],
	])
	_add_vec3_track(anim, "RigRoot/Pelvis/Torso/RightShoulder:rotation_degrees", [
		[0.0, Vector3(arm_swing, 0.0, -6.0)],
		[q1, Vector3(0.0, 0.0, -7.0)],
		[half, Vector3(-arm_swing, 0.0, -6.0)],
		[q3, Vector3(0.0, 0.0, -7.0)],
		[dur, Vector3(arm_swing, 0.0, -6.0)],
	])

	if has_articulated:
		# Positive X bends elbow forward; negative X bends knee backward.
		var elbow_fwd := 74.0 if is_run else 28.0
		var elbow_back := 42.0 if is_run else 10.0
		var knee_swing := -68.0 if is_run else -38.0
		var knee_plant := -12.0 if is_run else -4.0

		_add_vec3_track(anim, "RigRoot/Pelvis/Torso/LeftShoulder/LeftElbow:rotation_degrees", [
			[0.0, Vector3(elbow_back, 0.0, 0.0)],
			[q1, Vector3((elbow_fwd + elbow_back) * 0.5, 0.0, 0.0)],
			[half, Vector3(elbow_fwd, 0.0, 0.0)],
			[q3, Vector3((elbow_fwd + elbow_back) * 0.5, 0.0, 0.0)],
			[dur, Vector3(elbow_back, 0.0, 0.0)],
		])
		_add_vec3_track(anim, "RigRoot/Pelvis/Torso/RightShoulder/RightElbow:rotation_degrees", [
			[0.0, Vector3(elbow_fwd, 0.0, 0.0)],
			[q1, Vector3((elbow_fwd + elbow_back) * 0.5, 0.0, 0.0)],
			[half, Vector3(elbow_back, 0.0, 0.0)],
			[q3, Vector3((elbow_fwd + elbow_back) * 0.5, 0.0, 0.0)],
			[dur, Vector3(elbow_fwd, 0.0, 0.0)],
		])
		_add_vec3_track(anim, "RigRoot/Pelvis/LeftHip/LeftKnee:rotation_degrees", [
			[0.0, Vector3(knee_plant, 0.0, 0.0)],
			[q1, Vector3(knee_swing, 0.0, 0.0)],
			[half, Vector3(knee_plant, 0.0, 0.0)],
			[q3, Vector3(knee_plant * 1.6, 0.0, 0.0)],
			[dur, Vector3(knee_plant, 0.0, 0.0)],
		])
		_add_vec3_track(anim, "RigRoot/Pelvis/RightHip/RightKnee:rotation_degrees", [
			[0.0, Vector3(knee_plant, 0.0, 0.0)],
			[q1, Vector3(knee_plant * 1.6, 0.0, 0.0)],
			[half, Vector3(knee_plant, 0.0, 0.0)],
			[q3, Vector3(knee_swing, 0.0, 0.0)],
			[dur, Vector3(knee_plant, 0.0, 0.0)],
		])

	return anim


func _add_vec3_track(anim: Animation, path: String, keys: Array) -> void:
	var track_idx := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(track_idx, NodePath(path))
	anim.track_set_interpolation_type(track_idx, Animation.INTERPOLATION_CUBIC)
	for entry in keys:
		anim.track_insert_key(track_idx, entry[0], entry[1])
