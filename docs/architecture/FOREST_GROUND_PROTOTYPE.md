# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

# Forest Ground Prototype

**Status:** Initial implementation in progress  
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
- Vertex colors blend meadow green, moss green, and warm soil. A dedicated spatial shader adds layered procedural grain and subtle painterly variation at multiple scales; back-face culling is disabled and the ground normal is explicitly oriented upward so the surface remains visible. The dirt path is part of the continuous surface rather than a raised overlay.
- A concave collision shape is generated from the same mesh faces, keeping collision aligned with the terrain geometry.
- Seven simple low-poly tree blockouts frame the perimeter. Their trunks have collision; canopies are visual-only.
- Tree geometry and terrain colors are temporary blockout assets, not final production art.
- No external asset packs have been imported. Grab3D assets remain subject to individual suitability and license review.

## Scene ownership

```text
ForestGround (Node3D)
├── Terrain (StaticBody3D)
│   ├── TerrainMesh (MeshInstance3D)
│   └── TerrainCollision (CollisionShape3D)
└── Trees (Node3D)
    └── ForestTreeBlockout instances
```

The terrain builder owns the generated mesh, material, and matching collision. Tree instances own their trunk collision and visual canopy. Decorative canopies do not create extra physics bodies.

## Validation

Automated coverage is added for:

- Generated mesh dimensions.
- Subtle vertical bounds.
- Presence of mesh and collision faces.
- Collision generated from the terrain.
- Perimeter tree count.

The Godot 4.7.2 import, headless test, and in-game visual/movement checks must still be run before this prototype is considered validated. In particular, review tree placement, path readability, collision edges, camera composition, and whether the terrain undulation feels appropriate while moving.

## Deferred

- Production vegetation, rocks, roots, flowers, mushrooms, and ferns.
- Authored painterly texture maps and further material polish.
- Grab3D asset selection and license records.
- Final environment lighting and atmospheric polish.
- Procedural terrain generation or procedural prop placement.
- Biome systems, weather, and day/night simulation.
