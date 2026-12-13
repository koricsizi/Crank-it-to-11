extends Control

@onready var music: AudioStreamPlayer = %Music
@onready var crowd_player: AudioStreamPlayer = %Crowd
@onready var alarm_player: AudioStreamPlayer = %Alarm
@onready var visualizer: ShowVisualizer = %Visualizer
@onready var background_fx: BackgroundFX = %BackgroundFX
@onready var knob: AmpKnob = %Knob
@onready var bass_fader: VSliderFader = %BassFader
@onready var mid_fader: VSliderFader = %MidFader
@onready var high_fader: VSliderFader = %HighFader
@onready var master_fader: VSliderFader = %MasterFader
@onready var drop_button: MixerButton = %DropButton
@onready var echo_button: MixerButton = %EchoButton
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
@onready var pause_panel: ColorRect = %PausePanel
@onready var resume_button: Button = %ResumeButton
@onready var restart_pause_button: Button = %RestartPauseButton
@onready var main_menu_pause_button: Button = %MainMenuPauseButton
@onready var message_panel: ColorRect = %MessagePanel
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
var overdrive_amount: float = 0.0
var shake_amount: float = 0.0
var current_prompt_index: int = -1
var prompt_hold: float = 0.0
var prompt_scored: bool = false
var prompt_missed: bool = false
var crowd_phase: float = 0.0
var alarm_phase: float = 0.0
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var game_state: String = "playing"
var sandbox_mode: bool = false
var prompts_total: int = 0
var prompts_hit: int = 0
var seen_prompt_keys: Dictionary = {}
var feedback_flash: float = 0.0
var feedback_color: Color = Color(0.2, 1.0, 0.6, 1.0)
var paused: bool = false

# crowd sfx
var crowd_cheer: float = 0.0
var crowd_chant: float = 0.0
var crowd_boo: float = 0.0
var crowd_shout_timer: float = 0.8
var crowd_shout_env: float = 0.0
var crowd_shout_freq: float = 320.0
var crowd_whistle_env: float = 0.0
var crowd_whistle_freq: float = 1800.0
var crowd_noise_lp: float = 0.0

# mixer state
var control_values: Dictionary = {
	"bass": 5,
	"mid": 5,
	"high": 5,
	"master": 5,
	"drive": 0
}
var button_values: Dictionary = {
	"drop": false,
	"echo": false
}
var smooth_master: float = 5.0
var smooth_drive: float = 0.0

# echo buffer for music
var echo_buffer: Array[float] = []
var echo_index: int = 0
var echo_length: int = 12000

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
	_connect_controls()
	_apply_mix_to_audio()
	_update_ui()
	_start_show()
	set_process(true)

func _connect_controls() -> void:
	bass_fader.value_changed.connect(_on_fader_changed)
	mid_fader.value_changed.connect(_on_fader_changed)
	high_fader.value_changed.connect(_on_fader_changed)
	master_fader.value_changed.connect(_on_fader_changed)
	knob.level_changed.connect(_on_knob_changed)
	drop_button.toggled_state.connect(_on_button_toggled)
	echo_button.toggled_state.connect(_on_button_toggled)
	if restart_button != null:
		restart_button.pressed.connect(_on_restart_pressed)
	if menu_button != null:
		menu_button.pressed.connect(_on_menu_pressed)
	if resume_button != null:
		resume_button.pressed.connect(_set_paused.bind(false))
	if restart_pause_button != null:
		restart_pause_button.pressed.connect(_on_restart_pressed)
	if main_menu_pause_button != null:
		main_menu_pause_button.pressed.connect(_on_menu_pressed)

func _on_fader_changed(control_id: String, value: int) -> void:
	if paused:
		return
	if control_values.has(control_id):
		control_values[control_id] = clampi(value, 0, 11)
		_apply_mix_to_audio()

func _on_knob_changed(value: int) -> void:
	if paused:
		return
	control_values["drive"] = clampi(value, 0, 11)
	_apply_mix_to_audio()

