extends Node
class_name GameStateData

const SAVE_PATH: String = "user://save.json"

var money: int = 0
var current_gig_index: int = 0
var unlocked_gigs: int = 1
var sandbox_mode: bool = false
var best_results: Dictionary = {} # key: song name -> {score, rank, acc, won, goals_done}
var reputation: int = 0
var career_stats: Dictionary = {
	"shows": 0,
	"wins": 0,
	"total_earned": 0,
	"best_combo": 0,
	"total_score": 0
}

var upgrades: Dictionary = {
	"cooling": 0,
	"crowd": 0,
	"payout": 0
}

func _ready() -> void:
	load_game()

var shop_items: Array[Dictionary] = [
	{"id":"cooling", "name":"Cooling Fan", "desc":"Lowers amp heat buildup.", "costs":[120, 220, 360], "max":3},
	{"id":"crowd", "name":"Crowd Monitor", "desc":"Crowd hype is easier to keep.", "costs":[120, 220, 360], "max":3},
	{"id":"payout", "name":"Booking Agent", "desc":"Higher gig payouts after tax.", "costs":[150, 260, 420], "max":3}
]

var songs: Array[Dictionary] = [
	{
		"name": "Garage Warmup",
		"venue": "The Rusty Plug",
		"bpm": 112.0,
		"length": 60.0,
		"payout": 220,
		"tax": 0.10,
		"base_note": 55.0,
		"pattern": [0, 0, 7, 0, 5, 0, 7, 12],,
		"goals": [
			{"type":"score","value":4000,"text":"Score 4000+","bonus":80},
			{"type":"accuracy","value":50,"text":"Accuracy 50%+","bonus":60},
			{"type":"combo","value":3,"text":"Best combo x3","bonus":60}
		]
		"events": [
			{"t": 2.0, "duration": 4.0, "type": "range", "control":"bass", "min": 4, "max": 7, "text": "WARM UP THE BASS  (4-7)", "reward": 100},
			{"t": 9.0, "duration": 3.0, "type": "range", "control":"master", "min": 7, "max": 9, "text": "PUSH MASTER  (7-9)", "reward": 130},
			{"t": 15.0, "duration": 2.4, "type": "hit11", "control":"drive", "min": 11, "max": 11, "text": "CRANK DRIVE TO 11!", "reward": 260},
			{"t": 20.0, "duration": 3.5, "type": "range", "control":"master", "min": 0, "max": 4, "text": "COOL IT DOWN  (MASTER 0-4)", "reward": 110},
			{"t": 27.0, "duration": 3.0, "type": "range", "control":"mid", "min": 6, "max": 8, "text": "LOCK THE GROOVE  (MID 6-8)", "reward": 130},
			{"t": 34.0, "duration": 2.5, "type": "hit11", "control":"master", "min": 11, "max": 11, "text": "BIG MOMENT!  MASTER TO 11!", "reward": 280},
			{"t": 40.0, "duration": 3.5, "type": "range", "control":"drive", "min": 0, "max": 3, "text": "EASE OFF DRIVE  (0-3)", "reward": 120},
			{"t": 48.0, "duration": 4.0, "type": "range", "control":"high", "min": 6, "max": 9, "text": "SHINE THE HIGHS  (6-9)", "reward": 160}
		]
	},
	{
		"name": "Neon Riot",
		"venue": "Club Voltage",
		"bpm": 128.0,
		"length": 75.0,
		"payout": 360,
		"tax": 0.12,
		"base_note": 58.27,
		"pattern": [0, 0, 7, 0, 5, 7, 10, 12],,
		"goals": [
			{"type":"score","value":8000,"text":"Score 8000+","bonus":120},
			{"type":"accuracy","value":60,"text":"Accuracy 60%+","bonus":90},
			{"type":"combo","value":4,"text":"Best combo x4","bonus":90}
		]
		"events": [
			{"t": 2.0, "duration": 4.0, "type": "range", "control":"bass", "min": 4, "max": 7, "text": "BUILD THE GROOVE  (BASS 4-7)", "reward": 120},
			{"t": 9.0, "duration": 3.0, "type": "range", "control":"master", "min": 8, "max": 10, "text": "DROP INCOMING  (MASTER 8-10)", "reward": 160},
			{"t": 15.0, "duration": 2.6, "type": "hit11", "control":"drive", "min": 11, "max": 11, "text": "CRANK DRIVE TO 11!", "reward": 320},
			{"t": 20.0, "duration": 3.5, "type": "range", "control":"mid", "min": 5, "max": 7, "text": "HOLD THE LINE  (MID 5-7)", "reward": 130},
			{"t": 26.0, "duration": 2.4, "type": "button", "control":"drop", "value": true, "text": "HIT THE DROP BUTTON!", "reward": 160},
			{"t": 32.0, "duration": 2.4, "type": "hit11", "control":"master", "min": 11, "max": 11, "text": "SOLO!  MASTER TO 11!", "reward": 350},
			{"t": 37.0, "duration": 3.2, "type": "range", "control":"master", "min": 0, "max": 4, "text": "COOL IT DOWN  (MASTER 0-4)", "reward": 140},
			{"t": 43.0, "duration": 3.0, "type": "range", "control":"high", "min": 6, "max": 8, "text": "BRIGHTEN IT UP  (HIGH 6-8)", "reward": 140},
			{"t": 49.0, "duration": 3.0, "type": "range", "text": "BASS PRESSURE + DROP!", "reward": 220, "targets":[{"control":"bass","min":8,"max":10,"type":"range"}, {"control":"drop","type":"button","value":true}]},
			{"t": 55.0, "duration": 2.2, "type": "hit11", "control":"drive", "min": 11, "max": 11, "text": "LAST CHANCE!  DRIVE TO 11!", "reward": 400},
			{"t": 60.0, "duration": 3.5, "type": "range", "control":"drive", "min": 0, "max": 4, "text": "RIDE IT OUT  (DRIVE 0-4)", "reward": 120},
			{"t": 67.0, "duration": 4.0, "type": "range", "control":"master", "min": 6, "max": 9, "text": "STICK THE LANDING  (MASTER 6-9)", "reward": 180}
		]
	},
	{
		"name": "Arena Meltdown",
		"venue": "Titan Dome",
		"bpm": 140.0,
		"length": 90.0,
		"payout": 560,
		"tax": 0.15,
		"base_note": 61.74,
		"pattern": [0, 0, 10, 0, 7, 5, 10, 12],,
		"goals": [
			{"type":"score","value":12000,"text":"Score 12000+","bonus":180},
			{"type":"accuracy","value":65,"text":"Accuracy 65%+","bonus":120},
			{"type":"combo","value":5,"text":"Best combo x5","bonus":120}
		]
		"events": [
			{"t": 2.0, "duration": 4.0, "type": "range", "control":"bass", "min": 6, "max": 8, "text": "OPENING ROAR  (BASS 6-8)", "reward": 140},
			{"t": 9.0, "duration": 3.0, "type": "range", "control":"master", "min": 8, "max": 10, "text": "PUSH THE WALL  (MASTER 8-10)", "reward": 180},
			{"t": 15.0, "duration": 2.2, "type": "hit11", "control":"drive", "min": 11, "max": 11, "text": "CRANK DRIVE TO 11!", "reward": 360},
			{"t": 20.0, "duration": 3.2, "type": "range", "control":"master", "min": 0, "max": 4, "text": "VENT THE HEAT  (MASTER 0-4)", "reward": 150},
			{"t": 27.0, "duration": 3.5, "type": "range", "control":"mid", "min": 6, "max": 8, "text": "KEEP THEM MOVING  (MID 6-8)", "reward": 160},
			{"t": 34.0, "duration": 2.6, "type": "button", "control":"echo", "value": true, "text": "ECHO ON!  (HIT ECHO)", "reward": 170},
			{"t": 40.0, "duration": 2.0, "type": "hit11", "control":"master", "min": 11, "max": 11, "text": "MEGA DROP!  MASTER TO 11!", "reward": 420},
			{"t": 45.0, "duration": 3.5, "type": "range", "control":"drive", "min": 0, "max": 4, "text": "DON'T MELT  (DRIVE 0-4)", "reward": 160},
			{"t": 53.0, "duration": 3.0, "type": "range", "control":"high", "min": 7, "max": 9, "text": "SECOND WIND  (HIGH 7-9)", "reward": 170},
			{"t": 60.0, "duration": 2.8, "type": "range", "text": "FINAL BUILD  (BASS 9-10 + MASTER 8-10)", "reward": 260, "targets":[{"control":"bass","min":9,"max":10,"type":"range"}, {"control":"master","min":8,"max":10,"type":"range"}]},
			{"t": 66.0, "duration": 2.0, "type": "hit11", "control":"drive", "min": 11, "max": 11, "text": "LAST SOLO!  DRIVE TO 11!", "reward": 450},
			{"t": 72.0, "duration": 3.5, "type": "range", "control":"master", "min": 0, "max": 4, "text": "COOL THE RIG  (MASTER 0-4)", "reward": 160},
			{"t": 80.0, "duration": 5.0, "type": "range", "control":"master", "min": 6, "max": 9, "text": "BRING IT HOME  (MASTER 6-9)", "reward": 220}
		]
	},
	{
		"name": "Sunset Circuit",
		"venue": "Skyline Rooftop",
		"bpm": 124.0,
		"length": 80.0,
		"payout": 480,
		"tax": 0.13,
		"base_note": 51.91,
		"pattern": [0, 0, 3, 5, 7, 5, 3, 0],,
		"goals": [
			{"type":"score","value":9000,"text":"Score 9000+","bonus":140},
			{"type":"accuracy","value":60,"text":"Accuracy 60%+","bonus":100},
			{"type":"combo","value":4,"text":"Best combo x4","bonus":100}
		]
		"events": [
			{"t": 2.0, "duration": 4.0, "type": "range", "control":"bass", "min": 5, "max": 7, "text": "SUNSET BASSLINE  (BASS 5-7)", "reward": 130},
			{"t": 10.0, "duration": 3.0, "type": "range", "control":"high", "min": 6, "max": 9, "text": "OPEN THE HATS  (HIGH 6-9)", "reward": 150},
			{"t": 16.0, "duration": 2.4, "type": "hit11", "control":"master", "min": 11, "max": 11, "text": "MASTER TO 11!", "reward": 320},
			{"t": 22.0, "duration": 3.5, "type": "range", "control":"master", "min": 2, "max": 5, "text": "EASE BACK  (MASTER 2-5)", "reward": 130},
			{"t": 30.0, "duration": 3.0, "type": "range", "control":"mid", "min": 7, "max": 9, "text": "SYNTH GLOW  (MID 7-9)", "reward": 160},
			{"t": 38.0, "duration": 2.2, "type": "button", "control":"drop", "value": true, "text": "DROP IT!  (HIT DROP)", "reward": 180},
			{"t": 44.0, "duration": 2.2, "type": "hit11", "control":"drive", "min": 11, "max": 11, "text": "DRIVE TO 11!", "reward": 380},
			{"t": 50.0, "duration": 3.5, "type": "range", "control":"drive", "min": 0, "max": 3, "text": "COOL THE DRIVE  (0-3)", "reward": 150},
			{"t": 58.0, "duration": 3.0, "type": "range", "control":"bass", "min": 8, "max": 10, "text": "LOW END SURGE  (BASS 8-10)", "reward": 190},
			{"t": 66.0, "duration": 2.0, "type": "hit11", "control":"master", "min": 11, "max": 11, "text": "FINAL PEAK!  MASTER TO 11!", "reward": 420},
			{"t": 72.0, "duration": 4.0, "type": "range", "control":"master", "min": 5, "max": 8, "text": "SMOOTH LANDING  (MASTER 5-8)", "reward": 170}
		]
	},
	{
		"name": "Final Overdrive",
		"venue": "The Redline Arena",
		"bpm": 148.0,
		"length": 95.0,
		"payout": 760,
		"tax": 0.16,
		"base_note": 49.0,
		"pattern": [0, 0, 7, 12, 7, 5, 3, 0],,
		"goals": [
			{"type":"score","value":15000,"text":"Score 15000+","bonus":240},
			{"type":"accuracy","value":70,"text":"Accuracy 70%+","bonus":160},
			{"type":"combo","value":6,"text":"Best combo x6","bonus":160}
		]
		"events": [
			{"t": 2.0, "duration": 3.5, "type": "range", "control":"bass", "min": 6, "max": 9, "text": "IGNITION  (BASS 6-9)", "reward": 160},
			{"t": 8.0, "duration": 3.0, "type": "range", "control":"mid", "min": 6, "max": 8, "text": "BUILD THE MIX  (MID 6-8)", "reward": 160},
			{"t": 14.0, "duration": 2.2, "type": "hit11", "control":"drive", "min": 11, "max": 11, "text": "CRANK DRIVE TO 11!", "reward": 380},
			{"t": 19.0, "duration": 3.0, "type": "range", "control":"master", "min": 7, "max": 9, "text": "HOLD THE LINE  (MASTER 7-9)", "reward": 170},
			{"t": 26.0, "duration": 2.0, "type": "button", "control":"drop", "value": true, "text": "DROP NOW!  (HIT DROP)", "reward": 190},
			{"t": 31.0, "duration": 2.0, "type": "hit11", "control":"master", "min": 11, "max": 11, "text": "MASTER TO 11!", "reward": 420},
			{"t": 36.0, "duration": 3.2, "type": "range", "control":"master", "min": 0, "max": 4, "text": "VENT!  (MASTER 0-4)", "reward": 170},
			{"t": 44.0, "duration": 3.0, "type": "range", "control":"high", "min": 7, "max": 10, "text": "SCREAMING HIGHS  (7-10)", "reward": 190},
			{"t": 52.0, "duration": 2.2, "type": "button", "control":"echo", "value": true, "text": "ECHO SWEEP!  (HIT ECHO)", "reward": 180},
			{"t": 58.0, "duration": 2.0, "type": "hit11", "control":"drive", "min": 11, "max": 11, "text": "DRIVE TO 11 AGAIN!", "reward": 450},
			{"t": 64.0, "duration": 3.0, "type": "range", "text": "BASS OVERLOAD + DROP!", "reward": 260, "targets":[{"control":"bass","min":9,"max":10,"type":"range"}, {"control":"drop","type":"button","value":true}]},
			{"t": 71.0, "duration": 2.0, "type": "hit11", "control":"master", "min": 11, "max": 11, "text": "LAST DROP!  MASTER TO 11!", "reward": 480},
			{"t": 77.0, "duration": 3.5, "type": "range", "control":"drive", "min": 0, "max": 4, "text": "PULL IT BACK  (DRIVE 0-4)", "reward": 170},
			{"t": 86.0, "duration": 5.0, "type": "range", "control":"master", "min": 6, "max": 9, "text": "BRING IT HOME  (MASTER 6-9)", "reward": 240}
		]
	},
	{
		"name": "Neon Afterhours",
		"venue": "Midnight Warehouse",
		"bpm": 132.0,
		"length": 85.0,
		"payout": 650,
		"tax": 0.14,
		"base_note": 46.25,
		"pattern": [0, 7, 5, 7, 0, 10, 7, 5],,
		"goals": [
			{"type":"score","value":12000,"text":"Score 12000+","bonus":180},
			{"type":"accuracy","value":65,"text":"Accuracy 65%+","bonus":130},
			{"type":"combo","value":5,"text":"Best combo x5","bonus":130}
		]
		"events": [
			{"t": 2.0, "duration": 4.0, "type": "range", "control":"mid", "min": 5, "max": 7, "text": "WARM THE ROOM  (MID 5-7)", "reward": 140},
			{"t": 10.0, "duration": 3.0, "type": "range", "control":"bass", "min": 7, "max": 9, "text": "DEEP BASS IN  (BASS 7-9)", "reward": 170},
			{"t": 16.0, "duration": 2.2, "type": "hit11", "control":"drive", "min": 11, "max": 11, "text": "CRANK DRIVE TO 11!", "reward": 360},
			{"t": 22.0, "duration": 3.0, "type": "range", "control":"master", "min": 2, "max": 5, "text": "PULL MASTER BACK  (2-5)", "reward": 150},
			{"t": 30.0, "duration": 2.8, "type": "button", "control":"echo", "value": true, "text": "ECHO ON!  (HIT ECHO)", "reward": 180},
			{"t": 36.0, "duration": 3.0, "type": "range", "text": "GROOVE LOCK  (HIGH 7-9 + BASS 6-8)", "reward": 240, "targets":[{"control":"high","min":7,"max":9,"type":"range"}, {"control":"bass","min":6,"max":8,"type":"range"}]},
			{"t": 44.0, "duration": 2.0, "type": "hit11", "control":"master", "min": 11, "max": 11, "text": "MASTER TO 11!", "reward": 420},
			{"t": 50.0, "duration": 3.5, "type": "range", "control":"drive", "min": 0, "max": 4, "text": "COOL THE DRIVE  (0-4)", "reward": 160},
			{"t": 58.0, "duration": 3.0, "type": "range", "control":"master", "min": 7, "max": 9, "text": "STEADY PRESSURE  (MASTER 7-9)", "reward": 180},
			{"t": 66.0, "duration": 2.2, "type": "hit11", "control":"drive", "min": 11, "max": 11, "text": "LAST DRIVE HIT!  11!", "reward": 460},
			{"t": 72.0, "duration": 4.0, "type": "range", "text": "FINAL BLEND  (MID 6-8 + MASTER 6-8)", "reward": 260, "targets":[{"control":"mid","min":6,"max":8,"type":"range"}, {"control":"master","min":6,"max":8,"type":"range"}]},
			{"t": 80.0, "duration": 3.0, "type": "range", "control":"master", "min": 4, "max": 7, "text": "SMOOTH EXIT  (MASTER 4-7)", "reward": 180}
		]
	},
	{
		"name": "Neon Override",
		"venue": "Skyline Arena",
		"bpm": 138.0,
		"length": 90.0,
		"payout": 720,
		"tax": 0.15,
		"base_note": 49.0,
		"pattern": [0, 0, 7, 5, 0, 12, 7, 5],,
		"goals": [
			{"type":"score","value":14000,"text":"Score 14000+","bonus":220},
			{"type":"accuracy","value":70,"text":"Accuracy 70%+","bonus":150},
			{"type":"combo","value":6,"text":"Best combo x6","bonus":150}
		]
		"events": [
			{"t": 2.0, "duration": 4.0, "type": "range", "control":"bass", "min": 5, "max": 7, "text": "NEON BASSLINE  (BASS 5-7)", "reward": 150},
			{"t": 10.0, "duration": 3.0, "type": "range", "control":"high", "min": 6, "max": 9, "text": "OPEN THE HATS  (HIGH 6-9)", "reward": 170},
			{"t": 16.0, "duration": 2.2, "type": "button", "control":"drop", "value": true, "text": "DROP SWITCH!", "reward": 200},
			{"t": 22.0, "duration": 2.5, "type": "hit11", "control":"drive", "min": 11, "max": 11, "text": "OVERRIDE: DRIVE TO 11!", "reward": 420},
			{"t": 28.0, "duration": 3.0, "type": "range", "text": "HOLD THE MIX  (MASTER 6-8 + MID 5-7)", "reward": 240, "targets":[{"control":"master","min":6,"max":8,"type":"range"}, {"control":"mid","min":5,"max":7,"type":"range"}]},
			{"t": 36.0, "duration": 2.0, "type": "button", "control":"echo", "value": true, "text": "ECHO TRAIL ON!", "reward": 180},
			{"t": 42.0, "duration": 3.0, "type": "range", "control":"bass", "min": 8, "max": 10, "text": "BASS SURGE  (8-10)", "reward": 210},
			{"t": 48.0, "duration": 2.0, "type": "hit11", "control":"master", "min": 11, "max": 11, "text": "MASTER OVERRIDE! 11!", "reward": 480},
			{"t": 54.0, "duration": 3.5, "type": "range", "control":"drive", "min": 0, "max": 3, "text": "COOL IT DOWN  (DRIVE 0-3)", "reward": 170},
			{"t": 62.0, "duration": 3.0, "type": "range", "text": "CROWD LOCK  (BASS 7-9 + DROP ON)", "reward": 280, "targets":[{"control":"bass","min":7,"max":9,"type":"range"}, {"control":"drop","type":"button","value":true}]},
			{"t": 70.0, "duration": 2.2, "type": "hit11", "control":"drive", "min": 11, "max": 11, "text": "FINAL DRIVE HIT! 11!", "reward": 500},
			{"t": 76.0, "duration": 4.0, "type": "range", "text": "FINAL BLEND  (HIGH 6-8 + MASTER 6-8)", "reward": 260, "targets":[{"control":"high","min":6,"max":8,"type":"range"}, {"control":"master","min":6,"max":8,"type":"range"}]},
			{"t": 84.0, "duration": 4.0, "type": "range", "control":"master", "min": 4, "max": 7, "text": "SAFE LANDING  (MASTER 4-7)", "reward": 200}
		]
	}
]

