class_name VSliderFader
extends Control

signal value_changed(control_id: String, value: int)

@export var control_id: String = ""
@export var label_text: String = "VOL"
@export var min_value: int = 0
@export var max_value: int = 11
@export var value: int = 5
@export var accent_color: Color = Color(0.3, 0.95, 1.0, 1.0)

var dragging: bool = false
var hover: bool = false
var pulse: float = 0.0
var highlighted: bool = false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_process(true)
	queue_redraw()

func _process(delta: float) -> void:
	pulse += delta
	if value == 11 or hover or dragging or highlighted:
		queue_redraw()

func set_value(v: int, emit_signal: bool = false) -> void:
	var nv: int = clampi(v, min_value, max_value)
	if nv == value:
		queue_redraw()
		return
	value = nv
	queue_redraw()
	if emit_signal:
		value_changed.emit(control_id, value)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			dragging = true
			_set_from_y(event.position.y)
			accept_event()
		else:
			dragging = false
			accept_event()
	elif event is InputEventMouseMotion and dragging:
		_set_from_y(event.position.y)
		accept_event()
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			set_value(value + 1, true)
			accept_event()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			set_value(value - 1, true)
			accept_event()
	elif event is InputEventMouseMotion:
		hover = true

func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT:
		hover = false
		queue_redraw()

func _set_from_y(local_y: float) -> void:
	var top: float = 44.0
	var bottom: float = size.y - 44.0
	var t: float = clampf((local_y - top) / maxf(bottom - top, 1.0), 0.0, 1.0)
	var nv: int = int(round(lerpf(float(max_value), float(min_value), t)))
	set_value(nv, true)

func set_highlighted(v: bool) -> void:
	if highlighted == v:
		return
	highlighted = v
	queue_redraw()

func _draw() -> void:
	var r: Rect2 = Rect2(Vector2.ZERO, size)
	var bg: Color = Color(0.07, 0.06, 0.1, 0.9)
	draw_rect(r, bg, true)
	var border_col: Color = accent_color
	border_col.a = 0.35 if not hover else 0.7
	if highlighted:
		border_col = Color(1.0, 0.9, 0.35, 0.95)
	draw_rect(r, border_col, false, 2.0)
	if highlighted:
		var glow_a: float = 0.10 + (sin(pulse * 8.0) * 0.5 + 0.5) * 0.18
		draw_rect(Rect2(Vector2(2, 2), size - Vector2(4, 4)), Color(1.0, 0.85, 0.2, glow_a), true)
		draw_string(get_theme_default_font(), Vector2(0, 36), "TARGET", HORIZONTAL_ALIGNMENT_CENTER, int(size.x), 12, Color(1.0, 0.9, 0.45, 0.95))

	var font: Font = get_theme_default_font()
	var label_col: Color = Color(0.9, 0.9, 1.0, 0.9)
	draw_string(font, Vector2(0, 20), label_text, HORIZONTAL_ALIGNMENT_CENTER, int(size.x), 16, label_col)

	var track_x: float = size.x * 0.5
	var top: float = 44.0
	var bottom: float = size.y - 44.0

	# track
	draw_line(Vector2(track_x, top), Vector2(track_x, bottom), Color(0.25, 0.25, 0.32, 1.0), 6.0, true)
	draw_line(Vector2(track_x, top), Vector2(track_x, bottom), Color(0.08, 0.08, 0.1, 1.0), 2.0, true)

	# tick marks
	for i: int in range(min_value, max_value + 1):
		var tt: float = float(i - min_value) / float(max_value - min_value)
		var y: float = lerpf(bottom, top, tt)
		var is_eleven: bool = i == 11
		var tick_w: float = 14.0 if (i % 2 == 0 or is_eleven) else 8.0
		var col: Color = Color(1.0, 0.35, 0.4, 0.9) if is_eleven else Color(0.75, 0.78, 0.9, 0.35)
		draw_line(Vector2(track_x - tick_w, y), Vector2(track_x + tick_w, y), col, 1.5, true)
		if is_eleven or i == 0 or i == 5:
			var lcol: Color = Color(1.0, 0.35, 0.4, 1.0) if is_eleven else Color(0.75, 0.78, 0.9, 0.55)
			draw_string(font, Vector2(track_x + 14.0, y + 4), str(i), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, lcol)

	# fill
	var val_t: float = float(value - min_value) / float(max_value - min_value)
	var fill_y: float = lerpf(bottom, top, val_t)
	var fill_col: Color = accent_color
	if value == 11:
		fill_col = Color(1.0, 0.35, 0.4, 0.95)
	draw_line(Vector2(track_x, bottom), Vector2(track_x, fill_y), fill_col, 6.0, true)

	# handle
	var handle_w: float = size.x * 0.62
	var handle_h: float = 18.0
	var handle_rect: Rect2 = Rect2(Vector2(track_x - handle_w * 0.5, fill_y - handle_h * 0.5), Vector2(handle_w, handle_h))
	var handle_col: Color = Color(0.95, 0.95, 1.0, 1.0) if value < 11 else Color(1.0, 0.4, 0.45, 1.0)
	draw_rect(handle_rect, Color(0.18, 0.18, 0.24, 1.0), true)
	draw_rect(handle_rect, handle_col, false, 2.0)
	draw_line(Vector2(handle_rect.position.x + 6, fill_y), Vector2(handle_rect.position.x + handle_rect.size.x - 6, fill_y), handle_col, 1.5, true)

	# value readout
	var value_col: Color = Color(1.0, 0.35, 0.4, 1.0) if value == 11 else accent_color
	draw_string(font, Vector2(0, size.y - 10), str(value), HORIZONTAL_ALIGNMENT_CENTER, int(size.x), 24, value_col)

	if value == 11:
		var glow_a: float = 0.12 + (sin(pulse * 8.0) * 0.5 + 0.5) * 0.18
		draw_rect(Rect2(Vector2(2, 2), size - Vector2(4, 4)), Color(1.0, 0.2, 0.25, glow_a), false, 3.0)
