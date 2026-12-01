# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends Control
class_name WorldStatusHUD

signal day_night_state_changed(state: int)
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
	"location": ASSET_ROOT + "icons/icon_location.png",
	"compass": ASSET_ROOT + "icons/icon_compass.png",
	"notification": ASSET_ROOT + "icons/icon_warning.png",
	"positive": ASSET_ROOT + "icons/icon_discovery_star.png",
	"important": ASSET_ROOT + "icons/icon_warning.png",
	"discovery": ASSET_ROOT + "icons/icon_discovery_star.png",
	"magic": ASSET_ROOT + "icons/icon_magic.png",
	"critical": ASSET_ROOT + "icons/icon_warning.png",
}
const LOCATION_IMAGE_PATHS := {
	"sand_desert": ASSET_ROOT + "locations/location_sand_desert.png",
	"snow": ASSET_ROOT + "locations/location_snow.png",
	"city": ASSET_ROOT + "locations/location_city.png",
	"forest": ASSET_ROOT + "locations/location_forest.png",
	"mountains": ASSET_ROOT + "locations/location_mountains.png",
	"ruins_dungeon": ASSET_ROOT + "locations/location_ruins_dungeon.png",
}
const PANEL_PATHS := {
	EventCategory.NOTIFICATION: ASSET_ROOT + "panels/panel_event_notification.png",
	EventCategory.POSITIVE: ASSET_ROOT + "panels/panel_event_positive.png",
	EventCategory.IMPORTANT: ASSET_ROOT + "panels/panel_event_important.png",
	EventCategory.DISCOVERY: ASSET_ROOT + "panels/panel_event_discovery.png",
	EventCategory.MAGIC: ASSET_ROOT + "panels/panel_event_magic.png",
	EventCategory.CRITICAL: ASSET_ROOT + "panels/panel_event_critical.png",
}

@export var camera_path: NodePath = NodePath("../../CameraRig/Camera3D")
@export_range(0.1, 2.0, 0.05) var celestial_crossfade_seconds: float = 0.45
@export_range(1, 4, 1) var visible_event_capacity: int = 4
@export var objective_panel_size := Vector2(480.0, 45.0)
@export var event_feed_size := Vector2(480.0, 220.0)
@export var indicator_icon_size := Vector2(42.0, 42.0)
@export var compass_icon_size := Vector2(42.0, 42.0)

var _camera: Camera3D
var _root: VBoxContainer
var _top_row: HBoxContainer
var _celestial_day: TextureRect
var _celestial_night: TextureRect
var _weather_icon: TextureRect
var _location_icon: TextureRect
var _location_label: Label
var _compass_icon: TextureRect
var _objective_label: Label
var _quest_label: Label
var _objective_panel: TextureRect
var _event_panel: TextureRect
var _event_list: VBoxContainer
var _context_container: HBoxContainer
var _event_queue: Array[Dictionary] = []
var _active_tweens: Dictionary = {}
var _context_icons: Dictionary = {}
var _last_compass_angle: float = INF
var _current_day_night_state: int = DayNightState.DAY
var _current_weather_id: String = ""
var _current_location_name: String = ""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_camera = get_node_or_null(camera_path) as Camera3D
	_build_hud()
	set_day_night_state(DayNightState.DAY, false)
	set_weather_state("")
	set_location("")
	set_current_objective("")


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
	_weather_icon.visible = _weather_icon.texture != null
	weather_state_changed.emit(_current_weather_id)


## Area/biome systems provide a display name. An optional icon supports future variants.
func set_location(location_name: String, location_texture: Texture2D = null) -> void:
	_current_location_name = location_name.strip_edges()
	_location_label.text = _current_location_name
	_location_label.visible = not _current_location_name.is_empty()
	if location_texture != null:
		_location_icon.texture = location_texture
	else:
		_location_icon.texture = _load_texture(ICON_PATHS["location"])
	_location_icon.visible = not _current_location_name.is_empty() and _location_icon.texture != null
	location_changed.emit(_current_location_name)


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
	objective_changed.emit(clean_objective, _quest_label.text)


## Add/remove contextual indicators without reserving permanent slots for inactive states.
func set_contextual_indicator(identifier: String, texture: Texture2D, tooltip: String = "") -> void:
	var key := identifier.strip_edges()
	if key.is_empty() or texture == null:
		return
	var icon: TextureRect = _context_icons.get(key) as TextureRect
	if icon == null:
		icon = _make_icon_texture_rect("Context_" + key, indicator_icon_size)
		_context_container.add_child(icon)
		_context_icons[key] = icon
	icon.texture = texture
	icon.tooltip_text = tooltip
	icon.visible = true


