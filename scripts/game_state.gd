extends Node
class_name GameStateData

var money: int = 0
var current_gig_index: int = 0
var unlocked_gigs: int = 1
var sandbox_mode: bool = false

var upgrades: Dictionary = {
	"cooling": 0,
	"crowd": 0,
	"payout": 0
}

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
		"pattern": [0, 0, 7, 0, 5, 0, 7, 12],
		"events": [
			{"t": 2.0, "duration": 4.0, "type": "hold", "min": 4, "max": 7, "text": "WARM THEM UP  (hold 4-7)", "reward": 100},
			{"t": 9.0, "duration": 3.0, "type": "hold", "min": 7, "max": 9, "text": "TURN IT UP  (7-9)", "reward": 130},
			{"t": 15.0, "duration": 2.4, "type": "hit11", "min": 11, "max": 11, "text": "CRANK IT TO 11!", "reward": 260},
			{"t": 20.0, "duration": 3.5, "type": "cool", "min": 0, "max": 4, "text": "COOL IT DOWN  (0-4)", "reward": 110},
			{"t": 27.0, "duration": 3.0, "type": "hold", "min": 6, "max": 8, "text": "LOCK THE GROOVE  (6-8)", "reward": 130},
			{"t": 34.0, "duration": 2.5, "type": "hit11", "min": 11, "max": 11, "text": "BIG MOMENT!  HIT 11!", "reward": 280},
			{"t": 40.0, "duration": 3.5, "type": "cool", "min": 0, "max": 5, "text": "RIDE IT OUT  (0-5)", "reward": 120},
			{"t": 48.0, "duration": 4.0, "type": "hold", "min": 6, "max": 9, "text": "STICK THE LANDING  (6-9)", "reward": 160}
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
		"pattern": [0, 0, 7, 0, 5, 7, 10, 12],
		"events": [
			{"t": 2.0, "duration": 4.0, "type": "hold", "min": 4, "max": 7, "text": "BUILD THE GROOVE  (hold 4-7)", "reward": 120},
			{"t": 9.0, "duration": 3.0, "type": "hold", "min": 8, "max": 10, "text": "DROP INCOMING  (push 8-10)", "reward": 160},
			{"t": 15.0, "duration": 2.6, "type": "hit11", "min": 11, "max": 11, "text": "CRANK IT TO 11!", "reward": 320},
			{"t": 20.0, "duration": 3.5, "type": "hold", "min": 5, "max": 7, "text": "HOLD THE LINE  (5-7)", "reward": 130},
			{"t": 26.0, "duration": 2.8, "type": "hold", "min": 9, "max": 10, "text": "BIG CHORUS  (9-10)", "reward": 180},
			{"t": 32.0, "duration": 2.4, "type": "hit11", "min": 11, "max": 11, "text": "SOLO!  HIT 11!", "reward": 350},
			{"t": 37.0, "duration": 3.2, "type": "cool", "min": 0, "max": 4, "text": "COOL IT DOWN  (0-4)", "reward": 140},
			{"t": 43.0, "duration": 3.0, "type": "hold", "min": 6, "max": 8, "text": "LOCK THE GROOVE  (6-8)", "reward": 140},
			{"t": 49.0, "duration": 2.8, "type": "hold", "min": 9, "max": 10, "text": "FINAL BUILD  (9-10)", "reward": 180},
			{"t": 55.0, "duration": 2.2, "type": "hit11", "min": 11, "max": 11, "text": "LAST CHANCE!  GO TO 11!", "reward": 400},
			{"t": 60.0, "duration": 3.5, "type": "cool", "min": 0, "max": 5, "text": "RIDE IT OUT  (0-5)", "reward": 120},
			{"t": 67.0, "duration": 4.0, "type": "hold", "min": 6, "max": 9, "text": "STICK THE LANDING  (6-9)", "reward": 180}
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
		"pattern": [0, 0, 10, 0, 7, 5, 10, 12],
		"events": [
			{"t": 2.0, "duration": 4.0, "type": "hold", "min": 5, "max": 7, "text": "OPENING ROAR  (5-7)", "reward": 140},
			{"t": 9.0, "duration": 3.0, "type": "hold", "min": 8, "max": 10, "text": "PUSH THE WALL  (8-10)", "reward": 180},
			{"t": 15.0, "duration": 2.2, "type": "hit11", "min": 11, "max": 11, "text": "CRANK IT TO 11!", "reward": 360},
			{"t": 20.0, "duration": 3.2, "type": "cool", "min": 0, "max": 4, "text": "VENT THE HEAT  (0-4)", "reward": 150},
			{"t": 27.0, "duration": 3.5, "type": "hold", "min": 6, "max": 8, "text": "KEEP THEM MOVING  (6-8)", "reward": 160},
			{"t": 34.0, "duration": 3.0, "type": "hold", "min": 9, "max": 10, "text": "CHORUS IMPACT  (9-10)", "reward": 200},
			{"t": 40.0, "duration": 2.0, "type": "hit11", "min": 11, "max": 11, "text": "MEGA DROP!  11 NOW!", "reward": 420},
			{"t": 45.0, "duration": 3.5, "type": "cool", "min": 0, "max": 5, "text": "DON'T MELT  (0-5)", "reward": 160},
			{"t": 53.0, "duration": 3.0, "type": "hold", "min": 7, "max": 9, "text": "SECOND WIND  (7-9)", "reward": 170},
			{"t": 60.0, "duration": 2.6, "type": "hold", "min": 9, "max": 10, "text": "FINAL BUILD  (9-10)", "reward": 210},
			{"t": 66.0, "duration": 2.0, "type": "hit11", "min": 11, "max": 11, "text": "LAST SOLO!  11!", "reward": 450},
			{"t": 72.0, "duration": 3.5, "type": "cool", "min": 0, "max": 4, "text": "COOL THE RIG  (0-4)", "reward": 160},
			{"t": 80.0, "duration": 5.0, "type": "hold", "min": 6, "max": 9, "text": "BRING IT HOME  (6-9)", "reward": 220}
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

func apply_career_reward(won: bool, score: int, best_combo: int) -> Dictionary:
	var payout: Dictionary = calculate_show_payout(won, score, best_combo)
	money += int(payout["net"])
	if won and current_gig_index == unlocked_gigs - 1 and unlocked_gigs < songs.size():
		unlocked_gigs += 1
		current_gig_index = unlocked_gigs - 1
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
	return true
