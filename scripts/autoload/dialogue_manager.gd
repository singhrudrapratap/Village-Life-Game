extends Node
## JSON-driven branching dialogue controller integrated with QuestManager and AudioManager.

signal dialogue_opened(npc_name: String, role_label: String, voice_profile: String)
signal node_displayed(speaker_name: String, text: String, voice_profile: String, choices: Array)
signal dialogue_closed

var is_active: bool = false
var current_npc_id: String = ""
var current_npc_name: String = ""
var current_role_label: String = ""
var current_voice_profile: String = "adult_male"
var current_tree: Dictionary = {}
var current_node_id: String = ""
var current_choices: Array = []

var _on_finished_cb: Callable = Callable()


func start_dialogue(
	npc_id: String,
	display_name: String,
	role_label: String,
	voice_profile: String,
	dialogue_id: String,
	on_finished: Callable = Callable()
) -> void:
	if is_active:
		return

	current_npc_id = npc_id
	current_npc_name = display_name
	current_role_label = role_label
	current_voice_profile = voice_profile if not voice_profile.is_empty() else "adult_male"
	_on_finished_cb = on_finished

	# Advance any active "talk" quest objectives targeting this NPC immediately.
	QuestManager.record_objective_event("talk", npc_id, 1)

	current_tree = _load_dialogue_json(dialogue_id)
	is_active = true
	GameState.set_in_dialogue(true)
	dialogue_opened.emit(current_npc_name, current_role_label, current_voice_profile)

	var entry_node := _pick_entry_node(current_tree)
	_display_node(entry_node)


func choose_option(index: int) -> void:
	if not is_active:
		return
	if index < 0 or index >= current_choices.size():
		return

	AudioManager.play_sfx("ui_click")
	var choice: Dictionary = current_choices[index]
	var effects: Variant = choice.get("effects", {})
	if effects is Dictionary:
		_apply_effects(effects as Dictionary)

	var next_id := str(choice.get("next", "exit"))
	if next_id.is_empty() or next_id == "exit":
		end_dialogue()
	else:
		_display_node(next_id)


func end_dialogue() -> void:
	if not is_active:
		return
	is_active = false
	current_node_id = ""
	current_choices.clear()
	GameState.set_in_dialogue(false)
	dialogue_closed.emit()
	if _on_finished_cb.is_valid():
		_on_finished_cb.call()
	_on_finished_cb = Callable()


func _display_node(node_id: String) -> void:
	var nodes: Dictionary = current_tree.get("nodes", {})
	if not nodes.has(node_id):
		end_dialogue()
		return

	current_node_id = node_id
	var node: Dictionary = nodes[node_id]
	var speaker := str(node.get("speaker", current_npc_name))
	if speaker == "{npc}" or speaker.is_empty():
		speaker = current_npc_name
	var text := str(node.get("text", ""))
	var voice := str(node.get("voice_profile", current_voice_profile))

	var valid_choices: Array = []
	for raw_choice in node.get("choices", []):
		if not (raw_choice is Dictionary):
			continue
		var c: Dictionary = raw_choice
		var conds: Variant = c.get("conditions", {})
		if conds is Dictionary and not _check_conditions(conds as Dictionary):
			continue
		valid_choices.append(c)

	if valid_choices.is_empty():
		valid_choices.append({"text": "Goodbye", "next": "exit"})

	current_choices = valid_choices
	AudioManager.play_voice_blip(voice, 0)
	node_displayed.emit(speaker, text, voice, current_choices)


func _pick_entry_node(tree: Dictionary) -> String:
	var routes: Variant = tree.get("entry_routes", [])
	if routes is Array:
		for route_var in routes:
			if not (route_var is Dictionary):
				continue
			var route: Dictionary = route_var
			var conds: Variant = route.get("conditions", {})
			if conds is Dictionary and _check_conditions(conds as Dictionary):
				var target := str(route.get("node", "start"))
				if (tree.get("nodes", {}) as Dictionary).has(target):
					return target
	return "start"


func _check_conditions(conds: Dictionary) -> bool:
	if conds.has("quest_status"):
		var qs_map: Variant = conds["quest_status"]
		if qs_map is Dictionary:
			for qid in (qs_map as Dictionary).keys():
				var expected := str((qs_map as Dictionary)[qid])
				if QuestManager.get_quest_status(str(qid)) != expected:
					return false
	if conds.has("inspected"):
		var req_id := str(conds["inspected"])
		if not GameState.inspected_interactables.has(req_id):
			return false
	return true


func _apply_effects(effects: Dictionary) -> void:
	if effects.has("start_quest"):
		QuestManager.start_quest(str(effects["start_quest"]))
	if effects.has("complete_quest"):
		QuestManager.complete_quest(str(effects["complete_quest"]))
	if effects.has("notify"):
		var note: Variant = effects["notify"]
		if note is Dictionary:
			GameState.show_notification(str((note as Dictionary).get("title", "")), str((note as Dictionary).get("body", "")))


func _load_dialogue_json(dialogue_id: String) -> Dictionary:
	var path := "res://data/dialogues/%s.json" % dialogue_id
	if FileAccess.file_exists(path):
		var file := FileAccess.open(path, FileAccess.READ)
		if file != null:
			var text := file.get_as_text()
			file.close()
			var parsed: Variant = JSON.parse_string(text)
			if parsed is Dictionary:
				return parsed as Dictionary

	return {
		"nodes": {
			"start": {
				"speaker": "{npc}",
				"text": "Good day, traveler! Welcome to Oakwood Village.",
				"choices": [{"text": "Thank you. Goodbye.", "next": "exit"}],
			}
		}
	}