func _on_button_toggled(control_id: String, active: bool) -> void:
	if paused:
		return
	if button_values.has(control_id):
		button_values[control_id] = active
		_apply_mix_to_audio()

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

	echo_buffer.resize(echo_length)
	for i: int in range(echo_length):
		echo_buffer[i] = 0.0
	echo_index = 0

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
		idx = int(gs.sandbox_song_index) if gs.sandbox_mode else int(gs.current_gig_index)
		current_song = gs.get_song(idx)
	else:
		current_song = {"name":"Garage Warmup","venue":"The Rusty Plug","bpm":112.0,"length":60.0,"base_note":55.0,"pattern":[0,0,7,0,5,0,7,12],"events":[]}
	song_length = float(current_song.get("length", 60.0))
	current_bpm = float(current_song.get("bpm", 120.0))
	current_base_note = float(current_song.get("base_note", 55.0))
	current_pattern.clear()
	var p: Array = current_song.get("pattern", [0, 0, 7, 0, 5, 0, 7, 12])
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
	return {"cooling": 0, "crowd": 0, "payout": 0}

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
	shake_amount = 0.0
	overdrive_amount = 0.0
	control_values = {"bass": 5, "mid": 5, "high": 5, "master": 5, "drive": 0}
	button_values = {"drop": false, "echo": false}
	bass_fader.set_value(5)
	mid_fader.set_value(5)
	high_fader.set_value(5)
	master_fader.set_value(5)
	knob.set_value(0)
	drop_button.set_active(false)
	echo_button.set_active(false)
	smooth_master = 5.0
	smooth_drive = 0.0
	current_prompt_index = -1
	prompt_hold = 0.0
	prompt_scored = false
	prompt_missed = false
	prompts_total = 0
	prompts_hit = 0
	seen_prompt_keys.clear()
	feedback_flash = 0.0
	_clear_prompt_highlights()
	running = true
	finished = false
	paused = false
	game_state = "playing"
	message_panel.visible = false
	if pause_panel:
		pause_panel.visible = false
	# reset audio state (fixes end-screen buzz / restart issues)
	crowd_cheer = 0.0
	crowd_chant = 0.0
	crowd_boo = 0.0
	crowd_shout_env = 0.0
	crowd_whistle_env = 0.0
	crowd_shout_timer = 1.0
	crowd_noise_lp = 0.0
	for i in range(echo_buffer.size()):
		echo_buffer[i] = 0.0
	echo_index = 0
	if music != null:
		music.stop()
		music.play()
		playback = music.get_stream_playback() as AudioStreamGeneratorPlayback
	if crowd_player != null:
		crowd_player.stop()
		crowd_player.play()
	if alarm_player != null:
		alarm_player.stop()
		alarm_player.play()

	if sandbox_mode:
		status_label.text = "SANDBOX"
		song_label.text = "SANDBOX: %s" % str(current_song.get("name", "FREE PLAY")).to_upper()
		hype_label.visible = false
		heat_label.visible = false
		hype_bar.visible = false
		heat_bar.visible = false
		prompt_title.visible = false
		prompt_label.visible = true
		prompt_label.text = "Free play. No hype, no heat, no fail. Mix the booth however you want."
		prompt_time_bar.visible = false
		tip_label.text = "SANDBOX MODE\nDrag faders, twist DRIVE, toggle DROP/ECHO.\nR = restart  |  Esc = menu"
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
		tip_label.text = "Follow the LIVE PROMPT.\nMatch the asked fader/knob/button in time.\nSome moments demand 11!"
		score_label.visible = true
		combo_label.visible = true
		song_progress.visible = true
		time_label.visible = true
	_apply_mix_to_audio()

func _on_restart_pressed() -> void:
	_set_paused(false)
	_stop_all_audio_players()
	_start_show()

func _on_menu_pressed() -> void:
	_set_paused(false)
	_stop_all_audio_players()
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func _stop_all_audio_players() -> void:
	if music:
		music.stop()
	if crowd_player:
		crowd_player.stop()
	if alarm_player:
		alarm_player.stop()

func _set_paused(value: bool) -> void:
	if not running or finished:
		paused = false
		if pause_panel:
			pause_panel.visible = false
		return
	paused = value
	if pause_panel:
		pause_panel.visible = paused
	# mute alarm while paused to avoid annoying tone
	if alarm_player:
		alarm_player.volume_db = -80.0 if paused else 0.0

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			if finished:
				_on_menu_pressed()
			else:
				_set_paused(not paused)
			return
		if event.keycode == KEY_R:
			_start_show()
			return
		# ignore gameplay shortcuts while paused or finished
		if paused or finished:
			return
		# Quick keyboard control for master/drive convenience
		if event.keycode >= KEY_0 and event.keycode <= KEY_9:
			_set_control("master", event.keycode - KEY_0)
		elif event.keycode == KEY_MINUS:
			_set_control("master", 10)
		elif event.keycode == KEY_EQUAL:
			_set_control("master", 11)
		elif event.keycode == KEY_Q:
			_toggle_button("drop")
		elif event.keycode == KEY_E:
			_toggle_button("echo")

func _set_control(id: String, value: int) -> void:
	value = clampi(value, 0, 11)
	control_values[id] = value
	match id:
		"bass":
			bass_fader.set_value(value)
		"mid":
			mid_fader.set_value(value)
		"high":
			high_fader.set_value(value)
		"master":
			master_fader.set_value(value)
		"drive":
			knob.set_value(value)
	_apply_mix_to_audio()

func _toggle_button(id: String) -> void:
	if not button_values.has(id):
		return
	var nv: bool = not bool(button_values[id])
	button_values[id] = nv
	if id == "drop":
		drop_button.set_active(nv)
	elif id == "echo":
		echo_button.set_active(nv)
	_apply_mix_to_audio()

func _process(delta: float) -> void:
	smooth_master = lerpf(smooth_master, float(control_values["master"]), delta * 8.0)
	smooth_drive = lerpf(smooth_drive, float(control_values["drive"]), delta * 8.0)
	var drive_norm: float = float(control_values["drive"]) / 11.0
	overdrive_amount = move_toward(overdrive_amount, drive_norm, delta * (2.0 + drive_norm * 2.0))
	_fill_audio_buffers()

	if running and not paused:
		elapsed += delta
		if sandbox_mode:
			_update_sandbox()
		else:
			_update_gameplay(delta)
			if elapsed >= song_length and running:
				_win()

	_update_visuals(delta)
	_update_ui()

func _update_sandbox() -> void:
	hype = 72.0
	heat = 8.0
	_clear_prompt_highlights()
	prompt_label.text = "Free play. No hype, no heat, no fail. Mix the booth however you want."

func _mix_power() -> float:
	# overall loudness/risk from the booth
	var m: float = float(control_values["master"]) / 11.0
	var d: float = float(control_values["drive"]) / 11.0
	var b: float = float(control_values["bass"]) / 11.0
	var md: float = float(control_values["mid"]) / 11.0
	var h: float = float(control_values["high"]) / 11.0
	var fx: float = (1.0 if button_values.get("drop", false) else 0.0) * 0.15 + (1.0 if button_values.get("echo", false) else 0.0) * 0.05
	return clampf(m * 0.45 + d * 0.25 + b * 0.1 + md * 0.1 + h * 0.1 + fx, 0.0, 1.2)

func _count_elevens() -> int:
	var c: int = 0
	for k: String in ["bass", "mid", "high", "master", "drive"]:
		if int(control_values.get(k, 0)) == 11:
			c += 1
	return c

