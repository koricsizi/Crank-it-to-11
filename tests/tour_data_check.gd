extends SceneTree

func _initialize() -> void:
	var script: Script = load("res://scripts/game_state.gd")
	var gs: Object = script.new()
	var songs: Array = gs.get("songs")
	var problems: Array[String] = []
	print("songs=", songs.size())
	if songs.size() < 12:
		problems.append("expected at least 12 songs")
	var prev_req: int = -1
	for i: int in range(songs.size()):
		var s: Dictionary = songs[i]
		var tag: String = "song[%d] %s" % [i, str(s.get("name", "?"))]
		for key: String in ["name", "venue", "city", "map_pos", "bpm", "length", "payout", "tax", "base_note", "pattern", "goals", "events"]:
			if not s.has(key):
				problems.append(tag + " missing " + key)
		var pos: Variant = s.get("map_pos", Vector2(-1, -1))
		if pos is Vector2:
			if pos.x < 0.0 or pos.x > 1.0 or pos.y < 0.0 or pos.y > 1.0:
				problems.append(tag + " map_pos out of range")
		else:
			problems.append(tag + " map_pos not Vector2")
		var length: float = float(s.get("length", 0.0))
		var events: Array = s.get("events", [])
		if events.is_empty():
			problems.append(tag + " has no events")
		for e: Variant in events:
			var ed: Dictionary = e as Dictionary
			var t: float = float(ed.get("t", -1.0))
			var dur: float = float(ed.get("duration", 0.0))
			var etype: String = str(ed.get("type", ""))
			if t < 0.0 or dur <= 0.0 or t + dur > length + 0.01:
				problems.append(tag + " bad event timing t=%s dur=%s len=%s" % [t, dur, length])
			if etype not in ["range", "hit11", "button"]:
				problems.append(tag + " bad event type " + etype)
			if ed.has("control"):
				_check_control(tag, str(ed.get("control", "")), ed, problems)
			var targets: Variant = ed.get("targets", null)
			if targets is Array:
				for tg: Variant in targets:
					_check_control(tag, str((tg as Dictionary).get("control", "")), tg as Dictionary, problems)
		var goals: Array = s.get("goals", [])
		for g: Variant in goals:
			var gd: Dictionary = g as Dictionary
			if str(gd.get("type", "")) not in ["score", "accuracy", "combo", "win"]:
				problems.append(tag + " bad goal type " + str(gd.get("type", "")))
		var req: int = int(gs.fame_requirement_for_gig(i))
		if req < prev_req:
			problems.append(tag + " fame requirement decreases")
		prev_req = req
		print("%-42s fame=%-5d city=%s" % [tag, req, str(s.get("city", "?"))])

	var files: PackedStringArray = ["res://scenes/MainMenu.tscn", "res://scenes/Main.tscn"]
	for f: String in files:
		if load(f) == null:
			problems.append("cannot load " + f)

	if problems.is_empty():
		print("ALL CHECKS PASSED")
	else:
		print("PROBLEMS:")
		for p: String in problems:
			print(" - ", p)
	gs.free()
	quit(0 if problems.is_empty() else 1)

func _check_control(tag: String, control: String, data: Dictionary, problems: Array[String]) -> void:
	if control not in ["master", "bass", "mid", "high", "drive", "echo", "drop"]:
		problems.append(tag + " bad control " + control)
	if control in ["echo", "drop"]:
		if not data.has("value"):
			problems.append(tag + " button event missing value for " + control)
		return
	var lo: int = int(data.get("min", -1))
	var hi: int = int(data.get("max", -1))
	if lo < 0 or hi > 11 or lo > hi:
		problems.append(tag + " bad range %d..%d for %s" % [lo, hi, control])
