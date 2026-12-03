class_name TurnAroundBehavior
extends Behavior
## AI / Logic: flip the body's facing when it hits a wall or reaches a ledge.

## Ray pointing down, slightly in front of the body. Mirrored when facing changes.
@export var edge_ray: RayCast2D
@export var turn_cooldown := 0.2

var _cooldown := 0.0


func post_tick(body: BehaviorBody, delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
	if _cooldown > 0.0:
		return
	var at_ledge := edge_ray != null and body.is_on_floor() and not edge_ray.is_colliding()
	if body.is_on_wall() or at_ledge:
		body.facing *= -1.0
		_cooldown = turn_cooldown
	if edge_ray:
		edge_ray.position.x = absf(edge_ray.position.x) * body.facing
		edge_ray.force_raycast_update()


func get_inspect_properties() -> Dictionary:
	return {"Turns at walls": installed}