func _update_gameplay(delta: float) -> void:
	var target_hype_change: float = 0.0
	var heat_change: float = 0.0
	var upgrades: Dictionary = _get_upgrades()
	var cooling: float = float(int(upgrades.get("cooling", 0)))
	var crowd: float = float(int(upgrades.get("crowd", 0)))
	var power: float = _mix_power()
	var elevens: int = _count_elevens()

	# base dynamics from mix
	if power < 0.25:
		target_hype_change = -6.0 + crowd * 0.4
		heat_change = -8.0 - cooling * 0.6
	elif power < 0.45:
		target_hype_change = -1.5 + crowd * 0.35
		heat_change = -5.0 - cooling * 0.5
	elif power < 0.7:
		target_hype_change = 3.0 + crowd * 0.4
		heat_change = -1.5 - cooling * 0.35
	elif power < 0.9:
		target_hype_change = 5.0 + crowd * 0.5
		heat_change = 2.5 - cooling * 0.25
	else:
		target_hype_change = 7.0 + crowd * 0.6
		heat_change = 6.0 - cooling * 0.2

	# extra heat when multiple channels are cranked to 11
	if elevens > 0:
		heat_change += float(elevens) * maxf(1.2, 3.0 - cooling * 0.35)
		target_hype_change += float(elevens) * 0.8
	if control_values.get("drive", 0) == 11:
		heat_change += maxf(2.0, 6.0 - cooling * 1.0)
	if control_values.get("master", 0) == 11:
		heat_change += 1.5

	# prompt logic
	var prompt: Dictionary = _current_prompt()
	if prompt.is_empty():
		prompt_hold = 0.0
		prompt_scored = false
		_clear_prompt_highlights()
		prompt_title.text = "LIVE PROMPT  |  HITS %d/%d" % [prompts_hit, prompts_total]
		prompt_label.text = "Feel the room. Wait for the moment..."
		prompt_time_bar.value = 0.0
	else:
		_register_prompt_seen(prompt)
		_set_prompt_highlight(prompt)
		prompt_title.text = "LIVE PROMPT  |  HITS %d/%d" % [prompts_hit, prompts_total]
		var p_elapsed: float = elapsed - float(prompt["t"])
		var p_dur: float = float(prompt["duration"])
		prompt_time_bar.max_value = p_dur
		prompt_time_bar.value = clampf(p_elapsed, 0.0, p_dur)
		prompt_label.text = "%s\n%s" % [str(prompt["text"]), _prompt_target_text(prompt)]
		var in_zone: bool = _is_prompt_satisfied(prompt)
		if in_zone:
			prompt_hold += delta
			target_hype_change += 8.0
			var prompt_type: String = str(prompt.get("type", "range"))
			var is_hot: bool = prompt_type == "hit11" or _prompt_has_eleven(prompt)
			if is_hot:
				heat_change += 4.0
				score += int(120 * delta)
				shake_amount = maxf(shake_amount, 8.0)
			elif prompt_type == "button":
				score += int(80 * delta)
			else:
				score += int(60 * delta)
			var need_hold: float = minf(1.1, p_dur * 0.55)
			if prompt_type == "button":
				need_hold = 0.2
			if not prompt_scored and prompt_hold >= need_hold:
				prompt_scored = true
				prompts_hit += 1
				combo += 1
				best_combo = maxi(best_combo, combo)
				var reward: int = int(prompt.get("reward", 120))
				var combo_mult: int = 1 + int(floor(float(combo) / 3.0))
				var gained: int = reward * combo_mult
				score += gained
				status_label.text = "NAILED IT!"
				_spawn_feedback("+%d  x%d" % [gained, combo], Color(0.35, 1.0, 0.7, 1.0))
				if is_hot:
					_trigger_crowd_shout("chant")
				else:
					_trigger_crowd_shout("cheer")
		else:
			if p_elapsed > 0.5:
				target_hype_change -= 2.2
		# when window ends without score, break combo
		if p_elapsed >= p_dur and not prompt_scored and not prompt_missed:
			prompt_missed = true
			combo = 0
			status_label.text = "MISS"
			hype -= 6.0
			shake_amount = maxf(shake_amount, 4.0)
			_spawn_feedback("MISS", Color(1.0, 0.35, 0.4, 1.0))
			_trigger_crowd_shout("boo")

	# advance prompt index
	_advance_prompt_index()

	# heat/hype integrate
	hype = clampf(hype + target_hype_change * delta, 0.0, 100.0)
	heat = clampf(heat + heat_change * delta, 0.0, 100.0)

	# passive score for staying alive
	score += int((2 + power * 10.0) * delta * 10.0)
	if elevens > 0 and hype > 40.0:
		score += int(20 * elevens * delta)

	if heat >= 100.0:
		_lose("AMP OVERLOAD", "You pushed the rig past its limit. The stack blew mid-show.")
		return
	if hype <= 0.0:
		_lose("CROWD LEFT", "The room went cold. The crowd wandered off to a quieter gig.")
		return

func _control_label(control_id: String) -> String:
	match control_id:
		"bass":
			return "BASS"
		"mid":
			return "MID"
		"high":
			return "HIGH"
		"master":
			return "MASTER"
		"drive":
			return "DRIVE"
		"drop":
			return "DROP"
		"echo":
			return "ECHO"
		_:
			return control_id.to_upper()

func _prompt_target_text(prompt: Dictionary) -> String:
	if prompt.has("targets"):
		var targets: Array = prompt.get("targets", [])
		var parts: Array[String] = []
		for t: Variant in targets:
			parts.append(_single_target_text(t as Dictionary))
		var joined: String = ""
		for i: int in range(parts.size()):
			if i > 0:
				joined += " + "
			joined += parts[i]
		return "Target: " + joined
	return "Target: " + _single_target_text(prompt)

