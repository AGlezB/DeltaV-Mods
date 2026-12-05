extends "res://sfx/GalaxyBackground.gd"

# GalaxyBackground.gd is the starry sky: a full-screen shader (sfx/GalaxyBackground.tscn, shader/galaxy.shader) in the
# asteroid field (AsteroidField.tscn), behind every dive, the title screen, the credits and the screensaver. Its
# setup() decides whether it shows (the background the Asteroid Opera DLC picks, Postprocessing, Lights), at _ready and
# on every settingsChanged. While the mod's switch is on, the mod hides it after the game's decision, and stops its
# _process, which only feeds the shader the camera; switched off, the game's decision stands again.

const HideStarfield = preload("res://HideStarfield/Shared.gd")

func setup():
	.setup()
	if HideStarfield.isOn():
		visible = false
		set_process(false)
