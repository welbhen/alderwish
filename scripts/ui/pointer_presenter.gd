# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends Control
class_name PointerPresenter

enum PointerState { DEFAULT, ATTACK, INTERACT, OUT_OF_RANGE, INVALID }

const TEXTURE_PATHS := {
	PointerState.DEFAULT: "res://assets/ui/cursor/cursor_default.png",
	PointerState.ATTACK: "res://assets/ui/cursor/cursor_attack.png",
	PointerState.INTERACT: "res://assets/ui/cursor/cursor_interact.png",
	PointerState.OUT_OF_RANGE: "res://assets/ui/cursor/cursor_out_of_range.png",
	PointerState.INVALID: "res://assets/ui/cursor/cursor_invalid.png",
}
const RETICLE_PATH := "res://assets/ui/cursor/reticle_combat.png"

## Prototype sizing only; final dimensions remain subject to visual review.
@export var pointer_size := Vector2(32.0, 32.0)
@export var reticle_size := Vector2(28.0, 28.0)
@export var interaction_controller_path: NodePath = NodePath("../../Player/PlayerInteractionController")

var pointer_state: PointerState = PointerState.DEFAULT
var attack_active: bool = false
var _text_input_hovered: bool = false
var _ui_interaction_active: bool = false
var _textures: Dictionary = {}
var _reticle: Texture2D


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sync_mouse_mode()
	var controller := get_node_or_null(interaction_controller_path) as PlayerInteractionController
	if controller != null:
		controller.pointer_context_changed.connect(set_pointer_state)
	for state in TEXTURE_PATHS:
		var path: String = TEXTURE_PATHS[state]
		if ResourceLoader.exists(path):
			_textures[state] = load(path) as Texture2D
		else:
			push_warning("Pointer asset is not installed yet: %s" % path)
	if ResourceLoader.exists(RETICLE_PATH):
		_reticle = load(RETICLE_PATH) as Texture2D
	z_index = 1000
	set_process(true)


func _process(_delta: float) -> void:
	_sync_mouse_mode()
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif what == NOTIFICATION_WM_WINDOW_FOCUS_IN:
		_sync_mouse_mode()


func _sync_mouse_mode() -> void:
	# Native cursor is required for interacting with menus and text-entry controls.
	var should_show_native_cursor := (
		not DisplayServer.window_is_focused()
		or _text_input_hovered
		or _ui_interaction_active
	)
	var target_mode := Input.MOUSE_MODE_VISIBLE if should_show_native_cursor else Input.MOUSE_MODE_HIDDEN
	if Input.mouse_mode != target_mode:
		Input.mouse_mode = target_mode


func set_ui_interaction_active(active: bool) -> void:
	if _ui_interaction_active == active:
		return
	_ui_interaction_active = active
	_sync_mouse_mode()
	queue_redraw()


func set_text_input_hovered(hovered: bool) -> void:
	if _text_input_hovered == hovered:
		return
	_text_input_hovered = hovered
	_sync_mouse_mode()
	queue_redraw()


func set_pointer_state(state: PointerState) -> void:
	if pointer_state == state:
		return
	pointer_state = state
	queue_redraw()


func set_attack_active(active: bool) -> void:
	if attack_active == active:
		return
	attack_active = active
	queue_redraw()


func _draw() -> void:
	if _text_input_hovered or _ui_interaction_active:
		return
	if attack_active and _reticle != null:
		draw_texture_rect(
			_reticle,
			Rect2((size - reticle_size) * 0.5, reticle_size),
			false
		)
	var texture := _textures.get(pointer_state) as Texture2D
	if texture != null:
		# Fit within the prototype bounds without distorting the source artwork.
		var source_size := texture.get_size()
		if source_size.x > 0.0 and source_size.y > 0.0:
			var scale_factor := minf(pointer_size.x / source_size.x, pointer_size.y / source_size.y)
			var draw_size := source_size * scale_factor
			draw_texture_rect(texture, Rect2(get_local_mouse_position(), draw_size), false)
