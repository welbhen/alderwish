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

@export var target_resolver_path: NodePath = NodePath("../PointerTargetResolver")

var _resolver: PointerTargetResolver
var _camera_drag_active: bool = false


func _ready() -> void:
	_resolver = get_node_or_null(target_resolver_path) as PointerTargetResolver
	if _resolver == null:
		push_error("PlayerInteractionController requires a PointerTargetResolver.")


func _process(_delta: float) -> void:
	if _resolver == null or get_tree().paused:
		return
	var camera := get_viewport().get_camera_3d()
	_resolver.resolve_target(camera, get_viewport().get_mouse_position())


func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused:
		return
	if event is InputEventMouseButton:
		var mouse_button := event as InputEventMouseButton
		if mouse_button.button_index == MOUSE_BUTTON_MIDDLE:
			_camera_drag_active = mouse_button.pressed
			return
		if mouse_button.button_index == MOUSE_BUTTON_LEFT and mouse_button.pressed:
			if _camera_drag_active or _is_pointer_over_ui():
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


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_camera_drag_active = false


func _request_primary_action() -> void:
	if _resolver == null:
		return
	var target := _resolver.current_target
	if not is_instance_valid(target):
		return
	if not target.action_available or not target.in_action_range:
		return

	var owner := target.get_target_owner()
	if not is_instance_valid(owner):
		return
	if target.target_type == PointerTarget.TargetType.ENEMY:
		attack_requested.emit(owner)
	else:
		interaction_requested.emit(owner, target.target_type)


func _is_pointer_over_ui() -> bool:
	return get_viewport().gui_get_hovered_control() != null
