# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends Node
class_name PlayerInteractionController

signal attack_requested(target: Node)
signal interaction_requested(target: Node, target_type: PointerTarget.TargetType)
signal skill_requested(slot: int)
signal item_use_requested(slot: int)
signal inventory_toggle_requested
signal pause_toggle_requested
signal pointer_context_changed(state: int)

const POINTER_DEFAULT := 0
const POINTER_ATTACK := 1
const POINTER_INTERACT := 2
const POINTER_OUT_OF_RANGE := 3
const POINTER_INVALID := 4

@export var target_resolver_path: NodePath = NodePath("../PointerTargetResolver")

var _resolver: PointerTargetResolver
var _camera_drag_active: bool = false


func _ready() -> void:
	_resolver = get_node_or_null(target_resolver_path) as PointerTargetResolver
	if _resolver == null:
		push_error("PlayerInteractionController requires a PointerTargetResolver.")
		return
	_resolver.target_changed.connect(_on_target_changed)


func _process(_delta: float) -> void:
	if _resolver == null or get_tree().paused:
		return
	var camera := get_viewport().get_camera_3d()
	_resolver.resolve_target(camera, get_viewport().get_mouse_position())
	_update_pointer_context(_resolver.current_target)


func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused or _is_text_input_focused():
		return
	if event is InputEventMouseButton:
		var mouse_button := event as InputEventMouseButton
		if mouse_button.button_index == MOUSE_BUTTON_MIDDLE:
			_camera_drag_active = mouse_button.pressed
			return
		if mouse_button.button_index == MOUSE_BUTTON_LEFT and mouse_button.pressed:
			if _camera_drag_active or Input.is_mouse_button_pressed(MOUSE_BUTTON_MIDDLE) or _is_pointer_over_ui():
				return
			_request_primary_action()
			get_viewport().set_input_as_handled()
			return

	if event.is_action_pressed("skill_1"):
		skill_requested.emit(1)
	elif event.is_action_pressed("skill_2"):
		skill_requested.emit(2)
	elif event.is_action_pressed("skill_3"):
		skill_requested.emit(3)
	elif event.is_action_pressed("skill_4"):
		skill_requested.emit(4)
	elif event.is_action_pressed("skill_5"):
		skill_requested.emit(5)
	elif event.is_action_pressed("use_item_1"):
		item_use_requested.emit(1)
	elif event.is_action_pressed("use_item_2"):
		item_use_requested.emit(2)
	elif event.is_action_pressed("open_inventory"):
		inventory_toggle_requested.emit()
	elif event.is_action_pressed("pause_game"):
		pause_toggle_requested.emit()


func _is_text_input_focused() -> bool:
	var focus_owner := get_viewport().gui_get_focus_owner()
	return focus_owner is LineEdit or focus_owner is TextEdit


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_camera_drag_active = false


func _request_primary_action() -> void:
	if _resolver == null:
		return
	var target := _resolver.current_target
	if not is_instance_valid(target):
		return
	if not target.action_available:
		return
	# Range is advisory presentation state here. Combat/interaction systems must
	# validate the request and reject out-of-range actions without moving the player.

	var owner := target.get_target_owner()
	if not is_instance_valid(owner):
		return
	if target.target_type == PointerTarget.TargetType.ENEMY:
		attack_requested.emit(owner)
	else:
		interaction_requested.emit(owner, target.target_type)


func _is_pointer_over_ui() -> bool:
	return get_viewport().gui_get_hovered_control() != null


func _on_target_changed(target: PointerTarget) -> void:
	_update_pointer_context(target)


func _update_pointer_context(target: PointerTarget) -> void:
	if not is_instance_valid(target):
		pointer_context_changed.emit(POINTER_DEFAULT)
	elif not target.action_available:
		pointer_context_changed.emit(POINTER_INVALID)
	elif not target.in_action_range:
		pointer_context_changed.emit(POINTER_OUT_OF_RANGE)
	elif target.target_type == PointerTarget.TargetType.ENEMY:
		pointer_context_changed.emit(POINTER_ATTACK)
	else:
		pointer_context_changed.emit(POINTER_INTERACT)
