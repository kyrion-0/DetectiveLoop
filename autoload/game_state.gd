extends Node
## Run-wide player progress (autoload "GameState"): the categorized block
## library (GDD 1.10), claimed packs and Undo charges (GDD 1.13).
## Stage objects (slots, behaviors) hold their own state; this only holds what
## carries over between stages.

signal library_changed
signal undo_charges_changed(charges: int)

## block id -> { "block": BlockData, "count": int }
var library: Dictionary = {}
var claimed_pack_ids: Array[StringName] = []
var undo_charges := 0


func reset() -> void:
	library.clear()
	claimed_pack_ids.clear()
	undo_charges = 0
	library_changed.emit()
	undo_charges_changed.emit(undo_charges)


# --- Library ---------------------------------------------------------------

func add_block(block: BlockData, amount: int = 1) -> void:
	if block == null:
		return
	if library.has(block.id):
		library[block.id].count += amount
	else:
		library[block.id] = {"block": block, "count": amount}
	library_changed.emit()


## Returns false if the player has no copy left.
func remove_block(block: BlockData) -> bool:
	if block == null or get_count(block) <= 0:
		return false
	library[block.id].count -= 1
	library_changed.emit()
	return true


func get_count(block: BlockData) -> int:
	if block == null or not library.has(block.id):
		return 0
	return library[block.id].count


## Owned blocks (count > 0) of one category, in the order they were claimed.
func get_blocks_in_category(category: int) -> Array[BlockData]:
	var result: Array[BlockData] = []
	for entry in library.values():
		var block: BlockData = entry.block
		if block.category == category and entry.count > 0:
			result.append(block)
	return result


func claim_pack(pack: BehaviorPackData) -> void:
	if pack == null:
		return
	for block in pack.blocks:
		add_block(block, pack.copies_per_block)
	if not claimed_pack_ids.has(pack.id):
		claimed_pack_ids.append(pack.id)
	Events.pack_claimed.emit(pack)


# --- Undo ------------------------------------------------------------------

func add_undo_charges(amount: int) -> void:
	undo_charges += amount
	undo_charges_changed.emit(undo_charges)


func use_undo_charge() -> bool:
	if undo_charges <= 0:
		return false
	undo_charges -= 1
	undo_charges_changed.emit(undo_charges)
	return true


# --- Snapshots (stage restart) ---------------------------------------------

func make_snapshot() -> Dictionary:
	var lib := {}
	for id in library:
		lib[id] = {"block": library[id].block, "count": library[id].count}
	return {"library": lib, "packs": claimed_pack_ids.duplicate(), "undo": undo_charges}


func restore_snapshot(snapshot: Dictionary) -> void:
	library = {}
	for id in snapshot.library:
		library[id] = {"block": snapshot.library[id].block, "count": snapshot.library[id].count}
	claimed_pack_ids = snapshot.packs.duplicate()
	undo_charges = snapshot.undo
	library_changed.emit()
	undo_charges_changed.emit(undo_charges)
