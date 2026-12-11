extends CanvasLayer
class_name FullMapUI
## Expandable Full Region Map toggled with N key or clicking the Mini-Map button.

@onready var _overlay: Control = $Overlay
@onready var _title_label: Label = $Overlay/CenterContainer/Panel/VBox/Header/TitleLabel
@onready var _map_canvas: MiniMapCanvas = $Overlay/CenterContainer/Panel/VBox/MapFrame/FullMapCanvas
@onready var _travel_btn: Button = $Overlay/CenterContainer/Panel/VBox/Footer/OpenTravelBtn
@onready var _close_btn: Button = $Overlay/CenterContainer/Panel/VBox/Footer/CloseBtn


func _ready() -> void:
	_overlay.visible = false
	_close_btn.pressed.connect(close)
	_travel_btn.pressed.connect(_on_open_travel_pressed)
	GameState.location_changed.connect(func(_id: String, _name: String) -> void: _update_title())


func _unhandled_input(event: InputEvent) -> void:
	if GameState.is_paused or GameState.in_dialogue or TeleportManager.is_traveling:
		return
	if event.is_action_pressed("toggle_full_map"):
		toggle()
		get_viewport().set_input_as_handled()
	elif _overlay.visible and event.is_action_pressed("pause"):
		close()
		get_viewport().set_input_as_handled()


func toggle() -> void:
	if _overlay.visible:
		close()
	else:
		open()


func open() -> void:
	_update_title()
	if _map_canvas != null:
		_map_canvas.refresh_static_cache()
	_overlay.visible = true
	_close_btn.grab_focus()


func close() -> void:
	_overlay.visible = false


func _update_title() -> void:
	if _title_label != null:
		_title_label.text = "World & Region Map — %s" % GameState.current_location_name


func _on_open_travel_pressed() -> void:
	close()
	TeleportManager.open_travel_menu()
