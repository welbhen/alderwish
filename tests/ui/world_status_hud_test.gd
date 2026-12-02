# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends SceneTree

const HUDScene = preload("res://scenes/ui/world_status_hud.tscn")

var _failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var hud := HUDScene.instantiate() as WorldStatusHUD
	hud.show_preview_content = false
	root.add_child(hud)
	await process_frame

	_test_visual_hierarchy(hud)
	_test_compass_heading(hud)
	_test_day_count_contract(hud)
	_test_objective_contract(hud)
	_test_weather_contract(hud)
	_test_event_priority_and_capacity(hud)
	_test_event_validation(hud)
	await _test_event_aggregation(hud)
	_test_location_discovery(hud)

	hud.queue_free()
	await process_frame
	await _test_preview_content()
	if _failures.is_empty():
		print("PASS: world status HUD tests")
		quit(0)
	else:
		for failure in _failures:
			push_error(failure)
		quit(1)


func _test_visual_hierarchy(hud: WorldStatusHUD) -> void:
	_assert(hud._root.get_child_count() == 2, "HUD has only the main badge and notifications panel")
	_assert(hud._root.get_child(0).name == "MainBadge", "main badge is the first top-right component")
	_assert(hud._root.get_child(1).name == "NotificationsPanel", "notifications panel is stacked below the badge")
	var badge_content := hud._main_badge.get_child(0) as HBoxContainer
	var celestial_card := badge_content.get_node("DayNightCard") as PanelContainer
	_assert(celestial_card.custom_minimum_size == Vector2(88.0, 88.0), "day/night card uses the compact frame dimensions")
	var hero_style := celestial_card.get_theme_stylebox("panel") as StyleBoxFlat
	_assert(hero_style != null, "day/night card uses hero portrait styling")
	if hero_style != null:
		_assert(hero_style.bg_color.is_equal_approx(Color("#58413A")), "day/night card matches hero portrait fill")
		_assert(hero_style.border_color.is_equal_approx(Color("#F0D9A8")), "day/night card matches hero portrait border")
	var celestial_indicator := celestial_card.get_node("DayNightCenter/DayNightIndicator") as Control
	var day_icon := celestial_indicator.get_node("DayIcon") as TextureRect
	var night_icon := celestial_indicator.get_node("NightIcon") as TextureRect
	_assert(day_icon.custom_minimum_size == Vector2(62.0, 62.0), "sun icon is centered inside the compact frame")
	_assert(night_icon.custom_minimum_size == Vector2(62.0, 62.0), "moon icon is centered inside the compact frame")
	_assert(day_icon.texture != null and night_icon.texture != null, "both celestial textures are loaded")
	var status_panel := badge_content.get_node("WorldStatusDetails") as PanelContainer
	_assert(status_panel.custom_minimum_size == Vector2(340.0, 88.0), "status details panel matches the compact celestial frame height")
	_assert(hud._weather_icon.custom_minimum_size == Vector2(48.0, 48.0), "weather icon fits beside its label")
	_assert(hud._weather_label.get_parent() is HBoxContainer, "weather label is beside the icon")
	var details := badge_content.get_node("WorldStatusDetails/WorldStatusDetailsContent") as HBoxContainer
	_assert(details.alignment == BoxContainer.ALIGNMENT_CENTER, "status indicators are centered as a group")
	_assert(details.get_node("DayCounterCenter") is CenterContainer, "day counter is centered vertically")
	_assert(details.get_node("CompassCenter") is CenterContainer, "compass is centered vertically alongside the day and weather indicators")
	_assert(details.get_node("CompassCenter/CompassPivot").size == Vector2(64.0, 64.0), "compass rotation pivot keeps a fixed centered footprint")
	_assert(hud._notifications_panel.custom_minimum_size.x == 438.0, "notifications panel width matches the combined day/weather/compass badge")
	_assert(hud._main_badge.get_child(0).get_node("WorldStatusDetails").custom_minimum_size.x == 340.0, "status panel is compact")
	_assert(hud._compass_icon.custom_minimum_size == Vector2(64.0, 64.0), "compass has a compact display size")
	_assert(hud._compass_icon.pivot_offset == Vector2(32.0, 32.0), "compass rotates around its fixed center")
	_assert(hud._compass_icon.texture != null, "compass texture is loaded")
	_assert(hud._quest_label.get_theme_font_size("font_size") >= 14, "quest title uses readable typography")
	_assert(hud._objective_label.get_theme_font_size("font_size") >= 16, "objective uses readable typography")
	_assert(hud._weather_label.get_theme_font_size("font_size") >= 14, "weather label uses readable typography")
	_assert(hud._weather_label.get_theme_constant("outline_size") == HUDTextStyle.SMALL_OUTLINE_SIZE, "weather label uses the shared high-contrast outline")
	_assert(hud._day_count_label.get_theme_constant("outline_size") == HUDTextStyle.OUTLINE_SIZE, "day counter uses the shared high-contrast outline")
	_assert(hud._quest_label.get_theme_constant("outline_size") == HUDTextStyle.SMALL_OUTLINE_SIZE, "quest title uses the shared high-contrast outline")
	_assert(hud._objective_label.get_theme_constant("outline_size") == HUDTextStyle.OUTLINE_SIZE, "objective text uses the shared high-contrast outline")
	_assert(hud._objective_label.get_theme_constant("shadow_offset_y") == HUDTextStyle.SHADOW_OFFSET_Y, "objective text uses the shared drop shadow")
	_assert(badge_content.find_child("LocationIcon", true, false) == null, "badge does not include a location indicator")
	var panel_style := hud._notifications_panel.get_theme_stylebox("panel") as StyleBoxFlat
	_assert(panel_style != null, "notifications panel uses a shared rounded surface")
	if panel_style != null:
		_assert(panel_style.bg_color.is_equal_approx(Color("#18251F", 0.58)), "shared panel uses translucent green-charcoal")
	_assert(hud._objective_panel.get_parent() == hud._notifications_panel.get_child(0), "quest row is inside the shared notifications panel")
	_assert(hud._event_list.get_parent() == hud._notifications_panel.get_child(0), "temporary events share the notifications panel")
	var quest_row_style := hud._objective_panel.get_theme_stylebox("panel") as StyleBoxFlat
	_assert(quest_row_style != null and is_equal_approx(quest_row_style.bg_color.a, 0.42), "quest row background remains subtle")


