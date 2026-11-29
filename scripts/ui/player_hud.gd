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
	var layout := VBoxContainer.new()
	layout.anchor_left = 0.0
	layout.anchor_top = 1.0
	layout.anchor_right = 0.0
	layout.anchor_bottom = 1.0
	layout.offset_left = 28.0
	layout.offset_top = -206.0
	layout.offset_right = 590.0
	layout.offset_bottom = -24.0
	layout.add_theme_constant_override("separation", 12)
	add_child(layout)

	var status_row := HBoxContainer.new()
	status_row.add_theme_constant_override("separation", 14)
	layout.add_child(status_row)

	var portrait := PanelContainer.new()
	portrait.custom_minimum_size = Vector2(112, 112)
	portrait.add_theme_stylebox_override("panel", _make_panel_style(Color("#58413A"), GOLD_COLOR, 28))
	status_row.add_child(portrait)

	var portrait_label := Label.new()
	portrait_label.text = "HERO"
	portrait_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	portrait_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	portrait_label.add_theme_font_size_override("font_size", 20)
	portrait_label.add_theme_color_override("font_color", Color("#E9E2CC"))
	portrait.add_child(portrait_label)

	var resources := VBoxContainer.new()
	resources.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	resources.add_theme_constant_override("separation", 5)
	status_row.add_child(resources)

	_health_bar = ResourceBarScript.new()
	_health_bar.configure("HEALTH", HEALTH_COLOR, 100.0, 100.0)
	resources.add_child(_health_bar)

	_mana_bar = ResourceBarScript.new()
	_mana_bar.configure("MANA · PLACEHOLDER", MANA_COLOR, 100.0, 100.0)
	resources.add_child(_mana_bar)

	_energy_bar = ResourceBarScript.new()
	_energy_bar.configure("ENERGY · PLACEHOLDER", ENERGY_COLOR, 100.0, 100.0)
	resources.add_child(_energy_bar)

	var hotbar := HBoxContainer.new()
	hotbar.add_theme_constant_override("separation", 9)
	layout.add_child(hotbar)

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
