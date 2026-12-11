extends CanvasLayer
class_name HUDController
## Displays location header, controls hint, context interaction prompt, and notification toasts.

@onready var _location_label: Label = $MarginContainer/TopLeftBox/LocationLabel
@onready var _explored_label: Label = $MarginContainer/TopLeftBox/ExploredLabel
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

	_update_location_label(GameState.current_location_name)
	_update_explored_label()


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


func _update_location_label(location_name: String) -> void:
	_location_label.text = location_name


func _update_explored_label() -> void:
	var count := GameState.inspected_interactables.size()
	_explored_label.text = "Landmarks Inspected: %d" % count
