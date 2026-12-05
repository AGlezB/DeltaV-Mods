extends "res://harness/suite.gd"

# HideStarfield: a Hide Starfield switch in the game's Accessibility settings hides the starry sky wherever it shows.
# The game's settings: instances of the game's Settings.gd (with the mod, its extension), out of the tree, reading and
# writing a file in the suite's own project (settingsPath), with the game's input actions added first, as its
# project.godot has them, so its keymap code finds them. The Settings autoload stays the stub, so its cfg gets the mod's
# entry as the extended autoload makes it (Shared.gd ensureEntry). The sky: the game's sfx/GalaxyBackground.gd (with
# the mod, its extension) in copies of the asteroid field (AsteroidField.tscn) under scene roots marked by their
# filename, the ring scene's and the title screen's, driven by the stub's cfg and settingsChanged, as the game's
# autoload drives it. The screen: a popup on the game's menu/SettingsLayer.gd (with the mod, its extension) holding the
# Accessibility tab's node path, with the game's switches (menu/SteamingMode.gd: Music Visual Cues and Reduce
# Flickering) and the DLC's box after them. The control checks run on the game's own scripts: with the mod loaded, the
# bases of its extensions.

const SETTINGS_FILE = "res://starfield_settings.cfg" # the game's settings file during the suite, in its own project
const TAB = "CenterContainer/TabHintContainer/TabsWithGamepadControl/SETTINGS_ACCESSIBILITY/MarginContainer/VBoxContainer"
const SWITCH = "res://menu/SteamingMode.gd"
const RING_SCENE = "res://Game.tscn"
const TITLE_SCENE = "res://TitleScreen.tscn"

# The mod's row, as SettingsScreen.gd names it, and its text's key and English text (i18n/en.po).
const ROW_NAME = "HideStarfield"
const ROW_TEXT = "HIDESTARFIELD_HIDE_STARFIELD"
const ROW_ENGLISH = "Hide Starfield"

var signals = 0
var made = []

