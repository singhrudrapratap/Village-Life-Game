extends Node
## Manages village quests, objectives, completion status, rewards, and tracked quest state.

signal quest_started(quest_id: String)
signal quest_updated(quest_id: String)
signal quest_ready_to_turn_in(quest_id: String)
signal quest_completed(quest_id: String)
signal tracked_quest_changed(quest_id: String)

var quest_definitions: Dictionary = {}
var active_quests: Dictionary = {}   # quest_id -> quest state dict
var completed_quests: Array[String] = []
var tracked_quest_id: String = ""


func _ready() -> void:
	_register_default_quests()
	GameState.inspection_recorded.connect(_on_inspection_recorded)


func _register_default_quests() -> void:
	quest_definitions = {
		"welcome_oakwood": {
			"quest_id": "welcome_oakwood",
			"title": "Welcome to Oakwood",
			"description": "Get acquainted with Oakwood Village by reading the Notice Board, meeting Clerk Rowan, and reporting back to Mayor Aldric.",
			"giver_npc_id": "villager_mayor_01",
			"turnin_npc_id": "villager_mayor_01",
			"objectives": [
				{
					"id": "read_board",
					"type": "inspect",
					"target": "notice_board",
					"description": "Read the Village Notice Board",
					"required": 1,
				},
				{
					"id": "talk_clerk",
					"type": "talk",
					"target": "villager_clerk_01",
					"description": "Speak with Clerk Rowan",
					"required": 1,
				},
			],
			"rewards": {"gold": 50, "xp": 100, "items": ["Traveler's Token"]},
		},
		"well_inspection": {
			"quest_id": "well_inspection",
			"title": "Spring Water Check",
			"description": "Young Pip heard a story about the Old Stone Well. Inspect the well and tell Pip what you found.",
			"giver_npc_id": "villager_child_01",
			"turnin_npc_id": "villager_child_01",
			"objectives": [
				{
					"id": "inspect_well",
					"type": "inspect",
					"target": "village_well",
					"description": "Inspect the Old Stone Well",
					"required": 1,
				},
			],
			"rewards": {"gold": 25, "xp": 50, "items": ["Fresh Apple"]},
		},
		"market_supply_run": {
			"quest_id": "market_supply_run",
			"title": "Market Supply Run",
			"description": "Merchant Mara needs you to check Bran's Blacksmith Forge and the Village Market Stalls before returning to her.",
			"giver_npc_id": "merchant_general_01",
			"turnin_npc_id": "merchant_general_01",
			"objectives": [
				{
					"id": "check_forge",
					"type": "inspect",
					"target": "blacksmith_forge",
					"description": "Visit Bran's Blacksmith Forge",
					"required": 1,
				},
				{
					"id": "check_market",
					"type": "inspect",
					"target": "market_plaza",
					"description": "Browse the Village Market Stalls",
					"required": 1,
				},
			],
			"rewards": {"gold": 75, "xp": 120, "items": ["Brass Lantern"]},
		},
		"herbal_remedy": {
			"quest_id": "herbal_remedy",
			"title": "Herbal Remedy",
			"description": "Apothecary Elara asked you to check with Grandma Willow and Farmer Torek about fresh mountain chamomile.",
			"giver_npc_id": "merchant_apothecary_01",
			"turnin_npc_id": "merchant_apothecary_01",
			"objectives": [
				{
					"id": "talk_willow",
					"type": "talk",
					"target": "villager_elder_01",
					"description": "Speak with Grandma Willow",
					"required": 1,
				},
				{
					"id": "talk_torek",
					"type": "talk",
					"target": "villager_farmer_01",
					"description": "Speak with Farmer Torek",
					"required": 1,
				},
			],
			"rewards": {"gold": 80, "xp": 150, "items": ["Healing Salve"]},
		},
		"gate_patrol_report": {
			"quest_id": "gate_patrol_report",
			"title": "North Gate Report",
			"description": "Captain Varen wants you to check the Oakwood Waystone and get a market status update from Guard Mara.",
			"giver_npc_id": "villager_guard_01",
			"turnin_npc_id": "villager_guard_01",
			"objectives": [
				{
					"id": "check_waystone",
					"type": "inspect",
					"target": "travel_waystone",
					"description": "Touch the Oakwood Waystone",
					"required": 1,
				},
				{
					"id": "talk_guard_mara",
					"type": "talk",
					"target": "villager_guard_02",
					"description": "Speak with Guard Mara",
					"required": 1,
				},
			],
			"rewards": {"gold": 60, "xp": 100, "items": ["Guard's Seal"]},
		},
	}


func get_quest_status(quest_id: String) -> String:
	if completed_quests.has(quest_id):
		return "completed"
	if active_quests.has(quest_id):
		var q: Dictionary = active_quests[quest_id]
		return "ready_to_turn_in" if bool(q.get("ready_to_turn_in", false)) else "active"
	return "available" if quest_definitions.has(quest_id) else "unknown"


