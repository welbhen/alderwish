# ALDERWISH — Project Plan & Technical Concepts

**Document:** Project Planning & Technical Architecture  
**Version:** 0.2 — Working Draft  
**Status:** Draft / Planning  
**Engine:** Godot 4.7.2 Standard  
**Target Platform:** Windows PC  
**Primary Development Approach:** Solo / Small Indie Team  
**Project Name:** ALDERWISH


> **Project status note:** This is the high-level planning draft. `TODO.md` is the authoritative implementation tracker, and the documents under `docs/architecture/` define approved technical contracts. The Health & Damage foundation is implemented; weapon attacks, hit detection, and the first complete combat loop remain future work. The 30 × 30 meter Forgotten Forest ground prototype is implemented on the current feature branch. The project owner has accepted the current grass density and HUD text contrast; Godot import, automated test execution, and traversal/collision validation remain pending.

---

# 1. Project Overview

## 1.1 Vision

Develop a modern, stylized 2.5D isometric fantasy RPG inspired by games such as Stardew Valley, Core Keeper, Diablo and Tunic.

The project aims to combine accessible exploration and progression with engaging real-time action combat, resource collection, equipment, NPC interactions and a fantasy world worth exploring.

The visual direction should feel contemporary rather than retro.

The game should prioritize:

- Beautiful, stylized environments.
- Smooth character animations.
- Responsive movement and combat.
- Interesting exploration.
- Meaningful character progression.
- Modular gameplay systems.
- A world that can expand through new regions, enemies, items and quests.

The initial objective is to create a technically solid, playable prototype before committing to the full game scope.

## 1.2 Design Pillars

The following pillars will guide development.

**1. Exploration**

- Discover different environments.
- Explore caves, forests, ruins and villages.
- Find resources, secrets and hidden locations.

**2. Action Combat**

- Real-time combat.
- Mouse-directed aiming.
- Different weapon categories.
- Responsive movement and dodging.
- Readable enemy attacks and animations.

**3. RPG Progression**

- Character attributes.
- Weapons and equipment.
- Experience and levels.
- Quests and NPC interactions.
- Unlockable abilities.

**4. Resource Collection and Crafting**

- Collect materials.
- Discover recipes.
- Craft equipment and consumables.
- Upgrade character equipment.

**5. World Building**

- Distinct biomes.
- Interesting NPCs.
- Environmental storytelling.
- Fantasy creatures and locations.

---

# 2. Visual Direction

## 2.1 Graphics Style

The selected visual approach is 2.5D.

The technical implementation will use a real 3D environment presented through an orthographic isometric camera.

This provides the visual characteristics of a 2.5D game while preserving the flexibility of 3D rendering.

### Visual characteristics

- Stylized 3D geometry.
- Smooth and expressive character animations.
- Hand-painted-looking materials.
- Rich environmental colors.
- Soft shadows and ambient occlusion.
- Atmospheric lighting.
- Readable silhouettes.
- Consistent proportions across assets.
- No pixel-art aesthetic.
- No requirement for photorealism.

### Art direction principles

Visual quality should come primarily from:

- Consistent art direction.
- Good composition.
- Lighting.
- Color palettes.
- Animation quality.
- Environmental details.

The project should avoid unnecessarily complex geometry and expensive materials.

## 2.2 Camera

Initial camera configuration:

- Projection: Orthogonal.
- Perspective: Isometric orthographic presentation.
- Camera follows the player.
- Smooth camera interpolation.
- Adjustable zoom.
- Horizontal camera yaw rotation is supported through middle-mouse drag.
- Orthographic projection, camera elevation, and follow distance remain unchanged during yaw rotation.

Camera rotation is implemented; runtime feel validation remains a separate checklist item.

## 2.3 Asset Pipeline

Blender will be the primary 3D modeling and animation tool.

Preferred asset interchange format: GLB / glTF.

Asset naming conventions:

- SM\_: Static Mesh.
- CH\_: Character.
- PR\_: Prop.
- WE\_: Weapon.
- FX\_: Visual Effect.
- UI\_: User Interface.

Examples:

- SM_Tree_Oak_01.glb
- CH_Player_Adventurer.glb
- CH_Enemy_Goblin.glb
- WE_Iron_Sword.glb
- PR_Ancient_Chest.glb