func get_song(index: int) -> Dictionary:
	if songs.is_empty():
		return {}
	return songs[clampi(index, 0, songs.size() - 1)]

func get_selected_song() -> Dictionary:
	return get_song(current_gig_index)

func song_payout_preview(song: Dictionary) -> int:
	var gross: int = int(song["payout"])
	var bonus: int = int(round(float(gross) * (0.12 * float(int(upgrades["payout"])))))
	var tax: int = int(round(float(gross + bonus) * float(song["tax"])))
	return maxi(0, gross + bonus - tax)

func calculate_show_payout(won: bool, score: int, best_combo: int) -> Dictionary:
	var song: Dictionary = get_selected_song()
	var gross: int = int(song.get("payout", 0))
	var score_bonus: int = int(floor(float(score) / 120.0))
	var combo_bonus: int = best_combo * 8
	var performance: int = score_bonus + combo_bonus
	var upgrade_bonus: int = int(round(float(gross) * (0.12 * float(int(upgrades["payout"])))))
	var total_gross: int = gross + performance + upgrade_bonus
	var tax_rate: float = float(song.get("tax", 0.1))
	var tax_amount: int = int(round(float(total_gross) * tax_rate))
	var net: int = maxi(0, total_gross - tax_amount)
	if not won:
		net = int(round(float(net) * 0.25))
		tax_amount = int(round(float(total_gross) * tax_rate * 0.25))
		total_gross = int(round(float(total_gross) * 0.25))
	return {"gross": total_gross, "tax": tax_amount, "net": net, "performance": performance, "upgrade_bonus": upgrade_bonus}

