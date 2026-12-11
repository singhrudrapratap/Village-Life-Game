extends CanvasLayer
class_name TeleportMenuUI
## Waystone / Map (M key) Travel Menu showing Village, Forest, Mountain, and Lake destinations.

@onready var _overlay: Control = $Overlay
@onready var _current_label: Label = $Overlay/CenterContainer/Panel/VBox/CurrentLabel
@onready var _list_box: VBoxContainer = $Overlay/CenterContainer/Panel/VBox/DestinationList
@onready var _close_btn: Button = $Overlay/CenterContainer/Panel/VBox/CloseButton


func _ready() -> void:
	_overlay.visible = false
	_close_btn.pressed.connect(close)
	TeleportManager.travel_menu_requested.connect(open)


func _unhandled_input(event: InputEvent) -> void:
	if GameState.is_paused or GameState.in_dialogue or TeleportManager.is_traveling:
		return
	if event.is_action_pressed("map"):
		if _overlay.visible:
			close()
		else:
			open()
		get_viewport().set_input_as_handled()
	elif _overlay.visible and event.is_action_pressed("pause"):
		close()
		get_viewport().set_input_as_handled()


func open() -> void:
	if TeleportManager.is_traveling:
		return
	_rebuild_list()
	_overlay.visible = true
	GameState.set_in_travel_menu(true)
	_close_btn.grab_focus()


func close() -> void:
	_overlay.visible = false
	GameState.set_in_travel_menu(false)


func _rebuild_list() -> void:
	_current_label.text = "Current Location: %s" % GameState.current_location_name

	for child in _list_box.get_children():
		child.queue_free()

	for dest in TeleportManager.get_destinations():
		var loc_id := str(dest["id"])
		var loc_name := str(dest["name"])
		var desc := str(dest["description"])
		var is_here := (loc_id == GameState.current_location_id)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)

		var info_col := VBoxContainer.new()
		info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_col.add_theme_constant_override("separation", 2)

		var name_lbl := Label.new()
		name_lbl.text = "%s%s" % [loc_name, " (Current)" if is_here else ""]
		name_lbl.add_theme_font_size_override("font_size", 16)
		name_lbl.add_theme_color_override("font_color", Color(0.96, 0.9, 0.65) if not is_here else Color(0.62, 0.86, 0.65))
		info_col.add_child(name_lbl)

		var desc_lbl := Label.new()
		desc_lbl.text = desc
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.add_theme_font_size_override("font_size", 12)
		desc_lbl.add_theme_color_override("font_color", Color(0.8, 0.84, 0.8))
		info_col.add_child(desc_lbl)

		row.add_child(info_col)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(110, 40)
		btn.text = "Here" if is_here else "Travel"
		btn.disabled = is_here
		var target_id := loc_id
		btn.pressed.connect(func() -> void: _on_travel_selected(target_id))
		row.add_child(btn)

		_list_box.add_child(row)


func _on_travel_selected(location_id: String) -> void:
	close()
	TeleportManager.travel_to(location_id)
