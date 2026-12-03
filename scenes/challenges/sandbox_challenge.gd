class_name SandboxChallenge
extends Node2D
## Root of a Learning Challenge sandbox (GDD 1.8). Runs inside a SubViewport of
## the LearningChallenge UI. It mixes the three challenge approaches:
##   practical    - a goal the dummy must reach,
##   logic        - choosing which behaviors the dummy needs,
##   experimental - switching behaviors on and off freely and watching the result.
## Solved when the dummy stands inside `goal` for `hold_time` seconds.

signal solved

@export_multiline var goal_text := "Get the dummy into the green zone."
@export var dummy: SandboxDummy
@export var goal: Area2D
## Behaviors the player may switch on and off (shown as toggles).
@export var toggleable: Array[NodePath] = []
## The dummy respawns when it falls below this y.
@export var reset_below_y := 320.0
@export var hold_time := 0.3

var is_solved := false
var _hold := 0.0


func _physics_process(delta: float) -> void:
	if dummy == null or goal == null:
		return
	if dummy.global_position.y > reset_below_y:
		dummy.respawn()
	if is_solved:
		return
	if goal.overlaps_body(dummy) and dummy.is_on_floor():
		_hold += delta
		if _hold >= hold_time:
			is_solved = true
			solved.emit()
	else:
		_hold = 0.0


func get_toggleables() -> Array[Behavior]:
	var result: Array[Behavior] = []
	for path in toggleable:
		var behavior := get_node_or_null(path) as Behavior
		if behavior:
			result.append(behavior)
	return result


func reset_sandbox() -> void:
	dummy.respawn()
	dummy.reset_behaviors()
	_hold = 0.0
