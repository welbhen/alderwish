# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends SceneTree

const MainScene = preload("res://scenes/main/main.tscn")

var _failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var main := MainScene.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame

	var game_settings := root.get_node("GameSettings")
	var console := main.get_node("HUDLayer/DeveloperConsole") as DeveloperConsole
	_assert(not bool(console.execute_command("heal 5").get("success", false)), "health commands fail cleanly without an active gameplay scene")
	current_scene = main
	await process_frame
	var player_health := main.get_node("Player/HealthComponent") as HealthComponent
	var enemy_health := main.get_node("DummyRegularEnemy/HealthComponent") as HealthComponent
	var world_hud := main.get_node("HUDLayer/WorldStatusHUD") as WorldStatusHUD
	var spell_progression := main.get_node("Player/SpellProgression") as PlayerSpellProgression
	var spell_loadout := main.get_node("Player/SpellLoadout") as SpellLoadout
	var spell_casting := main.get_node("Player/SpellCastingController") as SpellCastingController
	_assert(main.get_node_or_null("CombatUITestDriver") == null, "main scene does not mount the temporary combat hotkey driver")
	_assert(spell_progression.get_discovered_spell_ids().is_empty(), "spell progression starts with an empty collection")
	_assert(bool(console.execute_command("spell add fireball")["success"]), "spell add discovers a catalogue spell")
	_assert(spell_progression.has_spell(&"fireball"), "spell add updates the authoritative progression component")
	_assert(spell_loadout.get_spell_id(0).is_empty(), "developer spell grants do not auto-equip spells")
	_assert(not bool(console.execute_command("spell add unknown_spell")["success"]), "unknown spell IDs are rejected")
	_assert(bool(console.execute_command("spell add_all")["success"]), "spell add_all discovers the catalogue")
	_assert(spell_progression.get_discovered_spell_ids().size() == 8, "spell add_all discovers all eight initial spells")
	_assert(spell_loadout.get_slots().all(func(spell_id: StringName) -> bool: return spell_id.is_empty()), "spell add_all leaves all five hotbar slots empty")

	_assert(console != null and console.visible, "console is visible on startup")
	_assert(is_zero_approx(console.get_node("ConsolePanel").anchor_left), "console is anchored to the left edge")
	_assert(is_zero_approx(console.get_node("ConsolePanel").anchor_right), "console does not use a right-edge anchor")
	var pointer_presenter := main.get_node("HUDLayer/PointerPresenter") as PointerPresenter
	_assert(pointer_presenter.z_index > console.z_index, "custom pointer is layered above the console")
	var output_scroll := console.find_child("OutputScroll", true, false) as ScrollContainer
	_assert(output_scroll != null and is_equal_approx(output_scroll.custom_minimum_size.y, 48.0), "console history uses a fixed-height scroll viewport")
	_assert(bool(game_settings.get("developer_console_enabled")), "developer mode defaults to enabled")
	_assert(not bool(game_settings.get("achievements_allowed")), "achievements are disabled in developer mode")

	var command_input := console.find_child("CommandInput", true, false) as LineEdit
	_assert(command_input.mouse_default_cursor_shape == Control.CURSOR_IBEAM, "command input uses the text I-beam cursor")
	command_input.grab_focus()
	await process_frame
	var player := main.get_node("Player") as PlayerController
	var interaction := main.get_node("Player/PlayerInteractionController") as PlayerInteractionController
	_assert(player._is_text_input_focused(), "player controller detects focused text input")
	_assert(interaction._is_text_input_focused(), "interaction controller detects focused text input")
	Input.action_press("move_forward")
	player._physics_process(1.0)
	Input.action_release("move_forward")
	_assert(Vector2(player.velocity.x, player.velocity.z).is_zero_approx(), "movement input is ignored while console input is focused")
	var requested_skills: Array[int] = []
	interaction.skill_requested.connect(func(slot: int) -> void: requested_skills.append(slot))
	var skill_event := InputEventAction.new()
	skill_event.action = "skill_1"
	skill_event.pressed = true
	interaction._unhandled_input(skill_event)
	_assert(requested_skills.is_empty(), "skill hotkeys are ignored while console input is focused")

	var escape_event := InputEventKey.new()
	escape_event.keycode = KEY_ESCAPE
	escape_event.pressed = true
	console._input(escape_event)
	_assert(not console.visible, "Escape closes the developer console")
	_assert(not player._is_text_input_focused(), "Escape releases text focus and restores gameplay keyboard input")

	var toggle_event := InputEventKey.new()
	toggle_event.keycode = KEY_QUOTELEFT
	toggle_event.pressed = true
	console._unhandled_input(toggle_event)
	_assert(console.visible and player._is_text_input_focused(), "tilde reopens the console and restores command focus")
	var outside_click := InputEventMouseButton.new()
	outside_click.button_index = MOUSE_BUTTON_LEFT
	outside_click.pressed = true
	outside_click.position = console.get_node("ConsolePanel").global_position + console.get_node("ConsolePanel").size + Vector2(20.0, 20.0)
	console._input(outside_click)
	_assert(not console.visible, "clicking outside the console closes it")
	_assert(not player._is_text_input_focused(), "outside click releases text focus and restores gameplay keyboard input")

	command_input.release_focus()
	_assert(spell_loadout.assign_spell(0, &"fireball"), "discovered spell can be equipped for hotkey integration coverage")
	var requested_spell_ids: Array[StringName] = []
	spell_casting.spell_cast_requested.connect(func(spell_id: StringName, _slot: int) -> void: requested_spell_ids.append(spell_id))
	interaction._unhandled_input(skill_event)
	_assert(requested_spell_ids == [&"fireball"], "number-key spell action routes to the equipped spell without temporary dummy damage handling")
	player_health.receive_damage(30.0, &"physical")
	var heal_result := console.execute_command("heal 20")
	_assert(bool(heal_result["success"]), "player heal command succeeds")
	_assert(is_equal_approx(player_health.current_health, 90.0), "player heal command restores the requested amount")

	enemy_health.receive_damage(40.0, &"physical")
	var enemy_heal_result := console.execute_command("heal dummy_regular_enemy 15")
	_assert(bool(enemy_heal_result["success"]), "enemy heal command resolves a stable enemy ID")
	_assert(is_equal_approx(enemy_health.current_health, 75.0), "enemy heal command restores enemy health")

	var child_count_before_spawn := main.get_child_count()
	var spawn_result := console.execute_command("spawn dummy_regular_enemy")
	_assert(bool(spawn_result["success"]), "registered dummy enemy can be spawned")
	_assert(main.get_child_count() == child_count_before_spawn + 1, "spawn adds one enemy instance to the gameplay scene")

	_assert(bool(console.execute_command("day")["success"]), "day command executes")
	_assert(world_hud._current_day_night_state == WorldStatusHUD.DayNightState.DAY, "day command updates HUD state")
	_assert(bool(console.execute_command("night")["success"]), "night command executes")
	_assert(world_hud._current_day_night_state == WorldStatusHUD.DayNightState.NIGHT, "night command updates HUD state")
	_assert(bool(console.execute_command("weather rain")["success"]), "supported weather command executes")
	_assert(world_hud._current_weather_id == "rain", "weather command updates HUD state")
	_assert(bool(console.execute_command("notification magic A portal opens")["success"]), "notification command accepts multi-word text")
	for index in range(6):
		console._append_output("History entry %d" % index)
	await process_frame
	await process_frame
	_assert(output_scroll.get_v_scroll_bar().max_value > 0.0, "console retains older history in a scrollable output area")
	_assert(is_equal_approx(
		output_scroll.scroll_vertical,
		maxf(0.0, output_scroll.get_v_scroll_bar().max_value - output_scroll.get_v_scroll_bar().page)
	), "console history automatically scrolls to the bottom after output is appended")
	command_input.text = "help"
	command_input.text_submitted.emit("help")
	await process_frame
	await process_frame
	_assert(is_equal_approx(
		output_scroll.scroll_vertical,
		maxf(0.0, output_scroll.get_v_scroll_bar().max_value - output_scroll.get_v_scroll_bar().page)
	), "console scrolls to the bottom after a command and its result are displayed")
	_assert(world_hud._event_queue.any(func(entry: Dictionary) -> bool: return entry["message"] == "A portal opens"), "notification is published through World Status HUD")

	_assert(not bool(console.execute_command("weather fog")["success"]), "unsupported weather is rejected")
	_assert(not bool(console.execute_command("heal -5")["success"]), "invalid healing amount is rejected")
	_assert(not bool(console.execute_command("unknown command")["success"]), "unknown command returns an error")

	main.queue_free()
	current_scene = null
	await process_frame
	if _failures.is_empty():
		print("PASS: developer console tests")
		quit(0)
	else:
		for failure in _failures:
			push_error(failure)
		quit(1)


func _assert(condition: bool, message: String) -> void:
	if not condition:
		_failures.append("FAIL: " + message)
