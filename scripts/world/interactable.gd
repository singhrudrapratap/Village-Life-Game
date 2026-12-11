extends Area3D
class_name Interactable
## Reusable interaction trigger for village landmarks, shops, NPCs, and travel points.

signal interacted(player: Node3D)

@export var interactable_id: String = ""
@export var display_name: String = "Object"
@export var action_verb: String = "Inspect"
@export_multiline var description_text: String = "You examine the object."
@export var interaction_category: String = "landmark"
@export var enabled: bool = true


func _ready() -> void:
	collision_layer = 2
	collision_mask = 0
	monitoring = false
	monitorable = true


func can_interact(_player: Node3D) -> bool:
	return enabled


func get_prompt_text() -> String:
	return "[E] %s %s" % [action_verb, display_name]


func interact(player: Node3D) -> void:
	if not enabled:
		return
	var id := interactable_id if not interactable_id.is_empty() else name.to_snake_case()
	GameState.record_inspection(id)
	GameState.show_notification(display_name, description_text)
	interacted.emit(player)
