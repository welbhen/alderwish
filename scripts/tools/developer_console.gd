# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends Control
class_name DeveloperConsole

const PANEL_COLOR := Color("#233030", 0.30)
const TEXT_COLOR := Color("#E9E2CC")
const SUCCESS_COLOR := Color("#9DD49D")
const ERROR_COLOR := Color("#E68A8A")
const PANEL_WIDTH := 438.0
const ENEMY_SCENES := {
	"dummy_regular_enemy": "res://scenes/enemies/dummy_regular_enemy.tscn",
	"dummy_boss_enemy": "res://scenes/enemies/dummy_boss_enemy.tscn",
}
const WEATHER_TYPES := ["cloudy", "rain", "snow", "storm"]

@export var initially_visible := true
@export var world_status_hud_path: NodePath = NodePath("../WorldStatusHUD")

var _panel: PanelContainer
var _output: RichTextLabel
var _command_input: LineEdit
var _history: Array[String] = []
var _output_scroll: ScrollContainer
var _history_index := -1
var _world_status_hud: WorldStatusHUD
var _game_settings: Node


func _ready() -> void:
	_build_console()
	_world_status_hud = get_node_or_null(world_status_hud_path) as WorldStatusHUD
	_game_settings = get_node_or_null("/root/GameSettings")
	if _game_settings == null:
		push_error("DeveloperConsole requires the GameSettings autoload.")
		visible = false
		return
	_game_settings.connect("developer_console_enabled_changed", _on_developer_mode_changed)
	visible = initially_visible
	_refresh_developer_mode()
	if visible:
		call_deferred("_focus_input")


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var key := event as InputEventKey
		if key.pressed and not key.echo and key.keycode == KEY_ESCAPE:
			_close_console()
			get_viewport().set_input_as_handled()
			return
	if event is InputEventMouseButton:
		var mouse_button := event as InputEventMouseButton
		if mouse_button.pressed and mouse_button.button_index == MOUSE_BUTTON_LEFT:
			var panel_rect := Rect2(_panel.global_position, _panel.size)
			if not panel_rect.has_point(mouse_button.position):
				_close_console()


func _close_console() -> void:
	visible = false
	_command_input.release_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key := event as InputEventKey
		if key.pressed and not key.echo and key.keycode == KEY_QUOTELEFT:
			if not _is_developer_mode_enabled():
				return
			visible = not visible
			if visible:
				_command_input.grab_focus()
			else:
				_close_console()
			get_viewport().set_input_as_handled()
			return

	if not visible or not event is InputEventKey:
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	if key_event.keycode == KEY_UP:
		_navigate_history(-1)
		get_viewport().set_input_as_handled()
	elif key_event.keycode == KEY_DOWN:
		_navigate_history(1)
		get_viewport().set_input_as_handled()


func _build_console() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel = PanelContainer.new()
	_panel.name = "ConsolePanel"
	_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_panel.anchor_left = 0.0
	_panel.anchor_right = 0.0
	_panel.offset_left = 12.0
	_panel.offset_top = 18.0
	_panel.offset_right = PANEL_WIDTH + 12.0
	_panel.custom_minimum_size = Vector2(PANEL_WIDTH, 0.0)
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL_COLOR
	style.set_corner_radius_all(8)
	style.content_margin_left = 12.0
	style.content_margin_right = 12.0
	style.content_margin_top = 10.0
	style.content_margin_bottom = 10.0
	_panel.add_theme_stylebox_override("panel", style)
	add_child(_panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 6)
	_panel.add_child(layout)
	var heading := Label.new()
	heading.text = "Developer Console"
	heading.add_theme_color_override("font_color", TEXT_COLOR)
	heading.add_theme_font_size_override("font_size", 15)
	layout.add_child(heading)
	_output_scroll = ScrollContainer.new()
	_output_scroll.name = "OutputScroll"
	_output_scroll.custom_minimum_size = Vector2(0.0, 48.0)
	_output_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_output_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_output_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	layout.add_child(_output_scroll)
	_output = RichTextLabel.new()
	_output.name = "Output"
	_output.bbcode_enabled = true
	_output.fit_content = true
	_output.scroll_active = false
	_output.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_output.add_theme_color_override("default_color", TEXT_COLOR)
	_output.add_theme_font_size_override("normal_font_size", 13)
	_output_scroll.add_child(_output)
	_command_input = LineEdit.new()
	_command_input.name = "CommandInput"
	_command_input.placeholder_text = "Enter command..."
	_command_input.add_theme_color_override("font_color", TEXT_COLOR)
	_command_input.add_theme_font_size_override("font_size", 14)
	_command_input.mouse_default_cursor_shape = Control.CURSOR_IBEAM
	_command_input.mouse_entered.connect(_on_command_input_mouse_entered)
	_command_input.mouse_exited.connect(_on_command_input_mouse_exited)
	_command_input.text_submitted.connect(_on_command_submitted)
	layout.add_child(_command_input)
	_append_output("[color=#9DD49D]Developer mode enabled. Type 'help' for commands.[/color]")


