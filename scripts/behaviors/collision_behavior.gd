class_name CollisionBehavior
extends Behavior
## Turns physical collision on or off for a CollisionObject2D.
## - Moving bodies (Player): toggle the MASK, so it stops touching the world but
##   trigger areas (packs, checkpoints) still detect it.
## - Solid things (Platform): toggle the LAYER, so nothing can stand on it.
## The layer/mask values saved in the scene are the "installed" values.

## Defaults to the host (scene root).
@export var target: CollisionObject2D
@export var toggle_layer := false
@export var toggle_mask := true
## Optional visual that turns see-through while collision is missing.
@export var ghost_visual: CanvasItem
@export_range(0.0, 1.0) var ghost_alpha := 0.35

var _layer := 0
var _mask := 0
var _cached := false


func _on_installed_changed() -> void:
	if target == null:
		target = get_host() as CollisionObject2D
	if target == null:
		return
	if not _cached:
		_layer = target.collision_layer
		_mask = target.collision_mask
		_cached = true
	if toggle_layer:
		target.collision_layer = _layer if installed else 0
	if toggle_mask:
		target.collision_mask = _mask if installed else 0
	if ghost_visual:
		ghost_visual.modulate.a = 1.0 if installed else ghost_alpha


func get_inspect_properties() -> Dictionary:
	return {"Solid": installed}
