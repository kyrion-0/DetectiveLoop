class_name QuestionData
extends Resource
## Knowledge question asked when the player picks up a Behavior Pack (GDD 1.7).

@export_multiline var prompt := ""
@export var choices: PackedStringArray = ["Movement", "Physics", "Map", "String"]
@export var correct_index := 0
## Shown at the top of the Learning Challenge after a wrong answer (GDD 1.8).
@export_multiline var hint := ""


func is_correct(choice_index: int) -> bool:
	return choice_index == correct_index