func clear_contextual_indicator(identifier: String) -> void:
	var icon: TextureRect = _context_icons.get(identifier) as TextureRect
	if icon != null:
		icon.visible = false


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
## location_id must be one of: sand_desert, snow, city, forest, mountains, ruins_dungeon.
func publish_location_discovery(
	location_id: String,
	location_name: String,
	subtitle: String = "",
	duration_override: float = 8.0
) -> void:
	var key := location_id.strip_edges().to_lower()
	var illustration_path: String = LOCATION_IMAGE_PATHS.get(key, "")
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
\tif not aggregation_key.is_empty():
\t\tfor entry in _event_queue:
\t\t\tif entry["aggregation_key"] == aggregation_key and entry["message"] == clean_message:
\t\t\t\tentry["remaining"] = maxf(float(entry["remaining"]), duration)
\t\t\t\t_rebuild_event_feed()
\t\t\t\tevent_published.emit(category, priority, clean_message)
\t\t\t\treturn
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
	_root.offset_right = -24.0
	_root.add_theme_constant_override("separation", 8)
	add_child(_root)

	_top_row = HBoxContainer.new()
	_top_row.name = "WorldIndicators"
	_top_row.alignment = BoxContainer.ALIGNMENT_END
	_top_row.add_theme_constant_override("separation", 8)
	_root.add_child(_top_row)

	var celestial_frame := PanelContainer.new()
	celestial_frame.name = "DayNightFrame"
	celestial_frame.custom_minimum_size = Vector2(74.0, 74.0)
	var frame_style := StyleBoxFlat.new()
	frame_style.bg_color = Color("#263A42")
	frame_style.border_color = Color("#F0D9A8")
	frame_style.set_border_width_all(3)
	frame_style.set_corner_radius_all(12)
	celestial_frame.add_theme_stylebox_override("panel", frame_style)
	_top_row.add_child(celestial_frame)
	var celestial_stack := Control.new()
	celestial_stack.custom_minimum_size = Vector2(64.0, 64.0)
	celestial_frame.add_child(celestial_stack)
	_celestial_day = _make_icon_texture_rect("DayIcon", Vector2(60.0, 60.0))
	_celestial_day.texture = _load_texture(ICON_PATHS["day"])
	_celestial_day.position = Vector2(2.0, 2.0)
	celestial_stack.add_child(_celestial_day)
	_celestial_night = _make_icon_texture_rect("NightIcon", Vector2(60.0, 60.0))
	_celestial_night.texture = _load_texture(ICON_PATHS["night"])
	_celestial_night.position = Vector2(2.0, 2.0)
	celestial_stack.add_child(_celestial_night)

	_weather_icon = _make_icon_texture_rect("WeatherIcon", indicator_icon_size)
	_top_row.add_child(_weather_icon)
	_location_icon = _make_icon_texture_rect("LocationIcon", indicator_icon_size)
	_top_row.add_child(_location_icon)
	_location_label = Label.new()
	_location_label.custom_minimum_size.x = 110.0
	_location_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_location_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_location_label.add_theme_color_override("font_color", Color("#E9E2CC"))
	_location_label.add_theme_font_size_override("font_size", 16)
	_top_row.add_child(_location_label)
	_compass_icon = _make_icon_texture_rect("CompassIcon", compass_icon_size)
	_compass_icon.texture = _load_texture(ICON_PATHS["compass"])
	_top_row.add_child(_compass_icon)
	_context_container = HBoxContainer.new()
	_context_container.name = "ContextualIndicators"
	_context_container.add_theme_constant_override("separation", 4)
	_top_row.add_child(_context_container)

	_objective_panel = _make_panel_texture("CurrentObjectivePanel", ASSET_ROOT + "panels/panel_current_objective.png", objective_panel_size)
	_root.add_child(_objective_panel)
	var objective_stack := VBoxContainer.new()
	objective_stack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	objective_stack.offset_left = 14.0
	objective_stack.offset_right = -14.0
	objective_stack.offset_top = 4.0
	objective_stack.offset_bottom = -4.0
	objective_stack.alignment = BoxContainer.ALIGNMENT_CENTER
	objective_stack.add_theme_constant_override("separation", 0)
	_objective_panel.add_child(objective_stack)
	var objective_heading := Label.new()
	objective_heading.text = "CURRENT OBJECTIVE"
	objective_heading.add_theme_font_size_override("font_size", 10)
	objective_heading.add_theme_color_override("font_color", Color("#F0D9A8"))
	objective_stack.add_child(objective_heading)
	_quest_label = Label.new()
	_quest_label.add_theme_font_size_override("font_size", 10)
	_quest_label.add_theme_color_override("font_color", Color("#B8C6B5"))
	objective_stack.add_child(_quest_label)
	_objective_label = Label.new()
	_objective_label.add_theme_font_size_override("font_size", 14)
	_objective_label.add_theme_color_override("font_color", Color("#E9E2CC"))
	_objective_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	objective_stack.add_child(_objective_label)

	_event_panel = _make_panel_texture("RecentEventsPanel", ASSET_ROOT + "panels/panel_recent_events.png", event_feed_size)
	_root.add_child(_event_panel)
	var event_stack := VBoxContainer.new()
	event_stack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	event_stack.offset_left = 12.0
	event_stack.offset_right = -12.0
	event_stack.offset_top = 8.0
	event_stack.offset_bottom = -8.0
	event_stack.add_theme_constant_override("separation", 3)
	_event_panel.add_child(event_stack)
	var event_heading := Label.new()
	event_heading.text = "RECENT EVENTS"
	event_heading.add_theme_font_size_override("font_size", 10)
	event_heading.add_theme_color_override("font_color", Color("#F0D9A8"))
	event_stack.add_child(event_heading)
	_event_list = VBoxContainer.new()
	_event_list.add_theme_constant_override("separation", 2)
	event_stack.add_child(_event_list)
	_event_panel.visible = false


