class_name HUD
extends Control
## In-game overlay: stage title, Undo charges, hover hint and controls.

@onready var stage_label: Label = %StageLabel
@onready var undo_label: Label = %UndoLabel
@onready var hover_label: Label = %HoverLabel


func _ready() -> void:
	GameState.undo_charges_changed.connect(_on_undo_charges_changed)
	_on_undo_charges_changed(GameState.undo_charges)
	set_hover("")


func set_stage_title(title: String) -> void:
	stage_label.text = title


func set_hover(target_name: String) -> void:
	hover_label.text = "Right-click to inspect: %s" % target_name if target_name != "" else ""


func _on_undo_charges_changed(charges: int) -> void:
	undo_label.text = "Undo: %d" % charges if charges > 0 else "Undo: locked (reach a checkpoint)"
