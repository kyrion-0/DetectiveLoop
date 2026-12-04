extends Node
## Global signal bus (autoload "Events"). Gameplay objects emit here so they
## don't need references to Main or the UI.

## A PackPickup touched by the player. Main runs the qualification flow.
signal pack_collected(pack: BehaviorPackData, pickup: Node)
signal pack_claimed(pack: BehaviorPackData)

signal slot_cemented(slot: BehaviorSlot)
signal slot_rejected(slot: BehaviorSlot, block: BlockData)
signal slot_released(slot: BehaviorSlot)

signal checkpoint_reached(checkpoint: Node)
signal player_hurt(player: Node)
signal player_fell(player: Node)
signal stage_exit_reached(exit: Node)

## Touch controls: inspect whatever is at this viewport position (= right-click there).
signal touch_inspect_requested(screen_position: Vector2)

## kind: Toast.Kind (INFO, GOOD, BAD)
signal toast_requested(text: String, kind: int)


func toast(text: String, kind: int = 0) -> void:
	toast_requested.emit(text, kind)
