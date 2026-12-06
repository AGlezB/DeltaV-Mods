extends "res://harness/suite.gd"

# LidarLouderPing: the LIDAR's ping for sensor contacts (the `Bleep` child of the game's hud/LIDAR.gd) plays through a
# bus of the mod's, which sends to the ping's own bus with the boost set on the slider "LIDAR ping boost" in the game's
# Accessibility settings, kept in the game's settings. The LIDARs: hidden LIDARs built in code around the game's
# LIDAR.gd (with the mod, its extension), with a `Bleep` on the game's PitchAdjustedAudio.gd, under stubs of the HUD and
# the ship; the buses are the game's (its default_bus_layout.tres, copied by run.ps1). The game's settings: instances of
# the game's Settings.gd (with the mod, its extension), out of the tree, reading and writing a file in the suite's own
# project (settingsPath), as in the starfield suite; the Settings autoload stays the stub, whose cfg gets the mod's entry
# as the extended autoload makes it (Shared.gd ensureEntry), and whose settingsChanged the LIDARs follow. The screen: a
# popup on the game's menu/SettingsLayer.gd (with the mod, its extension) holding the Accessibility tab's node path, with
# the game's switches (menu/SteamingMode.gd) and the DLC's box after them, and the Settings tab's grid with its
# Double-press sensitivity row (a label and the game's menu/Details.gd slider), as menu/SettingsLayer.tscn has them.
# The demo: the slider's, on a clock of the suite's (harness/lidar_demo.gd). The mod's constants are read from the mod,
# so any value of them passes. With HideStarfield too (both extend Settings.gd and SettingsLayer.gd), the same checks
# pass. The control checks run on the game's own scripts: with the mod loaded, the bases of its extensions.

const SETTINGS_FILE = "res://lidar_settings.cfg" # the game's settings file during the suite, in its own project
const TABS = "CenterContainer/TabHintContainer/TabsWithGamepadControl"
const TAB = TABS + "/SETTINGS_ACCESSIBILITY/MarginContainer/VBoxContainer"
const SETTINGS_TAB = TABS + "/MENU_SETTINGS"
const GRID = SETTINGS_TAB + "/MarginContainer/VBoxContainer/GridContainer"
const SWITCH = "res://menu/SteamingMode.gd"
const SLIDER = "res://menu/Details.gd"
const LIDAR_SCENE = "res://hud/components/LIDAR.tscn"
const DEMO = "res://LidarLouderPing/PingDemo.gd"
const DLC_MARGIN = 14 # the DLC box's top margin (menu/SettingsLayer.tscn custom_constants/margin_top)
const AUDIBLE = "TUNE_AUDIO_LIDAR" # the LIDAR's sound switch in the ship's Tuning
const STEP = 1.0 / 60.0 # the frame time the demo is driven with; a ping can come up to a frame late, and a sequence's delays add up

# The mod's row, as SettingsScreen.gd names it, and its texts' keys and English label (i18n/en.po).
const ROW_NAME = "LidarLouderPing"
const ROW_TEXT = "LIDARLOUDERPING_BOOST"
const ROW_HINT = "LIDARLOUDERPING_BOOST_HINT"
const ROW_ENGLISH = "LIDAR ping boost"

var signals = 0
var made = []

