extends Control
## Main menu controller for NIGHTSHIFT.

@onready var continue_btn: Button = $Center/ContinueBtn
@onready var new_game_btn: Button = $Center/NewGameBtn
@onready var settings_btn: Button = $Center/SettingsBtn
@onready var credits_btn: Button = $Center/CreditsBtn
@onready var exit_btn: Button = $Center/ExitBtn

func _ready() -> void:
	GameState.is_in_game = false
	GameState.set_paused(false)
	continue_btn.disabled = not SaveManager.has_save()
	continue_btn.pressed.connect(_on_continue)
	new_game_btn.pressed.connect(_on_new_game)
	settings_btn.pressed.connect(_on_settings)
	credits_btn.pressed.connect(_on_credits)
	exit_btn.pressed.connect(_on_exit)
	AudioManager.play_ui_click()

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
	pass

func _on_credits() -> void:
	pass

func _on_exit() -> void:
	get_tree().quit()
