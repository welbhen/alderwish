# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends Control
class_name WorldStatusHUD

const HUDTextStyle = preload("res://scripts/ui/hud_text_style.gd")

signal day_night_state_changed(state: int)
signal day_count_changed(day_count: int)
signal weather_state_changed(weather_id: String)
signal location_changed(location_name: String)
signal compass_heading_changed(screen_angle: float)
signal objective_changed(objective: String, quest_title: String)
signal event_published(category: int, priority: int, message: String)

enum DayNightState { DAY, NIGHT }
enum EventPriority { NORMAL, IMPORTANT, CRITICAL }
enum EventCategory { NOTIFICATION, POSITIVE, IMPORTANT, DISCOVERY, MAGIC, CRITICAL }

const ASSET_ROOT := "res://assets/ui/world_status/"
const ICON_PATHS := {
	"day": ASSET_ROOT + "icons/icon_day_sun.png",
	"night": ASSET_ROOT + "icons/icon_night_moon.png",
	"cloudy": ASSET_ROOT + "icons/icon_weather_cloudy.png",
	"rain": ASSET_ROOT + "icons/icon_weather_rain.png",
	"snow": ASSET_ROOT + "icons/icon_weather_snow.png",
	"storm": ASSET_ROOT + "icons/icon_weather_storm.png",
	"compass": ASSET_ROOT + "icons/icon_compass.png",
	"notification": ASSET_ROOT + "icons/icon_warning.png",
	"positive": ASSET_ROOT + "icons/icon_discovery_star.png",
	"important": ASSET_ROOT + "icons/icon_warning.png",
	"discovery": ASSET_ROOT + "icons/icon_discovery_star.png",
	"magic": ASSET_ROOT + "icons/icon_magic.png",
	"critical": ASSET_ROOT + "icons/icon_warning.png",
}
const LOCATION_TYPE_ICON_PATHS := {
	"sand_desert": ASSET_ROOT + "locations/location_sand_desert.png",
	"snow": ASSET_ROOT + "locations/location_snow.png",
	"city": ASSET_ROOT + "locations/location_city.png",
	"forest": ASSET_ROOT + "locations/location_forest.png",
	"mountains": ASSET_ROOT + "locations/location_mountains.png",
	"ruins_dungeon": ASSET_ROOT + "locations/location_ruins_dungeon.png",
}

@export var camera_path: NodePath = NodePath("../../CameraRig/Camera3D")
@export_range(0.1, 2.0, 0.05) var celestial_crossfade_seconds: float = 0.45
@export_range(1, 4, 1) var visible_event_capacity: int = 4
@export_range(1, 99999, 1) var initial_day_count: int = 1
@export var show_preview_content: bool = true

var _camera: Camera3D
var _root: VBoxContainer
var _main_badge: PanelContainer
var _weather_label: Label
var _weather_fallback: Label
var _day_count_label: Label
var _notifications_panel: PanelContainer
var _celestial_day: TextureRect
var _celestial_night: TextureRect
var _weather_icon: TextureRect
var _compass_icon: TextureRect
var _objective_label: Label
var _quest_label: Label
var _objective_panel: PanelContainer
var _event_panel: PanelContainer
var _event_list: VBoxContainer
var _event_queue: Array[Dictionary] = []
var _active_tweens: Dictionary = {}
var _last_compass_angle: float = INF
var _current_day_night_state: int = DayNightState.DAY
var _current_day_count: int = 1
var _current_weather_id: String = ""
var _current_location_name: String = ""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_camera = get_node_or_null(camera_path) as Camera3D
	_build_hud()
	set_day_night_state(DayNightState.DAY, false)
	set_weather_state("")
	set_day_count(initial_day_count)
	set_location("")
	set_current_objective("")
	if show_preview_content:
		_show_preview_content()


func _process(delta: float) -> void:
	_update_compass_heading()
	_update_event_lifetimes(delta)


## World/time systems call this with their authoritative DAY/NIGHT state.
func set_day_night_state(state: int, animate: bool = true) -> void:
	if state < DayNightState.DAY or state > DayNightState.NIGHT:
		push_warning("WorldStatusHUD received an unsupported day/night state.")
		return
	_current_day_night_state = state
	var day_target := 1.0 if state == DayNightState.DAY else 0.0
	var night_target := 1.0 - day_target
	if not is_instance_valid(_celestial_day) or not is_instance_valid(_celestial_night):
		return
	if _active_tweens.has("celestial"):
		(_active_tweens["celestial"] as Tween).kill()
	if animate:
		var tween := create_tween().set_parallel(true)
		tween.tween_property(_celestial_day, "modulate:a", day_target, celestial_crossfade_seconds)
		tween.tween_property(_celestial_night, "modulate:a", night_target, celestial_crossfade_seconds)
		_active_tweens["celestial"] = tween
	else:
		_celestial_day.modulate.a = day_target
		_celestial_night.modulate.a = night_target
	day_night_state_changed.emit(state)