func run():
	removeSettingsFile()
	var mod = hasMod("LidarLouderPing")
	var lidarScript = load("res://hud/LIDAR.gd")
	var settingsScript = load("res://Settings.gd")
	var screenScript = load("res://menu/SettingsLayer.gd")
	if AudioServer.get_bus_index("ShipBowels") == -1 or AudioServer.get_bus_index("SFX") == -1:
		printerr("HARNESS ERROR: the game's buses are missing (default_bus_layout.tres)")
		return
	var host = Control.new()
	host.rect_size = Vector2(1600, 900)
	add_child(host)
	made.append(host)

	# Control: the game's own scripts.
	var buses = AudioServer.bus_count
	var control = make("ShipBowels", bottom(lidarScript))
	var gameScreen = makeScreen(bottom(screenScript), host)
	var gameSettings = newSettings(bottom(settingsScript))
	gameSettings.loadFromFile()
	gameSettings.saveToFile()
	yield(frames(1), "completed")
	check("control: the game's ping is its Bleep child", control.soundBleep == control.get_node("Bleep"))
	check("control: without the mod the ping stays on ShipBowels, and no bus is added", control.soundBleep.bus == "ShipBowels" and AudioServer.bus_count == buses, control.soundBleep.bus)
	check("control: the game's Accessibility tab has no LIDAR ping boost row", gameScreen.get_node(TAB).get_node_or_null(ROW_NAME) == null and gameScreen.get_node(TAB).get_child_count() == 3)
	check("control: the game's settings file holds only the game's sections", not readFile().has_section("AGlezB.LidarLouderPing") and readFile().has_section("gameplay"))
	gameScreen.free()
	removeSettingsFile()
	if not mod:
		return cleanup()

	var shared = load("res://LidarLouderPing/Shared.gd")
	var id = shared.modId()
	var key = shared.KEY
	var boostDefault = shared.DEFAULT
	var boostMin = shared.MIN
	var boostMax = shared.MAX
	var boostMid = stepped(shared, (boostMin + boostMax) / 2.0)
	var suffix = shared.BUS_SUFFIX
	var louder = "ShipBowels" + suffix
	check("the game's LIDAR.gd, Settings.gd and SettingsLayer.gd got the mod's extensions", lidarScript.get_base_script() != null and settingsScript.get_base_script() != null and screenScript.get_base_script() != null)
	check("the mod's id, from the manifest", id == "AGlezB.LidarLouderPing", id)

	# The game's settings: the boost loaded and saved with them.
	var first = newSettings(settingsScript)
	first.loadFromFile()
	var entry = first.cfg.get(id)
	check("a first start (no settings file): the entry in cfg, the boost at its default, with the format and mod versions", entry is Dictionary and same(entry, {key: boostDefault, "formatVersion": shared.FORMAT_VERSION, "modVersion": shared.modVersion()}), entry)
	first.saveToFile()
	var file = readFile()
	check("saved by the game with its own settings: the entry's section in the file, beside the game's", same(file.get_value(id, key, null), boostDefault) and file.get_value(id, "formatVersion", null) == shared.FORMAT_VERSION and file.get_value(id, "modVersion", null) == shared.modVersion() and file.has_section("gameplay"))
	first.cfg[id][key] = boostMid
	first.saveToFile()
	var second = newSettings(settingsScript)
	signals = 0
	second.loadFromFile()
	check("the next start reads the boost back, and tells (settingsChanged)", shared.boostDbIn(second.cfg) == boostMid and signals == 1, "%s, %d" % [shared.boostDbIn(second.cfg), signals])
	second.cfg[id][key] = boostMax
	signals = 0
	second.loadFromFile()
	check("Cancel (the file loaded again) puts an unsaved change back, and tells, which the game's applySettings may not", shared.boostDbIn(second.cfg) == boostMid and signals == 1, "%s, %d" % [shared.boostDbIn(second.cfg), signals])
	signals = 0
	second.loadFromFile()
	check("loading again with nothing changed tells nothing", signals == 0, signals)
	file = readFile()
	file.set_value("gameplay", "doubleTapTime", 0.3)
	file.set_value(id, key, "loud")
	file.set_value(id, "formatVersion", "x")
	file.set_value(id, "modVersion", 7)
	file.save(SETTINGS_FILE)
	var third = newSettings(settingsScript)
	third.loadFromFile()
	check("a hand-edited boost that isn't a number loads as the default, the versions as the mod's", same(third.cfg[id], {key: boostDefault, "formatVersion": shared.FORMAT_VERSION, "modVersion": shared.modVersion()}), third.cfg[id])
	check("the game's own settings still load from the file", is_equal_approx(third.cfg.gameplay.doubleTapTime, 0.3), third.cfg.gameplay.doubleTapTime)
	file.set_value(id, key, boostMax + 100)
	file.save(SETTINGS_FILE)
	third.loadFromFile()
	check("a hand-edited boost above the range loads as the top", same(third.cfg[id][key], boostMax), third.cfg[id][key])
	file.set_value(id, key, boostMin - 100)
	file.save(SETTINGS_FILE)
	third.loadFromFile()
	check("one below the range loads as the bottom", same(third.cfg[id][key], boostMin), third.cfg[id][key])
	file.set_value(id, key, boostMid)
	file.save(SETTINGS_FILE)
	third.cfg[id] = "broken"
	third.loadFromFile()
	check("an entry in cfg that isn't a dictionary is made again, and read", third.cfg[id] is Dictionary and same(third.cfg[id].get(key), boostMid), third.cfg[id])
	var bare = {"gameplay": {}}
	check("reading never writes: a cfg without the entry reads the default and stays as it was", shared.boostDbIn(bare) == boostDefault and same(bare, {"gameplay": {}}) and shared.boostDbIn(null) == boostDefault)

	# The ping, following the game's settings (the stub's cfg, given the entry as the extended autoload makes it).
	shared.ensureEntry(Settings.cfg)
	var ping = make("ShipBowels")
	var k225 = make("SFX")
	yield(frames(1), "completed")
	check("the LIDAR's Tuning entries are the game's, none added", same(ping.reader.subsystems.keys(), control.reader.subsystems.keys()), ping.reader.subsystems.keys())
	if boostDefault == 0:
		check("at the default of 0 the ping stays on its own bus (ShipBowels, SFX), and no bus is added", ping.soundBleep.bus == "ShipBowels" and k225.soundBleep.bus == "SFX" and AudioServer.bus_count == buses, "%s, %s, %d buses, was %d" % [ping.soundBleep.bus, k225.soundBleep.bus, AudioServer.bus_count, buses])
	else:
		check("by default the ping plays on the mod's bus, with the default boost", ping.soundBleep.bus == louder and busVolume(louder) == boostDefault, "%s, %s" % [ping.soundBleep.bus, busVolume(louder)])
	setBoost(id, key, boostMax)
	check("a boost set in the game's settings applies at once (settingsChanged): the ping on the mod's bus, at the boost", ping.soundBleep.bus == louder and busVolume(louder) == boostMax, "%s, %s" % [ping.soundBleep.bus, busVolume(louder)])
	var own = AudioServer.get_bus_index("ShipBowels")
	var louderIndex = AudioServer.get_bus_index(louder)
	check("the mod's bus sends to the ping's own bus, which comes before it", busSends(louder, "ShipBowels") and louderIndex > own, "%d, %d" % [louderIndex, own])
	check("the mod's bus has no effects", louderIndex != -1 and AudioServer.get_bus_effect_count(louderIndex) == 0)
	check("a ping on SFX (K225, Kitsune) gets a bus sending to SFX", k225.soundBleep.bus == "SFX" + suffix and busSends("SFX" + suffix, "SFX"), k225.soundBleep.bus)
	setBoost(id, key, boostMid)
	check("another boost: the bus's volume follows", busVolume(louder) == boostMid and busVolume("SFX" + suffix) == boostMid, busVolume(louder))
	var late = make("ShipBowels")
	var preview = make("ShipBowels", null, true, null, true)
	yield(frames(2), "completed")
	check("a LIDAR made while the boost is set starts on the mod's bus", late.soundBleep.bus == louder, late.soundBleep.bus)
	check("a preview's LIDAR (Tuning, Equipment) too, and keeps it through its frames (onSetup every frame)", preview.soundBleep.bus == louder, preview.soundBleep.bus)
	ping.ship.setTunedValue("Hud", AUDIBLE, true)
	check("a change in the ship's Tuning (onSetup again) leaves the ping on the mod's bus", ping.soundBleep.bus == louder, ping.soundBleep.bus)
	buses = AudioServer.bus_count
	if boostMin <= 0:
		setBoost(id, key, 0.0)
		check("a boost of 0 puts the ping back on its own bus", ping.soundBleep.bus == "ShipBowels" and k225.soundBleep.bus == "SFX", "%s, %s" % [ping.soundBleep.bus, k225.soundBleep.bus])
		setBoost(id, key, boostMid)
		check("a boost above 0 puts it on the mod's bus again", ping.soundBleep.bus == louder, ping.soundBleep.bus)
	setBoost(id, key, boostMax + 100)
	check("a boost above the range is kept at the top", busVolume(louder) == boostMax, busVolume(louder))
	setBoost(id, key, boostMin - 100)
	check("a boost below the range is kept at the bottom", ping.soundBleep.bus == "ShipBowels" if boostMin <= 0 else busVolume(louder) == boostMin, "%s, %s" % [ping.soundBleep.bus, busVolume(louder)])
	setBoost(id, key, boostMid)
	setBoost(id, key, "loud")
	check("a boost that is not a number gives the default", ping.soundBleep.bus == "ShipBowels" if boostDefault == 0 else busVolume(louder) == boostDefault, "%s, %s" % [ping.soundBleep.bus, busVolume(louder)])
	setBoost(id, key, boostMax)
	var twice = make(louder)
	var silent = make("", null, false)
	yield(frames(1), "completed")
	check("a ping already on the mod's bus is left there (no double boost)", twice.soundBleep.bus == louder, twice.soundBleep.bus)
	if boostMin <= 0:
		setBoost(id, key, 0.0)
		check("at 0 it goes to the bus the mod's sends to", twice.soundBleep.bus == "ShipBowels", twice.soundBleep.bus)
		setBoost(id, key, boostMax)
	check("a LIDAR without a ping does not fail", silent.soundBleep == null)
	check("none of these adds a bus", AudioServer.bus_count == buses, "%d, was %d" % [AudioServer.bus_count, buses])
	check("the switch is on by default", ping.doBleep == true)
	ping.ship.setTunedValue("Hud", AUDIBLE, false)
	check("switching the audible feedback off still stops the ping", ping.doBleep == false)
	ping.ship.setTunedValue("Hud", AUDIBLE, true)
	check("switching it on again brings it back", ping.doBleep == true)

	# The screen. HideStarfield, when loaded too, adds its row under Reduce Flickering, bound to its own entry in the
	# game's settings, which its extension of the autoload makes in the game: here, the suite makes it in the stub's.
	setBoost(id, key, boostDefault)
	var others = 0
	if hasMod("HideStarfield"):
		load("res://HideStarfield/Shared.gd").ensureEntry(Settings.cfg)
		others = 1
	var screen = makeScreen(screenScript, host)
	var tab = screen.get_node(TAB)
	var grid = screen.get_node(GRID)
	var reduce = tab.get_node("ReduceFlickering")
	var box = tab.get_node("MarginContainer")
	var row = tab.get_node_or_null(ROW_NAME)
	check("the Accessibility tab gets the mod's row", row is MarginContainer, row)
	if not (row is MarginContainer):
		return cleanup()
	check("below the game's switches, right before the DLC's box", row.get_index() > reduce.get_index() and row.get_index() == box.get_index() - 1, row.get_index())
	check("only one row added", tab.get_child_count() == 4 + others, tab.get_child_count())
	if others > 0:
		check("with HideStarfield: its row right under Reduce Flickering, the mod's after it", tab.get_child(reduce.get_index() + 1).name == "HideStarfield" and row.get_index() == reduce.get_index() + 2, row.get_index())
	check("set off from the switches above by the DLC box's top margin", row.get_constant("margin_top") == box.get_constant("margin_top"), row.get_constant("margin_top"))
	var cells = row.get_child(0) if row.get_child_count() == 1 else null
	check("holding a grid as the Settings tab's: its columns and size flags", cells is GridContainer and cells.columns == grid.columns and cells.size_flags_horizontal == grid.size_flags_horizontal)
	if not (cells is GridContainer) or cells.get_child_count() != 2:
		return cleanup()
	var gameLabel = grid.get_node("DoubleTapLabel")
	var gameSlider = grid.get_node("DoubleTap")
	var label = cells.get_child(0)
	var slider = cells.get_child(1)
	check("first a copy of Double-press sensitivity's label: the mod's text, with its hint", label is Label and label.text == ROW_TEXT and label.hint_tooltip == ROW_HINT, label)
	check("then a copy of its slider: the game's script, size flags and ticks, with the hint", slider is HSlider and slider.get_script() == gameSlider.get_script() and slider.size_flags_horizontal == gameSlider.size_flags_horizontal and slider.ticks_on_borders == gameSlider.ticks_on_borders and slider.hint_tooltip == ROW_HINT, slider)
	check("bound to the mod's entry in the game's settings, with the mod's range and step", slider.type == id and slider.setting == key and slider.min_value == boostMin and slider.max_value == boostMax and slider.step == shared.STEP)
	check("Double-press sensitivity left as it was", grid.get_child_count() == 2 and gameSlider.type == "gameplay" and gameSlider.setting == "doubleTapTime" and gameSlider.max_value == 1.0 and is_equal_approx(gameSlider.step, 0.1) and gameLabel.text == "SETTINGS_DOUBLE_TAP")
	check("its texts: the mod's keys, shown in English", tr(ROW_TEXT) == ROW_ENGLISH and tr(ROW_HINT) != ROW_HINT, tr(ROW_TEXT))
	var locale = TranslationServer.get_locale()
	TranslationServer.set_locale("de")
	check("in a language without its own texts, English", tr(ROW_TEXT) == ROW_ENGLISH and tr(ROW_HINT) != ROW_HINT, tr(ROW_TEXT))
	TranslationServer.set_locale(locale)
	var demo = null
	for child in slider.get_children():
		if child.get_script() == load(DEMO):
			demo = child
	var lidarScene = load(LIDAR_SCENE).instance()
	var bleep = lidarScene.get_node("Bleep")
	check("the slider holds the demo, with the game's ping (the LIDAR scene's sound and bus), silent", demo != null and demo.stream != null and demo.stream == bleep.stream and demo.bus == bleep.bus and not demo.is_processing(), demo)
	lidarScene.free()
	var noGrid = makeScreen(screenScript, host, false)
	check("a screen without Double-press sensitivity (another layout): no row, nothing else changed", noGrid.get_node(TAB).get_node_or_null(ROW_NAME) == null and noGrid.get_node(TAB).get_child_count() == 3 + others)
	noGrid.free()
	var noBox = makeScreen(screenScript, host, true, false)
	var lastRow = noBox.get_node(TAB).get_node_or_null(ROW_NAME)
	check("a screen without the DLC's box: the row last, with the fallback margin, the box's", lastRow != null and lastRow.get_index() == noBox.get_node(TAB).get_child_count() - 1 and lastRow.get_constant("margin_top") == noBox._LOUDER_PING_TOP_MARGIN_FALLBACK and noBox._LOUDER_PING_TOP_MARGIN_FALLBACK == DLC_MARGIN)
	noBox.free()

	Settings.cfg[id][key] = boostMid
	screen.popup()
	yield(idle(2), "completed")
	check("shown: the slider shows the stored boost", slider.value == boostMid, slider.value)
	check("shown: the grid the margin below the row's top", is_equal_approx(cells.rect_position.y, row.get_constant("margin_top")), cells.rect_position.y)
	slider.value = boostMax
	check("moved: the boost in the game's settings, and the ping at once on the mod's bus at that boost", shared.boostDb() == boostMax and ping.soundBleep.bus == louder and busVolume(louder) == boostMax, "%s, %s, %s" % [shared.boostDb(), ping.soundBleep.bus, busVolume(louder)])
	check("moved: Double-press sensitivity's setting untouched", Settings.cfg.gameplay.doubleTapTime == 0.5, Settings.cfg.gameplay.doubleTapTime)
	if boostMin <= 0:
		slider.value = 0
		check("moved to 0: the ping back on its own bus", shared.boostDb() == 0 and ping.soundBleep.bus == "ShipBowels", "%s, %s" % [shared.boostDb(), ping.soundBleep.bus])

	# The demo: the screen's, put in again on the suite's clock, in the same slider.
	slider.remove_child(demo)
	demo.free()
	demo = load("res://harness/lidar_demo.gd").new()
	slider.add_child(demo)
	var ranges = demo.LOUDER_PING_DEMO_RANGES
	var count = ranges.size()
	var spacing = demo.stream.get_length() + demo.LOUDER_PING_DEMO_GAP
	var period = max(demo.LOUDER_PING_DEMO_INTERVAL, count * spacing)
	slider.value = boostMax
	check("no demo while the slider doesn't have the focus", runDemo(demo, period * 2).empty())
	slider.grab_focus()
	var pings = runDemo(demo, period + (count - 1) * spacing + 2 * count * STEP)
	check("with the focus: two sequences of one ping per demo distance, the first at once", pings.size() == 2 * count and pings[0][0] == 0.0, pings)
	if pings.size() == 2 * count:
		var sounds = true
		var apart = true
		var routed = true
		for i in pings.size():
			var fraction = ranges[i % count]
			sounds = sounds and is_equal_approx(pings[i][1], gameVolume(fraction)) and is_equal_approx(pings[i][2], gamePitch(fraction))
			routed = routed and pings[i][3] == louder
			if i > 0:
				apart = apart and pings[i][0] - pings[i - 1][0] >= spacing - 0.001
		check("each demo ping sounds as the game's for its distance", sounds, pings)
		check("each ping waits for the previous one to end, plus the gap", apart, pings)
		check("a sequence starts every LOUDER_PING_DEMO_INTERVAL (or once the last ended)", abs(pings[count][0] - pings[0][0] - period) <= 2 * count * STEP, "%s, expected %s" % [pings[count][0] - pings[0][0], period])
		check("each through the mod's bus, at the boost", routed and busVolume(louder) == boostMax, pings)
	if boostMin <= 0:
		slider.value = 0
		pings = runDemo(demo, period)
		check("the boost moved to 0 while it plays: the next pings on the game's bus", not pings.empty() and pings[0][3] == "ShipBowels", pings)
	slider.release_focus()
	check("the focus lost: the demo stops", runDemo(demo, period * 2).empty())
	slider.grab_focus()
	pings = runDemo(demo, 2 * STEP)
	check("the focus back: the demo starts again at once, from the far contact", pings.size() == 1 and is_equal_approx(pings[0][1], gameVolume(ranges[0])), pings)
	reduce.grab_focus()
	check("the focus on another control: no demo", runDemo(demo, period * 2).empty())
	slider.grab_focus()
	screen.hide()
	check("the screen closed: no demo", runDemo(demo, period * 2).empty() and not slider.has_focus())

	# With a gamepad.
	screen.popup()
	yield(idle(2), "completed")
	var above = tab.get_child(row.get_index() - 1)
	above.grab_focus()
	yield(tapJoy(JOY_DPAD_DOWN), "completed")
	check("gamepad: the D-pad goes down from the control above (the game's last switch, or another mod's row) to the slider", host.get_focus_owner() == slider, host.get_focus_owner())
	slider.value = boostMin
	yield(tapJoy(JOY_DPAD_RIGHT), "completed")
	check("gamepad: right raises the boost by a step", shared.boostDb() == boostMin + shared.STEP and slider.has_focus(), shared.boostDb())
	yield(tapJoy(JOY_DPAD_LEFT), "completed")
	check("gamepad: left lowers it by a step", shared.boostDb() == boostMin and slider.has_focus(), shared.boostDb())
	yield(tapJoy(JOY_DPAD_UP), "completed")
	check("gamepad: the D-pad goes up from the slider to the control above", host.get_focus_owner() == above, host.get_focus_owner())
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

