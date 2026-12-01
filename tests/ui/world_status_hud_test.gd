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

	_test_objective_contract(hud)
	_test_weather_contract(hud)
	_test_event_priority_and_capacity(hud)
	_test_event_validation(hud)

	hud.queue_free()
	await process_frame
	if _failures.is_empty():
		print("PASS: world status HUD tests")
		quit(0)
	else:
		for failure in _failures:
			push_error(failure)
		quit(1)


func _test_objective_contract(hud: WorldStatusHUD) -> void:
	hud.set_current_objective("Find the old shrine", "The Forgotten Forest")
	_assert(hud._objective_panel.visible, "active objective panel is visible")
	_assert(hud._objective_label.text == "Find the old shrine", "objective text is supplied by the caller")
	_assert(hud._quest_label.text == "The Forgotten Forest", "optional quest title is presented separately")
	hud.set_current_objective("")
	_assert(not hud._objective_panel.visible, "empty objective hides the panel instead of inventing content")


func _test_weather_contract(hud: WorldStatusHUD) -> void:
	hud.set_weather_state("rain")
	_assert(hud._weather_icon.visible, "rain uses its supported weather icon")
	hud.set_weather_state("unsupported_weather")
	_assert(not hud._weather_icon.visible, "unsupported weather state hides the indicator")
	hud.set_weather_state("")
	_assert(not hud._weather_icon.visible, "unavailable weather hides the indicator")


func _test_event_priority_and_capacity(hud: WorldStatusHUD) -> void:
	hud.visible_event_capacity = 3
	hud.publish_event(WorldStatusHUD.EventCategory.NOTIFICATION, WorldStatusHUD.EventPriority.NORMAL, "Normal one")
	hud.publish_event(WorldStatusHUD.EventCategory.NOTIFICATION, WorldStatusHUD.EventPriority.NORMAL, "Normal two")
	hud.publish_event(WorldStatusHUD.EventCategory.NOTIFICATION, WorldStatusHUD.EventPriority.NORMAL, "Normal three")
	hud.publish_event(WorldStatusHUD.EventCategory.CRITICAL, WorldStatusHUD.EventPriority.CRITICAL, "Critical")
	_assert(hud._event_queue.size() == 3, "event queue respects configured visible capacity")
	_assert(hud._event_queue[0]["message"] == "Critical", "critical event is ordered ahead of normal events")
	_assert(hud._event_queue.any(func(entry: Dictionary) -> bool: return entry["message"] == "Critical"), "normal events do not evict a critical event")


func _test_event_validation(hud: WorldStatusHUD) -> void:
	var previous_size := hud._event_queue.size()
	hud.publish_event(WorldStatusHUD.EventCategory.NOTIFICATION, WorldStatusHUD.EventPriority.NORMAL, "   ")
	_assert(hud._event_queue.size() == previous_size, "empty event messages are ignored")
	hud.publish_event(999, WorldStatusHUD.EventPriority.NORMAL, "Invalid category")
	_assert(hud._event_queue.size() == previous_size, "unsupported event categories are ignored")


func _assert(condition: bool, message: String) -> void:
	if not condition:
		_failures.append("FAIL: " + message)
