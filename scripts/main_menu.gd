extends Control

@onready var wallet_label: Label = %WalletLabel
@onready var gig_label: Label = %GigLabel
@onready var gear_label: Label = %GearLabel
@onready var gig_page_label: Label = %GigPageLabel
@onready var play_button: Button = %PlayButton
@onready var sandbox_button: Button = %SandboxButton
@onready var shop_button: Button = %ShopButton
@onready var howto_button: Button = %HowToButton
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

var selected_shop_item: int = 0
var tutorial_page: int = 0

var tutorial_pages: Array[Dictionary] = [
	{
		"title": "1. YOUR JOB",
		"body": "You are the sound engineer at the loudest concert on Earth.\n\nYour goal: survive the full set.\n\nKeep the CROWD HYPE up and keep the AMP HEAT down.\nIf hype hits 0% the crowd leaves.\nIf heat hits 100% the amp blows up."
	},
	{
		"title": "2. THE KNOB (0-11)",
		"body": "The big knob on the right is your main control.\n\n0-3: Too quiet. The crowd gets bored and hype drops.\n4-7: Safe groove. Hype grows slowly, heat stays cool.\n8-10: Loud and exciting. Big hype, but heat starts rising.\n11: OVERDRIVE! Huge hype and points, but heat rises FAST.\n\nDrag the knob, use mouse wheel, or press keys 0-9.\nPress '-' for 10 and '=' for 11."
	},
	{
		"title": "3. LIVE PROMPTS",
		"body": "During the show, prompts appear on the left panel.\n\nExamples:\n- BUILD THE GROOVE (hold 4-7)  -> keep the knob in that range\n- DROP INCOMING (push 8-10)     -> push it loud\n- CRANK IT TO 11!               -> hit 11 for a big bonus\n- COOL IT DOWN (0-4)            -> lower the knob to vent heat\n\nStay in the asked range until the yellow bar fills.\nNailing prompts gives points and builds COMBO."
	},
	{
		"title": "4. RISK & REWARD",
		"body": "11 is powerful, but dangerous.\n\nUse 11 in short bursts for big moments, then drop back down to cool off.\n\nSPACE = temporary 11 burst (hold it, release to return).\nR = restart the show.\n\nWatch both meters at all times:\n- Pink bar = CROWD HYPE (keep it high)\n- Blue/red bar = AMP HEAT (keep it low)"
	},
	{
		"title": "5. CAREER & SHOP",
		"body": "Play gigs to earn money. Each gig pays out after a small tax.\n\nSpend your cash in the SHOP on upgrades:\n- Cooling Fan: amp heats up slower\n- Crowd Monitor: hype is easier to maintain\n- Booking Agent: better payouts\n\nWin gigs to unlock the next venue.\n\nReady to run the show?"
	}
]

func _ready() -> void:
	play_button.pressed.connect(_on_play_pressed)
	sandbox_button.pressed.connect(_on_sandbox_pressed)
	shop_button.pressed.connect(_on_shop_pressed)
	howto_button.pressed.connect(_on_howto_pressed)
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

	_show_main()
	_refresh()

func _show_main() -> void:
	shop_panel.visible = false
	tutorial_panel.visible = false
	_refresh()

func _refresh() -> void:
	var song: Dictionary = GameState.get_selected_song()
	var est_net: int = GameState.song_payout_preview(song)
	var locked: bool = GameState.current_gig_index >= GameState.unlocked_gigs
	wallet_label.text = "Wallet: $%d" % GameState.money
	gig_label.text = "Selected gig: %s @ %s\nLength: %ds  |  Pay: $%d  |  Tax: %d%%  |  Est. net: $%d%s" % [str(song["name"]), str(song["venue"]), int(song["length"]), int(song["payout"]), int(round(float(song["tax"]) * 100.0)), est_net, "\nLOCKED - clear the previous gig first" if locked else ""]
	gear_label.text = "Gear: %s\nUnlocked gigs: %d/%d" % [GameState.gear_summary(), GameState.unlocked_gigs, GameState.songs.size()]
	gig_page_label.text = "Gig %d/%d" % [GameState.current_gig_index + 1, GameState.songs.size()]
	play_button.text = "PLAY GIG" if not locked else "LOCKED"
	play_button.disabled = locked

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

func _on_quit_pressed() -> void:
	get_tree().quit()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			if shop_panel.visible or tutorial_panel.visible:
				_show_main()
			return
		if event.keycode == KEY_S and not shop_panel.visible and not tutorial_panel.visible:
			_on_shop_pressed()
			return
		if event.keycode == KEY_H and not shop_panel.visible and not tutorial_panel.visible:
			_on_howto_pressed()
			return
		if event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			if not shop_panel.visible and not tutorial_panel.visible:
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
			else:
				_change_gig(-1)
		if event.keycode == KEY_RIGHT:
			if shop_panel.visible:
				_change_shop(1)
			elif tutorial_panel.visible:
				_change_tutorial(1)
			else:
				_change_gig(1)
