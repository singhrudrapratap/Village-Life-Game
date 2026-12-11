extends Area3D
class_name NPCInteractTrigger
## Bridges PlayerController's InteractionArea (layer 2) to the parent NPCController.

@onready var _npc: Node = get_parent()


func _ready() -> void:
	collision_layer = 2
	collision_mask = 0
	monitoring = false
	monitorable = true


func can_interact(_player: Node3D) -> bool:
	return _npc != null and _npc.has_method("start_conversation") and not DialogueManager.is_active


func get_prompt_text() -> String:
	if _npc != null and "display_name" in _npc:
		return "[E] Talk to %s" % str(_npc.get("display_name"))
	return "[E] Talk"


func interact(player: Node3D) -> void:
	if _npc != null and _npc.has_method("start_conversation"):
		_npc.call("start_conversation", player)
