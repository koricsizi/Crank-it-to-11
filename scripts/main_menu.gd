extends Control

@onready var career_button: Button = %CareerButton
@onready var sandbox_button: Button = %SandboxButton
@onready var music_button: Button = %MusicButton
@onready var settings_button: Button = %SettingsButton
@onready var info_label: Label = %InfoLabel

@onready var career_panel: Panel = %CareerPanel
@onready var career_meta_label: Label = %Meta
@onready var career_title_label: Label = %EmailTitle
@onready var career_body_label: Label = %EmailBody
@onready var career_prev_button: Button = %CareerPrev
@onready var career_next_button: Button = %CareerNext
@onready var career_page_label: Label = %CareerPage
@onready var career_accept_button: Button = %CareerAccept
@onready var career_back_button: Button = %CareerBack
@onready var tour_map_button: Button = %TourMapButton
@onready var shop_button: Button = %ShopButton
@onready var howto_button: Button = %HowToButton

@onready var tour_map_panel: Panel = %TourMapPanel
@onready var tour_meta_label: Label = %TourMeta
@onready var map_canvas: TourMapCanvas = %MapCanvas
@onready var map_detail_label: Label = %MapDetail
@onready var tour_map_back_button: Button = %TourMapBack

@onready var shop_panel: Panel = %ShopPanel
@onready var shop_meta_label: Label = %ShopMeta
@onready var shop_name_label: Label = %ShopName
@onready var shop_desc_label: Label = %ShopDesc
@onready var shop_prev_button: Button = %ShopPrev
@onready var shop_page_label: Label = %ShopPage
@onready var shop_next_button: Button = %ShopNext
@onready var shop_buy_button: Button = %ShopBuy
@onready var shop_back_button: Button = %ShopBack

@onready var howto_panel: Panel = %HowToPanel
@onready var howto_page_label: Label = %HowToPage
@onready var howto_body: RichTextLabel = %HowToBody
@onready var howto_prev_button: Button = %HowToPrev
@onready var howto_next_button: Button = %HowToNext
@onready var howto_back_button: Button = %HowToBack

@onready var music_panel: Panel = %MusicPanel
@onready var music_track_label: Label = %Track
@onready var music_info_label: Label = %Info
@onready var music_status_label: Label = %Status
@onready var music_progress: ProgressBar = %Progress
@onready var music_prev_button: Button = %MusicPrev
@onready var music_play_stop_button: Button = %MusicPlayStop
@onready var music_next_button: Button = %MusicNext
@onready var music_back_button: Button = %MusicBack
@onready var music_player: AudioStreamPlayer = %MusicPlayer

@onready var sandbox_panel: Panel = %SandboxPanel
@onready var sandbox_track_label: Label = %SandboxTrack
@onready var sandbox_info_label: Label = %SandboxInfo
@onready var sandbox_meta_label: Label = %SandboxMeta
@onready var sandbox_prev_button: Button = %SandboxPrev
@onready var sandbox_page_label: Label = %SandboxPage
@onready var sandbox_next_button: Button = %SandboxNext
@onready var sandbox_start_button: Button = %SandboxStart
@onready var sandbox_back_button: Button = %SandboxBack

@onready var settings_panel: Panel = %SettingsPanel
@onready var volume_label: Label = %VolumeLabel
@onready var volume_slider: HSlider = %VolumeSlider
@onready var fullscreen_check: CheckButton = %FullscreenCheck
@onready var vsync_check: CheckButton = %VSyncCheck
@onready var resolution_option: OptionButton = %ResolutionOption
@onready var quality_option: OptionButton = %QualityOption
@onready var apply_button: Button = %ApplyButton
@onready var reset_button: Button = %ResetButton
@onready var settings_back_button: Button = %SettingsBack
@onready var quit_button: Button = %QuitButton

