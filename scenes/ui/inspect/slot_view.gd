class_name SlotView
extends Button
## One Behavior Placeholder row in the Inspect panel.
## Empty -> "[ empty ]", pending -> the placed block (untested),
## cemented -> grey and locked (GDD 1.12).

const CEMENTED_COLOR := Color(0.55, 0.57, 0.6)

var slot: BehaviorSlot

@onready var stripe: ColorRect = %Stripe
@onready var slot_label: Label = %SlotLabel
@onready var block_label: Label = %BlockLabel
@onready var state_label: Label = %StateLabel


func setup(behavior_slot: BehaviorSlot, pending_block: BlockData, selected: bool) -> void:
	slot = behavior_slot
	button_pressed = selected
	slot_label.text = slot.slot_label
	if slot.is_cemented():
		var block := slot.get_correct_block()
		block_label.text = block.display_name if block else "?"
		state_label.text = "CEMENTED" if slot.allow_undo else "LOCKED"
		stripe.color = CEMENTED_COLOR
		block_label.add_theme_color_override("font_color", CEMENTED_COLOR)
	elif pending_block:
		block_label.text = pending_block.display_name
		state_label.text = "untested"
		stripe.color = pending_block.get_color()
	else:
		block_label.text = "[ empty ]"
		state_label.text = ""
		stripe.color = Color(0.2, 0.22, 0.26)
