extends Control
class_name MiniMapCanvas
## Lightweight 2D live mini-map & expandable full-map renderer.
## Caches static geometry (roads, water, houses, shops, waystones) on region change
## and redraws live player position/direction and moving NPCs.

@export var is_full_map: bool = false

var _world_min: Vector2 = Vector2(-38.0, -38.0)
var _world_size: Vector2 = Vector2(76.0, 76.0)
var _roads: Array[Dictionary] = []
var _waters: Array[Dictionary] = []
var _houses: Array[Dictionary] = []
var _shops: Array[Dictionary] = []
var _waystones: Array[Dictionary] = []
var _landmarks: Array[Dictionary] = []
var _cached_world_id: int = 0
var _last_player_pos: Vector3 = Vector3.ZERO
var _last_player_yaw: float = 0.0
var _redraw_accum: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	GameState.location_changed.connect(func(_id: String, _name: String) -> void: call_deferred("refresh_static_cache"))
	call_deferred("refresh_static_cache")


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var player := GameState.get_player()
	var moved := false
	if player != null:
		if player.global_position.distance_squared_to(_last_player_pos) > 0.01 or absf(player.rotation.y - _last_player_yaw) > 0.02:
			_last_player_pos = player.global_position
			_last_player_yaw = player.rotation.y
			moved = true

	_redraw_accum += delta
	# Redraw immediately when player moves, or every 0.12s for walking NPCs.
	if moved or _redraw_accum >= 0.12:
		_redraw_accum = 0.0
		_ensure_world_cached()
		queue_redraw()


func refresh_static_cache() -> void:
	_roads.clear()
	_waters.clear()
	_houses.clear()
	_shops.clear()
	_waystones.clear()
	_landmarks.clear()

	var world_root := _find_active_world()
	if world_root == null:
		_cached_world_id = 0
		queue_redraw()
		return

	_cached_world_id = world_root.get_instance_id()
	_world_min = Vector2(-38.0, -38.0)
	_world_size = Vector2(76.0, 76.0)
	if world_root.has_meta("bounds"):
		var b_val: Variant = world_root.get_meta("bounds")
		if b_val is AABB:
			var aabb := b_val as AABB
			_world_min = Vector2(aabb.position.x - 4.0, aabb.position.z - 4.0)
			_world_size = Vector2(aabb.size.x + 8.0, aabb.size.z + 8.0)

	_scan_node(world_root)
	queue_redraw()


func _ensure_world_cached() -> void:
	var world_root := _find_active_world()
	var wid := world_root.get_instance_id() if world_root != null else 0
	if wid != _cached_world_id:
		refresh_static_cache()


func _find_active_world() -> Node3D:
	var main_node := get_tree().current_scene
	if main_node != null:
		var wc := main_node.get_node_or_null("WorldContainer")
		if wc != null and wc.get_child_count() > 0:
			return wc.get_child(0) as Node3D
	# Fallback for test trees where Main is added directly to root
	for child in get_tree().root.get_children():
		var wc := child.get_node_or_null("WorldContainer")
		if wc != null and wc.get_child_count() > 0:
			return wc.get_child(0) as Node3D
	return null


