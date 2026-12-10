extends Control

@onready var wallet_label: Label = %WalletLabel
@onready var gig_label: Label = %GigLabel
@onready var gear_label: Label = %GearLabel
@onready var gig_page_label: Label = %GigPageLabel
@onready var play_button: Button = %PlayButton
@onready var sandbox_button: Button = %SandboxButton
@onready var shop_button: Button = %ShopButton
@onready var music_button: Button = %MusicButton
@onready var howto_button: Button = %HowToButton
@onready var reset_button: Button = %ResetButton
@onready var quit_button: Button = %QuitButton
@onready var prev_gig_button: Button = %PrevGigButton
@onready var next_gig_button: Button = %NextGigButton

@onready var shop_panel: Panel = %ShopPanel
@onready var shop_title: Label = %ShopTitle
@onready var shop_body: Label = %ShopBody
@onready var shop_page: Label = %ShopPage
@onready var shop_prev: Button = %ShopPrev
@onready var shop_next: Button = %ShopNext
@onready var buy_button: Button = %BuyButton
@onready var shop_back_button: Button = %ShopBackButton

@onready var tutorial_panel: Panel = %TutorialPanel
@onready var tutorial_title: Label = %TutorialTitle
@onready var tutorial_body: Label = %TutorialBody
@onready var tutorial_page_label: Label = %TutorialPageLabel
@onready var tut_prev: Button = %TutPrev
@onready var tut_next: Button = %TutNext
@onready var tut_play: Button = %TutPlay
@onready var tut_back: Button = %TutBack

@onready var music_panel: Panel = %MusicPanel
@onready var music_track_label: Label = %MusicTrackLabel
@onready var music_info_label: Label = %MusicInfoLabel
@onready var music_status_label: Label = %MusicStatusLabel
@onready var music_progress: ProgressBar = %MusicProgress
@onready var music_prev: Button = %MusicPrev
@onready var music_play_stop: Button = %MusicPlayStop
@onready var music_next: Button = %MusicNext
@onready var music_back: Button = %MusicBack
@onready var music_player: AudioStreamPlayer = %MusicPlayer

var selected_shop_item: int = 0
var tutorial_page: int = 0
var selected_music_index: int = 0
var music_playing: bool = false
var music_playback: AudioStreamGeneratorPlayback = null
var music_phase: float = 0.0
var music_elapsed: float = 0.0
var music_sample_rate: float = 44100.0
var reset_confirm_armed: bool = false

var tutorial_pages: Array[Dictionary] = [
	{
		"title": "1. YOUR JOB",
		"body": "You are the DJ/engineer at the loudest concert on Earth.\n\nYour goal: survive the full set.\n\nKeep the CROWD HYPE up and keep the AMP HEAT down.\nIf hype hits 0% the crowd leaves.\nIf heat hits 100% the rig blows up."
	},
	{
		"title": "2. THE DJ BOOTH",
		"body": "On the right you have a full mixer:\n\n- BASS / MID / HIGH / MASTER faders (0-11)\n- DRIVE knob (0-11) for crunchy overdrive\n- DROP and ECHO buttons (toggle FX)\n\nDrag faders up/down, twist the DRIVE knob, and click buttons.\nShortcuts: 0-9/-/= set MASTER, Q toggles DROP, E toggles ECHO."
	},
	{
		"title": "3. LIVE PROMPTS",
		"body": "During the show, prompts appear on the left panel.\n\nExamples:\n- BASS GROOVE (4-7)          -> set BASS in that range\n- CRANK DRIVE TO 11!         -> twist DRIVE to 11\n- HIT THE DROP BUTTON!       -> toggle DROP on\n- BASS + DROP combo          -> do both at once\n\nThe asked control is highlighted with TARGET.\nMatch it until the yellow bar fills.\nNailing prompts gives points and builds COMBO."
	},
	{
		"title": "4. RISK & REWARD",
		"body": "11 is powerful, but dangerous.\n\nSometimes the prompt will demand DRIVE to 11, sometimes MASTER to 11.\nUse 11 in short bursts, then pull it back to cool off.\n\nPushing multiple channels to 11 makes the crowd go wild...\n...but heat rises FAST.\n\nWatch both meters:\n- Pink bar = CROWD HYPE (keep it high)\n- Blue/red bar = AMP HEAT (keep it low)"
	},
	{
		"title": "5. CAREER, MUSIC, SAVE",
		"body": "Play gigs to earn money. Each gig pays out after a small tax.\n\nSHOP upgrades:\n- Cooling Fan: heat builds slower\n- Crowd Monitor: hype is easier to maintain\n- Booking Agent: better payouts\n\nMUSIC lets you preview tracks.\nProgress is auto-saved (money, unlocks, upgrades, best results).\nUse RESET PROGRESS on the main menu if you want a fresh start."
	}
]

