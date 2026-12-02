# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends Node3D
class_name EnemyHealthBar

const HUDTextStyle = preload("res://scripts/ui/hud_text_style.gd")

const VIEWPORT_SIZE := Vector2i(160, 30)
const BAR_SIZE := Vector2(112.0, 10.0)
const BAR_POSITION := Vector2(24.0, 18.0)
const NAME_COLOR := Color("#F0D9A8")
const FILL_COLOR := Color("#C94B4B")
const FRAME_COLOR := Color("#B18A55")
const BACKGROUND_COLOR := Color("#30251F")

@export_range(0.0, 2.0, 0.01) var vertical_offset: float = 0.25
@export_range(0.0, 1.0, 0.01) var health_transition_duration: float = 0.2
@export_range(1.0, 100.0, 0.1) var fallback_orthographic_size: float = 12.0
@export var health_component_path: NodePath
@export var display_name: String = "":
	set(value):
		display_name = value
		_update_display_name()

var _health_component: HealthComponent
var _settings_source: Node
var _has_taken_damage: bool = false
var _last_health: float = 0.0
var _health_viewport: SubViewport
var _health_fill: ProgressBar
var _name_label: Label
var _billboard: Sprite3D
var _health_tween: Tween


func _ready() -> void:
	position.y = vertical_offset
	_create_visual()
	_bind_health_component(get_node_or_null(health_component_path) as HealthComponent)
	# Keep a settings source injected before entering the tree; otherwise use the autoload.
	if not is_instance_valid(_settings_source):
		var game_settings := get_node_or_null("/root/GameSettings")
		if game_settings != null:
			_bind_settings_source(game_settings)
	_refresh_visibility()


func _process(_delta: float) -> void:
	_update_billboard_pixel_size()


## Bind an actor's authoritative health and presentation name. Rebinding disconnects old signals.
func bind_enemy(component: HealthComponent, enemy_name: String) -> void:
	set_display_name(enemy_name)
	_bind_health_component(component)


## Update only when the owning actor's display name changes; no per-frame lookup is required.
func set_display_name(enemy_name: String) -> void:
	display_name = enemy_name


## Bind an actor's authoritative health component. Rebinding disconnects old signals.
func bind_health_component(component: HealthComponent) -> void:
	_bind_health_component(component)


## Allow tests and composed actor scenes to provide the settings owner explicitly.
func bind_settings_source(settings: Node) -> void:
	_bind_settings_source(settings)
	_refresh_visibility()


func _bind_health_component(component: HealthComponent) -> void:
	if _health_component == component:
		return
	if is_instance_valid(_health_component):
		if _health_component.health_changed.is_connected(_on_health_changed):
			_health_component.health_changed.disconnect(_on_health_changed)
		if _health_component.damage_received.is_connected(_on_damage_received):
			_health_component.damage_received.disconnect(_on_damage_received)
		if _health_component.died.is_connected(_on_health_component_died):
			_health_component.died.disconnect(_on_health_component_died)

	_health_component = component
	_has_taken_damage = false
	_last_health = 0.0
	if not is_instance_valid(_health_component):
		_refresh_visibility()
		return

	_last_health = _health_component.current_health
	_health_component.health_changed.connect(_on_health_changed)
	_health_component.damage_received.connect(_on_damage_received)
	_health_component.died.connect(_on_health_component_died)
	_update_health_fill(_health_component.current_health, _health_component.maximum_health, false)
	if _health_component.is_dead:
		_has_taken_damage = false
	_refresh_visibility()


func _bind_settings_source(settings: Node) -> void:
	if _settings_source == settings:
		return
	if is_instance_valid(_settings_source):
		if _settings_source.has_signal("enemy_health_bar_visibility_changed"):
			var previous_callback := Callable(self, "_on_health_bar_preference_changed")
			if _settings_source.is_connected("enemy_health_bar_visibility_changed", previous_callback):
				_settings_source.disconnect("enemy_health_bar_visibility_changed", previous_callback)

	_settings_source = settings
	if is_instance_valid(_settings_source) and _settings_source.has_signal("enemy_health_bar_visibility_changed"):
		_settings_source.connect(
			"enemy_health_bar_visibility_changed",
			Callable(self, "_on_health_bar_preference_changed")
		)


