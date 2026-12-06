extends Control

@onready var music: AudioStreamPlayer = %Music
@onready var crowd_player: AudioStreamPlayer = %Crowd
@onready var alarm_player: AudioStreamPlayer = %Alarm
@onready var visualizer: ShowVisualizer = %Visualizer
@onready var background_fx: BackgroundFX = %BackgroundFX
@onready var knob: AmpKnob = %Knob
@onready var hype_label: Label = %HypeLabel
@onready var heat_label: Label = %HeatLabel
@onready var hype_bar: ProgressBar = %HypeBar
@onready var heat_bar: ProgressBar = %HeatBar
@onready var score_label: Label = %ScoreLabel
@onready var combo_label: Label = %ComboLabel
@onready var status_label: Label = %StatusLabel
@onready var prompt_label: Label = %PromptLabel
@onready var prompt_time_bar: ProgressBar = %PromptTimeBar
@onready var song_progress: ProgressBar = %SongProgress
@onready var time_label: Label = %TimeLabel
@onready var song_label: Label = %SongLabel
@onready var status_title: Label = %StatusTitle
@onready var prompt_title: Label = %PromptTitle
@onready var tip_label: Label = %Tip
@onready var restart_button: Button = %RestartButton
@onready var menu_button: Button = %MenuButton
@onready var message_panel: Panel = %MessagePanel
@onready var message_title: Label = %MessageTitle
@onready var message_body: Label = %MessageBody
@onready var wallet_label: Label = %WalletLabel
@onready var gig_label: Label = %GigLabel
@onready var overdrive_banner: Label = %OverdriveBanner
@onready var glitch_rect: ColorRect = %GlitchRect
@onready var camera: Camera2D = %Camera2D
@onready var sparkles: GPUParticles2D = %Sparkles

var spectrum: AudioEffectSpectrumAnalyzerInstance = null
var playback: AudioStreamGeneratorPlayback = null
var sample_rate: float = 44100.0
var phase: float = 0.0
var song_length: float = 75.0
var elapsed: float = 0.0
var running: bool = false
var finished: bool = false
var score: int = 0
var combo: int = 0
var best_combo: int = 0
var hype: float = 70.0
var heat: float = 8.0
var level: int = 5
var smooth_level: float = 5.0
var overdrive_amount: float = 0.0
var shake_amount: float = 0.0
var current_prompt_index: int = -1
var prompt_hold: float = 0.0
var prompt_scored: bool = false
var crowd_phase: float = 0.0
var alarm_phase: float = 0.0
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var space_pushed: bool = false
var level_before_space: int = 5
var game_state: String = "playing" # playing, finished
var sandbox_mode: bool = false

# Active song state
var current_song: Dictionary = {}
var events: Array[Dictionary] = []
var current_bpm: float = 120.0
var current_base_note: float = 55.0
var current_pattern: Array[int] = [0, 0, 7, 0, 5, 0, 7, 12]

