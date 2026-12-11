extends CanvasLayer
class_name TransitionOverlay
## Smooth fade-out / fade-in overlay with destination title and threaded load progress bar.

@export var fade_duration: float = 0.22

@onready var _fade_rect: ColorRect = $FadeRect
@onready var _status_box: VBoxContainer = $FadeRect/CenterContainer/StatusBox
@onready var _title_label: Label = $FadeRect/CenterContainer/StatusBox/TitleLabel
@onready var _progress_bar: ProgressBar = $FadeRect/CenterContainer/StatusBox/ProgressBar


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fade_rect.visible = false
	_fade_rect.color = Color(0.03, 0.04, 0.04, 0.0)
	_status_box.visible = false


func fade_out(title_text: String) -> void:
	_title_label.text = title_text
	_progress_bar.value = 0.0
	_status_box.visible = true
	_fade_rect.visible = true

	var tween := create_tween()
	tween.tween_property(_fade_rect, "color:a", 1.0, fade_duration)
	await tween.finished


func set_progress(progress: float) -> void:
	_progress_bar.value = clampf(progress, 0.0, 1.0) * 100.0


func fade_in() -> void:
	_status_box.visible = false
	var tween := create_tween()
	tween.tween_property(_fade_rect, "color:a", 0.0, fade_duration)
	await tween.finished
	_fade_rect.visible = false
