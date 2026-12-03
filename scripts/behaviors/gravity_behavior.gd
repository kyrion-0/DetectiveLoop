class_name GravityBehavior
extends Behavior
## Pulls the body down. Without Gravity() the body floats at its current height.

@export var gravity := 1800.0
@export var max_fall_speed := 900.0


func tick(body: BehaviorBody, delta: float) -> void:
	if not body.is_on_floor():
		body.velocity.y = minf(body.velocity.y + gravity * delta, max_fall_speed)


func tick_uninstalled(body: BehaviorBody, _delta: float) -> void:
	body.velocity.y = 0.0


func get_inspect_properties() -> Dictionary:
	return {"Gravity": gravity}
