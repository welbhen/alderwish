# Movement Prototype — Validation Checklist

**Status:** Initial implementation; runtime validation pending.

## Manual checks in Godot 4.6

- [ ] Project imports without parse or resource errors.
- [ ] Main scene starts and displays the ground plane and capsule placeholder.
- [ ] W/A/S/D and arrow keys move the player.
- [ ] Diagonal movement is not faster than cardinal movement.
- [ ] Movement is camera-relative.
- [ ] Player remains on the ground plane and collides with the ground.
- [ ] Camera follows smoothly while maintaining its fixed isometric orientation.
- [ ] Mouse position on the ground plane rotates the visual placeholder independently of movement.
- [ ] Aim ray does not rotate the CharacterBody3D or change its collision orientation.

## Known limitations

- The capsule is a temporary technical placeholder, not character art.
- There is no jump, gravity, combat, animation, input remapping, camera zoom input, or controller support in this milestone.
- Camera offset and movement tuning are technical defaults for prototype validation, not final gameplay balance.
- Runtime and import validation must be performed with the installed Godot 4.6 editor.
