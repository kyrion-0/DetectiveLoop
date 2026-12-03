class_name TitleScreen
extends Control

signal start_pressed


func _ready() -> void:
	%StartButton.pressed.connect(start_pressed.emit)
	%QuitButton.pressed.connect(get_tree().quit)
