extends Node
## Global lightweight game state, stamina/peaceful mode flags, rewards, save/load, and event bus.

signal interaction_prompt_changed(prompt_text: String)
signal notification_requested(title: String, body: String)
signal pause_toggled(paused: bool)
signal location_changed(location_id: String, location_name: String)
signal stamina_changed(current: float, max_value: float, is_exhausted: bool)
signal inspection_recorded(interactable_id: String)
signal rewards_changed(gold: int, xp: int)
signal dialogue_state_changed(active: bool)
signal state_loaded

const SAVE_VERSION: int = 2
const DEFAULT_SAVE_PATH: String = "user://save_slot_1.json"

# Peaceful exploration mode (Blocker 3 default: no combat for v1.0).
var combat_enabled: bool = false

var current_location_id: String = "village"
var current_location_name: String = "Oakwood Village"
var is_paused: bool = false
var in_dialogue: bool = false
var in_travel_menu: bool = false

# Player stamina snapshot (Blocker 1 default: simple drain on run, restore on rest).
var player_stamina: float = 100.0
var player_max_stamina: float = 100.0
var player_exhausted: bool = false

# Explorer rewards & progression (Phase 3+).
var gold: int = 0
var xp: int = 0
var collected_items: Dictionary = {}

# Hooks for Phase 7 mobile controls (populated by TouchHUD on Android/touch devices).
var virtual_move_vector: Vector2 = Vector2.ZERO
var virtual_run_held: bool = false

# Progression state ready for Phase 3-6 expansion.
var discovered_locations: Dictionary = {"village": true}
var inspected_interactables: Dictionary = {}

var _player_ref: WeakRef = null


func register_player(player_node: Node3D) -> void:
	_player_ref = weakref(player_node)


func get_player() -> Node3D:
	if _player_ref == null:
		return null
	var obj: Variant = _player_ref.get_ref()
	return obj as Node3D if is_instance_valid(obj) else null


func set_location(location_id: String, location_name: String) -> void:
	current_location_id = location_id
	current_location_name = location_name
	discovered_locations[location_id] = true
	location_changed.emit(location_id, location_name)


func set_paused(paused: bool) -> void:
	if is_paused == paused:
		return
	is_paused = paused
	get_tree().paused = paused
	pause_toggled.emit(paused)


func toggle_pause() -> void:
	set_paused(not is_paused)


func set_in_dialogue(active: bool) -> void:
	if in_dialogue == active:
		return
	in_dialogue = active
	dialogue_state_changed.emit(active)


func set_in_travel_menu(active: bool) -> void:
	in_travel_menu = active


func is_movement_blocked() -> bool:
	return is_paused or in_dialogue or in_travel_menu


func set_interaction_prompt(prompt_text: String) -> void:
	interaction_prompt_changed.emit(prompt_text)


func show_notification(title: String, body: String) -> void:
	notification_requested.emit(title, body)


func record_inspection(interactable_id: String) -> void:
	if interactable_id.is_empty():
		return
	inspected_interactables[interactable_id] = true
	inspection_recorded.emit(interactable_id)


func grant_rewards(add_gold: int, add_xp: int, items: Array = []) -> void:
	gold += maxi(0, add_gold)
	xp += maxi(0, add_xp)
	for item_name in items:
		var key := str(item_name)
		if not key.is_empty():
			collected_items[key] = int(collected_items.get(key, 0)) + 1
	rewards_changed.emit(gold, xp)


func update_stamina(current: float, max_value: float, exhausted: bool) -> void:
	player_stamina = current
	player_max_stamina = max_value
	player_exhausted = exhausted
	stamina_changed.emit(current, max_value, exhausted)


func has_save(save_path: String = DEFAULT_SAVE_PATH) -> bool:
	return FileAccess.file_exists(save_path)


func save_game(save_path: String = DEFAULT_SAVE_PATH) -> bool:
	var player := get_player()
	var pos_arr := [0.0, 0.1, 8.5]
	var rot_y := 0.0
	if player != null:
		pos_arr = [player.global_position.x, player.global_position.y, player.global_position.z]
		rot_y = player.rotation.y

	var save_data := {
		"version": SAVE_VERSION,
		"combat_enabled": combat_enabled,
		"location_id": current_location_id,
		"location_name": current_location_name,
		"player_position": pos_arr,
		"player_rotation_y": rot_y,
		"stamina": player_stamina,
		"gold": gold,
		"xp": xp,
		"collected_items": collected_items.duplicate(true),
		"discovered_locations": discovered_locations.duplicate(true),
		"inspected_interactables": inspected_interactables.duplicate(true),
		"time": TimeManager.get_save_data(),
		"quests": QuestManager.get_save_data(),
	}

	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file == null:
		push_warning("GameState: Failed to open save file '%s'." % save_path)
		return false
	file.store_string(JSON.stringify(save_data, "\t"))
	file.close()
	return true


func load_game(save_path: String = DEFAULT_SAVE_PATH) -> bool:
	if not FileAccess.file_exists(save_path):
		return false

	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		return false
	var text := file.get_as_text()
	file.close()

	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Dictionary):
		push_warning("GameState: Invalid JSON in save file '%s'." % save_path)
		return false

	var data: Dictionary = parsed
	if int(data.get("version", 0)) < 1:
		push_warning("GameState: Save version mismatch in '%s'." % save_path)

	var disc: Variant = data.get("discovered_locations", {"village": true})
	if disc is Dictionary:
		discovered_locations = (disc as Dictionary).duplicate(true)

	var insp: Variant = data.get("inspected_interactables", {})
	if insp is Dictionary:
		inspected_interactables = (insp as Dictionary).duplicate(true)

	gold = int(data.get("gold", 0))
	xp = int(data.get("xp", 0))
	var items_val: Variant = data.get("collected_items", {})
	collected_items = (items_val as Dictionary).duplicate(true) if items_val is Dictionary else {}
	rewards_changed.emit(gold, xp)

	var target_loc_id := str(data.get("location_id", "village"))
	var target_loc_name := str(data.get("location_name", "Oakwood Village"))

	var time_data: Variant = data.get("time", {})
	if time_data is Dictionary:
		TimeManager.load_save_data(time_data as Dictionary)

	var quest_data: Variant = data.get("quests", {})
	if quest_data is Dictionary:
		QuestManager.load_save_data(quest_data as Dictionary)

	var saved_pos: Variant = null
	var pos_val: Variant = data.get("player_position", [])
	if pos_val is Array and (pos_val as Array).size() == 3:
		var arr := pos_val as Array
		saved_pos = Vector3(float(arr[0]), float(arr[1]), float(arr[2]))
	var saved_rot_y := float(data.get("player_rotation_y", 0.0))
	var saved_stamina := float(data.get("stamina", player_max_stamina))

	if target_loc_id != current_location_id and TeleportManager.has_location(target_loc_id):
		TeleportManager.travel_to(target_loc_id, saved_pos, saved_rot_y, true)
	else:
		set_location(target_loc_id, target_loc_name)
		var player := get_player()
		if player != null:
			if saved_pos is Vector3:
				player.global_position = saved_pos as Vector3
			player.rotation.y = saved_rot_y
			if "velocity" in player:
				player.velocity = Vector3.ZERO

	var player_after := get_player()
	if player_after != null and player_after.has_method("set_stamina"):
		player_after.call("set_stamina", saved_stamina)

	state_loaded.emit()
	return true
