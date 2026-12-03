class_name BehaviorSlot
extends Node
## A Behavior Placeholder (GDD 1.3): one missing behavior of an Inspectable.
##
## The correct block is `behavior.block`. The slot is cemented exactly when its
## behavior is installed, so a behavior that starts installed shows as a
## cemented slot.

signal state_changed

## Label shown in the Inspect panel, e.g. "Movement", "AI / Logic".
@export var slot_label := "Behavior"
## The Behavior this placeholder restores.
@export var behavior: Behavior
## Whether checkpoint Undo may release this slot (GDD 1.13).
@export var allow_undo := true

## Block ids already tested here and rejected (GDD 1.11.1). The marking belongs
## to this block + placeholder pair only.
var rejected_block_ids: Array[StringName] = []


func _ready() -> void:
	if behavior:
		behavior.installed_changed.connect(func(_installed: bool) -> void: state_changed.emit())
	else:
		push_warning("BehaviorSlot '%s' has no behavior assigned." % get_path())


func get_correct_block() -> BlockData:
	return behavior.block if behavior else null


func is_cemented() -> bool:
	return behavior != null and behavior.installed


func accepts(block: BlockData) -> bool:
	var correct := get_correct_block()
	return block != null and correct != null and block.id == correct.id


func is_rejected(block: BlockData) -> bool:
	return block != null and rejected_block_ids.has(block.id)


func mark_rejected(block: BlockData) -> void:
	if block and not rejected_block_ids.has(block.id):
		rejected_block_ids.append(block.id)
		state_changed.emit()


func can_undo() -> bool:
	return allow_undo and is_cemented()


## Lock the correct block in. Called by ReconstructionController after a passed test.
func cement() -> void:
	if behavior:
		behavior.installed = true


## Release the cemented block (Undo). The caller returns the block to the library.
func release() -> void:
	if behavior:
		behavior.installed = false
