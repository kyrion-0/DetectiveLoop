class_name SandboxDummy
extends BehaviorBody
## Test dummy used inside Learning Challenge sandboxes. Same Behavior nodes as
## the Player, but it "presses" right on its own when Move is installed.

@export var auto_move := 1.0

@export_group("Starting Behaviors")
@export var move_installed := false
@export var gravity_installed := false
@export var collision_installed := false

var _start_flags := {}


func _ready() -> void:
	super()
	_start_flags = {
		$Behaviors/Move: move_installed,
		$Behaviors/Gravity: gravity_installed,
		$Behaviors/Collision: collision_installed,
	}
	reset_behaviors()


func get_move_input() -> float:
	return auto_move


func reset_behaviors() -> void:
	for behavior in _start_flags:
		behavior.installed = _start_flags[behavior]
