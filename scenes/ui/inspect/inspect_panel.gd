class_name InspectPanel
extends Control
## Inspect window (GDD 1.2): properties + Behavior Placeholders of the inspected
## component on the left, the block library on the right.
##
## Flow: select a placeholder -> pick a block (it is placed, untested) -> Test.
## Test closes the panel and hands the attempt to ReconstructionController.
## Undo (checkpoint) releases the selected cemented block.

signal test_requested(slot: BehaviorSlot, block: BlockData)
signal undo_requested(slot: BehaviorSlot)
signal closed

const SLOT_VIEW := preload("res://scenes/ui/inspect/slot_view.tscn")

var target: Inspectable
var selected_slot: BehaviorSlot
var pending_slot: BehaviorSlot
var pending_block: BlockData

@onready var title_label: Label = %TitleLabel
@onready var kind_label: Label = %KindLabel
@onready var description_label: Label = %DescriptionLabel
@onready var properties_text: RichTextLabel = %PropertiesText
@onready var slot_list: VBoxContainer = %SlotList
@onready var block_library: BlockLibrary = %BlockLibrary
@onready var message_label: Label = %MessageLabel
@onready var undo_button: Button = %UndoButton
@onready var test_button: Button = %TestButton
@onready var close_button: Button = %CloseButton


func _ready() -> void:
	hide()
	test_button.pressed.connect(_on_test_pressed)
	undo_button.pressed.connect(_on_undo_pressed)
	close_button.pressed.connect(close)
	block_library.block_chosen.connect(_on_block_chosen)
	GameState.undo_charges_changed.connect(func(_c: int) -> void: refresh())


func _unhandled_key_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


func open(inspect_target: Inspectable) -> void:
	target = inspect_target
	pending_slot = null
	pending_block = null
	selected_slot = _first_open_slot()
	_set_message("Select a Behavior Placeholder, then pick a block from the library." if target.has_empty_slots() else "Everything here is already reconstructed.")
	show()
	refresh()


func close() -> void:
	if not visible:
		return
	hide()
	target = null
	pending_slot = null
	pending_block = null
	closed.emit()


func refresh() -> void:
	if target == null or not visible:
		return
	title_label.text = target.display_name
	kind_label.text = target.kind
	description_label.text = target.description
	properties_text.text = _format_properties(target.get_properties())
	_rebuild_slots()
	block_library.set_context(selected_slot, pending_block)
	_update_buttons()


func _rebuild_slots() -> void:
	for child in slot_list.get_children():
		slot_list.remove_child(child)
		child.queue_free()
	var slots := target.get_slots()
	if slots.is_empty():
		var label := Label.new()
		label.text = "No behavior placeholders."
		slot_list.add_child(label)
		return
	for slot in slots:
		var view: SlotView = SLOT_VIEW.instantiate()
		slot_list.add_child(view)
		view.setup(slot, pending_block if slot == pending_slot else null, slot == selected_slot)
		view.pressed.connect(_on_slot_pressed.bind(slot))


func _update_buttons() -> void:
	test_button.disabled = pending_block == null
	var undo_possible := selected_slot != null and selected_slot.can_undo()
	undo_button.disabled = not undo_possible or GameState.undo_charges <= 0
	undo_button.text = "Undo (%d)" % GameState.undo_charges
	if GameState.undo_charges <= 0:
		undo_button.tooltip_text = "Reach a checkpoint to unlock Undo."
	elif selected_slot and selected_slot.is_cemented() and not selected_slot.allow_undo:
		undo_button.tooltip_text = "This block is part of the level and can't be undone."
	else:
		undo_button.tooltip_text = "Release the selected cemented block back to the library."


func _on_slot_pressed(slot: BehaviorSlot) -> void:
	if slot == selected_slot and slot == pending_slot:
		pending_slot = null
		pending_block = null
		_set_message("Block taken back to the library.")
	elif slot.is_cemented():
		_set_message("%s is cemented. Only Undo can release it." % slot.slot_label)
	else:
		_set_message("Placeholder: %s. Pick a block from the library." % slot.slot_label)
	selected_slot = slot
	refresh()


func _on_block_chosen(block: BlockData) -> void:
	if selected_slot == null:
		_set_message("Select a Behavior Placeholder first.")
		return
	if selected_slot.is_cemented():
		_set_message("That placeholder is already cemented.")
		return
	if selected_slot.is_rejected(block):
		_set_message("[NOT THE RIGHT PLACE] %s already failed here." % block.display_name)
		return
	pending_slot = selected_slot
	pending_block = block
	_set_message("%s placed in %s. Press Test to try it." % [block.display_name, selected_slot.slot_label])
	refresh()


func _on_test_pressed() -> void:
	if pending_slot == null or pending_block == null:
		return
	var slot := pending_slot
	var block := pending_block
	close()
	test_requested.emit(slot, block)


func _on_undo_pressed() -> void:
	if selected_slot:
		undo_requested.emit(selected_slot)


func _first_open_slot() -> BehaviorSlot:
	var slots := target.get_slots()
	for slot in slots:
		if not slot.is_cemented():
			return slot
	return slots[0] if not slots.is_empty() else null


func _format_properties(props: Dictionary) -> String:
	var lines: PackedStringArray = []
	for key in props:
		lines.append("[color=#9aa4b2]%s:[/color] %s" % [key, str(props[key])])
	return "\n".join(lines)


func _set_message(text: String) -> void:
	message_label.text = text