func _single_target_text(target: Dictionary) -> String:
	var ptype: String = str(target.get("type", "range"))
	var control_id: String = str(target.get("control", "master"))
	var cname: String = _control_label(control_id)
	if ptype == "button":
		var want: bool = bool(target.get("value", true))
		return "%s %s" % [cname, "ON" if want else "OFF"]
	var min_v: int = int(target.get("min", 0))
	var max_v: int = int(target.get("max", 11))
	if min_v == max_v:
		return "%s = %d" % [cname, min_v]
	return "%s %d-%d" % [cname, min_v, max_v]

func _set_prompt_highlight(prompt: Dictionary) -> void:
	var active_ids: Array[String] = []
	if not prompt.is_empty():
		if prompt.has("targets"):
			for t: Variant in prompt.get("targets", []):
				active_ids.append(str((t as Dictionary).get("control", "")))
		else:
			active_ids.append(str(prompt.get("control", "")))
	bass_fader.set_highlighted(active_ids.has("bass"))
	mid_fader.set_highlighted(active_ids.has("mid"))
	high_fader.set_highlighted(active_ids.has("high"))
	master_fader.set_highlighted(active_ids.has("master"))
	knob.set_highlighted(active_ids.has("drive"))
	drop_button.set_highlighted(active_ids.has("drop"))
	echo_button.set_highlighted(active_ids.has("echo"))

func _clear_prompt_highlights() -> void:
	bass_fader.set_highlighted(false)
	mid_fader.set_highlighted(false)
	high_fader.set_highlighted(false)
	master_fader.set_highlighted(false)
	knob.set_highlighted(false)
	drop_button.set_highlighted(false)
	echo_button.set_highlighted(false)

func _spawn_feedback(text: String, col: Color) -> void:
	feedback_color = col
	feedback_flash = 1.0
	var label: Label = Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 28)
	label.add_theme_color_override("font_color", col)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	label.add_theme_constant_override("outline_size", 4)
	label.position = Vector2(620, 250)
	label.size = Vector2(360, 40)
	label.z_index = 20
	add_child(label)
	var tween: Tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position:y", label.position.y - 70.0, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 0.0, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.set_parallel(false)
	tween.tween_callback(label.queue_free)

func _register_prompt_seen(prompt: Dictionary) -> void:
	var key: String = "%s_%s" % [str(prompt.get("t", -1)), str(prompt.get("control", ""))]
	if not seen_prompt_keys.has(key):
		seen_prompt_keys[key] = true
		prompts_total += 1

func _prompt_has_eleven(prompt: Dictionary) -> bool:
	if prompt.has("targets"):
		for t: Variant in prompt.get("targets", []):
			var td: Dictionary = t as Dictionary
			if int(td.get("min", 0)) == 11 and int(td.get("max", 0)) == 11:
				return true
		return false
	return int(prompt.get("min", 0)) == 11 and int(prompt.get("max", 0)) == 11

func _is_prompt_satisfied(prompt: Dictionary) -> bool:
	if prompt.has("targets"):
		var targets: Array = prompt.get("targets", [])
		for t: Variant in targets:
			if not _is_single_target_satisfied(t as Dictionary):
				return false
		return targets.size() > 0
	return _is_single_target_satisfied(prompt)

func _is_single_target_satisfied(target: Dictionary) -> bool:
	var ptype: String = str(target.get("type", "range"))
	var control_id: String = str(target.get("control", "master"))
	if ptype == "button":
		var want: bool = bool(target.get("value", true))
		return bool(button_values.get(control_id, false)) == want
	var min_v: int = int(target.get("min", 0))
	var max_v: int = int(target.get("max", 11))
	var v: int = int(control_values.get(control_id, 0))
	return v >= min_v and v <= max_v

func _current_prompt() -> Dictionary:
	if current_prompt_index < 0 or current_prompt_index >= events.size():
		for i: int in range(events.size()):
			var e: Dictionary = events[i]
			var t0: float = float(e["t"])
			var t1: float = t0 + float(e["duration"])
			if elapsed >= t0 and elapsed <= t1:
				current_prompt_index = i
				prompt_hold = 0.0
				prompt_scored = false
				prompt_missed = false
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
			if not prompt_scored and not prompt_missed:
				combo = 0
			current_prompt_index = -1
			prompt_hold = 0.0
			prompt_scored = false
			prompt_missed = false
	else:
		for i: int in range(events.size()):
			var e: Dictionary = events[i]
			var t0: float = float(e["t"])
			var t1: float = t0 + float(e["duration"])
			if elapsed >= t0 and elapsed <= t1:
				current_prompt_index = i
				prompt_hold = 0.0
				prompt_scored = false
				prompt_missed = false
				break

