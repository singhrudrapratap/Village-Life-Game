extends Interactable
class_name WaystoneInteract
## Interactive Waystone landmark that records discovery and opens the Travel Menu UI.


func interact(player: Node3D) -> void:
	if not enabled:
		return
	var id := interactable_id if not interactable_id.is_empty() else name.to_snake_case()
	GameState.record_inspection(id)
	interacted.emit(player)
	TeleportManager.open_travel_menu()