---

# 3. Technology Stack

## 3.1 Core Technologies

| Area                      | Technology                      |
| ------------------------- | ------------------------------- |
| Game Engine               | Godot 4.7.2 Standard            |
| Programming               | GDScript                        |
| Rendering                 | Forward+                        |
| World                     | 3D                              |
| Camera                    | Orthographic                    |
| Physics                   | Godot Physics                   |
| Navigation                | NavigationAgent3D               |
| Animation                 | AnimationPlayer / AnimationTree |
| 3D Modeling               | Blender                         |
| Textures and Illustration | Krita                           |
| Vector Graphics           | Inkscape                        |
| Asset Format              | GLB / glTF                      |
| Version Control           | Git                             |
| Repository Hosting        | GitHub                          |
| Testing                   | Headless Godot SceneTree test runners + integration tests |
| Audio Editing             | Audacity                        |
| Music Production          | LMMS                            |

## 3.2 Licensing and Cost Philosophy

Prefer free and open-source software.

Initial asset sources:

- Kenney.
- Quaternius.
- Poly Haven.
- Self-created assets.

Asset licenses must be checked individually before commercial distribution.

The initial development should not require paid engine licenses or commercial software subscriptions.

## 3.3 Target Platform

Initial target:

- Windows PC.
- Keyboard and mouse.
- 1080p baseline.
- 60 FPS target.

Linux, macOS and controller support can be considered after the initial PC prototype.

---

# 4. Architecture Principles

The project will follow these engineering principles:

- SOLID where appropriate.
- DRY.
- KISS.
- Separation of concerns.
- High cohesion.
- Low coupling.
- Composition over unnecessary inheritance.
- Data-driven gameplay.
- Reusable gameplay components.
- Explicit state management.
- Testability.
- Incremental development.

Godot's native scene and node architecture should remain the primary architectural foundation.

Avoid introducing unnecessary external frameworks.

## 4.1 Architectural Approach

The project will use a modular, domain-oriented architecture.

Primary modules:

1. Core.
2. World.
3. Player.
4. Combat.
5. Enemies and AI.
6. Inventory.
7. Equipment.
8. Crafting.
9. RPG Progression.
10. Quests and Dialogue.
11. UI.
12. Audio.
13. Persistence.

Each module should own its responsibilities and expose clear interfaces or signals where needed.

## 4.2 Communication

Preferred communication mechanisms:

- Direct method calls for closely related components.
- Godot signals for observable events.
- Resources for shared static definitions.
- Autoloads for genuinely global services.

Avoid excessive use of global singletons and avoid circular dependencies.

---

# 5. Proposed Project Structure

```text
alderwish/
│
├── project.godot
│
├── assets/
│   ├── characters/
│   ├── environments/
│   ├── props/
│   ├── weapons/
│   ├── textures/
│   ├── materials/
│   ├── audio/
│   ├── fonts/
│   └── ui/
│
├── scenes/
│   ├── main/
│   ├── player/
│   ├── world/
│   │   ├── forest/
│   │   ├── caves/
│   │   ├── villages/
│   │   └── dungeons/
│   ├── enemies/
│   ├── npcs/
│   ├── interactables/
│   └── ui/
│
├── scripts/
│   ├── core/
│   ├── player/
│   ├── combat/
│   ├── enemies/
│   ├── inventory/
│   ├── equipment/
│   ├── crafting/
│   ├── quests/
│   ├── dialogue/
│   ├── world/
│   ├── components/
│   ├── persistence/
│   └── ui/
│
├── resources/
│   ├── items/
│   ├── weapons/
│   ├── armor/
│   ├── enemies/
│   ├── quests/
│   ├── recipes/
│   ├── npcs/
│   └── abilities/
│
├── shaders/
│
├── tests/
│
└── docs/
    ├── architecture/
    ├── brand/
    ├── development/
    ├── game-design/
    ├── testing/
    └── ui/
```

The structure may evolve as implementation progresses.

---

# 6. Core Systems

## 6.1 Game Core

Responsibilities:

- Game initialization.
- Main game state.
- Scene transitions.
- Global configuration.
- Game lifecycle.

Proposed global services:

