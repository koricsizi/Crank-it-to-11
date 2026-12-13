class_name AmpKnob
extends Control

signal level_changed(value: int)

@export var min_value: int = 0
@export var max_value: int = 11
@export var value: int = 5

var dragging: bool = false
var hover: bool = false
var pulse: float = 0.0
var highlighted: bool = false

@onready var knob_area: Control = $KnobArea

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	knob_area.gui_input.connect(_on_knob_area_gui_input)
	knob_area.mouse_entered.connect(func(): hover = true; queue_redraw())
	knob_area.mouse_exited.connect(func(): hover = false; queue_redraw())
	set_process(true)
	queue_redraw()

func _process(delta: float) -> void:
	pulse += delta
	if value == 11 or hover or dragging or highlighted:
		queue_redraw()

func set_highlighted(v: bool) -> void:
	if highlighted == v:
		return
	highlighted = v
	queue_redraw()

func set_value(v: int, emit: bool = false) -> void:
	var nv: int = clampi(v, min_value, max_value)
	if nv == value:
		return
	value = nv
	queue_redraw()
	if emit:
		level_changed.emit(value)

func _on_knob_area_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			dragging = true
			_set_from_pos(event.position)
		else:
			dragging = false
	elif event is InputEventMouseMotion and dragging:
		_set_from_pos(event.position)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			set_value(value + 1, true)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			set_value(value - 1, true)

func _set_from_pos(local_pos: Vector2) -> void:
	var center: Vector2 = knob_area.size * 0.5
	var v: Vector2 = local_pos - center
	if v.length() < 8.0:
		return
	var ang: float = v.angle() # 0 is right

	var deg: float = rad_to_deg(ang)
	# transform so that up-left (-225) .. up-right (45) becomes 0..270
	var shifted: float = fmod(deg - (-225.0) + 360.0, 360.0)
	shifted = clampf(shifted, 0.0, 270.0)
	var t: float = shifted / 270.0
	var nv: int = int(round(lerpf(float(min_value), float(max_value), t)))
	set_value(nv, true)