## Weather systems pass a supported icon key; an empty/unknown key hides the indicator.
func set_weather_state(weather_id: String) -> void:
	_current_weather_id = weather_id.strip_edges().to_lower()
	var path: String = ICON_PATHS.get(_current_weather_id, "")
	_weather_icon.texture = _load_texture(path)
	var has_supported_weather := not _current_weather_id.is_empty() and ICON_PATHS.has(_current_weather_id)
	_weather_icon.visible = has_supported_weather and _weather_icon.texture != null
	_weather_fallback.text = _weather_glyph(_current_weather_id)
	_weather_fallback.visible = has_supported_weather and _weather_icon.texture == null
	_weather_label.text = _current_weather_id.capitalize() if has_supported_weather else ""
	_weather_label.visible = has_supported_weather
	if has_supported_weather and _weather_icon.texture == null:
		push_warning("WorldStatusHUD could not load weather icon; using text fallback: " + path)
	weather_state_changed.emit(_current_weather_id)


func _weather_glyph(weather_id: String) -> String:
	match weather_id:
		"cloudy":
			return "☁"
		"rain":
			return "☂"
		"snow":
			return "❄"
		"storm":
			return "ϟ"
		_:
			return ""


## Area/biome systems provide a display name. An optional icon supports future variants.
func set_location(location_name: String, _location_texture: Texture2D = null) -> void:
	# Location names are retained as HUD state for discovery/event publishers, but
	# intentionally are not displayed in the Main Badge.
	_current_location_name = location_name.strip_edges()
	location_changed.emit(_current_location_name)


## World/time systems supply the authoritative in-world day number.
func set_day_count(day_count: int) -> void:
	if day_count < 1:
		push_warning("WorldStatusHUD ignored a day count below one.")
		return
	_current_day_count = day_count
	if is_instance_valid(_day_count_label):
		_day_count_label.text = "Day %d" % _current_day_count
	day_count_changed.emit(_current_day_count)


## The HUD observes the camera; it never rotates or controls it.
func set_camera(camera: Camera3D) -> void:
	_camera = camera
	_last_compass_angle = INF


## Quest/tracking systems own objective selection and progression.
func set_current_objective(objective: String, quest_title: String = "") -> void:
	var clean_objective := objective.strip_edges()
	_objective_label.text = clean_objective
	_objective_label.visible = not clean_objective.is_empty()
	_quest_label.text = quest_title.strip_edges()
	_quest_label.visible = not _quest_label.text.is_empty() and not clean_objective.is_empty()
	_objective_panel.visible = not clean_objective.is_empty()
	_notifications_panel.visible = _has_notification_content()
	objective_changed.emit(clean_objective, _quest_label.text)


## Gameplay publishers submit concise presentation events; the HUD evaluates no gameplay rules.
func publish_event(
	category: int,
	priority: int,
	message: String,
	duration_override: float = -1.0,
	aggregation_key: String = ""
) -> void:
	_enqueue_event(category, priority, message, duration_override, aggregation_key)


## Publish an area discovery in the Recent Events feed using its authored location illustration.
## location_type must be one of: sand_desert, snow, city, forest, mountains, ruins_dungeon.
func publish_location_discovery(
	location_type: String,
	location_name: String,
	subtitle: String = "",
	duration_override: float = 8.0
) -> void:
	var key := location_type.strip_edges().to_lower()
	var illustration_path: String = LOCATION_TYPE_ICON_PATHS.get(key, "")
	if illustration_path.is_empty() or not ResourceLoader.exists(illustration_path):
		push_warning("WorldStatusHUD received an unsupported or unavailable location illustration: " + key)
		return
	var clean_name := location_name.strip_edges()
	if clean_name.is_empty():
		return
	_enqueue_event(
		EventCategory.DISCOVERY,
		EventPriority.IMPORTANT,
		clean_name,
		duration_override,
		"location:" + key,
		"location_discovery",
		subtitle.strip_edges(),
		illustration_path
	)


