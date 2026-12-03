class_name BlockCard
extends Button
## One block in the library. Rejected = this block failed in the selected
## placeholder: blacked out, X in the corner, [NOT THE RIGHT PLACE] (GDD 1.11.1).

var block: BlockData

@onready var stripe: ColorRect = %Stripe
@onready var name_label: Label = %NameLabel
@onready var count_label: Label = %CountLabel
@onready var category_label: Label = %CategoryLabel
@onready var blackout: ColorRect = %Blackout
@onready var x_mark: Label = %XMark
@onready var reject_label: Label = %RejectLabel


func setup(block_data: BlockData, count: int, rejected: bool) -> void:
	block = block_data
	stripe.color = block.get_color()
	name_label.text = block.display_name
	category_label.text = block.get_category_name()
	count_label.text = "x%d" % count
	tooltip_text = block.description
	blackout.visible = rejected
	x_mark.visible = rejected
	reject_label.visible = rejected
	disabled = rejected or count <= 0