func _ready() -> void:
	rng.randomize()
	spectrum = _find_spectrum_instance()
	_setup_audio_streams()
	knob.level_changed.connect(_on_level_changed)
	restart_button.pressed.connect(_on_restart_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	_apply_level_to_audio()
	_update_ui()
	_start_show()
	set_process(true)

func _find_spectrum_instance() -> AudioEffectSpectrumAnalyzerInstance:
	var bus: int = AudioServer.get_bus_index("Music")
	for i: int in range(AudioServer.get_bus_effect_count(bus)):
		var inst: AudioEffectInstance = AudioServer.get_bus_effect_instance(bus, i)
		if inst is AudioEffectSpectrumAnalyzerInstance:
			return inst as AudioEffectSpectrumAnalyzerInstance
	return null

func _setup_audio_streams() -> void:
	var music_stream: AudioStreamGenerator = AudioStreamGenerator.new()
	music_stream.mix_rate = sample_rate
	music_stream.buffer_length = 0.5
	music.stream = music_stream
	music.bus = &"Music"
	music.play()
	playback = music.get_stream_playback() as AudioStreamGeneratorPlayback

	var crowd_stream: AudioStreamGenerator = AudioStreamGenerator.new()
	crowd_stream.mix_rate = sample_rate
	crowd_stream.buffer_length = 0.4
	crowd_player.stream = crowd_stream
	crowd_player.bus = &"Master"
	crowd_player.volume_db = -18.0
	crowd_player.play()

	var alarm_stream: AudioStreamGenerator = AudioStreamGenerator.new()
	alarm_stream.mix_rate = sample_rate
	alarm_stream.buffer_length = 0.2
	alarm_player.stream = alarm_stream
	alarm_player.bus = &"Master"
	alarm_player.volume_db = -24.0
	alarm_player.play()

func _load_song() -> void:
	var gs: GameStateData = get_node_or_null("/root/GameState") as GameStateData
	var idx: int = 0
	if gs != null:
		idx = int(gs.current_gig_index)
		current_song = gs.get_song(idx)
	else:
		# fallback
		current_song = {"name":"Garage Warmup","venue":"The Rusty Plug","bpm":112.0,"length":60.0,"base_note":55.0,"pattern":[0,0,7,0,5,0,7,12],"events":[]}
	song_length = float(current_song.get("length", 60.0))
	current_bpm = float(current_song.get("bpm", 120.0))
	current_base_note = float(current_song.get("base_note", 55.0))
	current_pattern.clear()
	var p: Array = current_song.get("pattern", [0,0,7,0,5,0,7,12])
	for v: Variant in p:
		current_pattern.append(int(v))
	events.clear()
	var evs: Array = current_song.get("events", [])
	for ev: Variant in evs:
		events.append((ev as Dictionary).duplicate(true))

func _get_upgrades() -> Dictionary:
	var gs: GameStateData = get_node_or_null("/root/GameState") as GameStateData
	if gs != null:
		return gs.upgrades
	return {"cooling":0, "crowd":0, "payout":0}

func _start_show() -> void:
	var gs: GameStateData = get_node_or_null("/root/GameState") as GameStateData
	sandbox_mode = gs != null and gs.sandbox_mode
	_load_song()
	elapsed = 0.0
	score = 0
	combo = 0
	best_combo = 0
	hype = 72.0
	heat = 8.0
	level = 5
	smooth_level = 5.0
	shake_amount = 0.0
	overdrive_amount = 0.0
	space_pushed = false
	level_before_space = 5
	knob.set_value(level)
	current_prompt_index = -1
	prompt_hold = 0.0
	prompt_scored = false
	running = true
	finished = false
	game_state = "playing"
	message_panel.visible = false

	if sandbox_mode:
		status_label.text = "SANDBOX"
		song_label.text = "SANDBOX: %s" % str(current_song.get("name", "FREE PLAY")).to_upper()
		hype_label.visible = false
		heat_label.visible = false
		hype_bar.visible = false
		heat_bar.visible = false
		prompt_title.visible = false
		prompt_label.visible = true
		prompt_label.text = "Free play. No hype, no heat, no fail. Just crank it."
		prompt_time_bar.visible = false
		tip_label.text = "SANDBOX MODE
Drag knob or 0-9, - = 10, = = 11
SPACE = hold 11 burst
Esc = menu  |  R = restart"
		score_label.visible = false
		combo_label.visible = false
		song_progress.visible = false
		time_label.visible = false
	else:
		status_label.text = "LIVE"
		song_label.text = "SET: %s" % str(current_song.get("name", "SHOW")).to_upper()
		hype_label.visible = true
		heat_label.visible = true
		hype_bar.visible = true
		heat_bar.visible = true
		prompt_title.visible = true
		prompt_label.visible = true
		prompt_time_bar.visible = true
		tip_label.text = "Drag the knob or press 0-9 / - / =
SPACE = hold 11 burst
Hit prompts for points"
		score_label.visible = true
		combo_label.visible = true
		song_progress.visible = true
		time_label.visible = true
	_apply_level_to_audio()

func _on_restart_pressed() -> void:
	_start_show()

func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func _on_level_changed(v: int) -> void:
	level = clampi(v, 0, 11)
	_apply_level_to_audio()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			_on_menu_pressed()
			return
		if event.keycode == KEY_R:
			_start_show()
			return
		if event.keycode == KEY_SPACE:
			if not running:
				return
			if not space_pushed:
				space_pushed = true
				level_before_space = level
				_on_level_changed(11)
				knob.set_value(level)
			return
		if event.keycode >= KEY_0 and event.keycode <= KEY_9:
			if not running:
				return
			space_pushed = false
			_on_level_changed(event.keycode - KEY_0)
			knob.set_value(level)
		elif event.keycode == KEY_MINUS:
			if not running:
				return
			space_pushed = false
			_on_level_changed(10)
			knob.set_value(level)
		elif event.keycode == KEY_EQUAL:
			if not running:
				return
			space_pushed = false
			_on_level_changed(11)
			knob.set_value(level)
	elif event is InputEventKey and not event.pressed:
		if event.keycode == KEY_SPACE and space_pushed:
			space_pushed = false
			if running:
				_on_level_changed(level_before_space)
				knob.set_value(level)

func _process(delta: float) -> void:
	smooth_level = lerpf(smooth_level, float(level), delta * 8.0)
	overdrive_amount = move_toward(overdrive_amount, 1.0 if level == 11 else 0.0, delta * (3.0 if level == 11 else 2.0))
	_fill_audio_buffers()

	if running:
		elapsed += delta
		if sandbox_mode:
			_update_sandbox(delta)
		else:
			_update_gameplay(delta)
			if elapsed >= song_length and running:
				_win()

	_update_visuals(delta)
	_update_ui()

func _update_sandbox(_delta: float) -> void:
	# No hype/heat/prompts/fail state. Just let the player play with sound + visuals.
	hype = 72.0
	heat = 8.0
	prompt_label.text = "Free play. No hype, no heat, no fail. Just crank it."

func _update_gameplay(delta: float) -> void:
	# base dynamics
	var target_hype_change: float = 0.0
	var heat_change: float = 0.0
	var upgrades: Dictionary = _get_upgrades()
	var cooling: float = float(int(upgrades.get("cooling", 0)))
	var crowd: float = float(int(upgrades.get("crowd", 0)))
	if level <= 2:
		target_hype_change = -6.0 + crowd * 0.4
		heat_change = -8.0 - cooling * 0.6
	elif level <= 4:
		target_hype_change = -2.0 + crowd * 0.35
		heat_change = -6.0 - cooling * 0.5
	elif level <= 7:
		target_hype_change = 2.5 + crowd * 0.35
		heat_change = -2.5 - cooling * 0.35
	elif level <= 8:
		target_hype_change = 4.0 + crowd * 0.45
		heat_change = 0.8 - cooling * 0.25
	elif level <= 10:
		target_hype_change = 5.5 + crowd * 0.55
		heat_change = 3.5 - cooling * 0.25
	else:
		target_hype_change = 8.0 + crowd * 0.6
		heat_change = maxf(9.0, 18.0 - cooling * 1.8)

	# prompt logic
	var prompt: Dictionary = _current_prompt()
	if prompt.is_empty():
		prompt_hold = 0.0
		prompt_scored = false
		prompt_label.text = "Feel the room. Wait for the moment..."
		prompt_time_bar.value = 0.0
	else:
		var min_v: int = int(prompt["min"])
		var max_v: int = int(prompt["max"])
		var in_zone: bool = level >= min_v and level <= max_v
		var p_elapsed: float = elapsed - float(prompt["t"])
		var p_dur: float = float(prompt["duration"])
		prompt_time_bar.max_value = p_dur
		prompt_time_bar.value = clampf(p_elapsed, 0.0, p_dur)
		prompt_label.text = str(prompt["text"])
		if in_zone:
			prompt_hold += delta
			target_hype_change += 8.0
			var prompt_type: String = str(prompt["type"])
			if prompt_type == "hit11":
				heat_change += 8.0 # risky but rewarding
				score += int(120 * delta)
				shake_amount = maxf(shake_amount, 8.0)
			else:
				score += int(60 * delta)
			if not prompt_scored and prompt_hold >= minf(1.2, p_dur * 0.6):
				prompt_scored = true
				combo += 1
				best_combo = maxi(best_combo, combo)
				var reward: int = int(prompt["reward"])
				var combo_mult: int = 1 + int(floor(float(combo) / 3.0))
				score += reward * combo_mult
				status_label.text = "NAILED IT!"
		else:
			# mild penalty for missing the moment
			if p_elapsed > 0.4:
				target_hype_change -= 2.0
			if prompt_scored:
				pass
			# miss if we're past window and never scored
		# when window ends without score, break combo
		if p_elapsed >= p_dur and not prompt_scored:
			combo = 0
			status_label.text = "MISS"
			hype -= 6.0
			# mark as handled by advancing index logic below

	# advance prompt index
	_advance_prompt_index()

	# heat/hype integrate
	hype = clampf(hype + target_hype_change * delta, 0.0, 100.0)
	heat = clampf(heat + heat_change * delta, 0.0, 100.0)

	# passive score for staying alive
	score += int((2 + level * 0.3) * delta * 10.0)
	if level == 11 and hype > 40:
		score += int(25 * delta)

	# danger effects
	if heat > 100.0:
		heat = 100.0
	if heat >= 100.0:
		_lose("AMP OVERLOAD", "You pushed the rig past its limit. The stack blew mid-show.")
		return
	if hype <= 0.0:
		_lose("CROWD LEFT", "The room went cold. The crowd wandered off to a quieter gig.")
		return

func _current_prompt() -> Dictionary:
	if current_prompt_index < 0 or current_prompt_index >= events.size():
		# pick next event whose window contains or is near elapsed
		for i: int in range(events.size()):
			var e: Dictionary = events[i]
			var t0: float = float(e["t"])
			var t1: float = t0 + float(e["duration"])
			if elapsed >= t0 and elapsed <= t1:
				current_prompt_index = i
				prompt_hold = 0.0
				prompt_scored = false
				return e
		return {}
	var e: Dictionary = events[current_prompt_index]
	var t0: float = float(e["t"])
	var t1: float = t0 + float(e["duration"])
	if elapsed >= t0 and elapsed <= t1:
		return e
	return {}

func _advance_prompt_index() -> void:
	if current_prompt_index >= 0 and current_prompt_index < events.size():
		var e: Dictionary = events[current_prompt_index]
		var t1: float = float(e["t"]) + float(e["duration"])
		if elapsed > t1:
			if not prompt_scored:
				combo = 0
			current_prompt_index = -1
			prompt_hold = 0.0
			prompt_scored = false
	else:
		# ensure future prompts can trigger
		for i: int in range(events.size()):
			var e: Dictionary = events[i]
			var t0: float = float(e["t"])
			var t1: float = t0 + float(e["duration"])
			if elapsed >= t0 and elapsed <= t1:
				current_prompt_index = i
				prompt_hold = 0.0
				prompt_scored = false
				break

func _win() -> void:
	running = false
	finished = true
	game_state = "finished"
	var gs: GameStateData = get_node_or_null("/root/GameState") as GameStateData
	var payout: Dictionary = {"gross":0,"tax":0,"net":0,"performance":0,"upgrade_bonus":0}
	if gs != null:
		payout = gs.apply_career_reward(true, score, best_combo)
	message_panel.visible = true
	message_title.text = "SHOW COMPLETE"
	var rank: String = _rank_for_score(score, hype)
	var song_name: String = str(current_song.get("name", "Gig"))
	var venue: String = str(current_song.get("venue", "Venue"))
	var wallet: int = 0
	if gs != null:
		wallet = int(gs.money)
	message_body.text = "You survived %s at %s!\n\nScore: %d\nBest combo: x%d\nCrowd energy: %d%%\nRank: %s\n\nPayout: $%d\nTax: -$%d\nPerformance bonus: +$%d\nGear bonus: +$%d\nNet earned: +$%d\nWallet: $%d\n\n%s" % [song_name, venue, score, best_combo, int(hype), rank, int(payout.get("gross",0)), int(payout.get("tax",0)), int(payout.get("performance",0)), int(payout.get("upgrade_bonus",0)), int(payout.get("net",0)), wallet, _unlock_text()]
	restart_button.text = "PLAY AGAIN"
	restart_button.visible = true
	menu_button.visible = true
	wallet_label.visible = true
	wallet_label.text = "Wallet: $%d" % wallet
	gig_label.visible = true
	gig_label.text = "Last gig: %s | Net +$%d" % [song_name, int(payout.get("net",0))]
	status_label.text = "VICTORY"

func _lose(title: String, body: String) -> void:
	running = false
	finished = true
	game_state = "finished"
	var gs: GameStateData = get_node_or_null("/root/GameState") as GameStateData
	var payout: Dictionary = {"gross":0,"tax":0,"net":0,"performance":0,"upgrade_bonus":0}
	if gs != null:
		payout = gs.apply_career_reward(false, score, best_combo)
	var song_name: String = str(current_song.get("name", "Gig"))
	var venue: String = str(current_song.get("venue", "Venue"))
	var wallet: int = 0
	if gs != null:
		wallet = int(gs.money)
	message_panel.visible = true
	message_title.text = title
	message_body.text = "%s\n\nGig: %s @ %s\nScore: %d\nBest combo: x%d\nSurvived: %.1fs\n\nPayout (reduced): $%d\nTax: -$%d\nNet earned: +$%d\nWallet: $%d\n\nTip: Watch the LIVE PROMPT and don't sit on 11 for too long." % [body, song_name, venue, score, best_combo, elapsed, int(payout.get("gross",0)), int(payout.get("tax",0)), int(payout.get("net",0)), wallet]
	restart_button.visible = true
	restart_button.text = "TRY AGAIN"
	menu_button.visible = true
	wallet_label.visible = true
	wallet_label.text = "Wallet: $%d" % wallet
	gig_label.visible = true
	gig_label.text = "Last gig: %s | Net +$%d" % [song_name, int(payout.get("net",0))]
	status_label.text = "FAILED"
	shake_amount = 18.0

func _unlock_text() -> String:
	var gs: GameStateData = get_node_or_null("/root/GameState") as GameStateData
	if gs == null:
		return ""
	if int(gs.unlocked_gigs) >= gs.songs.size():
		return "All gigs unlocked. Keep playing for cash and high scores."
	return "Unlocked gigs: %d/%d. Next venue is ready when you are." % [int(gs.unlocked_gigs), gs.songs.size()]

func _rank_for_score(s: int, h: float) -> String:
	if s > 18000 and h > 60:
		return "LEGENDARY 11"
	if s > 13000:
		return "HEADLINER"
	if s > 8000:
		return "SOLID SET"
	return "WARM-UP"

func _apply_level_to_audio() -> void:
	var bus: int = AudioServer.get_bus_index("Music")
	# Bus layout: 0=spectrum analyzer, 1=distortion, 2=compressor, 3=amplify
	var dist_enabled: bool = level >= 10
	AudioServer.set_bus_effect_enabled(bus, 1, dist_enabled)
	AudioServer.set_bus_effect_enabled(bus, 2, level >= 9)
	var amp: AudioEffect = AudioServer.get_bus_effect(bus, 3)
	if amp is AudioEffectAmplify:
		# map 0..11 to -18..+6 dB, with 11 slightly hotter
		var db: float = lerpf(-18.0, 3.5, float(level) / 10.0)
		if level == 11:
			db = 6.5
		amp.volume_db = db
	var dist: AudioEffect = AudioServer.get_bus_effect(bus, 1)
	if dist is AudioEffectDistortion:
		dist.drive = 0.35 + (float(clampi(level - 8, 0, 3)) / 3.0) * 0.55
		dist.pre_gain = lerpf(0.0, 10.0, clampf((float(level) - 7.0) / 4.0, 0.0, 1.0))

func _update_visuals(delta: float) -> void:
	var energy: float = _get_energy()
	var spec: Array = _get_spectrum_bins(96)
	visualizer.set_audio_state(energy, overdrive_amount, elapsed * 0.02, spec)
	background_fx.set_state(0.3 + energy * 0.8, overdrive_amount)

	# camera shake
	var target_shake: float = 0.0
	if level == 11:
		target_shake = 6.0 + energy * 8.0
	elif level >= 9:
		target_shake = 1.5 + energy * 2.0
	if heat > 80.0:
		target_shake += (heat - 80.0) * 0.2
	shake_amount = lerpf(shake_amount, target_shake, delta * 4.0)
	if shake_amount > 0.1:
		camera.offset = Vector2(rng.randf_range(-shake_amount, shake_amount), rng.randf_range(-shake_amount, shake_amount))
	else:
		camera.offset = Vector2.ZERO

	# glitch
	var mat: ShaderMaterial = glitch_rect.material as ShaderMaterial
	if mat:
		mat.set_shader_parameter("intensity", clampf(overdrive_amount * 0.85 + maxf(0.0, (heat - 75.0) / 25.0) * 0.5, 0.0, 1.0))

	# overdrive banner
	overdrive_banner.visible = level == 11
	overdrive_banner.modulate.a = 0.6 + (sin(elapsed * 18.0) * 0.5 + 0.5) * 0.4 if level == 11 else 0.0
	overdrive_banner.scale = Vector2.ONE * (1.0 + (sin(elapsed * 10.0) * 0.5 + 0.5) * 0.06)

	# particles
	sparkles.emitting = level >= 9 or heat > 70.0
	sparkles.amount_ratio = clampf((float(level) - 7.0) / 4.0 + (heat - 60.0) / 80.0, 0.0, 1.0)
	sparkles.modulate = Color(1.0, 0.4, 0.5, 0.9) if level == 11 else Color(0.4, 0.95, 1.0, 0.8)

	# world color tint / zoom punch
	var punch: float = 1.0 + overdrive_amount * 0.02 + energy * 0.01
	camera.zoom = Vector2(punch, punch)

func _get_energy() -> float:
	if spectrum == null:
		return clampf(smooth_level / 11.0, 0.0, 1.0)
	var low: float = spectrum.get_magnitude_for_frequency_range(20.0, 250.0).length()
	var mid: float = spectrum.get_magnitude_for_frequency_range(250.0, 2000.0).length()
	var high: float = spectrum.get_magnitude_for_frequency_range(2000.0, 8000.0).length()
	var e: float = (low * 2.5 + mid * 1.5 + high * 0.8)
	return clampf(e * 6.0, 0.0, 1.0)

func _get_spectrum_bins(count: int) -> Array:
	var bins: Array[float] = []
	bins.resize(count)
	if spectrum == null:
		for i: int in range(count):
			var v: float = 0.15 + 0.25 * sin(elapsed * 2.0 + i * 0.2) + smooth_level / 30.0
			bins[i] = clampf(v, 0.0, 1.0)
		return bins
	for i: int in range(count):
		var f0: float = lerpf(30.0, 9000.0, float(i) / float(count))
		var f1: float = lerpf(30.0, 9000.0, float(i + 1) / float(count))
		var m: float = spectrum.get_magnitude_for_frequency_range(f0, f1).length()
		bins[i] = clampf(m * 10.0, 0.0, 1.0)
	return bins

func _update_ui() -> void:
	hype_bar.value = hype
	heat_bar.value = heat
	score_label.text = "SCORE %06d" % score
	combo_label.text = "COMBO x%d" % combo
	song_progress.max_value = song_length
	song_progress.value = clampf(elapsed, 0.0, song_length)
	var remain: int = maxi(0, int(ceil(song_length - elapsed)))
	time_label.text = "%d:%02d" % [int(remain / 60), remain % 60]

	# bar colors by danger
	var heat_style: StyleBoxFlat = heat_bar.get_theme_stylebox("fill") as StyleBoxFlat
	if heat_style != null:
		if heat > 80.0:
			heat_style.bg_color = Color(1.0, 0.2, 0.2, 0.95)
		elif heat > 55.0:
			heat_style.bg_color = Color(1.0, 0.55, 0.15, 0.95)
		else:
			heat_style.bg_color = Color(0.2, 0.9, 1.0, 0.9)

	if sandbox_mode:
		status_label.text = "SANDBOX %d/11" % level
		overdrive_banner.visible = (level == 11)
		return

	if not running and not finished:
		status_label.text = "READY"
	elif running:
		if level == 11:
			status_label.text = "OVERDRIVE!"
		elif heat > 80.0:
			status_label.text = "DANGER"
		elif combo >= 3:
			status_label.text = "ON FIRE"
		else:
			status_label.text = "LIVE"

func _fill_audio_buffers() -> void:
	# music
	_fill_music_buffer()
	_fill_crowd_buffer()
	_fill_alarm_buffer()

func _fill_music_buffer() -> void:
	if playback == null:
		return
	var frames: int = int(playback.get_frames_available())
	if frames <= 0:
		return
	var base_freq: float = current_base_note
	var beat: float = current_bpm
	var sec_per_beat: float = 60.0 / maxf(beat, 1.0)
	var t0: float = elapsed
	for i: int in range(frames):
		var t_audio: float = t0 + float(i) / sample_rate
		# procedural song (different per gig)
		var step_count: int = maxi(1, current_pattern.size())
		var step_idx: int = int(floor(t_audio / (sec_per_beat / 2.0))) % step_count
		var note: float = base_freq
		note = base_freq * pow(2.0, float(current_pattern[step_idx]) / 12.0)
		var bass: float = sin(phase * TAU) * 0.55
		bass += sin(phase * 2.0 * TAU) * 0.18
		var kick: float = 0.0
		var beat_pos: float = fmod(t_audio, sec_per_beat)
		if beat_pos < 0.08:
			kick = sin(beat_pos * 90.0) * exp(-beat_pos * 30.0) * 0.9
		var hat: float = 0.0
		var hat_pos: float = fmod(t_audio + sec_per_beat * 0.5, sec_per_beat)
		if hat_pos < 0.02:
			hat = (rng.randf() * 2.0 - 1.0) * exp(-hat_pos * 120.0) * 0.15
		var lead: float = sin((phase * 2.0) * TAU) * 0.12
		lead += sin((phase * 3.01) * TAU) * 0.06 * (0.3 + smooth_level / 16.0)
		var melody: float = sin((phase * 4.0) * TAU) * 0.03 * (0.2 + smooth_level / 12.0)
		var drive: float = clampf((smooth_level - 8.0) / 3.0, 0.0, 1.0)
		var sample: float = (bass * 0.7 + kick + hat + lead + melody) * (0.25 + smooth_level * 0.05)
		if drive > 0.0:
			sample = tanh(sample * (1.0 + drive * 4.0)) * (0.9 + drive * 0.3)
		sample = clampf(sample, -0.95, 0.95)
		playback.push_frame(Vector2(sample, sample))
		phase = fmod(phase + note / sample_rate, 1.0)

func _fill_crowd_buffer() -> void:
	var pb: AudioStreamGeneratorPlayback = crowd_player.get_stream_playback() as AudioStreamGeneratorPlayback
	if pb == null:
		return
	var frames : int = pb.get_frames_available()
	var hype_factor: float = 0.65 if sandbox_mode else (hype / 100.0)
	var vol: float = clampf(hype_factor * 0.18 + (smooth_level / 11.0) * 0.06, 0.0, 0.25)
	for i: int in range(frames):
		crowd_phase += 1.0 / sample_rate
		var n: float = (rng.randf() * 2.0 - 1.0) * vol
		var murmur: float = sin(crowd_phase * 120.0 * TAU) * vol * 0.1
		pb.push_frame(Vector2(n + murmur, n - murmur))

func _fill_alarm_buffer() -> void:
	var pb: AudioStreamGeneratorPlayback = alarm_player.get_stream_playback() as AudioStreamGeneratorPlayback
	if pb == null:
		return
	var frames : int = pb.get_frames_available()
	var danger: float = 0.0 if sandbox_mode else clampf((heat - 70.0) / 30.0, 0.0, 1.0)
	for i: int in range(frames):
		alarm_phase += 1.0 / sample_rate
		var s: float = 0.0
		if danger > 0.0:
			var freq: float = 440.0 + 220.0 * sin(alarm_phase * 2.0)
			s = signf(sin(alarm_phase * freq * TAU)) * 0.05 * danger
		pb.push_frame(Vector2(s, s))
