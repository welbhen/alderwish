# Health & Damage Foundation

**Status:** Implemented; automated tests added and CI validation recorded as complete  
**Engine baseline:** Godot 4.7.2 Standard / GDScript  
**Milestone:** Phase 2 — Combat Foundation

This document records the approved Health & Damage gameplay rules and the technical contract implemented by `HealthComponent`, `CombatMath`, `DamageTypes`, and `StatusEffectData`. The health foundation is implemented and its automated tests have been validated through CI. Weapon attacks, hit detection, actor-specific death behavior, and the complete combat loop remain separate work. Do not introduce gameplay behavior beyond these approved decisions without approval.

## 1. Goals and boundaries

Provide reusable health management for actors, direct damage and healing, category-specific percentage modifiers, and timed healing and damage effects.

The component remains independent of weapons, hit detection, UI, animations, and actor-specific death behavior. Actors compose the component and respond to its observable events.

Use Godot-native scenes, Nodes, and Resources; typed GDScript where practical; composition; direct calls for close collaborators; and signals for observable events. Do not introduce a global combat manager or external framework without a concrete need and approval.

## 2. Health model

Health-related quantities use floating-point values normalized to one decimal place.

| Value | Type | Rule |
| --- | --- | --- |
| Current health | float | One decimal; bounded by zero and maximum health |
| Maximum health | float | One decimal |
| Damage amount | float | One decimal after modifier calculation |
| Healing amount | float | Positive amount, one decimal |
| Damage modifier | float | Signed percentage |
| Dead state | bool/state | Entered when current health reaches zero |

### Decimal normalization

Use round-half-up to one decimal place:

- 100.12 becomes 100.1
- 100.28 becomes 100.3
- 100.25 becomes 100.3

For non-negative values, the intended mathematical operation is floor(value * 10 + 0.5) / 10. Centralize this behavior in one calculation utility. Do not rely on display formatting or implicit conversions for gameplay calculations.

Normalize health and damage values at calculation/state boundaries. Account for binary floating-point representation in comparisons and tests; do not depend on exact raw float equality.

### Health bounds and death

- Current health cannot exceed maximum health or fall below zero.
- Reaching zero health means death.
- Death is terminal for this component instance.
- Healing and damage requests after death do not change health.
- Healing never revives a dead actor.
- Death is notified once.
- When death occurs, all active buffs and debuffs stop and are removed.

The component reports death. Actor-specific systems own death animations, loot, scene transitions, respawn, and other consequences.

## 3. Damage categories

Damage source and damage category are distinct. A sword is a source; Physical is its category. Bleeding is an effect that deals Physical damage.

Initial categories:

| Display name | Stable identifier | Examples |
| --- | --- | --- |
| Physical Damage | physical | Swords, arrows, axes, punches, fall damage, bleed |
| Fire Damage | fire | Fire spells and fire-based effects |
| Ice Damage | ice | Ice spells and ice-based attacks |
| Bolt / Spark Damage | bolt_spark | Lightning and electrical attacks |
| Poison Damage | poison | Poison attacks and poison-based effects |

The category system must be extensible so additional categories can be introduced later without rewriting health or modifier logic. Centralize category identifiers/definitions and validate incoming identifiers rather than scattering string comparisons through combat code.

## 4. Damage modifiers

Each actor can have at most one active damage modifier for each damage category.

Rules:

1. A modifier is associated with one damage category.
2. A modifier may be positive or negative.
3. Applying a new modifier for a category replaces the previous modifier immediately.
4. Modifiers for different categories are independent.
5. A modifier below -100% is invalid and must be rejected.
6. A modifier of exactly -100% is valid and reduces damage to zero.
7. Multiple same-category modifiers are not aggregated in the current model because only one effective modifier may exist per category.

Additive aggregation was selected as the rule if a future design explicitly allows multiple modifier contributors to coexist. It is not part of the current implementation because replacement is the approved behavior.

### Damage calculation

For base damage D and category modifier M expressed as a percentage:

    final_damage = round_to_1_decimal(D * (1 + M / 100))

Examples:

