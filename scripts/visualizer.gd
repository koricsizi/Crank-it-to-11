class_name ShowVisualizer
extends Node2D

@export var max_radius: float = 420.0
@export var ring_count: int = 5
@export var bar_count: int = 96

var level: float = 0.0
var overdrive: float = 0.0
var hue_shift: float = 0.0
var time_accum: float = 0.0
var spectrum: Array = []

func _ready() -> void:
	spectrum.resize(bar_count)
	for i: int in range(bar_count):
		spectrum[i] = 0.0
	queue_redraw()

func set_audio_state(new_level: float, new_overdrive: float, new_hue: float, new_spectrum: Array) -> void:
	level = new_level
	overdrive = new_overdrive
	hue_shift = new_hue
	spectrum = new_spectrum
	queue_redraw()

func _process(delta: float) -> void:
	time_accum += delta
	queue_redraw()

func _draw() -> void:
	var center: Vector2 = Vector2.ZERO
	var base_r: float = 120.0 + level * 60.0 + overdrive * 25.0
	var pulse: float = 1.0 + sin(time_accum * (2.5 + overdrive * 10.0)) * (0.015 + overdrive * 0.04)

	# outer bloom rings
	for i: int in range(ring_count):
		var t: float = float(i) / float(ring_count)
		var r: float = (base_r + t * max_radius) * pulse
		var alpha: float = (0.08 - t * 0.012) * (0.6 + level * 0.8 + overdrive * 0.8)
		var col: Color = Color.from_hsv(fposmod(0.58 + hue_shift + t * 0.1, 1.0), 0.75, 1.0, clampf(alpha, 0.0, 0.25))
		draw_arc(center, r, 0.0, TAU, 128, col, 2.0 + (1.0 - t) * 4.0, true)

	# radial spectrum bars
	for i: int in range(bar_count):
		var a: float = (float(i) / float(bar_count)) * TAU - PI * 0.5
		var v: float = 0.0
		if i < spectrum.size():
			v = float(spectrum[i])
		v = lerpf(v, level, 0.15)
		var inward: float = base_r * 0.72
		var outward: float = base_r + 40.0 + v * (220.0 + overdrive * 120.0)
		var dir: Vector2 = Vector2(cos(a), sin(a))
		var p1: Vector2 = dir * inward
		var p2: Vector2 = dir * outward
		var c1: Color = Color.from_hsv(fposmod(0.55 + hue_shift + v * 0.25 + float(i) / bar_count * 0.15, 1.0), 0.85, 1.0, 0.85)
		var c2: Color = Color.from_hsv(fposmod(0.95 + hue_shift + overdrive * 0.15 + v * 0.2, 1.0), 0.95, 1.0, 0.95)
		var width: float = 3.0 + v * 5.0
		draw_line(p1, p2, c1, width, true)
		draw_circle(p2, width * 0.45, c2)

	# core discs
	draw_circle(center, base_r * 0.66, Color(0.05, 0.02, 0.1, 0.9))
	draw_arc(center, base_r * 0.68, 0.0, TAU, 96, Color(1.0, 0.35, 0.6, 0.35 + overdrive * 0.5), 3.0, true)
	draw_arc(center, base_r * 0.52, 0.0, TAU, 96, Color(0.35, 0.9, 1.0, 0.45), 2.0, true)

	# inner waveform-like ring
	var points: PackedVector2Array = PackedVector2Array()
	var colors: PackedColorArray = PackedColorArray()
	for i: int in range(180):
		var a: float = (float(i) / 180.0) * TAU
		var n: float = sin(a * 6.0 + time_accum * 2.0) * 6.0
		n += sin(a * 14.0 - time_accum * (2.0 + overdrive * 8.0)) * (4.0 + overdrive * 10.0)
		var r: float = base_r * (0.42 + 0.03 * sin(time_accum + a * 3.0)) + n
		points.append(Vector2(cos(a), sin(a)) * r)
		colors.append(Color.from_hsv(fposmod(0.75 + hue_shift + float(i) / 180.0 * 0.2, 1.0), 0.8, 1.0, 0.9))
	if points.size() > 2:
		points.append(points[0])
		colors.append(colors[0])
		draw_polyline_colors(points, colors, 2.5, true)