func _win() -> void:
	running = false
	finished = true
	game_state = "finished"
	_clear_prompt_highlights()
	# silence all generated audio on the end screen
	if music:
		music.stop()
	if crowd_player:
		crowd_player.stop()
	if alarm_player:
		alarm_player.stop()
	crowd_cheer = 0.0
	crowd_chant = 0.0
	crowd_boo = 0.0
	crowd_shout_env = 0.0
	crowd_whistle_env = 0.0
	crowd_noise_lp = 0.0
	for i in range(echo_buffer.size()):
		echo_buffer[i] = 0.0
	echo_index = 0
	var song_name: String = str(current_song.get("name", "Gig"))
	var venue: String = str(current_song.get("venue", "Venue"))
	var acc: int = int(round((float(prompts_hit) / float(maxi(1, prompts_total))) * 100.0)) if prompts_total > 0 else 0
	var rank: String = _rank_for_score(score, hype, acc)
	var gs: GameStateData = get_node_or_null("/root/GameState") as GameStateData
	var payout: Dictionary = {"gross":0,"tax":0,"net":0,"performance":0,"upgrade_bonus":0}
	if gs != null:
		payout = gs.apply_career_reward(true, score, best_combo, rank, acc)
	message_panel.visible = true
	message_title.text = "SHOW COMPLETE"
	var wallet: int = 0
	if gs != null:
		wallet = int(gs.money)
	var best_line: String = ""
	var rep_line: String = ""
	var fame_line: String = ""
	var unlock_line: String = ""
	if gs != null:
		var best: Dictionary = gs.best_results.get(song_name, {}) as Dictionary
		if not best.is_empty():
			best_line = "\nBest: %s (%d)" % [str(best.get("rank", "-")), int(best.get("score", 0))]
		rep_line = "\nReputation: %d (%s)  (+%d)" % [int(gs.reputation), gs.career_title(), int(payout.get("rep_gain", 0))]
		fame_line = "\nFame: %d (%s)  (+%d)" % [int(gs.fame), gs.fame_title(), int(payout.get("fame_gain", 0))]
		var new_city: String = str(payout.get("new_city_unlocked", ""))
		if new_city != "":
			unlock_line = "\n\nNEW CITY UNLOCKED: %s\nCheck Career Inbox for the email invitation!" % new_city
		else:
			unlock_line = "\n\n%s" % gs.next_city_unlock_hint()
	message_body.text = "You survived %s at %s!\n\nScore: %d\nBest combo: x%d\nPrompts: %d/%d (%d%%)\nCrowd energy: %d%%\nRank: %s%s%s%s\n\n%s\n\nPayout: $%d\nTax: -$%d\nPerformance bonus: +$%d\nGear bonus: +$%d\nGoal bonus: +$%d\nNet earned: +$%d\nWallet: $%d%s" % [song_name, venue, score, best_combo, prompts_hit, prompts_total, acc, int(hype), rank, best_line, rep_line, fame_line, _format_goals(payout), int(payout.get("gross",0)), int(payout.get("tax",0)), int(payout.get("performance",0)), int(payout.get("upgrade_bonus",0)), int(payout.get("goal_bonus",0)), int(payout.get("net",0)), wallet, unlock_line]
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
	paused = false
	game_state = "finished"
	_clear_prompt_highlights()
	if pause_panel:
		pause_panel.visible = false
	if music:
		music.stop()
	if crowd_player:
		crowd_player.stop()
	if alarm_player:
		alarm_player.stop()
	crowd_cheer = 0.0
	crowd_chant = 0.0
	crowd_boo = 0.0
	crowd_shout_env = 0.0
	crowd_whistle_env = 0.0
	crowd_noise_lp = 0.0
	for i in range(echo_buffer.size()):
		echo_buffer[i] = 0.0
	echo_index = 0
	var song_name: String = str(current_song.get("name", "Gig"))
	var venue: String = str(current_song.get("venue", "Venue"))
	var acc: int = int(round((float(prompts_hit) / float(maxi(1, prompts_total))) * 100.0)) if prompts_total > 0 else 0
	var rank: String = _rank_for_score(score, hype, acc)
	var gs: GameStateData = get_node_or_null("/root/GameState") as GameStateData
	var payout: Dictionary = {"gross":0,"tax":0,"net":0,"performance":0,"upgrade_bonus":0}
	if gs != null:
		payout = gs.apply_career_reward(false, score, best_combo, rank, acc)
	var wallet: int = 0
	if gs != null:
		wallet = int(gs.money)
	message_panel.visible = true
	message_title.text = title
	var best_line: String = ""
	var rep_line: String = ""
	var fame_line: String = ""
	var unlock_line: String = ""
	if gs != null:
		var best: Dictionary = gs.best_results.get(song_name, {}) as Dictionary
		if not best.is_empty():
			best_line = "\nBest: %s (%d)" % [str(best.get("rank", "-")), int(best.get("score", 0))]
		rep_line = "\nReputation: %d (%s)  (+%d)" % [int(gs.reputation), gs.career_title(), int(payout.get("rep_gain", 0))]
		fame_line = "\nFame: %d (%s)  (+%d)" % [int(gs.fame), gs.fame_title(), int(payout.get("fame_gain", 0))]
		unlock_line = "\n\n%s" % gs.next_city_unlock_hint()
	message_body.text = "%s\n\nGig: %s @ %s\nScore: %d\nBest combo: x%d\nPrompts: %d/%d (%d%%)\nSurvived: %.1fs\nRank: %s%s%s%s\n\n%s\n\nPayout (reduced): $%d\nTax: -$%d\nGoal bonus: +$%d\nNet earned: +$%d\nWallet: $%d%s\n\nTip: Better performance gives more fame and unlocks bigger cities." % [body, song_name, venue, score, best_combo, prompts_hit, prompts_total, acc, elapsed, rank, best_line, rep_line, fame_line, _format_goals(payout), int(payout.get("gross",0)), int(payout.get("tax",0)), int(payout.get("goal_bonus",0)), int(payout.get("net",0)), wallet, unlock_line]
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

func _rank_for_score(s: int, h: float, acc: int) -> String:
	if s >= 18000 and h >= 60 and acc >= 80:
		return "S - LEGENDARY 11"
	if s >= 13000 and acc >= 60:
		return "A - HEADLINER"
	if s >= 8000:
		return "B - SOLID SET"
	return "C - WARM-UP"

