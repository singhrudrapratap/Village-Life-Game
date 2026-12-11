extends Node
## Automated headless smoke test suite for Phase 1 (Hermes research + defaults integrated).
## Run via: Godot_v4.6.2-stable_win64_console.exe --headless --path . res://tests/smoke_test.tscn

const TEMP_SAVE_PATH := "user://smoke_test_save.json"

var _failures: Array[String] = []


func _ready() -> void:
	call_deferred("_run_tests")


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		printerr("[FAIL] ", msg)
	else:
		print("[PASS] ", msg)


func _step_frames(count: int) -> void:
	for _i in range(count):
		await get_tree().process_frame
		await get_tree().physics_frame


func _run_tests() -> void:
	print("=== Starting Village Life Phase 1 Smoke Tests ===")

	var game_state := get_tree().root.get_node_or_null("GameState")
	var time_mgr := get_tree().root.get_node_or_null("TimeManager")
	_assert(game_state != null, "GameState autoload is active")
	_assert(time_mgr != null, "TimeManager autoload is active")
	_assert(GameState.combat_enabled == false, "Peaceful exploration mode enabled (combat_enabled == false)")

	# 1. Load main scene
	var main_packed: PackedScene = load("res://scenes/main.tscn")
	_assert(main_packed != null, "Main scene loads cleanly")
	if main_packed == null or game_state == null or time_mgr == null:
		_finish()
		return

	var main_instance := main_packed.instantiate()
	get_tree().root.add_child(main_instance)
	await _step_frames(4)

	var player: PlayerController = main_instance.get_node_or_null("Player") as PlayerController
	var cam_rig: TopDownCamera = main_instance.get_node_or_null("TopDownCameraRig") as TopDownCamera
	var hud: HUDController = main_instance.get_node_or_null("HUD") as HUDController
	var pause_menu: PauseMenu = main_instance.get_node_or_null("PauseMenu") as PauseMenu
	var village: Node3D = main_instance.get_node_or_null("WorldContainer/Village") as Node3D

	_assert(player != null, "Player node exists in Main")
	_assert(cam_rig != null, "TopDownCameraRig node exists in Main")
	_assert(hud != null, "HUD node exists in Main")
	_assert(pause_menu != null, "PauseMenu node exists in Main")
	_assert(village != null, "Village scene loaded into WorldContainer")

	if player == null or cam_rig == null or village == null:
		_finish()
		return

	# 2. Check animations & bounds
	var animator: PlayerAnimator = player.get_node_or_null("PlayerAnimator") as PlayerAnimator
	var anim_player: AnimationPlayer = player.get_node_or_null("VisualRoot/AnimationPlayer") as AnimationPlayer
	_assert(animator != null and anim_player != null, "PlayerAnimator and AnimationPlayer exist")
	if anim_player != null:
		_assert(anim_player.has_animation("idle"), "Player has 'idle' animation")
		_assert(anim_player.has_animation("walk"), "Player has 'walk' animation")
		_assert(anim_player.has_animation("run"), "Player has 'run' animation")
		_assert(animator.get_current_state() == "idle", "Initial animation state is 'idle'")
		var walk_len := anim_player.get_animation("walk").length
		var run_len := anim_player.get_animation("run").length
		_assert(run_len < walk_len * 0.7, "Run cycle (%.2fs) is visibly faster than walk (%.2fs)" % [run_len, walk_len])
	_assert(player.get_node_or_null("VisualRoot/RigRoot/Pelvis/Torso/LeftShoulder/LeftElbow") != null, "Player rig has articulated LeftElbow joint")
	_assert(player.get_node_or_null("VisualRoot/RigRoot/Pelvis/LeftHip/LeftKnee") != null, "Player rig has articulated LeftKnee joint")

	_assert(cam_rig.use_bounds == true, "TopDownCameraRig enabled region bounds from Village")

	# 3. Check player spawns on floor & surface detection
	await _step_frames(6)
	_assert(player.is_on_floor(), "Player rests on ground floor collider")
	_assert(player.get_current_surface() == "dirt", "SurfaceRayCast detects 'dirt' on village road (got %s)" % player.get_current_surface())

	var start_pos := player.global_position
	var cam_dist_xz := Vector2(cam_rig.global_position.x - start_pos.x, cam_rig.global_position.z - start_pos.z).length()
	_assert(cam_dist_xz < 1.0, "TopDownCameraRig follows player focus closely")

	# 4. Walk north
	GameState.virtual_move_vector = Vector2(0.0, -1.0)
	GameState.virtual_run_held = false
	await _step_frames(25)
	var walked_pos := player.global_position
	var walk_delta := walked_pos - start_pos
	_assert(walk_delta.z < -0.5, "Player moves north/forward smoothly (dz=%.2f)" % walk_delta.z)
	if animator != null:
		_assert(animator.get_current_state() == "walk", "Animation switches to 'walk' while walking")

	# 5. Sprint drains stamina, then resting restores it
	var stamina_before_run := player.current_stamina
	GameState.virtual_run_held = true
	await _step_frames(25)
	var run_pos := player.global_position
	var run_dist := (run_pos - walked_pos).length()
	var walk_dist := (walked_pos - start_pos).length()
	_assert(run_dist > walk_dist, "Running moves faster than walking (run=%.2f, walk=%.2f)" % [run_dist, walk_dist])
	_assert(player.current_stamina < stamina_before_run, "Running drains stamina (%.1f -> %.1f)" % [stamina_before_run, player.current_stamina])
	if animator != null:
		_assert(animator.get_current_state() == "run", "Animation switches to 'run' while sprinting")

	# Drain stamina to exhaustion and verify fallback to walk
	player.set_stamina(2.0)
	await _step_frames(15)
	_assert(player.is_exhausted == true, "Depleting stamina enters exhausted state")
	if animator != null:
		_assert(animator.get_current_state() == "walk", "Exhausted player automatically drops back to 'walk'")

	# Stop and rest -> stamina recovers and returns to idle
	var stamina_exhausted := player.current_stamina
	GameState.virtual_move_vector = Vector2.ZERO
	GameState.virtual_run_held = false
	await _step_frames(75)
	_assert(player.current_stamina > stamina_exhausted + 5.0, "Resting restores stamina (%.1f -> %.1f)" % [stamina_exhausted, player.current_stamina])
	if animator != null:
		_assert(animator.get_current_state() == "idle", "Animation returns to 'idle' after stopping")

	# 6. Surface check in TownSquare and Grass
	player.global_position = Vector3(0.0, 0.1, -2.0)
	await _step_frames(4)
	_assert(player.get_current_surface() == "stone", "SurfaceRayCast detects 'stone' in TownSquare (got %s)" % player.get_current_surface())
	player.global_position = Vector3(-15.0, 0.1, 15.0)
	await _step_frames(4)
	_assert(player.get_current_surface() == "grass", "SurfaceRayCast detects 'grass' off-road (got %s)" % player.get_current_surface())

	# 7. Collision detection test against VillageWell at (-3.2, 0, -2.0)
	player.global_position = Vector3(-3.2, 0.1, 0.8)
	player.velocity = Vector3.ZERO
	await _step_frames(3)
	GameState.virtual_move_vector = Vector2(0.0, -1.0)
	await _step_frames(45)
	GameState.virtual_move_vector = Vector2.ZERO
	_assert(player.global_position.z > -1.35, "Collision stops player from walking through VillageWell (z=%.2f)" % player.global_position.z)

	# 8. Interaction test at VillageWell
	await _step_frames(4)
	var active_inter := player.get_active_interactable()
	_assert(active_inter != null, "Player detects nearby VillageWell interactable")
	var prev_count := GameState.inspected_interactables.size()
	player.trigger_interact()
	await _step_frames(2)
	_assert(GameState.inspected_interactables.size() == prev_count + 1, "Interacting records inspection in GameState")

	# 9. Day/Night cycle (24-minute cycle) & SunLight update
	var sun: DirectionalLight3D = village.get_node_or_null("SunLight") as DirectionalLight3D
	_assert(absf(TimeManager.GAME_MINUTES_PER_REAL_SECOND - 1.0) < 0.001, "TimeManager runs at 24-min full cycle (1 min/sec)")
	TimeManager.set_time(1, 12, 0)
	await _step_frames(2)
	var noon_energy := sun.light_energy if sun != null else 0.0
	TimeManager.set_time(1, 0, 0)
	await _step_frames(2)
	var midnight_energy := sun.light_energy if sun != null else 0.0
	_assert(noon_energy > midnight_energy + 0.5, "Day/Night cycle changes SunLight energy (noon=%.2f, midnight=%.2f)" % [noon_energy, midnight_energy])

	# 10. Save and Load JSON round-trip
	TimeManager.set_time(2, 14, 30)
	player.global_position = Vector3(5.5, 0.1, 4.25)
	player.set_stamina(64.0)
	var saved_ok := GameState.save_game(TEMP_SAVE_PATH)
	_assert(saved_ok and GameState.has_save(TEMP_SAVE_PATH), "Save game writes JSON save file")

	# Mutate state before loading
	TimeManager.set_time(1, 6, 0)
	player.global_position = Vector3.ZERO
	player.set_stamina(10.0)
	var loaded_ok := GameState.load_game(TEMP_SAVE_PATH)
	_assert(loaded_ok, "Load game reads JSON save file")
	_assert(TimeManager.current_day == 2 and TimeManager.get_hour() == 14 and TimeManager.get_minute() == 30, "Load restores saved day and time")
	_assert(absf(player.global_position.x - 5.5) < 0.05 and absf(player.global_position.z - 4.25) < 0.05, "Load restores saved player position")
	_assert(absf(player.current_stamina - 64.0) < 0.1, "Load restores saved stamina")

	if FileAccess.file_exists(TEMP_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEMP_SAVE_PATH))

	# 10b. Phase 2 Village Environment assertions
	var houses_node := village.get_node_or_null("Buildings/Houses")
	var house_count := houses_node.get_child_count() if houses_node != null else 0
	_assert(house_count >= 8 and house_count <= 12, "Village has 8-12 houses (count=%d)" % house_count)

	var shops_node := village.get_node_or_null("Buildings/Shops")
	_assert(shops_node != null and shops_node.get_child_count() >= 4, "Village has 4 shops")
	_assert(village.get_node_or_null("Buildings/Civic/TownHall") != null, "Village has TownHall")

	var market_node := village.get_node_or_null("Market")
	var stall_count := 0
	if market_node != null:
		for child in market_node.get_children():
			if child.name.begins_with("MarketStall"):
				stall_count += 1
	_assert(stall_count >= 5, "Village market has 5 stalls (count=%d)" % stall_count)

	var trees_node := village.get_node_or_null("Trees")
	_assert(trees_node != null and trees_node.get_child_count() >= 20, "Village has >=20 trees (count=%d)" % (trees_node.get_child_count() if trees_node else 0))

	var foliage_node := village.get_node_or_null("FoliageMultiMesh")
	var mm_count := 0
	if foliage_node != null:
		for child in foliage_node.get_children():
			if child is MultiMeshInstance3D:
				mm_count += 1
	_assert(mm_count == 4, "FoliageMultiMesh renders 4 MultiMeshInstance3D batches (count=%d)" % mm_count)

	var npc_spawns := village.get_node_or_null("NPCSpawns")
	var marker_count := 0
	if npc_spawns != null:
		for child in npc_spawns.get_children():
			if child is Marker3D:
				marker_count += 1
	_assert(marker_count >= 10, "NPCSpawns has >=10 placeholder markers (count=%d)" % marker_count)

	var interactables := _count_interactables(village)
	_assert(interactables >= 8, "Village has >=8 interactive buildings/landmarks (count=%d)" % interactables)

	# 10c. Phase 3 Stage A: Single complete NPC interaction, voice & quest flow (Mayor Aldric -> Notice Board -> Clerk Rowan -> Turn-in)
	var audio_mgr := get_tree().root.get_node_or_null("AudioManager")
	var quest_mgr := get_tree().root.get_node_or_null("QuestManager")
	var dlg_mgr := get_tree().root.get_node_or_null("DialogueManager")
	_assert(audio_mgr != null and quest_mgr != null and dlg_mgr != null, "Phase 3 autoloads (AudioManager, QuestManager, DialogueManager) active")
	_assert(AudioManager.has_voice_profile("elder") and AudioManager.has_voice_profile("child"), "AudioManager generated procedural voice profiles")

	var mayor := npc_spawns.get_node_or_null("Mayor_Aldric") as NPCController
	var clerk := npc_spawns.get_node_or_null("Clerk_Rowan") as NPCController
	_assert(mayor != null and clerk != null, "Mayor Aldric and Clerk Rowan NPCs spawned")

	if mayor != null and clerk != null:
		# Move player next to Mayor Aldric and trigger E-key interaction
		player.global_position = mayor.global_position + Vector3(0.0, 0.0, 1.2)
		await _step_frames(5)
		var mayor_inter := player.get_active_interactable()
		_assert(mayor_inter != null and mayor_inter.get_parent() == mayor, "Player detects Mayor Aldric interactable")
		player.trigger_interact()
		await _step_frames(2)
		_assert(DialogueManager.is_active and DialogueManager.current_npc_id == "villager_mayor_01", "DialogueManager opens Mayor Aldric conversation")

		# Choose option 0 ("Yes, what should I check out first?") -> option 0 ("I'll do that right away!") -> option 0 (exit)
		DialogueManager.choose_option(0)
		await _step_frames(1)
		DialogueManager.choose_option(0)
		await _step_frames(1)
		_assert(QuestManager.get_quest_status("welcome_oakwood") == "active", "Quest 'welcome_oakwood' accepted via dialogue choice")
		DialogueManager.choose_option(0)
		await _step_frames(2)
		_assert(not DialogueManager.is_active, "Dialogue closes cleanly after choice")

		# Complete Objective 1: Read Notice Board
		var notice_board := village.get_node_or_null("Landmarks/NoticeBoard/BoardInteract")
		_assert(notice_board != null, "NoticeBoard interactable exists")
		if notice_board != null:
			notice_board.call("interact", player)
			await _step_frames(2)

		# Complete Objective 2: Speak with Clerk Rowan
		player.global_position = clerk.global_position + Vector3(0.0, 0.0, 1.2)
		await _step_frames(5)
		player.trigger_interact()
		await _step_frames(2)
		_assert(DialogueManager.is_active and DialogueManager.current_npc_id == "villager_clerk_01", "Dialogue opens for Clerk Rowan")
		DialogueManager.choose_option(1) # Goodbye
		await _step_frames(2)
		_assert(QuestManager.get_quest_status("welcome_oakwood") == "ready_to_turn_in", "Quest 'welcome_oakwood' becomes ready_to_turn_in after objectives")

		# Return to Mayor Aldric and turn in quest
		player.global_position = mayor.global_position + Vector3(0.0, 0.0, 1.2)
		await _step_frames(5)
		var prev_gold := GameState.gold
		var prev_xp := GameState.xp
		player.trigger_interact()
		await _step_frames(2)
		_assert(DialogueManager.current_node_id == "turnin", "Mayor Aldric greets player with turn-in node")
		DialogueManager.choose_option(0) # Accept Reward
		await _step_frames(2)
		_assert(QuestManager.get_quest_status("welcome_oakwood") == "completed", "Quest 'welcome_oakwood' marked completed")
		_assert(GameState.gold == prev_gold + 50 and GameState.xp == prev_xp + 100, "Quest turn-in granted 50 Gold and 100 XP")
		_assert(GameState.collected_items.has("Traveler's Token"), "Quest turn-in granted Traveler's Token item")

	# 10d. Phase 3 Stage B: Verify all 12 NPCs, routine movement, Pip quest, QuestLogUI, and Phase 3 save/load
	var all_npcs := get_tree().get_nodes_in_group("npcs")
	_assert(all_npcs.size() == 12, "All 12 NPCs spawned at NPCSpawns markers (count=%d)" % all_npcs.size())

	var pip := npc_spawns.get_node_or_null("Pip") as NPCController
	_assert(pip != null, "Pip NPC spawned cleanly")
	if pip != null:
		var pip_start := pip.global_position
		pip._wait_timer = 0.0
		await _step_frames(30)
		var pip_moved := (pip.global_position - pip_start).length()
		_assert(pip_moved > 0.25, "NPC daily/patrol routine moves Pip smoothly (dist=%.2f)" % pip_moved)

		# Start Pip's 'well_inspection' quest (VillageWell was already inspected in test #8 -> immediately ready!)
		player.global_position = pip.global_position + Vector3(0.0, 0.0, 1.2)
		await _step_frames(4)
		player.trigger_interact()
		await _step_frames(2)
		DialogueManager.choose_option(0) # Want me to inspect the well?
		await _step_frames(1)
		DialogueManager.choose_option(0) # Start quest
		await _step_frames(2)
		_assert(QuestManager.get_quest_status("well_inspection") == "ready_to_turn_in", "Quest 'well_inspection' honors already-inspected well")

	var quest_log := main_instance.get_node_or_null("QuestLogUI") as QuestLogUI
	_assert(quest_log != null, "QuestLogUI exists in Main")
	if quest_log != null:
		quest_log.open()
		await _step_frames(1)
		_assert(quest_log.get_node("Overlay").visible == true, "QuestLogUI opens cleanly")
		quest_log.close()
		_assert(quest_log.get_node("Overlay").visible == false, "QuestLogUI closes cleanly")

	# Save/Load Phase 3 quests + gold/xp round-trip
	var gold_before := GameState.gold
	var xp_before := GameState.xp
	_assert(GameState.save_game(TEMP_SAVE_PATH), "Phase 3 Save writes quests and rewards")
	GameState.gold = 0
	GameState.xp = 0
	QuestManager.active_quests.clear()
	QuestManager.completed_quests.clear()
	_assert(GameState.load_game(TEMP_SAVE_PATH), "Phase 3 Load restores state")
	_assert(GameState.gold == gold_before and GameState.xp == xp_before, "Phase 3 Load restores gold and XP")
	_assert(QuestManager.get_quest_status("welcome_oakwood") == "completed", "Phase 3 Load restores completed quests")
	_assert(QuestManager.get_quest_status("well_inspection") == "ready_to_turn_in", "Phase 3 Load restores active quests")

	# 10e. Phase 4: Teleport Menu, Fade Transitions, Forest/Mountain/Lake, Bidirectional Return & Cross-Region Save/Load
	var tp_mgr := get_tree().root.get_node_or_null("TeleportManager")
	var tp_menu := main_instance.get_node_or_null("TeleportMenuUI") as TeleportMenuUI
	var trans_overlay := main_instance.get_node_or_null("TransitionOverlay") as TransitionOverlay
	_assert(tp_mgr != null and tp_menu != null and trans_overlay != null, "TeleportManager, TeleportMenuUI, and TransitionOverlay exist")
	_assert(TeleportManager.get_destinations().size() == 4, "Travel menu provides 4 destinations (Village, Forest, Mountain, Lake)")

	# Trigger Village Waystone interaction -> records discovery and opens Travel Menu
	var village_waystone := main_instance.get_node_or_null("WorldContainer/Village/Landmarks/TravelWaystone/WaystoneInteract")
	_assert(village_waystone != null, "Village TravelWaystone interactable exists")
	if village_waystone != null:
		village_waystone.call("interact", player)
		await _step_frames(2)
		_assert(tp_menu.get_node("Overlay").visible == true, "Waystone interaction opens TeleportMenuUI")
		_assert(GameState.inspected_interactables.has("travel_waystone"), "Waystone interaction records discovery")
		tp_menu.close()

	# Travel Village -> Forest (with fade transition & threaded load)
	var pre_travel_gold := GameState.gold
	var pre_travel_xp := GameState.xp
	_assert(TeleportManager.travel_to("forest"), "TeleportManager starts travel to Forest")
	await _wait_until_not_traveling()
	_assert(GameState.current_location_id == "forest", "Current location updated to 'forest'")
	_assert(main_instance.get_node_or_null("WorldContainer/Forest") != null, "Forest scene loaded in WorldContainer")
	_assert(absf(player.global_position.z - 20.0) < 0.5, "Player spawned at Forest PlayerSpawn (z=%.2f)" % player.global_position.z)
	_assert(GameState.gold == pre_travel_gold and GameState.xp == pre_travel_xp, "Travel preserved gold and XP")
	_assert(GameState.collected_items.has("Traveler's Token"), "Travel preserved collected items")
	_assert(QuestManager.get_quest_status("welcome_oakwood") == "completed" and QuestManager.get_quest_status("well_inspection") == "ready_to_turn_in", "Travel preserved quest states")

	# Travel Forest -> Mountain
	_assert(TeleportManager.travel_to("mountain"), "TeleportManager starts travel to Mountain")
	await _wait_until_not_traveling()
	_assert(GameState.current_location_id == "mountain", "Current location updated to 'mountain'")
	_assert(main_instance.get_node_or_null("WorldContainer/Mountain") != null, "Mountain scene loaded in WorldContainer")
	_assert(absf(player.global_position.z - 22.0) < 0.5, "Player spawned at Mountain PlayerSpawn")

	# Travel Mountain -> Lake
	_assert(TeleportManager.travel_to("lake"), "TeleportManager starts travel to Lake")
	await _wait_until_not_traveling()
	_assert(GameState.current_location_id == "lake", "Current location updated to 'lake'")
	_assert(main_instance.get_node_or_null("WorldContainer/Lake") != null, "Lake scene loaded in WorldContainer")
	_assert(absf(player.global_position.z - 20.0) < 0.5, "Player spawned at Lake PlayerSpawn")

	# Return Lake -> Village (bidirectional return)
	_assert(TeleportManager.travel_to("village"), "TeleportManager returns to Village from Lake")
	await _wait_until_not_traveling()
	_assert(GameState.current_location_id == "village", "Returned to 'village'")
	_assert(main_instance.get_node_or_null("WorldContainer/Village") != null, "Village scene reloaded cleanly")

	# Cross-region Save in Mountain -> travel to Village -> Load restores Mountain & position
	_assert(TeleportManager.travel_to("mountain", null, null, true), "Instant travel to Mountain for save test")
	await _step_frames(3)
	player.global_position = Vector3(3.5, 0.1, 14.0)
	player.set_stamina(55.0)
	_assert(GameState.save_game(TEMP_SAVE_PATH), "Saved progress while inside Mountain")
	_assert(TeleportManager.travel_to("village", null, null, true), "Returned to Village before loading Mountain save")
	await _step_frames(3)
	_assert(GameState.load_game(TEMP_SAVE_PATH), "Load game from Village restores Mountain save")
	var loaded_stamina := player.current_stamina
	await _step_frames(3)
	_assert(GameState.current_location_id == "mountain", "Cross-region Load restored location 'mountain'")
	_assert(absf(player.global_position.x - 3.5) < 0.1 and absf(player.global_position.z - 14.0) < 0.1, "Cross-region Load restored Mountain position")
	_assert(absf(loaded_stamina - 55.0) < 0.1, "Cross-region Load restored stamina (got %.1f)" % loaded_stamina)

	if FileAccess.file_exists(TEMP_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEMP_SAVE_PATH))

	# Return to Village before checking Village visuals & MiniMap cache
	TeleportManager.travel_to("village", null, null, true)
	await _step_frames(3)

	# 10f. Phase 4 Visuals, Mini-Map, Full Map & Non-Overlapping HUD assertions
	var ground_mesh := main_instance.get_node_or_null("WorldContainer/Village/Terrain/Ground/GroundMesh") as MeshInstance3D
	_assert(ground_mesh != null, "Village GroundMesh exists")
	if ground_mesh != null:
		var gmat := ground_mesh.get_surface_override_material(0) as StandardMaterial3D
		_assert(gmat != null and gmat.specular_mode == BaseMaterial3D.SPECULAR_DISABLED, "Village grass disables specular glare to prevent white ground")
	var sun_v := main_instance.get_node_or_null("WorldContainer/Village/SunLight") as DirectionalLight3D
	_assert(sun_v != null and sun_v.light_energy <= 1.0, "Village SunLight energy kept balanced (%.2f)" % (sun_v.light_energy if sun_v else 0.0))

	var mini_map := hud.get_mini_map()
	_assert(mini_map != null, "LiveMiniMap exists inside HUD")
	if mini_map != null:
		mini_map.refresh_static_cache()
		_assert(mini_map._houses.size() == 10 and mini_map._shops.size() >= 4 and mini_map._roads.size() >= 4, "MiniMap caches houses (%d), shops (%d), and roads (%d)" % [mini_map._houses.size(), mini_map._shops.size(), mini_map._roads.size()])
		_assert(mini_map._waystones.size() >= 1, "MiniMap caches Village Waystone travel point")

	var full_map := main_instance.get_node_or_null("FullMapUI") as FullMapUI
	_assert(full_map != null, "FullMapUI exists in Main")
	if full_map != null:
		full_map.open()
		await _step_frames(1)
		_assert(full_map.get_node("Overlay").visible == true, "FullMapUI opens cleanly")
		full_map.close()
		_assert(full_map.get_node("Overlay").visible == false, "FullMapUI closes cleanly")

	var top_left_rect := (hud.get_node("MarginContainer/TopLeftBox") as Control).get_global_rect()
	var top_right_rect := (hud.get_node("MarginContainer/TopRightBox") as Control).get_global_rect()
	var bot_left_rect := (hud.get_node("BottomLeft/ControlsPanel") as Control).get_global_rect()
	var bot_right_rect := (hud.get_node("BottomRight/StaminaPanel") as Control).get_global_rect()
	_assert(not top_left_rect.intersects(top_right_rect), "HUD TopLeft and TopRight (MiniMap) do not overlap")
	_assert(not top_left_rect.intersects(bot_left_rect), "HUD TopLeft QuestTracker and BottomLeft Controls do not overlap")
	_assert(not top_right_rect.intersects(bot_right_rect), "HUD TopRight MiniMap and BottomRight Stamina do not overlap")

	# 11. Pause toggle test
	GameState.set_paused(true)
	_assert(get_tree().paused == true and GameState.is_paused == true, "GameState pauses SceneTree cleanly")
	GameState.set_paused(false)
	_assert(get_tree().paused == false and GameState.is_paused == false, "GameState resumes SceneTree cleanly")

	_finish()


func _wait_until_not_traveling() -> void:
	var guard := 0
	while TeleportManager.is_traveling and guard < 180:
		guard += 1
		await get_tree().process_frame
	await _step_frames(3)


func _count_interactables(node: Node) -> int:
	var count := 1 if node is Interactable else 0
	for child in node.get_children():
		count += _count_interactables(child)
	return count


func _finish() -> void:
	print("=== Smoke Tests Complete: %d failure(s) ===" % _failures.size())
	get_tree().quit(1 if _failures.size() > 0 else 0)
