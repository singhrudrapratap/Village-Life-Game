extends CanvasLayer
class_name PauseMenu
## Pause overlay triggered with Escape. Includes Resume, Save, Load, Reset Position, and Quit.

@onready var _root_panel: Control = $Overlay
@onready var _resume_btn: Button = $Overlay/CenterContainer/Panel/VBox/ResumeButton
@onready var _save_btn: Button = $Overlay/CenterContainer/Panel/VBox/SaveButton
@onready var _load_btn: Button = $Overlay/CenterContainer/Panel/VBox/LoadButton
@onready var _reset_btn: Button = $Overlay/CenterContainer/Panel/VBox/ResetButton
@onready var _quit_btn: Button = $Overlay/CenterContainer/Panel/VBox/QuitButton

signal reset_player_requested


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root_panel.visible = false
	_resume_btn.pressed.connect(_on_resume_pressed)
	_save_btn.pressed.connect(_on_save_pressed)
	_load_btn.pressed.connect(_on_load_pressed)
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
		_load_btn.disabled = not GameState.has_save()
		_resume_btn.grab_focus()


func _on_resume_pressed() -> void:
	GameState.set_paused(false)


func _on_save_pressed() -> void:
	var ok := GameState.save_game()
	_load_btn.disabled = not GameState.has_save()
	GameState.set_paused(false)
	if ok:
		GameState.show_notification("Progress Saved", "Position, stamina, time, and explored landmarks saved.")


func _on_load_pressed() -> void:
	var ok := GameState.load_game()
	GameState.set_paused(false)
	if ok:
		GameState.show_notification("Progress Loaded", "Restored saved explorer state.")


func _on_reset_pressed() -> void:
	GameState.set_paused(false)
	reset_player_requested.emit()


func _on_quit_pressed() -> void:
	GameState.set_paused(false)
	get_tree().quit()