func _draw() -> void:
	var r: Rect2 = Rect2(Vector2.ZERO, size)
	draw_rect(r, Color(0.06, 0.05, 0.09, 0.75), true)
	var border_col: Color = Color(1.0, 0.4, 0.7, 0.18)
	if highlighted:
		border_col = Color(1.0, 0.9, 0.35, 0.95)
	draw_rect(r, border_col, false, 2.0)
	if highlighted:
		var glow_a: float = 0.10 + (sin(pulse * 8.0) * 0.5 + 0.5) * 0.16
		draw_rect(Rect2(Vector2(2, 2), size - Vector2(4, 4)), Color(1.0, 0.85, 0.2, glow_a), true)
		var font_h: Font = get_theme_default_font()
		draw_string(font_h, Vector2(0, 20), "TARGET", HORIZONTAL_ALIGNMENT_CENTER, int(size.x), 14, Color(1.0, 0.9, 0.45, 0.95))

	var font: Font = get_theme_default_font()
	draw_string(font, Vector2(20, 34), "DRIVE", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.9, 0.85, 1.0, 0.9))
	draw_string(font, Vector2(20, 58), "Push past ten. If you dare.", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.75, 0.7, 0.9, 0.7))

	var center: Vector2 = knob_area.position + knob_area.size * 0.5
	var radius: float = minf(knob_area.size.x, knob_area.size.y) * 0.38

	# dial base
	draw_circle(center, radius + 28.0, Color(0.12, 0.1, 0.16, 1.0))
	draw_circle(center, radius + 24.0, Color(0.18, 0.16, 0.24, 1.0))
	draw_arc(center, radius + 24.0, 0, TAU, 96, Color(1,1,1,0.08), 2.0, true)

	# ticks and labels
	for i: int in range(min_value, max_value + 1):
		var t: float = float(i - min_value) / float(max_value - min_value)
		var ang: float = deg_to_rad(lerpf(-225.0, 45.0, t))
		var dir: Vector2 = Vector2(cos(ang), sin(ang))
		var is_eleven: bool = i == 11
		var outer: Vector2 = center + dir * (radius + 18.0)
		var inner: Vector2 = center + dir * (radius + (6.0 if i % 5 == 0 or is_eleven else 10.0))
		var col: Color = Color(1.0, 0.28, 0.35, 0.95) if is_eleven else Color(0.85, 0.86, 1.0, 0.55)
		var w: float = 3.0 if is_eleven else 2.0
		draw_line(inner, outer, col, w, true)
		if i % 1 == 0:
			var label: String = "11" if is_eleven else str(i)
			var lpos: Vector2 = center + dir * (radius - 18.0) - Vector2(8, -6)
			var lcol: Color = Color(1.0, 0.35, 0.4, 1.0) if is_eleven else Color(0.86, 0.88, 1.0, 0.75)
			draw_string(font, lpos, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 16 if not is_eleven else 20, lcol)

	# active arc
	var start_ang: float = deg_to_rad(-225.0)
	var val_t: float = float(value - min_value) / float(max_value - min_value)
	var end_ang: float = deg_to_rad(lerpf(-225.0, 45.0, val_t))
	var arc_col: Color = Color(1.0, 0.25, 0.35, 0.95) if value >= 10 else Color(0.3, 0.95, 1.0, 0.9)
	var steps: int = 64
	for s_i: int in range(steps):
		var a0: float = lerpf(start_ang, end_ang, float(s_i) / float(steps))
		var a1: float = lerpf(start_ang, end_ang, float(s_i + 1) / float(steps))
		draw_arc(center, radius + 10.0, a0, a1, 4, arc_col, 6.0, true)

	# knob body
	draw_circle(center, radius, Color(0.08, 0.08, 0.1, 1.0))
	for i: int in range(20):
		var t: float = float(i) / 20.0
		var rr: float = radius - t * (radius - 10.0)
		var shade: float = lerpf(0.28, 0.10, t)
		draw_arc(center, rr, 0, TAU, 64, Color(shade, shade, shade + 0.03, 1.0), 3.0, true)
	draw_arc(center, radius, 0, TAU, 96, Color(1,1,1,0.16), 2.0, true)
	draw_arc(center, radius * 0.62, 0, TAU, 96, Color(0,0,0,0.45), 8.0, true)

	# pointer
	var p_ang: float = deg_to_rad(lerpf(-225.0, 45.0, val_t))
	var p_dir: Vector2 = Vector2(cos(p_ang), sin(p_ang))
	var tip: Vector2 = center + p_dir * (radius - 18.0)
	var base_a: Vector2 = center + p_dir.rotated(1.6) * 14.0
	var base_b: Vector2 = center + p_dir.rotated(-1.6) * 14.0
	var pointer_col: Color = Color(1.0, 0.35, 0.4, 1.0) if value == 11 else Color(0.65, 0.95, 1.0, 1.0)
	draw_colored_polygon(PackedVector2Array([tip, base_a, base_b]), pointer_col)
	draw_circle(center, 14.0, Color(0.9, 0.9, 0.95, 1.0))
	draw_circle(center, 10.0, Color(0.15, 0.15, 0.18, 1.0))

	# value readout
	var value_text: String = "11" if value == 11 else str(value)
	var readout_col: Color = Color(1.0, 0.3, 0.35, 1.0) if value == 11 else Color(0.75, 0.95, 1.0, 1.0)
	draw_string(font, center + Vector2(-22, 72), value_text, HORIZONTAL_ALIGNMENT_CENTER, 44, 42, readout_col)

	if value == 11:
		var glow_a: float = 0.15 + (sin(pulse * 8.0) * 0.5 + 0.5) * 0.2
		draw_arc(center, radius + 34.0, 0, TAU, 96, Color(1.0, 0.2, 0.25, glow_a), 10.0, true)












