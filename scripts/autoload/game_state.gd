extends Node
## Global lightweight game state and cross-system event bus.
## Designed to expand cleanly for teleportation, quests, inventory, save/load, and mobile controls.

signal interaction_prompt_changed(prompt_text: String)
signal notification_requested(title: String, body: String)
signal pause_toggled(paused: bool)
signal location_changed(location_id: String, location_name: String)

var current_location_id: String = "village"
var current_location_name: String = "Oakwood Village"
var is_paused: bool = false

# Hooks for Phase 7 mobile controls (populated by TouchHUD on Android/touch devices).
var virtual_move_vector: Vector2 = Vector2.ZERO
var virtual_run_held: bool = false

# Lightweight progression state ready for Phase 3-6 expansion.
var discovered_locations: Dictionary = {"village": true}
var inspected_interactables: Dictionary = {}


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


func set_interaction_prompt(prompt_text: String) -> void:
	interaction_prompt_changed.emit(prompt_text)


func show_notification(title: String, body: String) -> void:
	notification_requested.emit(title, body)


func record_inspection(interactable_id: String) -> void:
	if interactable_id.is_empty():
		return
	inspected_interactables[interactable_id] = true