func _enqueue_event(
	category: int,
	priority: int,
	message: String,
	duration_override: float,
	aggregation_key: String,
	event_type: String = "message",
	subtitle: String = "",
	illustration_path: String = ""
) -> void:
	if category < EventCategory.NOTIFICATION or category > EventCategory.CRITICAL:
		push_warning("WorldStatusHUD ignored an unsupported event category.")
		return
	if priority < EventPriority.NORMAL or priority > EventPriority.CRITICAL:
		push_warning("WorldStatusHUD ignored an unsupported event priority.")
		return
	var clean_message := message.strip_edges()
	if clean_message.is_empty():
		return
	var duration := duration_override if duration_override > 0.0 else _default_event_duration(priority)
	if not is_finite(duration) or duration <= 0.0:
		return
	if not aggregation_key.is_empty():
		for entry in _event_queue:
			if entry["aggregation_key"] == aggregation_key and entry["message"] == clean_message:
				entry["remaining"] = maxf(float(entry["remaining"]), duration)
				_rebuild_event_feed()
				event_published.emit(category, priority, clean_message)
				return
	_event_queue.append({
		"type": event_type,
		"category": category,
		"priority": priority,
		"message": clean_message,
		"subtitle": subtitle,
		"illustration_path": illustration_path,
		"remaining": duration,
		"duration": duration,
		"aggregation_key": aggregation_key,
		"sequence": Time.get_ticks_msec(),
	})
	_event_queue.sort_custom(_event_precedes)
	_trim_event_queue()
	_rebuild_event_feed()
	event_published.emit(category, priority, clean_message)

func clear_events() -> void:
	_event_queue.clear()
	_rebuild_event_feed()


func _show_preview_content() -> void:
	# Temporary scene-only sample data so the HUD can be visually reviewed
	# before world clock, weather, and quest systems are integrated.
	set_day_night_state(DayNightState.DAY, false)
	set_weather_state("cloudy")
	set_current_objective("Reach the old watchtower and light its beacon.", "A Light in the Mist")
	publish_location_discovery(
		"forest",
		"Discovered: Whispering Woods",
		"Ancient paths awaken beneath the canopy",
		3600.0
	)
	publish_event(
		EventCategory.POSITIVE,
		EventPriority.NORMAL,
		"The village gate is now open.",
		3600.0,
		"preview:village-gate"
	)
	publish_event(
		EventCategory.MAGIC,
		EventPriority.NORMAL,
		"A distant presence stirs beyond the trees.",
		3600.0,
		"preview:presence"
	)


func _build_hud() -> void:
	_root = VBoxContainer.new()
	_root.name = "WorldStatusLayout"
	_root.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_root.anchor_left = 1.0
	_root.anchor_right = 1.0
	_root.anchor_top = 0.0
	_root.anchor_bottom = 0.0
	_root.offset_left = -500.0
	_root.offset_top = 18.0
	_root.offset_right = -12.0
	_root.add_theme_constant_override("separation", 8)
	add_child(_root)

	_build_main_badge()
	_build_notifications_panel()


