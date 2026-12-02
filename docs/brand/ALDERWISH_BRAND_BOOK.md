# ALDERWISH — Brand Book

**Version:** 0.2  
**Status:** Working brand specification — name and visual direction approved; logo/icon artwork is still conceptual.  
**Project:** Single-player fantasy adventure action RPG  
**Engine:** Godot 4.7.2 Standard  
**Platform:** Windows PC (initial target)

---

## 1. Brand foundation

### Official game name
**ALDERWISH**

The game name has been selected by the project owner.

### Brand personality
- Whimsical fantasy
- Adventurous and welcoming
- Magical and mysterious, without becoming grim or oppressive
- Relaxing to explore; exciting to master
- Classic single-player RPG adventure

### Brand promise
A colorful fantasy world where players create their own adventurer, explore unfamiliar places, discover mysteries, learn powers, and collect weapons and equipment.

### Working tagline
**Explore. Discover. Become.**

The tagline is a creative proposal and can be revised independently of the approved game name.

## 2. Approved creative direction

- **Art direction:** Whimsical Fantasy
- **World mood:** Balanced — mysterious but welcoming
- **UI approach:** Hybrid — immersive gameplay HUD and parchment-style menus
- **Game structure:** Single-player
- **Genre:** Classic fantasy adventure RPG with real-time action combat
- **Camera:** Orthographic isometric presentation; horizontal yaw rotation is supported while projection, elevation, and camera distance remain fixed.
- **World rendering:** Stylized 3D / 2.5D presentation
- **Character fantasy:** Players should be able to shape their own adventurer; avoid imposing a fixed protagonist identity.

## 3. Official color palette

The following six colors are approved and must be preserved as the current project palette.

| Token | Hex | Intended role |
|---|---|---|
| Meadow Green | `#4F8A5B` | Primary nature / world identity |
| Adventure Blue | `#397FA6` | Primary exploration / water identity |
| Mystic Pink | `#DB80B5` | Magical accents / enchantment |
| Arcane Purple | `#9066C7` | Arcane powers / mystery |
| Golden Sand | `#F0D9A8` | Warm highlights / rewards |
| Soft Cream | `#E9E2CC` | Light surfaces / parchment support |

### Color usage principles
- Green and blue establish the primary world identity.
- Pink and purple are prominent magical accent colors.
- Golden Sand is used for highlights and special rewards.
- Soft Cream supports readable light surfaces and parchment UI.
- Do not use color alone to communicate gameplay-critical information; pair color with shape, iconography, labels, or animation.

## 4. Brand symbol — current recommendation

**Recommended concept:** An enchanted alder-like tree with a luminous four-point star at its heart.

Supporting motifs:
- Organic branches and leaves
- Small blossoms
- Restrained magical particles
- Flowing arcane ribbons or energy
- Optional water / stream motif for environmental variants

**Status:** Concept direction proposed, not yet finally approved by the project owner.

The symbol should remain recognizable when simplified for a small square game icon. The production icon should avoid relying on tiny scenery details.

## 5. Logo direction — current recommendation

- Main wordmark: `ALDERWISH`
- Typography direction: elegant fantasy serif, custom refined lettering
- Supporting ornament: botanical branches / leaf flourishes
- Accent: four-point star or magical glow
- Preferred color treatment: warm gold / cream lettering with forest-green and arcane accents
- Required variants:
  1. Full-color primary logo
  2. Monochrome logo
  3. Wordmark-only variant
  4. Compact emblem / app icon

**Status:** Generated logo artwork is exploratory concept art. It is not a production-ready vector logo. Final lettering, kerning, silhouette, and small-size legibility must be redrawn and checked.

## 6. Typography direction

Proposed type roles:
- **Cinzel:** Main title and major headings
- **Alegreya:** Secondary headings and editorial / lore emphasis
- **Inter:** Body text, UI labels, numbers, and functional interface copy

Font files and licenses must be checked and recorded before bundling them with the game.

## 7. World and visual language

### Environment
- Lush green forests and meadows
- Clear blue rivers, lakes, and waterfalls
- Colorful flowers and distinctive vegetation
- Ancient ruins and welcoming settlements
- Magical crystals, symbols, and hidden places
- Strong biome identities while maintaining a cohesive world style

### Characters
- Customizable player avatar
- Modular visual equipment where practical
- Expressive, readable silhouettes
- Weapons and equipment should be visible in gameplay
- Suggested archetypes are presentation concepts, not locked classes

### Equipment and magic
Weapons may include swords, axes, staffs, bows, and other fantasy equipment.
Magic effects may use green, blue, pink, and purple as visual families. Specific spell mechanics and elemental rules remain undecided.

### Creatures
- Distinct silhouettes readable from the isometric camera
- Expressive and imaginative rather than excessively grotesque
- Clear attack telegraphs and hit reactions

## 8. UI / UX direction

### Gameplay HUD
- Lightweight and unobtrusive
- Keep the center of the screen clear
- Use green, blue, pink, and purple accents consistently
- Display contextual prompts only when relevant
- Keep health, stamina, quick access, and combat feedback readable at the 1080p baseline

### Menus
- Parchment, wood, leather, and restrained botanical ornament
- Clear hierarchy and readable text
- Reusable Godot UI components and Theme resources
- Support keyboard and mouse
- Plan for UI scaling and accessibility

### UX principles
1. Gameplay first
2. Consistent interactions
3. Immediate feedback
4. Readability at the target resolution
5. Reversible or confirmed destructive actions
6. Accessibility and remappable controls

## 9. Technical art constraints

- Engine: Godot 4.7.2 Standard
- 3D interchange: GLB / glTF
- UI implementation: Godot `Control`, `Container`, and `Theme` resources
- Raster concept art is reference material, not final UI production assets
- Production logo should be delivered in a scalable vector format where possible, plus transparent PNG exports
- Game icon should be tested at small launcher sizes
- All third-party fonts and assets require license review

## 10. Decisions intentionally left open

- Final logo composition and exact lettering
- Final app / game icon composition
- Final title-screen composition
- Final game title-screen menu layout
- Character creation depth and exact customization options
- Whether classes exist mechanically
- Magic mechanics and elemental rules
- Item rarity tiers
- Final biome list
- Final game lore and world name

## 11. Concept art included

The `concept_art/` directory contains exploratory generated references:
- `brand_identity_board.png`
- `title_screen_key_art.png`
- `logo_emblem_concept.png`
- `game_icon_concept.png`

These images are visual direction references only. They should not be treated as final production assets without review, cleanup, and appropriate source-file creation.

## 12. Repository handoff

Suggested initial documentation location:

```text
docs/
└── brand/
    ├── ALDERWISH_BRAND_BOOK.md
    └── concept_art/
        ├── brand_identity_board.png
        ├── title_screen_key_art.png
        ├── logo_emblem_concept.png
        └── game_icon_concept.png
```

Keep this document versioned in Git. Update it when an approved brand decision changes; do not silently replace approved color tokens.
