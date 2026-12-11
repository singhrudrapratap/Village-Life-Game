extends Node
## Manages the 24-minute full in-game day/night cycle (1 real second = 1 game minute).
## Emits minute, hour, and day signals for lighting and future NPC schedules.

signal minute_changed(hour: int, minute: int, time_str: String)
signal hour_changed(hour: int, time_str: String)
signal day_changed(day: int)
signal time_progressed(normalized_day_time: float)

const MINUTES_PER_DAY: float = 1440.0
const GAME_MINUTES_PER_REAL_SECOND: float = 1.0 # 1440 real sec (24 min) = 24h in-game

@export var time_scale: float = 1.0
@export var starting_hour: int = 8
@export var starting_minute: int = 0

var current_day: int = 1
var total_minutes: float = 480.0
var _last_minute: int = -1
var _last_hour: int = -1


func _ready() -> void:
	total_minutes = float(starting_hour * 60 + starting_minute)
	_last_hour = get_hour()
	_last_minute = get_minute()


func _process(delta: float) -> void:
	if get_tree().paused:
		return
	advance_minutes(delta * GAME_MINUTES_PER_REAL_SECOND * time_scale)


func advance_minutes(minutes: float) -> void:
	if minutes <= 0.0:
		return
	total_minutes += minutes
	while total_minutes >= MINUTES_PER_DAY:
		total_minutes -= MINUTES_PER_DAY
		current_day += 1
		day_changed.emit(current_day)

	var h := get_hour()
	var m := get_minute()
	var formatted := get_formatted_time()

	if m != _last_minute:
		_last_minute = m
		minute_changed.emit(h, m, formatted)
	if h != _last_hour:
		_last_hour = h
		hour_changed.emit(h, formatted)

	time_progressed.emit(get_normalized_time())


func set_time(day: int, hour: int, minute: int) -> void:
	current_day = maxi(1, day)
	total_minutes = clampf(float(hour * 60 + minute), 0.0, MINUTES_PER_DAY - 0.01)
	_last_hour = get_hour()
	_last_minute = get_minute()
	minute_changed.emit(_last_hour, _last_minute, get_formatted_time())
	hour_changed.emit(_last_hour, get_formatted_time())
	time_progressed.emit(get_normalized_time())


func get_normalized_time() -> float:
	return total_minutes / MINUTES_PER_DAY


func get_hour() -> int:
	return int(floor(total_minutes / 60.0)) % 24


func get_minute() -> int:
	return int(floor(total_minutes)) % 60


func get_formatted_time() -> String:
	return "%02d:%02d" % [get_hour(), get_minute()]


func get_day_period() -> String:
	var h := get_hour()
	if h >= 5 and h < 7:
		return "Dawn"
	if h >= 7 and h < 12:
		return "Morning"
	if h >= 12 and h < 17:
		return "Afternoon"
	if h >= 17 and h < 20:
		return "Evening"
	return "Night"


func get_save_data() -> Dictionary:
	return {
		"day": current_day,
		"total_minutes": total_minutes,
	}


func load_save_data(data: Dictionary) -> void:
	if data.is_empty():
		return
	current_day = int(data.get("day", 1))
	total_minutes = clampf(float(data.get("total_minutes", 480.0)), 0.0, MINUTES_PER_DAY - 0.01)
	_last_hour = get_hour()
	_last_minute = get_minute()
	minute_changed.emit(_last_hour, _last_minute, get_formatted_time())
	hour_changed.emit(_last_hour, get_formatted_time())
	day_changed.emit(current_day)
	time_progressed.emit(get_normalized_time())