var career_selected_index: int = 0
var selected_music_index: int = 0
var sandbox_selected_index: int = 0
var music_playing: bool = false
var music_playback: AudioStreamGeneratorPlayback = null
var music_phase: float = 0.0
var music_elapsed: float = 0.0
var music_sample_rate: float = 44100.0
var reset_confirm_armed: bool = false
var selected_shop_item: int = 0
var howto_page: int = 0
var map_nodes: Array[Dictionary] = []
var map_focus_index: int = -1
var howto_pages: Array[String] = [
	"[b]1. A cél[/b]\n\nTe vagy a koncert hangmérnöke/DJ-je.\nTartsd életben a bulit a dal végéig.\n\n• [color=#7dffb0]CROWD HYPE[/color]: maradjon magasan.\n• [color=#7fd0ff]AMP HEAT[/color]: ne menjen 100%-ra.\n• Ha a hype 0%: elmennek az emberek.\n• Ha a heat 100%: leég az erősítő.",
	"[b]2. Kezelők[/b]\n\nA mixer jobb oldalán dolgozol:\n\n• [b]BASS / MID / HIGH / MASTER[/b] faderek (0–11)\n• [b]DRIVE[/b] tekerő (0–11) – torzítás/erő\n• [b]DROP / ECHO[/b] gombok\n\nEgérrel húzd a fadereket és tekerd a DRIVE-ot.\nBillentyűk: [b]0-9 / - / =[/b] = MASTER, [b]Q[/b] = DROP, [b]E[/b] = ECHO, [b]R[/b] = restart, [b]Esc[/b] = menü/pause.",
	"[b]3. Promptok és karrier[/b]\n\nA bal oldali LIVE PROMPT mondja, mit kér a közönség:\npl. \"BASS 4-7\", \"CRANK DRIVE TO 11!\", \"HIT THE DROP!\"\n\nTeljesítsd időben a kombóért és pontért.\nA 11 erős, de gyorsan fűt!\n\n[b]Karrier:[/b] email meghívókat kapsz városokba. Jó teljesítmény = több fame = jobb helyek.\n[b]Tour Map:[/b] a térképen látod az útvonalat; kattints egy feloldott városra.\n[b]Backstage Shop:[/b] pénzből vehetsz upgrade-et (hűtés, crowd, booking).\n[b]Sandbox:[/b] válassz zenét, szabad gyakorlás, nincs fail."
]

func _safe_connect_button(btn: Button, cb: Callable) -> void:
	if btn != null and not btn.pressed.is_connected(cb):
		btn.pressed.connect(cb)

func _ready() -> void:
	_safe_connect_button(career_button, _on_career_pressed)
	_safe_connect_button(sandbox_button, _on_sandbox_pressed)
	_safe_connect_button(music_button, _on_music_pressed)
	_safe_connect_button(settings_button, _on_settings_pressed)
	_safe_connect_button(howto_button, _on_howto_pressed)

	_safe_connect_button(career_prev_button, func() -> void: _change_career_selection(-1))
	_safe_connect_button(career_next_button, func() -> void: _change_career_selection(1))
	_safe_connect_button(career_accept_button, _on_career_accept_pressed)
	_safe_connect_button(career_back_button, _show_main)
	_safe_connect_button(tour_map_button, _on_tour_map_pressed)
	_safe_connect_button(tour_map_back_button, _on_career_pressed)
	_safe_connect_button(shop_button, _on_shop_pressed)
	_safe_connect_button(shop_prev_button, func() -> void: _change_shop(-1))
	_safe_connect_button(shop_next_button, func() -> void: _change_shop(1))
	_safe_connect_button(shop_buy_button, _on_shop_buy_pressed)
	_safe_connect_button(shop_back_button, _on_career_pressed)
	_safe_connect_button(howto_prev_button, func() -> void: _change_howto(-1))
	_safe_connect_button(howto_next_button, func() -> void: _change_howto(1))
	_safe_connect_button(howto_back_button, _show_main)

	_safe_connect_button(music_prev_button, func() -> void: _change_music(-1))
	_safe_connect_button(music_next_button, func() -> void: _change_music(1))
	_safe_connect_button(music_play_stop_button, _toggle_music_play)
	_safe_connect_button(music_back_button, _show_main)

	_safe_connect_button(sandbox_prev_button, func() -> void: _change_sandbox(-1))
	_safe_connect_button(sandbox_next_button, func() -> void: _change_sandbox(1))
	_safe_connect_button(sandbox_start_button, _start_sandbox)
	_safe_connect_button(sandbox_back_button, _show_main)

	if volume_slider != null:
		volume_slider.value_changed.connect(_on_volume_changed)
	if fullscreen_check != null:
		fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	if vsync_check != null:
		vsync_check.toggled.connect(_on_vsync_toggled)
	_safe_connect_button(apply_button, _on_apply_display_pressed)
	_safe_connect_button(reset_button, _on_reset_pressed)
	_safe_connect_button(settings_back_button, _show_main)
	_safe_connect_button(quit_button, func() -> void: get_tree().quit())

	if map_canvas != null:
		map_canvas.node_clicked.connect(_select_map_gig)

	_setup_music_player()
	_sync_settings_ui()
	_show_main()
	set_process(true)

