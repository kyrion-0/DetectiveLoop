class_name PackPickup
extends Area2D
## A collectible Behavior Pack lying in the stage (GDD 1.6).
## Touching it starts the knowledge-based qualification (handled by Main).
## Main frees the pickup once the pack is claimed.

@export var pack: BehaviorPackData

var _triggered := false


func _ready() -> void:
	add_to_group(&"pack_pickup")
	body_entered.connect(_on_body_entered)
	if pack == null:
		push_warning("PackPickup '%s' has no pack assigned." % name)


func _on_body_entered(body: Node2D) -> void:
	if _triggered or pack == null or not body is Player:
		return
	_triggered = true
	Events.pack_collected.emit(pack, self)