- GameManager.
- SceneManager.
- SaveManager.
- EventBus.
- AudioManager.

Autoloads should be limited to services that genuinely need global access.

## 6.2 World System

Responsibilities:

- Environment loading.
- Biomes.
- Terrain.
- World objects.
- Interactable objects.
- Spawn points.
- Navigation regions.
- Environmental effects.

Initial environment: Forest.

Future environments may include:

- Underground caves.
- Mountains.
- Ancient ruins.
- Swamps.
- Villages.
- Dungeons.

Procedural generation is explicitly excluded from the first prototype.

## 6.3 Player System

The player will use CharacterBody3D.

Responsibilities:

- Movement.
- Mouse aiming.
- Visual rotation.
- Health.
- Attributes.
- Equipment.
- Combat integration.
- Interaction.

Movement and aiming must remain independent.

The player should be able to move in one direction while aiming and attacking in another.

## 6.4 Component Architecture

Reusable components should be created where they provide meaningful value.

Initial candidates:

- HealthComponent.
- StatsComponent.
- InteractionComponent.
- DamageReceiver.
- EquipmentComponent.
- MovementController.

Components should be reusable between players, enemies and NPCs when their responsibilities genuinely overlap.

---

# 7. Combat System

## 7.1 Combat Design

Selected combat style:

**Real-time action combat with mouse-directed aiming.**

Core mechanics:

- WASD movement.
- Mouse aiming.
- Directional attacks.
- Weapon-specific animations.
- Attack cooldowns.
- Damage and health.
- Enemy reactions.
- Dodging.
- Stamina.

Movement and aiming are independent.

The visual model rotates toward the aim direction without requiring the physical CharacterBody3D to rotate.

## 7.2 Combat Architecture

Primary components:

- MovementController.
- AimController.
- CombatController.
- WeaponController.
- Hitbox.
- Hurtbox.
- CombatMath.
- HealthComponent.
- EnemyCombatController.

## 7.3 Weapons

Initial weapon categories:

**Melee**

- Sword.
- Axe.
- Dagger.

**Ranged**

- Bow.
- Crossbow.

**Magic**

- Staff.
- Wand.
- Spells.

Weapon definitions should be data-driven through custom Godot Resources.

Suggested WeaponData properties:

- ID.
- Name.
- Attack type.
- Base damage.
- Attack speed.
- Cooldown.
- Range.
- Stamina cost.
- Critical multiplier.
- Attack scene.
- Weapon model.

Attack behaviors should be reusable by weapon category rather than implemented separately for every individual weapon.

## 7.4 Attack Lifecycle

Each attack should have three phases:

1. Windup.
2. Active.
3. Recovery.

Animation events should control the active hitbox window.

Attack timing must be synchronized with animation.

## 7.5 Hit Detection

Use:

- Area3D for hitboxes.
- Area3D for hurtboxes.
- CollisionShape3D.
- Explicit collision layers.
- A centralized damage calculation.

The implemented Health & Damage foundation uses category-based percentage modifiers and one-decimal damage normalization; see `docs/architecture/HEALTH_AND_DAMAGE_SPEC.md` for the approved rules. A defense/armor calculation model, critical-hit rules, and weapon-specific multipliers are not yet approved.

The system should prevent multiple hits against the same target during one attack unless explicitly configured otherwise.

## 7.6 Combat States

Initial player combat states:

- READY.
- ATTACKING.
- DODGING.
- HIT.
- DEAD.

Combat state determines which actions are permitted.

Animation states should reflect gameplay state rather than being the sole authority for gameplay permissions.

---

# 8. Enemy AI

## 8.1 Architecture

Enemies will use:

- CharacterBody3D.
- NavigationAgent3D.
- Detection Area3D.
- HealthComponent.
- StatsComponent.
- EnemyStateMachine.
- EnemyCombatController.

## 8.2 Initial State Machine

States:

- IDLE.
- CHASE.
- TELEGRAPH.
- ATTACK.
- RECOVERY.
- HIT.
- DEAD.

Enemy transitions should be explicit and predictable.

## 8.3 Initial Enemy

First enemy concept: Goblin / Forest Creature.

Placeholder attributes:

- Health: 100.
- Damage: 10.
- Movement Speed: 4.
- Attack Range: 1.5.
- Detection Radius: 3.

These values are provisional and subject to balancing.

Initial AI behavior:

- Wait or patrol.
- Detect player.
- Chase player.
- Telegraph attack.
- Execute attack.
- Recover.
- React to damage.
- Die and drop loot.

---

# 9. Animation System

Animation authoring: Blender.

Runtime animation: Godot AnimationPlayer and AnimationTree.

Initial player animations:

- Idle.
- Walk.
- Run.
- Attack.
- Dodge.
- Hit.
- Death.

Initial enemy animations:

- Idle.
- Walk.
- Run.
- Attack.
- Hit.
- Death.

Animation events should synchronize:

- Attack activation.
- Hitbox activation.
- Hitbox deactivation.
- Dodge movement.
- Invulnerability windows.
- Attack completion.

Future consideration: layered animation blending to support simultaneous movement and upper-body attacks.

---

# 10. RPG Systems

These systems are part of the intended game architecture but are not all required for the first prototype.

## 10.1 Inventory

Responsibilities:

- Item storage.
- Stack management.
- Item collection.
- Item removal.
- Equipment integration.

Separate static item definitions from runtime item instances.

## 10.2 Equipment

Initial equipment categories:

- Weapons.
- Armor.
- Accessories.

Equipment should influence player attributes and combat calculations.

## 10.3 Progression

Initial attributes:

- Level.
- Experience.
- Health.
- Stamina.
- Strength.
- Defense.
- Intelligence.

Future possibilities:

- Skill trees.
- Abilities.
- Passive bonuses.
- Elemental resistances.

## 10.4 Crafting

Responsibilities:

- Recipe definitions.
- Required materials.
- Crafting validation.
- Item production.
- Crafting stations.

## 10.5 Quests and Dialogue

Responsibilities:

- Quest definitions.
- Objectives.
- Quest state.
- Rewards.
- NPC interactions.
- Dialogue progression.

Use data-driven definitions wherever practical.

---

# 11. Save and Persistence

Initial persistence format: JSON.

The save structure should contain:

- Save version.
- Player position.
- Player attributes.
- Inventory.
- Equipment.
- Quest progress.
- Relevant world state.

Stable identifiers should be used for persistent world objects.

A save version must be included from the beginning to support future migrations.

Potential future features:

- Multiple save slots.
- Autosave.
- Backup saves.
- Save migrations.

---

# 12. First Prototype — The Forgotten Forest

## 12.1 Concept

A small fantasy forest environment in which the player explores, gathers resources, fights an enemy and completes a simple quest.

The prototype should validate the technical foundation and visual direction.

## 12.2 Scope

Environment:

- One forest clearing.
- Trees.
- Rocks.
- Vegetation.
- A small ruined shrine.
- One NPC location.

Player:

- One playable character.
- Movement.
- Mouse aiming.
- Sword attack.
- Health.
- Basic animations.

Enemies:

- One enemy type.
- Detection.
- Chase.
- Attack.
- Hit reaction.
- Death.

Gameplay:

- Collect wood.
- Collect herbs.
- Defeat an enemy.
- Obtain an artifact.
- Interact with an NPC.
- Complete one quest.
- Receive a reward.

Persistence:

- Save player position.
- Save health.
- Save inventory.
- Save quest progress.
- Save relevant world object states.

## 12.3 Prototype Exclusions

Explicitly excluded from the first prototype:

- Multiplayer.
- Procedural world generation.
- Multiple biomes.
- Complex skill trees.
- Large quest chains.
- Advanced crafting.
- Housing.
- Farming.
- Dynamic weather.
- Day/night cycles.
- Large-scale content production.

---

# 13. Development Roadmap

## Phase 1 — Technical Foundation

Target: Weeks 1–2.

- Create repository.
- Configure Godot project.
- Establish folder structure.
- Configure input.
- Implement isometric camera.
- Implement player movement.
- Implement mouse aiming.
- Import initial character assets.

Deliverable: Basic playable environment.

## Phase 2 — Combat Foundation

Target: Weeks 3–4.

- WeaponData.
- WeaponController.
- Sword attack.
- Hitbox and hurtbox.
- HealthComponent.
- Damage calculation.
- Enemy scene.
- Basic combat feedback.