func _process(delta: float) -> void:
	if music_playing:
		_fill_music_buffer()

func _show_main() -> void:
	career_panel.visible = false
	music_panel.visible = false
	sandbox_panel.visible = false
	settings_panel.visible = false
	tour_map_panel.visible = false
	shop_panel.visible = false
	howto_panel.visible = false
	reset_confirm_armed = false
	reset_button.text = "Reset Progress"
	_stop_music()
	_refresh()

func _refresh() -> void:
	var gs: GameStateData = get_node_or_null("/root/GameState") as GameStateData
	if gs == null:
		info_label.text = "Career Mode  |  Sandbox  |  Music  |  Settings"
		return
	var mail: Dictionary = gs.pending_email
	var inbox_note: String = ""
	if not mail.is_empty():
		inbox_note = "\nNew email invite: %s" % str(mail.get("city", mail.get("subject", "New gig")))
	info_label.text = "Wallet: $%d   |   Fame: %d (%s)%s" % [int(gs.money), int(gs.fame), str(gs.fame_title()), inbox_note]
	career_button.text = "Career Mode" + ("  [!]" if not mail.is_empty() else "")

func _on_career_pressed() -> void:
	_show_only(career_panel)
	_refresh_career()

func _on_sandbox_pressed() -> void:
	var gs: GameStateData = get_node_or_null("/root/GameState") as GameStateData
	if gs != null:
		sandbox_selected_index = clampi(int(gs.sandbox_song_index), 0, maxi(0, int(gs.songs.size()) - 1))
	_show_only(sandbox_panel)
	_refresh_sandbox()

func _change_sandbox(dir: int) -> void:
	var gs: GameStateData = get_node_or_null("/root/GameState") as GameStateData
	if gs == null:
		return
	var count: int = int(gs.songs.size())
	if count <= 0:
		return
	sandbox_selected_index = wrapi(sandbox_selected_index + dir, 0, count)
	_refresh_sandbox()

func _refresh_sandbox() -> void:
	var gs: GameStateData = get_node_or_null("/root/GameState") as GameStateData
	if gs == null:
		return
	var count: int = int(gs.songs.size())
	if count <= 0:
		sandbox_track_label.text = "No tracks available"
		sandbox_info_label.text = ""
		sandbox_meta_label.text = ""
		return
	sandbox_selected_index = clampi(sandbox_selected_index, 0, count - 1)
	var song: Dictionary = gs.get_song(sandbox_selected_index) as Dictionary
	var song_name: String = str(song.get("name", "Track"))
	var venue: String = str(song.get("venue", "Venue"))
	var city: String = str(song.get("city", venue))
	sandbox_track_label.text = "%s  -  %s" % [song_name, venue]
	sandbox_info_label.text = "%s  |  BPM %d  |  %d sec  |  Career pay $%d" % [
		city,
		int(round(float(song.get("bpm", 120.0)))),
		int(song.get("length", 0)),
		int(song.get("payout", 0))
	]

	var best_text: String = "No personal best for this track yet."
	var best_raw: Variant = gs.best_results.get(song_name, {})
	if best_raw is Dictionary and not (best_raw as Dictionary).is_empty():
		var best: Dictionary = best_raw as Dictionary
		best_text = "Personal best: %s  |  %d pts" % [str(best.get("rank", "-")), int(best.get("score", 0))]

	var goal_text: String = ""
	var goals: Array = song.get("goals", [])
	for g: Variant in goals:
		if goal_text != "":
			goal_text += "   •   "
		goal_text += str((g as Dictionary).get("text", ""))
	if goal_text == "":
		goal_text = "No targets - just mix."
	sandbox_meta_label.text = "No hype fail, no heat fail, no career rewards.\n%s\nTargets: %s" % [best_text, goal_text]

	sandbox_page_label.text = "%d / %d" % [sandbox_selected_index + 1, count]
	sandbox_prev_button.disabled = count <= 1
	sandbox_next_button.disabled = count <= 1
	sandbox_start_button.text = "Start Free Play"

