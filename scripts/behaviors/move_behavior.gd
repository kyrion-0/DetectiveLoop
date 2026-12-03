class_name MoveBehavior
extends Behavior
## Horizontal movement. Direction comes from BehaviorBody.get_move_input():
## the Player reads the keyboard (Input_Read()), the Enemy walks where it faces (Patrol()).

@export var speed := 260.0
@export var acceleration := 2400.0


func tick(body: BehaviorBody, delta: float) -> void:
	var direction := body.get_move_input()
	body.velocity.x = move_toward(body.velocity.x, direction * speed, acceleration * delta)
	if not is_zero_approx(direction):
		body.facing = signf(direction)


func tick_uninstalled(body: BehaviorBody, delta: float) -> void:
	body.velocity.x = move_toward(body.velocity.x, 0.0, acceleration * delta)


func get_inspect_properties() -> Dictionary:
	return {"Move speed": speed}
