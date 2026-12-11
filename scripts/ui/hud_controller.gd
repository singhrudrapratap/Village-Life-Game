extends CanvasLayer
class_name HUDController
## Displays location header, in-game clock, stamina bar, controls hint, context prompt, and toasts.

@onready var _location_label: Label = $MarginContainer/TopLeftBox/LocationLabel
@onready var _explored_label: Label = $MarginContainer/TopLeftBox/ExploredLabel
@onready var _rewards_label: Label = $MarginContainer/TopLeftBox/RewardsLabel
@onready var _quest_title_label: Label = $MarginContainer/TopLeftBox/QuestTrackerPanel/QuestVBox/QuestTitleLabel
@onready var _quest_obj_label: Label = $MarginContainer/TopLeftBox/QuestTrackerPanel/QuestVBox/QuestObjLabel
@onready var _clock_label: Label = $MarginContainer/TopRightBox/ClockPanel/ClockLabel
@onready var _mini_map: MiniMapCanvas = $MarginContainer/TopRightBox/MiniMapPanel/LiveMiniMap
@onready var _map_btn: Button = $MarginContainer/TopRightBox/QuickButtons/MapBtn
@onready var _travel_btn: Button = $MarginContainer/TopRightBox/QuickButtons/TravelBtn
@onready var _quests_btn: Button = $MarginContainer/TopRightBox/QuickButtons/QuestsBtn
@onready var _stamina_bar: ProgressBar = $BottomRight/StaminaPanel/StaminaVBox/StaminaBar
@onready var _stamina_label: Label = $BottomRight/StaminaPanel/StaminaVBox/StaminaLabel
@onready var _prompt_panel: PanelContainer = $BottomCenter/PromptPanel
@onready var _prompt_label: Label = $BottomCenter/PromptPanel/PromptLabel
@onready var _toast_panel: PanelContainer = $ToastAnchor/ToastPanel
@onready var _toast_title: Label = $ToastAnchor/ToastPanel/ToastVBox/ToastTitle
@onready var _toast_body: Label = $ToastAnchor/ToastPanel/ToastVBox/ToastBody

var _toast_timer: float = 0.0


func _ready() -> void:
	_prompt_panel.visible = false
	_toast_panel.visible = false

	GameState.interaction_prompt_changed.connect(_on_interaction_prompt_changed)
	GameState.notification_requested.connect(_on_notification_requested)
	GameState.location_changed.connect(_on_location_changed)
	GameState.stamina_changed.connect(_on_stamina_changed)
	GameState.rewards_changed.connect(_on_rewards_changed)
	GameState.state_loaded.connect(_on_state_loaded)
	QuestManager.quest_started.connect(func(_id: String) -> void: _update_quest_tracker())
	QuestManager.quest_updated.connect(func(_id: String) -> void: _update_quest_tracker())
	QuestManager.quest_ready_to_turn_in.connect(func(_id: String) -> void: _update_quest_tracker())
	QuestManager.quest_completed.connect(func(_id: String) -> void: _update_quest_tracker())
	QuestManager.tracked_quest_changed.connect(func(_id: String) -> void: _update_quest_tracker())
	TimeManager.minute_changed.connect(_on_time_changed)
	TimeManager.day_changed.connect(_on_day_changed)

	if _map_btn != null:
		_map_btn.pressed.connect(_on_map_btn_pressed)
	if _travel_btn != null:
		_travel_btn.pressed.connect(func() -> void: TeleportManager.open_travel_menu())
	if _quests_btn != null:
		_quests_btn.pressed.connect(_on_quests_btn_pressed)

	_update_location_label(GameState.current_location_name)
	_update_explored_label()
	_update_rewards_label()
	_update_quest_tracker()
	_update_clock_label()
	_on_stamina_changed(GameState.player_stamina, GameState.player_max_stamina, GameState.player_exhausted)


func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			_toast_panel.visible = false


func _on_interaction_prompt_changed(prompt_text: String) -> void:
	if prompt_text.is_empty():
		_prompt_panel.visible = false
	else:
		_prompt_label.text = prompt_text
		_prompt_panel.visible = true


func _on_notification_requested(title: String, body: String) -> void:
	_toast_title.text = title
	_toast_body.text = body
	_toast_panel.visible = true
	_toast_timer = 4.5
	_update_explored_label()


func _on_location_changed(_location_id: String, location_name: String) -> void:
	_update_location_label(location_name)


func _on_time_changed(_hour: int, _minute: int, _time_str: String) -> void:
	_update_clock_label()


func _on_day_changed(_day: int) -> void:
	_update_clock_label()


func _on_stamina_changed(current: float, max_value: float, is_exhausted: bool) -> void:
	if _stamina_bar != null:
		_stamina_bar.max_value = max_value
		_stamina_bar.value = current
		_stamina_bar.modulate = Color(0.95, 0.45, 0.35) if is_exhausted else Color(0.55, 0.88, 0.56)
	if _stamina_label != null:
		_stamina_label.text = "Resting..." if is_exhausted else "Stamina"


func _update_location_label(location_name: String) -> void:
	_location_label.text = location_name


func _update_explored_label() -> void:
	var count := GameState.inspected_interactables.size()
	_explored_label.text = "Landmarks Inspected: %d" % count


func _on_rewards_changed(_gold: int, _xp: int) -> void:
	_update_rewards_label()


func _on_state_loaded() -> void:
	_update_explored_label()
	_update_rewards_label()
	_update_quest_tracker()


func _update_rewards_label() -> void:
	if _rewards_label != null:
		_rewards_label.text = "Gold: %d   |   XP: %d" % [GameState.gold, GameState.xp]


func _update_quest_tracker() -> void:
	if _quest_title_label == null or _quest_obj_label == null:
		return
	var q: Dictionary = QuestManager.get_tracked_quest()
	if q.is_empty():
		_quest_title_label.text = "Quest Tracker (Press Q)"
		_quest_obj_label.text = "Speak with villagers (e.g. Mayor Aldric) to begin."
		return

	_quest_title_label.text = "Quest: %s" % str(q.get("title", ""))
	if bool(q.get("ready_to_turn_in", false)):
		_quest_obj_label.text = "Return to quest giver to claim rewards!"
		return

	var lines: Array[String] = []
	for obj_var in q.get("objectives", []):
		var obj: Dictionary = obj_var
		var mark := "[x]" if bool(obj.get("completed", false)) else "[ ]"
		lines.append("%s %s (%d/%d)" % [mark, str(obj.get("description", "")), int(obj.get("current", 0)), int(obj.get("required", 1))])
	_quest_obj_label.text = "\n".join(lines)


func _update_clock_label() -> void:
	if _clock_label != null:
		_clock_label.text = "Day %d  |  %s (%s)" % [
			TimeManager.current_day,
			TimeManager.get_formatted_time(),
			TimeManager.get_day_period()
		]


func get_mini_map() -> MiniMapCanvas:
	return _mini_map


func _on_map_btn_pressed() -> void:
	var full_map := get_parent().get_node_or_null("FullMapUI")
	if full_map != null and full_map.has_method("toggle"):
		full_map.call("toggle")


func _on_quests_btn_pressed() -> void:
	var qlog := get_parent().get_node_or_null("QuestLogUI")
	if qlog != null and qlog.has_method("toggle"):
		qlog.call("toggle")
