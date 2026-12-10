extends Control
## Stillway main menu — left nav, EN/HU.

@onready var title_label: Label = $LeftCol/Brand/Title
@onready var tag_label: Label = $LeftCol/Brand/Tagline
@onready var continue_btn: Button = $LeftCol/Nav/ContinueBtn
@onready var new_game_btn: Button = $LeftCol/Nav/NewGameBtn
@onready var garage_btn: Button = $LeftCol/Nav/GarageBtn
@onready var settings_btn: Button = $LeftCol/Nav/SettingsBtn
@onready var credits_btn: Button = $LeftCol/Nav/CreditsBtn
@onready var exit_btn: Button = $LeftCol/Nav/ExitBtn
@onready var version_label: Label = $LeftCol/Footer/Version
@onready var studio_label: Label = $LeftCol/Footer/Studio
@onready var settings_panel: Control = $SettingsPanel
@onready var credits_panel: Control = $CreditsPanel
@onready var confirm_panel: Control = $ConfirmPanel
@onready var master_slider: HSlider = $SettingsPanel/Card/VBox/MasterRow/MasterSlider
@onready var music_slider: HSlider = $SettingsPanel/Card/VBox/MusicRow/MusicSlider
@onready var sfx_slider: HSlider = $SettingsPanel/Card/VBox/SfxRow/SfxSlider
@onready var rain_check: CheckButton = $SettingsPanel/Card/VBox/RainCheck
@onready var lang_en: Button = $SettingsPanel/Card/VBox/LangRow/LangEn
@onready var lang_hu: Button = $SettingsPanel/Card/VBox/LangRow/LangHu
@onready var settings_close: Button = $SettingsPanel/Card/VBox/CloseSettings
@onready var credits_close: Button = $CreditsPanel/Card/VBox/CloseCredits
@onready var credits_body: Label = $CreditsPanel/Card/VBox/Body
@onready var confirm_label: Label = $ConfirmPanel/Card/VBox/Msg
@onready var confirm_yes: Button = $ConfirmPanel/Card/VBox/Row/Yes
@onready var confirm_no: Button = $ConfirmPanel/Card/VBox/Row/No

func _ready() -> void:
	GameState.is_in_game = false
	GameState.set_paused(false)
	if Locale:
		Locale.language_changed.connect(_refresh_texts)
	_wire()
	_refresh_texts()
	_style()
	if settings_panel: settings_panel.visible = false
	if credits_panel: credits_panel.visible = false
	if confirm_panel: confirm_panel.visible = false
	continue_btn.disabled = not SaveManager.has_save()

func _wire() -> void:
	continue_btn.pressed.connect(_on_continue)
	new_game_btn.pressed.connect(_on_new_game)
	garage_btn.pressed.connect(_on_garage)
	settings_btn.pressed.connect(_on_settings)
	credits_btn.pressed.connect(_on_credits)
	exit_btn.pressed.connect(_on_exit)
	if settings_close: settings_close.pressed.connect(_close_settings)
	if credits_close: credits_close.pressed.connect(_close_credits)
	if confirm_yes: confirm_yes.pressed.connect(_confirm_new_game)
	if confirm_no: confirm_no.pressed.connect(func(): confirm_panel.visible = false)
	if master_slider:
		master_slider.value = float(GameState.settings.get("master_volume", 0.8)) * 100.0
		master_slider.value_changed.connect(func(v): AudioManager.set_master(v / 100.0))
	if music_slider:
		music_slider.value = float(GameState.settings.get("music_volume", 0.5)) * 100.0
		music_slider.value_changed.connect(func(v): AudioManager.set_music(v / 100.0))
	if sfx_slider:
		sfx_slider.value = float(GameState.settings.get("effects_volume", 0.8)) * 100.0
		sfx_slider.value_changed.connect(func(v): AudioManager.set_effects(v / 100.0))
	if rain_check:
		rain_check.button_pressed = bool(GameState.settings.get("rain_enabled", false))
		rain_check.toggled.connect(func(on): GameState.settings["rain_enabled"] = on; AudioManager.set_rain(on))
	if lang_en: lang_en.pressed.connect(func(): Locale.set_language("en"); _style())
	if lang_hu: lang_hu.pressed.connect(func(): Locale.set_language("hu"); _style())