func _start_sandbox() -> void:
	var gs: GameStateData = get_node_or_null("/root/GameState") as GameStateData
	if gs == null:
		return
	gs.sandbox_mode = true
	gs.sandbox_song_index = sandbox_selected_index
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _on_music_pressed() -> void:
	_show_only(music_panel)
	_refresh_music_panel()

func _on_settings_pressed() -> void:
	_show_only(settings_panel)
	_sync_settings_ui()

func _on_tour_map_pressed() -> void:
	map_focus_index = -1
	_show_only(tour_map_panel)
	_refresh_tour_map()

func _on_shop_pressed() -> void:
	_show_only(shop_panel)
	selected_shop_item = clampi(selected_shop_item, 0, maxi(0, GameState.shop_items.size() - 1))
	_refresh_shop()

func _change_shop(dir: int) -> void:
	var count: int = maxi(1, GameState.shop_items.size())
	selected_shop_item = wrapi(selected_shop_item + dir, 0, count)
	_refresh_shop()

func _refresh_shop() -> void:
	var gs: GameStateData = get_node_or_null("/root/GameState") as GameStateData
	if gs == null:
		return
	var count: int = gs.shop_items.size()
	if count <= 0:
		shop_name_label.text = "No upgrades"
		shop_desc_label.text = ""
		shop_meta_label.text = ""
		shop_buy_button.disabled = true
		return
	selected_shop_item = clampi(selected_shop_item, 0, count - 1)
	var item: Dictionary = gs.shop_items[selected_shop_item]
	var id: String = str(item.get("id", ""))
	var lvl: int = gs.upgrade_level(id)
	var max_lvl: int = int(item.get("max", 0))
	var cost: int = gs.upgrade_cost(id)
	shop_name_label.text = str(item.get("name", "Upgrade"))
	var cost_text: String = "MAXED" if cost < 0 else "$%d" % cost
	shop_desc_label.text = "%s\n\nLevel: %d / %d\nCost: %s\n\n%s" % [str(item.get("desc", "")), lvl, max_lvl, cost_text, gs.gear_summary()]
	shop_meta_label.text = "Wallet: $%d" % int(gs.money)
	shop_page_label.text = "%d/%d" % [selected_shop_item + 1, count]
	shop_buy_button.text = "Buy" if cost >= 0 else "Maxed"
	shop_buy_button.disabled = not gs.can_buy(id)

func _on_shop_buy_pressed() -> void:
	var gs: GameStateData = get_node_or_null("/root/GameState") as GameStateData
	if gs == null:
		return
	var item: Dictionary = gs.shop_items[clampi(selected_shop_item, 0, gs.shop_items.size() - 1)]
	var id: String = str(item.get("id", ""))
	if gs.buy_upgrade(id):
		_refresh_shop()
		_refresh()
		if career_panel.visible:
			_refresh_career()
	else:
		_refresh_shop()

func _on_howto_pressed() -> void:
	howto_page = 0
	_show_only(howto_panel)
	_refresh_howto()

func _change_howto(dir: int) -> void:
	var count: int = maxi(1, howto_pages.size())
	howto_page = clampi(howto_page + dir, 0, count - 1)
	_refresh_howto()

func _refresh_howto() -> void:
	var count: int = maxi(1, howto_pages.size())
	howto_page = clampi(howto_page, 0, count - 1)
	howto_page_label.text = "%d/%d" % [howto_page + 1, count]
	howto_body.clear()
	howto_body.append_text(howto_pages[howto_page])
	howto_prev_button.disabled = howto_page <= 0
	howto_next_button.disabled = howto_page >= count - 1