func _on_command_submitted(raw_command: String) -> void:
	var command := raw_command.strip_edges()
	_command_input.clear()
	if command.is_empty():
		return
	_history.append(command)
	_history_index = _history.size()
	_append_output("[color=#E9D6A8]> %s[/color]" % command.c_escape())
	var result := execute_command(command)
	var color := SUCCESS_COLOR if bool(result.get("success", false)) else ERROR_COLOR
	_append_output("[color=%s]%s[/color]" % [color.to_html(), str(result.get("message", "" )).c_escape()])
	_command_input.grab_focus()


func execute_command(raw_command: String) -> Dictionary:
	var parts := raw_command.strip_edges().split(" ", false, 2)
	if parts.is_empty() or parts[0].is_empty():
		return _failure("Enter a command.")
	var command := parts[0].to_lower()
	match command:
		"help":
			return _success("Commands: heal, spawn, give, notification, day, night, weather, spell, level_up, level_down, skill. See docs/development/DEVELOPER_CONSOLE_COMMANDS.md.")
		"heal":
			return _execute_heal(parts)
		"spawn":
			return _execute_spawn(parts)
		"notification":
			return _execute_notification(parts)
		"day":
			return _execute_day_night(WorldStatusHUD.DayNightState.DAY)
		"night":
			return _execute_day_night(WorldStatusHUD.DayNightState.NIGHT)
		"weather":
			return _execute_weather(parts)
		"spell":
			return _execute_spell(parts)
		"give", "level_up", "level_down", "skill":
			return _failure("'%s' is registered but its gameplay system is not implemented yet." % command)
		_:
			return _failure("Unknown command '%s'. Type 'help' for available commands." % command)


func _execute_spell(parts: PackedStringArray) -> Dictionary:
	if parts.size() < 2:
		return _failure("Usage: spell add <spell_id> OR spell add_all.")
	var progression := _get_player_spell_progression()
	if progression == null:
		return _failure("Player spell progression is not available.")

	match parts[1].to_lower():
		"add":
			if parts.size() != 3:
				return _failure("Usage: spell add <spell_id>.")
			var spell_id := StringName(parts[2].to_lower())
			if not SpellCatalogue.has_spell(spell_id):
				return _failure("Unknown spell ID: %s." % parts[2])
			if not progression.discover_spell(spell_id):
				return _failure("Spell '%s' is already discovered." % spell_id)
			return _success("Discovered spell '%s'." % spell_id)
		"add_all":
			if parts.size() != 2:
				return _failure("Usage: spell add_all.")
			var discovered_count := progression.discover_all()
			if discovered_count == 0:
				return _success("All catalogue spells are already discovered.")
			return _success("Discovered %d spell(s)." % discovered_count)
		_:
			return _failure("Usage: spell add <spell_id> OR spell add_all.")


func _execute_heal(parts: PackedStringArray) -> Dictionary:
	if parts.size() < 2:
		return _failure("Usage: heal <amount> OR heal <enemy_id> <amount>.")
	var target: Node
	var amount_text: String
	if parts.size() == 2:
		target = _get_player_health()
		amount_text = parts[1]
	else:
		target = _find_enemy_health(parts[1])
		amount_text = parts[2]
	if target == null:
		return _failure("The requested health component could not be found.")
	var amount := amount_text.to_float()
	if not amount_text.is_valid_float() or not is_finite(amount) or amount <= 0.0:
		return _failure("Healing amount must be a positive number.")
	var before := float(target.get("current_health"))
	target.call("heal", amount)
	var after := float(target.get("current_health"))
	if is_equal_approx(before, after):
		return _failure("No healing applied (target may be at full health or dead).")
	return _success("Restored %.1f health." % (after - before))


func _execute_spawn(parts: PackedStringArray) -> Dictionary:
	if parts.size() != 2:
		return _failure("Usage: spawn <enemy_id|item_id>.")
	var scene_path: String = ENEMY_SCENES.get(parts[1].to_lower(), "")
	if scene_path.is_empty():
		return _failure("Unknown enemy ID or item spawning is not available: %s." % parts[1])
	var packed := load(scene_path) as PackedScene
	var actor := packed.instantiate()
	var player := _get_player()
	if player == null:
		actor.free()
		return _failure("Player is not available.")
	var forward := -player.global_basis.z
	forward.y = 0.0
	if forward.is_zero_approx():
		forward = Vector3.FORWARD
	get_tree().current_scene.add_child(actor)
	actor.global_position = player.global_position + forward.normalized() * 2.5
	return _success("Spawned %s in front of the player." % parts[1])


