# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

# Forest Ground Prototype

**Status:** Implementation complete; Godot import, automated tests, and traversal/collision validation pending  
**Scene:** `scenes/world/forest/forest_ground.tscn`  
**Target footprint:** 30 × 30 meters

## Approved design

- Enchanted, lush, welcoming forest atmosphere.
- Hybrid direction: stylized 3D geometry with painterly materials and lighting.
- One continuous ground foundation, not disconnected terrain tiles.
- Subtle surface undulation.
- Balanced grass, moss, and exposed earth.
- A clearly readable, gently curving dirt path with organic edges.
- A few trees framing the clearing while preserving an open playable center.
- Compose from a top-down view and validate in the orthographic isometric gameplay camera.

## Current implementation

The first blockout replaces the previous 40 × 40 meter plane in the main scene.

- A dedicated forest-ground scene owns the terrain and perimeter props.
- The terrain builder creates a subdivided 30 × 30 meter mesh with deterministic, low-amplitude height variation.
- Vertex colors define the continuous meadow, moss, and warm-soil regions. A dedicated spatial shader adds a denser, higher-contrast procedural grass-surface pattern: six broad, varied blade strokes per roughly half-meter patch, stronger grass color variation, natural moss mottling, fine soil grain, and small path pebbles. Grass detail runs at full strength so its pattern remains more visible from the orthographic isometric camera. The surface detail is generated in the existing material pass without adding terrain geometry or draw calls. Back-face culling is disabled and the ground normal is explicitly oriented upward; the dirt path remains part of the continuous surface rather than a raised overlay.
- A concave collision shape is generated from the same mesh faces, keeping collision aligned with the terrain geometry.
- Seven simple low-poly tree blockouts frame the perimeter. Their trunks have collision; canopies are visual-only.
- Six Cozy Nature Kit GLBs are imported directly from `assets/environments/cozy_nature/`: grass clumps, daisy patches, ferns, boulder set, small rock set, and forest mushrooms. Their original embedded PBR textures/materials are retained.
- A dedicated `forest_ground_details.tscn` places these assets in authored clusters near the clearing perimeter and selected path edges, keeping the central traversal area open.
- Asset provenance and CC0 1.0 license notes are recorded in `assets/environments/cozy_nature/README.md`.
- Tree geometry and terrain colors are temporary blockout assets, not final production art.

## Scene ownership

```text
ForestGround (Node3D)
├── Terrain (StaticBody3D)
│   ├── TerrainMesh (MeshInstance3D)
│   └── TerrainCollision (CollisionShape3D)
├── Trees (Node3D)
│   └── ForestTreeBlockout instances
└── GroundDetails (Node3D)
    └── ForestGroundDetails scene
        ├── Boulders and small rocks
        ├── Grass and flower patches
        └── Fern and mushroom understory
```

The terrain builder owns the generated mesh, material, and matching collision. Tree instances own their trunk collision and visual canopy. Decorative canopies do not create extra physics bodies.

## Visual feedback refinements

The visual-feedback iterations increase procedural grass density and contrast, strengthen moss variation, and add warmer soil/path grain while preserving the original mesh, path layout, terrain dimensions, and collision source. The shared HUD text helper applies a dark outline and subtle offset shadow to player, world-status, regular-enemy, and boss labels. World-status surfaces are less transparent so their text is less dependent on the scene visible behind them. HUD positioning and sizing are unchanged. The project owner has reviewed and accepted the current grass density and HUD text contrast.

## Validation

Automated coverage is added for:

- Generated mesh dimensions.
- Subtle vertical bounds.
- Presence of mesh and collision faces.
- Collision generated from the terrain.
- Perimeter tree count.
- Authored nature-detail groups and placement scene.
- Configured grass-detail strength on the terrain material.

The project owner's visual review of the current grass density and HUD text contrast is complete. The remaining validation is still required before this prototype is considered fully validated: Godot 4.7.2 project import, the forest-ground headless test, player traversal/collision review, path readability, tree placement, camera composition, and terrain feel while moving. The automated scene test is included in the workflow; execution for the current branch revision remains pending.

## Deferred

- Additional production vegetation, roots, and environmental variation beyond the first authored placement pass.
- Optional authored painterly texture maps and further material polish only if a future visual review calls for them.
- Review and tune the imported asset placement in the gameplay camera; adjust scales, ground contact, and density based on in-game feedback.
- Final environment lighting and atmospheric polish.
- Procedural terrain generation or procedural prop placement.
- Biome systems, weather, and day/night simulation.
