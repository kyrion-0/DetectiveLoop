class_name Inspectable
extends Area2D
## Makes something right-clickable for the Inspect System (GDD 1.2).
##
## Put it as a child of an entity, give it a CollisionShape2D for the clickable
## area, and put BehaviorSlot nodes under a child named "Slots".
## A stage uses one with `is_stage_fallback` on: it is picked when the player
## right-clicks empty space.

## Physics layer 8 ("inspect"). Only Inspectables use it.
const INSPECT_LAYER := 1 << 7

@export var display_name := "Entity"
## "Entity", "Stage" or "Scene".
@export var kind := "Entity"
@export_multiline var description := ""
## Shakes / flashes during tests. Usually the entity's "Visual" node.
@export var visual: CanvasItem
## Shown while any slot is still empty (for example a "?" label).
@export var badge: CanvasItem
## Picked when the right-click hits nothing else.
@export var is_stage_fallback := false
## When several Inspectables overlap the cursor, the highest wins.
@export var pick_priority := 0

var _visual_base_position: Variant = null


func _ready() -> void:
	add_to_group(&"inspectable")
	collision_layer = INSPECT_LAYER
	collision_mask = 0
	monitoring = false
	for slot in get_slots():
		slot.state_changed.connect(_refresh_badge)
	_refresh_badge()


func get_slots() -> Array[BehaviorSlot]:
	var result: Array[BehaviorSlot] = []
	var root := get_node_or_null("Slots")
	if root == null:
		return result
	for child in root.get_children():
		if child is BehaviorSlot:
			result.append(child)
	return result


func has_empty_slots() -> bool:
	for slot in get_slots():
		if not slot.is_cemented():
			return true
	return false


## Key/value pairs for the Inspect panel.
func get_properties() -> Dictionary:
	var props := {"Type": kind}
	var host := owner as Node2D
	if host and not is_stage_fallback:
		props["Position"] = "(%d, %d)" % [roundi(host.global_position.x), roundi(host.global_position.y)]
	for slot in get_slots():
		if slot.behavior:
			props.merge(slot.behavior.get_inspect_properties())
	return props


## Failed test: the wrong behavior "runs improperly" (GDD 1.11.1).
func play_glitch(duration: float) -> void:
	if visual == null:
		await get_tree().create_timer(duration).timeout
		return
	if _visual_base_position == null:
		_visual_base_position = visual.get("position")
	var base: Vector2 = _visual_base_position
	var base_modulate := visual.modulate
	visual.modulate = Color(1.0, 0.3, 0.3, base_modulate.a)
	var tween := create_tween()
	var steps := 10
	for i in steps:
		var jitter := Vector2(randf_range(-7.0, 7.0), randf_range(-4.0, 4.0))
		tween.tween_property(visual, "position", base + jitter, duration / steps)
	tween.tween_property(visual, "position", base, 0.0)
	await tween.finished
	visual.modulate = base_modulate


## Passed test: short bright flash (GDD 1.11.2).
func play_cement_flash() -> void:
	if visual == null:
		return
	var base_modulate := visual.modulate
	visual.modulate = Color(0.6, 1.6, 0.8, base_modulate.a)
	var tween := create_tween()
	tween.tween_property(visual, "modulate", base_modulate, 0.5)


func _refresh_badge() -> void:
	if badge:
		badge.visible = has_empty_slots()
