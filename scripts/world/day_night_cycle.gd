extends Node
class_name DayNightCycle
## Lightweight Compatibility-Renderer day/night lighting driver.
## Tuned so ground/roads retain rich contrast without blowing out to white.

@export var sun_light_path: NodePath = NodePath("../SunLight")
@export var world_env_path: NodePath = NodePath("../WorldEnvironment")

var _sun: DirectionalLight3D = null
var _env: Environment = null
var _sky_mat: ProceduralSkyMaterial = null


func _ready() -> void:
	_sun = get_node_or_null(sun_light_path) as DirectionalLight3D
	var world_env := get_node_or_null(world_env_path) as WorldEnvironment
	if world_env != null:
		_env = world_env.environment
		if _env != null and _env.sky != null:
			_sky_mat = _env.sky.sky_material as ProceduralSkyMaterial

	TimeManager.time_progressed.connect(_apply_lighting)
	_apply_lighting(TimeManager.get_normalized_time())


func _apply_lighting(t: float) -> void:
	# t: 0.0 = 00:00, 0.25 = 06:00 (sunrise), 0.5 = 12:00 (noon), 0.75 = 18:00 (sunset)
	var sun_height := sin((t - 0.25) * TAU) # -1 at midnight, +1 at noon
	var daylight := clampf((sun_height + 0.15) / 1.15, 0.0, 1.0)
	var twilight := clampf(1.0 - absf(sun_height) * 3.5, 0.0, 1.0)

	if _sun != null:
		var pitch_deg := lerpf(-26.0, -64.0, daylight) if sun_height >= -0.05 else -38.0
		var yaw_deg := lerpf(-60.0, 60.0, t)
		_sun.rotation_degrees = Vector3(pitch_deg, yaw_deg, 0.0)

		var day_color := Color(1.0, 0.95, 0.87)
		var twilight_color := Color(0.96, 0.64, 0.42)
		var night_color := Color(0.45, 0.56, 0.8)

		var target_color := night_color.lerp(day_color, daylight)
		target_color = target_color.lerp(twilight_color, twilight * 0.65)
		_sun.light_color = target_color
		_sun.light_energy = lerpf(0.24, 0.92, daylight)

	if _env != null:
		var night_ambient := Color(0.22, 0.27, 0.42)
		var day_ambient := Color(0.56, 0.62, 0.58)
		_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		_env.ambient_light_color = night_ambient.lerp(day_ambient, daylight)
		_env.ambient_light_energy = lerpf(0.24, 0.34, daylight)
		_env.fog_light_color = Color(0.18, 0.22, 0.34).lerp(Color(0.68, 0.77, 0.78), daylight).lerp(Color(0.84, 0.62, 0.48), twilight * 0.4)

	if _sky_mat != null:
		var sky_top := Color(0.05, 0.08, 0.18).lerp(Color(0.32, 0.54, 0.8), daylight)
		var sky_horizon := Color(0.14, 0.17, 0.28).lerp(Color(0.68, 0.78, 0.84), daylight).lerp(Color(0.9, 0.56, 0.38), twilight * 0.55)
		_sky_mat.sky_top_color = sky_top
		_sky_mat.sky_horizon_color = sky_horizon
		_sky_mat.ground_horizon_color = sky_horizon.darkened(0.22)
