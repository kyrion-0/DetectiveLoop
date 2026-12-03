class_name BlockData
extends Resource
## One Functional Logic Block (GDD 1.4), for example "Gravity()".
## Blocks live in res://data/blocks/ as .tres files. A Behavior node points at the
## block that restores it, so the block is the "answer" for that Behavior Placeholder.

enum Category { MOVEMENT, PHYSICS, COLLISION, LOGIC, INTERACTION, MAP, STRING }

const CATEGORY_NAMES := {
	Category.MOVEMENT: "Movement",
	Category.PHYSICS: "Physics",
	Category.COLLISION: "Collision",
	Category.LOGIC: "Logic",
	Category.INTERACTION: "Interaction",
	Category.MAP: "Map",
	Category.STRING: "String",
}

## Placeholder colors only (Scratch-like). Final palette comes from the art team.
const CATEGORY_COLORS := {
	Category.MOVEMENT: Color("4c97ff"),
	Category.PHYSICS: Color("ff8c1a"),
	Category.COLLISION: Color("59c059"),
	Category.LOGIC: Color("ffbf00"),
	Category.INTERACTION: Color("9966ff"),
	Category.MAP: Color("0fbd8c"),
	Category.STRING: Color("ff6680"),
}

## Unique key. Used for compatibility checks and the library inventory.
@export var id: StringName
## Text shown on the block, e.g. "Gravity()".
@export var display_name := "Block()"
@export var category: Category = Category.MOVEMENT
@export_multiline var description := ""


static func category_name(category_value: int) -> String:
	return CATEGORY_NAMES.get(category_value, "Unknown")


static func category_color(category_value: int) -> Color:
	return CATEGORY_COLORS.get(category_value, Color.GRAY)


func get_category_name() -> String:
	return category_name(category)


func get_color() -> Color:
	return category_color(category)
