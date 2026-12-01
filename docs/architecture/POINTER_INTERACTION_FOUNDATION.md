# Pointer & Interaction Foundation

**Status:** Phase 0 complete. Pointer implementation, six designer-supplied PNG assets, automated CI tests, and project-owner Godot 4.7.2 runtime validation are complete.
**Engine:** Godot 4.7.2 Standard / GDScript
**Design source:** ALDERWISH Cursor, Controls & Interaction Design Handoff v2.0

## Approved controls

- WASD and arrow keys retain the existing movement actions.
- Left click requests an attack for an enemy target.
- Left click requests interaction for item, interactable, and NPC targets.
- Clicking ground does nothing; no click-to-move behavior is introduced.
- Skills use keys 1–5.
- Item slots use R and T.
- Inventory uses TAB and I.
- Pause uses ESC and P.
- Middle mouse remains reserved for camera drag.

The item, skill, inventory, and pause inputs currently emit typed request signals. Their owning systems are not implemented by this milestone.

## Architecture

### PointerTarget

An Area3D marker with a typed target category (ENEMY, INTERACTABLE, NPC, ITEM), availability state, and advisory in-range state. It identifies the actor through its parent. Add it to an actor's target collision area.

### PointerTargetResolver

Projects the current mouse position through the active Camera3D and performs a physics ray query. It returns the first collider that is a PointerTarget and emits target_changed when the result changes.

The collision mask is configurable and defaults to bit 2 (layer 2), used by the temporary dummy actor target areas. World occlusion and overlap priority are not finalized; the resolver currently uses a single first-hit query and does not establish a final priority policy.

### PlayerInteractionController

Owns input interpretation and emits requests:
- attack_requested(actor)
- interaction_requested(actor, target_type)
- skill_requested(slot)
- item_use_requested(slot)
- inventory_toggle_requested
- pause_toggle_requested
- pointer_context_changed(state)

It does not apply damage, execute interactions, consume items, activate skills, open UI, or move the player. Range is presentation/advisory state at this layer. Requests are delegated to gameplay owners, which must perform authoritative validation and reject out-of-range actions without automatic movement.

Unavailable targets do not dispatch a primary action. A valid but out-of-range target still produces a request so the owning system can perform authoritative validation.

### PointerPresenter

A Godot-rendered Control hides the OS cursor and draws the contextual pointer at the mouse position. It supports the five cursor states and a separate combat-reticle texture. Pointer and reticle dimensions are prototype defaults only.

The combat-reticle API is available through set_attack_active(bool), but no active attack lifecycle exists yet to drive it. Hovering an enemy does not show the reticle.

## Integrated image assets

The six designer-supplied PNGs are integrated at these exact paths:

```
assets/
└── ui/
    └── cursor/
        ├── cursor_default.png
        ├── cursor_attack.png
        ├── cursor_interact.png
        ├── cursor_out_of_range.png
        ├── cursor_invalid.png
        └── reticle_combat.png
```

The assets are present and loaded by `PointerPresenter`.

## Deferred integration boundaries

The following work is intentionally delegated to later gameplay owners and does not block Phase 0 completion:

- Combat and interaction systems must perform authoritative range/availability validation; the pointer's range state is advisory.
- Combat attack lifecycle must call `PointerPresenter.set_attack_active()` to display the combat reticle during active attacks.
- Skill, item-use, inventory, and pause requests are emitted as typed signals; their owning systems will consume them when implemented.
- A production overlap-priority and world-occlusion policy should be decided before complex production interactions. The current resolver is a first-hit ray-query implementation.

## Remaining design constraints

- No exact attack or interaction range is invented; gameplay owners must validate requests authoritatively.
- The resolver currently uses a first-hit query; world-geometry occlusion and target overlap policy remain future design work.
- Pointer image size (32 × 32) and reticle size (28 × 28) are prototype defaults, not final approved dimensions.
- Pointer image size (32 × 32) and reticle size (28 × 28) remain configurable prototype defaults; further tuning can happen alongside combat implementation.
- Right-click and held-primary behavior remain unassigned.
- No automatic approach or click-to-move is implemented.

## Validation

Automated pointer tests are included in `.github/workflows/godot-tests.yml` and passed on the completed Phase 0 revision. The project owner also completed Godot 4.7.2 runtime validation of the main scene and pointer presentation. The remaining items above are integration/design dependencies for later systems, not outstanding Phase 0 validation.