func _ready() -> void:
	play_button.pressed.connect(_on_play_pressed)
	sandbox_button.pressed.connect(_on_sandbox_pressed)
	shop_button.pressed.connect(_on_shop_pressed)
	music_button.pressed.connect(_on_music_pressed)
	howto_button.pressed.connect(_on_howto_pressed)
	reset_button.pressed.connect(_on_reset_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	prev_gig_button.pressed.connect(func() -> void: _change_gig(-1))
	next_gig_button.pressed.connect(func() -> void: _change_gig(1))

	shop_prev.pressed.connect(func() -> void: _change_shop(-1))
	shop_next.pressed.connect(func() -> void: _change_shop(1))
	buy_button.pressed.connect(_on_buy_pressed)
	shop_back_button.pressed.connect(_show_main)

	tut_prev.pressed.connect(func() -> void: _change_tutorial(-1))
	tut_next.pressed.connect(func() -> void: _change_tutorial(1))
	tut_play.pressed.connect(_on_play_pressed)
	tut_back.pressed.connect(_show_main)

	music_prev.pressed.connect(func() -> void: _change_music(-1))
	music_next.pressed.connect(func() -> void: _change_music(1))
	music_play_stop.pressed.connect(_toggle_music_play)
	music_back.pressed.connect(_show_main)

	_setup_music_player()
	_show_main()
	_refresh()
	set_process(true)

func _show_main() -> void:
	shop_panel.visible = false
	tutorial_panel.visible = false
	music_panel.visible = false
	reset_confirm_armed = false
	if reset_button:
		reset_button.text = "RESET PROGRESS"
	_stop_music()
	_refresh()

func _refresh() -> void:
	var song: Dictionary = GameState.get_selected_song()
	var song_name: String = str(song.get("name", ""))
	var est_net: int = GameState.song_payout_preview(song)
	var locked: bool = GameState.current_gig_index >= GameState.unlocked_gigs
	var best: Dictionary = GameState.best_results.get(song_name, {}) as Dictionary
	var cleared: bool = bool(best.get("won", false))
	var status_text: String = "LOCKED" if locked else ("CLEARED" if cleared else "UNLOCKED")
	var best_line: String = "Best: -"
	if not best.is_empty():
		best_line = "Best: %s  |  Score %d  |  Acc %d%%  |  Goals %d/%d" % [
			str(best.get("rank", "-")),
			int(best.get("score", 0)),
			int(best.get("acc", 0)),
			int(best.get("goals_done", 0)),
			int(best.get("goals_total", song.get("goals", []).size()))
		]
	var goals_text: String = _goals_preview(song, best)
	wallet_label.text = "Wallet: $%d   |   Rep: %d (%s)" % [GameState.money, int(GameState.reputation), GameState.career_title()]
	gig_label.text = "%s\n@ %s  |  [%s]\nLength: %ds  |  Pay: $%d  |  Tax: %d%%  |  Est. net: $%d\n%s\n%s%s" % [
		song_name,
		str(song.get("venue", "")),
		status_text,
		int(song.get("length", 0)),
		int(song.get("payout", 0)),
		int(round(float(song.get("tax", 0.0)) * 100.0)),
		est_net,
		best_line,
		goals_text,
		"\n[LOCKED] Clear the previous gig to unlock." if locked else ""
	]
	var stats: Dictionary = GameState.career_stats
	var win_rate: int = int(round((float(int(stats.get("wins", 0))) / float(maxi(1, int(stats.get("shows", 0))))) * 100.0))
	gear_label.text = "%s\nCareer: %d shows, %d wins (%d%%), best combo x%d\nUnlocked gigs: %d/%d" % [
		GameState.gear_summary(),
		int(stats.get("shows", 0)),
		int(stats.get("wins", 0)),
		win_rate,
		int(stats.get("best_combo", 0)),
		GameState.unlocked_gigs,
		GameState.songs.size()
	]
	gig_page_label.text = "Gig %d/%d" % [GameState.current_gig_index + 1, GameState.songs.size()]
	play_button.text = "PLAY GIG" if not locked else "LOCKED"
	play_button.disabled = locked

func _goals_preview(song: Dictionary, best: Dictionary) -> String:
	var goals: Array = song.get("goals", [])
	if goals.is_empty():
		return "Goals: -"
	var parts: Array[String] = []
	for g: Variant in goals:
		var gd: Dictionary = g as Dictionary
		parts.append("%s (+$%d)" % [str(gd.get("text", "")), int(gd.get("bonus", 0))])
	var joined: String = ""
	for i: int in range(parts.size()):
		if i > 0:
			joined += " | "
		joined += parts[i]
	var line: String = "Goals: " + joined
	if not best.is_empty():
		line += "\nBest goals: %d/%d" % [int(best.get("goals_done", 0)), int(best.get("goals_total", goals.size()))]
	return line

func _change_gig(dir: int) -> void:
	GameState.current_gig_index = clampi(GameState.current_gig_index + dir, 0, GameState.songs.size() - 1)
	_refresh()

func _on_play_pressed() -> void:
	if GameState.current_gig_index >= GameState.unlocked_gigs:
		_refresh()
		return
	GameState.sandbox_mode = false
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _on_sandbox_pressed() -> void:
	GameState.sandbox_mode = true
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _on_shop_pressed() -> void:
	tutorial_panel.visible = false
	shop_panel.visible = true
	_refresh_shop()

func _refresh_shop() -> void:
	selected_shop_item = clampi(selected_shop_item, 0, GameState.shop_items.size() - 1)
	var item: Dictionary = GameState.shop_items[selected_shop_item]
	var id: String = str(item["id"])
	var lvl: int = GameState.upgrade_level(id)
	var max_lvl: int = int(item["max"])
	var cost: int = GameState.upgrade_cost(id)
	var cost_text: String = "MAXED" if cost < 0 else "$%d" % cost
	shop_title.text = "GEAR SHOP"
	shop_body.text = "%s\n\n%s\n\nLevel: %d / %d\nCost: %s\n\n%s" % [str(item["name"]), str(item["desc"]), lvl, max_lvl, cost_text, _shop_hint(id)]
	shop_page.text = "Item %d/%d  |  Wallet: $%d" % [selected_shop_item + 1, GameState.shop_items.size(), GameState.money]
	buy_button.text = "BUY" if cost >= 0 else "MAXED"
	buy_button.disabled = not GameState.can_buy(id)

func _shop_hint(id: String) -> String:
	if id == "cooling":
		return "Effect: amp heat builds slower. Great for safe 11 bursts."
	if id == "crowd":
		return "Effect: crowd hype drops slower and grows faster."
	if id == "payout":
		return "Effect: bigger gig payouts after tax."
	return ""

func _change_shop(dir: int) -> void:
	selected_shop_item = clampi(selected_shop_item + dir, 0, GameState.shop_items.size() - 1)
	_refresh_shop()

func _on_buy_pressed() -> void:
	var item: Dictionary = GameState.shop_items[selected_shop_item]
	GameState.buy_upgrade(str(item["id"]))
	_refresh_shop()
	_refresh()

func _on_howto_pressed() -> void:
	shop_panel.visible = false
	tutorial_panel.visible = true
	tutorial_page = 0
	_refresh_tutorial()

func _refresh_tutorial() -> void:
	tutorial_page = clampi(tutorial_page, 0, tutorial_pages.size() - 1)
	var page: Dictionary = tutorial_pages[tutorial_page]
	tutorial_title.text = str(page["title"])
	tutorial_body.text = str(page["body"])
	tutorial_page_label.text = "%d / %d" % [tutorial_page + 1, tutorial_pages.size()]
	tut_prev.visible = tutorial_page > 0
	tut_next.visible = tutorial_page < tutorial_pages.size() - 1
	tut_play.text = "PLAY GIG" if tutorial_page == tutorial_pages.size() - 1 else "PLAY GIG"

func _change_tutorial(dir: int) -> void:
	tutorial_page = clampi(tutorial_page + dir, 0, tutorial_pages.size() - 1)
	_refresh_tutorial()

func _on_music_pressed() -> void:
	shop_panel.visible = false
	tutorial_panel.visible = false
	music_panel.visible = true
	_refresh_music()

func _refresh_music() -> void:
	var count: int = GameState.songs.size()
	if count <= 0:
		music_track_label.text = "No tracks"
		music_info_label.text = ""
		music_status_label.text = "Stopped"
		music_progress.max_value = 1.0
		music_progress.value = 0.0
		return
	selected_music_index = clampi(selected_music_index, 0, count - 1)
	var song: Dictionary = GameState.songs[selected_music_index]
	var length_s: float = float(song.get("length", 0.0))
	music_track_label.text = "%s" % str(song.get("name", "Track"))
	music_info_label.text = "Venue: %s\nBPM: %d  |  Length: %ds  |  Pattern: %s" % [
		str(song.get("venue", "-")),
		int(song.get("bpm", 120)),
		int(length_s),
		_pattern_preview(song.get("pattern", []))
	]
	music_progress.max_value = maxf(1.0, length_s)
	music_progress.value = clampf(music_elapsed, 0.0, music_progress.max_value)
	var remain: int = maxi(0, int(ceil(length_s - music_elapsed)))
	var status_prefix: String = "Now playing" if music_playing else "Stopped"
	music_status_label.text = "%s  (%d/%d)  -  %d:%02d" % [status_prefix, selected_music_index + 1, count, int(remain / 60), remain % 60]
	music_play_stop.text = "STOP" if music_playing else "PLAY"

func _pattern_preview(pattern: Variant) -> String:
	var arr: Array = pattern if pattern is Array else []
	var parts: Array[String] = []
	for i: int in range(mini(arr.size(), 8)):
		parts.append(str(int(arr[i])))
	var out: String = ""
	for i: int in range(parts.size()):
		if i > 0:
			out += " "
		out += parts[i]
	return out

func _change_music(dir: int) -> void:
	var count: int = GameState.songs.size()
	if count <= 0:
		return
	selected_music_index = wrapi(selected_music_index + dir, 0, count)
	if music_playing:
		_start_music()
	else:
		_refresh_music()

func _setup_music_player() -> void:
	var bus: int = AudioServer.get_bus_index("Music")
	if bus >= 0:
		# Reset effects so menu preview is clean
		if AudioServer.get_bus_effect_count(bus) > 1:
			AudioServer.set_bus_effect_enabled(bus, 1, false)
		if AudioServer.get_bus_effect_count(bus) > 2:
			AudioServer.set_bus_effect_enabled(bus, 2, false)
		if AudioServer.get_bus_effect_count(bus) > 3:
			var amp: AudioEffect = AudioServer.get_bus_effect(bus, 3)
			if amp is AudioEffectAmplify:
				amp.volume_db = 0.0
	var stream: AudioStreamGenerator = AudioStreamGenerator.new()
	stream.mix_rate = music_sample_rate
	stream.buffer_length = 0.4
	music_player.stream = stream
	music_player.volume_db = -6.0

func _toggle_music_play() -> void:
	if music_playing:
		_stop_music()
		_refresh_music()
	else:
		_start_music()

func _start_music() -> void:
	_setup_music_player()
	music_player.play()
	music_playback = music_player.get_stream_playback() as AudioStreamGeneratorPlayback
	music_phase = 0.0
	music_elapsed = 0.0
	music_playing = true
	_refresh_music()

func _stop_music() -> void:
	music_playing = false
	music_playback = null
	if music_player != null:
		music_player.stop()
	music_status_label.text = "Stopped"

func _process(delta: float) -> void:
	if not music_playing:
		return
	_fill_music_preview(delta)

func _fill_music_preview(delta: float) -> void:
	if music_playback == null:
		return
	var frames: int = music_playback.get_frames_available()
	if frames <= 0:
		return
	var song: Dictionary = GameState.songs[selected_music_index]
	var bpm: float = float(song.get("bpm", 120.0))
	var base_note: float = float(song.get("base_note", 55.0))
	var pattern: Array = song.get("pattern", [0, 0, 7, 0, 5, 0, 7, 12])
	var length_s: float = maxf(1.0, float(song.get("length", 60.0)))
	var sec_per_beat: float = 60.0 / maxf(bpm, 1.0)
	for i: int in range(frames):
		var t_audio: float = music_elapsed + float(i) / music_sample_rate
		var step_count: int = maxi(1, pattern.size())
		var step_idx: int = int(floor(t_audio / (sec_per_beat / 2.0))) % step_count
		var note: float = base_note * pow(2.0, float(int(pattern[step_idx])) / 12.0)
		var beat_pos: float = fmod(t_audio, sec_per_beat)
		var sub: float = sin(music_phase * TAU) * 0.45
		var body: float = sin(music_phase * 2.0 * TAU) * 0.15
		var kick: float = 0.0
		if beat_pos < 0.08:
			kick = sin(beat_pos * 90.0) * exp(-beat_pos * 30.0) * 0.6
		var hat_pos: float = fmod(t_audio + sec_per_beat * 0.5, sec_per_beat)
		var hat: float = 0.0
		if hat_pos < 0.02:
			hat = (randf() * 2.0 - 1.0) * exp(-hat_pos * 120.0) * 0.12
		var lead: float = sin(music_phase * 2.0 * TAU) * 0.12 + sin(music_phase * 3.01 * TAU) * 0.05
		var sample: float = (sub + body + kick + hat + lead) * 0.35
		sample = clampf(sample, -0.9, 0.9)
		music_playback.push_frame(Vector2(sample, sample))
		music_phase = fmod(music_phase + note / music_sample_rate, 1.0)
	music_elapsed += float(frames) / music_sample_rate
	if music_elapsed >= length_s:
		music_elapsed = fmod(music_elapsed, length_s)
	# lightweight UI update
	music_progress.max_value = length_s
	music_progress.value = clampf(music_elapsed, 0.0, length_s)
	var remain: int = maxi(0, int(ceil(length_s - music_elapsed)))
	music_status_label.text = "Now playing  (%d/%d)  -  %d:%02d" % [selected_music_index + 1, GameState.songs.size(), int(remain / 60), remain % 60]

func _on_reset_pressed() -> void:
	if not reset_confirm_armed:
		reset_confirm_armed = true
		reset_button.text = "CONFIRM RESET? (CLICK AGAIN)"
		return
	GameState.reset_save()
	reset_confirm_armed = false
	reset_button.text = "RESET PROGRESS"
	_refresh()

func _on_quit_pressed() -> void:
	get_tree().quit()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			if shop_panel.visible or tutorial_panel.visible or music_panel.visible:
				_show_main()
			return
		if event.keycode == KEY_S and not shop_panel.visible and not tutorial_panel.visible and not music_panel.visible:
			_on_shop_pressed()
			return
		if event.keycode == KEY_H and not shop_panel.visible and not tutorial_panel.visible and not music_panel.visible:
			_on_howto_pressed()
			return
		if event.keycode == KEY_M and not shop_panel.visible and not tutorial_panel.visible and not music_panel.visible:
			_on_music_pressed()
			return
		if event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			if music_panel.visible:
				_toggle_music_play()
			elif not shop_panel.visible and not tutorial_panel.visible:
				_on_play_pressed()
			elif tutorial_panel.visible:
				if tutorial_page >= tutorial_pages.size() - 1:
					_on_play_pressed()
				else:
					_change_tutorial(1)
			elif shop_panel.visible:
				_on_buy_pressed()
		if event.keycode == KEY_LEFT:
			if shop_panel.visible:
				_change_shop(-1)
			elif tutorial_panel.visible:
				_change_tutorial(-1)
			elif music_panel.visible:
				_change_music(-1)
			else:
				_change_gig(-1)
		if event.keycode == KEY_RIGHT:
			if shop_panel.visible:
				_change_shop(1)
			elif tutorial_panel.visible:
				_change_tutorial(1)
			elif music_panel.visible:
				_change_music(1)
			else:
				_change_gig(1)