func _format_goals(payout: Dictionary) -> String:
	var goals: Array = payout.get("goals", [])
	if goals.is_empty():
		return "Goals: none"
	var lines: Array[String] = []
	for g: Variant in goals:
		var gd: Dictionary = g as Dictionary
		var done: bool = bool(gd.get("done", false))
		lines.append("%s %s (+$%d)" % ["[x]" if done else "[ ]", str(gd.get("text", "")), int(gd.get("bonus", 0))])
	var out: String = "Goals:\n"
	for i: int in range(lines.size()):
		if i > 0:
			out += "\n"
		out += lines[i]
	return out

func _apply_mix_to_audio() -> void:
	var bus: int = AudioServer.get_bus_index("Music")
	var master: int = int(control_values.get("master", 5))
	var drive: int = int(control_values.get("drive", 0))
	# Bus layout: 0=spectrum analyzer, 1=distortion, 2=compressor, 3=amplify
	var dist_enabled: bool = drive >= 8 or master >= 10
	AudioServer.set_bus_effect_enabled(bus, 1, dist_enabled)
	AudioServer.set_bus_effect_enabled(bus, 2, drive >= 7 or master >= 9)
	var amp: AudioEffect = AudioServer.get_bus_effect(bus, 3)
	if amp is AudioEffectAmplify:
		var db: float = lerpf(-18.0, 4.0, float(master) / 10.0)
		if master == 11:
			db = 6.5
		db += float(drive) * 0.15
		amp.volume_db = clampf(db, -18.0, 8.0)
	var dist: AudioEffect = AudioServer.get_bus_effect(bus, 1)
	if dist is AudioEffectDistortion:
		var d: float = clampf((float(drive) - 5.0) / 6.0, 0.0, 1.0)
		dist.drive = 0.2 + d * 0.75
		dist.pre_gain = lerpf(0.0, 12.0, d)

func _update_visuals(delta: float) -> void:
	var energy: float = _get_energy()
	var spec: Array = _get_spectrum_bins(96)
	visualizer.set_audio_state(energy, overdrive_amount, elapsed * 0.02, spec)
	background_fx.set_state(0.3 + energy * 0.8, overdrive_amount)

	# camera shake
	var target_shake: float = 0.0
	if int(control_values.get("drive", 0)) == 11:
		target_shake = 6.0 + energy * 8.0
	elif int(control_values.get("drive", 0)) >= 9 or int(control_values.get("master", 0)) >= 10:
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
	var any_eleven: bool = _count_elevens() > 0
	overdrive_banner.visible = any_eleven
	overdrive_banner.modulate.a = 0.6 + (sin(elapsed * 18.0) * 0.5 + 0.5) * 0.4 if any_eleven else 0.0
	overdrive_banner.scale = Vector2.ONE * (1.0 + (sin(elapsed * 10.0) * 0.5 + 0.5) * 0.06)

	# particles
	sparkles.emitting = int(control_values.get("drive", 0)) >= 8 or int(control_values.get("master", 0)) >= 9 or heat > 70.0
	sparkles.amount_ratio = clampf(_mix_power() * 0.8 + (heat - 60.0) / 80.0, 0.0, 1.0)
	sparkles.modulate = Color(1.0, 0.4, 0.5, 0.9) if any_eleven else Color(0.4, 0.95, 1.0, 0.8)

	# camera zoom punch
	var punch: float = 1.0 + overdrive_amount * 0.02 + energy * 0.01
	camera.zoom = Vector2(punch, punch)

func _get_energy() -> float:
	if spectrum == null:
		return clampf(_mix_power(), 0.0, 1.0)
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
			var v: float = 0.15 + 0.25 * sin(elapsed * 2.0 + i * 0.2) + _mix_power() * 0.5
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

	var heat_style: StyleBoxFlat = heat_bar.get_theme_stylebox("fill") as StyleBoxFlat
	if heat_style != null:
		if heat > 80.0:
			heat_style.bg_color = Color(1.0, 0.2, 0.2, 0.95)
		elif heat > 55.0:
			heat_style.bg_color = Color(1.0, 0.55, 0.15, 0.95)
		else:
			heat_style.bg_color = Color(0.2, 0.9, 1.0, 0.9)

	if sandbox_mode:
		status_label.text = "SANDBOX MIX"
		return

	if not running and not finished:
		status_label.text = "READY"
	elif running:
		if _count_elevens() > 0:
			status_label.text = "OVERDRIVE!"
		elif heat > 80.0:
			status_label.text = "DANGER"
		elif combo >= 3:
			status_label.text = "ON FIRE"
		else:
			status_label.text = "LIVE"

func _fill_audio_buffers() -> void:
	_fill_music_buffer()
	_fill_crowd_buffer()
	_fill_alarm_buffer()

