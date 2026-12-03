class_name JumpBehavior
extends Behavior
## Jump when BehaviorBody.wants_jump() is true and the body stands on the floor.

@export var jump_velocity := 640.0


func tick(body: BehaviorBody, _delta: float) -> void:
	if body.wants_jump() and body.is_on_floor():
		body.velocity.y = -jump_velocity


func get_inspect_properties() -> Dictionary:
	return {"Jump velocity": jump_velocity}
