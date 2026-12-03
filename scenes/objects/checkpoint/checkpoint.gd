class_name Checkpoint
extends Area2D
## Sets the Player's respawn point and unlocks checkpoint Undo (GDD 1.13).

@export var undo_charges_granted := 1
@export var active_color := Color(0.35, 0.85, 0.5)

var activated := false

@onready var flag: Polygon2D = $Visual/Flag


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if not body is Player:
		return
	(body as Player).spawn_position = global_position
	if activated:
		return
	activated = true
	flag.color = active_color
	GameState.add_undo_charges(undo_charges_granted)
	Events.checkpoint_reached.emit(self)
	Events.toast("Checkpoint reached! Undo available (+%d)." % undo_charges_granted, Toast.Kind.GOOD)