func _scan_node(node: Node) -> void:
	var nname := node.name

	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh is BoxMesh:
			var bsize := (mi.mesh as BoxMesh).size
			var pos := mi.global_position
			if nname.begins_with("Road") or nname.begins_with("Path") or nname.begins_with("Trail") or nname == "TownSquare" or nname == "SandyShore" or nname == "OverlookPad":
				_roads.append({"pos": Vector2(pos.x, pos.z), "size": Vector2(bsize.x, bsize.z), "is_square": nname == "TownSquare" or nname == "PathMarketPlaza"})
			elif nname == "WaterMesh":
				_waters.append({"pos": Vector2(pos.x, pos.z), "size": Vector2(bsize.x, bsize.z)})
		elif mi.mesh is CylinderMesh and nname == "PoolMesh":
			var cyl := mi.mesh as CylinderMesh
			var pos := mi.global_position
			_waters.append({"pos": Vector2(pos.x, pos.z), "size": Vector2(cyl.top_radius * 2.0, cyl.top_radius * 2.0)})

	if node is StaticBody3D:
		var sb := node as StaticBody3D
		var p := Vector2(sb.global_position.x, sb.global_position.z)
		if nname.begins_with("House"):
			_houses.append({"pos": p, "size": Vector2(5.6, 4.6)})
		elif nname.ends_with("Shop") or nname == "GeneralStore" or nname == "BlacksmithForge":
			_shops.append({"pos": p, "size": Vector2(6.6, 4.8), "label": nname})
		elif nname == "TownHall":
			_shops.append({"pos": p, "size": Vector2(8.8, 6.2), "label": "Town Hall"})
		elif nname.begins_with("MarketStall"):
			_shops.append({"pos": p, "size": Vector2(2.8, 1.8), "label": ""})
		elif nname == "VillageWell":
			_landmarks.append({"pos": p, "label": "Well", "color": Color(0.35, 0.72, 0.92)})

	if node is WaystoneInteract:
		var ws := node as WaystoneInteract
		_waystones.append({"pos": Vector2(ws.global_position.x, ws.global_position.z), "label": "Waystone"})
	elif node is Interactable and not (node is WaystoneInteract):
		var inter := node as Interactable
		if inter.interaction_category == "board":
			_landmarks.append({"pos": Vector2(inter.global_position.x, inter.global_position.z), "label": "Board", "color": Color(0.95, 0.85, 0.45)})

	for child in node.get_children():
		_scan_node(child)


func _world_to_map(world_xz: Vector2) -> Vector2:
	var map_rect := get_rect().size
	var pad := 14.0 if is_full_map else 8.0
	var inner := map_rect - Vector2(pad * 2.0, pad * 2.0)
	var nx := clampf((world_xz.x - _world_min.x) / maxf(1.0, _world_size.x), 0.0, 1.0)
	var nz := clampf((world_xz.y - _world_min.y) / maxf(1.0, _world_size.y), 0.0, 1.0)
	return Vector2(pad + nx * inner.x, pad + nz * inner.y)


func _world_size_to_map(world_sz: Vector2) -> Vector2:
	var pad := 14.0 if is_full_map else 8.0
	var inner := get_rect().size - Vector2(pad * 2.0, pad * 2.0)
	return Vector2(
		maxf(2.0, (world_sz.x / maxf(1.0, _world_size.x)) * inner.x),
		maxf(2.0, (world_sz.y / maxf(1.0, _world_size.y)) * inner.y)
	)