func _refresh_tour_map() -> void:
	var gs: GameStateData = get_node_or_null("/root/GameState") as GameStateData
	if gs == null:
		return
	map_nodes.clear()
	tour_meta_label.text = "Fame: %d (%s)   |   Wallet: $%d   |   %s" % [int(gs.fame), str(gs.fame_title()), int(gs.money), str(gs.next_city_unlock_hint())]

	var total: int = gs.songs.size()
	var focus_index: int = map_focus_index if map_focus_index >= 0 else career_selected_index
	for i: int in range(total):
		var song: Dictionary = gs.get_song(i) as Dictionary
		var pos_raw: Variant = song.get("map_pos", null)
		var pos: Vector2 = Vector2.ZERO
		if pos_raw is Vector2:
			pos = Vector2(pos_raw)
		else:
			var tt: float = float(i) / maxf(1.0, float(total - 1))
			pos = Vector2(0.08 + tt * 0.84, 0.5 + sin(tt * 9.0) * 0.24)
		var unlocked: bool = i < int(gs.unlocked_gigs)
		var set_name: String = str(song.get("name", "Set"))
		var best_rank: String = "-"
		var best_score: int = 0
		var best_raw: Variant = gs.best_results.get(set_name, {})
		if best_raw is Dictionary and not (best_raw as Dictionary).is_empty():
			var b: Dictionary = best_raw as Dictionary
			best_rank = str(b.get("rank", "-"))
			best_score = int(b.get("score", 0))
		map_nodes.append({
			"index": i,
			"city": str(song.get("city", song.get("venue", "City"))),
			"set": set_name,
			"venue": str(song.get("venue", "Venue")),
			"pos": pos,
			"unlocked": unlocked,
			"current": i == clampi(int(gs.current_gig_index), 0, maxi(0, total - 1)),
			"selected": i == focus_index,
			"req": int(gs.fame_requirement_for_gig(i)),
			"best_rank": best_rank,
			"best_score": best_score
		})

	_update_map_detail()
	if map_canvas != null:
		map_canvas.set_nodes(map_nodes, focus_index)

func _update_map_detail() -> void:
	if map_detail_label == null:
		return
	if map_nodes.is_empty():
		map_detail_label.text = "No tour cities available."
		return
	var idx: int = map_focus_index
	if idx < 0 or idx >= map_nodes.size():
		idx = clampi(career_selected_index, 0, map_nodes.size() - 1)
	var node: Dictionary = map_nodes[idx]
	var city: String = str(node.get("city", "City"))
	var set_name: String = str(node.get("set", "Set"))
	var venue: String = str(node.get("venue", "Venue"))
	if bool(node.get("unlocked", false)):
		var chosen: String = "  [SELECTED]" if idx == career_selected_index else ""
		var best: String = "No result yet"
		if int(node.get("best_score", 0)) > 0:
			best = "Best %s / %d pts" % [str(node.get("best_rank", "-")), int(node.get("best_score", 0))]
		map_detail_label.text = "%s - %s%s\nSet: %s  |  %s" % [city, venue, chosen, set_name, best]
	else:
		map_detail_label.text = "%s - LOCKED\nNeeds %d fame to unlock  |  %s" % [city, int(node.get("req", 0)), set_name]

func _select_map_gig(i: int) -> void:
	var gs: GameStateData = get_node_or_null("/root/GameState") as GameStateData
	if gs == null or i < 0 or i >= gs.songs.size():
		return
	if i >= int(gs.unlocked_gigs):
		map_focus_index = i
		_refresh_tour_map()
		return
	career_selected_index = i
	map_focus_index = i
	gs.current_gig_index = i
	var pending: Dictionary = gs.pending_email as Dictionary
	if int(pending.get("gig_index", -1)) != i:
		gs.pending_email = gs._make_email_for_gig(i)
	gs.save_game()
	_refresh_tour_map()

func _show_only(panel: Panel) -> void:
	career_panel.visible = panel == career_panel
	music_panel.visible = panel == music_panel
	sandbox_panel.visible = panel == sandbox_panel
	settings_panel.visible = panel == settings_panel
	tour_map_panel.visible = panel == tour_map_panel
	shop_panel.visible = panel == shop_panel
	howto_panel.visible = panel == howto_panel
	if panel != music_panel:
		_stop_music()
	if panel != settings_panel:
		reset_confirm_armed = false
		reset_button.text = "Reset Progress"

func _change_career_selection(dir: int) -> void:
	var gs: GameStateData = get_node_or_null("/root/GameState") as GameStateData
	if gs == null:
		return
	var max_idx: int = maxi(0, int(gs.unlocked_gigs) - 1)
	career_selected_index = clampi(career_selected_index + dir, 0, max_idx)
	_refresh_career()

