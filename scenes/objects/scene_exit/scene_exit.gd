class_name SceneExit
extends Area2D
## Scene transition (an inspectable "Scene" component, GDD 1.2.2).
## Works only when both behaviors are restored:
##   Trigger     (Logic,  On_Touch())  -> reacts when the Player touches it
##   Destination (String, Scene("...")) -> knows where to go
## Main decides which stage comes next.

@export var destination_block: BlockData

@export_group("Starting Behaviors")
@export var trigger_installed := false
@export var destination_installed := false

@export_group("Look")
@export var broken_color := Color(0.3, 0.32, 0.36)
@export var working_color := Color(0.3, 0.75, 0.9)

var _hint_cooldown := 0.0
var _used := false

@onready var trigger: Behavior = $Behaviors/Trigger
@onready var destination: Behavior = $Behaviors/Destination
@onready var door: ColorRect = $Visual/Door


func _ready() -> void:
	if destination_block:
		destination.block = destination_block
	trigger.installed_changed.connect(_refresh.unbind(1))
	destination.installed_changed.connect(_refresh.unbind(1))
	trigger.installed = trigger_installed
	destination.installed = destination_installed
	body_entered.connect(_on_body_entered)
	_refresh()


func _process(delta: float) -> void:
	_hint_cooldown = maxf(0.0, _hint_cooldown - delta)


func is_working() -> bool:
	return trigger.installed and destination.installed


func _refresh() -> void:
	door.color = working_color if is_working() else broken_color
	if is_working() and is_inside_tree():
		_check_overlap.call_deferred()


## Repaired while the Player already stands in the doorway.
func _check_overlap() -> void:
	if not monitoring:
		return
	for body in get_overlapping_bodies():
		_on_body_entered(body)


func _on_body_entered(body: Node2D) -> void:
	if not body is Player or _used:
		return
	if is_working():
		_used = true
		Events.stage_exit_reached.emit(self)
	elif _hint_cooldown <= 0.0:
		_hint_cooldown = 3.0
		Events.toast("This exit is broken. Right-click it to inspect.", Toast.Kind.BAD)