func _build_main_badge() -> void:
	_main_badge = PanelContainer.new()
	_main_badge.name = "MainBadge"
	_main_badge.size_flags_horizontal = Control.SIZE_SHRINK_END
	_main_badge.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_root.add_child(_main_badge)

	var content := HBoxContainer.new()
	content.name = "MainBadgeContent"
	content.add_theme_constant_override("separation", 10)
	_main_badge.add_child(content)

	# The celestial card is intentionally smaller than the PlayerHUD portrait.
	var celestial_card := PanelContainer.new()
	celestial_card.name = "DayNightCard"
	celestial_card.custom_minimum_size = Vector2(88.0, 88.0)
	celestial_card.size = Vector2(88.0, 88.0)
	celestial_card.add_theme_stylebox_override(
		"panel",
		_make_hero_card_style()
	)
	content.add_child(celestial_card)

	var celestial_center := CenterContainer.new()
	celestial_center.name = "DayNightCenter"
	celestial_card.add_child(celestial_center)

	var celestial_stack := Control.new()
	celestial_stack.name = "DayNightIndicator"
	celestial_stack.custom_minimum_size = Vector2(62.0, 62.0)
	celestial_center.add_child(celestial_stack)
	_celestial_day = _make_icon_texture_rect("DayIcon", Vector2(62.0, 62.0))
	_celestial_day.texture = _load_texture(ICON_PATHS["day"])
	_celestial_day.position = Vector2.ZERO
	celestial_stack.add_child(_celestial_day)
	_celestial_night = _make_icon_texture_rect("NightIcon", Vector2(62.0, 62.0))
	_celestial_night.texture = _load_texture(ICON_PATHS["night"])
	celestial_stack.add_child(_celestial_night)

	var status_panel := PanelContainer.new()
	status_panel.name = "WorldStatusDetails"
	status_panel.custom_minimum_size = Vector2(340.0, 88.0)
	status_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	status_panel.add_theme_stylebox_override("panel", _make_surface_style())
	content.add_child(status_panel)

	var details := HBoxContainer.new()
	details.name = "WorldStatusDetailsContent"
	details.alignment = BoxContainer.ALIGNMENT_CENTER
	details.add_theme_constant_override("separation", 12)
	status_panel.add_child(details)

	var day_counter_center := CenterContainer.new()
	day_counter_center.name = "DayCounterCenter"
	day_counter_center.custom_minimum_size.x = 76.0
	details.add_child(day_counter_center)
	_day_count_label = Label.new()
	_day_count_label.name = "DayCounter"
	_day_count_label.text = "Day 1"
	_day_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_day_count_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	HUDTextStyle.apply_outline(_day_count_label)
	_day_count_label.add_theme_font_size_override("font_size", 19)
	_day_count_label.add_theme_color_override("font_color", Color("#E9E2CC"))
	day_counter_center.add_child(_day_count_label)

	var weather_stack := HBoxContainer.new()
	weather_stack.name = "WeatherIndicator"
	weather_stack.custom_minimum_size = Vector2(112.0, 48.0)
	weather_stack.alignment = BoxContainer.ALIGNMENT_CENTER
	weather_stack.add_theme_constant_override("separation", 8)
	details.add_child(weather_stack)
	var weather_visual := CenterContainer.new()
	weather_visual.custom_minimum_size = Vector2(48.0, 48.0)
	weather_stack.add_child(weather_visual)
	_weather_icon = _make_icon_texture_rect("WeatherIcon", Vector2(48.0, 48.0))
	weather_visual.add_child(_weather_icon)
	_weather_fallback = Label.new()
	_weather_fallback.name = "WeatherFallback"
	HUDTextStyle.apply_outline(_weather_fallback)
	_weather_fallback.add_theme_font_size_override("font_size", 36)
	_weather_fallback.add_theme_color_override("font_color", Color("#E9E2CC"))
	_weather_fallback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_weather_fallback.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_weather_fallback.visible = false
	weather_visual.add_child(_weather_fallback)
	_weather_label = Label.new()
	_weather_label.name = "WeatherLabel"
	_weather_label.text = "Cloudy"
	_weather_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	HUDTextStyle.apply_outline(_weather_label, HUDTextStyle.SMALL_OUTLINE_SIZE)
	_weather_label.add_theme_font_size_override("font_size", 14)
	_weather_label.add_theme_color_override("font_color", Color("#E9E2CC"))
	weather_stack.add_child(_weather_label)

	var compass_center := CenterContainer.new()
	compass_center.name = "CompassCenter"
	compass_center.custom_minimum_size = Vector2(64.0, 64.0)
	details.add_child(compass_center)
	var compass_pivot := Control.new()
	compass_pivot.name = "CompassPivot"
	compass_pivot.custom_minimum_size = Vector2(64.0, 64.0)
	compass_pivot.size = Vector2(64.0, 64.0)
	compass_center.add_child(compass_pivot)
	_compass_icon = _make_icon_texture_rect("CompassIcon", Vector2(64.0, 64.0))
	_compass_icon.texture = _load_texture(ICON_PATHS["compass"])
	_compass_icon.position = Vector2.ZERO
	_compass_icon.size = Vector2(64.0, 64.0)
	_compass_icon.pivot_offset = Vector2(32.0, 32.0)
	compass_pivot.add_child(_compass_icon)


func _make_hero_card_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#58413A")
	style.border_color = Color("#FFE8B0")
	style.set_border_width_all(3)
	style.set_corner_radius_all(18)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.5)
	style.shadow_size = 5
	return style