Deliverable: Player can fight an enemy.

## Phase 3 — Enemy AI

Target: Weeks 5–6.

- Detection.
- Navigation.
- Enemy state machine.
- Enemy attack.
- Damage reactions.
- Death.
- Loot.

Deliverable: Functional combat encounter.

## Phase 4 — RPG Foundation

Target: Weeks 7–8.

- Inventory.
- Equipment.
- Interactions.
- NPC.
- Quest.
- Save/load.
- Basic HUD.

Deliverable: First complete gameplay loop.

## Phase 5 — Vertical Slice Polish

Target: Following development period.

- Art direction refinement.
- Animation polish.
- Audio.
- Lighting.
- UI improvements.
- Balancing.
- Optimization.
- Testing.

Deliverable: Presentable vertical slice.

Timeline estimates are provisional and depend on available time, asset creation and implementation complexity.

---

# 14. Quality and Testing Standards

Testing should be integrated into development.

Initial testing priorities:

**Unit tests**

- Damage calculation.
- Health changes.
- Weapon cooldowns.
- Stamina consumption.
- Inventory operations.
- Item stacking.
- Quest state transitions.

**Integration tests**

- Player attacks enemy.
- Enemy receives damage.
- Enemy dies.
- Loot is generated.
- Player collects loot.
- Save and load preserve relevant state.

**Manual gameplay tests**

- Movement while aiming.
- Attacking while moving.
- Attacking multiple enemies.
- Attacking near obstacles.
- Enemy navigation.
- Dodge behavior.
- Death during combat.

Performance target:

- Stable 60 FPS at 1080p on agreed target hardware.

No build, test or performance result should be considered verified until actually executed.

---

# 15. Open Architectural Decisions

The following questions remain unresolved and should be addressed before their respective implementation stages.

| Topic                           | Current Status          |
| ------------------------------- | ----------------------- |
| Final game name                 | Approved: ALDERWISH      |
| Story and world lore            | Open                    |
| Target hardware specifications  | Open                    |
| 2D/3D asset production strategy | Decided: stylized 3D presented as 2.5D |
| Character proportions           | Open                    |
| Camera elevation and zoom       | Preliminary             |
| Camera rotation                 | Implemented: middle-mouse horizontal yaw; runtime feel validation pending |
| Combat combo system             | Open                    |
| Blocking and parrying           | Open                    |
| Dodge invulnerability duration  | Open                    |
| Weapon progression              | Open                    |
| Elemental damage                | Future consideration    |
| Skill tree                      | Future consideration    |
| World generation                | Deferred                |
| Day/night cycle                 | Deferred                |
| Farming and building            | Deferred                |
| Controller support              | Future consideration    |
| Additional PC platforms         | Future consideration    |
| Steam release                   | Long-term consideration |

These decisions should be made deliberately rather than introduced implicitly during implementation.

---

# 16. Engineering Constraints

The following constraints should guide future development:

1. Avoid unnecessary architectural complexity.
2. Avoid premature optimization.
3. Prefer Godot-native capabilities.
4. Use typed GDScript where practical.
5. Keep gameplay data separate from behavior.
6. Avoid hardcoding large collections of items, weapons or enemies.
7. Avoid unnecessary global singletons.
8. Keep scenes reusable.
9. Keep gameplay systems independently testable.
10. Preserve backward compatibility when changing save structures.
11. Validate external data and save files.
12. Respect the license of every third-party asset.
13. Avoid introducing dependencies without justification.
14. Keep development within the agreed project scope.

---

# 17. Current Project Definition

The current agreed direction is:

**Genre:** Fantasy Action RPG.

**Visual Style:** Modern stylized 2.5D.

**World:** Fully 3D environment.

**Camera:** Orthographic isometric camera with horizontal yaw rotation; elevation and distance remain fixed.

**Movement:** Eight-direction, camera-relative.

**Aiming:** Mouse-directed.

**Combat:** Real-time action combat.

**Weapons:** Melee, ranged and magic.

**Enemy AI:** Finite state machine.

**Engine:** Godot 4.7.2 Standard.

**Programming:** GDScript.

**3D Production:** Blender.

**Platform:** Windows PC.