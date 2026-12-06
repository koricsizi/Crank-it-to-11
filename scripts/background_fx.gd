class_name BackgroundFX
extends Node2D

@export var lane_count: int = 36
@export var speed: float = 220.0

var overdrive: float = 0.0
var level: float = 0.0
var t: float = 0.0
var streaks: Array[Dictionary] = []

func _ready() -> void:
	randomize()
	for i: int in range(lane_count):
		streaks.append(_make_streak(true))
	queue_redraw()

func _make_streak(random_y: bool = false) -> Dictionary:
	return {
		"x": randf_range(-80.0, 1680.0),
		"y": randf_range(-100.0, 1000.0) if random_y else randf_range(-250.0, -40.0),
		"len": randf_range(40.0, 180.0),
		"speed": randf_range(0.6, 1.6),
		"w": randf_range(1.0, 2.8),
		"h": randf_range(0.45, 0.9)
	}

func set_state(new_level: float, new_overdrive: float) -> void:
	level = new_level
	overdrive = new_overdrive

func _process(delta: float) -> void:
	t += delta
	var boost: float = 1.0 + level * 1.2 + overdrive * 4.0
	for s: Dictionary in streaks:
		s["y"] += speed * s["speed"] * boost * delta
		s["x"] += (10.0 + overdrive * 80.0) * delta * s["h"]
		if s["y"] - s["len"] > 980.0:
			var ns: Dictionary = _make_streak(false)
			s["x"] = ns["x"]
			s["y"] = ns["y"]
			s["len"] = ns["len"]
			s["speed"] = ns["speed"]
			s["w"] = ns["w"]
			s["h"] = ns["h"]
	queue_redraw()

func _draw() -> void:
	# subtle grid glow
	var grid_col: Color = Color(0.2, 0.9, 1.0, 0.04 + level * 0.03)
	for x: int in range(0, 1700, 100):
		draw_line(Vector2(x, 0), Vector2(x - 120, 900), grid_col, 1.0, true)
	for y: int in range(0, 1000, 100):
		draw_line(Vector2(0, y), Vector2(1600, y), Color(1.0, 0.3, 0.8, 0.02 + overdrive * 0.03), 1.0, true)

	for s: Dictionary in streaks:
		var alpha: float = 0.06 + level * 0.12 + overdrive * 0.25
		var col: Color = Color.from_hsv(fposmod(0.52 + s["h"] * 0.2 + overdrive * 0.12, 1.0), 0.7, 1.0, clampf(alpha, 0.02, 0.45))
		var p1: Vector2 = Vector2(s["x"], s["y"])
		var p2: Vector2 = Vector2(s["x"] - s["len"] * 0.25, s["y"] - s["len"])
		draw_line(p1, p2, col, s["w"] + overdrive * 1.5, true)

	# floor glow
	for i: int in range(6):
		var yy: float = 620.0 + i * 55.0
		var a: float = 0.02 + (6 - i) * 0.008 + overdrive * 0.03
		draw_line(Vector2(0, yy), Vector2(1600, yy), Color(1.0, 0.25, 0.7, a), 2.0, true)









