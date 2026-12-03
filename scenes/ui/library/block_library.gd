class_name BlockLibrary
extends VBoxContainer
## The categorized block library (GDD 1.10). One tab per BlockData.Category;
## the tab order in the scene MUST match the enum order.
## Cards are rebuilt from GameState whenever the library or context changes.

signal block_chosen(block: BlockData)

const BLOCK_CARD := preload("res://scenes/ui/library/block_card.tscn")

var _slot: BehaviorSlot
var _pending_block: BlockData

@onready var tabs: TabContainer = %Tabs


func _ready() -> void:
	GameState.library_changed.connect(refresh)
	refresh()


## The selected placeholder decides which cards show the rejected marking.
func set_context(slot: BehaviorSlot, pending_block: BlockData) -> void:
	_slot = slot
	_pending_block = pending_block
	refresh()


func refresh() -> void:
	for tab_index in tabs.get_tab_count():
		var grid := tabs.get_tab_control(tab_index).get_node("Grid") as GridContainer
		for child in grid.get_children():
			grid.remove_child(child)
			child.queue_free()
		var blocks := GameState.get_blocks_in_category(tab_index)
		tabs.set_tab_title(tab_index, "%s (%d)" % [BlockData.category_name(tab_index), blocks.size()])
		for block in blocks:
			var count := GameState.get_count(block)
			if _pending_block and _pending_block.id == block.id:
				count -= 1
			var card: BlockCard = BLOCK_CARD.instantiate()
			grid.add_child(card)
			card.setup(block, count, _slot != null and _slot.is_rejected(block))
			card.pressed.connect(block_chosen.emit.bind(block))
