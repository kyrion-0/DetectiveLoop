class_name HurtboxBehavior
extends Behavior
## Sends the Player back to its checkpoint when it touches the hurtbox area.

@export var hurtbox: Area2D


func _ready() -> void:
	if hurtbox:
		hurtbox.body_entered.connect(_on_body_entered)
	super()


func _on_installed_changed() -> void:
	if hurtbox:
		hurtbox.set_deferred("monitoring", installed)


func _on_body_entered(body: Node2D) -> void:
	if installed and body is Player:
		Events.player_hurt.emit(body)
		body.respawn.call_deferred()


func get_inspect_properties() -> Dictionary:
	return {"Hurts player": installed}
