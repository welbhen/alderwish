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

<sub>Early development — technical foundation validated.</sub>

The initial movement prototype has been implemented, merged, and runtime-validated in Godot 4.7.2. It establishes the current technical baseline: a playable environment, camera-relative player movement, a fixed orthographic isometric camera, and mouse-directed aiming that is independent of movement. Runtime validation was reported by the project owner.

The next planned milestone is **Phase 2 — Combat Foundation**, beginning with the health and damage contracts and their reusable implementation.

The following work remains planned:

- Health, damage, and healing foundations.
- Weapon attack lifecycle and hit detection.
- A first enemy combatant and a complete player-versus-enemy combat loop.
- The first exploration area in the _Forgotten Forest_ vertical slice.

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

| Asset                                                                                  | Purpose                                                                                  | Current status   |
| -------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------- | ---------------- |
| [`alderwish-logo-concept.png`](assets/branding/alderwish-logo-concept.png)             | Primary logo artwork used at the top of this README                                      | Concept          |
| [`brand-identity-board.png`](assets/branding/brand-identity-board.png)                 | Brand board: logo variations, palette, typography, visual elements, UI and HUD direction | Design reference |
| [`game-icon-concept.png`](assets/branding/game-icon-concept.png)                       | App / launcher icon direction                                                            | Concept          |
| [`title-screen-key-art-concept.png`](assets/branding/title-screen-key-art-concept.png) | Title-screen and promotional key-art direction                                           | Concept          |

The approved working color palette is documented in [`docs/brand/ALDERWISH_BRAND_BOOK.md`](docs/brand/ALDERWISH_BRAND_BOOK.md). The brand book remains the source of truth for brand constraints and approved color values.

## Technology

| Area              | Technology              | Responsibility                                 |
| ----------------- | ----------------------- | ---------------------------------------------- |
| Game engine       | Godot 4.7.2 Standard    | Runtime, scenes, rendering, physics, and input |
| Gameplay code     | GDScript                | Typed gameplay and application logic           |
| 3D authoring      | Blender                 | Models, environments, and animation authoring  |
| Asset interchange | GLB / glTF              | Importing 3D assets into Godot                 |
| Version control   | Git + GitHub            | Source history and collaboration               |
| Testing           | GUT + integration tests | Gameplay logic and scene-level validation      |

## Getting Started

### Prerequisites

- Godot **4.7.2 Standard**.
- Git.

### Open the Project

1. Clone the repository.
2. Open Godot's Project Manager.
3. Select **Import** and choose the repository's `project.godot` file.
4. Open the project and press **F5** to run the configured main scene.

You can also open the repository folder directly from Godot's Project Manager.

## Documentation

- [`docs/architecture/`](docs/architecture/) — technical decisions and architecture notes.
- [`docs/brand/`](docs/brand/) — visual identity, brand constraints, and approved palette.
- [`docs/game-design/`](docs/game-design/) — game vision, concepts, and prototype scope.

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
