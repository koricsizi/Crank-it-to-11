extends Control
class_name TourMapCanvas

signal node_clicked(index: int)

var nodes: Array[Dictionary] = []
var focus_index: int = -1
var hover_index: int = -1

const PAD: Vector2 = Vector2(54.0, 40.0)
const NODE_RADIUS: float = 17.0
const CLICK_RADIUS: float = 28.0

func set_nodes(data: Array[Dictionary], focus: int) -> void:
	nodes.clear()
	for node: Dictionary in data:
		nodes.append(node)
	focus_index = focus
	queue_redraw()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_exited.connect(_on_mouse_exited)
	resized.connect(queue_redraw)

func _map_point(node: Dictionary) -> Vector2:
	var pos: Vector2 = Vector2(0.5, 0.5)
	var pos_raw: Variant = node.get("pos", Vector2(0.5, 0.5))
	if pos_raw is Vector2:
		pos = Vector2(pos_raw)
	var inner: Vector2 = size - PAD * 2.0
	return PAD + Vector2(inner.x * clampf(pos.x, 0.03, 0.97), inner.y * clampf(pos.y, 0.06, 0.94))

func _node_at(local_pos: Vector2) -> int:
	for i: int in range(nodes.size()):
		if local_pos.distance_to(_map_point(nodes[i])) <= CLICK_RADIUS:
			return i
	return -1

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var idx: int = _node_at((event as InputEventMouseMotion).position)
		if idx != hover_index:
			hover_index = idx
			queue_redraw()
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			var idx: int = _node_at(mb.position)
			if idx >= 0:
				accept_event()
				node_clicked.emit(idx)

func _on_mouse_exited() -> void:
	if hover_index != -1:
		hover_index = -1
		queue_redraw()

func _draw_focus_label(font: Font, node: Dictionary, p: Vector2, unlocked: bool) -> void:
	var label: String = str(node.get("city", "City"))
	var sub: String = str(node.get("set", ""))
	var title_w: float = font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
	var sub_w: float = font.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	var w: float = maxf(title_w, sub_w) + 20.0
	var h: float = 46.0
	var origin: Vector2 = p + Vector2(26.0, -h * 0.5)
	if origin.x + w > size.x - 10.0:
		origin.x = p.x - 26.0 - w
	origin.x = clampf(origin.x, 10.0, maxf(10.0, size.x - w - 10.0))
	origin.y = clampf(origin.y, 8.0, maxf(8.0, size.y - h - 30.0))
	draw_rect(Rect2(origin, Vector2(w, h)), Color(0.02, 0.05, 0.10, 0.94))
	draw_rect(Rect2(origin, Vector2(w, h)), Color(0.35, 0.75, 1.0, 0.45), false, 1.5)
	var text_col: Color = Color(0.92, 0.98, 1.0, 1.0) if unlocked else Color(0.75, 0.78, 0.9, 0.85)
	draw_string(font, origin + Vector2(10.0, 19.0), label, HORIZONTAL_ALIGNMENT_LEFT, w - 20.0, 15, text_col)
	draw_string(font, origin + Vector2(10.0, 36.0), sub, HORIZONTAL_ALIGNMENT_LEFT, w - 20.0, 12, Color(text_col.r, text_col.g, text_col.b, 0.6))

func _draw() -> void:
	if size.x < 60.0 or size.y < 60.0:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.045, 0.06, 0.11, 0.75))

	# faint grid so it reads as a map / radar
	for gx: int in range(1, 8):
		var x: float = size.x * float(gx) / 8.0
		draw_line(Vector2(x, 12.0), Vector2(x, size.y - 12.0), Color(0.35, 0.55, 0.8, 0.10), 1.0)
	for gy: int in range(1, 5):
		var y: float = size.y * float(gy) / 5.0
		draw_line(Vector2(12.0, y), Vector2(size.x - 12.0, y), Color(0.35, 0.55, 0.8, 0.10), 1.0)

	# tour route
	for i: int in range(maxi(0, nodes.size() - 1)):
		var a: Dictionary = nodes[i]
		var b: Dictionary = nodes[i + 1]
		var pa: Vector2 = _map_point(a)
		var pb: Vector2 = _map_point(b)
		var line_col: Color = Color(0.30, 0.85, 0.60, 0.55) if bool(b.get("unlocked", false)) else Color(0.55, 0.58, 0.70, 0.22)
		draw_line(pa, pb, line_col, 3.0, true)

	var font: Font = get_theme_default_font()
	for i: int in range(nodes.size()):
		var node: Dictionary = nodes[i]
		var p: Vector2 = _map_point(node)
		var unlocked: bool = bool(node.get("unlocked", false))
		var current: bool = bool(node.get("current", false))
		var selected: bool = bool(node.get("selected", false)) or i == focus_index
		var hovered: bool = i == hover_index

		var fill: Color = Color(0.10, 0.55, 0.35, 1.0) if unlocked else Color(0.16, 0.17, 0.24, 1.0)
		if hovered:
			fill = fill.lightened(0.25)
		var border: Color = Color(0.45, 1.0, 0.65, 1.0) if unlocked else Color(0.65, 0.68, 0.80, 0.35)

		if hovered or selected:
			draw_circle(p, NODE_RADIUS + 7.0, Color(0.30, 0.75, 1.0, 0.14))
		draw_circle(p, NODE_RADIUS, fill)
		draw_arc(p, NODE_RADIUS + 2.0, 0.0, TAU, 28, border, 2.5, true)
		if current:
			draw_arc(p, NODE_RADIUS + 9.0, 0.0, TAU, 32, Color(1.0, 0.82, 0.30, 0.95), 2.5, true)
		if selected:
			draw_arc(p, NODE_RADIUS + 15.0, 0.0, TAU, 32, Color(0.35, 0.85, 1.0, 0.95), 2.0, true)

		if font != null:
			var num_text: String = str(i + 1)
			var num_w: float = font.get_string_size(num_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
			var num_col: Color = Color(0.95, 1.0, 0.97, 0.95) if unlocked else Color(0.62, 0.66, 0.78, 0.8)
			draw_string(font, p + Vector2(-num_w * 0.5, 5.0), num_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, num_col)
			if selected or hovered:
				_draw_focus_label(font, node, p, unlocked)

	if font != null:
		var ly: float = size.y - 16.0
		draw_circle(Vector2(24.0, ly - 5.0), 6.0, Color(0.10, 0.55, 0.35, 1.0))
		draw_string(font, Vector2(36.0, ly), "unlocked", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.45, 1.0, 0.65, 0.65))
		draw_circle(Vector2(118.0, ly - 5.0), 6.0, Color(0.16, 0.17, 0.24, 1.0))
		draw_string(font, Vector2(130.0, ly), "locked", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.65, 0.68, 0.80, 0.55))
		draw_arc(Vector2(188.0, ly - 5.0), 9.0, 0.0, TAU, 24, Color(1.0, 0.82, 0.30, 0.8), 2.0, true)
		draw_string(font, Vector2(202.0, ly), "current", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1.0, 0.82, 0.30, 0.65))
		draw_arc(Vector2(266.0, ly - 5.0), 12.0, 0.0, TAU, 24, Color(0.35, 0.85, 1.0, 0.85), 2.0, true)
		draw_string(font, Vector2(282.0, ly), "selected", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.35, 0.85, 1.0, 0.65))