func _make_icon_texture_rect(node_name: String, minimum_size: Vector2) -> TextureRect:
	var icon := TextureRect.new()
	icon.name = node_name
	icon.custom_minimum_size = minimum_size
	icon.size = minimum_size
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


func _make_panel_texture(node_name: String, path: String, minimum_size: Vector2) -> TextureRect:
	var panel := TextureRect.new()
	panel.name = node_name
	panel.custom_minimum_size = minimum_size
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	panel.stretch_mode = TextureRect.STRETCH_SCALE
	panel.texture = _load_texture(path)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return panel


func _load_texture(path: String) -> Texture2D:
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D


func _update_compass_heading() -> void:
	if not is_instance_valid(_camera) or not is_instance_valid(_compass_icon):
		return
	# Project world north into camera space; the authored compass point faces screen-up.
	var north_in_camera := _camera.global_basis.inverse() * Vector3.FORWARD
	var angle := atan2(north_in_camera.x, north_in_camera.y)
	if is_finite(angle) and not is_equal_approx(angle, _last_compass_angle):
		_compass_icon.rotation = angle
		_last_compass_angle = angle
		compass_heading_changed.emit(angle)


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
		_event_queue.pop_back()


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
	_event_panel.visible = not _event_queue.is_empty()
	for entry in _event_queue:
		var is_location_discovery: bool = entry.get("type", "message") == "location_discovery"
		var row := Control.new()
		row.custom_minimum_size.y = 62.0 if is_location_discovery else 34.0
		var panel_path: String = PANEL_PATHS.get(int(entry["category"]), PANEL_PATHS[EventCategory.NOTIFICATION])
		var background := TextureRect.new()
		background.texture = _load_texture(panel_path)
		background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		background.stretch_mode = TextureRect.STRETCH_SCALE
		background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		background.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(background)
		var content := HBoxContainer.new()
		content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		content.offset_left = 8.0
		content.offset_right = -8.0
		content.add_theme_constant_override("separation", 8)
		content.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(content)
		if is_location_discovery:
			var illustration := _make_icon_texture_rect("LocationIllustration", Vector2(48.0, 48.0))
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
			title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			title.add_theme_font_size_override("font_size", 13)
			title.add_theme_color_override("font_color", Color("#F0D9A8"))
			text_stack.add_child(title)
			var subtitle := Label.new()
			subtitle.text = str(entry["subtitle"])
			subtitle.visible = not subtitle.text.is_empty()
			subtitle.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			subtitle.add_theme_font_size_override("font_size", 10)
			subtitle.add_theme_color_override("font_color", Color("#E9E2CC"))
			text_stack.add_child(subtitle)
		else:
			var icon := _make_icon_texture_rect("EventIcon", Vector2(20.0, 20.0))
			var icon_key: String = _category_key(int(entry["category"]))
			icon.texture = _load_texture(ICON_PATHS[icon_key])
			content.add_child(icon)
			var message := Label.new()
			message.text = str(entry["message"])
			message.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			message.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			message.add_theme_font_size_override("font_size", 12)
			message.add_theme_color_override("font_color", Color("#E9E2CC"))
			content.add_child(message)
		_event_list.add_child(row)
		var fade_delay := maxf(0.0, float(entry["remaining"]) - 0.7)
		var fade := create_tween()
		fade.tween_interval(fade_delay)
		fade.tween_property(row, "modulate:a", 0.0, minf(0.7, float(entry["remaining"])))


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