func _test_compass_heading(hud: WorldStatusHUD) -> void:
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.rotation = Vector3.ZERO
	var north_facing_angle := hud._calculate_compass_angle(camera)
	_assert(is_zero_approx(north_facing_angle), "north-facing camera keeps the compass at zero rotation")
	camera.rotation.y = PI / 2.0
	var east_west_heading := hud._calculate_compass_angle(camera)
	_assert(is_equal_approx(absf(east_west_heading), PI / 2.0), "compass responds to horizontal camera yaw")
	camera.rotation.x = deg_to_rad(35.0)
	var pitched_heading := hud._calculate_compass_angle(camera)
	_assert(is_equal_approx(pitched_heading, east_west_heading), "camera pitch does not skew compass heading")
	camera.queue_free()


func _test_day_count_contract(hud: WorldStatusHUD) -> void:
	hud.set_day_count(12)
	_assert(hud._day_count_label.text == "Day 12", "day count updates through the public API")
	var previous_count := hud._current_day_count
	hud.set_day_count(0)
	_assert(hud._current_day_count == previous_count, "invalid day counts are ignored")


func _test_objective_contract(hud: WorldStatusHUD) -> void:
	hud.set_current_objective("Find the old shrine", "The Forgotten Forest")
	_assert(hud._objective_panel.visible, "active objective row is visible")
	_assert(hud._notifications_panel.visible, "shared notifications panel appears for an active objective")
	_assert(hud._objective_label.text == "Find the old shrine", "objective text is supplied by the caller")
	_assert(hud._objective_label.get_theme_color("font_color").is_equal_approx(Color("#F0D9A8")), "objective uses warm highlight text")
	_assert(hud._quest_label.text == "The Forgotten Forest", "optional quest title is presented separately")
	hud.set_current_objective("")
	_assert(not hud._objective_panel.visible, "empty objective hides the row instead of inventing content")
	_assert(not hud._notifications_panel.visible, "empty panel hides when no quest or events remain")


