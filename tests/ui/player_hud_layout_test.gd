# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends SceneTree

const PlayerHUDScene = preload("res://scenes/ui/player_hud.tscn")

var _failures: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var hud := PlayerHUDScene.instantiate() as PlayerHUD
	hud.player_path = NodePath("")
	root.add_child(hud)
	await process_frame
	await process_frame

	var status_layout := hud.get_node("StatusLayout") as HBoxContainer
	var portrait := hud.get_node("StatusLayout/PortraitColumn/Portrait") as Control
	var resources := hud.get_node("StatusLayout/Resources") as VBoxContainer
	var hotbar := hud.get_node("Hotbar") as HBoxContainer

	_expect(
		is_equal_approx(status_layout.position.y + status_layout.size.y, hotbar.position.y + hotbar.size.y),
		"status group and hotbar share the same bottom edge"
	)
	_expect(
		is_equal_approx(portrait.position.y + portrait.size.y, status_layout.size.y),
		"portrait bottom edge aligns with the status group baseline"
	)
	_expect(
		is_equal_approx(resources.position.y + resources.size.y, status_layout.size.y),
		"resource bars align with the status group baseline"
	)
	_expect(resources.alignment == BoxContainer.ALIGNMENT_END, "resource bars are bottom-aligned inside their group")
	var portrait_label := portrait.get_child(0) as Label
	_expect(portrait_label.get_theme_constant("outline_size") == HUDTextStyle.OUTLINE_SIZE, "portrait text uses the shared high-contrast outline")
	_expect(portrait_label.get_theme_constant("shadow_offset_y") == HUDTextStyle.SHADOW_OFFSET_Y, "portrait text uses the shared drop shadow")
	var level_badge := hud.get_node_or_null("StatusLayout/PortraitColumn/LevelBadge") as PanelContainer
	_expect(level_badge != null, "portrait column contains the level badge")
	if level_badge != null:
		var level_label := level_badge.get_child(0) as Label
		_expect(level_label != null, "level badge contains its text label")
		if level_label != null:
			_expect(level_label.get_theme_constant("outline_size") == HUDTextStyle.OUTLINE_SIZE, "level badge text uses the shared high-contrast outline")
			_expect(level_label.get_theme_constant("shadow_offset_y") == HUDTextStyle.SHADOW_OFFSET_Y, "level badge text uses the shared drop shadow")
	var hotbar_caption := hotbar.get_child(0).get_child(0).get_child(1) as Label
	_expect(hotbar_caption != null, "hotbar contains its text labels")
	if hotbar_caption != null:
		_expect(hotbar_caption.get_theme_constant("outline_size") == HUDTextStyle.SMALL_OUTLINE_SIZE, "hotbar text uses the shared high-contrast outline")

	hud.queue_free()
	if _failures == 0:
		print("Player HUD layout tests passed.")
		quit(0)
	else:
		push_error("%d player HUD layout test(s) failed." % _failures)
		quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures += 1
		push_error("FAIL: " + message)