func _draw() -> void:
	var rect_sz := get_rect().size
	if rect_sz.x <= 4.0 or rect_sz.y <= 4.0:
		return

	# Base biome ground tint
	var bg_col := Color(0.14, 0.23, 0.14)
	match GameState.current_location_id:
		"forest":
			bg_col = Color(0.1, 0.2, 0.11)
		"mountain":
			bg_col = Color(0.21, 0.23, 0.24)
		"lake":
			bg_col = Color(0.14, 0.25, 0.16)
	draw_rect(Rect2(Vector2.ZERO, rect_sz), bg_col)

	# Subtle grid lines
	var grid_col := Color(1, 1, 1, 0.05)
	for i in range(1, 4):
		var gx := rect_sz.x * float(i) / 4.0
		var gy := rect_sz.y * float(i) / 4.0
		draw_line(Vector2(gx, 0.0), Vector2(gx, rect_sz.y), grid_col, 1.0)
		draw_line(Vector2(0.0, gy), Vector2(rect_sz.x, gy), grid_col, 1.0)

	# Waters
	for w in _waters:
		var c := _world_to_map(w["pos"])
		var s := _world_size_to_map(w["size"])
		draw_rect(Rect2(c - s * 0.5, s), Color(0.16, 0.48, 0.7))

	# Roads & Plazas
	for r in _roads:
		var c := _world_to_map(r["pos"])
		var s := _world_size_to_map(r["size"])
		var col := Color(0.5, 0.5, 0.47) if bool(r["is_square"]) else Color(0.45, 0.35, 0.24)
		draw_rect(Rect2(c - s * 0.5, s), col)

	# Houses
	for h in _houses:
		var c := _world_to_map(h["pos"])
		var s := _world_size_to_map(h["size"])
		draw_rect(Rect2(c - s * 0.5, s), Color(0.76, 0.44, 0.31))
		draw_rect(Rect2(c - s * 0.5, s), Color(0.24, 0.14, 0.1), false, 1.0)

	# Shops & Town Hall
	for sh in _shops:
		var c := _world_to_map(sh["pos"])
		var s := _world_size_to_map(sh["size"])
		draw_rect(Rect2(c - s * 0.5, s), Color(0.88, 0.68, 0.28))
		draw_rect(Rect2(c - s * 0.5, s), Color(0.26, 0.18, 0.08), false, 1.0)

	# Landmarks
	for lm in _landmarks:
		var c := _world_to_map(lm["pos"])
		draw_circle(c, 4.0 if is_full_map else 3.0, lm["color"])

	# Waystones / Travel Points (cyan diamonds)
	for ws in _waystones:
		var c := _world_to_map(ws["pos"])
		var rad := 6.5 if is_full_map else 4.8
		var pts := PackedVector2Array([
			c + Vector2(0, -rad),
			c + Vector2(rad, 0),
			c + Vector2(0, rad),
			c + Vector2(-rad, 0),
		])
		draw_colored_polygon(pts, Color(0.32, 0.92, 0.96))

	# Live NPCs
	var npcs := get_tree().get_nodes_in_group("npcs")
	for npc_node in npcs:
		if not (npc_node is Node3D) or not is_instance_valid(npc_node):
			continue
		var npc3d := npc_node as Node3D
		var np := _world_to_map(Vector2(npc3d.global_position.x, npc3d.global_position.z))
		var npc_col := Color(0.98, 0.88, 0.44)
		var dot_r := 3.8 if is_full_map else 2.5
		draw_circle(np, dot_r, npc_col)
		if is_full_map and "display_name" in npc_node:
			var font := ThemeDB.fallback_font
			if font != null:
				draw_string(font, np + Vector2(5, 3), str(npc_node.get("display_name")), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.95, 0.95, 0.88))

	# Destination compass markers (Forest, Mountain, Lake, Village) around edges
	_draw_destination_markers(rect_sz)

	# Live Player arrow (position + facing direction)
	var player := GameState.get_player()
	if player != null:
		var pp := _world_to_map(Vector2(player.global_position.x, player.global_position.z))
		# Player forward is -Z; rotation.y rotates -Z counter-clockwise around +Y.
		# On 2D map (+X right, +Y down), yaw=0 points UP (0, -1).
		var forward_2d := Vector2(-sin(player.rotation.y), -cos(player.rotation.y)).normalized()
		var right_2d := Vector2(-forward_2d.y, forward_2d.x)
		var tip_len := 9.0 if is_full_map else 6.5
		var wing := 5.5 if is_full_map else 4.0
		var tri := PackedVector2Array([
			pp + forward_2d * tip_len,
			pp - forward_2d * (tip_len * 0.55) + right_2d * wing,
			pp - forward_2d * (tip_len * 0.55) - right_2d * wing,
		])
		draw_colored_polygon(tri, Color(0.45, 0.98, 0.52))
		draw_polyline(PackedVector2Array([tri[0], tri[1], tri[2], tri[0]]), Color(0.08, 0.14, 0.08), 1.4)


func _draw_destination_markers(rect_sz: Vector2) -> void:
	var font := ThemeDB.fallback_font
	if font == null:
		return
	var fsize := 11 if is_full_map else 9

	# Clear directional badges for Mountain (North), Forest (East), Lake (West), Village (South/Center)
	var markers := [
		{"pos": Vector2(rect_sz.x * 0.5, 11.0), "text": "N: Mountain" if is_full_map else "MTN", "col": Color(0.72, 0.86, 1.0)},
		{"pos": Vector2(rect_sz.x - (56.0 if is_full_map else 28.0), rect_sz.y * 0.5), "text": "E: Forest" if is_full_map else "FOR", "col": Color(0.58, 0.94, 0.62)},
		{"pos": Vector2(6.0, rect_sz.y * 0.5), "text": "W: Lake" if is_full_map else "LAKE", "col": Color(0.48, 0.86, 0.98)},
		{"pos": Vector2(rect_sz.x * 0.5, rect_sz.y - 6.0), "text": "S: Village" if is_full_map else "VIL", "col": Color(0.96, 0.84, 0.56)},
	]

	for m in markers:
		var pos: Vector2 = m["pos"]
		var txt: String = m["text"]
		if pos.x > rect_sz.x * 0.35 and pos.x < rect_sz.x * 0.65:
			pos.x -= txt.length() * (3.0 if is_full_map else 2.5)
		draw_string(font, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, m["col"])
