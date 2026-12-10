extends Node
## Stillway EN / HU strings.

signal language_changed(code: String)

var language: String = "en"

const STRINGS := {
	"en": {
		"app_name": "STILLWAY",
		"tagline": "EVERY ROAD HAS A STORY.",
		"continue": "Continue",
		"new_game": "New Game",
		"garage": "Garage",
		"settings": "Settings",
		"credits": "Credits",
		"exit": "Exit",
		"resume": "Resume",
		"main_menu": "Main Menu",
		"paused": "Paused",
		"available_jobs": "Jobs",
		"accept_mission": "Accept mission",
		"tap_job": "Tap a job to load the package",
		"no_job": "No active job",
		"package_loaded": "Package loaded",
		"delivered": "Delivered",
		"fuel": "Fuel",
		"condition": "Condition",
		"cash": "Cash",
		"settings_title": "Settings",
		"language": "Language",
		"master": "Master",
		"music": "Music",
		"effects": "Effects",
		"rain": "Rain",
		"close": "Close",
		"new_game_confirm": "Start a new game? Existing progress will be lost.",
		"yes": "Yes",
		"no": "No",
		"version": "v0.3.0",
		"studio": "STILLWAY STUDIOS",
		"kmh": "KM/H",
		"credits_body": "STILLWAY\nNight delivery across Greyford\n\nOffline · Godot 4.3 · Android",
	},
	"hu": {
		"app_name": "STILLWAY",
		"tagline": "MINDEN ÚTNAK VAN TÖRTÉNETE.",
		"continue": "Folytatás",
		"new_game": "Új játék",
		"garage": "Garázs",
		"settings": "Beállítások",
		"credits": "Kreditek",
		"exit": "Kilépés",
		"resume": "Folytatás",
		"main_menu": "Főmenü",
		"paused": "Szünet",
		"available_jobs": "Küldetések",
		"accept_mission": "Küldetés elfogadása",
		"tap_job": "Érintsd meg a küldetést a csomag felvételéhez",
		"no_job": "Nincs aktív küldetés",
		"package_loaded": "Csomag felvéve",
		"delivered": "Kiszállítva",
		"fuel": "Üzemanyag",
		"condition": "Állapot",
		"cash": "Egyenleg",
		"settings_title": "Beállítások",
		"language": "Nyelv",
		"master": "Fő hangerő",
		"music": "Zene",
		"effects": "Effektek",
		"rain": "Eső",
		"close": "Bezárás",
		"new_game_confirm": "Új játék indítása? A mentés elvész.",
		"yes": "Igen",
		"no": "Nem",
		"version": "v0.3.0",
		"studio": "STILLWAY STUDIOS",
		"kmh": "KM/H",
		"credits_body": "STILLWAY\nÉjszakai futárszolgálat Greyfordban\n\nOffline · Godot 4.3 · Android",
	}
}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var code := str(GameState.settings.get("language", "en"))
	if code != "en" and code != "hu":
		code = "en"
	language = code

func t(key: String) -> String:
	var table: Dictionary = STRINGS.get(language, STRINGS["en"])
	if table.has(key):
		return str(table[key])
	var en: Dictionary = STRINGS["en"]
	return str(en.get(key, key))

func set_language(code: String) -> void:
	if code != "en" and code != "hu":
		code = "en"
	language = code
	GameState.settings["language"] = code
	language_changed.emit(code)

func format_money(amount: float) -> String:
	if language == "hu":
		return "%d HUF" % int(amount)
	return "$%.0f" % amount
