extends CanvasLayer
class_name PauseMenu
## Pause overlay triggered with Escape. Uses PROCESS_MODE_ALWAYS so it stays responsive while paused.

@onready var _root_panel: Control = $Overlay
@onready var _resume_btn: Button = $Overlay/CenterContainer/Panel/VBox/ResumeButton
@onready var _reset_btn: Button = $Overlay/CenterContainer/Panel/VBox/ResetButton
@onready var _quit_btn: Button = $Overlay/CenterContainer/Panel/VBox/QuitButton

signal reset_player_requested


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root_panel.visible = false
	_resume_btn.pressed.connect(_on_resume_pressed)
	_reset_btn.pressed.connect(_on_reset_pressed)
	_quit_btn.pressed.connect(_on_quit_pressed)
	GameState.pause_toggled.connect(_on_pause_toggled)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		GameState.toggle_pause()
		get_viewport().set_input_as_handled()


func _on_pause_toggled(paused: bool) -> void:
	_root_panel.visible = paused
	if paused:
		_resume_btn.grab_focus()


func _on_resume_pressed() -> void:
	GameState.set_paused(false)


func _on_reset_pressed() -> void:
	GameState.set_paused(false)
	reset_player_requested.emit()


func _on_quit_pressed() -> void:
	GameState.set_paused(false)
	get_tree().quit()
