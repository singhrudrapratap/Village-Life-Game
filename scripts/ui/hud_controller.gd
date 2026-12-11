extends CanvasLayer
class_name HUDController
## Displays location header, in-game clock, stamina bar, controls hint, context prompt, and toasts.

@onready var _location_label: Label = $MarginContainer/TopLeftBox/LocationLabel
@onready var _explored_label: Label = $MarginContainer/TopLeftBox/ExploredLabel
@onready var _clock_label: Label = $MarginContainer/TopRightBox/ClockPanel/ClockLabel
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
	GameState.state_loaded.connect(_update_explored_label)
	TimeManager.minute_changed.connect(_on_time_changed)
	TimeManager.day_changed.connect(_on_day_changed)

	_update_location_label(GameState.current_location_name)
	_update_explored_label()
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


func _update_clock_label() -> void:
	if _clock_label != null:
		_clock_label.text = "Day %d  |  %s (%s)" % [
			TimeManager.current_day,
			TimeManager.get_formatted_time(),
			TimeManager.get_day_period()
		]
