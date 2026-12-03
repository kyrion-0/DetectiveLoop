class_name BehaviorPackData
extends Resource
## A collectible Behavior Pack (GDD 1.6). Claiming it adds its blocks to the library.
## Packs live in res://data/packs/ and are placed in stages with a PackPickup.

@export var id: StringName
## Revealed only after the pack is claimed, so it doesn't give the answer away.
@export var title := "Behavior Pack"
@export var blocks: Array[BlockData] = []
## How many copies of each block the pack grants.
@export var copies_per_block := 1
@export var question: QuestionData
## Sandbox scene for the Learning Challenge (root must be a SandboxChallenge).
## Leave empty for the text-only "read the blocks" challenge.
@export var challenge_scene: PackedScene


func get_block_names() -> String:
	var names: PackedStringArray = []
	for block in blocks:
		if block:
			names.append(block.display_name)
	return ", ".join(names)
