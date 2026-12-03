class_name BehaviorBody
extends CharacterBody2D
## A CharacterBody2D whose movement is built only from its Behavior children.
## With no behaviors installed it just hangs in the air and does nothing.
## Player, Enemy and the challenge Dummy extend this.
##
## Each physics frame: every behavior under `behaviors_root` runs tick() (or
## tick_uninstalled()), in Scene dock order, then move_and_slide(), then post_tick().

## Defaults to the child node named "Behaviors".
@export var behaviors_root: Node

## +1 = right, -1 = left. Written by MoveBehavior / TurnAroundBehavior.
var facing := 1.0
## True while a failed test plays its glitch, or the body is otherwise on hold.
var frozen := false
## Where respawn() puts the body. Checkpoints update it for the Player.
var spawn_position := Vector2.ZERO

var _behaviors: Array[Behavior] = []


func _ready() -> void:
	spawn_position = global_position
	if behaviors_root == null:
		behaviors_root = get_node_or_null("Behaviors")
	_collect_behaviors()


func _physics_process(delta: float) -> void:
	if frozen:
		return
	for behavior in _behaviors:
		if behavior.installed:
			behavior.tick(self, delta)
		else:
			behavior.tick_uninstalled(self, delta)
	move_and_slide()
	for behavior in _behaviors:
		if behavior.installed:
			behavior.post_tick(self, delta)


## Override: -1..1 horizontal intent.
func get_move_input() -> float:
	return 0.0


## Override: true on the frame the body wants to jump.
func wants_jump() -> bool:
	return false


func respawn() -> void:
	teleport(spawn_position)


func teleport(to: Vector2) -> void:
	global_position = to
	velocity = Vector2.ZERO
	reset_physics_interpolation()


func get_behaviors() -> Array[Behavior]:
	return _behaviors


func _collect_behaviors() -> void:
	_behaviors.clear()
	if behaviors_root == null:
		return
	for child in behaviors_root.get_children():
		if child is Behavior:
			_behaviors.append(child)