func _build_notifications_panel() -> void:
	_notifications_panel = PanelContainer.new()
	_notifications_panel.name = "NotificationsPanel"
	_notifications_panel.custom_minimum_size = Vector2(438.0, 0.0)
	_notifications_panel.size_flags_horizontal = Control.SIZE_SHRINK_END
	_notifications_panel.add_theme_stylebox_override("panel", _make_surface_style())
	_root.add_child(_notifications_panel)
	_event_panel = _notifications_panel

	var content := VBoxContainer.new()
	content.name = "NotificationsContent"
	content.add_theme_constant_override("separation", 7)
	_notifications_panel.add_child(content)

	_objective_panel = PanelContainer.new()
	_objective_panel.name = "CurrentQuestRow"
	var objective_style := StyleBoxFlat.new()
	objective_style.bg_color = Color("#2A4E3E", 0.22)
	objective_style.set_corner_radius_all(7)
	objective_style.content_margin_left = 8.0
	objective_style.content_margin_right = 8.0
	objective_style.content_margin_top = 6.0
	objective_style.content_margin_bottom = 6.0
	_objective_panel.add_theme_stylebox_override("panel", objective_style)
	content.add_child(_objective_panel)

	var objective_row := HBoxContainer.new()
	objective_row.name = "CurrentQuestContent"
	objective_row.add_theme_constant_override("separation", 10)
	_objective_panel.add_child(objective_row)

	var quest_icon := _make_icon_texture_rect("QuestIcon", Vector2(28.0, 28.0))
	quest_icon.texture = _load_texture(ASSET_ROOT + "icons/icon_quest_scroll.png")
	objective_row.add_child(quest_icon)

	var objective_text_stack := VBoxContainer.new()
	objective_text_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	objective_text_stack.add_theme_constant_override("separation", 1)
	objective_row.add_child(objective_text_stack)

	_quest_label = Label.new()
	_quest_label.name = "QuestTitle"
	HUDTextStyle.apply_outline(_quest_label, HUDTextStyle.SMALL_OUTLINE_SIZE)
	_quest_label.add_theme_font_size_override("font_size", 14)
	_quest_label.add_theme_color_override("font_color", Color("#D5E3D0"))
	_quest_label.visible = false
	objective_text_stack.add_child(_quest_label)

	_objective_label = Label.new()
	_objective_label.name = "ObjectiveText"
	HUDTextStyle.apply_outline(_objective_label)
	_objective_label.add_theme_font_size_override("font_size", 17)
	_objective_label.add_theme_color_override("font_color", Color("#F0D9A8"))
	_objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_objective_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	objective_text_stack.add_child(_objective_label)

	_event_list = VBoxContainer.new()
	_event_list.name = "TemporaryNotifications"
	_event_list.add_theme_constant_override("separation", 5)
	content.add_child(_event_list)

	_notifications_panel.visible = false
	_objective_panel.visible = false


func _make_surface_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#233030", 0.30)
	style.set_corner_radius_all(12)
	style.content_margin_left = 16.0
	style.content_margin_right = 16.0
	style.content_margin_top = 12.0
	style.content_margin_bottom = 12.0
	return style


func _make_icon_texture_rect(node_name: String, minimum_size: Vector2) -> TextureRect:
	var icon := TextureRect.new()
	icon.name = node_name
	icon.custom_minimum_size = minimum_size
	icon.size = minimum_size
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


func _load_texture(path: String) -> Texture2D:
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D


func _update_compass_heading() -> void:
	if not is_instance_valid(_camera) or not is_instance_valid(_compass_icon):
		return
	# Compare world north with the camera's horizontal screen axes. Removing
	# pitch prevents vertical camera tilt from skewing the compass heading.
	var angle := _calculate_compass_angle(_camera)
	if is_finite(angle) and not is_equal_approx(angle, _last_compass_angle):
		_compass_icon.rotation = angle
		_last_compass_angle = angle
		compass_heading_changed.emit(angle)


func _calculate_compass_angle(camera: Camera3D) -> float:
	var camera_forward := -camera.global_basis.z
	camera_forward.y = 0.0
	if camera_forward.length_squared() < 0.000001:
		return 0.0
	camera_forward = camera_forward.normalized()
	var camera_right := camera.global_basis.x
	camera_right.y = 0.0
	camera_right = camera_right.normalized()
	var world_north := Vector3.FORWARD
	return atan2(world_north.dot(camera_right), world_north.dot(camera_forward))


func _default_event_duration(priority: int) -> float:
	match priority:
		EventPriority.IMPORTANT:
			return 6.0
		EventPriority.CRITICAL:
			return 8.0
		_:
			return 4.0


func _event_precedes(a: Dictionary, b: Dictionary) -> bool:
	if a["priority"] != b["priority"]:
		return int(a["priority"]) > int(b["priority"])
	return int(a["sequence"]) > int(b["sequence"])