func start_quest(quest_id: String) -> bool:
	if not quest_definitions.has(quest_id):
		return false
	if get_quest_status(quest_id) != "available":
		return false

	var def: Dictionary = quest_definitions[quest_id]
	var obj_instances: Array = []
	for raw_obj in def.get("objectives", []):
		var obj: Dictionary = (raw_obj as Dictionary).duplicate(true)
		var pre_done := 0
		# If player already inspected a landmark earlier, honor it immediately!
		if str(obj.get("type", "")) == "inspect" and GameState.inspected_interactables.has(str(obj.get("target", ""))):
			pre_done = int(obj.get("required", 1))
		obj["current"] = pre_done
		obj["completed"] = pre_done >= int(obj.get("required", 1))
		obj_instances.append(obj)

	var state := {
		"quest_id": quest_id,
		"title": def.get("title", quest_id),
		"description": def.get("description", ""),
		"giver_npc_id": def.get("giver_npc_id", ""),
		"turnin_npc_id": def.get("turnin_npc_id", ""),
		"objectives": obj_instances,
		"rewards": (def.get("rewards", {}) as Dictionary).duplicate(true),
		"ready_to_turn_in": false,
	}
	active_quests[quest_id] = state
	_evaluate_ready_state(quest_id)

	if tracked_quest_id.is_empty():
		tracked_quest_id = quest_id
		tracked_quest_changed.emit(tracked_quest_id)

	AudioManager.play_sfx("quest_accept")
	GameState.show_notification("Quest Started: %s" % state["title"], state["description"])
	quest_started.emit(quest_id)
	return true


func record_objective_event(event_type: String, target_id: String, amount: int = 1) -> void:
	for quest_id in active_quests.keys():
		var state: Dictionary = active_quests[quest_id]
		var changed := false
		for obj_var in state.get("objectives", []):
			var obj: Dictionary = obj_var
			if str(obj.get("type", "")) == event_type and str(obj.get("target", "")) == target_id:
				if not bool(obj.get("completed", false)):
					var req := int(obj.get("required", 1))
					var cur := mini(req, int(obj.get("current", 0)) + amount)
					obj["current"] = cur
					obj["completed"] = cur >= req
					changed = true
		if changed:
			_evaluate_ready_state(quest_id)
			quest_updated.emit(quest_id)


func complete_quest(quest_id: String) -> bool:
	if not active_quests.has(quest_id):
		return false
	var state: Dictionary = active_quests[quest_id]
	if not bool(state.get("ready_to_turn_in", false)):
		return false

	var rewards: Dictionary = state.get("rewards", {})
	var gold := int(rewards.get("gold", 0))
	var xp := int(rewards.get("xp", 0))
	var items: Array = rewards.get("items", [])
	GameState.grant_rewards(gold, xp, items)

	active_quests.erase(quest_id)
	if not completed_quests.has(quest_id):
		completed_quests.append(quest_id)

	if tracked_quest_id == quest_id:
		tracked_quest_id = active_quests.keys()[0] if not active_quests.is_empty() else ""
		tracked_quest_changed.emit(tracked_quest_id)

	AudioManager.play_sfx("quest_complete")
	var reward_summary := "+%d Gold, +%d XP" % [gold, xp]
	if not items.is_empty():
		reward_summary += ", Item: %s" % ", ".join(items)
	GameState.show_notification("Quest Complete: %s" % state.get("title", quest_id), reward_summary)
	quest_completed.emit(quest_id)
	return true


func set_tracked_quest(quest_id: String) -> void:
	if active_quests.has(quest_id):
		tracked_quest_id = quest_id
		tracked_quest_changed.emit(tracked_quest_id)


func get_tracked_quest() -> Dictionary:
	if not tracked_quest_id.is_empty() and active_quests.has(tracked_quest_id):
		return active_quests[tracked_quest_id]
	if not active_quests.is_empty():
		var first_id: String = active_quests.keys()[0]
		tracked_quest_id = first_id
		return active_quests[first_id]
	return {}


func get_npc_marker_symbol(npc_id: String, npc_quest_ids: Array) -> String:
	# Priority: '?' (ready to turn in) > '!' (available quest) > ''
	for qid in active_quests.keys():
		var q: Dictionary = active_quests[qid]
		if str(q.get("turnin_npc_id", "")) == npc_id and bool(q.get("ready_to_turn_in", false)):
			return "?"
	for qid in npc_quest_ids:
		if get_quest_status(str(qid)) == "available":
			return "!"
	return ""


func get_save_data() -> Dictionary:
	return {
		"active": active_quests.duplicate(true),
		"completed": completed_quests.duplicate(),
		"tracked_quest_id": tracked_quest_id,
	}


func load_save_data(data: Dictionary) -> void:
	active_quests.clear()
	completed_quests.clear()
	tracked_quest_id = ""
	if data.is_empty():
		tracked_quest_changed.emit("")
		return

	var raw_active: Variant = data.get("active", {})
	if raw_active is Dictionary:
		active_quests = (raw_active as Dictionary).duplicate(true)

	var raw_completed: Variant = data.get("completed", [])
	if raw_completed is Array:
		for item in raw_completed:
			completed_quests.append(str(item))

	tracked_quest_id = str(data.get("tracked_quest_id", ""))
	tracked_quest_changed.emit(tracked_quest_id)


func _evaluate_ready_state(quest_id: String) -> void:
	if not active_quests.has(quest_id):
		return
	var state: Dictionary = active_quests[quest_id]
	var was_ready := bool(state.get("ready_to_turn_in", false))
	var all_done := true
	for obj_var in state.get("objectives", []):
		var obj: Dictionary = obj_var
		if not bool(obj.get("completed", false)):
			all_done = false
			break
	state["ready_to_turn_in"] = all_done
	if all_done and not was_ready:
		quest_ready_to_turn_in.emit(quest_id)


func _on_inspection_recorded(interactable_id: String) -> void:
	record_objective_event("inspect", interactable_id, 1)
