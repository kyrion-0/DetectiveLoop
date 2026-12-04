extends CanvasLayer
## On-screen touch controls (autoload "TouchControls").
##
## Lets the game be played and debugged on a phone, e.g. from the Godot
## Android editor, where there is no keyboard or right mouse button.
##
##   Left / Right      hold -> move_left / move_right (slide between them)
##   Jump              -> jump
##   Inspect           arm, then tap a target in the world (= right-click)
##   Player            -> inspect_player (= Tab)
##   F1 / F2 / F5      debug builds only: same as the debug keys in Main
##   Android Back      cancels Inspect aim, else closes the open panel (= Esc)
##
## Uses TouchScreenButton, so several fingers work at once (move + jump).
## Shows itself on touchscreen devices. To try it on desktop, tick
## Force Show On Desktop in touch_controls.tscn: mouse clicks then act as touches.

const BUTTON_FILL := Color(0.08, 0.1, 0.15, 0.45)
const BUTTON_FILL_PRESSED := Color(0.35, 0.75, 1.0, 0.55)
const BUTTON_RING := Color(1, 1, 1, 0.55)
const AIM_RING := Color(1.0, 0.8, 0.25, 0.95)
const TEXT_COLOR := Color(1, 1, 1, 0.9)

enum Icon { NONE, LEFT, RIGHT, UP }

## Show the controls on a desktop without a touchscreen (for testing).
@export var force_show_on_desktop := false
## Scales every button. Raise it on small phones.
@export_range(0.5, 2.0, 0.05) var button_scale := 1.0
## Distance of the buttons from the screen edges, in viewport pixels.
@export var edge_margin := 40.0

var _active := false
var _aiming := false
var _buttons: Array[TouchScreenButton] = []

var _gameplay: Node2D
var _debug: Node2D
var _left: TouchScreenButton
var _right: TouchScreenButton
var _jump: TouchScreenButton
var _inspect: TouchScreenButton
var _player: TouchScreenButton
var _debug_buttons: Array[TouchScreenButton] = []
var _aim_hint: Label


func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	_active = DisplayServer.is_touchscreen_available() or OS.has_feature("mobile") or force_show_on_desktop
	if not _active:
		visible = false
		set_process(false)
		set_process_unhandled_input(false)
		return
	if force_show_on_desktop and not DisplayServer.is_touchscreen_available():
		Input.emulate_touch_from_mouse = true
	_build()
	get_viewport().size_changed.connect(_layout)
	_layout()
	_refresh_visibility()


func _process(_delta: float) -> void:
	_refresh_visibility()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_WM_GO_BACK_REQUEST:
			_on_back_requested()
		NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED:
			# Fingers lifted while the app was in the background never send a
			# release, so drop every held action.
			_release_all()


func _unhandled_input(event: InputEvent) -> void:
	if not _aiming:
		return
	var touch := event as InputEventScreenTouch
	if touch == null or not touch.pressed or _is_over_button(touch.position):
		return
	get_viewport().set_input_as_handled()
	_set_aiming(false)
	Events.touch_inspect_requested.emit(touch.position)


# --- Building --------------------------------------------------------------

func _build() -> void:
	_gameplay = Node2D.new()
	_gameplay.name = "Gameplay"
	add_child(_gameplay)
	_debug = Node2D.new()
	_debug.name = "Debug"
	add_child(_debug)

	_left = _add_button(_gameplay, "Left", 64, "", Icon.LEFT, &"move_left")
	_right = _add_button(_gameplay, "Right", 64, "", Icon.RIGHT, &"move_right")
	# Slide a finger from one arrow to the other without lifting it.
	_left.passby_press = true
	_right.passby_press = true
	_jump = _add_button(_gameplay, "Jump", 72, "JUMP", Icon.UP, &"jump")
	_inspect = _add_button(_gameplay, "Inspect", 50, "INSPECT", Icon.NONE)
	_inspect.pressed.connect(func() -> void: _set_aiming(not _aiming))
	_player = _add_button(_gameplay, "InspectPlayer", 42, "PLAYER", Icon.NONE, &"inspect_player")

	_aim_hint = Label.new()
	_aim_hint.name = "AimHint"
	_aim_hint.text = "Tap something to inspect it (empty space = Stage). Tap INSPECT again to cancel."
	_aim_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aim_hint.add_theme_color_override(&"font_color", AIM_RING)
	_aim_hint.add_theme_color_override(&"font_outline_color", Color.BLACK)
	_aim_hint.add_theme_constant_override(&"outline_size", 6)
	_aim_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_aim_hint.hide()
	_gameplay.add_child(_aim_hint)

	if OS.is_debug_build():
		for entry in [[KEY_F1, "F1", "PACKS"], [KEY_F2, "F2", "+UNDO"], [KEY_F5, "F5", "RESTART"]]:
			var button := _add_button(_debug, "Debug" + entry[1], 34, entry[1] + "\n" + entry[2], Icon.NONE)
			var keycode: Key = entry[0]
			button.pressed.connect(func() -> void: _send_key(keycode))
			_debug_buttons.append(button)


