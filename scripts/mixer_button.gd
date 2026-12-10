class_name MixerButton
extends Control

signal toggled_state(control_id: String, active: bool)

@export var control_id: String = ""
@export var label_text: String = "BTN"
@export var active: bool = false
@export var accent_color: Color = Color(0.3, 0.95, 1.0, 1.0)

var hover: bool = false
var pulse: float = 0.0
var highlighted: bool = false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_process(true)
	queue_redraw()

func _process(delta: float) -> void:
	pulse += delta
	if active or hover or highlighted:
		queue_redraw()

func set_highlighted(v: bool) -> void:
	if highlighted == v:
		return
	highlighted = v
	queue_redraw()

func set_active(v: bool, emit_signal: bool = false) -> void:
	if active == v:
		return
	active = v
	queue_redraw()
	if emit_signal:
		toggled_state.emit(control_id, active)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		set_active(not active, true)
		accept_event()

func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_ENTER:
		hover = true
		queue_redraw()
	elif what == NOTIFICATION_MOUSE_EXIT:
		hover = false
		queue_redraw()

func _draw() -> void:
	var r: Rect2 = Rect2(Vector2.ZERO, size)
	var bg: Color = Color(0.08, 0.07, 0.12, 1.0)
	draw_rect(r, bg, true)
	var border: Color = accent_color
	border.a = 0.8 if active else (0.35 if hover else 0.2)
	if highlighted:
		border = Color(1.0, 0.9, 0.35, 0.95)
	draw_rect(r, border, false, 2.0)

	if highlighted:
		var glow_a: float = 0.10 + (sin(pulse * 8.0) * 0.5 + 0.5) * 0.18
		draw_rect(Rect2(Vector2(3, 3), size - Vector2(6, 6)), Color(1.0, 0.85, 0.2, glow_a), true)

	if active:
		var glow_a: float = 0.18 + (sin(pulse * 6.0) * 0.5 + 0.5) * 0.12
		draw_rect(Rect2(Vector2(3, 3), size - Vector2(6, 6)), Color(accent_color.r, accent_color.g, accent_color.b, glow_a), true)

	# indicator lamp
	var lamp_center: Vector2 = Vector2(size.x * 0.5, 18.0)
	var lamp_col: Color = accent_color if active else Color(0.25, 0.25, 0.3, 1.0)
	draw_circle(lamp_center, 7.0, lamp_col)
	draw_arc(lamp_center, 7.0, 0, TAU, 24, Color(1, 1, 1, 0.3), 1.5, true)

	var font: Font = get_theme_default_font()
	var txt_col: Color = Color(1, 1, 1, 0.95) if active else Color(0.8, 0.82, 0.9, 0.75)
	draw_string(font, Vector2(0, size.y * 0.62), label_text, HORIZONTAL_ALIGNMENT_CENTER, int(size.x), 16, txt_col)
	var state_text: String = "ON" if active else "OFF"
	var state_col: Color = accent_color if active else Color(0.55, 0.55, 0.6, 0.7)
	draw_string(font, Vector2(0, size.y - 10), state_text, HORIZONTAL_ALIGNMENT_CENTER, int(size.x), 14, state_col)