func evaluate_goals(song: Dictionary, score: int, acc: int, best_combo: int, won: bool) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var goals: Array = song.get("goals", [])
	for g: Variant in goals:
		var gd: Dictionary = g as Dictionary
		var t: String = str(gd.get("type", ""))
		var target: int = int(gd.get("value", 0))
		var ok: bool = false
		match t:
			"score":
				ok = score >= target
			"accuracy":
				ok = acc >= target
			"combo":
				ok = best_combo >= target
			"win":
				ok = won
		out.append({
			"text": str(gd.get("text", "")),
			"bonus": int(gd.get("bonus", 0)),
			"done": ok
		})
	return out

func goals_bonus(goals_result: Array[Dictionary]) -> int:
	var total: int = 0
	for g: Dictionary in goals_result:
		if bool(g.get("done", false)):
			total += int(g.get("bonus", 0))
	return total

func career_title() -> String:
	if reputation >= 1200:
		return "Legend"
	if reputation >= 700:
		return "Headliner"
	if reputation >= 350:
		return "Club Favorite"
	if reputation >= 120:
		return "Rising Act"
	return "Newcomer"

func apply_career_reward(won: bool, score: int, best_combo: int, rank: String = "", acc: int = 0) -> Dictionary:
	var song: Dictionary = get_selected_song()
	var payout: Dictionary = calculate_show_payout(won, score, best_combo)
	var goals_result: Array[Dictionary] = evaluate_goals(song, score, acc, best_combo, won)
	var gbonus: int = goals_bonus(goals_result)
	payout["goal_bonus"] = gbonus
	payout["net"] = int(payout.get("net", 0)) + gbonus
	money += int(payout["net"])

	var rep_gain: int = maxi(5, int(score / 1200))
	rep_gain += acc / 10
	rep_gain += best_combo * 2
	if won:
		rep_gain += 25
	else:
		rep_gain = maxi(5, int(rep_gain * 0.35))
	rep_gain += int(goals_result.size() * 2)
	for g: Dictionary in goals_result:
		if bool(g.get("done", false)):
			rep_gain += 6
	reputation += rep_gain
	payout["rep_gain"] = rep_gain
	payout["goals"] = goals_result

	career_stats["shows"] = int(career_stats.get("shows", 0)) + 1
	if won:
		career_stats["wins"] = int(career_stats.get("wins", 0)) + 1
	career_stats["total_earned"] = int(career_stats.get("total_earned", 0)) + int(payout.get("net", 0))
	career_stats["best_combo"] = maxi(int(career_stats.get("best_combo", 0)), best_combo)
	career_stats["total_score"] = int(career_stats.get("total_score", 0)) + score

	var song_name: String = str(song.get("name", ""))
	if song_name != "":
		var prev: Dictionary = best_results.get(song_name, {}) as Dictionary
		var prev_score: int = int(prev.get("score", -1))
		var prev_goals: int = int(prev.get("goals_done", -1))
		var goals_done: int = 0
		for g: Dictionary in goals_result:
			if bool(g.get("done", false)):
				goals_done += 1
		var should_store: bool = prev.is_empty() or score > prev_score or (score == prev_score and goals_done > prev_goals) or (score == prev_score and won and not bool(prev.get("won", false)))
		if should_store:
			best_results[song_name] = {"score": score, "rank": rank, "acc": acc, "won": won, "goals_done": goals_done, "goals_total": goals_result.size()}
	if won and current_gig_index == unlocked_gigs - 1 and unlocked_gigs < songs.size():
		unlocked_gigs += 1
		current_gig_index = unlocked_gigs - 1
	save_game()
	return payout

