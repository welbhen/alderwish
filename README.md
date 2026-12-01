<div align="center">

<img src="assets/branding/logo.png" alt="Alderwish logo" width="360" />

# ALDERWISH

**A single-player whimsical fantasy adventure action RPG.**

_Explore. Discover. Become._

[Getting started](#getting-started) · [Project status](#project-status) · [Design direction](#design-direction) · [Technology](#technology) · [Documentation](#documentation)

</div>

---

## About

ALDERWISH is a single-player fantasy adventure action RPG built around exploration, discovery, character growth, and real-time combat in a welcoming, magical world.

The game is being developed with **Godot 4.7.2 Standard** and **GDScript**. Its world is built in 3D and presented through a fixed orthographic isometric camera, creating a stylized 2.5D experience.

## Project Status

<sub>Early development — Phase 0 implementation in review; Phase 1 technical foundation remains active.</sub>

Phase 0 — Pointer & Interaction Foundation is under review in [PR #17](https://github.com/welbhen/alderwish/pull/17). The branch includes the pointer interaction contracts and an enlarged API-first World Status HUD. Its day/night card matches the 112×112 PlayerHUD hero portrait; weather and compass indicators are enlarged, and temporary preview content shows a sample quest and three notifications. The designer-supplied pointer and World Status HUD PNG assets are included in that branch.

Phase 1 — Technical Foundation remains the active project phase. The initial movement, isometric camera, and mouse-aim foundation has been implemented; production character asset integration remains pending. The Health & Damage foundation and its automated tests have been implemented; this does not mean the weapon/hit-detection combat loop is complete.

Godot 4.7.2 runtime review of the current Phase 0 HUD/pointer work is still pending. The following work remains planned:

- Complete Phase 0 review and remaining pointer request integrations.
- Acquire and integrate the production player character assets for Phase 1.
- Implement weapon attacks, hit detection, and the first production enemy combat loop in Phase 2.
- Build the first exploration area for the _Forgotten Forest_ vertical slice.

These are development goals, not a claim that the features are already implemented.

## Design Direction

- **World:** Whimsical, welcoming fantasy; mysterious without becoming grim.
- **Visual presentation:** Stylized 3D presented as 2.5D.
- **Camera:** Fixed orthographic isometric camera.
- **Gameplay:** Single-player action RPG with exploration, discovery, progression, and real-time combat.
- **Controls:** Keyboard movement and mouse-directed aiming.
- **Initial target:** Windows PC, with 1080p / 60 FPS as the initial performance target.

### Brand and Visual Identity

The ALDERWISH logo and visual identity are part of the project's design foundation. The current artwork establishes the intended direction: an enchanted tree, a luminous star motif, lush natural environments, magical pink and purple accents, and warm parchment-and-gold framing.

The images below are **design concepts and visual references**. They are committed so the project has a shared visual reference point; they should not be treated as final, production-ready UI, icon, or title-screen assets without a separate approval and asset-preparation pass.

| Asset | Purpose | Current status |
| --- | --- | --- |
| [alderwish-logo-concept.png](assets/branding/alderwish-logo-concept.png) | Primary logo artwork used at the top of this README | Concept |
| [brand-identity-board.png](assets/branding/brand-identity-board.png) | Brand board: logo variations, palette, typography, visual elements, UI and HUD direction | Design reference |
| [game-icon-concept.png](assets/branding/game-icon-concept.png) | App / launcher icon direction | Concept |
| [title-screen-key-art-concept.png](assets/branding/title-screen-key-art-concept.png) | Title-screen and promotional key-art direction | Concept |

The approved working color palette is documented in [docs/brand/ALDERWISH_BRAND_BOOK.md](docs/brand/ALDERWISH_BRAND_BOOK.md). The brand book remains the source of truth for brand constraints and approved color values.

## Technology

| Area | Technology | Responsibility |
| --- | --- | --- |
| Game engine | Godot 4.7.2 Standard | Runtime, scenes, rendering, physics, and input |
| Gameplay code | GDScript | Typed gameplay and application logic |
| 3D authoring | Blender | Models, environments, and animation authoring |
| Asset interchange | GLB / glTF | Importing 3D assets into Godot |
| Version control | Git + GitHub | Source history and collaboration |
| Testing | Headless Godot SceneTree test runners + integration tests | Gameplay logic and scene-level validation |

## Getting Started

### Prerequisites

- Godot **4.7.2 Standard**.
- Git.

### Open the Project

1. Clone the repository.
2. Open Godot's Project Manager.
3. Select **Import** and choose the repository's `project.godot` file.
4. Open the project and press **F5** to run the configured main scene.

### Run the Health Foundation Tests

From the repository root, run the headless test runner with Godot 4.7.2:

```sh
godot --headless --path . --script res://tests/combat/health_component_test.gd
```

The runner exits with status `0` when all assertions pass and `1` when any assertion fails.

You can also open the repository folder directly from Godot's Project Manager.

## Documentation

- [docs/architecture/](docs/architecture/) — technical architecture and decisions.
- [World Status HUD Specification](docs/architecture/WORLD_STATUS_HUD_SPEC.md) — ownership boundaries, public API, signals, event queue, location discovery, assets, and validation.
- [World Status HUD Asset Handoff](docs/ui/WORLD_STATUS_HUD_ASSETS.md) — exact designer PNG paths and location illustration mapping.
- [Pointer & Interaction Foundation](docs/architecture/POINTER_INTERACTION_FOUNDATION.md) — pointer target, resolver, input request, and cursor presentation contracts.
- [Health & Damage Foundation](docs/architecture/HEALTH_AND_DAMAGE_SPEC.md) — approved health, damage, modifier, healing, buff/debuff, and death rules.
- [docs/brand/](docs/brand/) — visual identity, brand constraints, and approved palette.
- [docs/game-design/](docs/game-design/) — game vision, concepts, and prototype scope.

## Repository Layout

```text
assets/
└── branding/                 # Logo, brand board, icon, and key-art concepts

docs/
├── architecture/             # Technical architecture and decisions
├── brand/                    # Brand book and visual identity guidance
└── game-design/              # Game vision and project planning

scenes/                       # Godot scenes, organized by domain
scripts/                      # GDScript, organized by domain
resources/                    # Data-driven gameplay resources
shaders/                      # Custom shaders
tests/                        # Automated tests

project.godot                 # Godot project configuration
README.md
```

## Engineering Principles

- Prefer Godot-native capabilities and clear scene and node ownership.
- Favor composition over deep inheritance hierarchies.
- Use typed GDScript where practical.
- Keep data definitions separate from runtime behavior.
- Keep gameplay logic modular and independently testable.
- Use signals for observable events and direct calls for clear, local collaboration.
- Keep global singletons limited to genuinely global services.
- Validate external data and preserve backward compatibility for save data.
- Avoid unnecessary dependencies, premature optimization, and scope expansion.
- Add or update tests when behavior changes, and run relevant validation before considering work complete.

## License and Third-Party Assets

Project code and original game assets will be governed by the license selected for the repository. Third-party assets, fonts, audio, and other resources must be reviewed for license compatibility and attribution requirements before being included in the game.
