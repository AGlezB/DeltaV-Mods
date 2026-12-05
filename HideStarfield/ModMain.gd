extends Node

# Installed here, in _init: GameSettings.gd extends the Settings autoload, which the engine creates after this
# runs, so the autoload itself gets the extended script. The texts are a .po file loaded with load(), as the game
# loads its own (project.godot, locale/translations): the mod loader's addTranslationsFromCSV reads nothing from a
# mod's zip.
func _init(modLoader = null):
	if modLoader != null:
		modLoader.installScriptExtension("res://HideStarfield/Code.gd")
		modLoader.installScriptExtension("res://HideStarfield/GameSettings.gd")
		modLoader.installScriptExtension("res://HideStarfield/SettingsScreen.gd")
		TranslationServer.add_translation(load("res://HideStarfield/i18n/en.po"))
