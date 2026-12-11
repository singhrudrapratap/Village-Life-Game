extends Node3D
class_name VillageFoliage
## Populates grass tufts, shrubs, wildflowers, and pebbles using MultiMeshInstance3D
## so hundreds of environmental details render in just 4 draw calls on Intel HD 4600.

@export var grass_count: int = 180
@export var shrub_count: int = 44
@export var flower_count: int = 70
@export var rock_count: int = 56
@export var scatter_half_extent: float = 35.5
@export var deterministic_seed: int = 20261211
@export var use_village_exclusions: bool = true
@export var extra_exclusions: Array[Rect2] = []

# Exclusion rectangles (x_min, z_min, x_max, z_max) for roads, square, and buildings.
var _exclusions: Array[Rect2] = [
	Rect2(-3.2, -37.0, 6.4, 74.0),   # Main North-South Road
	Rect2(-37.0, -4.8, 74.0, 5.6),   # Cross Road East-West
	Rect2(-8.6, -10.6, 17.2, 17.2),  # Central Town Square
	Rect2(-6.5, -21.5, 13.0, 11.0),  # Town Hall + Forecourt
	Rect2(6.5, -1.0, 18.0, 9.5),     # Market Plaza
	Rect2(-33.5, -14.5, 27.5, 9.0),  # NW Shops & Houses
	Rect2(6.5, -14.5, 27.5, 9.0),    # NE Shops & Houses
	Rect2(-16.0, 0.0, 9.5, 6.5),     # Blacksmith Forge
	Rect2(18.0, 5.0, 9.5, 8.0),      # Apothecary Shop
	Rect2(-26.0, 4.5, 21.5, 23.0),   # SW Residential
	Rect2(5.5, 9.0, 23.0, 16.0),     # SE Residential & Farmstead
	Rect2(-3.5, -32.5, 7.0, 6.0),    # Travel Waystone Plaza
]


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = deterministic_seed

	_spawn_grass(rng)
	_spawn_shrubs(rng)
	_spawn_flowers(rng)
	_spawn_rocks(rng)


func _spawn_grass(rng: RandomNumberGenerator) -> void:
	var mesh := PrismMesh.new()
	mesh.left_to_right = 0.5
	mesh.size = Vector3(0.32, 0.42, 0.14)

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.24, 0.44, 0.19)
	mat.roughness = 0.92
	mesh.material = mat

	_create_multimesh_batch("GrassTufts", mesh, grass_count, rng, 0.75, 1.35, 0.18, true)


func _spawn_shrubs(rng: RandomNumberGenerator) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 0.52
	mesh.height = 0.72
	mesh.radial_segments = 7
	mesh.rings = 4

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.2, 0.39, 0.18)
	mat.roughness = 0.9
	mesh.material = mat

	_create_multimesh_batch("ShrubClusters", mesh, shrub_count, rng, 0.75, 1.35, 0.25, false)


func _spawn_flowers(rng: RandomNumberGenerator) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.14
	mesh.bottom_radius = 0.06
	mesh.height = 0.22
	mesh.radial_segments = 6

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.92, 0.78, 0.28)
	mat.roughness = 0.85
	mesh.material = mat

	_create_multimesh_batch("Wildflowers", mesh, flower_count, rng, 0.7, 1.25, 0.1, false)


func _spawn_rocks(rng: RandomNumberGenerator) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 0.3
	mesh.height = 0.34
	mesh.radial_segments = 6
	mesh.rings = 3

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.46, 0.45, 0.43)
	mat.roughness = 0.94
	mesh.material = mat

	_create_multimesh_batch("StonePebbles", mesh, rock_count, rng, 0.65, 1.5, 0.08, false)


func _create_multimesh_batch(
	node_name: String,
	mesh: Mesh,
	count: int,
	rng: RandomNumberGenerator,
	scale_min: float,
	scale_max: float,
	y_offset: float,
	tilt_random: bool
) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = count

	var placed := 0
	var attempts := 0
	while placed < count and attempts < count * 12:
		attempts += 1
		var px := rng.randf_range(-scatter_half_extent, scatter_half_extent)
		var pz := rng.randf_range(-scatter_half_extent, scatter_half_extent)
		if _is_excluded(px, pz):
			continue

		var s := rng.randf_range(scale_min, scale_max)
		var basis := Basis.from_euler(Vector3(
			rng.randf_range(-0.12, 0.12) if tilt_random else 0.0,
			rng.randf_range(0.0, TAU),
			rng.randf_range(-0.12, 0.12) if tilt_random else 0.0
		)).scaled(Vector3(s, s, s))
		mm.set_instance_transform(placed, Transform3D(basis, Vector3(px, y_offset * s, pz)))
		placed += 1

	mm.visible_instance_count = placed

	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.visibility_range_end = 55.0
	add_child(mmi)


func _is_excluded(x: float, z: float) -> bool:
	var pt := Vector2(x, z)
	if use_village_exclusions:
		for rect in _exclusions:
			if rect.has_point(pt):
				return true
	for rect in extra_exclusions:
		if rect.has_point(pt):
			return true
	return false