func _trim_event_queue() -> void:
	while _event_queue.size() > visible_event_capacity:
		var removable_index := -1
		for index in range(_event_queue.size() - 1, -1, -1):
			if int(_event_queue[index]["priority"]) < EventPriority.CRITICAL:
				removable_index = index
				break
		if removable_index == -1:
			# Critical events are never silently discarded. In the exceptional
			# case where all retained events are critical, temporarily exceed
			# the visual capacity rather than lose important player feedback.
			break
		_event_queue.remove_at(removable_index)


func _update_event_lifetimes(delta: float) -> void:
	if _event_queue.is_empty():
		return
	var changed := false
	for index in range(_event_queue.size() - 1, -1, -1):
		var entry: Dictionary = _event_queue[index]
		entry["remaining"] = float(entry["remaining"]) - delta
		if float(entry["remaining"]) <= 0.0:
			_event_queue.remove_at(index)
			changed = true
	if changed:
		_rebuild_event_feed()


func _rebuild_event_feed() -> void:
	for child in _event_list.get_children():
		child.queue_free()
	_event_panel.visible = _has_notification_content()
	for entry in _event_queue:
		var is_location_discovery: bool = entry.get("type", "message") == "location_discovery"
		var row := Control.new()
		row.custom_minimum_size.y = 68.0 if is_location_discovery else 40.0
		var content := HBoxContainer.new()
		content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		content.offset_left = 8.0
		content.offset_right = -8.0
		content.add_theme_constant_override("separation", 10)
		content.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(content)
		if is_location_discovery:
			var illustration := _make_icon_texture_rect("LocationIllustration", Vector2(52.0, 52.0))
			illustration.texture = _load_texture(str(entry["illustration_path"]))
			illustration.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			content.add_child(illustration)
			var text_stack := VBoxContainer.new()
			text_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			text_stack.alignment = BoxContainer.ALIGNMENT_CENTER
			text_stack.add_theme_constant_override("separation", 1)
			content.add_child(text_stack)
			var title := Label.new()
			title.text = str(entry["message"])
			HUDTextStyle.apply_outline(title)
			title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			title.add_theme_font_size_override("font_size", 16)
			title.add_theme_color_override("font_color", _category_color(int(entry["category"])))
			text_stack.add_child(title)
			var subtitle := Label.new()
			subtitle.text = str(entry["subtitle"])
			HUDTextStyle.apply_outline(subtitle, HUDTextStyle.SMALL_OUTLINE_SIZE)
			subtitle.visible = not subtitle.text.is_empty()
			subtitle.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			subtitle.add_theme_font_size_override("font_size", 13)
			subtitle.add_theme_color_override("font_color", Color("#E9E2CC"))
			text_stack.add_child(subtitle)
		else:
			var icon := _make_icon_texture_rect("EventIcon", Vector2(24.0, 24.0))
			var icon_key: String = _category_key(int(entry["category"]))
			icon.texture = _load_texture(ICON_PATHS[icon_key])
			content.add_child(icon)
			var message := Label.new()
			message.text = str(entry["message"])
			HUDTextStyle.apply_outline(message)
			message.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			message.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			message.add_theme_font_size_override("font_size", 16)
			message.add_theme_color_override("font_color", _category_color(int(entry["category"])))
			content.add_child(message)
		_event_list.add_child(row)
		var fade_delay := maxf(0.0, float(entry["remaining"]) - 0.7)
		var fade := create_tween()
		fade.tween_interval(fade_delay)
		fade.tween_property(row, "modulate:a", 0.0, minf(0.7, float(entry["remaining"])))


func _has_notification_content() -> bool:
	return _objective_panel.visible or not _event_queue.is_empty()


func _category_color(category: int) -> Color:
	match category:
		EventCategory.DISCOVERY, EventCategory.IMPORTANT:
			return Color("#A8E0FA")
		EventCategory.CRITICAL:
			return Color("#FF9696")
		EventCategory.POSITIVE:
			return Color("#A5F0AD")
		EventCategory.MAGIC:
			return Color("#D7B7FF")
		_:
			return Color("#F4EBDD")


func _category_key(category: int) -> String:
	match category:
		EventCategory.POSITIVE:
			return "positive"
		EventCategory.IMPORTANT:
			return "important"
		EventCategory.DISCOVERY:
			return "discovery"
		EventCategory.MAGIC:
			return "magic"
		EventCategory.CRITICAL:
			return "critical"
		_:
			return "notification"
