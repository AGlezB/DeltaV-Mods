extends "res://Settings.gd"

# Settings.gd is the game's Settings autoload, which keeps the game's settings in cfg, one dictionary per section.
# loadFromFile reads from user://settings.cfg only the keys already in cfg, and saveToFile writes every section, so the
# mod's entry is put in cfg before the game's loop reads it: the game then loads and saves the boost with its own
# settings. The autoload's _ready calls loadFromFile first, and the settings screen calls it on Cancel (menu/
# SettingsLayer.gd cancel), followed by applySettings, which emits settingsChanged only when cfg changed since its own
# last run, so the mod emits one itself when the load changes the boost.

const LidarLouderPing = preload("res://LidarLouderPing/Shared.gd")

func loadFromFile():
	var before = LidarLouderPing.boostDbIn(cfg)
	LidarLouderPing.ensureEntry(cfg)
	.loadFromFile()
	LidarLouderPing.ensureEntry(cfg)
	if LidarLouderPing.boostDbIn(cfg) != before:
		emit_signal("settingsChanged")
