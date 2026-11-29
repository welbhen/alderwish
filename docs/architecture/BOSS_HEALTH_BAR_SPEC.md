# Boss Health Bar — Implementation Specification

**Status:** Implemented; automated validation pending  
**Design source:** `ALDERWISH_BOSS_HEALTH_BAR_DESIGN_HANDOFF.md` v1.0 and `ALDERWISH_UI_UX_SPECIFICATION_v0.2.md`

## Responsibilities

- `BossHealthBar` is a reusable screen-space `Control` presentation component.
- It receives health from a `HealthComponent` and never owns or mutates authoritative health.
- Encounter activation is supplied explicitly through `set_encounter_active(bool)`.
- The presentation owner ends the encounter when the boss is defeated or another encounter-ending condition occurs.
- The component has no dependency on `GameSettings` or `show_enemy_health_bars`.

## Approved presentation

- 640 × 24 UI pixels at the 1920 × 1080 reference resolution.
- Top-center anchor, 56 px top margin.
- Red fill `#C94B4B`, dark brown background `#30251F`, bronze/gold frame `#B18A55`.
- 2 px frame with subtly rounded corners.
- Health proportion only; no labels, numbers, percentages, names, phases, or other statistics.
- Smooth health-fill reduction (0.2 s implementation default).
- Screen-space UI; never a world-space billboard.

## Test fixture integration

The main-scene combat UI test fixture activates the boss presentation when its dummy encounter is initialized and ends it when the dummy boss dies. The reusable bar itself remains agnostic about how production encounters begin and end.

## Validation

Automated tests cover layout anchors and offsets, encounter activation/deactivation, health ratio, death hiding, and independence from the regular enemy visibility preference. Runtime visual validation at the baseline and alternate resolutions remains a manual Godot task.