func _test_weather_contract(hud: WorldStatusHUD) -> void:
	hud.set_weather_state("rain")
	_assert(hud._weather_icon.visible or hud._weather_fallback.visible, "rain displays a weather texture or glyph fallback")
	_assert(hud._weather_label.visible and hud._weather_label.text == "Rain", "weather label is visible")
	_assert(hud._weather_icon.texture != null or not hud._weather_fallback.text.is_empty(), "weather indicator has visible artwork")
	hud.set_weather_state("unsupported_weather")
	_assert(not hud._weather_icon.visible, "unsupported weather state hides the weather texture")
	_assert(not hud._weather_fallback.visible, "unsupported weather state hides the fallback glyph")
	_assert(not hud._weather_label.visible, "unsupported weather state hides the weather label")
	hud.set_weather_state("")
	_assert(not hud._weather_icon.visible, "unavailable weather hides the weather texture")
	_assert(not hud._weather_fallback.visible, "unavailable weather hides the fallback glyph")
	_assert(not hud._weather_label.visible, "unavailable weather hides the weather label")


func _test_event_priority_and_capacity(hud: WorldStatusHUD) -> void:
	hud.clear_events()
	hud.visible_event_capacity = 3
	hud.publish_event(WorldStatusHUD.EventCategory.NOTIFICATION, WorldStatusHUD.EventPriority.NORMAL, "Normal one")
	hud.publish_event(WorldStatusHUD.EventCategory.NOTIFICATION, WorldStatusHUD.EventPriority.NORMAL, "Normal two")
	hud.publish_event(WorldStatusHUD.EventCategory.NOTIFICATION, WorldStatusHUD.EventPriority.NORMAL, "Normal three")
	hud.publish_event(WorldStatusHUD.EventCategory.CRITICAL, WorldStatusHUD.EventPriority.CRITICAL, "Critical")
	_assert(hud._event_queue.size() == 3, "event queue respects configured visible capacity")
	_assert(hud._event_queue[0]["message"] == "Critical", "critical event is ordered ahead of normal events")
	_assert(hud._event_queue.any(func(entry: Dictionary) -> bool: return entry["message"] == "Critical"), "normal events do not evict a critical event")
	_assert(hud._notifications_panel.visible, "shared panel appears when temporary notifications exist")

	hud.clear_events()
	for index in range(5):
		hud.publish_event(
			WorldStatusHUD.EventCategory.CRITICAL,
			WorldStatusHUD.EventPriority.CRITICAL,
			"Critical event %d" % index
		)
	_assert(hud._event_queue.size() == 5, "critical events are retained even when they exceed visible capacity")
	var all_events_are_critical := true
	for entry in hud._event_queue:
		if int(entry["priority"]) != WorldStatusHUD.EventPriority.CRITICAL:
			all_events_are_critical = false
			break
	_assert(all_events_are_critical, "queue overflow never discards a critical event")
	hud.clear_events()


func _test_event_validation(hud: WorldStatusHUD) -> void:
	var previous_size := hud._event_queue.size()
	hud.publish_event(WorldStatusHUD.EventCategory.NOTIFICATION, WorldStatusHUD.EventPriority.NORMAL, "   ")
	_assert(hud._event_queue.size() == previous_size, "empty event messages are ignored")
	hud.publish_event(999, WorldStatusHUD.EventPriority.NORMAL, "Invalid category")
	_assert(hud._event_queue.size() == previous_size, "unsupported event categories are ignored")


func _test_event_aggregation(hud: WorldStatusHUD) -> void:
	hud.clear_events()
	hud.publish_event(
		WorldStatusHUD.EventCategory.NOTIFICATION,
		WorldStatusHUD.EventPriority.NORMAL,
		"Repeated event",
		0.2,
		"repeat:test"
	)
	await process_frame
	var original_row_id := hud._event_list.get_child(0).get_instance_id()
	hud._event_queue[0]["remaining"] = 0.05

	hud.publish_event(
		WorldStatusHUD.EventCategory.NOTIFICATION,
		WorldStatusHUD.EventPriority.NORMAL,
		"Repeated event",
		5.0,
		"repeat:test"
	)
	_assert(hud._event_queue.size() == 1, "matching aggregated events reuse one queue entry")
	_assert(is_equal_approx(float(hud._event_queue[0]["remaining"]), 5.0), "aggregation extends the event lifetime")
	await process_frame
	_assert(hud._event_list.get_child_count() == 1, "aggregation keeps one rendered event row")
	if hud._event_list.get_child_count() == 1:
		var refreshed_row := hud._event_list.get_child(0)
		_assert(refreshed_row.get_instance_id() != original_row_id, "aggregation rebuilds the row and restarts its fade")
		_assert(refreshed_row.modulate.a > 0.9, "extended event remains fully visible after aggregation")


