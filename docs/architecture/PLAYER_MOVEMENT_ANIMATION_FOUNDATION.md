# Player Movement, Camera Rotation & Animation Foundation

**Status:** Implementation proposal delivered for review; automated CI and in-engine runtime validation pending.

## Scope

This milestone extends the existing movement and mouse-aim prototype. It does not add new gameplay actions, production character assets, animation clips, or an AnimationTree state machine.

## Player movement

- Existing WASD and arrow-key movement remains camera-relative.
- The movement calculation is extracted into a deterministic helper so cardinal, diagonal, and rotated-camera cases can be tested without input simulation.
- Diagonal vectors remain normalized.
- If no active camera exists, movement falls back to world-relative input.

## Isometric camera

- The camera remains orthographic and keeps its existing elevated isometric offset.
- The camera rig follows the player smoothly.
- Hold the middle mouse button and drag horizontally to rotate the rig around the vertical axis.
- Releasing the middle mouse button ends rotation. Losing window focus also cancels the drag state.
- The camera's elevation and distance are unchanged by horizontal rotation.
- `rotation_radians_per_pixel` is an exported technical sensitivity value; it can be tuned after runtime review.
- The active camera basis continues to drive player movement, so movement direction follows the rotated view.
- Mouse aiming continues to raycast from the active camera onto the player's ground plane. It rotates only the visual root, not the CharacterBody3D.

## Animation parameter foundation

A dedicated `PlayerAnimationController` observes the CharacterBody3D and publishes animation-ready parameters:

- Horizontal locomotion speed (vertical velocity excluded).
- Normalized speed against an exported reference speed.
- Movement direction relative to the visual root, enabling forward/back/strafe blending while mouse aiming independently.
- Grounded state.
- Locomotion classification: IDLE, WALK, RUN.
- Signals for parameter updates and locomotion-state transitions.

The RUN state is a future-facing classification threshold only. This milestone does not implement sprint input, alter movement speed, or authorize a run mechanic. The default threshold is intentionally above the current movement speed and can be configured when gameplay design establishes the actual run behavior.

No animation assets are available in this scope. The controller therefore exposes a stable data contract without inventing clips, blend trees, or visual transitions. AnimationPlayer/AnimationTree integration can follow once animation assets and design requirements are supplied.

## Automated coverage

Standalone SceneTree tests cover:
- Camera-relative forward input, diagonal normalization, and camera yaw changes.
- Orthographic camera setup, middle-mouse drag start/stop, and preservation of the camera offset.
- Animation speed, normalized speed, local movement direction, and IDLE/WALK/RUN state changes.

The CI workflow runs these tests on Godot 4.7.2. Passing CI is not a substitute for manual validation of mouse capture feel, camera orientation, aim behavior, and movement in the running main scene.

## Manual validation checklist

- [ ] Project imports and main scene starts without errors.
- [ ] Hold middle mouse and drag left/right; camera rotates horizontally.
- [ ] Release middle mouse; camera rotation stops immediately.
- [ ] Camera elevation, orthographic projection, and follow behavior remain stable.
- [ ] WASD/arrows remain camera-relative after rotating the camera.
- [ ] Mouse aiming still tracks the ground plane and does not rotate the physical player body.
- [ ] Animation parameters report idle/walk and expose grounded state while moving.
- [ ] No unintended gameplay action occurs while middle mouse is held.