func _add_button(parent: Node, button_name: String, radius: float, text: String, icon: Icon, action := &"") -> TouchScreenButton:
	var button := TouchScreenButton.new()
	button.name = button_name
	var shape := CircleShape2D.new()
	shape.radius = radius
	button.shape = shape
	button.action = action
	var visual := ButtonVisual.new()
	visual.radius = radius
	visual.text = text
	visual.icon = icon
	button.add_child(visual)
	button.pressed.connect(visual.queue_redraw)
	button.released.connect(visual.queue_redraw)
	parent.add_child(button)
	_buttons.append(button)
	return button


func _layout() -> void:
	var size := get_viewport().get_visible_rect().size
	var s := button_scale
	var m := edge_margin
	for button in _buttons:
		button.scale = Vector2(s, s)

	# Bottom-left: arrows.
	_left.position = Vector2(m + 64 * s, size.y - m - 64 * s)
	_right.position = _left.position + Vector2(160 * s, 0)
	# Bottom-right: jump, with inspect + player around it.
	_jump.position = Vector2(size.x - m - 72 * s, size.y - m - 72 * s)
	_inspect.position = _jump.position + Vector2(-150 * s, 18 * s)
	_player.position = _jump.position + Vector2(-20 * s, -140 * s)
	# Right edge, under the HUD top bar: debug keys.
	for i in _debug_buttons.size():
		_debug_buttons[i].position = Vector2(size.x - m * 0.5 - 34 * s, 100 + i * 80 * s)

	_aim_hint.position = Vector2(0, 60)
	_aim_hint.size = Vector2(size.x, 30)


# --- State -----------------------------------------------------------------

func _refresh_visibility() -> void:
	var show_gameplay := _in_gameplay()
	if _gameplay.visible != show_gameplay:
		_gameplay.visible = show_gameplay
		_debug.visible = show_gameplay
		if not show_gameplay:
			_release_all()


## True while a stage is being played and no panel is open.
## Running a single scene (F6) has no Main, so the controls stay on.
func _in_gameplay() -> bool:
	var main := get_tree().current_scene as Main
	if main == null:
		return true
	return main.current_stage != null and not main.is_modal() \
			and not main.title_screen.visible and not main.end_screen.visible


func _set_aiming(value: bool) -> void:
	_aiming = value
	_aim_hint.visible = value
	var visual := _inspect.get_child(0) as ButtonVisual
	visual.highlighted = value
	visual.queue_redraw()


func _release_all() -> void:
	for action in [&"move_left", &"move_right", &"jump", &"inspect_player"]:
		Input.action_release(action)
	if _aiming:
		_set_aiming(false)


func _is_over_button(screen_position: Vector2) -> bool:
	for button in _buttons:
		if button.is_visible_in_tree() and button.position.distance_to(screen_position) <= (button.shape as CircleShape2D).radius * button.scale.x:
			return true
	return false


func _on_back_requested() -> void:
	if _aiming:
		_set_aiming(false)
		return
	# Esc closes the Inspect panel (ui_cancel), the same as on desktop.
	_send_key(KEY_ESCAPE)


## Sends a full key press + release through the normal input pipeline, so
## scripts that check key events (Main's debug keys, ui_cancel) react.
func _send_key(keycode: Key) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = keycode
		event.physical_keycode = keycode
		event.pressed = pressed
		Input.parse_input_event(event)


## Draws one round button. Reads the parent TouchScreenButton's pressed state.
class ButtonVisual extends Node2D:
	var radius := 60.0
	var text := ""
	var icon := Icon.NONE
	var highlighted := false

	func _draw() -> void:
		var button := get_parent() as TouchScreenButton
		var pressed := button != null and button.is_pressed()
		draw_circle(Vector2.ZERO, radius, BUTTON_FILL_PRESSED if pressed or highlighted else BUTTON_FILL)
		draw_arc(Vector2.ZERO, radius - 2, 0, TAU, 48, AIM_RING if highlighted else BUTTON_RING, 4 if highlighted else 3, true)
		var r := radius * 0.38
		var icon_offset := Vector2(0, -radius * 0.18) if text != "" else Vector2.ZERO
		match icon:
			Icon.LEFT:
				draw_colored_polygon(PackedVector2Array([Vector2(-r, 0), Vector2(r * 0.7, -r), Vector2(r * 0.7, r)]), TEXT_COLOR)
			Icon.RIGHT:
				draw_colored_polygon(PackedVector2Array([Vector2(r, 0), Vector2(-r * 0.7, -r), Vector2(-r * 0.7, r)]), TEXT_COLOR)
			Icon.UP:
				var c := icon_offset
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r * 0.8), c + Vector2(-r, r * 0.6), c + Vector2(r, r * 0.6)]), TEXT_COLOR)
		if text == "":
			return
		var font := ThemeDB.fallback_font
		var font_size := 13 if radius < 40 else (16 if radius < 45 else 18)
		var lines := text.split("\n")
		var line_height := font.get_height(font_size)
		var top := -line_height * lines.size() * 0.5 + font.get_ascent(font_size)
		if icon != Icon.NONE:
			top = radius * 0.45
		for i in lines.size():
			draw_string(font, Vector2(-radius, top + i * line_height), lines[i], HORIZONTAL_ALIGNMENT_CENTER, radius * 2, font_size, TEXT_COLOR)
