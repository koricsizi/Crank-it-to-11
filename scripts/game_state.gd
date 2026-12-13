extends Node
class_name GameStateData

const SAVE_PATH: String = "user://save.json"

var money: int = 0
var current_gig_index: int = 0
var unlocked_gigs: int = 1
var sandbox_mode: bool = false
var sandbox_song_index: int = 0
var best_results: Dictionary = {} # key: song name -> {score, rank, acc, won, goals_done}
var reputation: int = 0
var fame: int = 0
var career_stats: Dictionary = {
	"shows": 0,
	"wins": 0,
	"total_earned": 0,
	"best_combo": 0,
	"total_score": 0
}
var pending_email: Dictionary = {}
var last_fame_gain: int = 0
var last_unlocked_city: String = ""

var upgrades: Dictionary = {
	"cooling": 0,
	"crowd": 0,
	"payout": 0
}

func _ready() -> void:
	load_game()
	_ensure_pending_email()

func _ensure_pending_email() -> void:
	if not pending_email.is_empty():
		# make sure referenced gig is still valid
		var idx: int = int(pending_email.get("gig_index", -1))
		if idx >= 0 and idx < songs.size() and idx < unlocked_gigs:
			return
		pending_email = {}
	if unlocked_gigs <= 0:
		return
	# pick the highest unlocked gig as the default "offer" so career is accessible from menu
	var idx: int = clampi(unlocked_gigs - 1, 0, songs.size() - 1)
	pending_email = _make_email_for_gig(idx)

var shop_items: Array[Dictionary] = [
	{"id":"cooling", "name":"Cooling Fan", "desc":"Lowers amp heat buildup.", "costs":[120, 220, 360], "max":3},
	{"id":"crowd", "name":"Crowd Monitor", "desc":"Crowd hype is easier to keep.", "costs":[120, 220, 360], "max":3},
	{"id":"payout", "name":"Booking Agent", "desc":"Higher gig payouts after tax.", "costs":[150, 260, 420], "max":3}
]