func _refresh_career() -> void:
	var gs: GameStateData = get_node_or_null("/root/GameState") as GameStateData
	if gs == null:
		career_meta_label.text = "Career data unavailable."
		career_title_label.text = ""
		career_body_label.text = ""
		return

	gs._ensure_pending_email()
	var mail: Dictionary = gs.pending_email as Dictionary
	var max_idx: int = maxi(0, int(gs.unlocked_gigs) - 1)
	if not mail.is_empty():
		career_selected_index = clampi(int(mail.get("gig_index", career_selected_index)), 0, max_idx)
	else:
		career_selected_index = clampi(career_selected_index, 0, max_idx)
		if career_selected_index == 0:
			career_selected_index = clampi(int(gs.current_gig_index), 0, max_idx)

	var song: Dictionary = gs.get_song(career_selected_index) as Dictionary
	var venue: String = str(song.get("venue", "Unknown venue"))
	var song_name: String = str(song.get("name", "Set"))
	var from_name: String = "Local Promoter"
	var subject: String = "Gig offer: %s" % venue
	var body: String = "Hey DJ!\n\nWe saw your mixes and want you to play at %s.\nSet: \"%s\".\n\nBring the energy, keep the crowd hyped, and don't fry the amp.\n\n- %s" % [venue, song_name, from_name]
	if not mail.is_empty() and int(mail.get("gig_index", -1)) == career_selected_index:
		from_name = str(mail.get("from", from_name))
		subject = str(mail.get("subject", subject))
		body = str(mail.get("body", body))
	elif career_selected_index < int(gs.unlocked_gigs):
		from_name = "Booking Contact"
		subject = "Booked night: %s" % venue
		body = "Hey DJ!\n\nYou're booked again at %s.\nSet: \"%s\".\n\nYour fame opened this city. Put on a clean show and you'll get invited to even bigger places.\n\n- %s" % [venue, song_name, from_name]

	career_meta_label.text = "Wallet: $%d   |   Fame: %d (%s)\n%s" % [int(gs.money), int(gs.fame), str(gs.fame_title()), str(gs.next_city_unlock_hint())]
	career_title_label.text = "From: %s\nSubject: %s" % [from_name, subject]

	var best: Dictionary = {}
	var best_raw: Variant = gs.best_results.get(song_name, {})
	if best_raw is Dictionary:
		best = best_raw as Dictionary
	var best_line: String = "No previous result yet."
	if not best.is_empty():
		best_line = "Best: %s | Score %d | Acc %d%% | Goals %d/%d" % [str(best.get("rank", "-")), int(best.get("score", 0)), int(best.get("acc", 0)), int(best.get("goals_done", 0)), int(best.get("goals_total", 0))]
	var lock_note: String = ""
	if career_selected_index >= int(gs.unlocked_gigs):
		lock_note = "\n\n[LOCKED] Build more fame with strong performances to unlock this city."

	var est_net: int = int(gs.song_payout_preview(song))
	career_body_label.text = "%s\n\nCity/Venue: %s\nSet: %s\nPay: $%d (tax %d%%)  |  Est. net: $%d\n%s%s" % [
		body,
		venue,
		song_name,
		int(song.get("payout", 0)),
		int(round(float(song.get("tax", 0.0)) * 100.0)),
		est_net,
		best_line,
		lock_note
	]
	career_page_label.text = "City %d/%d  (unlocked %d)" % [career_selected_index + 1, int(gs.songs.size()), int(gs.unlocked_gigs)]
	career_prev_button.disabled = career_selected_index <= 0
	career_next_button.disabled = career_selected_index >= max_idx
	career_accept_button.disabled = career_selected_index >= int(gs.unlocked_gigs)
	career_accept_button.text = "Accept Gig" if career_selected_index < int(gs.unlocked_gigs) else "Locked"

func _on_career_accept_pressed() -> void:
	var gs: GameStateData = get_node_or_null("/root/GameState") as GameStateData
	if gs == null:
		return
	if career_selected_index >= int(gs.unlocked_gigs):
		return
	gs.current_gig_index = career_selected_index
	var mail: Dictionary = gs.pending_email as Dictionary
	if not mail.is_empty() and int(mail.get("gig_index", -1)) == career_selected_index:
		gs.pending_email = {}
		gs.save_game()
	gs.sandbox_mode = false
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

# ---- Music ----

func _setup_music_player() -> void:
	var stream: AudioStreamGenerator = AudioStreamGenerator.new()
	stream.mix_rate = music_sample_rate
	stream.buffer_length = 0.5
	music_player.stream = stream

