extends CanvasLayer
class_name QuestLogUI
## Toggleable Quest Log window (Q key) displaying active/completed quests, objectives, and rewards.

@onready var _overlay: Control = $Overlay
@onready var _stats_label: Label = $Overlay/CenterContainer/Panel/VBox/StatsLabel
@onready var _quest_list: VBoxContainer = $Overlay/CenterContainer/Panel/VBox/ScrollContainer/QuestList
@onready var _close_btn: Button = $Overlay/CenterContainer/Panel/VBox/CloseButton


func _ready() -> void:
	_overlay.visible = false
	_close_btn.pressed.connect(close)
	QuestManager.quest_started.connect(func(_id: String) -> void: _refresh_if_open())
	QuestManager.quest_updated.connect(func(_id: String) -> void: _refresh_if_open())
	QuestManager.quest_completed.connect(func(_id: String) -> void: _refresh_if_open())
	GameState.rewards_changed.connect(func(_g: int, _x: int) -> void: _refresh_if_open())
	GameState.state_loaded.connect(_refresh_if_open)


func _unhandled_input(event: InputEvent) -> void:
	if GameState.is_paused or GameState.in_dialogue:
		return
	if event.is_action_pressed("quest_log"):
		toggle()
		get_viewport().set_input_as_handled()


func toggle() -> void:
	if _overlay.visible:
		close()
	else:
		open()


func open() -> void:
	_refresh()
	_overlay.visible = true
	_close_btn.grab_focus()


func close() -> void:
	_overlay.visible = false


func _refresh_if_open() -> void:
	if _overlay.visible:
		_refresh()


func _refresh() -> void:
	_stats_label.text = "Gold: %d   |   XP: %d   |   Items: %d   |   Completed Quests: %d" % [
		GameState.gold,
		GameState.xp,
		GameState.collected_items.size(),
		QuestManager.completed_quests.size(),
	]

	for child in _quest_list.get_children():
		child.queue_free()

	if QuestManager.active_quests.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = "No active quests. Speak with villagers (like Mayor Aldric or Pip) to accept quests."
		empty_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_quest_list.add_child(empty_lbl)
	else:
		var active_hdr := Label.new()
		active_hdr.text = "ACTIVE QUESTS"
		active_hdr.add_theme_color_override("font_color", Color(0.95, 0.85, 0.52))
		_quest_list.add_child(active_hdr)

		for qid in QuestManager.active_quests.keys():
			var q: Dictionary = QuestManager.active_quests[qid]
			_add_quest_card(q, false)

	if not QuestManager.completed_quests.is_empty():
		var done_hdr := Label.new()
		done_hdr.text = "COMPLETED QUESTS"
		done_hdr.add_theme_color_override("font_color", Color(0.56, 0.84, 0.58))
		_quest_list.add_child(done_hdr)

		for qid in QuestManager.completed_quests:
			if QuestManager.quest_definitions.has(qid):
				_add_quest_card(QuestManager.quest_definitions[qid], true)


func _add_quest_card(q: Dictionary, is_completed: bool) -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)

	var title := Label.new()
	var suffix := " [DONE]" if is_completed else (" [READY TO TURN IN]" if bool(q.get("ready_to_turn_in", false)) else "")
	title.text = "• %s%s" % [str(q.get("title", "")), suffix]
	title.add_theme_color_override("font_color", Color(0.96, 0.94, 0.88))
	box.add_child(title)

	var desc := Label.new()
	desc.text = str(q.get("description", ""))
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_size_override("font_size", 13)
	desc.add_theme_color_override("font_color", Color(0.78, 0.82, 0.78))
	box.add_child(desc)

	if not is_completed:
		for obj_var in q.get("objectives", []):
			var obj: Dictionary = obj_var
			var mark := "[x]" if bool(obj.get("completed", false)) else "[ ]"
			var obj_lbl := Label.new()
			obj_lbl.text = "   %s %s (%d/%d)" % [
				mark,
				str(obj.get("description", "")),
				int(obj.get("current", 0)),
				int(obj.get("required", 1)),
			]
			obj_lbl.add_theme_font_size_override("font_size", 13)
			box.add_child(obj_lbl)

	_quest_list.add_child(box)
