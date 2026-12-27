# Spec — Greybox App A step 2: movement, camera, input remap stub

Guide sources: Appendix A step 2 (line 956: "Movement, third-person camera,
first-person offset test, input remapping stub"), §6.2 (line 348: "Third-
person camera first. First-person camera offset test only."; line 352:
"Movement/camera feel readable" is a greybox pass/fail criterion), §13 line
592 ("Camera collision: Third-person first, district room size/camera test
gate"), accessibility lines 880/935 (remappable controls, conflict warnings
later), §12 architecture (command-centric simulation, domain rules separate
from camera/UI).

## Scope

One bounded vertical slice on a dedicated greybox test-room scene. The main
menu/overlay scene stays as-is; step 2 adds its own main scene candidate
(`scenes/greybox/test_room.tscn`) launched via a scene argument or set as
the run target in the debug build, never by breaking the overlay scene.

### In scope

1. **Player movement** (`scenes/greybox/player.tscn`,
   `scripts/domain/movement.gd` pure resolver +
   `scripts/presentation/player_controller.gd`):
   - `CharacterBody3D` with capsule collision, gravity, floor snap.
   - WASD + arrow keys + left gamepad stick, camera-relative movement.
   - Pure domain resolver: `Movement.resolve(input_dir: Vector2,
     current_velocity: Vector3, params) -> Vector3` — acceleration,
     max-speed clamp, friction when idle. No node access, headless-testable.
   - Parameters as exported constants on the controller (greybox-tunable):
     max speed, acceleration, deceleration, gravity, jump disabled for now
     (no jump in step 2 — guide does not ask for it; noted as deferred).
2. **Third-person camera** (SpringArm3D + Camera3D child of player):
   - SpringArm3D with `spring_length` greybox default 4.5, collision
     shape push-out (guide §13 camera collision gate), margin 0.1.
   - Mouse-look (right-stick/gamepad later; mouse for greybox) yaw on
     player, pitch on camera, pitch clamped ±75°.
   - First-person offset test: F1 toggles camera to a 0.25 m forward,
     1.6 m high offset on the player body (offset TEST only — §6.2: not a
     full first-person mode). No gameplay difference in either view.
3. **Input remapping stub** (`scripts/presentation/input_remapper.gd`,
   `data/input_actions.json`-free — actions declared in project.godot):
   - Named actions: `move_forward`, `move_back`, `move_left`, `move_right`,
     `camera_toggle_view` (F1). Defaults in project.godot.
   - Remapper stub API: `get_bindings(action) -> Array[String]`,
     `rebind(action, event)` (erase+add at runtime), `save_remaps(path)` /
     `load_remaps(path)` via ConfigFile to `user://` (never project dir).
   - No full rebind UI this step (guide line 935 conflict warnings belong
     to the accessibility pass); stub must be callable from a debug key
     combo later. Debug overlay line shows active bindings for the five
     actions (read-only).
4. **Test room arena** (`scenes/greybox/test_room.tscn`):
   - 24×24 m floor, 4 m walls, a few box obstacles (camera collision
     exercise), neutral greybox materials, one light. No textures, no
     assets (asset-size budget untouched).
   - Serves the §13 room-size/camera test gate: the room is the first
     "district room size" candidate.
5. **CI scene-load job goes real** (`.github/workflows/ci.yml`):
   - `tests/scene_load_test.gd` (SceneTree script, headless): loads
     `player.tscn` and `test_room.tscn`, instantiates, asserts node tree
     (CharacterBody3D + CollisionShape3D + SpringArm3D + Camera3D on
     player; floor + walls in room), asserts the five input actions exist
     in InputMap, asserts `Movement.resolve` pure-function invariants
     (idle decel to zero, clamp at max speed, direction normalization).
     Exits non-zero on any failure.
   - Job `scene-load` added to `.ci-required.txt` same day it first runs
     (DECISIONS.md 2026-12-27 policy).

### Out of scope (deferred, recorded)

- Jump/crouch/sprint (guide does not list them for step 2).
- Full rebind UI + conflict warnings (accessibility pass, guide line 935).
- Gamepad right-stick camera (mouse only this step; stick mapping noted).
- First-person gameplay mode (offset test only, §6.2 line 348).
- Animation, footsteps, camera shake (readability gate is step 11).
- Any domain dice/tag/damage (App A step 3).

## Acceptance criteria

- AC1: Player moves with WASD/arrows, camera-relative; stops with friction;
  speed never exceeds clamp (pure-function test proves the clamp).
- AC2: Third-person camera follows with SpringArm collision push-out inside
  the test room; no camera-through-wall in the greybox room.
- AC3: F1 toggles first-person offset (0.25 m fwd / 1.6 m up) and back;
  movement unaffected in both views.
- AC4: Five named actions exist; remapper stub lists bindings, rebinds at
  runtime, persists to `user://` ConfigFile; reload restores remaps.
- AC5: `tests/scene_load_test.gd` passes headless in CI on 4.8; scene-load
  job is a required check from this PR onward.
- AC6: All new text/code avoids guide Appendix B terminology; scans green.
- AC7: No assets added; repo stays asset-free (ATTRIBUTION untouched).

## Definition of done

CI green on the PR head (four required scans + scene-load), head SHA
verified, squash-merge as Perchemop, PROGRESS entry with run IDs, GB-5..GB-9
rows in REQUIREMENTS_TRACEABILITY, ROADMAP step 2 ticked, approval-pack
note: rendered evidence + controls list deferred to owner Windows desktop
session (fox preference: step 2 proceeds in parallel, not blocked by the
overlay-evidence item).