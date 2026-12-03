class_name EndScreen
extends Control

signal restart_pressed


func _ready() -> void:
	%RestartButton.pressed.connect(restart_pressed.emit)


func open(summary: String) -> void:
	%SummaryLabel.text = summary
	show()
