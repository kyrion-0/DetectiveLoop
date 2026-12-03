class_name Player
extends BehaviorBody
## The Player entity. Everything it can do comes from its Behaviors:
## Move (Input_Read()), Jump (Jump()), Gravity (Gravity()), Collision (Collision()).
## Set which ones work at the start of a stage in "Starting Behaviors".

@export_group("Starting Behaviors")
@export var movement_installed := false
@export var jump_installed := false
@export var gravity_installed := false
@export var collision_installed := false

@onready var inspectable: Inspectable = $Inspectable
@onready var visual: Node2D = $Visual
@onready var animation_player: AnimationPlayer = $Visual/AnimationPlayer
@onready var move_behavior: Behavior = $Behaviors/Move
@onready var jump_behavior: Behavior = $Behaviors/Jump
@onready var gravity_behavior: Behavior = $Behaviors/Gravity
@onready var collision_behavior: Behavior = $Behaviors/Collision


func _ready() -> void:
	super()
	add_to_group(&"player")
	move_behavior.installed = movement_installed
	jump_behavior.installed = jump_installed
	gravity_behavior.installed = gravity_installed
	collision_behavior.installed = collision_installed


func get_move_input() -> float:
	return Input.get_axis(&"move_left", &"move_right")


func wants_jump() -> bool:
	return Input.is_action_just_pressed(&"jump")


func _physics_process(delta: float) -> void:
	super(delta)
	_update_visual()


func _update_visual() -> void:
	visual.scale.x = absf(visual.scale.x) * (1.0 if facing >= 0.0 else -1.0)
	var grounded := is_on_floor() or not gravity_behavior.installed
	var walking := not frozen and absf(velocity.x) > 10.0 and grounded
	var anim := &"walk" if walking else &"idle"
	if animation_player.current_animation != anim:
		animation_player.play(anim)
