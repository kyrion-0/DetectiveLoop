class_name Behavior
extends Node
## Base class for one restorable behavior of an entity (a "missing function").
##
## Every behavior is a child node (usually under a "Behaviors" node), so you can
## see and toggle it in the Scene dock / Remote tree while debugging.
## A BehaviorSlot points at a Behavior. Cementing the right block sets
## installed = true; Undo sets it back to false.
##
## Body-driven behaviors (on a BehaviorBody) override tick / tick_uninstalled /
## post_tick. Other behaviors use their own _process / _physics_process and
## check `installed`.

signal installed_changed(is_installed: bool)

## The block that restores this behavior. Also the correct answer for its slot.
@export var block: BlockData
## Whether the behavior currently runs. Toggle it at runtime to debug.
@export var installed := false:
	set(value):
		if installed == value:
			return
		installed = value
		if is_node_ready():
			_on_installed_changed()
		installed_changed.emit(installed)


func _ready() -> void:
	_on_installed_changed()


## Override to react to install / uninstall (enable shapes, areas, etc.).
func _on_installed_changed() -> void:
	pass


## Called by BehaviorBody every physics frame before move_and_slide() while installed.
func tick(_body: BehaviorBody, _delta: float) -> void:
	pass


## Called by BehaviorBody every physics frame while NOT installed.
func tick_uninstalled(_body: BehaviorBody, _delta: float) -> void:
	pass


## Called by BehaviorBody after move_and_slide() while installed.
func post_tick(_body: BehaviorBody, _delta: float) -> void:
	pass


## Key/value pairs shown in the Inspect panel's Properties list.
func get_inspect_properties() -> Dictionary:
	return {}


## The entity this behavior belongs to (the root of the scene it was saved in).
func get_host() -> Node:
	return owner if owner else get_parent()