func _refresh_music_panel() -> void:
	var gs: GameStateData = get_node_or_null("/root/GameState") as GameStateData
	if gs == null:
		return
	selected_music_index = clampi(selected_music_index, 0, maxi(0, int(gs.songs.size()) - 1))
	var song: Dictionary = gs.get_song(selected_music_index) as Dictionary
	music_track_label.text = "%s  -  %s" % [str(song.get("name", "Track")), str(song.get("venue", "Venue"))]
	music_info_label.text = "BPM %d  |  Length %ds  |  Career payout $%d" % [int(round(float(song.get("bpm", 120.0)))), int(song.get("length", 0)), int(song.get("payout", 0))]
	var length: float = maxf(1.0, float(song.get("length", 60.0)))
	music_progress.value = clampf(music_elapsed / length, 0.0, 1.0)
	music_status_label.text = "Playing preview..." if music_playing else "Ready to preview"
	music_play_stop_button.text = "Stop" if music_playing else "Play"

func _change_music(dir: int) -> void:
	var gs: GameStateData = get_node_or_null("/root/GameState") as GameStateData
	if gs == null:
		return
	var count: int = int(gs.songs.size())
	if count <= 0:
		return
	selected_music_index = wrapi(selected_music_index + dir, 0, count)
	music_elapsed = 0.0
	music_phase = 0.0
	if music_playing:
		_start_music_playback()
	_refresh_music_panel()

func _toggle_music_play() -> void:
	if music_playing:
		_stop_music()
	else:
		_start_music_playback()
	_refresh_music_panel()

func _start_music_playback() -> void:
	music_player.stop()
	music_player.play()
	music_playback = music_player.get_stream_playback() as AudioStreamGeneratorPlayback
	music_phase = 0.0
	music_elapsed = 0.0
	music_playing = true

func _stop_music() -> void:
	music_playing = false
	music_playback = null
	music_player.stop()
	music_elapsed = 0.0
	music_phase = 0.0
	music_progress.value = 0.0
	if music_status_label:
		music_status_label.text = "Ready to preview"
	if music_play_stop_button:
		music_play_stop_button.text = "Play"

func _fill_music_buffer() -> void:
	if music_playback == null:
		return
	var gs: GameStateData = get_node_or_null("/root/GameState") as GameStateData
	if gs == null:
		return
	var song: Dictionary = gs.get_song(selected_music_index) as Dictionary
	var bpm: float = float(song.get("bpm", 120.0))
	var base_note: float = float(song.get("base_note", 55.0))
	var pattern: Array = song.get("pattern", [0, 0, 7, 0, 5, 0, 7, 12]) as Array
	var length: float = maxf(1.0, float(song.get("length", 60.0)))
	var frames: int = music_playback.get_frames_available()
	var i: int = 0
	while i < frames:
		var t: float = music_elapsed
		var beat: float = t * bpm / 60.0
		var step: int = int(floor(beat)) % maxi(1, pattern.size())
		var note_offset: float = float(pattern[step])
		var freq: float = base_note * pow(2.0, note_offset / 12.0)
		var bass_freq: float = base_note * 0.5
		var env: float = pow(1.0 - fmod(beat, 1.0), 2.5)
		var pad: float = sin(TAU * freq * 0.5 * t) * 0.05
		var lead: float = sin(TAU * freq * t + sin(TAU * 4.0 * t) * 0.5) * 0.10 * (0.35 + env * 0.65)
		var bass: float = sin(TAU * bass_freq * t) * 0.12
		var kick_t: float = fmod(beat, 1.0)
		var kick: float = sin(TAU * 52.0 * t * (1.0 - kick_t * 0.35)) * exp(-kick_t * 10.0) * 0.14
		var sample: float = clampf((pad + lead + bass + kick) * 0.8, -1.0, 1.0)
		music_playback.push_frame(Vector2(sample, sample))
		music_phase += 1.0 / music_sample_rate
		music_elapsed += 1.0 / music_sample_rate
		if music_elapsed >= length:
			music_elapsed = 0.0
			music_phase = 0.0
		i += 1
	music_progress.value = clampf(music_elapsed / length, 0.0, 1.0)

# ---- Settings ----

