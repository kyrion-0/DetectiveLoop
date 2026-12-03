class_name Toast
extends Label
## Short message at the top of the screen. Anything can show one with
## Events.toast("text", Toast.Kind.GOOD).

enum Kind { INFO, GOOD, BAD }

const KIND_COLORS := {
	Kind.INFO: Color(0.9, 0.93, 1.0),
	Kind.GOOD: Color(0.55, 1.0, 0.65),
	Kind.BAD: Color(1.0, 0.55, 0.5),
}

@export var display_time := 2.6

var _tween: Tween


func _ready() -> void:
	modulate.a = 0.0


func show_message(message: String, kind: int = Kind.INFO) -> void:
	text = message
	add_theme_color_override("font_color", KIND_COLORS.get(kind, Color.WHITE))
	if _tween:
		_tween.kill()
	modulate.a = 1.0
	_tween = create_tween()
	_tween.tween_interval(display_time)
	_tween.tween_property(self, "modulate:a", 0.0, 0.4)