func _style() -> void:
	StillwayUI.apply_menu_row(continue_btn, true)
	StillwayUI.apply_menu_row(new_game_btn, false)
	StillwayUI.apply_menu_row(garage_btn, false)
	StillwayUI.apply_menu_row(settings_btn, false)
	StillwayUI.apply_menu_row(credits_btn, false)
	StillwayUI.apply_menu_row(exit_btn, false)
	StillwayUI.apply_button(settings_close, StillwayUI.SURFACE2, false)
	StillwayUI.apply_button(credits_close, StillwayUI.SURFACE2, false)
	StillwayUI.apply_button(confirm_yes, StillwayUI.ACCENT, true)
	StillwayUI.apply_button(confirm_no, StillwayUI.SURFACE2, false)
	var is_en := Locale.language == "en"
	StillwayUI.apply_button(lang_en, StillwayUI.SURFACE2 if not is_en else StillwayUI.ACCENT, is_en)
	StillwayUI.apply_button(lang_hu, StillwayUI.SURFACE2 if is_en else StillwayUI.ACCENT, not is_en)
	for b in [continue_btn, new_game_btn, garage_btn, settings_btn, credits_btn, exit_btn]:
		if b:
			b.custom_minimum_size = Vector2(260, 48)
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT

func _refresh_texts() -> void:
	if title_label: title_label.text = Locale.t("app_name")
	if tag_label: tag_label.text = Locale.t("tagline")
	continue_btn.text = "  ▶  " + Locale.t("continue")
	new_game_btn.text = "  +  " + Locale.t("new_game")
	garage_btn.text = "  ▣  " + Locale.t("garage")
	settings_btn.text = "  ⚙  " + Locale.t("settings")
	credits_btn.text = "  i  " + Locale.t("credits")
	exit_btn.text = "  ↩  " + Locale.t("exit")
	if version_label: version_label.text = Locale.t("version")
	if studio_label: studio_label.text = Locale.t("studio")
	if settings_close: settings_close.text = Locale.t("close")
	if credits_close: credits_close.text = Locale.t("close")
	if credits_body: credits_body.text = Locale.t("credits_body")
	if rain_check: rain_check.text = Locale.t("rain")
	if confirm_label: confirm_label.text = Locale.t("new_game_confirm")
	if confirm_yes: confirm_yes.text = Locale.t("yes")
	if confirm_no: confirm_no.text = Locale.t("no")
	if lang_en: lang_en.text = "English"
	if lang_hu: lang_hu.text = "Magyar"
	continue_btn.disabled = not SaveManager.has_save()

func _on_continue() -> void:
	if AudioManager: AudioManager.play_ui_click()
	if SaveManager.load_game():
		get_tree().change_scene_to_file("res://scenes/main/game.tscn")
	else:
		continue_btn.disabled = true

func _on_new_game() -> void:
	if AudioManager: AudioManager.play_ui_click()
	if SaveManager.has_save() and confirm_panel:
		confirm_panel.visible = true
	else:
		_confirm_new_game()

func _confirm_new_game() -> void:
	if confirm_panel: confirm_panel.visible = false
	GameState.reset_to_new_game()
	SaveManager.delete_save()
	get_tree().change_scene_to_file("res://scenes/main/game.tscn")

func _on_garage() -> void:
	if AudioManager: AudioManager.play_ui_click()

func _on_settings() -> void:
	if AudioManager: AudioManager.play_ui_click()
	if settings_panel: settings_panel.visible = true

func _on_credits() -> void:
	if AudioManager: AudioManager.play_ui_click()
	if credits_panel: credits_panel.visible = true

func _close_settings() -> void:
	if settings_panel: settings_panel.visible = false
	SaveManager.save_game()

func _close_credits() -> void:
	if credits_panel: credits_panel.visible = false

func _on_exit() -> void:
	if AudioManager: AudioManager.play_ui_click()
	get_tree().quit()