func _test_location_discovery(hud: WorldStatusHUD) -> void:
	hud.clear_events()
	var supported_locations := [
		"sand_desert",
		"snow",
		"city",
		"forest",
		"mountains",
		"ruins_dungeon",
	]
	for location_id in supported_locations:
		hud.publish_location_discovery(location_id, "New Region", "A newly discovered place")
		var discovery_event: Dictionary = {}
		for entry in hud._event_queue:
			if entry["type"] == "location_discovery" and entry["message"] == "New Region":
				discovery_event = entry
				break
		_assert(not discovery_event.is_empty(), "location discovery is represented as a dedicated event type")
		if not discovery_event.is_empty():
			_assert(
				str(discovery_event["illustration_path"]).ends_with("location_" + location_id + ".png"),
				"location discovery references the matching illustration"
			)
			var rendered_icon := _find_location_illustration(hud._event_list)
			_assert(rendered_icon != null, "location discovery renders its type-specific icon")
			if rendered_icon != null and rendered_icon.texture != null:
				_assert(
					rendered_icon.texture.resource_path.ends_with("location_" + location_id + ".png"),
					"rendered location icon matches the location type"
				)
		hud.clear_events()
	var previous_size := hud._event_queue.size()
	hud.publish_location_discovery("unknown_biome", "Unknown")
	_assert(hud._event_queue.size() == previous_size, "unsupported location illustrations are ignored")
	hud.publish_location_discovery("forest", "   ")
	_assert(hud._event_queue.size() == previous_size, "empty location names are ignored")


func _test_preview_content() -> void:
	var preview_hud := HUDScene.instantiate() as WorldStatusHUD
	root.add_child(preview_hud)
	await process_frame
	_assert(preview_hud.show_preview_content, "preview content is enabled by default for the main scene")
	_assert(preview_hud._current_weather_id == "cloudy", "preview sets cloudy weather")
	_assert(preview_hud._weather_icon.visible or preview_hud._weather_fallback.visible, "preview weather indicator is visible")
	_assert(preview_hud._compass_icon.texture != null, "preview compass texture is loaded")
	_assert(preview_hud._objective_label.text == "Reach the old watchtower and light its beacon.", "preview includes a sample quest objective")
	_assert(preview_hud._quest_label.text == "A Light in the Mist", "preview includes a sample quest title")
	_assert(preview_hud._event_queue.size() == 3, "preview includes three sample notifications")
	var preview_location_event: Dictionary = {}
	for entry in preview_hud._event_queue:
		if entry.get("type", "") == "location_discovery":
			preview_location_event = entry
			break
	_assert(not preview_location_event.is_empty(), "preview woodland discovery uses the location-discovery event type")
	if not preview_location_event.is_empty():
		_assert(
			str(preview_location_event["illustration_path"]).ends_with("location_forest.png"),
			"preview woodland discovery uses the forest location icon"
		)
		var preview_location_icon := _find_location_illustration(preview_hud._event_list)
		_assert(preview_location_icon != null and preview_location_icon.texture != null, "preview woodland discovery displays its forest icon")
	_assert(preview_hud._notifications_panel.visible, "preview notifications panel is visible")
	preview_hud.queue_free()
	await process_frame


func _find_location_illustration(event_list: VBoxContainer) -> TextureRect:
	for index in range(event_list.get_child_count() - 1, -1, -1):
		var row := event_list.get_child(index)
		if row.is_queued_for_deletion():
			continue
		var illustration := row.find_child("LocationIllustration", true, false) as TextureRect
		if illustration != null:
			return illustration
	return null


func _assert(condition: bool, message: String) -> void:
	if not condition:
		_failures.append("FAIL: " + message)