func gear_summary() -> String:
	return "Cooling Lv%d | Crowd Lv%d | Booking Lv%d" % [int(upgrades["cooling"]), int(upgrades["crowd"]), int(upgrades["payout"])]

func upgrade_level(id: String) -> int:
	return int(upgrades.get(id, 0))

func upgrade_cost(id: String) -> int:
	var lvl: int = upgrade_level(id)
	for item: Dictionary in shop_items:
		if str(item["id"]) == id:
			var costs: Array = item["costs"]
			if lvl >= costs.size():
				return -1
			return int(costs[lvl])
	return -1

func can_buy(id: String) -> bool:
	var cost: int = upgrade_cost(id)
	return cost >= 0 and money >= cost

func buy_upgrade(id: String) -> bool:
	var cost: int = upgrade_cost(id)
	if cost < 0 or money < cost:
		return false
	money -= cost
	upgrades[id] = int(upgrades[id]) + 1
	save_game()
	return true

func save_game() -> void:
	var data: Dictionary = {
		"money": money,
		"current_gig_index": current_gig_index,
		"unlocked_gigs": unlocked_gigs,
		"upgrades": upgrades,
		"best_results": best_results,
		"reputation": reputation,
		"career_stats": career_stats
	}
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(data))
	file.close()

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var text: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Dictionary):
		return
	var data: Dictionary = parsed as Dictionary
	money = maxi(0, int(data.get("money", money)))
	unlocked_gigs = clampi(int(data.get("unlocked_gigs", unlocked_gigs)), 1, songs.size())
	current_gig_index = clampi(int(data.get("current_gig_index", current_gig_index)), 0, songs.size() - 1)
	reputation = maxi(0, int(data.get("reputation", reputation)))
	var up: Variant = data.get("upgrades", upgrades)
	if up is Dictionary:
		for k: String in upgrades.keys():
			if (up as Dictionary).has(k):
				upgrades[k] = clampi(int((up as Dictionary)[k]), 0, 3)
	var br: Variant = data.get("best_results", {})
	if br is Dictionary:
		best_results = (br as Dictionary).duplicate(true)
	var cs: Variant = data.get("career_stats", {})
	if cs is Dictionary:
		for k: String in career_stats.keys():
			if (cs as Dictionary).has(k):
				career_stats[k] = maxi(0, int((cs as Dictionary)[k]))

func reset_save() -> void:
	money = 0
	current_gig_index = 0
	unlocked_gigs = 1
	upgrades = {"cooling": 0, "crowd": 0, "payout": 0}
	best_results = {}
	reputation = 0
	career_stats = {"shows": 0, "wins": 0, "total_earned": 0, "best_combo": 0, "total_score": 0}
	save_game()
