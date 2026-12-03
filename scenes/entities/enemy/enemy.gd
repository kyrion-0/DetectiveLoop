class_name Enemy
extends BehaviorBody
## Enemy entity. Gravity and body Collision are built in (no slot).
## Restorable: Patrol (Patrol()), TurnAround (Turn_At_Wall()), Hurtbox (Hurtbox()).

@export var start_facing_left := false

@export_group("Starting Behaviors")
@export var patrol_installed := false
@export var turn_installed := false
@export var hurtbox_installed := false

@onready var visual: Node2D = $Visual


func _ready() -> void:
	super()
	facing = -1.0 if start_facing_left else 1.0
	$Behaviors/Patrol.installed = patrol_installed
	$Behaviors/TurnAround.installed = turn_installed
	$Behaviors/Hurtbox.installed = hurtbox_installed


func get_move_input() -> float:
	return facing


func respawn() -> void:
	super()
	facing = -1.0 if start_facing_left else 1.0


func _physics_process(delta: float) -> void:
	super(delta)
	visual.scale.x = facing