func run():
	removeSettingsFile()
	var mod = hasMod("HideStarfield")
	var skyScript = load("res://sfx/GalaxyBackground.gd")
	var screenScript = load("res://menu/SettingsLayer.gd")
	var settingsScript = load("res://Settings.gd")
	var host = Control.new()
	host.rect_size = Vector2(1600, 900)
	add_child(host)

	# Control: the game's own scripts.
	var gameSky = makeSky(RING_SCENE, bottom(skyScript))
	var gameScreen = makeScreen(bottom(screenScript), host)
	var gameSettings = newSettings(bottom(settingsScript))
	gameSettings.loadFromFile()
	gameSettings.saveToFile()
	yield(frames(2), "completed")
	check("control: the game's sky shows with the game's default settings", gameSky.visible and gameSky.is_processing())
	check("control: the game's Accessibility tab has no Hide Starfield row", gameScreen.get_node(TAB).get_child_count() == 3 and gameScreen.get_node(TAB).get_node_or_null(ROW_NAME) == null)
	check("control: the game's settings file holds only the game's sections", not readFile().get_sections().has("AGlezB.HideStarfield") and readFile().has_section("display"))
	gameScreen.queue_free()
	removeSettingsFile()
	if not mod:
		return cleanup()

	var shared = load("res://HideStarfield/Shared.gd")
	var id = shared.modId()
	var key = shared.KEY
	check("the game's Settings.gd, GalaxyBackground.gd and SettingsLayer.gd got the mod's extensions", settingsScript.get_base_script() != null and skyScript.get_base_script() != null and screenScript.get_base_script() != null)
	check("the mod's id, from the manifest", id == "AGlezB.HideStarfield")

	# The game's settings: the entry loaded and saved with them.
	var first = newSettings(settingsScript)
	first.loadFromFile()
	var entry = first.cfg.get(id)
	check("a first start (no settings file): the entry in cfg, the switch off, with the format and mod versions", entry is Dictionary and same(entry, {key: false, "formatVersion": shared.FORMAT_VERSION, "modVersion": shared.modVersion()}), entry)
	first.saveToFile()
	var file = readFile()
	check("saved by the game with its own settings: the entry's section in the file, beside the game's", file.get_value(id, key, null) == false and file.get_value(id, "formatVersion", null) == shared.FORMAT_VERSION and file.get_value(id, "modVersion", null) == shared.modVersion() and file.has_section("display"))
	first.cfg[id][key] = true
	first.saveToFile()
	var second = newSettings(settingsScript)
	signals = 0
	second.loadFromFile()
	check("the next start reads the switch back on, and tells (settingsChanged)", shared.isOnIn(second.cfg) and signals == 1, signals)
	second.cfg[id][key] = false
	signals = 0
	second.loadFromFile()
	check("Cancel (the file loaded again) puts an unsaved change back, and tells, which the game's applySettings may not", shared.isOnIn(second.cfg) and signals == 1, signals)
	signals = 0
	second.loadFromFile()
	check("loading again with nothing changed tells nothing", signals == 0, signals)
	file = readFile()
	file.set_value("display", "lights", 0.5)
	file.set_value(id, key, "yes")
	file.set_value(id, "formatVersion", "x")
	file.set_value(id, "modVersion", 7)
	file.save(SETTINGS_FILE)
	var third = newSettings(settingsScript)
	third.loadFromFile()
	check("a hand-edited switch that isn't a bool loads as off, the versions as the mod's", same(third.cfg[id], {key: false, "formatVersion": shared.FORMAT_VERSION, "modVersion": shared.modVersion()}), third.cfg[id])
	check("the game's own settings still load from the file", third.cfg.display.lights == 0.5, third.cfg.display.lights)
	file.set_value(id, key, true)
	file.save(SETTINGS_FILE)
	third.cfg[id] = "broken"
	third.loadFromFile()
	check("an entry in cfg that isn't a dictionary is made again, and read", third.cfg[id] is Dictionary and third.cfg[id].get(key) == true, third.cfg[id])
	var bare = {"display": {}}
	check("reading never writes: a cfg without the entry reads off and stays as it was", shared.isOnIn(bare) == false and same(bare, {"display": {}}) and shared.isOnIn(null) == false)

	# The sky, driven by the game's settings (the stub's cfg, given the entry as the extended autoload makes it).
	shared.ensureEntry(Settings.cfg)
	var ring = makeSky(RING_SCENE, skyScript)
	var title = makeSky(TITLE_SCENE, skyScript)
	yield(frames(2), "completed")
	check("switch off: the sky shows, in a dive and on the title screen", ring.visible and ring.is_processing() and title.visible and title.is_processing())
	setSwitch(id, key, true)
	check("switch on: the sky hidden at once in both, and no longer processing", not ring.visible and not ring.is_processing() and not title.visible and not title.is_processing())
	var late = makeSky(RING_SCENE, skyScript)
	check("a sky made while the switch is on starts hidden", not late.visible and not late.is_processing())
	setSwitch(id, key, false)
	check("switch off: the sky back in both, processing again", ring.visible and ring.is_processing() and title.visible and late.visible)
	Settings.cfg.display.postprocessing = false
	Settings.emit_signal("settingsChanged")
	check("switch off, Postprocessing off: the game still hides the sky", not ring.visible and not title.visible)
	Settings.cfg.display.postprocessing = true
	Settings.emit_signal("settingsChanged")
	check("Postprocessing on again: the sky back", ring.visible)
	setSwitch(id, key, "yes")
	check("a switch that isn't a bool counts as off", ring.visible and title.visible)
	setSwitch(id, key, false)

	# The screen.
	var screen = makeScreen(screenScript, host)
	var tab = screen.get_node(TAB)
	var reduce = tab.get_node("ReduceFlickering")
	var row = tab.get_node_or_null(ROW_NAME)
	check("the Accessibility tab gets the mod's row", row != null)
	if row == null:
		return cleanup()
	check("right under Reduce Flickering, before the DLC's box", row.get_index() == reduce.get_index() + 1 and tab.get_child(row.get_index() + 1).name == "MarginContainer")
	check("only one row added", tab.get_child_count() == 4)
	check("a copy of the game's switch: its script, size flags and alignment", row.get_script() == reduce.get_script() and row.size_flags_horizontal == reduce.size_flags_horizontal and row.align == reduce.align)
	check("bound to the mod's entry in the game's settings", row.section == id and row.setting == key)
	check("Reduce Flickering left as it was", reduce.name == "ReduceFlickering" and reduce.section == "display" and reduce.setting == "reduceFlicker" and reduce.text == "SETTINGS_REDUCE_FLICKER")
	check("no tooltip, as the game's switches there", row.hint_tooltip == "")
	check("its text: the mod's key, shown in English", row.text == ROW_TEXT and tr(ROW_TEXT) == ROW_ENGLISH, tr(ROW_TEXT))
	var locale = TranslationServer.get_locale()
	TranslationServer.set_locale("de")
	check("in a language without its own texts, English", tr(ROW_TEXT) == ROW_ENGLISH, tr(ROW_TEXT))
	TranslationServer.set_locale(locale)
	var other = makeScreen(screenScript, host, false)
	check("a screen without Reduce Flickering (another layout): no row, nothing else changed", other.get_node(TAB).get_node_or_null(ROW_NAME) == null and other.get_node(TAB).get_child_count() == 2)
	other.queue_free()

	screen.popup()
	yield(idle(2), "completed")
	check("shown: the row shows the switch off", not row.pressed)
	row.pressed = true
	check("pressed: the switch on in the game's settings, the sky hidden at once", shared.isOn() and not ring.visible and not title.visible)
	check("pressed: Reduce Flickering's setting untouched", Settings.cfg.display.reduceFlicker == false)
	row.pressed = false
	check("released: the switch off, the sky back", not shared.isOn() and ring.visible and title.visible)
	screen.hide()
	Settings.cfg[id][key] = true
	screen.popup()
	yield(idle(2), "completed")
	check("shown again: the row shows the stored value", row.pressed)
	row.pressed = false
	Settings.emit_signal("settingsChanged")

	# With a gamepad.
	reduce.grab_focus()
	yield(tapJoy(JOY_DPAD_DOWN), "completed")
	check("gamepad: the D-pad goes down from Reduce Flickering to the row", host.get_focus_owner() == row, host.get_focus_owner())
	yield(tapJoy(JOY_BUTTON_0), "completed")
	check("gamepad: A switches it on, the sky hidden", shared.isOn() and row.pressed and not ring.visible)
	yield(tapJoy(JOY_BUTTON_0), "completed")
	check("gamepad: A again switches it off, the sky back", not shared.isOn() and not row.pressed and ring.visible)
	yield(tapJoy(JOY_DPAD_UP), "completed")
	check("gamepad: the D-pad goes up from the row to Reduce Flickering", host.get_focus_owner() == reduce, host.get_focus_owner())
	screen.hide()
	cleanup()