| Base damage | Modifier | Final damage |
| ---: | ---: | ---: |
| 20.0 | -10% | 18.0 |
| 20.0 | +10% | 22.0 |
| 2.0 | -10% | 1.8 |
| 2.0 | +10% | 2.2 |
| 10.0 | -100% | 0.0 |

Modifiers apply equally to direct damage and damage-over-time ticks. A modifier change affects subsequent damage operations/ticks.

### Damage operation semantics

The calculated damage is a temporary per-hit/per-tick value. It is applied to current health and then discarded; the component does not retain a cumulative DamageReceived statistic.

Clamp health at zero when damage exceeds remaining health. Never interpret negative damage as healing. Final damage cannot be negative because modifiers below -100% are rejected and damage inputs must be valid.

The `damage_received` signal reports calculated final damage after category modifiers and before health clamping. For overkill, an actor with 5.0 health receiving 10.0 calculated damage emits 10.0 while health is clamped to 0.0. This is not a cumulative statistic; it describes the current damage operation.

## 5. Healing

- Healing amounts are positive floating-point values normalized to one decimal place.
- Healing is capped at maximum health; excess healing is discarded.
- Healing cannot revive a dead actor.
- Healing-over-time uses the same health normalization and maximum-health cap.

## 6. Buffs and debuffs

The effect model distinguishes two categories:

- BUFF: positive ongoing effect, initially Healing Over Time (HOT).
- DEBUFF: negative ongoing effect, initially Damage Over Time (DOT).

The first implementation needs HOT and DOT behavior. Do not add other effect behaviors without an approved design decision.

### Effect rules

1. Multiple different effects may be active on one actor simultaneously.
2. The same effect cannot have multiple active instances on one actor.
3. Effects are identified by a stable effect ID.
4. Reapplying an already-active effect replaces its potency/magnitude with the newly applied value and resets its duration.
5. Reapplication restarts its tick schedule.
6. The tick interval is always one second.
7. The first tick occurs one second after application/reapplication.
8. A duration of 10 seconds therefore produces 10 ticks, at one-second intervals, assuming the actor remains alive and the effect is not otherwise removed.
9. On actor death, every active effect is stopped and removed.

Different effect IDs may coexist, including effects with the same broad behavior.

### DOT calculation

Each DOT tick is processed through the normal damage pipeline using the effect's damage category and the actor's current modifier for that category.

Example: a poison effect deals 3.0 base damage per tick and the actor has -10% Poison modifier:

    round_to_1_decimal(3.0 * (1 - 0.10)) = 2.7

Over ten ticks, total applied damage is 27.0, provided the actor survives all ticks and no other state changes affect the result.

### HOT calculation

Each HOT tick requests healing through the normal healing rules. Healing remains capped at maximum health.

### Timing and lifecycle implementation

Use a deterministic, testable timing approach. The implementation may use a centralized update/tick mechanism rather than one independent Timer Node per effect, provided it preserves the exact one-second cadence, first-tick delay, refresh behavior, and immediate cleanup on death. Avoid timing logic that makes tests depend on uncontrolled wall-clock delays.

Damage-over-time and healing-over-time durations must be positive whole numbers of seconds. Fractional durations (for example, 2.5 seconds) are invalid and must be rejected. An N-second effect produces exactly N ticks, with the first tick one second after application or reapplication.

## 7. Implemented technical responsibilities

| Responsibility | Owner |
| --- | --- |
| Current/maximum health state | HealthComponent |
| Damage calculation and one-decimal normalization | Shared combat calculation utility |
| Damage category identifiers/definitions | `DamageTypes` |
| One modifier per category and replacement | HealthComponent |
| Applying damage and healing | HealthComponent |
| Active effect lifecycle and ticks | `HealthComponent`, using `StatusEffectData` definitions |
| Death notification | HealthComponent |
| Death reactions and actor-specific behavior | Player/enemy actor systems |
| Attack source and hit confirmation | Weapon and hit-detection systems |
| Health presentation | UI observing signals |

`HealthComponent` is implemented as a regular Node and attached to actor scenes through composition. `CombatMath` centralizes decimal normalization and damage calculation; `DamageTypes` owns category identifiers; `StatusEffectData` defines validated effect data. No separate global services are used for buffs, debuffs, or damage.

