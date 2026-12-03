class_name Main
extends Node
## Game root (main.tscn). Loads stages into World, pauses the world while a
## panel is open, and runs the Behavior Pack qualification flow (GDD 1.9).
##
## Debug keys (debug builds only):
##   F1  claim every pack left in the stage
##   F2  +1 Undo charge
##   F5  restart the current stage (library restored to stage start)

@export var stages: Array[PackedScene] = []
@export var show_title_screen := true
## Stage loaded when Start is pressed (or on boot when the title is skipped).
@export var start_stage_index := 0

var current_stage: Stage
var stage_index := -1

var _modal_count := 0
var _stage_start_snapshot := {}

@onready var world: Node2D = $World
@onready var controller: ReconstructionController = $ReconstructionController
@onready var hud: HUD = $UI/HUD
@onready var quiz: QuizDialog = $UI/QuizDialog
@onready var challenge: LearningChallenge = $UI/LearningChallenge
@onready var toast: Toast = $UI/Toast
@onready var title_screen: TitleScreen = $UI/TitleScreen
@onready var end_screen: EndScreen = $UI/EndScreen


func _ready() -> void:
	Events.toast_requested.connect(toast.show_message)
	Events.pack_collected.connect(_on_pack_collected)
	Events.stage_exit_reached.connect(_on_stage_exit_reached)
	title_screen.start_pressed.connect(start_game)
	end_screen.restart_pressed.connect(show_title)
	if show_title_screen:
		show_title()
	else:
		start_game()


func _unhandled_input(event: InputEvent) -> void:
	if not OS.is_debug_build() or current_stage == null or is_modal():
		return
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	match key.keycode:
		KEY_F1:
			for pickup in get_tree().get_nodes_in_group(&"pack_pickup"):
				GameState.claim_pack(pickup.pack)
				pickup.queue_free()
			Events.toast("[DEBUG] All packs in this stage claimed.")
		KEY_F2:
			GameState.add_undo_charges(1)
			Events.toast("[DEBUG] +1 Undo.")
		KEY_F5:
			GameState.restore_snapshot(_stage_start_snapshot)
			load_stage.call_deferred(stage_index)


# --- Game flow -------------------------------------------------------------

func show_title() -> void:
	_unload_stage()
	hud.hide()
	end_screen.hide()
	title_screen.show()


func start_game() -> void:
	GameState.reset()
	title_screen.hide()
	end_screen.hide()
	load_stage(start_stage_index)


func load_stage(index: int) -> void:
	_unload_stage()
	if index < 0 or index >= stages.size():
		push_error("Main: no stage at index %d." % index)
		return
	stage_index = index
	current_stage = stages[index].instantiate() as Stage
	world.add_child(current_stage)
	controller.stage = current_stage
	_stage_start_snapshot = GameState.make_snapshot()
	_modal_count = 0
	_apply_modal()
	hud.set_stage_title(current_stage.stage_title)
	hud.show()


func _unload_stage() -> void:
	controller.stage = null
	if current_stage:
		world.remove_child(current_stage)
		current_stage.queue_free()
		current_stage = null


func _on_stage_exit_reached(_exit: Node) -> void:
	_advance_stage.call_deferred()


func _advance_stage() -> void:
	if stage_index + 1 < stages.size():
		load_stage(stage_index + 1)
	else:
		_unload_stage()
		hud.hide()
		end_screen.open("Every behavior is back in place. Packs claimed: %d." % GameState.claimed_pack_ids.size())


# --- Modal state (world paused while a panel is open) ----------------------

func is_modal() -> bool:
	return _modal_count > 0


func push_modal() -> void:
	_modal_count += 1
	_apply_modal()


func pop_modal() -> void:
	_modal_count = maxi(0, _modal_count - 1)
	_apply_modal()


## We disable the World node instead of pausing the SceneTree, so the
## Learning Challenge sandbox (its own SubViewport) keeps its physics running.
func _apply_modal() -> void:
	world.process_mode = Node.PROCESS_MODE_DISABLED if is_modal() else Node.PROCESS_MODE_INHERIT


# --- Behavior Pack qualification (GDD 1.7 - 1.9) ---------------------------

func _on_pack_collected(pack: BehaviorPackData, pickup: Node) -> void:
	# Deferred: we are inside a physics callback here.
	_run_qualification.call_deferred(pack, pickup)


func _run_qualification(pack: BehaviorPackData, pickup: Node) -> void:
	push_modal()
	var is_retry := false
	while true:
		quiz.open(pack, is_retry)
		var correct: bool = await quiz.answered
		if correct:
			break
		challenge.open(pack)
		await challenge.finished
		is_retry = true
	GameState.claim_pack(pack)
	if is_instance_valid(pickup):
		pickup.queue_free()
	pop_modal()
	Events.toast("%s claimed: %s" % [pack.title, pack.get_block_names()], Toast.Kind.GOOD)