func cleanup():
	for node in made:
		if is_instance_valid(node):
			node.free()
	made.clear()
	removeSettingsFile()

# The game's own script: the bottom of the script chain, whatever extends it.
func bottom(script):
	while script.get_base_script() != null:
		script = script.get_base_script()
	return script

# An instance of the game's settings script out of the tree, on the suite's file. The game binds these actions in its
# project.godot (Settings.gd inputs, which loadKeymapFromConfig reads); the harness's project has none of them.
func newSettings(script):
	var settings = script.new()
	settings.settingsPath = SETTINGS_FILE
	for action in bottom(script).get_script_constant_map().get("inputs", []):
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	settings.connect("settingsChanged", self, "_counted")
	made.append(settings)
	return settings

func _counted():
	signals += 1

func readFile() -> ConfigFile:
	var file = ConfigFile.new()
	file.load(SETTINGS_FILE)
	return file

# The switch set in the game's settings (the stub's cfg) as the screen's switch sets it: the value, then
# settingsChanged.
func setSwitch(id, key, value):
	Settings.cfg[id][key] = value
	Settings.emit_signal("settingsChanged")

# A scene root marked by its filename, holding AsteroidField, holding the sky, as AsteroidField.tscn has it.
func makeSky(path, script):
	var root = Node.new()
	root.filename = path
	var field = Node2D.new()
	field.name = "AsteroidField"
	root.add_child(field)
	var sky = CanvasLayer.new()
	sky.name = "GalaxyBackground"
	sky.set_script(script)
	var direct = ColorRect.new()
	direct.name = "Direct"
	var material = ShaderMaterial.new()
	material.shader = Shader.new()
	direct.material = material
	sky.add_child(direct)
	field.add_child(sky)
	add_child(root)
	made.append(root)
	return sky

# The settings popup with the Accessibility tab's node path and its switches, as menu/SettingsLayer.tscn has them.
func makeScreen(script, parent, withReduce = true):
	var screen = Popup.new()
	screen.name = "SettingsLayer"
	screen.rect_size = Vector2(1200, 700)
	var node = screen
	for part in TAB.split("/"):
		var next = VBoxContainer.new() if part == "VBoxContainer" else Control.new()
		next.name = part
		next.rect_size = Vector2(1100, 600)
		node.add_child(next)
		node = next
	node.add_child(makeSwitch("VisualCues", "SETTINGS_VISUAL_CUE", "visualCue"))
	if withReduce:
		node.add_child(makeSwitch("ReduceFlickering", "SETTINGS_REDUCE_FLICKER", "reduceFlicker"))
	var dlc = MarginContainer.new()
	dlc.name = "MarginContainer"
	dlc.visible = false
	node.add_child(dlc)
	screen.set_script(script)
	parent.add_child(screen)
	return screen

# One of the tab's switches, with the values menu/SettingsLayer.tscn gives it.
func makeSwitch(name, text, setting):
	var button = CheckButton.new()
	button.name = name
	button.text = text
	button.align = Button.ALIGN_CENTER
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.set_script(load(SWITCH))
	button.setting = setting
	button.section = "display"
	return button

func idle(count = 1):
	for i in count:
		yield(get_tree(), "idle_frame")

# A press and release of a gamepad button (JOY_*), as Input delivers a player's: the actions it is bound to follow
# (Godot's defaults: the D-pad moves the focus, button 0 is ui_accept), then the focused control gets it. Input hands
# parsed events on at the next frame, so this waits for it.
func tapJoy(button):
	yield(get_tree(), "idle_frame")
	for pressed in [true, false]:
		var event = InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = pressed
		Input.parse_input_event(event)
	yield(get_tree(), "idle_frame")

# With the mods' zips mounted as resource packs, a Directory opened on res:// sees the packs, read-only: it neither
# finds nor removes the file, which ConfigFile writes to the project folder. Opened on that folder's own path, it does.
func removeSettingsFile():
	var dir = Directory.new()
	if dir.open(ProjectSettings.globalize_path(SETTINGS_FILE.get_base_dir())) == OK and dir.file_exists(SETTINGS_FILE.get_file()):
		dir.remove(SETTINGS_FILE.get_file())
