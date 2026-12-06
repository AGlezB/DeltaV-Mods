extends "res://hud/LIDAR.gd"

# The LIDAR's ping for sensor contacts plays louder by the boost set on the slider "LIDAR ping boost" in the game's
# Accessibility settings (SettingsScreen.gd), one value for the whole game, kept in the game's settings (Shared.gd).
# The ping is the LIDAR's Bleep (soundBleep), on every ship's HUD and on the Tuning and Equipment previews. The boost
# is applied by the bus its player plays on (Shared.gd route), so the game's own way of playing it is kept: its volume
# and pitch for each distance, and the switch "Audible feedback for sensor contacts" in the ship's Tuning.

const LidarLouderPing = preload("res://LidarLouderPing/Shared.gd")

# The game's _ready runs first (Godot runs it at every level of the script chain, base first), so soundBleep is set.
# The boost applies at once when the settings change: the slider applies the game's settings when moved, and Cancel
# loads them back (Settings.gd settingsChanged), also from the pause menu in a dive.
func _ready():
	Settings.connect("settingsChanged", self, "_routeLouderPing")
	_routeLouderPing()

func _routeLouderPing():
	LidarLouderPing.route(soundBleep, LidarLouderPing.boostDb())