# A value kept on the mod's step, as the slider keeps it.
func stepped(shared, value):
	return stepify(value - shared.MIN, shared.STEP) + shared.MIN

# A LIDAR as the game's HUD scenes nest it: the reader (HUD) above it, its `Bleep` below on `bus` (the game's
# PitchAdjustedAudio.gd, recording its pings: harness/recording_bleep.gd). Hidden, so it neither draws, renders nor
# scans, which the ping does not need. `reader`: an existing one to share; `preview`: a LIDAR of the Tuning and
# Equipment screens (dynamicConnect).
func make(bus, script = null, withBleep = true, reader = null, preview = false):
	if reader == null:
		var ship = Node2D.new(); ship.set_script(load("res://harness/lidar_ship.gd"))
		add_child(ship)
		reader = Control.new(); reader.set_script(load("res://harness/lidar_reader.gd")); reader.ship = ship
		add_child(reader)
	var lidar = TextureRect.new(); lidar.set_script(script if script != null else load("res://hud/LIDAR.gd"))
	lidar.visible = false
	lidar.dynamicConnect = preview
	if withBleep:
		var bleep = AudioStreamPlayer.new(); bleep.set_script(load("res://harness/recording_bleep.gd"))
		bleep.name = "Bleep"
		bleep.bus = bus
		lidar.add_child(bleep)
	reader.add_child(lidar)
	return lidar

