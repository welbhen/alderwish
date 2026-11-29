# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends Control
class_name BossHealthBar

const BAR_SIZE := Vector2(640.0, 24.0)
const TOTAL_SIZE := Vector2(640.0, 44.0)
const NAME_COLOR := Color("#F0D9A8")
const FILL_COLOR := Color("#C94B4B")
const FRAME_COLOR := Color("#B18A55")
const BACKGROUND_COLOR := Color("#30251F")

@export_range(0.0, 1.0, 0.01) var health_transition_duration: float = 0.2

var _health_component: HealthComponent
var _encounter_active: bool = false
var _name_label: Label
var _health_fill: ProgressBar
var _health_tween: Tween


func _ready() -> void:
	custom_minimum_size = TOTAL_SIZE
	_build_visual()
	_refresh_visibility()


## Bind the boss's authoritative health source. The bar never owns health.
func bind_health_component(component: HealthComponent) -> void:
	if _health_component == component:
		return
	if is_instance_valid(_health_component):
		if _health_component.health_changed.is_connected(_on_health_changed):
			_health_component.health_changed.disconnect(_on_health_changed)
		if _health_component.died.is_connected(_on_health_component_died):
			_health_component.died.disconnect(_on_health_component_died)

	_health_component = component
	if not is_instance_valid(_health_component):
		_refresh_visibility()
		return

	_health_component.health_changed.connect(_on_health_changed)
	_health_component.died.connect(_on_health_component_died)
	_update_health_fill(
		_health_component.current_health,
		_health_component.maximum_health,
		false
	)
	_refresh_visibility()


## Update only when the owning encounter supplies a different boss name.
func set_display_name(boss_name: String) -> void:
	if is_instance_valid(_name_label):
		_name_label.text = boss_name
		_name_label.visible = not boss_name.strip_edges().is_empty()


## Encounter state is supplied by the encounter/presentation owner.
func set_encounter_active(active: bool) -> void:
	if _encounter_active == active:
		return
	_encounter_active = active
	_refresh_visibility()


func _build_visual() -> void:
	_name_label = Label.new()
	_name_label.name = "BossName"
	_name_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_name_label.offset_bottom = 18.0
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_name_label.add_theme_color_override("font_color", NAME_COLOR)
	_name_label.add_theme_color_override("font_outline_color", BACKGROUND_COLOR)
	_name_label.add_theme_constant_override("outline_size", 2)
	_name_label.add_theme_font_size_override("font_size", 16)
	_name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_name_label)

	var frame := Panel.new()
	frame.name = "Frame"
	frame.position = Vector2(0.0, 20.0)
	frame.size = BAR_SIZE
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var frame_style := StyleBoxFlat.new()
	frame_style.bg_color = BACKGROUND_COLOR
	frame_style.border_color = FRAME_COLOR
	frame_style.set_border_width_all(2)
	frame_style.set_corner_radius_all(4)
	frame.add_theme_stylebox_override("panel", frame_style)
	add_child(frame)

	_health_fill = ProgressBar.new()
	_health_fill.name = "HealthFill"
	_health_fill.position = Vector2(2.0, 22.0)
	_health_fill.size = Vector2(BAR_SIZE.x - 4.0, BAR_SIZE.y - 4.0)
	_health_fill.min_value = 0.0
	_health_fill.max_value = 1.0
	_health_fill.value = 1.0
	_health_fill.show_percentage = false
	_health_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = FILL_COLOR
	fill_style.set_corner_radius_all(2)
	_health_fill.add_theme_stylebox_override("fill", fill_style)

	var empty_style := StyleBoxFlat.new()
	empty_style.bg_color = BACKGROUND_COLOR
	empty_style.set_corner_radius_all(2)
	_health_fill.add_theme_stylebox_override("background", empty_style)
	add_child(_health_fill)


func _on_health_changed(current: float, maximum: float) -> void:
	_update_health_fill(current, maximum, true)
	_refresh_visibility()


func _on_health_component_died() -> void:
	_refresh_visibility()


func _refresh_visibility() -> void:
	if not is_inside_tree():
		return
	visible = (
		_encounter_active
		and is_instance_valid(_health_component)
		and not _health_component.is_dead
	)


func _update_health_fill(current: float, maximum: float, animate: bool) -> void:
	if not is_instance_valid(_health_fill):
		return

	var target_ratio := 0.0
	if maximum > 0.0:
		target_ratio = clampf(current / maximum, 0.0, 1.0)

	if is_instance_valid(_health_tween):
		_health_tween.kill()
	if not animate or health_transition_duration <= 0.0:
		_health_fill.value = target_ratio
		return

	_health_tween = create_tween()
	_health_tween.set_trans(Tween.TRANS_QUAD)
	_health_tween.set_ease(Tween.EASE_OUT)
	_health_tween.tween_property(
		_health_fill,
		"value",
		target_ratio,
		health_transition_duration
	)
