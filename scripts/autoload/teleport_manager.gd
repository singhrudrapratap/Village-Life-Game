extends Node
## Manages region definitions, travel menu requests, and async scene transitions
## with fade-out/fade-in and loading progress while preserving player state.

signal travel_menu_requested
signal teleport_started(location_id: String, location_name: String)
signal teleport_progress(progress: float)
signal teleport_completed(location_id: String)

const LOCATION_ORDER: Array[String] = ["village", "forest", "mountain", "lake"]

const LOCATIONS: Dictionary = {
	"village": {
		"id": "village",
		"name": "Oakwood Village",
		"biome_tag": "HUB TOWN",
		"preview_color": Color(0.55, 0.36, 0.22),
		"accent_color": Color(0.95, 0.78, 0.42),
		"scene_path": "res://scenes/world/village.tscn",
		"description": "10 cottages, Town Hall, 4 shops, bustling market plaza, stone well, and 12 residents.",
	},
	"forest": {
		"id": "forest",
		"name": "Whispering Forest",
		"biome_tag": "WOODLAND",
		"preview_color": Color(0.18, 0.42, 0.22),
		"accent_color": Color(0.48, 0.88, 0.54),
		"scene_path": "res://scenes/world/forest.tscn",
		"description": "Shaded oak & pine trails, Ranger Camp outpost, wildflowers, and cascading waterfall.",
	},
	"mountain": {
		"id": "mountain",
		"name": "Highland Mountain",
		"biome_tag": "ALPINE PEAKS",
		"preview_color": Color(0.32, 0.4, 0.52),
		"accent_color": Color(0.68, 0.84, 0.98),
		"scene_path": "res://scenes/world/mountain.tscn",
		"description": "Rocky switchbacks, snow-capped peaks, old cavern entrance, and Summit Overlook.",
	},
	"lake": {
		"id": "lake",
		"name": "Crystal Lake",
		"biome_tag": "LAKESIDE",
		"preview_color": Color(0.16, 0.46, 0.62),
		"accent_color": Color(0.42, 0.88, 0.96),
		"scene_path": "res://scenes/world/lake.tscn",
		"description": "Sandy shoreline, expansive alpine lake, wooden fishing pier, and explorer camp.",
	},
}

var is_traveling: bool = false

var _main_game: Node = null
var _transition_overlay: Node = null


func register_main_game(main_node: Node, overlay_node: Node) -> void:
	_main_game = main_node
	_transition_overlay = overlay_node


func get_destinations() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for loc_id in LOCATION_ORDER:
		if LOCATIONS.has(loc_id):
			list.append(LOCATIONS[loc_id])
	return list


func has_location(location_id: String) -> bool:
	return LOCATIONS.has(location_id)


func get_location_name(location_id: String) -> String:
	if LOCATIONS.has(location_id):
		return str(LOCATIONS[location_id].get("name", location_id))
	return location_id


func open_travel_menu() -> void:
	if is_traveling or GameState.is_paused or GameState.in_dialogue:
		return
	travel_menu_requested.emit()


func travel_to(
	location_id: String,
	custom_spawn: Variant = null,
	custom_rot_y: Variant = null,
	instant: bool = false
) -> bool:
	if is_traveling or not LOCATIONS.has(location_id):
		return false
	if _main_game == null or not is_instance_valid(_main_game):
		push_warning("TeleportManager: MainGame not registered.")
		return false

	if instant:
		_perform_travel_instant(location_id, custom_spawn, custom_rot_y)
	else:
		_perform_travel(location_id, custom_spawn, custom_rot_y)
	return true


func _perform_travel_instant(
	location_id: String,
	custom_spawn: Variant,
	custom_rot_y: Variant
) -> void:
	is_traveling = true
	GameState.set_in_travel_menu(false)
	var info: Dictionary = LOCATIONS[location_id]
	var loc_name := str(info["name"])
	var scene_path := str(info["scene_path"])
	teleport_started.emit(location_id, loc_name)
	var packed := load(scene_path) as PackedScene
	if packed != null and _main_game.has_method("load_world"):
		_main_game.call("load_world", packed, location_id, loc_name, custom_spawn, custom_rot_y)
	is_traveling = false
	teleport_completed.emit(location_id)


func _perform_travel(
	location_id: String,
	custom_spawn: Variant,
	custom_rot_y: Variant
) -> void:
	is_traveling = true
	GameState.set_in_travel_menu(false)

	var info: Dictionary = LOCATIONS[location_id]
	var loc_name := str(info["name"])
	var scene_path := str(info["scene_path"])

	teleport_started.emit(location_id, loc_name)
	AudioManager.play_sfx("ui_click")

	if _transition_overlay != null and _transition_overlay.has_method("fade_out"):
		await _transition_overlay.call("fade_out", "Traveling to %s..." % loc_name)

	# Async background load via ResourceLoader.load_threaded_request
	var packed: PackedScene = null
	if ResourceLoader.has_cached(scene_path):
		packed = load(scene_path) as PackedScene
		_update_overlay_progress(1.0)
	else:
		var err := ResourceLoader.load_threaded_request(scene_path, "PackedScene")
		if err != OK:
			packed = load(scene_path) as PackedScene
		else:
			while true:
				var progress_arr: Array = []
				var status := ResourceLoader.load_threaded_get_status(scene_path, progress_arr)
				if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
					var pct := float(progress_arr[0]) if progress_arr.size() > 0 else 0.35
					_update_overlay_progress(pct)
					await get_tree().process_frame
				elif status == ResourceLoader.THREAD_LOAD_LOADED:
					_update_overlay_progress(1.0)
					packed = ResourceLoader.load_threaded_get(scene_path) as PackedScene
					break
				else:
					packed = load(scene_path) as PackedScene
					break

	if packed != null and _main_game.has_method("load_world"):
		_main_game.call("load_world", packed, location_id, loc_name, custom_spawn, custom_rot_y)

	if _transition_overlay != null and _transition_overlay.has_method("fade_in"):
		await _transition_overlay.call("fade_in")

	is_traveling = false
	GameState.show_notification(loc_name, str(info.get("description", "")))
	teleport_completed.emit(location_id)


func _update_overlay_progress(progress: float) -> void:
	teleport_progress.emit(progress)
	if _transition_overlay != null and _transition_overlay.has_method("set_progress"):
		_transition_overlay.call("set_progress", progress)