func _sync_settings_ui() -> void:
	var bus: int = AudioServer.get_bus_index("Master")
	var vol_db: float = AudioServer.get_bus_volume_db(bus)
	var vol_pct: int = int(round(db_to_linear(vol_db) * 100.0))
	if volume_slider != null:
		volume_slider.value = clampi(vol_pct, 0, 100)
	if volume_label != null:
		volume_label.text = "Master Volume: %d%%" % clampi(vol_pct, 0, 100)
	if fullscreen_check != null:
		fullscreen_check.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	if vsync_check != null:
		vsync_check.button_pressed = DisplayServer.window_get_vsync_mode() != DisplayServer.VSYNC_DISABLED
	_populate_resolution_options()
	_populate_quality_options()

func _populate_resolution_options() -> void:
	if resolution_option == null:
		return
	resolution_option.clear()
	var sizes: Array[Vector2i] = [
		Vector2i(1280, 720),
		Vector2i(1600, 900),
		Vector2i(1920, 1080),
		Vector2i(2560, 1440)
	]
	var current: Vector2i = DisplayServer.window_get_size()
	var selected: int = 0
	for i: int in range(sizes.size()):
		var s: Vector2i = sizes[i]
		var label: String = "%d x %d" % [s.x, s.y]
		if s.x == 1600 and s.y == 900:
			label += " (default)"
		resolution_option.add_item(label)
		resolution_option.set_item_metadata(i, s)
		if s == current:
			selected = i
	# if current isn't in list, add it
	var found_current: bool = false
	for i2: int in range(sizes.size()):
		if sizes[i2] == current:
			found_current = true
			break
	if not found_current:
		var idx: int = resolution_option.item_count
		resolution_option.add_item("%d x %d (current)" % [current.x, current.y])
		resolution_option.set_item_metadata(idx, current)
		selected = idx
	resolution_option.select(selected)

func _populate_quality_options() -> void:
	if quality_option == null:
		return
	quality_option.clear()
	quality_option.add_item("Low")
	quality_option.add_item("Medium")
	quality_option.add_item("High")
	# heuristic default
	quality_option.select(2)

func _on_volume_changed(value: float) -> void:
	var bus: int = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(0.001, value / 100.0)))
	if volume_label != null:
		volume_label.text = "Master Volume: %d%%" % int(value)

func _on_fullscreen_toggled(pressed: bool) -> void:
	if pressed:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func _on_vsync_toggled(pressed: bool) -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if pressed else DisplayServer.VSYNC_DISABLED)

func _on_apply_display_pressed() -> void:
	# resolution (windowed mode only; fullscreen keeps display size)
	if resolution_option != null and resolution_option.get_selected() >= 0:
		var meta: Variant = resolution_option.get_item_metadata(resolution_option.get_selected())
		if meta is Vector2i:
			var size: Vector2i = meta as Vector2i
			if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_FULLSCREEN:
				DisplayServer.window_set_size(size)
				# center-ish: best effort
				var screen: int = DisplayServer.window_get_current_screen()
				var screen_pos: Vector2i = DisplayServer.screen_get_position(screen)
				var screen_size: Vector2i = DisplayServer.screen_get_size(screen)
				var pos: Vector2i = screen_pos + (screen_size - size) / 2
				DisplayServer.window_set_position(pos)

	# quality preset
	if quality_option != null:
		var q: int = quality_option.get_selected()
		match q:
			0:
				ProjectSettings.set_setting("rendering/2d/snap/snap_2d_transforms_to_pixel", true)
				ProjectSettings.set_setting("rendering/2d/snap/snap_2d_vertices_to_pixel", true)
			1:
				ProjectSettings.set_setting("rendering/2d/snap/snap_2d_transforms_to_pixel", false)
				ProjectSettings.set_setting("rendering/2d/snap/snap_2d_vertices_to_pixel", false)
			_:
				ProjectSettings.set_setting("rendering/2d/snap/snap_2d_transforms_to_pixel", false)
				ProjectSettings.set_setting("rendering/2d/snap/snap_2d_vertices_to_pixel", false)

	_sync_settings_ui()

func _on_reset_pressed() -> void:
	var gs: GameStateData = get_node_or_null("/root/GameState") as GameStateData
	if gs == null:
		return
	if not reset_confirm_armed:
		reset_confirm_armed = true
		reset_button.text = "Click again to confirm reset"
		return
	gs.reset_save()
	reset_confirm_armed = false
	reset_button.text = "Reset Progress"
	_refresh()
	if career_panel.visible:
		_refresh_career()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if tour_map_panel.visible:
			_on_career_pressed()
		elif career_panel.visible or music_panel.visible or settings_panel.visible:
			_show_main()