func _execute_notification(parts: PackedStringArray) -> Dictionary:
	if parts.size() < 3:
		return _failure("Usage: notification <type> <text>.")
	if _world_status_hud == null:
		return _failure("World Status HUD is not available.")
	var type := parts[1].to_lower()
	var category := WorldStatusHUD.EventCategory.NOTIFICATION
	match type:
		"notification": category = WorldStatusHUD.EventCategory.NOTIFICATION
		"positive": category = WorldStatusHUD.EventCategory.POSITIVE
		"important": category = WorldStatusHUD.EventCategory.IMPORTANT
		"discovery": category = WorldStatusHUD.EventCategory.DISCOVERY
		"magic": category = WorldStatusHUD.EventCategory.MAGIC
		"critical": category = WorldStatusHUD.EventCategory.CRITICAL
		_: return _failure("Unknown notification type '%s'." % type)
	_world_status_hud.publish_event(category, WorldStatusHUD.EventPriority.NORMAL, parts[2])
	return _success("Published %s notification." % type)


func _execute_day_night(state: int) -> Dictionary:
	if _world_status_hud == null:
		return _failure("World Status HUD is not available.")
	_world_status_hud.set_day_night_state(state)
	return _success("Changed celestial display to %s." % ("day" if state == WorldStatusHUD.DayNightState.DAY else "night"))


func _execute_weather(parts: PackedStringArray) -> Dictionary:
	if parts.size() != 2 or not WEATHER_TYPES.has(parts[1].to_lower()):
		return _failure("Usage: weather <cloudy|rain|snow|storm>.")
	if _world_status_hud == null:
		return _failure("World Status HUD is not available.")
	_world_status_hud.set_weather_state(parts[1].to_lower())
	return _success("Weather display changed to %s." % parts[1].to_lower())


func _get_player() -> Node3D:
	var gameplay_scene := get_tree().current_scene
	if gameplay_scene == null:
		return null
	return gameplay_scene.get_node_or_null("Player") as Node3D


func _get_player_spell_progression() -> PlayerSpellProgression:
	var player := _get_player()
	return player.get_node_or_null("SpellProgression") as PlayerSpellProgression if player != null else null


func _get_player_health() -> HealthComponent:
	var player := _get_player()
	return player.get_node_or_null("HealthComponent") as HealthComponent if player != null else null


func _find_enemy_health(enemy_id: String) -> HealthComponent:
	var enemy_paths := {
		"dummy_regular_enemy": NodePath("DummyRegularEnemy"),
		"dummy_boss_enemy": NodePath("DummyBossEnemy"),
	}
	var path: NodePath = enemy_paths.get(enemy_id.to_lower(), NodePath())
	if path.is_empty():
		return null
	var gameplay_scene := get_tree().current_scene
	if gameplay_scene == null:
		return null
	var enemy := gameplay_scene.get_node_or_null(path)
	if enemy == null:
		return null
	return enemy.get_node_or_null("HealthComponent") as HealthComponent


func _navigate_history(direction: int) -> void:
	if _history.is_empty():
		return
	_history_index = clampi(_history_index + direction, 0, _history.size())
	_command_input.text = _history[_history_index] if _history_index < _history.size() else ""
	_command_input.caret_column = _command_input.text.length()


func _append_output(message: String) -> void:
	_output.append_text(message + "\n")
	_scroll_output_to_bottom.call_deferred()


func _refresh_developer_mode() -> void:
	if not _is_developer_mode_enabled():
		visible = false


func _is_developer_mode_enabled() -> bool:
	return _game_settings != null and bool(_game_settings.get("developer_console_enabled"))


func _on_developer_mode_changed(enabled: bool) -> void:
	visible = enabled
	if enabled:
		_focus_input()


func _focus_input() -> void:
	if is_instance_valid(_command_input) and visible:
		_command_input.grab_focus()


func _success(message: String) -> Dictionary:
	return {"success": true, "message": message}


func _failure(message: String) -> Dictionary:
	return {"success": false, "message": message}


func _on_command_input_mouse_entered() -> void:
	var pointer := get_node_or_null("../PointerPresenter") as PointerPresenter
	if pointer != null:
		pointer.set_text_input_hovered(true)


func _on_command_input_mouse_exited() -> void:
	var pointer := get_node_or_null("../PointerPresenter") as PointerPresenter
	if pointer != null:
		pointer.set_text_input_hovered(false)


func _scroll_output_to_bottom() -> void:
	# RichTextLabel recalculates its content height during the next layout pass.
	await get_tree().process_frame
	if not is_instance_valid(_output_scroll):
		return
	var vertical_scrollbar := _output_scroll.get_v_scroll_bar()
	var maximum_scroll := vertical_scrollbar.max_value - vertical_scrollbar.page
	_output_scroll.scroll_vertical = int(maxf(0.0, maximum_scroll))
