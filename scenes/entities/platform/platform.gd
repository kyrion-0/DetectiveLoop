@tool
class_name Platform
extends StaticBody2D
## A platform entity (static or moving). Origin is the TOP-LEFT corner, so
## `position` + `size` describe the rectangle directly when laying out stages.
## Used by platform.tscn (StaticBody2D) and moving_platform.tscn (AnimatableBody2D).

@export var size := Vector2(256, 32):
	set(value):
		size = value
		if is_node_ready():
			_apply_size()
@export var color := Color(0.42, 0.45, 0.5):
	set(value):
		color = value
		if is_node_ready():
			_apply_size()
@export var display_name := "Platform"

@export_group("Starting Behaviors")
@export var collision_installed := true
## Only used by moving platforms (needs a Behaviors/Oscillate node).
@export var movement_installed := false
## Lets checkpoint Undo release this platform's cemented blocks.
@export var allow_undo := false

@export_group("Movement")
@export var move_offset := Vector2(240, 0)
@export var move_period := 4.0


func _ready() -> void:
	_apply_size()
	if Engine.is_editor_hint():
		return
	# Each instance needs its own shapes so different sizes don't overwrite each other.
	$CollisionShape2D.shape = $CollisionShape2D.shape.duplicate()
	$Inspectable/CollisionShape2D.shape = $Inspectable/CollisionShape2D.shape.duplicate()
	_apply_size()
	$Inspectable.display_name = display_name
	$Behaviors/Collision.installed = collision_installed
	var oscillate := get_node_or_null("Behaviors/Oscillate") as OscillateBehavior
	if oscillate:
		oscillate.offset = move_offset
		oscillate.period = move_period
		oscillate.installed = movement_installed
	for slot in $Inspectable.get_slots():
		slot.allow_undo = allow_undo


func _apply_size() -> void:
	var rect := $Visual as ColorRect
	rect.position = Vector2.ZERO
	rect.size = size
	rect.color = color
	if Engine.is_editor_hint():
		return
	($CollisionShape2D.shape as RectangleShape2D).size = size
	$CollisionShape2D.position = size / 2.0
	($Inspectable/CollisionShape2D.shape as RectangleShape2D).size = size
	$Inspectable/CollisionShape2D.position = size / 2.0
	$Inspectable/Badge.position = Vector2(size.x / 2.0 - 8.0, -34.0)