func busSends(busName, to) -> bool:
	var index = AudioServer.get_bus_index(busName)
	return index != -1 and AudioServer.get_bus_send(index) == to

func busVolume(busName):
	var index = AudioServer.get_bus_index(busName)
	return AudioServer.get_bus_volume_db(index) if index != -1 else null

# The boost set in the game's settings (the stub's cfg) as the game's settings tell a change: the value, then
# settingsChanged.
func setBoost(id, key, value):
	Settings.cfg[id][key] = value
	Settings.emit_signal("settingsChanged")

# Runs the demo for `seconds` of its clock, in steps of STEP, calling its _process while it processes, as the engine
# would, and returns each ping it played: [seconds since the start, volume_db, pitch_scale, bus].
func runDemo(demo, seconds) -> Array:
	var pings = []
	var start = demo.clock
	while demo.clock - start < seconds:
		var before = demo.played.size()
		if demo.is_processing():
			demo._process(STEP)
		for i in range(before, demo.played.size()):
			var played = demo.played[i].duplicate()
			played[0] -= start
			pings.append(played)
		demo.clock += STEP
	return pings

# The game's ping for a contact at `fraction` of the LIDAR's range (hud/LIDAR.gd _physics_process).
func gameVolume(fraction):
	return (1 - clamp(fraction, 0, 1)) * - 30 - 10

