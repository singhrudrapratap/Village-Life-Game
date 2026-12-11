extends CharacterBody3D
class_name NPCController
## Controls human NPC appearance, waypoint/daily routines, player interaction, and quest markers.

@export var npc_id: String = "villager_01"
@export var display_name: String = "Villager"
@export var role_label: String = "Oakwood Resident"
@export var archetype: String = "villager"
@export var voice_profile: String = "adult_male"
@export var dialogue_id: String = "default"
@export var quest_ids: Array[String] = []

@export_group("Movement & Routine")
@export var walk_speed: float = 1.9
@export var rotation_speed: float = 9.0
@export var waypoint_wait_seconds: float = 4.0
@export var routine_points: Array[Vector3] = []
# Optional schedule overrides keyed by hour threshold (e.g. {6: Vector3(...), 12: Vector3(...)}).
@export var schedule_anchors: Dictionary = {}

@onready var _animator: PlayerAnimator = $PlayerAnimator
@onready var _visual_root: Node3D = $VisualRoot
@onready var _nameplate: Label3D = $NameplateLabel
@onready var _quest_marker: Label3D = $QuestMarkerLabel

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 24.0)
var _current_wp_idx: int = 0
var _wait_timer: float = 0.0
var _stuck_timer: float = 0.0
var _is_conversing: bool = false
var _talking_player: Node3D = null
var _schedule_target: Variant = null
var _appearance_cfg: Dictionary = {}


func _ready() -> void:
	add_to_group("npcs")
	floor_max_angle = deg_to_rad(46.0)
	floor_snap_length = 0.25

	if _nameplate != null:
		_nameplate.text = display_name
	_apply_appearance()
	_refresh_quest_marker()

	QuestManager.quest_started.connect(func(_id: String) -> void: _refresh_quest_marker())
	QuestManager.quest_updated.connect(func(_id: String) -> void: _refresh_quest_marker())
	QuestManager.quest_ready_to_turn_in.connect(func(_id: String) -> void: _refresh_quest_marker())
	QuestManager.quest_completed.connect(func(_id: String) -> void: _refresh_quest_marker())
	GameState.state_loaded.connect(_refresh_quest_marker)
	TimeManager.hour_changed.connect(_on_hour_changed)

	_evaluate_schedule(TimeManager.get_hour())


func configure(cfg: Dictionary) -> void:
	npc_id = str(cfg.get("npc_id", npc_id))
	display_name = str(cfg.get("display_name", display_name))
	role_label = str(cfg.get("role_label", role_label))
	archetype = str(cfg.get("archetype", archetype))
	voice_profile = str(cfg.get("voice_profile", voice_profile))
	dialogue_id = str(cfg.get("dialogue_id", dialogue_id))
	walk_speed = float(cfg.get("walk_speed", walk_speed))
	waypoint_wait_seconds = float(cfg.get("wait_seconds", waypoint_wait_seconds))

	quest_ids.clear()
	for qid in cfg.get("quest_ids", []):
		quest_ids.append(str(qid))

	routine_points.clear()
	for pt in cfg.get("routine_points", []):
		if pt is Vector3:
			routine_points.append(pt as Vector3)

	var sched: Variant = cfg.get("schedule_anchors", {})
	if sched is Dictionary:
		schedule_anchors = (sched as Dictionary).duplicate(true)

	var app: Variant = cfg.get("appearance", {})
	if app is Dictionary:
		_appearance_cfg = (app as Dictionary).duplicate(true)

	if is_inside_tree():
		if _nameplate != null:
			_nameplate.text = display_name
		_apply_appearance()
		_refresh_quest_marker()
		_evaluate_schedule(TimeManager.get_hour())


func _physics_process(delta: float) -> void:
	if GameState.is_paused:
		return

	if not is_on_floor():
		velocity.y -= _gravity * delta
	elif velocity.y < 0.0:
		velocity.y = -0.1

	if _is_conversing:
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		if _talking_player != null and is_instance_valid(_talking_player):
			var to_player := _talking_player.global_position - global_position
			to_player.y = 0.0
			if to_player.length_squared() > 0.01:
				var yaw := atan2(-to_player.x, -to_player.z)
				rotation.y = lerp_angle(rotation.y, yaw, 1.0 - exp(-rotation_speed * delta))
		_play_anim("idle")
		return

	var target_pos: Variant = _get_current_move_target()
	if target_pos == null or _wait_timer > 0.0:
		if _wait_timer > 0.0:
			_wait_timer -= delta
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		_play_anim("idle")
		return

	var dest := target_pos as Vector3
	var to_dest := Vector3(dest.x - global_position.x, 0.0, dest.z - global_position.z)
	var dist := to_dest.length()

	if dist < 0.45:
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		_play_anim("idle")
		_advance_waypoint()
		return

	var dir := to_dest / dist
	velocity.x = dir.x * walk_speed
	velocity.z = dir.z * walk_speed
	var prev_pos := global_position
	move_and_slide()

	var target_yaw := atan2(-dir.x, -dir.z)
	rotation.y = lerp_angle(rotation.y, target_yaw, 1.0 - exp(-rotation_speed * delta))
	_play_anim("walk")

	# Guard against getting stuck against obstacles: advance after brief stall.
	if Vector2(global_position.x - prev_pos.x, global_position.z - prev_pos.z).length() < 0.004:
		_stuck_timer += delta
		if _stuck_timer > 1.8:
			_stuck_timer = 0.0
			_advance_waypoint()
	else:
		_stuck_timer = 0.0


