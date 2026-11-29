# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends Control
class_name PlayerHUD

const ResourceBarScript = preload("res://scripts/ui/resource_bar.gd")
const HotbarSlotScript = preload("res://scripts/ui/hotbar_slot.gd")

const HEALTH_COLOR := Color("#4F8A5B")
const MANA_COLOR := Color("#397FA6")
const ENERGY_COLOR := Color("#9066C7")
const GOLD_COLOR := Color("#F0D9A8")

@export var player_path: NodePath = ^"../../Player"

var _health_bar: HUDResourceBar
var _mana_bar: HUDResourceBar
var _energy_bar: HUDResourceBar
var _health_component: HealthComponent


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_hud()
	_connect_health_component()


func _build_hud() -> void:
	var status_layout := HBoxContainer.new()
	status_layout.anchor_left = 0.0
	status_layout.anchor_top = 1.0
	status_layout.anchor_right = 0.0
	status_layout.anchor_bottom = 1.0
	status_layout.offset_left = 28.0
	status_layout.offset_top = -176.0
	status_layout.offset_right = 510.0
	status_layout.offset_bottom = -24.0
	status_layout.add_theme_constant_override("separation", 14)
	add_child(status_layout)

	var portrait_column := Control.new()
	portrait_column.custom_minimum_size = Vector2(112, 136)
	status_layout.add_child(portrait_column)

	var portrait := PanelContainer.new()
	portrait.position = Vector2(0.0, 0.0)
	portrait.size = Vector2(112.0, 112.0)
	portrait.add_theme_stylebox_override("panel", _make_panel_style(Color("#58413A"), GOLD_COLOR, 18))
	portrait_column.add_child(portrait)

	var portrait_label := Label.new()
	portrait_label.text = "HERO"
	portrait_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	portrait_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	portrait_label.add_theme_font_size_override("font_size", 20)
	portrait_label.add_theme_color_override("font_color", Color("#E9E2CC"))
	portrait.add_child(portrait_label)

	# Overlay the badge across the portrait's bottom edge, centered horizontally.
	var level_badge := PanelContainer.new()
	level_badge.position = Vector2(37.0, 100.0)
	level_badge.size = Vector2(38.0, 24.0)
	level_badge.add_theme_stylebox_override("panel", _make_panel_style(Color("#34262A"), GOLD_COLOR, 9))
	portrait_column.add_child(level_badge)

	var level_label := Label.new()
	level_label.text = "1"
	level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	level_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	level_label.add_theme_font_size_override("font_size", 14)
	level_label.add_theme_color_override("font_color", Color("#F0D9A8"))
	level_badge.add_child(level_label)

	var resources := VBoxContainer.new()
	resources.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	resources.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	resources.add_theme_constant_override("separation", 8)
	status_layout.add_child(resources)

	_health_bar = ResourceBarScript.new()
	_health_bar.configure(HEALTH_COLOR, 100.0, 100.0)
	resources.add_child(_health_bar)

	_mana_bar = ResourceBarScript.new()
	_mana_bar.configure(MANA_COLOR, 100.0, 100.0)
	resources.add_child(_mana_bar)

	_energy_bar = ResourceBarScript.new()
	_energy_bar.configure(ENERGY_COLOR, 100.0, 100.0)
	resources.add_child(_energy_bar)

	_build_hotbar()


func _build_hotbar() -> void:
	var hotbar := HBoxContainer.new()
	hotbar.anchor_left = 0.5
	hotbar.anchor_top = 1.0
	hotbar.anchor_right = 0.5
	hotbar.anchor_bottom = 1.0
	hotbar.offset_left = -250.0
	hotbar.offset_top = -92.0
	hotbar.offset_right = 250.0
	hotbar.offset_bottom = -24.0
	hotbar.add_theme_constant_override("separation", 9)
	add_child(hotbar)

	var skill_accents: Array[Color] = [
		Color("#DB80B5"), Color("#65B9E8"), Color("#8BCB83"),
		Color("#DB80B5"), Color("#F0D9A8")
	]
	for index in range(5):
		var skill_slot: HUDHotbarSlot = HotbarSlotScript.new()
		skill_slot.configure(str(index + 1), "✦", skill_accents[index])
		hotbar.add_child(skill_slot)

	for _index in range(2):
		var item_slot: HUDHotbarSlot = HotbarSlotScript.new()
		item_slot.configure("ITEM", "◇", GOLD_COLOR)
		hotbar.add_child(item_slot)


func _connect_health_component() -> void:
	var player := get_node_or_null(player_path)
	if player == null:
		push_warning("PlayerHUD could not find its configured player node.")
		return

	_health_component = player.get_node_or_null("HealthComponent") as HealthComponent
	if _health_component == null:
		push_warning("PlayerHUD could not find the player's HealthComponent.")
		return

	_health_component.health_changed.connect(_on_health_changed)
	_health_bar.set_values(_health_component.current_health, _health_component.maximum_health)


func _on_health_changed(current: float, maximum: float) -> void:
	_health_bar.set_values(current, maximum)


func _make_panel_style(background: Color, border: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(3)
	style.set_corner_radius_all(radius)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.5)
	style.shadow_size = 5
	return style