func _create_visual() -> void:
	_health_viewport = SubViewport.new()
	_health_viewport.name = "HealthBarViewport"
	_health_viewport.size = VIEWPORT_SIZE
	_health_viewport.transparent_bg = true
	_health_viewport.disable_3d = true
	_health_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_health_viewport)

	var canvas := Control.new()
	canvas.name = "HealthBarCanvas"
	canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.custom_minimum_size = Vector2(VIEWPORT_SIZE)
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_health_viewport.add_child(canvas)

	_name_label = Label.new()
	_name_label.name = "EnemyName"
	_name_label.position = Vector2.ZERO
	_name_label.size = Vector2(VIEWPORT_SIZE.x, 16.0)
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_name_label.add_theme_color_override("font_color", NAME_COLOR)
	HUDTextStyle.apply_outline(_name_label, HUDTextStyle.SMALL_OUTLINE_SIZE)
	_name_label.add_theme_font_size_override("font_size", 12)
	_name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(_name_label)
	_update_display_name()

	var frame := Panel.new()
	frame.position = BAR_POSITION
	frame.size = BAR_SIZE
	var frame_style := StyleBoxFlat.new()
	frame_style.bg_color = BACKGROUND_COLOR
	frame_style.border_color = FRAME_COLOR
	frame_style.set_border_width_all(1)
	frame_style.set_corner_radius_all(2)
	frame.add_theme_stylebox_override("panel", frame_style)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(frame)

	_health_fill = ProgressBar.new()
	_health_fill.position = BAR_POSITION + Vector2(1.0, 1.0)
	_health_fill.size = BAR_SIZE - Vector2(2.0, 2.0)
	_health_fill.min_value = 0.0
	_health_fill.max_value = 1.0
	_health_fill.value = 1.0
	_health_fill.show_percentage = false
	_health_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = FILL_COLOR
	fill_style.set_corner_radius_all(1)
	_health_fill.add_theme_stylebox_override("fill", fill_style)
	var empty_style := StyleBoxFlat.new()
	empty_style.bg_color = BACKGROUND_COLOR
	empty_style.set_corner_radius_all(1)
	_health_fill.add_theme_stylebox_override("background", empty_style)
	canvas.add_child(_health_fill)

	_billboard = Sprite3D.new()
	_billboard.name = "Billboard"
	_billboard.texture = _health_viewport.get_texture()
	_billboard.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	_billboard.centered = true
	_billboard.no_depth_test = false
	_billboard.pixel_size = 0.022222
	add_child(_billboard)
	_update_billboard_pixel_size()


func _update_display_name() -> void:
	if is_instance_valid(_name_label):
		_name_label.text = display_name
		_name_label.visible = not display_name.strip_edges().is_empty()


func _update_billboard_pixel_size() -> void:
	if not is_instance_valid(_billboard):
		return

	var viewport_height := float(get_viewport().get_visible_rect().size.y)
	if viewport_height <= 0.0:
		return

	var camera := get_viewport().get_camera_3d()
	var orthographic_size := fallback_orthographic_size
	if camera != null and camera.projection == Camera3D.PROJECTION_ORTHOGONAL:
		orthographic_size = camera.size

	# Camera3D.size is the vertical world-space span for an orthographic camera.
	# This keeps the health-bar viewport at its intended pixel dimensions.
	_billboard.pixel_size = orthographic_size / viewport_height


func _on_health_changed(current: float, maximum: float) -> void:
	if current < _last_health and not is_zero_approx(_last_health - current):
		_has_taken_damage = true
	_last_health = current
	_update_health_fill(current, maximum, _has_taken_damage)
	_refresh_visibility()


func _on_damage_received(amount: float) -> void:
	if amount > 0.0 and not _health_component.is_dead:
		_has_taken_damage = true
		_refresh_visibility()


func _on_health_component_died() -> void:
	_has_taken_damage = false
	_refresh_visibility()


func _on_health_bar_preference_changed(enabled: bool) -> void:
	_refresh_visibility(enabled)


func _refresh_visibility(preference_override: Variant = null) -> void:
	if not is_inside_tree():
		return

	var preference_enabled := true
	if preference_override is bool:
		preference_enabled = preference_override
	elif is_instance_valid(_settings_source):
		var configured_value: Variant = _settings_source.get("show_enemy_health_bars")
		if typeof(configured_value) == TYPE_BOOL:
			preference_enabled = configured_value

	visible = (
		preference_enabled
		and _has_taken_damage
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
	_health_tween.tween_property(_health_fill, "value", target_ratio, health_transition_duration)
