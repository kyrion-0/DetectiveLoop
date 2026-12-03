class_name KillZone
extends Area2D
## The void below the stage. Bodies that fall in are respawned.

func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if not body is BehaviorBody:
		return
	if body is Player:
		Events.player_fell.emit(body)
		Events.toast("Fell into the void. Respawned at the last checkpoint.", Toast.Kind.BAD)
	(body as BehaviorBody).respawn.call_deferred()
