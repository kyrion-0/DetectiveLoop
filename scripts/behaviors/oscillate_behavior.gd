class_name OscillateBehavior
extends Behavior
## Moves a node back and forth between its start position and start + offset.
## Use on an AnimatableBody2D (sync_to_physics on) so riders move with it.

## Defaults to the host (scene root).
@export var target: Node2D
@export var offset := Vector2(240, 0)
@export var period := 4.0

var _origin := Vector2.ZERO
var _time := 0.0


func _ready() -> void:
	if target == null:
		target = get_host() as Node2D
	if target:
		_origin = target.position
	super()


func _physics_process(delta: float) -> void:
	if not installed or target == null:
		return
	_time += delta
	var t := 0.5 - 0.5 * cos(TAU * _time / maxf(period, 0.01))
	target.position = _origin + offset * t


func get_inspect_properties() -> Dictionary:
	return {"Path offset": offset, "Period (s)": period}