func start_conversation(player: Node3D) -> void:
	if _is_conversing or DialogueManager.is_active:
		return
	_is_conversing = true
	_talking_player = player
	DialogueManager.start_dialogue(
		npc_id,
		display_name,
		role_label,
		voice_profile,
		dialogue_id,
		_on_conversation_ended
	)


func _on_conversation_ended() -> void:
	_is_conversing = false
	_talking_player = null
	_refresh_quest_marker()


func _get_current_move_target() -> Variant:
	if _schedule_target is Vector3:
		return _schedule_target
	if routine_points.size() > 1:
		return routine_points[_current_wp_idx % routine_points.size()]
	return null


func _advance_waypoint() -> void:
	_wait_timer = waypoint_wait_seconds
	if _schedule_target is Vector3:
		_schedule_target = null
	elif routine_points.size() > 1:
		_current_wp_idx = (_current_wp_idx + 1) % routine_points.size()


func _on_hour_changed(hour: int, _time_str: String) -> void:
	_evaluate_schedule(hour)


func _evaluate_schedule(hour: int) -> void:
	if schedule_anchors.is_empty():
		return
	var best_hour := -1
	for key in schedule_anchors.keys():
		var h := int(key)
		if h <= hour and h > best_hour:
			best_hour = h
	if best_hour >= 0 and schedule_anchors[best_hour] is Vector3:
		_schedule_target = schedule_anchors[best_hour] as Vector3
		_wait_timer = 0.0


func _play_anim(state: String) -> void:
	if _animator != null:
		_animator.play_state(state, 1.0)


func _refresh_quest_marker() -> void:
	if _quest_marker == null:
		return
	var sym := QuestManager.get_npc_marker_symbol(npc_id, quest_ids)
	_quest_marker.text = sym
	_quest_marker.visible = not sym.is_empty()
	_quest_marker.modulate = Color(0.55, 0.95, 0.58) if sym == "?" else Color(0.98, 0.84, 0.34)


func _apply_appearance() -> void:
	if _visual_root == null:
		return

	var scale_val := float(_appearance_cfg.get("scale", 1.0))
	_visual_root.scale = Vector3(scale_val, scale_val, scale_val)

	var shirt_col: Color = _appearance_cfg.get("shirt_color", Color(0.32, 0.42, 0.56))
	var pants_col: Color = _appearance_cfg.get("pants_color", Color(0.23, 0.22, 0.24))
	var hair_col: Color = _appearance_cfg.get("hair_color", Color(0.24, 0.16, 0.11))
	var skin_col: Color = _appearance_cfg.get("skin_color", Color(0.84, 0.67, 0.55))

	_tint_mesh("RigRoot/Pelvis/Torso/ChestMesh", shirt_col)
	_tint_mesh("RigRoot/Pelvis/Torso/LeftShoulder/LeftArmMesh", shirt_col)
	_tint_mesh("RigRoot/Pelvis/Torso/RightShoulder/RightArmMesh", shirt_col)
	_tint_mesh("RigRoot/Pelvis/HipsMesh", pants_col)
	_tint_mesh("RigRoot/Pelvis/LeftHip/LeftLegMesh", pants_col)
	_tint_mesh("RigRoot/Pelvis/RightHip/RightLegMesh", pants_col)
	_tint_mesh("RigRoot/Pelvis/Torso/Head/HairMesh", hair_col)
	_tint_mesh("RigRoot/Pelvis/Torso/Head/HeadMesh", skin_col)
	_tint_mesh("RigRoot/Pelvis/Torso/Head/NoseMesh", skin_col)
	_tint_mesh("RigRoot/Pelvis/Torso/LeftShoulder/LeftHandMesh", skin_col)
	_tint_mesh("RigRoot/Pelvis/Torso/RightShoulder/RightHandMesh", skin_col)


func _tint_mesh(rel_path: String, color: Color) -> void:
	var mesh_inst := _visual_root.get_node_or_null(rel_path) as MeshInstance3D
	if mesh_inst == null:
		return
	var mat := mesh_inst.get_surface_override_material(0)
	if mat is StandardMaterial3D:
		var dup := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
		dup.albedo_color = color
		mesh_inst.set_surface_override_material(0, dup)
