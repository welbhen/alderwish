# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

extends SceneTree

const PlayerScene = preload("res://scenes/player/player.tscn")

var _failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var player := PlayerScene.instantiate()
	root.add_child(player)
	await process_frame

	var progression := player.get_node("SpellProgression") as PlayerSpellProgression
	var loadout := player.get_node("SpellLoadout") as SpellLoadout
	var interaction := player.get_node("PlayerInteractionController") as PlayerInteractionController
	var casting := player.get_node("SpellCastingController") as SpellCastingController

	_assert(SpellCatalogue.get_all_spells().size() == 8, "catalogue contains all eight initial spells")
	for spell in SpellCatalogue.get_all_spells():
		_assert(spell.is_valid(), "%s has complete catalogue data and both icon states" % spell.spell_id)
	var bolt_definition := SpellCatalogue.get_spell(&"bolt")
	var fire_breath_definition := SpellCatalogue.get_spell(&"fire_breath")
	var poison_cloud_definition := SpellCatalogue.get_spell(&"poison_cloud")
	_assert(bolt_definition != null, "Bolt definition is available")
	_assert(fire_breath_definition != null, "Fire Breath definition is available")
	_assert(poison_cloud_definition != null, "Poison Cloud definition is available")
	if bolt_definition != null:
		_assert(bolt_definition.category == &"spark" and bolt_definition.damage_type == &"bolt_spark", "player-facing Spark maps to the existing bolt_spark damage type")
	if fire_breath_definition != null:
		_assert(fire_breath_definition.delivery_type == &"cone_area", "Fire Breath catalogue data records its approved cone delivery")
	if poison_cloud_definition != null:
		_assert(poison_cloud_definition.delivery_type == &"placed_area", "Poison Cloud catalogue data records its stationary placed-area delivery")

	_assert(progression.get_discovered_spell_ids().is_empty(), "new player progression starts empty")
	_assert(not loadout.assign_spell(0, &"fireball"), "undiscovered spells cannot be equipped")
	_assert(not loadout.assign_spell(-1, &"fireball"), "negative slot indexes are rejected")
	_assert(not loadout.assign_spell(SpellLoadout.SLOT_COUNT, &"fireball"), "out-of-range slot indexes are rejected")
	_assert(progression.discover_spell(&"fireball"), "catalogue spell can be discovered")
	_assert(not progression.discover_spell(&"fireball"), "duplicate discovery is rejected")
	_assert(not progression.discover_spell(&"not_a_spell"), "unknown spell IDs cannot be discovered")

	_assert(loadout.assign_spell(0, &"fireball"), "discovered spell can be assigned")
	_assert(loadout.assign_spell(1, &"fireball"), "the same spell may occupy multiple slots")
	_assert(loadout.get_spell_id(0) == &"fireball", "first slot stores the assigned spell")
	_assert(loadout.get_spell_id(1) == &"fireball", "second slot stores a duplicate assignment")

	_assert(progression.discover_spell(&"bolt"), "another catalogue spell can be discovered")
	_assert(loadout.assign_spell(0, &"bolt"), "assigning into an occupied slot replaces its previous spell")
	_assert(loadout.get_spell_id(0) == &"bolt", "occupied slot now contains the replacement")
	_assert(loadout.get_assigned_slots(&"fireball") == [1], "replaced spell remains equipped in its other slot")

	var cast_requests: Array[Dictionary] = []
	casting.spell_cast_requested.connect(
		func(spell_id: StringName, slot: int) -> void:
			cast_requests.append({"spell_id": spell_id, "slot": slot})
	)
	interaction.skill_requested.emit(1)
	_assert(cast_requests.size() == 1, "assigned hotbar input emits one cast request")
	_assert(cast_requests[0]["spell_id"] == &"bolt" and cast_requests[0]["slot"] == 1, "cast request resolves the assigned spell and one-based hotbar slot")
	interaction.skill_requested.emit(3)
	_assert(cast_requests.size() == 1, "empty hotbar slot does nothing")

	var cast_state_events: Array[Dictionary] = []
	casting.cast_state_changed.connect(
		func(slot: int, is_casting: bool) -> void:
			cast_state_events.append({"slot": slot, "is_casting": is_casting})
	)
	casting.set_casting(1, true)
	_assert(casting.is_casting(1), "runtime can mark an assigned slot as actively casting")
	_assert(cast_state_events.size() == 1 and bool(cast_state_events[0]["is_casting"]), "casting state is exposed for active icon presentation")
	casting.set_casting(3, true)
	_assert(not casting.is_casting(3), "empty slots cannot enter the casting state")

	_assert(progression.revoke_spell(&"bolt"), "discovered spell can be revoked")
	_assert(loadout.get_spell_id(0).is_empty(), "revoking a spell clears every matching loadout assignment")
	_assert(not casting.is_casting(1), "revoking an actively assigned spell clears its casting presentation state")

	_assert(progression.discover_all() == 7, "discover-all grants catalogue entries not currently discovered")
	_assert(progression.get_discovered_spell_ids().size() == 8, "progression can discover the complete catalogue after partial progress")

	player.queue_free()
	await process_frame
	if _failures.is_empty():
		print("PASS: spell systems tests")
		quit(0)
	else:
		for failure in _failures:
			push_error(failure)
		quit(1)


func _assert(condition: bool, message: String) -> void:
	if not condition:
		_failures.append("FAIL: " + message)