func _fill_music_buffer() -> void:
	if playback == null:
		return
	var frames: int = int(playback.get_frames_available())
	if frames <= 0:
		return
	# After show ends, output silence so the end screen isn't noisy.
	if not running and not sandbox_mode:
		for i: int in range(frames):
			if echo_buffer.size() > 0:
				echo_buffer[echo_index] = 0.0
				echo_index = (echo_index + 1) % echo_length
			playback.push_frame(Vector2.ZERO)
		return
	# While paused, keep buffer filled with silence (prevents stuck/buzzing tail).
	if paused:
		for i: int in range(frames):
			if echo_buffer.size() > 0:
				echo_buffer[echo_index] = echo_buffer[echo_index] * 0.8
				echo_index = (echo_index + 1) % echo_length
			playback.push_frame(Vector2.ZERO)
		return
	var base_freq: float = current_base_note
	var beat: float = current_bpm
	var sec_per_beat: float = 60.0 / maxf(beat, 1.0)
	var t0: float = elapsed
	var bass_lvl: float = float(control_values.get("bass", 5)) / 11.0
	var mid_lvl: float = float(control_values.get("mid", 5)) / 11.0
	var high_lvl: float = float(control_values.get("high", 5)) / 11.0
	var master_lvl: float = float(control_values.get("master", 5)) / 11.0
	var drive_lvl: float = float(control_values.get("drive", 0)) / 11.0
	var drop_on: bool = bool(button_values.get("drop", false))
	var echo_on: bool = bool(button_values.get("echo", false))
	for i: int in range(frames):
		var t_audio: float = t0 + float(i) / sample_rate
		var step_count: int = maxi(1, current_pattern.size())
		var step_idx: int = int(floor(t_audio / (sec_per_beat / 2.0))) % step_count
		var note: float = base_freq * pow(2.0, float(current_pattern[step_idx]) / 12.0)
		var beat_pos: float = fmod(t_audio, sec_per_beat)
		var bar_pos: float = fmod(t_audio, sec_per_beat * 4.0)

		# BASS: sub + body (very audible)
		var sub: float = sin(phase * TAU) * (0.18 + bass_lvl * 0.85)
		var bass_body: float = sin(phase * 2.0 * TAU) * (0.04 + bass_lvl * 0.28)
		var kick: float = 0.0
		if beat_pos < 0.09:
			var kenv: float = exp(-beat_pos * 34.0)
			kick = sin(beat_pos * (70.0 + bass_lvl * 40.0)) * kenv * (0.25 + bass_lvl * 1.1)
		var bass_mix: float = (sub + bass_body + kick) * lerpf(0.05, 1.0, bass_lvl)

		# MID: lead/synth body
		var lead: float = sin((phase * 2.0) * TAU) * (0.05 + mid_lvl * 0.35)
		lead += sin((phase * 3.01) * TAU) * (0.01 + mid_lvl * 0.18)
		lead += sin((phase * 4.02) * TAU) * (0.0 + mid_lvl * 0.08)
		# simple sidechain-like ducking when kick hits and DROP is on
		var duck: float = 1.0
		if drop_on:
			duck = 0.65 + 0.35 * clampf(beat_pos / 0.18, 0.0, 1.0)
		var mid_mix: float = lead * lerpf(0.05, 1.2, mid_lvl) * duck

		# HIGH: hats + sparkle arp
		var hat: float = 0.0
		var hat_pos: float = fmod(t_audio + sec_per_beat * 0.5, sec_per_beat)
		if hat_pos < 0.025:
			hat = (rng.randf() * 2.0 - 1.0) * exp(-hat_pos * 140.0) * (0.05 + high_lvl * 0.45)
		# extra 16th hats when highs are up
		var hat16_pos: float = fmod(t_audio, sec_per_beat * 0.5)
		if high_lvl > 0.45 and hat16_pos < 0.012:
			hat += (rng.randf() * 2.0 - 1.0) * exp(-hat16_pos * 180.0) * high_lvl * 0.18
		var arp: float = sin((phase * 4.0) * TAU) * (0.01 + high_lvl * 0.12)
		arp += sin((phase * 6.0) * TAU) * high_lvl * 0.04
		var high_mix: float = (hat + arp) * lerpf(0.05, 1.3, high_lvl)

		var sample: float = bass_mix + mid_mix + high_mix

		# DROP: extra sub pulse / hype boost
		if drop_on:
			var drop_env: float = exp(-fmod(t_audio, sec_per_beat * 2.0) * 1.5)
			sample += sin(phase * 0.5 * TAU) * (0.08 + bass_lvl * 0.2) * drop_env
			sample *= 1.08

		# DRIVE: distortion/saturation
		var drive: float = clampf((drive_lvl * 11.0 - 2.0) / 9.0, 0.0, 1.0)
		var gain: float = lerpf(0.02, 0.34, master_lvl)
		sample = sample * gain
		if drive > 0.0:
			sample = tanh(sample * (1.0 + drive * 7.0)) * (0.85 + drive * 0.45)
			# a bit of gritty upper harmonic
			sample += sin(phase * 8.0 * TAU) * drive * 0.01 * high_lvl

		# ECHO: real delay buffer
		var delayed: float = 0.0
		if echo_buffer.size() > 0:
			delayed = echo_buffer[echo_index]
		var out_sample: float = sample
		if echo_on:
			out_sample = sample + delayed * (0.28 + mid_lvl * 0.22)
		# write to echo buffer (feedback)
		var fb: float = 0.18
		if echo_on:
			fb = 0.42
		echo_buffer[echo_index] = clampf(sample + delayed * fb, -1.0, 1.0)
		echo_index = (echo_index + 1) % echo_length

		out_sample = clampf(out_sample, -0.95, 0.95)
		# MASTER zero should be near silent
		if master_lvl <= 0.001:
			out_sample *= 0.02
		playback.push_frame(Vector2(out_sample, out_sample))
		phase = fmod(phase + note / sample_rate, 1.0)

func _trigger_crowd_shout(kind: String = "cheer") -> void:
	if kind == "chant":
		crowd_chant = maxf(crowd_chant, 0.95)
		crowd_shout_env = maxf(crowd_shout_env, 1.0)
		crowd_shout_freq = randf_range(180.0, 320.0)
		crowd_shout_timer = randf_range(1.2, 2.0)
	elif kind == "boo":
		crowd_boo = maxf(crowd_boo, 0.9)
		crowd_shout_env = maxf(crowd_shout_env, 0.7)
		crowd_shout_freq = randf_range(120.0, 180.0)
		crowd_shout_timer = randf_range(0.4, 0.8)
	else:
		crowd_cheer = maxf(crowd_cheer, 0.9)
		crowd_shout_env = maxf(crowd_shout_env, 0.9)
		crowd_shout_freq = randf_range(420.0, 920.0)
		crowd_shout_timer = randf_range(0.15, 0.35)
		if rng.randf() < 0.45:
			crowd_whistle_env = maxf(crowd_whistle_env, 0.8)
			crowd_whistle_freq = randf_range(1400.0, 2600.0)

