class_name Movement
extends RefCounted
## Pure movement math for the greybox vertical slice (guide Appendix A
## step 2). No node access, no Input, no scene tree: every function is a
## deterministic transform of plain values so the domain can be driven
## headless (tests/scene_load_test.gd). Instance methods on RefCounted;
## callers hold a Movement instance.

const DEFAULT_MAX_SPEED := 6.0
const DEFAULT_ACCELERATION := 40.0
const DEFAULT_DECELERATION := 30.0
const DEFAULT_GRAVITY := 24.0
const DEFAULT_MAX_FALL_SPEED := 50.0


## Accelerates `current` toward the wish direction's target velocity at
## `acceleration`, or decelerates toward zero at `deceleration` when the
## wish direction is empty, then applies a final radial clamp so the
## planar speed never exceeds `max_speed`.
##
## The per-axis `move_toward` steps toward the planar target
## `(dir.x * max_speed, 0, dir.y * max_speed)`; the final radial clamp is
## what makes the speed invariant hold unconditionally — including for
## unnormalized or hostile wish vectors. With an unnormalized diagonal
## wish like (1, 1) the per-axis target is (6, 0, 6) whose planar length
## is ~8.49; the clamp scales the planar components back so the resulting
## speed is exactly `max_speed`. Non-finite inputs are handled, never
## propagated (guide never-crash discipline): a non-finite `current`
## resets to zero, and a non-finite wish direction is treated as empty
## (decelerates) instead of spreading NaN through the velocity.
func resolve_horizontal(wish_dir: Vector2, current: Vector3, delta: float, max_speed: float = DEFAULT_MAX_SPEED, acceleration: float = DEFAULT_ACCELERATION, deceleration: float = DEFAULT_DECELERATION) -> Vector3:
	if not current.is_finite():
		return Vector3.ZERO
	var dir := wish_dir
	if not dir.is_finite():
		dir = Vector2.ZERO
	var target := Vector3(dir.x, 0.0, dir.y) * max_speed
	var rate := acceleration if dir.length_squared() > 0.0 else deceleration
	var step := rate * maxf(delta, 0.0)
	var next := current
	next.x = move_toward(current.x, target.x, step)
	next.z = move_toward(current.z, target.z, step)
	var planar := Vector2(next.x, next.z)
	var planar_length := planar.length()
	if max_speed > 0.0 and planar_length > max_speed:
		var scale := max_speed / planar_length
		next.x *= scale
		next.z *= scale
	return next


## Applies gravity to `velocity`: the vertical component accumulates
## downward at `gravity` per second (scaled by `delta`), saturates at
## `max_fall_speed`, and settles to 0 while the body is on the floor
## (horizontal components are untouched on the floor). A non-finite
## `velocity` resets to zero and is never propagated (guide never-crash
## discipline).
func apply_gravity(velocity: Vector3, on_floor: bool, delta: float, gravity: float = DEFAULT_GRAVITY, max_fall_speed: float = DEFAULT_MAX_FALL_SPEED) -> Vector3:
	if not velocity.is_finite():
		return Vector3.ZERO
	if on_floor:
		return Vector3(velocity.x, 0.0, velocity.z)
	var next_y := velocity.y - gravity * maxf(delta, 0.0)
	if next_y < -max_fall_speed:
		next_y = -max_fall_speed
	return Vector3(velocity.x, next_y, velocity.z)