## 8. Implemented public contract

The implemented component exposes the following signals and methods:

    class_name HealthComponent
    extends Node

    signal health_changed(current: float, maximum: float)
    signal damage_received(amount: float)
    signal healed(amount: float)
    signal died

    func initialize(maximum: float, initial: float) -> bool:
        pass

    func receive_damage(base_damage: float, damage_type: StringName) -> void:
        pass

    func heal(amount: float) -> void:
        pass

    func set_damage_modifier(
        damage_type: StringName,
        modifier_percent: float
    ) -> bool:
        pass

    func apply_effect(effect: StatusEffectData) -> bool:
        pass

    func remove_effect(effect_id: StringName) -> bool:
        pass

    func advance_time(delta: float) -> void:
        pass

`maximum_health`, `starting_health`, `current_health`, and `is_dead` expose the component's configured and runtime state. `advance_time()` provides deterministic effect-time advancement and is also driven by `_process()` during gameplay.

Damage modifiers are stored by category, so setting a modifier for an existing category replaces its previous value. `StatusEffectData` is a Resource with a stable effect ID, BUFF/DEBUFF category, HOT/DOT behavior, magnitude, duration, and damage category for DOT effects.

## 9. Validation and automated tests

Automated coverage is implemented in `tests/combat/health_component_test.gd` and included in the Godot 4.7.2 test workflow. CI validation for this foundation is recorded as complete. The tests cover the following cases:

### Health and calculations

- Initial/current/maximum health configuration.
- Maximum and minimum health bounds.
- One-decimal round-half-up boundaries, including half-way cases.
- Direct damage with positive, negative, and -100% modifiers.
- Modifier replacement for the same category.
- Independent modifiers for different categories.
- Rejection of modifiers below -100%.
- Extensible/unknown category validation.
- Health clamping at zero for overkill; `damage_received` reports calculated damage before the clamp.
- Healing normalization and maximum-health cap.
- No damage or healing state changes after death.
- Death notification exactly once.

### Effects

- Multiple distinct effects coexist.
- Duplicate effect ID does not create a second active instance.
- Reapplication replaces potency and resets duration.
- Reapplication restarts the one-second tick schedule.
- First tick occurs after one second; fractional durations are rejected.
- Ten-second effect produces ten ticks.
- DOT uses the same damage modifier pipeline as direct damage.
- HOT uses normal healing and maximum-health cap.
- Modifier changes affect subsequent DOT ticks.
- Death immediately stops and removes all active effects.

### Invalid input and reliability

Validate non-finite numeric values and invalid inputs at public boundaries. Reject invalid base damage, non-positive healing, invalid durations/magnitudes, unknown categories, and modifiers below -100% without corrupting component state. Define error reporting consistently during implementation.

Use deterministic time advancement or an injectable/testable clock for effect tests. Do not claim tests or runtime validation passed until they have actually been run in Godot 4.7.2.

## 10. Implementation sequence

The following sequence was used to deliver the current health foundation:

1. Implement and test the shared one-decimal rounding and damage calculation utilities.
2. Define and validate the initial extensible damage categories.
3. Implement HealthComponent: initialization, health bounds, direct damage, healing, modifiers, and death.
4. Implement status-effect data and lifecycle: identity, replacement, duration refresh, one-second ticks, HOT, DOT, and death cleanup.
5. Add unit tests for calculations, health, modifiers, and effects.
6. Integrate the component into a test actor.
7. Update architecture documentation and the development tracker after implementation and validation.

## 11. Explicitly out of scope

This specification does not decide or implement:

- Armor or equipment systems beyond the approved damage modifier contract.
- Additional damage categories beyond the initial five.
- Additional buff/debuff behaviors beyond HOT and DOT.
- Weapon definitions, attack timing, hitboxes, or hurtboxes.
- Damage reactions, animation, knockback, death presentation, loot, respawn, or save/load behavior.
- UI or HUD presentation.
- Gameplay rules not recorded in this document.

These remain separate design or implementation tasks and require approval where they introduce gameplay behavior.
