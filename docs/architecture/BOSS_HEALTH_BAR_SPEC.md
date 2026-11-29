# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

# Boss Health Bar — Implementation Specification

**Status:** Implemented; automated validation pending  
**Design source:** ALDERWISH_BOSS_HEALTH_BAR_DESIGN_HANDOFF.md v1.0 and ALDERWISH_UI_UX_SPECIFICATION_v0.2.md, updated by subsequent explicit owner approval to include boss names.

## Responsibilities

- BossHealthBar is a reusable screen-space Control presentation component.
- It receives health from a HealthComponent and never owns or mutates authoritative health.
- Encounter activation and the boss display name are supplied by the encounter presentation owner.
- The presentation owner ends the encounter when the boss is defeated or another encounter-ending condition occurs.
- The component has no dependency on GameSettings or show_enemy_health_bars.

## Approved presentation

- 640 × 24 UI pixels for the health bar at the 1920 × 1080 reference resolution.
- Top-center anchor; the health bar's top edge remains 56 px below the viewport top.
- Boss name centered in Alderwish gold (#F0D9A8) above the health bar.
- Red fill (#C94B4B), dark brown background (#30251F), bronze/gold frame (#B18A55).
- 2 px frame with subtly rounded corners.
- Health proportion only; no numbers, percentages, phases, or other statistics.
- Smooth health-fill reduction (0.2 s implementation default).
- Screen-space UI; never a world-space billboard.

## Identity and ownership

- The boss/encounter owner supplies the display name through begin_encounter(health_component, display_name).
- The reusable bar exposes set_display_name() for name updates.
- The label is updated only when the supplied name changes; the bar does not perform per-frame lookups or depend on boss-specific classes.

## Test fixture integration

The main-scene combat UI test fixture activates the boss presentation when its dummy encounter is initialized and ends it when the dummy boss dies. The reusable bar itself remains agnostic about how production encounters begin and end.

## Validation

Automated tests cover layout anchors and offsets, encounter activation/deactivation, health ratio, death hiding, independence from the regular enemy visibility preference, and boss-name assignment/updates. Runtime visual validation at the baseline and alternate resolutions remains a manual Godot task.
