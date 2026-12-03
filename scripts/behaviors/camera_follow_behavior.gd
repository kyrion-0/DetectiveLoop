class_name CameraFollowBehavior
extends Behavior
## Stage behavior: the camera follows the target. Without it the camera stays
## where it was placed in the stage scene.

@export var camera: Camera2D
@export var target: Node2D
@export var smoothing := 8.0

var _fixed_position := Vector2.ZERO


func _ready() -> void:
	if camera:
		_fixed_position = camera.global_position
	super()


func _process(delta: float) -> void:
	if camera == null:
		return
	var goal := _fixed_position
	if installed and is_instance_valid(target):
		goal = target.global_position + Vector2(0, -60)
	camera.global_position = camera.global_position.lerp(goal, 1.0 - exp(-smoothing * delta))


func get_inspect_properties() -> Dictionary:
	return {"Camera": "following player" if installed else "fixed"}
