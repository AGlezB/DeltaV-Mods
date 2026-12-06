extends Node

# Installed here, in _init: GameSettings.gd extends the Settings autoload, which the engine creates after this runs, so
# the autoload itself gets the extended script. The texts are a .po file loaded with load(), as the game loads its own
# (project.godot, locale/translations). The mod loader's addTranslationsFromCSV reads nothing from a mod's zip: a file
# in a zip reports its end before the first read, and get_csv_line checks for the end first.
func _init(modLoader = null):
	if modLoader != null:
		modLoader.installScriptExtension("res://LidarLouderPing/Code.gd")
		modLoader.installScriptExtension("res://LidarLouderPing/GameSettings.gd")
		modLoader.installScriptExtension("res://LidarLouderPing/SettingsScreen.gd")
		TranslationServer.add_translation(load("res://LidarLouderPing/i18n/en.po"))
