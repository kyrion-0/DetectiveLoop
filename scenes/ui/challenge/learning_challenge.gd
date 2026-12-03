class_name LearningChallenge
extends Control
## Learning Challenge after a wrong answer (GDD 1.8). Finishing it does NOT
## grant the pack: Main asks the original question again (GDD 1.9).
##
## With pack.challenge_scene: the sandbox runs in the SubViewport and the
## player toggles the dummy's behaviors until it reaches the goal.
## Without it: text mode, the player reads what every block in the pack does.

signal finished

var _sandbox: SandboxChallenge
var _unread: Array[BlockData] = []

@onready var hint_label: Label = %HintLabel
@onready var goal_label: Label = %GoalLabel
@onready var viewport_frame: SubViewportContainer = %ViewportFrame
@onready var sub_viewport: SubViewport = %SubViewport
@onready var sandbox_side: VBoxContainer = %SandboxSide
@onready var toggle_list: VBoxContainer = %ToggleList
@onready var reset_button: Button = %ResetButton
@onready var read_side: VBoxContainer = %ReadSide
@onready var read_list: VBoxContainer = %ReadList
@onready var status_label: Label = %StatusLabel
@onready var continue_button: Button = %ContinueButton


func _ready() -> void:
	hide()
	reset_button.pressed.connect(_on_reset_pressed)
	continue_button.pressed.connect(_on_continue_pressed)


func open(pack: BehaviorPackData) -> void:
	_clear()
	hint_label.text = pack.question.hint if pack.question else ""
	status_label.text = ""
	continue_button.disabled = true
	var has_sandbox := pack.challenge_scene != null
	viewport_frame.visible = has_sandbox
	sandbox_side.visible = has_sandbox
	read_side.visible = not has_sandbox
	if has_sandbox:
		_open_sandbox(pack.challenge_scene)
	else:
		_open_reading(pack)
	show()


func _open_sandbox(scene: PackedScene) -> void:
	_sandbox = scene.instantiate() as SandboxChallenge
	sub_viewport.add_child(_sandbox)
	goal_label.text = "Goal: " + _sandbox.goal_text
	_sandbox.solved.connect(_complete)
	for behavior in _sandbox.get_toggleables():
		var toggle := CheckButton.new()
		toggle.text = behavior.block.display_name if behavior.block else String(behavior.name)
		toggle.button_pressed = behavior.installed
		toggle.toggled.connect(func(on: bool) -> void: behavior.installed = on)
		behavior.installed_changed.connect(func(on: bool) -> void: toggle.set_pressed_no_signal(on))
		toggle_list.add_child(toggle)


func _open_reading(pack: BehaviorPackData) -> void:
	goal_label.text = "Goal: read what every block in this pack does."
	for block in pack.blocks:
		_unread.append(block)
		var button := Button.new()
		button.text = "Read  " + block.display_name
		button.custom_minimum_size = Vector2(0, 40)
		button.pressed.connect(_on_read_pressed.bind(block, button))
		read_list.add_child(button)


func _on_read_pressed(block: BlockData, button: Button) -> void:
	status_label.text = "%s  [%s]\n%s" % [block.display_name, block.get_category_name(), block.description]
	button.modulate = Color(0.6, 1.0, 0.7)
	_unread.erase(block)
	if _unread.is_empty():
		_complete()


func _complete() -> void:
	continue_button.disabled = false
	if _sandbox:
		status_label.text = "Challenge complete! Now try the question again."


func _on_reset_pressed() -> void:
	if _sandbox:
		_sandbox.reset_sandbox()


func _on_continue_pressed() -> void:
	_clear()
	hide()
	finished.emit()


func _clear() -> void:
	if _sandbox:
		_sandbox.queue_free()
		_sandbox = null
	_unread.clear()
	for list in [toggle_list, read_list]:
		for child in list.get_children():
			child.queue_free()
