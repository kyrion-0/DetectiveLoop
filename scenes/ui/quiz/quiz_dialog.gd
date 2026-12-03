class_name QuizDialog
extends Control
## Knowledge-based collection (GDD 1.7 / 1.9). Shows the pack's question and
## emits `answered` after a short feedback pause. Main decides what happens next.

signal answered(correct: bool)

@export var feedback_time := 1.4

var _question: QuestionData
var _locked := false

@onready var subtitle_label: Label = %SubtitleLabel
@onready var prompt_label: Label = %PromptLabel
@onready var feedback_label: Label = %FeedbackLabel
@onready var choice_buttons: Array[Button] = [%ChoiceA, %ChoiceB, %ChoiceC, %ChoiceD]


func _ready() -> void:
	hide()
	for i in choice_buttons.size():
		choice_buttons[i].pressed.connect(_on_choice_pressed.bind(i))


func open(pack: BehaviorPackData, is_retry: bool) -> void:
	_question = pack.question
	_locked = false
	subtitle_label.text = "Challenge done! Answer the original question again to claim it." if is_retry else "Answer this correctly to claim it!"
	prompt_label.text = _question.prompt
	for i in choice_buttons.size():
		var button := choice_buttons[i]
		button.visible = i < _question.choices.size()
		button.disabled = false
		if button.visible:
			button.text = "%s.  %s" % [char(65 + i), _question.choices[i]]
	feedback_label.text = ""
	show()


func _on_choice_pressed(index: int) -> void:
	if _locked:
		return
	_locked = true
	var correct := _question.is_correct(index)
	for button in choice_buttons:
		button.disabled = true
	if correct:
		feedback_label.text = "Correct! The pack is yours."
		feedback_label.add_theme_color_override("font_color", Color(0.55, 1.0, 0.65))
	else:
		feedback_label.text = "Not quite. Let's learn how it works first..."
		feedback_label.add_theme_color_override("font_color", Color(1.0, 0.55, 0.5))
	await get_tree().create_timer(feedback_time).timeout
	hide()
	answered.emit(correct)
