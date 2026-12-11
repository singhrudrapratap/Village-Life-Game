extends CanvasLayer
class_name DialogueUI
## Displays NPC speaker name, role, typewriter dialogue text with voice blips, and choice buttons.

@export var chars_per_second: float = 48.0

@onready var _panel: PanelContainer = $BottomContainer/Panel
@onready var _name_label: Label = $BottomContainer/Panel/VBox/Header/SpeakerLabel
@onready var _role_label: Label = $BottomContainer/Panel/VBox/Header/RoleLabel
@onready var _body_label: Label = $BottomContainer/Panel/VBox/BodyLabel
@onready var _choices_box: VBoxContainer = $BottomContainer/Panel/VBox/ChoicesBox

var _full_text: String = ""
var _visible_chars: float = 0.0
var _typing: bool = false
var _voice_profile: String = "adult_male"
var _last_blip_char: int = -1


func _ready() -> void:
	_panel.visible = false
	DialogueManager.dialogue_opened.connect(_on_dialogue_opened)
	DialogueManager.node_displayed.connect(_on_node_displayed)
	DialogueManager.dialogue_closed.connect(_on_dialogue_closed)


func _process(delta: float) -> void:
	if not _typing:
		return

	_visible_chars += chars_per_second * delta
	var int_chars := mini(_full_text.length(), int(floor(_visible_chars)))
	_body_label.visible_characters = int_chars

	if int_chars - _last_blip_char >= 3 and int_chars < _full_text.length():
		var ch := _full_text[int_chars]
		if ch != " " and ch != "." and ch != ",":
			AudioManager.play_voice_blip(_voice_profile, 58)
			_last_blip_char = int_chars

	if int_chars >= _full_text.length():
		_finish_typing()


func _unhandled_input(event: InputEvent) -> void:
	if not _panel.visible:
		return

	if event.is_action_pressed("pause"):
		DialogueManager.end_dialogue()
		get_viewport().set_input_as_handled()
		return

	if _typing and (event.is_action_pressed("interact") or event.is_action_pressed("ui_accept")):
		_finish_typing()
		get_viewport().set_input_as_handled()
		return

	# Number keys 1..4 select dialogue choices quickly.
	if not _typing and event is InputEventKey and event.pressed and not event.echo:
		var key_ev := event as InputEventKey
		var idx := -1
		if key_ev.keycode >= KEY_1 and key_ev.keycode <= KEY_4:
			idx = key_ev.keycode - KEY_1
		if idx >= 0 and idx < _choices_box.get_child_count():
			DialogueManager.choose_option(idx)
			get_viewport().set_input_as_handled()


func _on_dialogue_opened(npc_name: String, role_text: String, voice_profile: String) -> void:
	_voice_profile = voice_profile
	_name_label.text = npc_name
	_role_label.text = role_text
	_panel.visible = true


func _on_node_displayed(speaker_name: String, text: String, voice_profile: String, choices: Array) -> void:
	_name_label.text = speaker_name
	_voice_profile = voice_profile
	_full_text = text
	_body_label.text = text
	_body_label.visible_characters = 0
	_visible_chars = 0.0
	_last_blip_char = -1
	_typing = true

	_rebuild_choices(choices)
	_set_choices_visible(false)


func _on_dialogue_closed() -> void:
	_typing = false
	_panel.visible = false
	_clear_choices()


func _finish_typing() -> void:
	_typing = false
	_body_label.visible_characters = -1
	_set_choices_visible(true)
	if _choices_box.get_child_count() > 0:
		var first_btn := _choices_box.get_child(0) as Button
		if first_btn != null:
			first_btn.grab_focus()


func _rebuild_choices(choices: Array) -> void:
	_clear_choices()
	for i in range(choices.size()):
		var choice: Dictionary = choices[i]
		var btn := Button.new()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(0, 34)
		btn.text = "%d. %s" % [i + 1, str(choice.get("text", "Continue"))]
		var choice_idx := i
		btn.pressed.connect(func() -> void: DialogueManager.choose_option(choice_idx))
		_choices_box.add_child(btn)


func _set_choices_visible(show_choices: bool) -> void:
	_choices_box.visible = show_choices


func _clear_choices() -> void:
	for child in _choices_box.get_children():
		child.queue_free()
