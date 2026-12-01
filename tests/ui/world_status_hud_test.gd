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
	root.add_child(hud)
	await process_frame

	_test_visual_hierarchy(hud)
	_test_day_count_contract(hud)
	_test_objective_contract(hud)
	_test_weather_contract(hud)
	_test_event_priority_and_capacity(hud)
	_test_event_validation(hud)
	await _test_event_aggregation(hud)
	_test_location_discovery(hud)

	hud.queue_free()
	await process_frame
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
	var badge_names: Array[String] = []
	for child in badge_content.get_children():
		if child is TextureRect or child is Control:
			badge_names.append(child.name)
	_assert(badge_names.has("DayNightIndicator"), "badge contains day/night indicator")
	_assert(badge_names.has("DayCounter"), "badge contains the Day X counter")
	_assert(badge_names.has("WeatherIcon"), "badge contains weather indicator")
	_assert(badge_names.has("CompassIcon"), "badge contains compass")
	_assert(not badge_names.has("LocationIcon"), "badge does not include a location indicator")
	var panel_style := hud._notifications_panel.get_theme_stylebox("panel") as StyleBoxFlat
	_assert(panel_style != null, "notifications panel uses a shared rounded surface")
	if panel_style != null:
		_assert(panel_style.bg_color.is_equal_approx(Color("#233030", 0.8)), "shared panel uses translucent green-charcoal")
	_assert(hud._objective_panel.get_parent() == hud._notifications_panel.get_child(0), "quest row is inside the shared notifications panel")
	_assert(hud._event_list.get_parent() == hud._notifications_panel.get_child(0), "temporary events share the notifications panel")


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
	_assert(hud._weather_icon.visible, "rain uses its supported weather icon")
	hud.set_weather_state("unsupported_weather")
	_assert(not hud._weather_icon.visible, "unsupported weather state hides the indicator")
	hud.set_weather_state("")
	_assert(not hud._weather_icon.visible, "unavailable weather hides the indicator")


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
		hud.clear_events()
	var previous_size := hud._event_queue.size()
	hud.publish_location_discovery("unknown_biome", "Unknown")
	_assert(hud._event_queue.size() == previous_size, "unsupported location illustrations are ignored")
	hud.publish_location_discovery("forest", "   ")
	_assert(hud._event_queue.size() == previous_size, "empty location names are ignored")


func _assert(condition: bool, message: String) -> void:
	if not condition:
		_failures.append("FAIL: " + message)