var songs: Array[Dictionary] = [
	{
		"name": "Garage Warmup",
		"venue": "The Rusty Plug",
		"city": "Old Town",
		"map_pos": Vector2(0.08, 0.72),
		"bpm": 112.0,
		"length": 60.0,
		"payout": 220,
		"tax": 0.10,
		"base_note": 55.0,
		"pattern": [0, 0, 7, 0, 5, 0, 7, 12],
		"goals": [
			{"type":"score","value":4000,"text":"Score 4000+","bonus":80},
			{"type":"accuracy","value":50,"text":"Accuracy 50%+","bonus":60},
			{"type":"combo","value":3,"text":"Best combo x3","bonus":60}
		],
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
		"city": "Neon District",
		"map_pos": Vector2(0.20, 0.42),
		"bpm": 128.0,
		"length": 75.0,
		"payout": 360,
		"tax": 0.12,
		"base_note": 58.27,
		"pattern": [0, 0, 7, 0, 5, 7, 10, 12],
		"goals": [
			{"type":"score","value":8000,"text":"Score 8000+","bonus":120},
			{"type":"accuracy","value":60,"text":"Accuracy 60%+","bonus":90},
			{"type":"combo","value":4,"text":"Best combo x4","bonus":90}
		],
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
		"city": "Titan City",
		"map_pos": Vector2(0.34, 0.24),
		"bpm": 140.0,
		"length": 90.0,
		"payout": 560,
		"tax": 0.15,
		"base_note": 61.74,
		"pattern": [0, 0, 10, 0, 7, 5, 10, 12],
		"goals": [
			{"type":"score","value":12000,"text":"Score 12000+","bonus":180},
			{"type":"accuracy","value":65,"text":"Accuracy 65%+","bonus":120},
			{"type":"combo","value":5,"text":"Best combo x5","bonus":120}
		],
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
		"city": "Sunset Bay",
		"map_pos": Vector2(0.45, 0.66),
		"bpm": 124.0,
		"length": 80.0,
		"payout": 480,
		"tax": 0.13,
		"base_note": 51.91,
		"pattern": [0, 0, 3, 5, 7, 5, 3, 0],
		"goals": [
			{"type":"score","value":9000,"text":"Score 9000+","bonus":140},
			{"type":"accuracy","value":60,"text":"Accuracy 60%+","bonus":100},
			{"type":"combo","value":4,"text":"Best combo x4","bonus":100}
		],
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
		"city": "Redline City",
		"map_pos": Vector2(0.57, 0.34),
		"bpm": 148.0,
		"length": 95.0,
		"payout": 760,
		"tax": 0.16,
		"base_note": 49.0,
		"pattern": [0, 0, 7, 12, 7, 5, 3, 0],
		"goals": [
			{"type":"score","value":15000,"text":"Score 15000+","bonus":240},
			{"type":"accuracy","value":70,"text":"Accuracy 70%+","bonus":160},
			{"type":"combo","value":6,"text":"Best combo x6","bonus":160}
		],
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
		"city": "Midnight Quarter",
		"map_pos": Vector2(0.66, 0.76),
		"bpm": 132.0,
		"length": 85.0,
		"payout": 650,
		"tax": 0.14,
		"base_note": 46.25,
		"pattern": [0, 7, 5, 7, 0, 10, 7, 5],
		"goals": [
			{"type":"score","value":12000,"text":"Score 12000+","bonus":180},
			{"type":"accuracy","value":65,"text":"Accuracy 65%+","bonus":130},
			{"type":"combo","value":5,"text":"Best combo x5","bonus":130}
		],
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
		"city": "Skyline City",
		"map_pos": Vector2(0.76, 0.45),
		"bpm": 138.0,
		"length": 90.0,
		"payout": 720,
		"tax": 0.15,
		"base_note": 49.0,
		"pattern": [0, 0, 7, 5, 0, 12, 7, 5],
		"goals": [
			{"type":"score","value":14000,"text":"Score 14000+","bonus":220},
			{"type":"accuracy","value":70,"text":"Accuracy 70%+","bonus":150},
			{"type":"combo","value":6,"text":"Best combo x6","bonus":150}
		],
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
	},
	{
		"name": "Static Cathedral",
		"venue": "Grid Chapel",
		"city": "Static Hills",
		"map_pos": Vector2(0.84, 0.30),
		"bpm": 118.0,
		"length": 82.0,
		"payout": 700,
		"tax": 0.14,
		"base_note": 53.0,
		"pattern": [0, 0, 5, 7, 0, 3, 7, 10],
		"goals": [
			{"type":"score","value":11000,"text":"Score 11000+","bonus":160},
			{"type":"accuracy","value":62,"text":"Accuracy 62%+","bonus":110},
			{"type":"combo","value":5,"text":"Best combo x5","bonus":110}
		],
		"events": [
			{"t": 2.0, "duration": 4.0, "type": "range", "control":"mid", "min": 4, "max": 7, "text": "CHOIR TONE  (MID 4-7)", "reward": 150},
			{"t": 9.0, "duration": 3.0, "type": "range", "control":"bass", "min": 6, "max": 8, "text": "STATIC LOW END  (BASS 6-8)", "reward": 170},
			{"t": 16.0, "duration": 2.4, "type": "hit11", "control":"drive", "min": 11, "max": 11, "text": "CATHEDRAL CRANK!  DRIVE 11", "reward": 380},
			{"t": 22.0, "duration": 3.5, "type": "range", "control":"master", "min": 2, "max": 5, "text": "QUIET PRAYER  (MASTER 2-5)", "reward": 160},
			{"t": 30.0, "duration": 3.0, "type": "range", "text": "GLASS HARMONY  (HIGH 6-8 + MID 5-7)", "reward": 240, "targets":[{"control":"high","min":6,"max":8,"type":"range"}, {"control":"mid","min":5,"max":7,"type":"range"}]},
			{"t": 38.0, "duration": 2.2, "type": "button", "control":"echo", "value": true, "text": "ECHO REVERB ON!", "reward": 190},
			{"t": 46.0, "duration": 2.2, "type": "hit11", "control":"master", "min": 11, "max": 11, "text": "BELLS AT 11!", "reward": 430},
			{"t": 54.0, "duration": 3.5, "type": "range", "control":"drive", "min": 0, "max": 4, "text": "COOL THE ORGAN  (DRIVE 0-4)", "reward": 170},
			{"t": 63.0, "duration": 3.0, "type": "range", "control":"bass", "min": 8, "max": 10, "text": "FLOOR SHAKE  (BASS 8-10)", "reward": 220},
			{"t": 72.0, "duration": 4.0, "type": "range", "control":"master", "min": 6, "max": 9, "text": "SERVICE ENDS  (MASTER 6-9)", "reward": 200}
		]
	},
	{
		"name": "Midnight Express",
		"venue": "Terminal 9",
		"city": "Railway City",
		"map_pos": Vector2(0.92, 0.60),
		"bpm": 134.0,
		"length": 88.0,
		"payout": 760,
		"tax": 0.14,
		"base_note": 48.99,
		"pattern": [0, 7, 7, 5, 0, 10, 7, 5],
		"goals": [
			{"type":"score","value":12500,"text":"Score 12500+","bonus":180},
			{"type":"accuracy","value":64,"text":"Accuracy 64%+","bonus":120},
			{"type":"combo","value":6,"text":"Best combo x6","bonus":120}
		],
		"events": [
			{"t": 2.0, "duration": 3.5, "type": "range", "control":"bass", "min": 5, "max": 8, "text": "DEPARTURE GROOVE  (BASS 5-8)", "reward": 160},
			{"t": 8.0, "duration": 3.0, "type": "button", "control":"drop", "value": true, "text": "FIRST STOP!  HIT DROP", "reward": 190},
			{"t": 15.0, "duration": 2.2, "type": "hit11", "control":"drive", "min": 11, "max": 11, "text": "FULL SPEED!  DRIVE 11", "reward": 400},
			{"t": 21.0, "duration": 3.5, "type": "range", "control":"master", "min": 0, "max": 4, "text": "SLOW TO PLATFORM  (MASTER 0-4)", "reward": 170},
			{"t": 29.0, "duration": 3.0, "type": "range", "text": "TRACK SWITCH  (HIGH 7-9 + MID 5-7)", "reward": 250, "targets":[{"control":"high","min":7,"max":9,"type":"range"}, {"control":"mid","min":5,"max":7,"type":"range"}]},
			{"t": 37.0, "duration": 2.2, "type": "hit11", "control":"master", "min": 11, "max": 11, "text": "TUNNEL BLAST!  MASTER 11", "reward": 450},
			{"t": 45.0, "duration": 3.0, "type": "range", "control":"drive", "min": 0, "max": 3, "text": "BRAKE THE DRIVE  (0-3)", "reward": 180},
			{"t": 53.0, "duration": 2.5, "type": "button", "control":"echo", "value": true, "text": "ECHO IN THE TUNNEL!", "reward": 200},
			{"t": 61.0, "duration": 3.0, "type": "range", "control":"bass", "min": 8, "max": 10, "text": "NIGHT EXPRESS  (BASS 8-10)", "reward": 230},
			{"t": 70.0, "duration": 2.2, "type": "hit11", "control":"drive", "min": 11, "max": 11, "text": "FINAL RUSH!  11!", "reward": 470},
			{"t": 78.0, "duration": 4.0, "type": "range", "control":"master", "min": 6, "max": 9, "text": "ARRIVAL  (MASTER 6-9)", "reward": 210}
		]
	},
	{
		"name": "Glass Placebo",
		"venue": "Crystal Hall",
		"city": "Glassport",
		"map_pos": Vector2(0.80, 0.86),
		"bpm": 126.0,
		"length": 84.0,
		"payout": 820,
		"tax": 0.15,
		"base_note": 58.27,
		"pattern": [0, 3, 7, 10, 7, 3, 5, 0],
		"goals": [
			{"type":"score","value":13000,"text":"Score 13000+","bonus":190},
			{"type":"accuracy","value":65,"text":"Accuracy 65%+","bonus":130},
			{"type":"combo","value":6,"text":"Best combo x6","bonus":130}
		],
		"events": [
			{"t": 2.0, "duration": 4.0, "type": "range", "control":"high", "min": 5, "max": 8, "text": "CRYSTAL SHIMMER  (HIGH 5-8)", "reward": 170},
			{"t": 9.0, "duration": 3.0, "type": "range", "control":"mid", "min": 6, "max": 8, "text": "GLASS GROOVE  (MID 6-8)", "reward": 180},
			{"t": 16.0, "duration": 2.4, "type": "hit11", "control":"master", "min": 11, "max": 11, "text": "REFLECTION!  MASTER 11", "reward": 420},
			{"t": 23.0, "duration": 3.5, "type": "range", "control":"master", "min": 1, "max": 4, "text": "HOLD YOUR BREATH  (MASTER 1-4)", "reward": 180},
			{"t": 31.0, "duration": 3.0, "type": "range", "text": "PRISM LOCK  (BASS 6-8 + HIGH 7-9)", "reward": 260, "targets":[{"control":"bass","min":6,"max":8,"type":"range"}, {"control":"high","min":7,"max":9,"type":"range"}]},
			{"t": 39.0, "duration": 2.2, "type": "button", "control":"drop", "value": true, "text": "SHATTER THE DROP!", "reward": 220},
			{"t": 47.0, "duration": 2.2, "type": "hit11", "control":"drive", "min": 11, "max": 11, "text": "GLASS CRANK!  11!", "reward": 450},
			{"t": 55.0, "duration": 3.5, "type": "range", "control":"drive", "min": 0, "max": 3, "text": "POLISH THE RIG  (DRIVE 0-3)", "reward": 190},
			{"t": 64.0, "duration": 3.0, "type": "range", "control":"bass", "min": 7, "max": 9, "text": "DEEP REFLECTION  (BASS 7-9)", "reward": 230},
			{"t": 73.0, "duration": 4.0, "type": "range", "control":"master", "min": 6, "max": 9, "text": "CLEAR EXIT  (MASTER 6-9)", "reward": 220}
		]
	},
	{
		"name": "Riot Choir",
		"venue": "Grandstand",
		"city": "Choir City",
		"map_pos": Vector2(0.68, 0.16),
		"bpm": 145.0,
		"length": 92.0,
		"payout": 900,
		"tax": 0.15,
		"base_note": 55.0,
		"pattern": [0, 0, 12, 0, 7, 5, 12, 10],
		"goals": [
			{"type":"score","value":14500,"text":"Score 14500+","bonus":220},
			{"type":"accuracy","value":67,"text":"Accuracy 67%+","bonus":150},
			{"type":"combo","value":7,"text":"Best combo x7","bonus":150}
		],
		"events": [
			{"t": 2.0, "duration": 3.5, "type": "range", "control":"bass", "min": 7, "max": 9, "text": "CHOIR RIOT  (BASS 7-9)", "reward": 190},
			{"t": 8.0, "duration": 3.0, "type": "range", "control":"master", "min": 8, "max": 10, "text": "STAND UP!  (MASTER 8-10)", "reward": 210},
			{"t": 15.0, "duration": 2.0, "type": "hit11", "control":"drive", "min": 11, "max": 11, "text": "SHOUT IT!  DRIVE 11", "reward": 440},
			{"t": 21.0, "duration": 3.5, "type": "range", "control":"master", "min": 0, "max": 4, "text": "BREATHE  (MASTER 0-4)", "reward": 190},
			{"t": 29.0, "duration": 3.0, "type": "range", "text": "CROWD CHANT  (MID 7-9 + DROP ON)", "reward": 290, "targets":[{"control":"mid","min":7,"max":9,"type":"range"}, {"control":"drop","type":"button","value":true}]},
			{"t": 37.0, "duration": 2.2, "type": "hit11", "control":"master", "min": 11, "max": 11, "text": "CHORUS AT 11!", "reward": 470},
			{"t": 45.0, "duration": 3.5, "type": "range", "control":"drive", "min": 0, "max": 4, "text": "DON'T BURN OUT  (DRIVE 0-4)", "reward": 200},
			{"t": 54.0, "duration": 3.0, "type": "range", "control":"high", "min": 7, "max": 10, "text": "HIGH SINGALONG  (7-10)", "reward": 240},
			{"t": 62.0, "duration": 2.5, "type": "button", "control":"echo", "value": true, "text": "ECHO THE CHANT!", "reward": 220},
			{"t": 70.0, "duration": 2.2, "type": "hit11", "control":"drive", "min": 11, "max": 11, "text": "LAST SHOUT!  11!", "reward": 500},
			{"t": 78.0, "duration": 3.5, "type": "range", "control":"master", "min": 5, "max": 8, "text": "FINALE  (MASTER 5-8)", "reward": 240},
			{"t": 86.0, "duration": 4.0, "type": "range", "control":"master", "min": 6, "max": 9, "text": "GO HOME LOUD  (MASTER 6-9)", "reward": 220}
		]
	},
	{
		"name": "Overdrive Anthem",
		"venue": "The Main Stage",
		"city": "Festival Capital",
		"map_pos": Vector2(0.92, 0.22),
		"bpm": 152.0,
		"length": 100.0,
		"payout": 1100,
		"tax": 0.18,
		"base_note": 49.0,
		"pattern": [0, 7, 12, 7, 0, 10, 12, 5],
		"goals": [
			{"type":"score","value":17000,"text":"Score 17000+","bonus":260},
			{"type":"accuracy","value":70,"text":"Accuracy 70%+","bonus":180},
			{"type":"combo","value":8,"text":"Best combo x8","bonus":180}
		],
		"events": [
			{"t": 2.0, "duration": 3.5, "type": "range", "control":"bass", "min": 7, "max": 10, "text": "ANTHEM IGNITION  (BASS 7-10)", "reward": 220},
			{"t": 8.0, "duration": 3.0, "type": "range", "control":"mid", "min": 6, "max": 9, "text": "BUILD THE HYMN  (MID 6-9)", "reward": 220},
			{"t": 15.0, "duration": 2.0, "type": "hit11", "control":"drive", "min": 11, "max": 11, "text": "CRANK TO 11!", "reward": 500},
			{"t": 21.0, "duration": 3.5, "type": "range", "control":"master", "min": 0, "max": 4, "text": "EYE OF THE STORM  (MASTER 0-4)", "reward": 220},
			{"t": 29.0, "duration": 3.0, "type": "range", "text": "FESTIVAL LOCK  (HIGH 7-10 + BASS 8-10)", "reward": 320, "targets":[{"control":"high","min":7,"max":10,"type":"range"}, {"control":"bass","min":8,"max":10,"type":"range"}]},
			{"t": 38.0, "duration": 2.0, "type": "button", "control":"drop", "value": true, "text": "MEGA DROP!", "reward": 260},
			{"t": 45.0, "duration": 2.2, "type": "hit11", "control":"master", "min": 11, "max": 11, "text": "MASTER ANTHEM! 11!", "reward": 540},
			{"t": 53.0, "duration": 3.5, "type": "range", "control":"drive", "min": 0, "max": 4, "text": "VENT THE FESTIVAL  (DRIVE 0-4)", "reward": 230},
			{"t": 62.0, "duration": 3.0, "type": "range", "control":"high", "min": 8, "max": 11, "text": "LASER HIGHS  (8-11)", "reward": 280},
			{"t": 70.0, "duration": 2.5, "type": "button", "control":"echo", "value": true, "text": "ECHO THE WHOLE FIELD!", "reward": 260},
			{"t": 78.0, "duration": 2.2, "type": "hit11", "control":"drive", "min": 11, "max": 11, "text": "FINAL OVERDRIVE!  11!", "reward": 580},
			{"t": 86.0, "duration": 3.5, "type": "range", "control":"master", "min": 6, "max": 9, "text": "HOLD THE SKY  (MASTER 6-9)", "reward": 280},
			{"t": 94.0, "duration": 4.0, "type": "range", "control":"master", "min": 4, "max": 8, "text": "LAST CHORD  (MASTER 4-8)", "reward": 240}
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

func _make_email_for_gig(idx: int) -> Dictionary:
	var song: Dictionary = get_song(idx)
	var venue: String = str(song.get("venue", "a local venue"))
	var city: String = str(song.get("city", venue))
	var name: String = str(song.get("name", "Gig"))
	var bpm: int = int(round(float(song.get("bpm", 120.0))))
	var subject: String = "Gig offer: %s (%s)" % [city, venue]
	var from_name: String = "Local Promoter"
	if idx >= 8:
		from_name = "World Tour Booking"
	elif idx >= 4:
		from_name = "Arena Booking Agency"
	elif idx >= 1:
		from_name = "Neon Nights Booking"
	var body: String = "Hey DJ!\n\nWe saw your mixes and want you at %s in %s.\nSet: \"%s\".\nExpected tempo: around %d BPM.\n\nBring the energy, keep the crowd hyped, and don't fry the amp.\n\n- %s" % [venue, city, name, bpm, from_name]
	return {
		"from": from_name,
		"subject": subject,
		"body": body,
		"gig_index": idx,
		"city": city
	}

const CITY_FAME_REQUIREMENTS: Array = [0, 30, 70, 120, 180, 250, 330, 420, 520, 630, 760, 900]

func fame_requirement_for_gig(idx: int) -> int:
	if CITY_FAME_REQUIREMENTS.is_empty():
		return 0
	return int(CITY_FAME_REQUIREMENTS[clampi(idx, 0, CITY_FAME_REQUIREMENTS.size() - 1)])

func _fame_unlock_floor() -> int:
	var target: int = 1
	for i: int in range(songs.size()):
		if fame >= fame_requirement_for_gig(i):
			target = maxi(target, i + 1)
	return clampi(target, 1, songs.size())

func _gig_city(idx: int) -> String:
	var song: Dictionary = get_song(idx)
	return str(song.get("city", song.get("venue", "Unknown venue")))

func fame_title() -> String:
	if fame >= 1200:
		return "11/10 SUPERSTAR"
	if fame >= 800:
		return "WORLD HEADLINER"
	if fame >= 550:
		return "ARENA STAR"
	if fame >= 300:
		return "CLUB FAVORITE"
	if fame >= 120:
		return "LOCAL NAME"
	return "BEDROOM DJ"

func next_city_unlock_hint() -> String:
	if unlocked_gigs >= songs.size():
		return "You've unlocked every city on the tour."
	var need: int = fame_requirement_for_gig(unlocked_gigs)
	return "Next city unlock: %s (fame %d/%d)" % [_gig_city(unlocked_gigs), fame, need]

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

	# Fame is performance-based and controls which cities/venues invite you.
	var perf: float = float(maxi(0, score)) / 130.0
	perf += float(maxi(0, best_combo)) * 6.0
	perf += clampf(float(acc), 0.0, 100.0) * 0.9
	var goals_done_now: int = 0
	for g: Dictionary in goals_result:
		if bool(g.get("done", false)):
			goals_done_now += 1
	perf += float(goals_done_now) * 35.0
	if won:
		perf += 120.0
	else:
		perf *= 0.45
	var fame_gain: int = maxi(5, int(round(perf / 10.0)))
	last_fame_gain = fame_gain
	fame += fame_gain
	payout["fame_gain"] = fame_gain
	payout["fame_total"] = fame
	payout["fame_title"] = fame_title()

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
		if score >= prev_score or goals_done_now >= prev_goals or won:
			best_results[song_name] = {
				"won": bool(prev.get("won", false)) or won,
				"score": maxi(prev_score, score),
				"rank": rank,
				"acc": maxi(int(prev.get("acc", 0)), acc),
				"goals_done": maxi(prev_goals, goals_done_now),
				"goals_total": goals_result.size(),
				"best_combo": maxi(int(prev.get("best_combo", 0)), best_combo)
			}

	var unlock_target: int = _fame_unlock_floor()
	last_unlocked_city = ""
	payout["new_city_unlocked"] = ""
	if unlock_target > unlocked_gigs:
		unlocked_gigs = unlock_target
		last_unlocked_city = _gig_city(unlocked_gigs - 1)
		pending_email = _make_email_for_gig(unlocked_gigs - 1)
		payout["new_city_unlocked"] = last_unlocked_city
	elif pending_email.is_empty():
		_ensure_pending_email()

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
		"fame": fame,
		"career_stats": career_stats,
		"pending_email": pending_email,
		"last_fame_gain": last_fame_gain,
		"last_unlocked_city": last_unlocked_city,
		"sandbox_song_index": sandbox_song_index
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
	sandbox_song_index = clampi(int(data.get("sandbox_song_index", sandbox_song_index)), 0, maxi(0, songs.size() - 1))
	reputation = maxi(0, int(data.get("reputation", reputation)))
	fame = maxi(0, int(data.get("fame", fame)))
	unlocked_gigs = clampi(maxi(unlocked_gigs, _fame_unlock_floor()), 1, songs.size())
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
	var pe: Variant = data.get("pending_email", {})
	if pe is Dictionary:
		pending_email = (pe as Dictionary).duplicate(true)
	last_fame_gain = int(data.get("last_fame_gain", 0))
	last_unlocked_city = str(data.get("last_unlocked_city", ""))
	_ensure_pending_email()

func reset_save() -> void:
	money = 0
	current_gig_index = 0
	sandbox_song_index = 0
	unlocked_gigs = 1
	upgrades = {"cooling": 0, "crowd": 0, "payout": 0}
	best_results = {}
	reputation = 0
	fame = 0
	career_stats = {"shows": 0, "wins": 0, "total_earned": 0, "best_combo": 0, "total_score": 0}
	pending_email = {}
	last_fame_gain = 0
	last_unlocked_city = ""
	_ensure_pending_email()
	save_game()