func _fill_crowd_buffer() -> void:
	var pb: AudioStreamGeneratorPlayback = crowd_player.get_stream_playback() as AudioStreamGeneratorPlayback
	if pb == null:
		return
	var frames: int = pb.get_frames_available()
	var hype_factor: float = 0.65 if sandbox_mode else (hype / 100.0)
	var base_vol: float = clampf(0.03 + hype_factor * 0.20 + _mix_power() * 0.04, 0.0, 0.28)

	# On the end screen, fade crowd sounds out quickly then stay silent.
	if not running and not sandbox_mode:
		for i: int in range(frames):
			crowd_phase += 1.0 / sample_rate
			var white: float = (rng.randf() * 2.0 - 1.0)
			crowd_noise_lp = lerpf(crowd_noise_lp, white, 0.08)
			var tail: float = crowd_noise_lp * 0.01 * (crowd_cheer + crowd_chant + crowd_boo)
			tail += sin(crowd_phase * 140.0 * TAU) * 0.01 * crowd_chant
			tail += (rng.randf() * 2.0 - 1.0) * 0.01 * crowd_cheer
			tail = clampf(tail, -0.2, 0.2)
			pb.push_frame(Vector2(tail, tail * 0.9))
			crowd_cheer = maxf(0.0, crowd_cheer - 0.002)
			crowd_chant = maxf(0.0, crowd_chant - 0.002)
			crowd_boo = maxf(0.0, crowd_boo - 0.003)
			crowd_shout_env = maxf(0.0, crowd_shout_env - 0.003)
			crowd_whistle_env = maxf(0.0, crowd_whistle_env - 0.003)
		return

	# Pause = no crowd noise buildup
	if paused:
		for i: int in range(frames):
			pb.push_frame(Vector2.ZERO)
		return

	for i: int in range(frames):
		crowd_phase += 1.0 / sample_rate
		var white: float = (rng.randf() * 2.0 - 1.0)
		crowd_noise_lp = lerpf(crowd_noise_lp, white, 0.08)
		var murmur: float = crowd_noise_lp * base_vol
		murmur += sin(crowd_phase * 95.0 * TAU) * base_vol * 0.08
		murmur += sin(crowd_phase * 165.0 * TAU + 0.4) * base_vol * 0.05

		var cheer_noise: float = (rng.randf() * 2.0 - 1.0) * crowd_cheer * 0.16
		var cheer_tone: float = sin(crowd_phase * crowd_shout_freq * TAU) * crowd_shout_env * 0.05 * crowd_cheer
		cheer_tone += sin(crowd_phase * crowd_shout_freq * 1.52 * TAU) * crowd_shout_env * 0.03 * crowd_cheer

		var chant_pulse: float = 0.5 + 0.5 * sin(crowd_phase * 2.2 * TAU)
		var chant: float = sin(crowd_phase * 140.0 * TAU) * chant_pulse * crowd_chant * 0.07
		chant += crowd_noise_lp * chant_pulse * crowd_chant * 0.04

		var boo: float = sin(crowd_phase * 90.0 * TAU) * crowd_boo * 0.05
		boo += crowd_noise_lp * crowd_boo * 0.03

		var whistle: float = sin(crowd_phase * crowd_whistle_freq * TAU) * crowd_whistle_env * 0.035
		whistle += sin(crowd_phase * crowd_whistle_freq * 2.0 * TAU) * crowd_whistle_env * 0.01

		var sample_l: float = clampf(murmur + cheer_noise + cheer_tone + chant + boo + whistle, -0.9, 0.9)
		var sample_r: float = clampf(murmur * 0.92 + cheer_noise * 0.85 - cheer_tone * 0.8 + chant + boo + whistle * 0.9, -0.9, 0.9)
		pb.push_frame(Vector2(sample_l, sample_r))

		crowd_cheer = maxf(0.0, crowd_cheer - 0.00018)
		crowd_chant = maxf(0.0, crowd_chant - 0.00009)
		crowd_boo = maxf(0.0, crowd_boo - 0.00035)
		crowd_shout_env = maxf(0.0, crowd_shout_env - 0.0008)
		crowd_whistle_env = maxf(0.0, crowd_whistle_env - 0.00035)

		# occasional random chant/cheer bursts while playing
		if running and not sandbox_mode:
			crowd_shout_timer -= 1.0 / sample_rate
			if crowd_shout_timer <= 0.0:
				if hype_factor > 0.72 and rng.randf() < 0.35:
					_trigger_crowd_shout("chant")
				elif hype_factor > 0.45 and rng.randf() < 0.25:
					_trigger_crowd_shout("cheer")
				elif hype_factor < 0.25 and rng.randf() < 0.2:
					_trigger_crowd_shout("boo")
				crowd_shout_timer = randf_range(1.2, 3.0)

func _fill_alarm_buffer() -> void:
	var pb: AudioStreamGeneratorPlayback = alarm_player.get_stream_playback() as AudioStreamGeneratorPlayback
	if pb == null:
		return
	var frames: int = pb.get_frames_available()
	var danger: float = 0.0
	if running and not sandbox_mode and not paused:
		danger = clampf((heat - 70.0) / 30.0, 0.0, 1.0)
	for i: int in range(frames):
		alarm_phase += 1.0 / sample_rate
		var s: float = 0.0
		if danger > 0.0:
			var freq: float = 440.0 + 220.0 * sin(alarm_phase * 2.0)
			s = signf(sin(alarm_phase * freq * TAU)) * 0.05 * danger
		pb.push_frame(Vector2(s, s))
