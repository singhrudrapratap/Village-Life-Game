extends Node3D
class_name VillageNPCSpawner
## Spawns all 12 village NPCs at the existing Marker3D positions under NPCSpawns.

const NPC_BASE_SCENE: PackedScene = preload("res://scenes/npc/npc_base.tscn")


func _ready() -> void:
	_spawn_npcs()


func _spawn_npcs() -> void:
	var configs := _get_npc_configs()
	for marker_name in configs.keys():
		var marker := get_node_or_null(marker_name) as Marker3D
		if marker == null:
			continue
		var npc := NPC_BASE_SCENE.instantiate() as NPCController
		if npc == null:
			continue
		var cfg: Dictionary = configs[marker_name]
		npc.name = marker_name.replace("NPC_", "")
		npc.position = marker.position
		add_child(npc)
		npc.configure(cfg)


func _get_npc_configs() -> Dictionary:
	return {
		"NPC_Mayor_Aldric": {
			"npc_id": "villager_mayor_01",
			"display_name": "Mayor Aldric",
			"role_label": "Village Mayor",
			"archetype": "elder",
			"voice_profile": "elder",
			"dialogue_id": "mayor_aldric",
			"quest_ids": ["welcome_oakwood"],
			"walk_speed": 1.65,
			"wait_seconds": 5.0,
			"routine_points": [
				Vector3(0.0, 0.0, -12.0),
				Vector3(1.8, 0.0, -8.8),
				Vector3(-1.8, 0.0, -8.8),
			],
			"schedule_anchors": {
				8: Vector3(0.0, 0.0, -12.0),
				12: Vector3(1.2, 0.0, -7.2),
				18: Vector3(-4.2, 0.0, -5.0),
			},
			"appearance": {
				"shirt_color": Color(0.45, 0.24, 0.28),
				"pants_color": Color(0.22, 0.21, 0.24),
				"hair_color": Color(0.76, 0.76, 0.78),
				"skin_color": Color(0.84, 0.68, 0.56),
				"scale": 1.0,
			},
		},
		"NPC_Clerk_Rowan": {
			"npc_id": "villager_clerk_01",
			"display_name": "Clerk Rowan",
			"role_label": "Town Clerk",
			"archetype": "villager",
			"voice_profile": "adult_male",
			"dialogue_id": "clerk_rowan",
			"quest_ids": [],
			"walk_speed": 1.9,
			"wait_seconds": 4.5,
			"routine_points": [
				Vector3(3.2, 0.0, 3.8),
				Vector3(1.2, 0.0, 1.5),
				Vector3(2.4, 0.0, -6.5),
			],
			"schedule_anchors": {
				7: Vector3(2.0, 0.0, -11.5),
				10: Vector3(3.2, 0.0, 3.8),
				16: Vector3(8.5, 0.0, 4.0),
			},
			"appearance": {
				"shirt_color": Color(0.26, 0.38, 0.52),
				"pants_color": Color(0.24, 0.22, 0.2),
				"hair_color": Color(0.32, 0.21, 0.14),
				"skin_color": Color(0.83, 0.66, 0.54),
				"scale": 1.0,
			},
		},
		"NPC_Captain_Varen": {
			"npc_id": "villager_guard_01",
			"display_name": "Captain Varen",
			"role_label": "Gate Captain",
			"archetype": "guard",
			"voice_profile": "gruff",
			"dialogue_id": "captain_varen",
			"quest_ids": ["gate_patrol_report"],
			"walk_speed": 2.1,
			"wait_seconds": 4.0,
			"routine_points": [
				Vector3(-2.5, 0.0, -24.5),
				Vector3(-2.5, 0.0, -28.0),
				Vector3(2.4, 0.0, -26.0),
			],
			"schedule_anchors": {
				6: Vector3(-2.5, 0.0, -24.5),
				14: Vector3(2.4, 0.0, -27.0),
			},
			"appearance": {
				"shirt_color": Color(0.24, 0.31, 0.44),
				"pants_color": Color(0.18, 0.2, 0.24),
				"hair_color": Color(0.22, 0.17, 0.13),
				"skin_color": Color(0.8, 0.63, 0.5),
				"scale": 1.03,
			},
		},
		"NPC_Guard_Mara": {
			"npc_id": "villager_guard_02",
			"display_name": "Guard Mara",
			"role_label": "Square Guard",
			"archetype": "guard",
			"voice_profile": "adult_female",
			"dialogue_id": "guard_mara",
			"quest_ids": [],
			"walk_speed": 2.05,
			"wait_seconds": 4.0,
			"routine_points": [
				Vector3(7.6, 0.0, 1.2),
				Vector3(7.6, 0.0, -3.2),
				Vector3(12.2, 0.0, -1.6),
			],
			"schedule_anchors": {
				6: Vector3(7.6, 0.0, 1.2),
				14: Vector3(12.2, 0.0, -1.6),
			},
			"appearance": {
				"shirt_color": Color(0.26, 0.34, 0.48),
				"pants_color": Color(0.2, 0.21, 0.25),
				"hair_color": Color(0.45, 0.26, 0.14),
				"skin_color": Color(0.86, 0.7, 0.58),
				"scale": 0.96,
			},
		},
		"NPC_Grandma_Willow": {
			"npc_id": "villager_elder_01",
			"display_name": "Grandma Willow",
			"role_label": "Village Elder",
			"archetype": "elder",
			"voice_profile": "elder",
			"dialogue_id": "grandma_willow",
			"quest_ids": [],
			"walk_speed": 1.45,
			"wait_seconds": 6.0,
			"routine_points": [
				Vector3(-5.2, 0.0, -5.0),
				Vector3(-5.2, 0.0, -1.8),
				Vector3(-5.2, 0.0, 1.4),
			],
			"schedule_anchors": {
				8: Vector3(-5.2, 0.0, -5.0),
				14: Vector3(-5.2, 0.0, 1.4),
			},
			"appearance": {
				"shirt_color": Color(0.54, 0.42, 0.56),
				"pants_color": Color(0.28, 0.24, 0.28),
				"hair_color": Color(0.84, 0.84, 0.86),
				"skin_color": Color(0.85, 0.69, 0.58),
				"scale": 0.94,
			},
		},
		"NPC_Farmer_Torek": {
			"npc_id": "villager_farmer_01",
			"display_name": "Farmer Torek",
			"role_label": "Village Farmer",
			"archetype": "villager",
			"voice_profile": "adult_male",
			"dialogue_id": "farmer_torek",
			"quest_ids": [],
			"walk_speed": 1.85,
			"wait_seconds": 5.0,
			"routine_points": [
				Vector3(18.2, 0.0, 19.0),
				Vector3(16.5, 0.0, 13.5),
				Vector3(16.5, 0.0, 8.8),
			],
			"schedule_anchors": {
				6: Vector3(18.2, 0.0, 19.0),
				11: Vector3(16.5, 0.0, 8.8),
				15: Vector3(18.2, 0.0, 19.0),
			},
			"appearance": {
				"shirt_color": Color(0.55, 0.44, 0.25),
				"pants_color": Color(0.28, 0.24, 0.18),
				"hair_color": Color(0.35, 0.24, 0.14),
				"skin_color": Color(0.79, 0.6, 0.47),
				"scale": 1.02,
			},
		},
		"NPC_Pip": {
			"npc_id": "villager_child_01",
			"display_name": "Pip",
			"role_label": "Young Explorer",
			"archetype": "child",
			"voice_profile": "child",
			"dialogue_id": "pip",
			"quest_ids": ["well_inspection"],
			"walk_speed": 2.35,
			"wait_seconds": 3.0,
			"routine_points": [
				Vector3(-1.6, 0.0, -1.5),
				Vector3(0.6, 0.0, -4.0),
				Vector3(-1.2, 0.0, 1.8),
			],
			"schedule_anchors": {
				8: Vector3(-1.6, 0.0, -1.5),
				13: Vector3(0.6, 0.0, -4.0),
			},
			"appearance": {
				"shirt_color": Color(0.28, 0.56, 0.36),
				"pants_color": Color(0.25, 0.27, 0.34),
				"hair_color": Color(0.56, 0.36, 0.18),
				"skin_color": Color(0.86, 0.7, 0.57),
				"scale": 0.78,
			},
		},
		"NPC_Lina": {
			"npc_id": "villager_child_02",
			"display_name": "Lina",
			"role_label": "Village Child",
			"archetype": "child",
			"voice_profile": "child",
			"dialogue_id": "lina",
			"quest_ids": [],
			"walk_speed": 2.3,
			"wait_seconds": 3.2,
			"routine_points": [
				Vector3(-15.5, 0.0, 12.0),
				Vector3(-11.5, 0.0, 14.2),
				Vector3(-5.5, 0.0, 14.2),
			],
			"schedule_anchors": {
				8: Vector3(-15.5, 0.0, 12.0),
				13: Vector3(-5.5, 0.0, 14.2),
			},
			"appearance": {
				"shirt_color": Color(0.74, 0.38, 0.42),
				"pants_color": Color(0.26, 0.25, 0.3),
				"hair_color": Color(0.2, 0.14, 0.1),
				"skin_color": Color(0.85, 0.68, 0.56),
				"scale": 0.76,
			},
		},
		"NPC_Merchant_Mara": {
			"npc_id": "merchant_general_01",
			"display_name": "Merchant Mara",
			"role_label": "General Storekeeper",
			"archetype": "merchant",
			"voice_profile": "adult_female",
			"dialogue_id": "merchant_mara",
			"quest_ids": ["market_supply_run"],
			"walk_speed": 1.75,
			"wait_seconds": 5.5,
			"routine_points": [
				Vector3(-10.3, 0.0, -6.5),
				Vector3(-8.2, 0.0, -3.2),
			],
			"schedule_anchors": {
				8: Vector3(-10.3, 0.0, -6.5),
			},
			"appearance": {
				"shirt_color": Color(0.68, 0.42, 0.22),
				"pants_color": Color(0.25, 0.21, 0.19),
				"hair_color": Color(0.28, 0.17, 0.12),
				"skin_color": Color(0.84, 0.66, 0.54),
				"scale": 0.97,
			},
		},
		"NPC_Blacksmith_Bran": {
			"npc_id": "merchant_blacksmith_01",
			"display_name": "Smith Bran",
			"role_label": "Village Blacksmith",
			"archetype": "merchant",
			"voice_profile": "gruff",
			"dialogue_id": "blacksmith_bran",
			"quest_ids": [],
			"walk_speed": 1.7,
			"wait_seconds": 6.0,
			"routine_points": [
				Vector3(-12.7, 0.0, -0.8),
				Vector3(-14.6, 0.0, -1.8),
			],
			"schedule_anchors": {
				7: Vector3(-12.7, 0.0, -0.8),
			},
			"appearance": {
				"shirt_color": Color(0.32, 0.24, 0.22),
				"pants_color": Color(0.18, 0.17, 0.18),
				"hair_color": Color(0.16, 0.12, 0.1),
				"skin_color": Color(0.77, 0.58, 0.46),
				"scale": 1.05,
			},
		},
		"NPC_Apothecary_Elara": {
			"npc_id": "merchant_apothecary_01",
			"display_name": "Apothecary Elara",
			"role_label": "Village Herbalist",
			"archetype": "merchant",
			"voice_profile": "cheerful",
			"dialogue_id": "apothecary_elara",
			"quest_ids": ["herbal_remedy"],
			"walk_speed": 1.8,
			"wait_seconds": 5.5,
			"routine_points": [
				Vector3(21.6, 0.0, 5.5),
				Vector3(19.6, 0.0, -0.4),
			],
			"schedule_anchors": {
				8: Vector3(21.6, 0.0, 5.5),
			},
			"appearance": {
				"shirt_color": Color(0.24, 0.48, 0.42),
				"pants_color": Color(0.22, 0.24, 0.22),
				"hair_color": Color(0.42, 0.22, 0.16),
				"skin_color": Color(0.86, 0.71, 0.6),
				"scale": 0.96,
			},
		},
		"NPC_Tailor_Pieter": {
			"npc_id": "merchant_tailor_01",
			"display_name": "Tailor Pieter",
			"role_label": "Tailor & Baker",
			"archetype": "merchant",
			"voice_profile": "adult_male",
			"dialogue_id": "tailor_pieter",
			"quest_ids": [],
			"walk_speed": 1.8,
			"wait_seconds": 5.5,
			"routine_points": [
				Vector3(12.7, 0.0, -6.5),
				Vector3(10.5, 0.0, -3.2),
			],
			"schedule_anchors": {
				8: Vector3(12.7, 0.0, -6.5),
			},
			"appearance": {
				"shirt_color": Color(0.46, 0.34, 0.56),
				"pants_color": Color(0.23, 0.22, 0.25),
				"hair_color": Color(0.5, 0.36, 0.2),
				"skin_color": Color(0.84, 0.68, 0.56),
				"scale": 0.99,
			},
		},
	}
