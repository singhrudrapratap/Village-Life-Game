extends CanvasLayer
class_name TeleportMenuUI
## Waystone / Map (M key) Travel Menu displaying attractive preview cards for
## Village, Forest, Mountain, and Lake destinations.

@onready var _overlay: Control = $Overlay
@onready var _current_label: Label = $Overlay/CenterContainer/Panel/VBox/CurrentLabel
@onready var _list_box: VBoxContainer = $Overlay/CenterContainer/Panel/VBox/ScrollContainer/DestinationList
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
	_current_label.text = "Current Location: %s   (Inventory, Gold, XP & Quests Preserved)" % GameState.current_location_name

	for child in _list_box.get_children():
		child.queue_free()

	for dest in TeleportManager.get_destinations():
		var loc_id := str(dest["id"])
		var loc_name := str(dest["name"])
		var biome_tag := str(dest.get("biome_tag", "REGION"))
		var preview_col: Color = dest.get("preview_color", Color(0.25, 0.35, 0.4))
		var accent_col: Color = dest.get("accent_color", Color(0.85, 0.9, 0.85))
		var desc := str(dest["description"])
		var is_here := (loc_id == GameState.current_location_id)

		var card := PanelContainer.new()
		var card_style := StyleBoxFlat.new()
		card_style.bg_color = Color(0.13, 0.16, 0.17, 0.95) if not is_here else Color(0.14, 0.2, 0.16, 0.95)
		card_style.border_width_left = 1
		card_style.border_width_top = 1
		card_style.border_width_right = 1
		card_style.border_width_bottom = 1
		card_style.border_color = accent_col * Color(1, 1, 1, 0.55)
		card_style.corner_radius_top_left = 8
		card_style.corner_radius_top_right = 8
		card_style.corner_radius_bottom_left = 8
		card_style.corner_radius_bottom_right = 8
		card_style.content_margin_left = 10
		card_style.content_margin_top = 10
		card_style.content_margin_right = 12
		card_style.content_margin_bottom = 10
		card.add_theme_stylebox_override("panel", card_style)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)

		# Stylized Biome Preview Panel
		var preview_panel := PanelContainer.new()
		preview_panel.custom_minimum_size = Vector2(96, 62)
		var prev_style := StyleBoxFlat.new()
		prev_style.bg_color = preview_col
		prev_style.border_width_left = 2
		prev_style.border_width_top = 2
		prev_style.border_width_right = 2
		prev_style.border_width_bottom = 2
		prev_style.border_color = accent_col
		prev_style.corner_radius_top_left = 6
		prev_style.corner_radius_top_right = 6
		prev_style.corner_radius_bottom_left = 6
		prev_style.corner_radius_bottom_right = 6
		preview_panel.add_theme_stylebox_override("panel", prev_style)

		var badge_lbl := Label.new()
		badge_lbl.text = biome_tag
		badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		badge_lbl.add_theme_font_size_override("font_size", 11)
		badge_lbl.add_theme_color_override("font_color", Color(0.98, 0.98, 0.96))
		preview_panel.add_child(badge_lbl)
		row.add_child(preview_panel)

		var info_col := VBoxContainer.new()
		info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_col.add_theme_constant_override("separation", 3)

		var name_lbl := Label.new()
		name_lbl.text = "%s%s" % [loc_name, "  [Current]" if is_here else ""]
		name_lbl.add_theme_font_size_override("font_size", 16)
		name_lbl.add_theme_color_override("font_color", accent_col)
		info_col.add_child(name_lbl)

		var desc_lbl := Label.new()
		desc_lbl.text = desc
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.add_theme_font_size_override("font_size", 12)
		desc_lbl.add_theme_color_override("font_color", Color(0.84, 0.87, 0.85))
		info_col.add_child(desc_lbl)

		row.add_child(info_col)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(110, 42)
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		btn.text = "Here" if is_here else "Travel"
		btn.disabled = is_here
		var target_id := loc_id
		btn.pressed.connect(func() -> void: _on_travel_selected(target_id))
		row.add_child(btn)

		card.add_child(row)
		_list_box.add_child(card)


func _on_travel_selected(location_id: String) -> void:
	close()
	TeleportManager.travel_to(location_id)