func gamePitch(fraction):
	return max(1 + 0.5 * (1 - clamp(fraction, 0, 1)), 0.1)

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

# The settings popup with the Accessibility tab's node path, its switches and the DLC's box, and the Settings tab's
# grid with Double-press sensitivity, as menu/SettingsLayer.tscn has them. The Settings tab is hidden, as a tab other
# than the one shown.
func makeScreen(script, parent, withGrid = true, withBox = true):
	var screen = Popup.new()
	screen.name = "SettingsLayer"
	screen.rect_size = Vector2(1200, 700)
	var tab = makePath(screen, TAB)
	tab.add_child(makeSwitch("VisualCues", "SETTINGS_VISUAL_CUE", "visualCue"))
	tab.add_child(makeSwitch("ReduceFlickering", "SETTINGS_REDUCE_FLICKER", "reduceFlicker"))
	if withBox:
		var dlc = MarginContainer.new()
		dlc.name = "MarginContainer"
		dlc.add_constant_override("margin_top", DLC_MARGIN)
		dlc.visible = false
		tab.add_child(dlc)
	if withGrid:
		var grid = makePath(screen, GRID)
		grid.columns = 2
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		screen.get_node(SETTINGS_TAB).visible = false
		var label = Label.new()
		label.name = "DoubleTapLabel"
		label.text = "SETTINGS_DOUBLE_TAP"
		label.hint_tooltip = "SETTINGS_DOUBLE_TAP_HINT"
		grid.add_child(label)
		var slider = HSlider.new()
		slider.name = "DoubleTap"
		slider.hint_tooltip = "SETTINGS_DOUBLE_TAP_HINT"
		slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slider.max_value = 1.0
		slider.step = 0.1
		slider.value = 0.5
		slider.ticks_on_borders = true
		slider.set_script(load(SLIDER))
		slider.type = "gameplay"
		slider.setting = "doubleTapTime"
		grid.add_child(slider)
	screen.set_script(script)
	parent.add_child(screen)
	return screen

# The nodes of `path` under `root`, made where missing: a VBoxContainer or a GridContainer where the scene has one, a
# Control otherwise.
func makePath(root, path):
	var node = root
	for part in path.split("/"):
		var next = node.get_node_or_null(part)
		if next == null:
			if part == "VBoxContainer":
				next = VBoxContainer.new()
			elif part == "GridContainer":
				next = GridContainer.new()
			else:
				next = Control.new()
			next.name = part
			next.rect_size = Vector2(1100, 600)
			node.add_child(next)
		node = next
	return node

# One of the Accessibility tab's switches, with the values menu/SettingsLayer.tscn gives it.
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
# (Godot's defaults: the D-pad moves the focus and a slider's value), then the focused control gets it. Input hands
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
