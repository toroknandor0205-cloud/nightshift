extends Control
## Main menu — Continue, New Game, Settings, Credits, Exit. All actions work.

@onready var continue_btn: Button = $Center/ContinueBtn
@onready var new_game_btn: Button = $Center/NewGameBtn
@onready var settings_btn: Button = $Center/SettingsBtn
@onready var credits_btn: Button = $Center/CreditsBtn
@onready var exit_btn: Button = $Center/ExitBtn

@onready var settings_panel: Control = $SettingsPanel
@onready var credits_panel: Control = $CreditsPanel
@onready var master_slider: HSlider = $SettingsPanel/Panel/VBox/MasterRow/MasterSlider
@onready var music_slider: HSlider = $SettingsPanel/Panel/VBox/MusicRow/MusicSlider
@onready var sfx_slider: HSlider = $SettingsPanel/Panel/VBox/SfxRow/SfxSlider
@onready var rain_check: CheckButton = $SettingsPanel/Panel/VBox/RainCheck
@onready var settings_close: Button = $SettingsPanel/Panel/VBox/CloseSettings
@onready var credits_close: Button = $CreditsPanel/Panel/VBox/CloseCredits

func _ready() -> void:
	GameState.is_in_game = false
	GameState.set_paused(false)
	continue_btn.disabled = not SaveManager.has_save()
	continue_btn.pressed.connect(_on_continue)
	new_game_btn.pressed.connect(_on_new_game)
	settings_btn.pressed.connect(_on_settings)
	credits_btn.pressed.connect(_on_credits)
	exit_btn.pressed.connect(_on_exit)
	if settings_close:
		settings_close.pressed.connect(_close_settings)
	if credits_close:
		credits_close.pressed.connect(_close_credits)
	if master_slider:
		master_slider.value = float(GameState.settings.get("master_volume", 0.8)) * 100.0
		master_slider.value_changed.connect(_on_master)
	if music_slider:
		music_slider.value = float(GameState.settings.get("music_volume", 0.5)) * 100.0
		music_slider.value_changed.connect(_on_music)
	if sfx_slider:
		sfx_slider.value = float(GameState.settings.get("effects_volume", 0.8)) * 100.0
		sfx_slider.value_changed.connect(_on_sfx)
	if rain_check:
		rain_check.button_pressed = bool(GameState.settings.get("rain_enabled", false))
		rain_check.toggled.connect(_on_rain)
	if settings_panel:
		settings_panel.visible = false
	if credits_panel:
		credits_panel.visible = false
	for b in [continue_btn, new_game_btn, settings_btn, credits_btn, exit_btn]:
		if b:
			b.custom_minimum_size = Vector2(0, 52)

func _on_continue() -> void:
	if SaveManager.load_game():
		get_tree().change_scene_to_file("res://scenes/main/game.tscn")
	else:
		continue_btn.disabled = true

func _on_new_game() -> void:
	GameState.reset_to_new_game()
	SaveManager.delete_save()
	get_tree().change_scene_to_file("res://scenes/main/game.tscn")

func _on_settings() -> void:
	if settings_panel:
		settings_panel.visible = true
	if credits_panel:
		credits_panel.visible = false

func _on_credits() -> void:
	if credits_panel:
		credits_panel.visible = true
	if settings_panel:
		settings_panel.visible = false

func _close_settings() -> void:
	if settings_panel:
		settings_panel.visible = false
	SaveManager.save_game()

func _close_credits() -> void:
	if credits_panel:
		credits_panel.visible = false

func _on_master(v: float) -> void:
	AudioManager.set_master(v / 100.0)

func _on_music(v: float) -> void:
	AudioManager.set_music(v / 100.0)

func _on_sfx(v: float) -> void:
	AudioManager.set_effects(v / 100.0)

func _on_rain(on: bool) -> void:
	GameState.settings["rain_enabled"] = on
	AudioManager.set_rain(on)

func _on_exit() -> void:
	get_tree().quit()
