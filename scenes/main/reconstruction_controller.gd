class_name ReconstructionController
extends Node
## Runs the core reconstruction workflow (GDD section 2):
##   Inspect (right-click / Tab) -> the player places a block in the panel -> Test
##   -> Cement (correct) or Recover (wrong: glitch, rewind, slot empties, block marked)
##   -> Undo with checkpoint charges.

@export var main: Main
@export var inspect_panel: InspectPanel
@export var hud: HUD
## How long the wrong behavior "runs improperly" before the rewind (GDD 1.11.1).
@export var glitch_duration := 0.8

## Set by Main when a stage loads.
var stage: Stage

var _target: Inspectable
var _rewind_position := Vector2.ZERO
var _busy := false


func _ready() -> void:
	inspect_panel.test_requested.connect(_on_test_requested)
	inspect_panel.undo_requested.connect(_on_undo_requested)
	inspect_panel.closed.connect(_on_panel_closed)
	Events.touch_inspect_requested.connect(_on_touch_inspect_requested)


func _unhandled_input(event: InputEvent) -> void:
	if not _can_inspect():
		return
	if event.is_action_pressed(&"inspect"):
		inspect(pick_at_mouse(true))
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"inspect_player"):
		inspect(stage.player.inspectable)
		get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	if not _can_inspect():
		hud.set_hover("")
		return
	var hovered := pick_at_mouse(false)
	hud.set_hover(hovered.display_name if hovered else "")


func inspect(target: Inspectable) -> void:
	if target == null or not _can_inspect():
		return
	_target = target
	# "Previous position" for the rewind after a failed test.
	_rewind_position = stage.player.global_position
	main.push_modal()
	inspect_panel.open(target)


## Inspectable under the mouse. With allow_fallback, empty space returns the stage.
func pick_at_mouse(allow_fallback: bool) -> Inspectable:
	return pick_at(stage.get_global_mouse_position(), allow_fallback)


## Inspectable at a world position. With allow_fallback, empty space returns the stage.
func pick_at(world_position: Vector2, allow_fallback: bool) -> Inspectable:
	var query := PhysicsPointQueryParameters2D.new()
	query.position = world_position
	query.collide_with_areas = true
	query.collide_with_bodies = false
	query.collision_mask = Inspectable.INSPECT_LAYER
	var best: Inspectable = null
	for hit in stage.get_world_2d().direct_space_state.intersect_point(query, 16):
		var candidate := hit.collider as Inspectable
		if candidate == null or candidate.is_stage_fallback:
			continue
		if best == null or candidate.pick_priority > best.pick_priority:
			best = candidate
	if best == null and allow_fallback:
		best = stage.stage_inspectable
	return best


func _can_inspect() -> bool:
	return stage != null and is_instance_valid(stage) and not main.is_modal() and not _busy


## TouchControls: a tap in Inspect mode, in viewport coordinates.
func _on_touch_inspect_requested(screen_position: Vector2) -> void:
	if not _can_inspect():
		return
	inspect(pick_at(stage.get_canvas_transform().affine_inverse() * screen_position, true))


func _on_panel_closed() -> void:
	main.pop_modal()


func _on_test_requested(slot: BehaviorSlot, block: BlockData) -> void:
	_busy = true
	var target := _target
	# Let the world wake up before the behavior is tried.
	await get_tree().physics_frame
	if slot.accepts(block):
		_cement(target, slot, block)
	else:
		await _reject(target, slot, block)
	_busy = false


## GDD 1.11.2: grey, locked, "That's right! And now its cemented!"
func _cement(target: Inspectable, slot: BehaviorSlot, block: BlockData) -> void:
	GameState.remove_block(block)
	slot.cement()
	target.play_cement_flash()
	Events.slot_cemented.emit(slot)
	Events.toast("That's right! And now its cemented!", Toast.Kind.GOOD)


## GDD 1.11.1: runs improperly, player rewound, slot empty, block marked for this slot.
func _reject(target: Inspectable, slot: BehaviorSlot, block: BlockData) -> void:
	var player := stage.player
	player.frozen = true
	Events.toast("Testing %s in %s..." % [block.display_name, slot.slot_label], Toast.Kind.INFO)
	await target.play_glitch(glitch_duration)
	if is_instance_valid(player):
		player.teleport(_rewind_position)
		player.frozen = false
	slot.mark_rejected(block)
	Events.slot_rejected.emit(slot, block)
	Events.toast("[NOT THE RIGHT PLACE] %s doesn't belong in %s." % [block.display_name, slot.slot_label], Toast.Kind.BAD)


## GDD 1.13.1: release one cemented block back to the library.
func _on_undo_requested(slot: BehaviorSlot) -> void:
	if not slot.can_undo() or not GameState.use_undo_charge():
		return
	var block := slot.get_correct_block()
	slot.release()
	GameState.add_block(block)
	Events.slot_released.emit(slot)
	Events.toast("Undo: %s returned to your library." % block.display_name, Toast.Kind.INFO)
	inspect_panel.refresh()
