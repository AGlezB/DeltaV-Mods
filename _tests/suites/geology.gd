extends "res://harness/suite.gd"

# GeologyByMass: with the switch on its OMS tab on, the player's ship judges an identified chunk, for every row of the
# Geologist tab (the HUD's for the info boxes, an arm's, a drone plant's), by the mass of each mineral switched on in
# the mod's tab, against that mineral's least mass, instead of by its value and the row's own mineral switches
# (ships/ship-ctrl.gd isValidMineralTarget, which every system asks with its own row); with Refueling mode, the rows
# also let through chunks the masses refuse, as fuel to refill the remass tank through the ship's MPU up to the target:
# the HUD's and the AR-1500 arm's every one, each info box coloured by how much of its chunk would be wasted and, while
# the Iron rule acts, by the iron it switched off (InfoBox.gd, an extension of the game's hud/MineralMark.gd), the other
# rows the best. The settings live in the HUD's
# mineralConfig (the ship's "hud.config"), next to the Geologist tab's own, and the entries of the earlier formats still
# load. The tab comes right after the Geologist tab: the switch at the top, a row for every mineral of the market but
# H2O (its switch, its name, its least mass, what that is worth at the day's price and the tag of a mineral switched off
# by hand), a line on the geologist aboard, then the switch that puts the mineral switches back to their defaults when a
# dive starts (Code.gd _ready, for the player's ship as Game.gd _respawn_ship builds it), the switch that switches a
# mineral off when its ore comes into its full storage (Code.gd addProcessedCargo) with, beside it, the one that counts
# the hold's chunks with it (Code.gd processEnteringCargoBay), the free space that switches it back on (Code.gd
# _physics_process), the Iron rule with the iron it keeps, the switch that skips the full cargo alarm for the minerals
# switched off (CargoManifest.gd, an extension of the game's hud/trtl/ProcessedCargoManifest.gd), Refueling mode, its
# target with, beside it, the switch that raises it to the Transit reserve, Bypass mode (the mod acting as switched off
# for the dive, never saved) and the line on what stops Refueling mode; it scrolls in the game's scroll container. The
# rule, Refueling mode, the minerals switched off and back on and the Iron rule run on ships of the game's ship-ctrl.gd
# (with the mod, its extension), out of the tree but for the chunks to be seen on screen, compared with the same ship on
# the game's script where the game decides; the MPU and the chunks in the hold are stubs (harness/geology_mpu.gd,
# harness/geology_chunk.gd). The info box runs on the game's MineralMark.gd (with the mod, its extension) with the
# parts it reads of hud/MineralMark.tscn, its PopIn among them (harness/geology_popin.tres): while the mod applies, the
# box plays its own copy, which shows the value with the kg. The tab runs on HUDs from harness/geology_hud.tscn (the game's Hud.gd, with an
# Inventory placeholder of harness/geology_oms.tscn: the game's OMS.gd and TabsWithGamepadControl.gd, and the OMS's
# four role tabs) on harness/geology_ship.gd, whose isValidMineralTarget records each call in place of the game's rule,
# and which the cargo list reads. While the switch is on, the Geologist tab (the game's hud/SystemMineralList.gd, with
# the mod its extension, added to that OMS's Geologist tab) disables and dims the mineral switches and the Minimum
# values of the rows the mod judges. The mod's settings descriptions and constants are read from the mod, so any value
# of them passes. The control checks run on the game's own Hud.gd, ship-ctrl.gd, SystemMineralList.gd,
# ProcessedCargoManifest.gd and MineralMark.gd.

const MOD = "GeologyByMass"
const SETTINGS = "res://GeologyByMass/Settings.gd"
const UI = "res://GeologyByMass/SettingsUI.gd"
const MANIFEST = "res://GeologyByMass/Mod.manifest"
const HUD_SCENE = "res://harness/geology_hud.tscn"
const SHIP = "res://ships/ship-ctrl.gd"
const GEOLOGIST_LIST = "res://hud/SystemMineralList.gd"
const CARGO_LIST = "res://hud/trtl/ProcessedCargoManifest.gd"
const SCROLL = "res://enceladus/ScrollWithAnalog.gd"
const MPU = "res://harness/geology_mpu.gd"
const HELD_CHUNK = "res://harness/geology_chunk.gd"
const TABS = "MarginContainer/VBoxContainer/TabHintContainer/TabContainer"

# Where a chunk to be seen sits on the screen, or off it (no camera in the suite: the canvas is the screen).
const ON_SCREEN = Vector2(100, 100)
const OFF_SCREEN = Vector2(-500, -500)
const GEOLOGIST = "CREW_OCCUPATION_GEOLOGIST"
const ROLE_TABS = ["CREW_OCCUPATION_MECHANIC", "CREW_OCCUPATION_ASTROGATOR", "CREW_OCCUPATION_GEOLOGIST", "CREW_OCCUPATION_PILOT"]

# A Minimum value control's value, the button that opens its bar, and the bar (hud/components/PriceLabel.tscn).
const PRICE_VALUE = "Box/MarginContainer/Label"
const PRICE_BAR = "Box/HSlider"

# The game's English for the geologist's Price prediction accuracy (i18n/en.po CREW_STATS_GEOLOGIST_PREDICTION), as a
# test translation of the key.
const PREDICTION_TEXT = "Price prediction accuracy"

var _bodies = []
var _ships = []
var _gameScript # the game's own ship-ctrl.gd, under every extension

func makeShip(config = {}, preheat = false):
	var ship = Node2D.new()
	ship.set_script(load("res://harness/geology_ship.gd"))
	ship.shipConfig = config
	ship.preheat = preheat
	add_child(ship)
	return ship

# A HUD on `ship`, as the ship's scene holds it. Hud.gd's processing goes off at once: it would draw power and drive
# the displays, which neither the stub nor the suite has.
func makeHud(ship):
	var hud = load(HUD_SCENE).instance()
	ship.add_child(hud)
	hud.set_process(false)
	hud.set_physics_process(false)
	return hud

func idle(count = 2):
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

# The game builds the OMS on the ship's `instance` signal (Hud.gd _ready connects it); the mod adds its tab once the
# frame is idle.
func buildOms(ship):
	ship.emit_signal("instance")
	yield(idle(), "completed")

func names(tabs) -> Array:
	var list = []
	for c in tabs.get_children():
		list.append(c.name)
	return list

# An identified chunk: kg by mineral and estimated value, as MineralMark.gd stores them (ship-ctrl.gd
# addIdentifiedObject).
func chunk(ship, masses, value = 0.0):
	var body = RigidBody2D.new()
	_bodies.append(body)
	ship.identifiedObjects[hash(body)] = [masses, value, Vector2.ZERO, body]
	return body

func unidentified():
	var body = RigidBody2D.new()
	_bodies.append(body)
	return body

# Whether the game decides: the HUD asks the ship with its own mineralConfig, and passes either answer on.
func handedToGame(hud, ship, body) -> bool:
	var before = ship.calls.size()
	var results = []
	for answer in [true, false]:
		ship.answer = answer
		results.append(hud.isValidMineralTarget(body))
	ship.answer = true
	return results == [true, false] and ship.calls.size() == before + 2 and ship.calls.back()[0] == body and ship.calls.back()[1] == hud.mineralConfig

# A row of the Geologist tab, as a system keeps it in its config (hud/Hud.gd, DockingArm.gd and drone-plant.gd _ready):
# the minerals switched on, the Minimum value in E$ and the albedo in %.
func row(minerals, minValue = 0.0, albedo = 0.0) -> Dictionary:
	return {"minerals": minerals.duplicate(), "minValue": minValue, "albedo": albedo}

# A ship of `script` (the game's ships/ship-ctrl.gd, or with the mod its extension), out of the tree (its _ready never
# runs), with `hudConfig` as its HUD's mineralConfig (the ship's "hud.config"), where the mod's settings live.
func gameShip(script, hudConfig, player = true):
	var s = RigidBody2D.new()
	s.set_script(script)
	s.playerControlled = player
	s.shipConfig = {"hud": {"config": hudConfig}}
	_ships.append(s)
	return s

# A ship as Game.gd _respawn_ship builds the player's, of the game's ship-ctrl.gd (with the mod, its extension), out of
# the tree: in `zone`, with `initialize`, its HUD's row holding the mod's entry (under `modId`) with the switch at the
# top on, Be's least mass `kg`, every mineral switched off but Fe, and the switch for the start of a dive `resetAtDive`.
func diveShip(modId, kg, resetAtDive, zone, initialize = true, player = true):
	var switches = {}
	for m in CurrentGame.mineralPrices:
		switches[m] = m == "Fe"
	var hudConfig = row(CurrentGame.traceMinerals)
	hudConfig[modId] = {"modVersion": "stored", "enabled": true, "resetAtDive": resetAtDive, "minMass": {"Be": kg}, "mineralOn": switches}
	var s = gameShip(load(SHIP), hudConfig, player)
	s.zone = zone
	s.initialize = initialize
	return s

# Whether `ship` answers for `body` as the game does, with each of `configs`, and the game's answers are `expected`
# (both ways where it can, so the check shows the game deciding): the same ship on the game's own script, sharing its
# config, identified chunks and AI target.
func asGame(ship, body, configs, expected) -> bool:
	var twin = gameShip(_gameScript, ship.shipConfig.hud.config, ship.playerControlled)
	twin.identifiedObjects = ship.identifiedObjects
	twin.ai = ship.ai
	twin.aiTarget = ship.aiTarget
	var answers = []
	for config in configs:
		var answer = ship.isValidMineralTarget(body, config)
		if answer != twin.isValidMineralTarget(body, config):
			return false
		answers.append(answer)
	return answers == expected

# The Geologist tab's list of rows (the game's hud/SystemMineralList.gd; with the mod, its extension), added where the
# game nests it, in the OMS's Geologist tab: it finds the ship through the HUD (Hud.gd getShip), and builds its rows on
# the ship's systemsChanged, as the game does.
func makeGeologist(tabs):
	var list = GridContainer.new()
	list.set_script(load(GEOLOGIST_LIST))
	tabs.get_node(GEOLOGIST).add_child(list)
	return list

# A system with mineral targeting for the Geologist tab: an arm, or with `only` a cargo container's dock.
func system(ship, only, minValue = 0.0):
	var s = Node.new()
	s.set_script(load("res://harness/geology_system.gd"))
	s.onlyMinerals = only
	s.mineralConfig = row(CurrentGame.traceMinerals, minValue)
	ship.add_child(s)
	return s

# The list's controls whose valueChanged reaches its `method` ("value": the Minimum values; "albedo": the Minimum
# Albedos), by the system of their row, as SystemMineralList.gd updateSystems connects them; rows being freed left out.
func controls(list, method) -> Dictionary:
	var found = {}
	for c in list.get_children():
		if c.is_queued_for_deletion() or not c.has_signal("valueChanged"):
			continue
		for connection in c.get_signal_connection_list("valueChanged"):
			if connection.target == list and connection.method == method:
				found[connection.binds[0]] = c
	return found

# The list's mineral switches, a list by the system of their row, as SystemMineralList.gd updateSystems connects them
# (toggled -> toggle); rows being freed left out.
func mineralSwitches(list) -> Dictionary:
	var found = {}
	for c in list.get_children():
		if c.is_queued_for_deletion() or not c.has_signal("toggled"):
			continue
		for connection in c.get_signal_connection_list("toggled"):
			if connection.target == list and connection.method == "toggle":
				if not found.has(connection.binds[0]):
					found[connection.binds[0]] = []
				found[connection.binds[0]].append(c)
	return found

# How the list's rows look and answer: for each mineral switch its state, `disabled` and `modulate`; for each Minimum
# value and Minimum Albedo control whether it shows, its value, whether its button opens its bar (`disabled`), whether
# its bar can be dragged (`editable`) and its `modulate`. By control, so two looks of the same rows compare with same().
func look(list) -> Dictionary:
	var state = {}
	for switches in mineralSwitches(list).values():
		for s in switches:
			state[s] = [s.pressed, s.disabled, s.modulate]
	for method in ["value", "albedo"]:
		for c in controls(list, method).values():
			state[c] = [shown(c), c.value, c.get_node(PRICE_VALUE).disabled, c.get_node(PRICE_BAR).editable, c.modulate]
	return state

# The part of `state` (a look) for `nodes`.
func lookOf(state, nodes) -> Dictionary:
	var part = {}
	for n in nodes:
		part[n] = state[n]
	return part

# The Minimum value column's title: the last cell of the list's first row (SystemMineralList.gd updateSystems); rows
# being freed left out.
func header(list):
	var live = []
	for c in list.get_children():
		if not c.is_queued_for_deletion():
			live.append(c)
	return live[list.columns - 1]

# Whether a Minimum value control shows its slider and its value (PriceLabel.gd: disabled hides both).
func shown(control) -> bool:
	return control.box.visible and control.label.visible

# The game's own answer for `body` on `ship`, with `config`.
func gameAnswer(ship, body, config) -> bool:
	var twin = gameShip(_gameScript, ship.shipConfig.hud.config, ship.playerControlled)
	twin.identifiedObjects = ship.identifiedObjects
	return twin.isValidMineralTarget(body, config)

func manifestVersion() -> String:
	var manifest = ConfigFile.new()
	manifest.load(MANIFEST)
	return "%d.%d.%d" % [manifest.get_value("version", "version_major"), manifest.get_value("version", "version_minor"), manifest.get_value("version", "version_bugfix")]

# A slider position inside the range of `desc` (a mass description of Settings.gd), above its minimum.
func inside(desc) -> float:
	var at = stepify((desc.min + desc.max) / 2.0, desc.step)
	if at <= desc.min:
		at = desc.min + desc.step
	return float(at)

# What the tab shows after a mineral's slider: what `kg` of it is worth at the day's price.
func worthText(tab, mineral, kg) -> String:
	return tab.VALUE_FORMAT % CurrentGame.formatThousands(kg * CurrentGame.getMineralMarketPricePerKg(mineral))

# The line the tab should show for a best geologist of `talent` and `morale`: the game's text for the stat's name, then
# the crew's Price prediction accuracy as Your Crew shows it (enceladus/CurrentCrewManagement.gd fillStats: 100 times
# the stat, in the format of enceladus/Crew.tscn GeologistPredictionValue), from the talent raised or lowered by morale
# (CurrentGame.gd getCrewStats) through the game's deriveStats.
func geologistText(tab, talent, morale = 0.0) -> String:
	var stats = CurrentGame.makeEmptyStats()
	stats[GEOLOGIST].talent = pow(talent, 1 - morale)
	var accuracy = CurrentGame.deriveStats(stats)[tab.GAME_PREDICTION]
	return tab.STAT_FORMAT % [tr(tab.GAME_PREDICTION), tab.PREDICTION_FORMAT % (100 * accuracy)]

# A crew member for CurrentGame.state.crew: `aboard`, in the dive crew (CurrentGame.isCrewMemberActive), unless on leave.
func member(occupation, talent, aboard = true, onLeave = false) -> Dictionary:
	var m = {"occupation": occupation, "talent": talent, "experience": 0.5, "active": aboard}
	if onLeave:
		m.leave = CurrentGame.getInGameTimestamp() + 24 * 3600
	return m

# The game's tooltip node (menu/sfx/PlaySoundsOnTheseButtons.gd) among `node`'s children, or null.
func tooltipNode(node):
	for c in node.get_children():
		if c.has_method("connectSounds"):
			return c
	return null

# The tooltip `node` carries: its own, or once `tips` (a tooltip node) has taken it in, what it keeps for the node.
func tipOf(node, tips) -> String:
	if node.hint_tooltip != "":
		return node.hint_tooltip
	return tips.tooltips.get(node, "") if tips != null else ""

# A ship of the game's ship-ctrl.gd (with the mod, its extension; or of `script`, which extends it) for Refueling mode,
# out of the tree, with `hudRow` as its HUD's row: the stub MPU fitted (its config names it, and it is the ship's child,
# as the game's are), an empty tank of 10 t, and 3 t of storage for each mineral (a divided hold). Gives [the ship, its
# MPU].
func refuelShip(hudRow, script = null):
	var s = gameShip(script if script != null else load(SHIP), hudRow)
	s.shipConfig["cargo"] = {"equipment": "SYSTEM_CARGO_MPU"}
	s.shipConfig["processedCargo"] = {}
	s.reactiveMassMax = 10000
	s.reactiveMass = 0
	s.processedCargoCapacity = 3000
	s.processedCargoStorageType = "divided"
	var unit = Node.new()
	unit.set_script(load(MPU))
	s.add_child(unit)
	return [s, unit]

# An identified chunk to be seen, in the tree at `at` on the screen, static so it stays there.
func seen(s, masses, at = ON_SCREEN):
	var body = chunk(s, masses)
	body.mode = RigidBody2D.MODE_STATIC
	body.position = at
	add_child(body)
	return body

# Whether exactly `yes` of `all` pass `row` on `s`, Refueling mode's pick worked out anew.
func chosenAre(s, row, all, yes) -> bool:
	s._geologyByMassChosenAt = -1
	for body in all:
		if s.isValidMineralTarget(body, row) != (body in yes):
			return false
	return true

# A chunk in `s`'s hold: `tonnes` of it, `mineralContent` of that its `mineral`, the rest water.
func holdChunk(s, mineral, tonnes, mineralContent):
	var body = loose(mineral, tonnes, mineralContent)
	s.cargo.append(body)
	return body

# A chunk with what the hold reads of one (harness/geology_chunk.gd), not in any hold: `tonnes` of it, `mineralContent`
# of that its `mineral`, the rest water.
func loose(mineral, tonnes, mineralContent):
	var body = RigidBody2D.new()
	body.set_script(load(HELD_CHUNK))
	body.mineral = mineral
	body.mass = tonnes
	body.mineralContent = mineralContent
	body.fillerContent = 1 - mineralContent
	_bodies.append(body)
	return body

# The kg of a chunk's water (`water`) the MPU strips, from it and the kg of its minerals (`mineral`): down to the larger
# of the mass with `waterLeft` of water and `massLeft` (MineralProcessingUnit.gd _physics_process).
func strippedKg(water, mineral, waterLeft, massLeft) -> float:
	return max(0.0, water + mineral - max(mineral / (1 - waterLeft), massLeft))

# Whether two colours are the same, to a rounding.
func near(a: Color, b: Color) -> bool:
	return abs(a.r - b.r) < 1e-4 and abs(a.g - b.g) < 1e-4 and abs(a.b - b.b) < 1e-4 and abs(a.a - b.a) < 1e-4

# The calls of `anim`'s method tracks: [time, method] per key, in the tracks' order.
func methodKeys(anim: Animation) -> Array:
	var calls = []
	for track in anim.get_track_count():
		if anim.track_get_type(track) == Animation.TYPE_METHOD:
			for key in anim.track_get_key_count(track):
				calls.append([anim.track_get_key_time(track, key), anim.method_track_get_name(track, key)])
	return calls

# Whether two animations have the same length, tracks and keys (times, values and transitions).
func sameAnimation(a: Animation, b: Animation) -> bool:
	if a.length != b.length or a.get_track_count() != b.get_track_count():
		return false
	for track in a.get_track_count():
		if a.track_get_path(track) != b.track_get_path(track) or a.track_get_key_count(track) != b.track_get_key_count(track):
			return false
		for key in a.track_get_key_count(track):
			if a.track_get_key_time(track, key) != b.track_get_key_time(track, key) or str(a.track_get_key_value(track, key)) != str(b.track_get_key_value(track, key)) or a.track_get_key_transition(track, key) != b.track_get_key_transition(track, key):
				return false
	return true

# A copy of `anim` whose call of `method` is removed, or with `at` moved to that time.
func movedCall(anim: Animation, method: String, at = null) -> Animation:
	var copy = anim.duplicate()
	for track in copy.get_track_count():
		if copy.track_get_type(track) == Animation.TYPE_METHOD:
			for key in copy.track_get_key_count(track):
				if copy.method_track_get_name(track, key) == method:
					var value = copy.track_get_key_value(track, key)
					copy.track_remove_key(track, key)
					if at != null:
						copy.track_insert_key(track, at, value)
					return copy
	return copy

# The processed cargo list (the game's hud/trtl/ProcessedCargoManifest.gd; with the mod, its extension) on `ship`, its
# reader, processing as while it shows.
func cargoList(ship):
	var list = load(CARGO_LIST).new()
	ship.add_child(list)
	list.set_process(true)
	return list

# Lets the cargo list rebuild its rows a few times (every readEvery seconds).
func listFrames(list):
	yield(idle(int(ceil(3 * list.readEvery * Engine.iterations_per_second)) + 2), "completed")

# Shows the tab again (another tab first), as the player does, which refreshes what it shows.
func reopen(tabs, index):
	tabs.current_tab = 0
	yield(idle(), "completed")
	tabs.current_tab = index
	yield(idle(), "completed")

func run():
	var mod = hasMod(MOD)
	var ship = makeShip()
	var hud = makeHud(ship)
	yield(buildOms(ship), "completed")
	var tabs = hud.inventory.get_node(TABS)
	var shipScript = load(SHIP)
	# The game's script is the bottom of the chain, however many mods extend it, in whatever order.
	_gameScript = shipScript
	while _gameScript.get_base_script() != null:
		_gameScript = _gameScript.get_base_script()
	if not mod:
		check("control: the OMS keeps the game's four tabs", names(tabs) == ROLE_TABS, names(tabs))
		check("control: the HUD asks its ship about an identified chunk, with its own row", handedToGame(hud, ship, chunk(ship, {"Be": 1.0}, 1.0)))
		check("control: and about a chunk not yet identified", handedToGame(hud, ship, unidentified()))
		var game = gameShip(shipScript, row(CurrentGame.traceMinerals))
		var rich = chunk(game, {"Be": 1.0}, 1.0)
		check("control: the ship judges an identified chunk by its value against the row's Minimum value", game.isValidMineralTarget(rich, row(CurrentGame.traceMinerals, 1.0)) and not game.isValidMineralTarget(rich, row(CurrentGame.traceMinerals, 2.0)))
		var controlList = makeGeologist(tabs)
		var controlArm = system(ship, false, 3000.0)
		var controlDock = system(ship, true)
		ship.mineralSystems = {"hud": {"ref": hud, "name": "SYSTEM_HUD"}, "arm": {"ref": controlArm, "name": "SYSTEM_SALVAGE_ARM"}, "dock": {"ref": controlDock, "name": "SYSTEM_EXSTORAGE"}}
		ship.emit_signal("systemsChanged", ship.getSystems())
		tabs.current_tab = names(tabs).find(GEOLOGIST)
		yield(idle(), "completed")
		var controlPrices = controls(controlList, "value")
		check("control: the Geologist tab shows the HUD's and the arm's Minimum value, not the cargo dock's", controlPrices.size() == 3 and shown(controlPrices[hud]) and shown(controlPrices[controlArm]) and not shown(controlPrices[controlDock]))
		var controlShip = makeShip()
		controlShip.processedCargo = {"Fe": controlShip.processedCargoCapacity, "W": controlShip.processedCargoCapacity}
		var controlCargo = cargoList(controlShip)
		yield(listFrames(controlCargo), "completed")
		check("control: the processed cargo list sounds the alarm once for each full mineral, with a row for each", controlShip.alerts == 2 and controlCargo.get_child_count() == 6 and controlCargo.alerted.has("Fe") and controlCargo.alerted.has("W"), controlShip.alerts)
		_free()
		return

	var model = load(SETTINGS)
	var enabledDesc = model.ENABLED
	var mass = model.MIN_MASS
	var k = inside(mass) # a least mass inside the range, above its minimum
	var most = mass.max + 1 # above any least mass
	var settings = hud._geologyByMass()
	var modId = settings.modId()
	var tabName = hud._GEOLOGY_BY_MASS_TAB

	# The tab
	var expected = ROLE_TABS.duplicate()
	expected.insert(ROLE_TABS.find(GEOLOGIST) + 1, tabName)
	check("the tab comes right after the Geologist tab", names(tabs) == expected, names(tabs))
	var index = names(tabs).find(tabName)
	# get_tab_title gives the node's name; the TabContainer draws it through tr(), as it draws the role tabs' keys.
	check("its title is its key, which has a translation", index != -1 and tabs.get_tab_title(index) == tabName and tr(tabName) != tabName, tabs.get_tab_title(index) if index != -1 else "")
	var showing = []
	for c in tabs.get_children():
		showing.append(c.visible)
	var expectVisible = []
	for i in tabs.get_child_count():
		expectVisible.append(i == tabs.current_tab)
	check("only the current tab shows", showing == expectVisible, showing)
	ship.emit_signal("instance")
	hud.instance()
	yield(idle(), "completed")
	check("the tab is added once, however often the OMS is built", names(tabs).count(tabName) == 1, names(tabs))
	tabs.current_tab = index
	yield(idle(), "completed")
	check("opening the tab stores nothing", not hud.mineralConfig.has(modId), hud.mineralConfig.keys())

	var tab = tabs.get_node(tabName)
	var toggle = tab._toggle
	var grid = tab._grid
	check("the switch is the Geologist tab's (MineralSystemToggle), and shows the stored state", toggle is CheckButton and toggle.get_script().resource_path == "res://hud/components/MineralSystemToggle.gd" and toggle.pressed == settings.isEnabled())
	var kids = grid.get_children()
	var minerals = []
	var switchesOk = true
	var colours = true
	var ranges = true
	var values = true
	for i in range(0, kids.size() - 4, 5):
		var mineralSwitch = kids[i]
		var label = kids[i + 1]
		var slider = kids[i + 2]
		var worth = kids[i + 3]
		var m = label.mineral
		minerals.append(m)
		switchesOk = switchesOk and mineralSwitch is CheckButton and mineralSwitch.get_script().resource_path == "res://hud/components/MineralSystemToggle.gd" and mineralSwitch == tab._switches.get(m) and mineralSwitch.pressed == settings.isMineralOn(m)
		colours = colours and label.get_script().resource_path == "res://hud/components/MineralLabel.gd" and label.modulate == CurrentGame.specificMineralColors.get(m, Color.white) and label.focus_mode == Control.FOCUS_NONE
		var bar = slider.get_node(PRICE_BAR)
		ranges = ranges and slider.get_script().resource_path == "res://hud/components/PriceLabel.gd" and slider == tab._sliders.get(m) and bar.min_value == mass.min and bar.max_value == mass.max and bar.step == mass.step and bar.hint_tooltip == mass.label and slider.label.hint_tooltip == mass.label and slider.format == tab.SLIDER_FORMAT + mass.unit
		values = values and slider.value == settings.getMinMass(m) and slider.label.text == slider.format % CurrentGame.formatThousands(slider.value) and worth is Label and worth == tab._values.get(m) and worth.text == worthText(tab, m, settings.getMinMass(m))
	var market = CurrentGame.mineralPrices.keys()
	market.erase("H2O")
	check("a grid of five columns, one row per mineral of the market but H2O, in the order of the Geologist tab's columns", grid.columns == 5 and minerals == market and minerals == settings.minerals() and not minerals.has("H2O") and kids.size() == 5 * minerals.size(), minerals)
	check("each row starts with a switch, the Geologist tab's (MineralSystemToggle), showing the mineral's stored state", switchesOk)
	var gameDefaults = true
	for m in minerals:
		gameDefaults = gameDefaults and tab._switches[m].pressed == CurrentGame.traceMinerals.has(m)
	check("the mineral switches start as the game's own for a new row: every trace mineral on", gameDefaults)
	check("then its name, the Geologist tab's, in the mineral's colour, taking no focus", colours)
	check("then its slider, the Minimum value control with MIN_MASS's range, step, unit and tooltip, the mass as SLIDER_FORMAT", ranges)
	var widths = []
	var wide = true
	for i in range(2, kids.size(), 5):
		var bar = kids[i].get_node(PRICE_BAR)
		widths.append(bar.rect_size.x)
		wide = wide and bar.rect_min_size.x == tab.SLIDER_WIDTH and bar.rect_size.x == tab.SLIDER_WIDTH
	check("each bar is the tab's SLIDER_WIDTH wide, once laid out", wide and widths.size() == minerals.size(), widths)
	var header = toggle.get_parent()
	var title = header.get_child(header.get_child_count() - 1)
	var gap = title.rect_position.x - (toggle.rect_position.x + toggle.rect_size.x)
	check("the switch's label stands the tab's TOGGLE_SPACING after it, once laid out", header is HBoxContainer and title is Label and title != toggle and gap == tab.TOGGLE_SPACING, gap)
	check("each slider shows its stored mass, and after it what that mass is worth at the day's price, as VALUE_FORMAT", values)
	check("the rows are dimmed while the switch is off, and not while it is on", (grid.modulate == Color.white) == settings.isEnabled() and (settings.isEnabled() or grid.modulate.a < 1.0), grid.modulate)
	var box = grid.get_parent()
	var scroller = box.get_parent().get_parent()
	check("the tab's parts are in the game's scroll container (ScrollWithAnalog), filling the tab, following the focus, never scrolling sideways", scroller is ScrollContainer and scroller.get_script().resource_path == SCROLL and scroller.get_parent() == tab and scroller.follow_focus and not scroller.scroll_horizontal_enabled and scroller.rect_size == tab.rect_size, [scroller, scroller.rect_size, tab.rect_size])
	check("in order: the switch at the top, the rows, the line on the geologist, then the switch for the start of a dive, the one that switches minerals off when their storage is full, its free space's row, the Iron rule's, the alarm's, Refueling mode's, the target's row, Bypass mode's and the error line", box.get_children() == [header, grid, tab._geologist, tab._resetAtDiveRow, tab._autoDisableRow, tab._reenableFreeRow, tab._ironRuleRow, tab._skipAlarmRow, tab._refuelingRow, tab._refuelTargetRow, tab._bypassRow, tab._refuelingError], box.get_children())
	var bottomOk = true
	var bottomGap = true
	var pairs = [[tab._countHold, model.COUNT_HOLD, settings.isCountHold(), tab._autoDisableRow], [tab._refuelTransit, model.REFUEL_TRANSIT, settings.isRefuelTransit(), tab._refuelTargetRow]]
	for bottom in [[tab._resetAtDive, model.RESET_AT_DIVE, settings.isResetAtDive(), box], [tab._autoDisable, model.AUTO_DISABLE, settings.isAutoDisable(), box], [tab._ironRule, model.IRON_RULE, settings.isIronRule(), box], [tab._skipAlarm, model.SKIP_FULL_ALARM, settings.isSkipFullAlarm(), box], [tab._refueling, model.REFUELING, settings.isRefuelingMode(), box], [tab._bypass, model.BYPASS, settings.isBypassMode(), box]] + pairs:
		var bottomSwitch = bottom[0]
		var bottomRow = bottomSwitch.get_parent()
		var bottomLabel = bottomRow.get_child(1)
		var labelText = bottom[1].label
		if bottom[1] == model.REFUEL_TRANSIT:
			labelText = tr(labelText) % tr(tab.GAME_TRANSIT_RESERVE)
		var within = bottomRow.get_parent() == box if bottom[3] == box else bottomRow.get_parent().get_parent() == bottom[3]
		bottomOk = bottomOk and bottomSwitch is CheckButton and bottomSwitch.get_script().resource_path == "res://hud/components/MineralSystemToggle.gd" and bottomSwitch.pressed == bottom[2] and bottomSwitch.pressed == bottom[1].default and bottomRow is HBoxContainer and within and bottomRow.get_child(0) == bottomSwitch and bottomLabel is Label and bottomLabel.text == labelText
		bottomGap = bottomGap and bottomLabel.rect_position.x - (bottomSwitch.rect_position.x + bottomSwitch.rect_size.x) == tab.TOGGLE_SPACING
	check("the switches at the bottom (the start of a dive, the minerals switched off when full and, beside it, the hold's, the Iron rule, the alarm, Refueling mode, beside the target the Transit reserve's, Bypass mode): the Geologist tab's (MineralSystemToggle), each showing the stored state, its default at first, its label beside it", bottomOk)
	check("each label TOGGLE_SPACING after its switch, once laid out", bottomGap)
	var pairGaps = []
	for pair in pairs:
		var pairRow = pair[0].get_parent()
		var pairBefore = pair[3].get_child(pair[3].get_child_count() - 2)
		pairGaps.append(pairRow.get_global_rect().position.x - pairBefore.get_global_rect().end.x)
	check("the switch for the hold after the full storage's label, and the Transit reserve's after the target's slider, each SWITCH_PAIR_SPACING further than the row's gap, once laid out", pairGaps == [float(tab.TOGGLE_SPACING + tab.SWITCH_PAIR_SPACING), float(tab.TOGGLE_SPACING + tab.SWITCH_PAIR_SPACING)] and tab._refuelTransitRow.get_parent().get_parent() == tab._refuelTargetRow and tab._refuelTargetRow.get_child(1) == tab._refuelTarget, pairGaps)
	var ironDesc = model.IRON_TARGET
	var ironBar = tab._ironTarget.get_node(PRICE_BAR)
	check("the iron to keep: a slider after the Iron rule's label, in its row, with IRON_TARGET's range, step and unit, as SLIDER_FORMAT", tab._ironTarget.get_parent() == tab._ironRuleRow and tab._ironRuleRow.get_child(2) == tab._ironTarget and ironBar.min_value == ironDesc.min and ironBar.step == ironDesc.step and tab._ironTarget.format == tab.SLIDER_FORMAT + ironDesc.unit and ironBar.rect_min_size.x == tab.SLIDER_WIDTH, [ironBar.min_value, ironBar.max_value, ironBar.step, tab._ironTarget.format])
	var resetAtDive = tab._resetAtDive
	var resetAtDiveRow = tab._resetAtDiveRow
	var above = tab._geologist
	var sectionGap = resetAtDiveRow.rect_position.y - (above.rect_position.y + above.rect_size.y)
	check("the tab's parts stand its SECTION_SPACING apart, once laid out", box.get_constant("separation") == tab.SECTION_SPACING and sectionGap == tab.SECTION_SPACING, sectionGap)

	var before = settings.isEnabled()
	toggle.pressed = not before
	check("pressing the switch stores it, in the HUD's mineralConfig", settings.isEnabled() == (not before) and hud.mineralConfig.get(modId, {}).get("enabled") == (not before))
	toggle.pressed = true
	check("switched on, the rows and the switches for the start of a dive and the alarm are not dimmed", grid.modulate == Color.white and resetAtDiveRow.modulate == Color.white and tab._skipAlarmRow.modulate == Color.white, [grid.modulate, resetAtDiveRow.modulate, tab._skipAlarmRow.modulate])
	toggle.pressed = false
	check("switched off, the rows and the switches for the start of a dive and the alarm are dimmed", grid.modulate.a < 1.0 and resetAtDiveRow.modulate == grid.modulate and tab._skipAlarmRow.modulate == grid.modulate, [grid.modulate, resetAtDiveRow.modulate, tab._skipAlarmRow.modulate])
	var pressed = minerals[0]
	tab._switches[pressed].pressed = false
	check("pressing a mineral's switch stores it", not settings.isMineralOn(pressed) and hud.mineralConfig[modId].get("mineralOn", {}).get(pressed) == false, hud.mineralConfig[modId])
	tab._switches[pressed].pressed = true
	check("and pressing it again stores that", settings.isMineralOn(pressed) and hud.mineralConfig[modId].mineralOn[pressed] == true)
	resetAtDive.pressed = not model.RESET_AT_DIVE.default
	check("pressing the switch for the start of a dive stores it", settings.isResetAtDive() == (not model.RESET_AT_DIVE.default) and hud.mineralConfig[modId].get("resetAtDive") == (not model.RESET_AT_DIVE.default), hud.mineralConfig[modId])
	resetAtDive.pressed = model.RESET_AT_DIVE.default
	check("and pressing it again stores that", settings.isResetAtDive() == model.RESET_AT_DIVE.default and hud.mineralConfig[modId].resetAtDive == model.RESET_AT_DIVE.default)
	# A dive starting while the tab isn't showing (Settings.gd diveStarted, which Code.gd calls): the tab shows it.
	settings.setResetAtDive(true)
	settings.setMineralOn(CurrentGame.traceMinerals[0], false)
	settings.diveStarted()
	yield(reopen(tabs, index), "completed")
	var shownDefaults = resetAtDive.pressed
	for m in minerals:
		shownDefaults = shownDefaults and tab._switches[m].pressed == settings.mineralDefault(m)
	check("each time the tab shows, it shows the switches as a dive's start left them: each at its default", shownDefaults and tab._switches[CurrentGame.traceMinerals[0]].pressed)
	settings.setResetAtDive(model.RESET_AT_DIVE.default)
	for m in minerals:
		settings.setMineralOn(m, settings.mineralDefault(m))
	yield(reopen(tabs, index), "completed")
	var first = minerals[0]
	var firstSlider = tab._sliders[first]
	firstSlider.get_node(PRICE_BAR).value = k
	check("moving a slider stores its mineral's mass", settings.getMinMass(first) == k and hud.mineralConfig[modId].get("minMass", {}).get(first) == k, settings.getMinMass(first))
	check("and shows it in the mod's unit, and what it is worth after it", firstSlider.label.text == "%s %s" % [CurrentGame.formatThousands(k), mass.unit] and tab._values[first].text == worthText(tab, first, k), [firstSlider.label.text, tab._values[first].text])
	var price = CurrentGame.mineralPrices[first]
	var cheapText = tab._values[first].text
	CurrentGame.mineralPrices[first] = price * 3
	yield(reopen(tabs, index), "completed")
	var dearText = worthText(tab, first, k)
	var shownText = tab._values[first].text
	CurrentGame.mineralPrices[first] = price
	yield(reopen(tabs, index), "completed")
	check("each time the tab shows, the worth follows the day's price", shownText == dearText and dearText != cheapText and tab._values[first].text == cheapText, [cheapText, shownText, dearText])
	firstSlider.get_node(PRICE_BAR).value = mass.default

	tabs.current_tab = 0
	tabs.get_node("CREW_OCCUPATION_MECHANIC/Fix").grab_focus()
	yield(idle(), "completed")
	tabs.current_tab = index
	yield(idle(), "completed")
	check("choosing the tab focuses its switch", tabs.get_focus_owner() == toggle, tabs.get_focus_owner())

	# The line at the bottom, on the geologist aboard: who counts is the dive crew (CurrentGame.getCrewNumberWithRole);
	# the figure is the crew's Price prediction accuracy as Your Crew shows it, named by the game's text for it (a test
	# translation of its key: the harness doesn't load the game's .po files).
	var prediction = Translation.new()
	prediction.locale = TranslationServer.get_locale()
	prediction.add_message(tab.GAME_PREDICTION, PREDICTION_TEXT)
	TranslationServer.add_translation(prediction)
	var warning = tr(tab.NO_GEOLOGIST)
	CurrentGame.state.crew = {}
	yield(reopen(tabs, index), "completed")
	check("no crew: the line warns that there is no Geologist on board", tab._geologist.text == warning and warning != tab.NO_GEOLOGIST and tab._geologist.get_parent() == grid.get_parent() and tab._geologist.get_index() > grid.get_index(), tab._geologist.text)
	var nobody = []
	for crew in [{"P": member("CREW_OCCUPATION_PILOT", 1.0)}, {"G": member(GEOLOGIST, 1.0, false)}, {"G": member(GEOLOGIST, 1.0, true, true)}]:
		CurrentGame.state.crew = crew
		nobody.append(tab._geologistLine())
	check("no Geologist in the dive crew: the warning, with only a Pilot, a Geologist not aboard or one on leave", nobody == [warning, warning, warning], nobody)
	var lines = []
	var expectLines = []
	for talent in [0.0, 0.2, 0.25, 0.4, 0.6, 0.74, 0.8, 1.0]:
		CurrentGame.state.crew = {"G": member(GEOLOGIST, talent)}
		lines.append(tab._geologistLine())
		expectLines.append(geologistText(tab, talent))
	check("a Geologist aboard: the crew's Price prediction accuracy, named by the game's text, as Your Crew shows it", lines == expectLines and lines[0].begins_with(PREDICTION_TEXT), lines)
	var moods = []
	for morale in [-0.5, 0.0, 0.5]:
		var moody = member(GEOLOGIST, 0.5)
		moody.morale = morale
		CurrentGame.state.crew = {"G": moody}
		moods.append(tab._geologistLine())
	check("morale counts, as on Your Crew: bad lowers the figure, good raises it", moods == [geologistText(tab, 0.5, -0.5), geologistText(tab, 0.5), geologistText(tab, 0.5, 0.5)] and moods[0] != moods[1] and moods[1] != moods[2], moods)
	CurrentGame.state.crew = {"A": member(GEOLOGIST, 0.3), "B": member(GEOLOGIST, 0.99, false), "C": member("CREW_OCCUPATION_PILOT", 0.99), "D": member(GEOLOGIST, 0.6), "E": member(GEOLOGIST, 0.95, true, true)}
	var best = tab._geologistLine()
	check("several: the best Geologist in the dive crew", best == geologistText(tab, 0.6) and best != geologistText(tab, 0.3) and best != geologistText(tab, 0.99), best)
	yield(reopen(tabs, index), "completed")
	check("the line follows the crew each time the tab shows", tab._geologist.text == best, tab._geologist.text)
	CurrentGame.state.crew = {}
	yield(reopen(tabs, index), "completed")
	TranslationServer.remove_translation(prediction)

	# With a gamepad: down from the switch at the top to the first row's switch, up and down a column (the switches, or
	# the sliders' values), left and right between a row's switch and its slider's value, down from the last row through
	# the switches at the bottom to the target's value, and nowhere out of the tab; each mineral's switch and each value
	# carries its description, which its own tooltip node shows when it gets the focus.
	var switchColumn = []
	var valueColumn = []
	var described = true
	for m in minerals:
		var mineralSwitch = tab._switches[m]
		var value = tab._sliders[m].label
		switchColumn.append(mineralSwitch)
		valueColumn.append(value)
		var switchTip = tipOf(mineralSwitch, tooltipNode(mineralSwitch))
		var valueTip = tipOf(value, tooltipNode(tab._sliders[m].get_node("Box")))
		described = described and switchTip == model.MINERAL_SWITCH.label and tr(switchTip) != switchTip and valueTip == mass.label and tr(valueTip) != valueTip
	check("gamepad: each mineral's switch carries its description, taken in by a game's tooltip node of its own, and each slider's value its own", described)
	var firstTips = tooltipNode(switchColumn[0])
	switchColumn[0].grab_focus()
	yield(idle(), "completed")
	check("gamepad: a mineral's switch shows its description when it gets the focus", firstTips != null and firstTips.tooltipPosition.visible and firstTips.tooltipLabel.text == model.MINERAL_SWITCH.label, firstTips.tooltipLabel.text if firstTips != null else null)
	var beforeWalk = hud.mineralConfig.get(modId, {}).duplicate(true)
	var lastRow = minerals.size() - 1
	var walk = []
	toggle.grab_focus()
	for button in [JOY_DPAD_UP, JOY_DPAD_LEFT, JOY_DPAD_RIGHT]:
		yield(tapJoy(button), "completed")
		walk.append(tabs.get_focus_owner())
	check("gamepad: up, left and right stay on the switch at the top", walk == [toggle, toggle, toggle], walk)
	walk = []
	var target = tab._refuelTarget.get_node(PRICE_VALUE)
	var freeValue = tab._reenableFree.get_node(PRICE_VALUE)
	var bypass = tab._bypass
	var ironValue = tab._ironTarget.get_node(PRICE_VALUE)
	for i in minerals.size() + 9:
		yield(tapJoy(JOY_DPAD_DOWN), "completed")
		walk.append(tabs.get_focus_owner())
	check("gamepad: down goes from it through each mineral's switch, then the switch for the start of a dive, the one that switches minerals off, its free space's value (disabled, that switch off), the Iron rule's, the alarm's and Refueling mode's switches and the target's value (disabled, Refueling mode off), to Bypass mode, and stays there", walk == switchColumn + [resetAtDive, tab._autoDisable, freeValue, tab._ironRule, tab._skipAlarm, tab._refueling, target, bypass, bypass] and freeValue.disabled and target.disabled, walk)
	walk = []
	for button in [JOY_DPAD_LEFT, JOY_DPAD_RIGHT, JOY_DPAD_UP, JOY_DPAD_LEFT, JOY_DPAD_RIGHT, JOY_DPAD_UP, JOY_DPAD_UP, JOY_DPAD_UP, JOY_DPAD_RIGHT, JOY_DPAD_UP, JOY_DPAD_LEFT, JOY_DPAD_RIGHT, JOY_DPAD_UP, JOY_DPAD_RIGHT, JOY_DPAD_UP, JOY_DPAD_LEFT, JOY_DPAD_RIGHT, JOY_DPAD_UP]:
		yield(tapJoy(button), "completed")
		walk.append(tabs.get_focus_owner())
	check("gamepad: left and right stay on Bypass mode; up goes back through the target's value (right to the Transit reserve's switch, up from it), Refueling mode's and the alarm's switches, the Iron rule's (right to the iron's value, up from it), the free space's value, the switch that switches minerals off (right to the hold's, up from it) and the one for the start of a dive to the last mineral's switch", walk == [bypass, bypass, target, target, tab._refuelTransit, tab._refueling, tab._skipAlarm, tab._ironRule, ironValue, freeValue, freeValue, freeValue, tab._autoDisable, tab._countHold, resetAtDive, resetAtDive, resetAtDive, switchColumn[lastRow]], walk)
	walk = []
	for secondCtl in [tab._countHold, ironValue, tab._refuelTransit]:
		for button in [JOY_DPAD_RIGHT, JOY_DPAD_LEFT, JOY_DPAD_DOWN, JOY_DPAD_UP]:
			secondCtl.grab_focus()
			yield(tapJoy(button), "completed")
			walk.append(tabs.get_focus_owner())
	check("gamepad: from the second control of a row, right stays, left goes back to the first, down and up go as the first does", walk == [tab._countHold, tab._autoDisable, freeValue, resetAtDive, ironValue, tab._ironRule, tab._skipAlarm, freeValue, tab._refuelTransit, target, bypass, tab._refueling], walk)
	walk = []
	for i in [0, lastRow]:
		switchColumn[i].grab_focus()
		for button in [JOY_DPAD_RIGHT, JOY_DPAD_RIGHT, JOY_DPAD_LEFT, JOY_DPAD_LEFT]:
			yield(tapJoy(button), "completed")
			walk.append(tabs.get_focus_owner())
	check("gamepad: right goes from a switch to its row's value and stays there, left back to the switch and stays there", walk == [valueColumn[0], valueColumn[0], switchColumn[0], switchColumn[0], valueColumn[lastRow], valueColumn[lastRow], switchColumn[lastRow], switchColumn[lastRow]], walk)
	walk = []
	valueColumn[0].grab_focus()
	for i in minerals.size():
		yield(tapJoy(JOY_DPAD_DOWN), "completed")
		walk.append(tabs.get_focus_owner())
	check("gamepad: down goes through each slider's value, then to the switch for the start of a dive", walk == valueColumn.slice(1, lastRow) + [resetAtDive], walk)
	var upValues = valueColumn.duplicate()
	upValues.invert()
	var upSwitches = switchColumn.duplicate()
	upSwitches.invert()
	walk = []
	for column in [valueColumn, switchColumn]:
		column[lastRow].grab_focus()
		for i in minerals.size():
			yield(tapJoy(JOY_DPAD_UP), "completed")
			walk.append(tabs.get_focus_owner())
	check("gamepad: up goes back through either column, and from the first row to the switch at the top", walk == upValues.slice(1, lastRow) + [toggle] + upSwitches.slice(1, lastRow) + [toggle], walk)
	check("gamepad: walking the tab changes nothing", same(hud.mineralConfig.get(modId, {}), beforeWalk), hud.mineralConfig.get(modId))

	# The switches at the bottom: the alarm's stores what it shows; Refueling mode's dims its row while the ship's MPU
	# can't refuel, which the error line says, and enables the target, which stores what it shows. The stub ship gets
	# the stub MPU (its config naming it), which Settings.gd mpu() finds among its children.
	var unit = Node.new()
	unit.set_script(load(MPU))
	ship.add_child(unit)
	ship.shipConfig["cargo"] = {"equipment": unit.systemName}
	settings.setEnabled(true)
	yield(reopen(tabs, index), "completed")
	var targetBar = tab._refuelTarget.get_node(PRICE_BAR)
	var targetDesc = model.REFUEL_TARGET
	check("the target's row: its name (REFUEL_TARGET's label), then its slider, with REFUEL_TARGET's range and step, showing its default as SLIDER_FORMAT with its unit", tab._refuelTarget.get_parent() == tab._refuelTargetRow and tab._refuelTargetRow.get_child(0) is Label and tab._refuelTargetRow.get_child(0).text == targetDesc.label and targetBar.min_value == targetDesc.min and targetBar.max_value == targetDesc.max and targetBar.step == targetDesc.step and tab._refuelTarget.format == tab.SLIDER_FORMAT + targetDesc.unit.replace("%", "%%") and tab._refuelTarget.value == targetDesc.default and target.text == tab._refuelTarget.format % CurrentGame.formatThousands(targetDesc.default), target.text)
	check("with an MPU that refuels, no error line, Refueling mode's row not dimmed; the target, Refueling mode off, disabled and dimmed", not tab._refuelingError.visible and tab._refuelingRow.modulate == Color.white and target.disabled and not targetBar.editable and tab._refuelTargetRow.modulate.a < 1.0)
	tab._skipAlarm.pressed = not model.SKIP_FULL_ALARM.default
	check("pressing the alarm's switch stores it", settings.isSkipFullAlarm() == (not model.SKIP_FULL_ALARM.default) and hud.mineralConfig[modId].get("skipFullAlarm") == (not model.SKIP_FULL_ALARM.default))
	tab._skipAlarm.pressed = model.SKIP_FULL_ALARM.default
	tab._refueling.pressed = true
	check("pressing Refueling mode's switch stores it, and enables the target, not dimmed", settings.isRefuelingMode() and hud.mineralConfig[modId].get("refueling") == true and not target.disabled and targetBar.editable and tab._refuelTargetRow.modulate == Color.white)
	var otherTarget = targetDesc.max - targetDesc.step
	targetBar.value = otherTarget
	check("moving the target stores it, shown in its unit", settings.getRefuelTarget() == otherTarget and hud.mineralConfig[modId].get("refuelTarget") == otherTarget and target.text == tab._refuelTarget.format % CurrentGame.formatThousands(otherTarget), [settings.getRefuelTarget(), target.text])
	check("Refueling mode on: the Transit reserve's switch enabled, not dimmed", not tab._refuelTransit.disabled and tab._refuelTransitRow.modulate == Color.white)
	tab._refuelTransit.pressed = not model.REFUEL_TRANSIT.default
	check("pressing the Transit reserve's switch stores it", settings.isRefuelTransit() == (not model.REFUEL_TRANSIT.default) and hud.mineralConfig[modId].get("refuelTransit") == (not model.REFUEL_TRANSIT.default))
	tab._refuelTransit.pressed = model.REFUEL_TRANSIT.default
	var problems = []
	for problem in [["enabled", false], ["remassEfficiency", 0.0], ["systemName", "SYSTEM_CARGO_BAFFLES"]]:
		var was = unit.get(problem[0])
		unit.set(problem[0], problem[1])
		yield(reopen(tabs, index), "completed")
		problems.append([tab._refuelingError.visible, tab._refuelingError.text, tab._refuelingRow.modulate.a < 1.0, tab._refuelTargetRow.modulate.a < 1.0, not target.disabled])
		unit.set(problem[0], was)
	var dimmedOn = [true, true, true]
	check("each time the tab shows: the MPU switched off, making no remass, or another piece in its slot: the error line says so, Refueling mode and the target dimmed, the target still adjustable", problems == [[true, model.REFUELING_MPU_OFF] + dimmedOn, [true, model.REFUELING_NO_REMASS] + dimmedOn, [true, model.REFUELING_NO_MPU] + dimmedOn], problems)
	yield(reopen(tabs, index), "completed")
	settings.setEnabled(false)
	yield(reopen(tabs, index), "completed")
	check("the switch at the top off: Refueling mode and the target dimmed too, no error line", tab._refuelingRow.modulate.a < 1.0 and tab._refuelTargetRow.modulate.a < 1.0 and not tab._refuelingError.visible)
	settings.setRefuelingMode(false)
	yield(reopen(tabs, index), "completed")
	check("each time the tab shows, Refueling mode's switch shows the stored state, and the target and the Transit reserve's switch follow it", not tab._refueling.pressed and target.disabled and tab._refuelTransit.disabled and tab._refuelTransitRow.modulate.a * tab._refuelTargetRow.modulate.a == tab.DIMMED.a)
	settings.setRefuelTarget(targetDesc.default)
	ship.shipConfig.erase("cargo")
	unit.free()

	# The switch for the hold, the Iron rule and the iron it keeps, with the switch that switches minerals off.
	settings.setEnabled(true)
	yield(reopen(tabs, index), "completed")
	check("the switch that switches minerals off off: the hold's and the Iron rule's switches disabled and dimmed, as the free space, the iron's value too", tab._countHold.disabled and tab._countHoldRow.modulate.a < 1.0 and tab._ironRule.disabled and tab._ironRuleRow.modulate == tab._reenableFreeRow.modulate and tab._ironRuleRow.modulate.a < 1.0 and ironValue.disabled and not ironBar.editable)
	tab._autoDisable.pressed = true
	check("on: the hold's and the Iron rule's switches enabled, not dimmed; the iron's value, the Iron rule off, disabled and dimmed", not tab._countHold.disabled and tab._countHoldRow.modulate == Color.white and not tab._ironRule.disabled and tab._ironRuleRow.modulate == Color.white and ironValue.disabled and not ironBar.editable and tab._ironTarget.modulate.a < 1.0)
	tab._countHold.pressed = not model.COUNT_HOLD.default
	check("pressing the hold's switch stores it", settings.isCountHold() == (not model.COUNT_HOLD.default) and hud.mineralConfig[modId].get("countHold") == (not model.COUNT_HOLD.default))
	tab._ironRule.pressed = true
	check("pressing the Iron rule's switch stores it, and enables the iron's value, not dimmed", settings.isIronRule() and hud.mineralConfig[modId].get("ironRule") == true and not ironValue.disabled and ironBar.editable and tab._ironTarget.modulate == Color.white)
	var ironStorage = ship.processedCargoCapacity
	ship.processedCargoCapacity = ironDesc.max * 10
	yield(reopen(tabs, index), "completed")
	var bigMax = ironBar.max_value
	var otherIron = ironDesc.min + ironDesc.step
	ironBar.value = otherIron
	check("a ship with room for more iron than IRON_TARGET's max: the bar reaches its max; moving it stores the iron, shown in its unit", bigMax == ironDesc.max and settings.getIronTarget() == otherIron and hud.mineralConfig[modId].get("ironTarget") == otherIron and ironValue.text == tab._ironTarget.format % CurrentGame.formatThousands(otherIron), [bigMax, settings.getIronTarget(), ironValue.text])
	ironBar.value = ironDesc.max
	ship.processedCargoCapacity = ironDesc.min + ironDesc.step * 1.5
	yield(reopen(tabs, index), "completed")
	check("a ship with room for less: the bar reaches the room, down to a step, showing the iron kept at most that; the stored value kept", ironBar.max_value == ironDesc.min + ironDesc.step and settings.ironTargetMax() == ironDesc.min + ironDesc.step and tab._ironTarget.value == ironDesc.min + ironDesc.step and settings.getIronTarget() == ironDesc.max, [ironBar.max_value, tab._ironTarget.value, settings.getIronTarget()])
	ship.processedCargoCapacity = ironDesc.min / 2.0
	check("a ship with room for less than IRON_TARGET's min: its min", settings.ironTargetMax() == ironDesc.min and settings.ironTargetKg() == ironDesc.min, settings.ironTargetMax())
	ship.processedCargoCapacity = ironStorage
	settings.setIronTarget(ironDesc.default)
	tab._ironRule.pressed = false
	tab._countHold.pressed = model.COUNT_HOLD.default
	tab._autoDisable.pressed = model.AUTO_DISABLE.default
	settings.setEnabled(false)
	yield(reopen(tabs, index), "completed")

	# The HUD: its info boxes ask the ship, with the HUD's row, whatever the switch
	settings.setEnabled(true)
	check("the HUD hands an identified chunk to its ship, with its own row, the switch on", handedToGame(hud, ship, chunk(ship, {"Be": most}, 1.0)))
	check("and a chunk not yet identified", handedToGame(hud, ship, unidentified()))
	settings.setEnabled(false)

	# The rule, on a ship of the game's ship-ctrl.gd: the HUD's row is its hud.config, where the settings live too
	var hudRow = row(CurrentGame.traceMinerals)
	var s = gameShip(shipScript, hudRow)
	var rule = s._geologyByMass()
	var heavy = chunk(s, {"Be": most}, 1.0)
	check("switched off, the game decides", asGame(s, heavy, [row(CurrentGame.traceMinerals), row(CurrentGame.traceMinerals, 1e12)], [true, false]))
	rule.setEnabled(true)
	for m in rule.minerals():
		rule.setMinMass(m, k)
	check("below a mineral's least mass: refused", not s.isValidMineralTarget(chunk(s, {"Be": k - 1}), hudRow))
	check("at a mineral's least mass: passes", s.isValidMineralTarget(chunk(s, {"Be": k}), hudRow))
	check("above a mineral's least mass: passes", s.isValidMineralTarget(chunk(s, {"Be": k + 1}), hudRow))
	check("water (H2O) is no mineral of the tab: a chunk of it alone is refused however much, even in a row with it switched on", not s.isValidMineralTarget(chunk(s, {"H2O": most}), hudRow) and not s.isValidMineralTarget(chunk(s, {"H2O": most}), row(["H2O"])))
	var entry4 = hudRow[rule.modId()]
	entry4.mineralOn["H2O"] = true
	entry4.minMass["H2O"] = mass.min
	check("even with a format-4 entry that switched it on, its least mass at the minimum", not s.isValidMineralTarget(chunk(s, {"H2O": most}), hudRow) and not rule.massRule().has("H2O"), rule.massRule())
	entry4.mineralOn.erase("H2O")
	entry4.minMass.erase("H2O")
	check("the row's own switches no longer count: a mineral switched on on the tab passes a row without it", s.isValidMineralTarget(chunk(s, {"Fe": k}), row(["Be"])) and s.isValidMineralTarget(chunk(s, {"Fe": k}), row([])))
	rule.setMineralOn("Be", false)
	check("a mineral switched off on the tab doesn't count, however much there is, even switched on in the row", not s.isValidMineralTarget(chunk(s, {"Be": most}), hudRow) and hudRow.minerals.has("Be"))
	rule.setMineralOn("Be", true)
	check("one of two minerals reaching its mass is enough", s.isValidMineralTarget(chunk(s, {"Be": k - 1, "Fe": k}), hudRow))
	check("two minerals both below their mass: refused", not s.isValidMineralTarget(chunk(s, {"Be": k - 1, "Fe": k - 1}), hudRow))
	check("no minerals: refused", not s.isValidMineralTarget(chunk(s, {}), hudRow))
	hudRow.minValue = 1e12
	var cheap = chunk(s, {"Be": k}, 1.0)
	check("the Minimum value no longer counts: a cheap chunk with the mass passes, where the game refuses it", s.isValidMineralTarget(cheap, hudRow) and not gameAnswer(s, cheap, hudRow))
	hudRow.minValue = 0
	check("the value no longer counts: a rich chunk without the mass is refused", not s.isValidMineralTarget(chunk(s, {"Be": k - 1}, 1e12), hudRow))
	rule.setMinMass("Fe", mass.min)
	check("each mineral's own mass counts: Fe at its minimum passes with that, Be still needs its own", s.isValidMineralTarget(chunk(s, {"Fe": float(mass.min)}), hudRow) and not s.isValidMineralTarget(chunk(s, {"Be": k - 1}), hudRow))
	for m in rule.minerals():
		rule.setMinMass(m, mass.min)
	var any = true
	for m in CurrentGame.traceMinerals:
		any = any and s.isValidMineralTarget(chunk(s, {m: float(mass.min)}), hudRow)
	check("every mass at its minimum: any mineral switched on that the chunk holds is enough, water never", any and not s.isValidMineralTarget(chunk(s, {"H2O": most}), hudRow))
	for m in rule.minerals():
		rule.setMineralOn(m, false)
	check("every mineral switched off on the tab: no identified chunk passes", not s.isValidMineralTarget(chunk(s, {"Be": most, "Fe": most, "H2O": most}), hudRow))
	for m in rule.minerals():
		rule.setMineralOn(m, rule.mineralDefault(m))
		rule.setMinMass(m, k)

	# An arm's or a drone plant's row: its own switches, H2O among them, its own Minimum value and albedo
	var armRow = row(["H2O", "Be"], 1e12, 50.0)
	check("a row with H2O switched on: water still never counts", not s.isValidMineralTarget(chunk(s, {"H2O": most}), armRow))
	var poor = chunk(s, {"Be": k}, 1.0)
	check("the row's Minimum value and albedo don't count for an identified chunk with the mass, which the game refuses", s.isValidMineralTarget(poor, armRow) and not gameAnswer(s, poor, armRow))
	check("a chunk not yet identified: the game decides, by the row's albedo", asGame(s, unidentified(), [row(["H2O", "Be"]), row(["H2O", "Be"], 0.0, 50.0)], [true, false]))
	check("a row without mineral targeting: the game decides", asGame(s, heavy, [{}, {"minerals": ["Be"]}], [true, true]))
	s.playerControlled = false
	s.ai = true
	s.aiTarget = heavy
	var itsTarget = asGame(s, heavy, [hudRow, armRow], [true, true])
	s.aiTarget = null
	check("another ship: the game decides", itsTarget and asGame(s, heavy, [hudRow, armRow], [false, false]))
	s.ai = false
	s.playerControlled = true
	rule.setEnabled(false)
	check("switched off again, the game decides the arm's row", asGame(s, poor, [armRow, row(["H2O", "Be"])], [false, true]))

	# Refueling mode, on a ship with the stub MPU (remass at 0.5 of the water, ore at 0.8, at its tuned speed): only W
	# switched on, every least mass 1,000 kg, an empty 10 t tank, 3 t of storage for each mineral.
	var rHud = row(CurrentGame.traceMinerals)
	var rArm = row(CurrentGame.traceMinerals)
	var made = refuelShip(rHud)
	var rs = made[0]
	var ru = made[1]
	var rst = rs._geologyByMass()
	rst.setEnabled(true)
	for m in rst.minerals():
		rst.setMineralOn(m, m == "W")
		rst.setMinMass(m, 1000)
	var wet = seen(rs, {"W": 50, "H2O": 4000})
	check("Refueling mode off: the masses refuse a water-rich chunk", not rs.isValidMineralTarget(wet, rHud) and not rst.isRefueling())
	rst.setRefuelingMode(true)
	check("on, the tank empty: it passes the HUD's row", chosenAre(rs, rHud, [wet], [wet]))
	check("and every other row the mod judges, an arm's", chosenAre(rs, rArm, [wet], [wet]))
	check("a chunk the masses pass still passes", rs.isValidMineralTarget(chunk(rs, {"W": 2000, "H2O": 2000}), rHud))
	var outside = chunk(rs, {"W": 50, "H2O": 4000})
	var away = seen(rs, {"W": 50, "H2O": 4000}, OFF_SCREEN)
	check("only chunks on screen: not one out of the tree, nor one off screen", chosenAre(rs, rHud, [wet, outside, away], [wet]))
	var dry = seen(rs, {"W": 50})
	check("only chunks with water", chosenAre(rs, rHud, [wet, dry], [wet]))
	# The MPU strips water only while a chunk's share of it is above _GEOLOGY_BY_MASS_WATER_LEFT and the chunk weighs
	# more than _GEOLOGY_BY_MASS_MASS_LEFT.
	var waterLeft = rs._GEOLOGY_BY_MASS_WATER_LEFT
	var massLeft = rs._GEOLOGY_BY_MASS_MASS_LEFT
	var damp = seen(rs, {"W": 100, "H2O": 100 * waterLeft / (1 - waterLeft)})
	var crumb = seen(rs, {"W": 1, "H2O": massLeft - 2})
	check("only chunks with water the MPU will strip: not one whose share of it is at most _GEOLOGY_BY_MASS_WATER_LEFT, nor one of at most _GEOLOGY_BY_MASS_MASS_LEFT", chosenAre(rs, rHud, [wet, damp, crumb], [wet]))
	var strippedOk = abs(rs._geologyByMassStripped(4000, 10) - (4010 - massLeft)) < 1e-6 and abs(rs._geologyByMassStripped(4000, 1000) - (5000 - 1000 / (1 - waterLeft))) < 1e-6 and rs._geologyByMassStripped(5, 100) == 0.0
	check("the water it strips: down to the larger of the mass left with _GEOLOGY_BY_MASS_WATER_LEFT of water and _GEOLOGY_BY_MASS_MASS_LEFT, none below", strippedOk, [rs._geologyByMassStripped(4000, 10), rs._geologyByMassStripped(4000, 1000)])
	rs.reactiveMass = rs.reactiveMassMax
	check("the tank full: none", chosenAre(rs, rHud, [wet], []))
	rs.reactiveMass = 0
	rs.shipConfig.processedCargo["W"] = rs.processedCargoCapacity
	check("W's storage full: still picked, venting allowed", chosenAre(rs, rHud, [wet], [wet]))
	rs.shipConfig.processedCargo.erase("W")

	# Your two chunks: W on with 500 kg, Fe off. The W chunk gives about 1,138 kg of remass.
	rs.identifiedObjects.clear()
	rst.setMinMass("W", 500)
	var rW = seen(rs, {"W": 124, "H2O": 2282})
	var rFe = seen(rs, {"Fe": 3479, "H2O": 4941})
	rs.reactiveMass = rs.reactiveMassMax - 1000
	check("2282 H2O + 124 W, under W's 500 kg, is picked; 4941 H2O + 3479 Fe, Fe off, isn't while the W chunk covers what is wanted", chosenAre(rs, rHud, [rW, rFe], [rW]))
	rs.reactiveMass = 0
	check("with the tank empty, the W chunk doesn't cover it: the Fe chunk is added", chosenAre(rs, rHud, [rW, rFe], [rW, rFe]))
	rW.position = OFF_SCREEN
	check("with the W chunk off screen, the Fe chunk is picked", chosenAre(rs, rHud, [rW, rFe], [rFe]))
	rW.position = ON_SCREEN
	rs.cargo.append(rW)
	check("with the W chunk in the hold, too", chosenAre(rs, rHud, [rW, rFe], [rFe]))
	rs.cargo.clear()
	rst.setMinMass("W", 1000)

	# Switched-off minerals: the least of them per kg of water first. 200 kg of remass wanted; each gives 500 or more.
	rs.identifiedObjects.clear()
	var lean = seen(rs, {"Fe": 20, "H2O": 1000})
	var fat = seen(rs, {"Fe": 200, "H2O": 4000})
	rs.reactiveMass = rs.reactiveMassMax - 200
	check("switched off: 1000 H2O + 20 Fe before 4000 H2O + 200 Fe", chosenAre(rs, rHud, [lean, fat], [lean]))
	rs.reactiveMass = 0
	check("switched off, the tank empty: both", chosenAre(rs, rHud, [lean, fat], [lean, fat]))

	# Switched-on minerals, nothing vented: the most water first, then the most mineral. Two chunks so light in W that
	# the MPU stops at _GEOLOGY_BY_MASS_MASS_LEFT for both, with the same water stripped.
	rs.identifiedObjects.clear()
	var twinA = seen(rs, {"W": 18, "H2O": 1000})
	var twinB = seen(rs, {"W": 10, "H2O": 1008})
	rs.reactiveMass = rs.reactiveMassMax - 200
	check("switched on, nothing vented, the same water stripped: the most W first", chosenAre(rs, rHud, [twinA, twinB], [twinA]))
	rs.identifiedObjects.clear()
	var rich = seen(rs, {"W": 400, "H2O": 1000})
	var thin = seen(rs, {"W": 100, "H2O": 3000})
	check("switched on, nothing vented: the most water first", chosenAre(rs, rHud, [rich, thin], [thin]))
	rs.reactiveMass = 0
	check("switched on, the tank empty: both", chosenAre(rs, rHud, [rich, thin], [rich, thin]))
	holdChunk(rs, "W", 26.0, 0.2)
	check("the water of the chunks in the hold covers the tank: none", chosenAre(rs, rHud, [rich, thin], []))
	rs.cargo.clear()
	# A chunk the arm holds that the masses pass doesn't give its water, since the arm can still lose it: it is no
	# candidate, and keeps passing. In the hold, the same chunk's water counts.
	var passing = holdChunk(rs, "W", 24.0, 1.0 / 12)
	rs.cargo.clear()
	rs.temporaryCargo.append(passing)
	rs.identifiedObjects[hash(passing)] = [{"W": 2000, "H2O": 22000}, 0.0, Vector2.ZERO, passing]
	check("the water of a chunk the arm holds that passes the masses doesn't count: both", chosenAre(rs, rHud, [rich, thin], [rich, thin]) and rs.isValidMineralTarget(passing, rHud))
	rs.temporaryCargo.clear()
	rs.cargo.append(passing)
	check("the same chunk in the hold: its water covers the tank, none", chosenAre(rs, rHud, [rich, thin], []))
	rs.cargo.clear()
	rs.identifiedObjects.erase(hash(passing))
	check("out of the hold, the tank is wanted again: both", chosenAre(rs, rHud, [rich, thin], [rich, thin]))

	# Vented ore: 400 kg of W at 0.8 is 320 kg once processed, 100 kg is 80.
	rs.reactiveMass = rs.reactiveMassMax - 200
	holdChunk(rs, "W", 3.75, 1.0)
	check("the hold's W fills W's storage: the chunk that vents less per kg of water first", chosenAre(rs, rHud, [rich, thin], [thin]))
	rs.cargo.clear()
	# Taken in turn, in the order of the most water: each one's ore uses up the room it takes.
	rs.identifiedObjects.clear()
	var c1 = seen(rs, {"W": 400, "H2O": 1200})
	var c2 = seen(rs, {"W": 300, "H2O": 1100})
	var c3 = seen(rs, {"W": 10, "H2O": 1000})
	rs.reactiveMass = rs.reactiveMassMax - 800
	rs.shipConfig.processedCargo["W"] = rs.processedCargoCapacity - 328
	check("taken in turn: 328 kg of room, the first takes 320, so the second would vent 232 kg and the third (8 kg) goes before it", chosenAre(rs, rHud, [c1, c2, c3], [c1, c3]))
	rs.temporaryCargo.append(c2)
	check("a held chunk's ore uses up the room first: the held 300 W takes 240 of 328 kg, so the 400 W would vent and the 10 W goes", chosenAre(rs, rHud, [c1, c2, c3], [c2, c3]))
	rs.temporaryCargo.clear()
	rs.shipConfig.processedCargo.erase("W")
	rs.processedCargoStorageType = "amorphic"
	rs.shipConfig.processedCargo["Pt"] = rs.processedCargoCapacity - 300
	rs.identifiedObjects.clear()
	c1 = seen(rs, {"W": 300, "H2O": 1200})
	c2 = seen(rs, {"W": 100, "H2O": 1100})
	c3 = seen(rs, {"W": 60, "H2O": 1000})
	check("one store for every mineral, 300 kg left by the Pt: the first takes 240, the second's 80 would vent, the third's 48 fits", chosenAre(rs, rHud, [c1, c2, c3], [c1, c3]))
	rs.shipConfig.processedCargo.erase("Pt")
	rs.processedCargoStorageType = "divided"
	rs.identifiedObjects.clear()
	var soaked = seen(rs, {"W": 400, "H2O": 3000})
	var lean2 = seen(rs, {"W": 100, "H2O": 1000})
	rs.shipConfig.processedCargo["W"] = rs.processedCargoCapacity
	rs.reactiveMass = rs.reactiveMassMax - 200
	check("W's storage full: the chunk that vents less per kg of water first, though it has less water", chosenAre(rs, rHud, [soaked, lean2], [lean2]))
	ru.removeChunks = false
	check("an MPU that keeps the chunks whole vents nothing: the most water first", chosenAre(rs, rHud, [soaked, lean2], [soaked]))
	ru.removeChunks = true
	rs.shipConfig.processedCargo.erase("W")

	# Chunks the ship works on (held, or a system's target): taken first, wherever they are. 1000 H2O gives 495 kg.
	rs.identifiedObjects.clear()
	var held = seen(rs, {"W": 10, "H2O": 1000})
	var better = seen(rs, {"W": 400, "H2O": 1200})
	check("before: the wetter one alone", chosenAre(rs, rArm, [held, better], [better]))
	rs.temporaryCargo.append(held)
	check("held by the arm: it stays picked and covers the need, so the better one isn't", chosenAre(rs, rArm, [held, better], [held]))
	rs.reactiveMass = rs.reactiveMassMax - 1000
	check("held, not enough: the better one is added", chosenAre(rs, rArm, [held, better], [held, better]))
	rs.temporaryCargo.clear()
	rs.reactiveMass = rs.reactiveMassMax - 200
	held.position = OFF_SCREEN
	rs.systemTargets[hash(held)] = 1
	check("a system's target, off screen: still picked", chosenAre(rs, rArm, [held, better], [held]))
	rs.reactiveMass = rs.reactiveMassMax
	check("the tank at the target: a system's target is let go too", chosenAre(rs, rArm, [held, better], []))
	rs.systemTargets.clear()
	# A chunk with a mineral switched off comes only after every switched-on one, while what is wanted isn't covered.
	rs.identifiedObjects.clear()
	var onW = seen(rs, {"W": 10, "H2O": 2000})
	var offFe = seen(rs, {"Fe": 20, "H2O": 1000})
	rs.reactiveMass = rs.reactiveMassMax - 900
	check("a switched-on chunk on screen that covers what is wanted: the switched-off one isn't picked", chosenAre(rs, rHud, [onW, offFe], [onW]))
	rs.reactiveMass = rs.reactiveMassMax - 1500
	check("one that doesn't cover it: the switched-off one is added", chosenAre(rs, rHud, [onW, offFe], [onW, offFe]))
	rs.temporaryCargo.append(onW)
	check("the switched-on chunk held, not enough: the switched-off one too", chosenAre(rs, rHud, [onW, offFe], [onW, offFe]))
	rs.temporaryCargo.clear()
	rs.reactiveMass = 0
	rs.cargo.append(onW)
	check("in the hold: never a candidate", chosenAre(rs, rHud, [onW, offFe], [offFe]))
	rs.cargo.clear()
	# A chunk with the iron the Iron rule switched off comes only after every one with another mineral switched off:
	# then the least of that iron per kg of water first. Each chunk gives about 495 kg of remass.
	rs.identifiedObjects.clear()
	var offPt = seen(rs, {"Pt": 200, "H2O": 1000})
	var ironLean = seen(rs, {"Fe": 5, "H2O": 1000})
	var ironFat = seen(rs, {"Fe": 50, "H2O": 1000})
	var ironAll = [offPt, ironLean, ironFat]
	rs.reactiveMass = rs.reactiveMassMax - 200
	var byHand = chosenAre(rs, rHud, ironAll, [ironLean])
	rst.setAutoDisable(true)
	rst.setIronRule(true)
	rs.shipConfig.processedCargo["Fe"] = rst.ironTargetKg()
	rs._physics_process(rs._GEOLOGY_BY_MASS_REENABLE_INTERVAL)
	check("Fe switched off by hand: the least switched-off mineral per kg of water first; by the Iron rule, the chunk with another mineral switched off first", byHand and rst.ironRuling() and not rst.isMineralOn("Fe") and chosenAre(rs, rHud, ironAll, [offPt]))
	rs.reactiveMass = rs.reactiveMassMax - 700
	check("by the Iron rule, two chunks wanted: then the least iron per kg of water", chosenAre(rs, rHud, ironAll, [offPt, ironLean]))
	rst.setIronRule(false)
	rst.setAutoDisable(false)
	rs.shipConfig.processedCargo.erase("Fe")
	rs.reactiveMass = 0

	# The target: the tank, with the water of the chunks in the hold, against REFUEL_TARGET of it; once reached, chunks
	# pass again only past the restart gap, one step of REFUEL_TARGET's slider.
	rs.identifiedObjects.clear()
	var tc = seen(rs, {"Fe": 300, "H2O": 3000})
	var gapShare = targetDesc.step / 100.0
	rs.reactiveMass = rs.reactiveMassMax * 0.9
	rst.setRefuelTarget(90)
	check("target 90 %: at 90 % of the tank, none", chosenAre(rs, rHud, [tc], []))
	rs.reactiveMass = rs.reactiveMassMax * (0.89 - gapShare)
	check("target 90 %: past the restart gap below it, picked", chosenAre(rs, rHud, [tc], [tc]))
	var needed = (gapShare + 0.01) * rs.reactiveMassMax
	holdChunk(rs, "Fe", 1.1 * needed / (ru.remassEfficiency * 1000 * (1 - 0.2 / (1 - waterLeft))), 0.2)
	check("target 90 %: there, with the remass to come from the hold covering the rest, none", chosenAre(rs, rHud, [tc], []))
	rs.cargo.clear()
	rst.setRefuelTarget(model.REFUEL_TARGET.default)
	rs.reactiveMass = rs.reactiveMassMax * (targetDesc.default / 100.0 - 2 * gapShare)
	check("the target at its default: two steps below it, picked", chosenAre(rs, rHud, [tc], [tc]))
	var gapKg = rs.reactiveMassMax * gapShare
	rs.reactiveMass = rs.reactiveMassMax
	var reached = chosenAre(rs, rHud, [tc], [])
	rs.reactiveMass = rs.reactiveMassMax - gapKg
	var atGap = chosenAre(rs, rHud, [tc], [])
	rs.reactiveMass = rs.reactiveMassMax - gapKg - 1
	var pastGap = chosenAre(rs, rHud, [tc], [tc])
	check("the restart gap: once the target is reached, none with one step of REFUEL_TARGET's slider wanted, picked with more", reached and atGap and pastGap)
	rs.reactiveMass = rs.reactiveMassMax - 1
	var downTo = chosenAre(rs, rHud, [tc], [tc])
	rs.reactiveMass = rs.reactiveMassMax
	var stopped = chosenAre(rs, rHud, [tc], [])
	rs.reactiveMass = rs.reactiveMassMax - 1
	var notAgain = chosenAre(rs, rHud, [tc], [])
	check("once picking, still picked with 1 kg wanted; none at the target, and none again with 1 kg wanted", downTo and stopped and notAgain)
	rs.reactiveMass = rs.reactiveMassMax - gapKg - 1
	var picking = chosenAre(rs, rHud, [tc], [tc])
	rst.setRefuelingMode(false)
	chosenAre(rs, rHud, [tc], [])
	rst.setRefuelingMode(true)
	rs.reactiveMass = rs.reactiveMassMax - 1
	check("Refueling mode switched off and on again: it starts from the gap", picking and chosenAre(rs, rHud, [tc], []))
	rs.reactiveMass = 0

	# What stops it: the MPU switched off, making no remass, or another piece in its slot; the switch at the top off.
	ru.enabled = false
	check("the MPU switched off: REFUELING_MPU_OFF, none", rst.refuelingProblem() == model.REFUELING_MPU_OFF and chosenAre(rs, rHud, [tc], []))
	ru.enabled = true
	ru.remassEfficiency = 0.0
	check("an MPU that makes no remass: REFUELING_NO_REMASS, none", rst.refuelingProblem() == model.REFUELING_NO_REMASS and chosenAre(rs, rHud, [tc], []))
	ru.remassEfficiency = 0.5
	rs.shipConfig.cargo.equipment = "SYSTEM_CARGO_BAFFLES"
	check("another piece in the MPU's slot: REFUELING_NO_MPU, none", rst.refuelingProblem() == model.REFUELING_NO_MPU and chosenAre(rs, rHud, [tc], []))
	rs.shipConfig.cargo.equipment = ru.systemName
	check("the MPU again: no problem, picked", rst.refuelingProblem() == "" and chosenAre(rs, rHud, [tc], [tc]))
	# An MPU on a part that moves, as the EIME's on its claws (ships/EIME.tscn): a child of that part, which the ship
	# keeps in externalSystems (MineralProcessingUnit.gd registerExternal).
	var claw = Node2D.new()
	rs.remove_child(ru)
	claw.add_child(ru)
	rs.add_child(claw)
	rs.externalSystems.append(ru)
	check("an MPU on a part that moves, in the ship's externalSystems (the EIME's claws): found, no problem, picked", rst.mpu() == ru and rst.refuelingProblem() == "" and chosenAre(rs, rHud, [tc], [tc]))
	rs.externalSystems.erase(ru)
	claw.remove_child(ru)
	rs.add_child(ru)
	claw.free()
	rst.setEnabled(false)
	check("the switch at the top off: the game decides again", not rst.isRefueling() and asGame(rs, tc, [rHud], [true]))
	rst.setEnabled(true)
	ru.tuned = ru.kgps * 1.5
	var eff = rs._geologyByMassEfficiencies(ru)
	check("the MPU tuned to 1.5 times its speed: the efficiencies of the game's getParameters", abs(eff[0] - pow(ru.remassEfficiency, 0.5)) < 1e-6 and abs(eff[1] - pow(ru.mineralEfficiency, 1.5)) < 1e-6, eff)
	ru.tuned = ru.kgps
	chosenAre(rs, rHud, [tc], [tc])
	var late = seen(rs, {"Fe": 300, "H2O": 3000})
	var cached = not rs.isValidMineralTarget(late, rHud)
	rs._geologyByMassChosenAt -= rs._GEOLOGY_BY_MASS_REFUEL_INTERVAL * 1000
	check("the picks are kept for _GEOLOGY_BY_MASS_REFUEL_INTERVAL: a chunk seen since passes only once that is up", cached and rs.isValidMineralTarget(late, rHud))

	# The Transit reserve (REFUEL_TRANSIT), the HUD's figure (sensor return.fuel), given by a ship whose sensorGet is
	# the game's but for it.
	var transitScript = GDScript.new()
	transitScript.source_code = "extends \"%s\"\nvar returnFuel = 0.0\nfunc sensorGet(sensor):\n\treturn returnFuel if sensor == \"return.fuel\" else .sensorGet(sensor)\n" % SHIP
	transitScript.reload()
	var tHud = row(CurrentGame.traceMinerals)
	var ts = refuelShip(tHud, transitScript)[0]
	var tst = ts._geologyByMass()
	tst.setEnabled(true)
	for m in tst.minerals():
		tst.setMineralOn(m, m == "W")
		tst.setMinMass(m, 1000)
	tst.setRefuelingMode(true)
	tst.setRefuelTarget(50)
	var tChunk = seen(ts, {"W": 10, "H2O": 3000})
	ts.reactiveMass = ts.reactiveMassMax * 0.5
	ts.returnFuel = ts.reactiveMassMax * 0.8
	check("the Transit reserve's switch off: a Transit reserve above the target doesn't count, none at the target", chosenAre(ts, tHud, [tChunk], []))
	tst.setRefuelTransit(true)
	check("on: the Transit reserve above the target is the target, picked", chosenAre(ts, tHud, [tChunk], [tChunk]))
	ts.reactiveMass = ts.reactiveMassMax * 0.8
	check("on: none once the tank reaches it", chosenAre(ts, tHud, [tChunk], []))
	ts.returnFuel = ts.reactiveMassMax * 2
	ts.reactiveMass = ts.reactiveMassMax * 0.9
	var aboveTank = chosenAre(ts, tHud, [tChunk], [tChunk])
	ts.reactiveMass = ts.reactiveMassMax
	check("on: a Transit reserve above the tank: up to the full tank, picked below it, none full", aboveTank and chosenAre(ts, tHud, [tChunk], []))
	ts.returnFuel = ts.reactiveMassMax * 0.2
	ts.reactiveMass = ts.reactiveMassMax * 0.4
	check("on: a Transit reserve below the target: the target counts, picked below it", chosenAre(ts, tHud, [tChunk], [tChunk]))

	# The wide rows (_geologyByMassRows): the HUD's and the AR-1500 arm's, each its system's own mineralConfig, let every
	# candidate through, wherever it is; the other rows only the pick: the NT Mining Companion's cradle (a DockingArm
	# without pickupOnlyMineralTargets), a drone plant's, a copy of the HUD's (rows compare by reference). The HUD is a
	# child of the ship; the arm, the cradle and the drone plant are each the piece a hardpoint holds
	# (harness/weapon_slot.gd, its `system`), as the game mounts them (weapons/WeaponSlot.tscn); a hardpoint may be empty.
	var hudScript = GDScript.new()
	hudScript.source_code = "extends Node\nvar mineralConfig = {}\nfunc isValidMineralTarget(_body):\n\treturn false\n"
	hudScript.reload()
	var wHud = Node.new()
	wHud.set_script(hudScript)
	wHud.mineralConfig = rHud
	rs.add_child(wHud)
	var wSlots = []
	var wArm = Node.new()
	wArm.set_script(load("res://harness/geology_system.gd"))
	wArm.mineralConfig = rArm
	var rCradle = row(CurrentGame.traceMinerals)
	var wCradle = Node.new()
	wCradle.set_script(load("res://harness/geology_system.gd"))
	wCradle.pickupOnlyMineralTargets = false
	wCradle.mineralConfig = rCradle
	var plantScript = GDScript.new()
	plantScript.source_code = "extends Node\nvar mineralConfig = {}\n"
	plantScript.reload()
	var rDrones = row(CurrentGame.traceMinerals)
	var wPlant = Node.new()
	wPlant.set_script(plantScript)
	wPlant.mineralConfig = rDrones
	for piece in [wArm, wCradle, wPlant, null]:
		var wSlot = Node2D.new()
		wSlot.set_script(load("res://harness/weapon_slot.gd"))
		if piece != null:
			wSlot.add_child(piece)
			wSlot.system = piece
		rs.add_child(wSlot)
		wSlots.append(wSlot)
	rs.identifiedObjects.clear()
	var wBest = seen(rs, {"W": 10, "H2O": 3000})
	var wNext = seen(rs, {"W": 10, "H2O": 2000})
	var wOff = seen(rs, {"Fe": 20, "H2O": 1000})
	var wBehind = seen(rs, {"W": 10, "H2O": 1000}, OFF_SCREEN)
	var wAll = [wBest, wNext, wOff, wBehind]
	rs.reactiveMass = rs.reactiveMassMax - 1000
	check("the HUD's and the arm's rows, the arm on a hardpoint: every candidate, beyond what is wanted, with a mineral switched off, off screen", chosenAre(rs, rHud, wAll, wAll) and chosenAre(rs, rArm, wAll, wAll))
	check("the cradle's row and a drone plant's, each on a hardpoint, and a copy of the HUD's: only the pick", chosenAre(rs, rCradle, wAll, [wBest]) and chosenAre(rs, rDrones, wAll, [wBest]) and chosenAre(rs, rHud.duplicate(true), wAll, [wBest]))
	rs.reactiveMass = rs.reactiveMassMax
	check("the tank at the target: none, on the wide rows too", chosenAre(rs, rHud, wAll, []) and chosenAre(rs, rArm, wAll, []))
	# The arm on a hardpoint on a part that moves, as the ND-LIS Kitsune's on its front (ships/kitsune.tscn): a child of
	# that part, which the ship keeps in externalSystems (ships/WeaponSlot.gd registerExternal).
	var wArmSlot = wSlots[0]
	var wFront = Node2D.new()
	rs.remove_child(wArmSlot)
	wFront.add_child(wArmSlot)
	rs.add_child(wFront)
	rs.externalSystems.append(wArmSlot)
	rs.reactiveMass = rs.reactiveMassMax - 1000
	check("the arm on a hardpoint on a part that moves, in the ship's externalSystems (the ND-LIS Kitsune's front): its row lets every candidate through", chosenAre(rs, rArm, wAll, wAll))
	rs.externalSystems.erase(wArmSlot)
	wFront.remove_child(wArmSlot)
	rs.add_child(wArmSlot)
	wFront.free()

	# The shade of each candidate (_geologyByMassShade), for its info box, while the Iron rule doesn't act its waste
	# share: the kg the MPU would vent and those of the minerals switched off, over those and the water it strips; -1 for
	# a chunk that is none.
	rs.reactiveMass = 0
	rs.identifiedObjects.clear()
	var sClean = seen(rs, {"W": 10, "H2O": 1000})
	var sMixed = seen(rs, {"W": 10, "Fe": 100, "H2O": 1000})
	var sFar = seen(rs, {"Fe": 100, "H2O": 1000}, OFF_SCREEN)
	var sPassing = seen(rs, {"W": 2000, "H2O": 1000})
	var sDry = seen(rs, {"W": 10})
	var sHeld = seen(rs, {"W": 10, "H2O": 1000})
	rs.cargo.append(sHeld)
	rs._geologyByMassChosenAt = -1
	var mixedShare = 100 / (100 + strippedKg(1000, 110, waterLeft, massLeft))
	var farShare = 100 / (100 + strippedKg(1000, 100, waterLeft, massLeft))
	var shares = [rs._geologyByMassShade(sClean), rs._geologyByMassShade(sMixed), rs._geologyByMassShade(sFar)]
	check("the waste share: none for a chunk with nothing wasted; a mineral switched off counts, on screen or off", shares[0] == 0.0 and abs(shares[1] - mixedShare) < 1e-6 and abs(shares[2] - farShare) < 1e-6, [shares, mixedShare, farShare])
	check("no share (-1) for a chunk the masses pass, one without water, one in the hold, one not identified", rs._geologyByMassShade(sPassing) == -1.0 and rs._geologyByMassShade(sDry) == -1.0 and rs._geologyByMassShade(sHeld) == -1.0 and rs._geologyByMassShade(unidentified()) == -1.0)
	rs.cargo.clear()
	rs.shipConfig.processedCargo["W"] = rs.processedCargoCapacity
	rs._geologyByMassChosenAt = -1
	var ventShare = 10 / (10 + strippedKg(1000, 10, waterLeft, massLeft))
	check("the ore the MPU would vent counts, its storage full", abs(rs._geologyByMassShade(sClean) - ventShare) < 1e-6, [rs._geologyByMassShade(sClean), ventShare])
	rs.shipConfig.processedCargo.erase("W")
	rst.setMineralOn("Fe", true)
	rs._geologyByMassChosenAt = -1
	var feBefore = rs._geologyByMassShade(sFar)
	rst.setAutoDisable(true)
	rst.setIronRule(true)
	rs.shipConfig.processedCargo["Fe"] = rst.ironTargetKg()
	rs._physics_process(rs._GEOLOGY_BY_MASS_REENABLE_INTERVAL)
	# While the Iron rule acts, the shade of a chunk with the iron it switched off lies above _GEOLOGY_BY_MASS_IRON_SHADE,
	# and that of a chunk without it below: 100 kg of Pt, switched off by hand, wastes as much as sFar's 100 kg of Fe.
	var ironShade = rs._GEOLOGY_BY_MASS_IRON_SHADE
	var sPt = seen(rs, {"Pt": 100, "H2O": 1000})
	rs._geologyByMassChosenAt = -1
	var ironShades = [rs._geologyByMassShade(sFar), rs._geologyByMassShade(sPt), rs._geologyByMassShade(sClean)]
	check("iron switched on, nothing wasted; switched off by the Iron rule, it counts, its share shown above _GEOLOGY_BY_MASS_IRON_SHADE", feBefore == 0.0 and not rst.isMineralOn("Fe") and abs(ironShades[0] - (ironShade + farShare * (1 - ironShade))) < 1e-6, [feBefore, ironShades])
	check("while the Iron rule acts, a chunk without that iron: its share shown below _GEOLOGY_BY_MASS_IRON_SHADE, none wasted at 0", abs(ironShades[1] - farShare * ironShade) < 1e-6 and ironShades[2] == 0.0, ironShades)
	rs.identifiedObjects.erase(hash(sPt))
	rst.setIronRule(false)
	rst.setAutoDisable(false)
	rst.setMineralOn("Fe", false)
	rs.shipConfig.processedCargo.erase("Fe")
	rs.reactiveMass = rs.reactiveMassMax
	rs._geologyByMassChosenAt = -1
	var atTarget = rs._geologyByMassShade(sClean)
	rs.reactiveMass = 0
	rs.playerControlled = false
	rs._geologyByMassChosenAt = -1
	check("no share with the tank at the target, nor on another ship", atTarget == -1.0 and rs._geologyByMassShade(sClean) == -1.0)
	rs.playerControlled = true

	# The info box (the game's hud/MineralMark.gd; with the mod, its extension), with the parts of hud/MineralMark.tscn
	# it reads: a PanelContainer with the game's style (border (0, 2, 0), shared by every box), its GridContainer of
	# Labels, and the Price Label.
	var mark = Node2D.new()
	mark.set_script(load("res://hud/MineralMark.gd"))
	var panel = PanelContainer.new()
	panel.name = "PanelContainer"
	var gameStyle = StyleBoxFlat.new()
	gameStyle.border_color = Color(0, 2, 0)
	panel.set("custom_styles/panel", gameStyle)
	mark.add_child(panel)
	var cells = GridContainer.new()
	cells.name = "GridContainer"
	panel.add_child(cells)
	var priceCell = Label.new()
	priceCell.name = "Price"
	panel.add_child(priceCell)
	for i in 3:
		cells.add_child(Label.new())
	mark.gc = cells
	mark.priceLabel = priceCell
	check("the info box's script is the mod's extension", mark.has_method("_geologyByMassPaint"))
	var stops = mark._GEOLOGY_BY_MASS_SHADES
	var brightness = mark._GEOLOGY_BY_MASS_SHADE_BRIGHTNESS
	var painted = []
	var expectPaint = []
	var dimText = true
	for sample in [[0.0, stops[0]], [0.5 / (stops.size() - 1), stops[0].linear_interpolate(stops[1], 0.5)], [1.0 / (stops.size() - 1), stops[1]], [1.0, stops[stops.size() - 1]], [2.0, stops[stops.size() - 1]]]:
		mark._geologyByMassPaint(sample[0])
		var textColour = Color(sample[1].r * brightness, sample[1].g * brightness, sample[1].b * brightness)
		var style = panel.get("custom_styles/panel")
		var allText = true
		for label in cells.get_children() + [priceCell]:
			allText = allText and label.has_color_override("font_color") and near(label.get_color("font_color"), textColour)
		var border = Color(textColour.r * mark._GEOLOGY_BY_MASS_BORDER, textColour.g * mark._GEOLOGY_BY_MASS_BORDER, textColour.b * mark._GEOLOGY_BY_MASS_BORDER)
		painted.append(allText and style != gameStyle and near(style.border_color, border))
		expectPaint.append(true)
		dimText = dimText and textColour.r <= 1.0 and textColour.g <= 1.0 and textColour.b <= 1.0
	check("painted: every Label's text in the share's colour between _GEOLOGY_BY_MASS_SHADES, at _GEOLOGY_BY_MASS_SHADE_BRIGHTNESS, the border in a copy of the style at _GEOLOGY_BY_MASS_BORDER times the text; above 1, the last colour", painted == expectPaint, painted)
	check("the text never brighter than the game's white text (no channel above 1); the game's own style untouched", dimText and gameStyle.border_color == Color(0, 2, 0))
	mark._geologyByMassPaint(-1.0)
	var gameLookBack = panel.get("custom_styles/panel") == gameStyle
	for label in cells.get_children() + [priceCell]:
		gameLookBack = gameLookBack and not label.has_color_override("font_color")
	check("-1: the game's look back, the game's style and no colour of the box's own", gameLookBack)
	var shadeInterval = mark._GEOLOGY_BY_MASS_SHADE_INTERVAL
	mark.ship = rs
	mark.target = sMixed
	rs._geologyByMassChosenAt = -1
	mark._physics_process(shadeInterval)
	var mixedText = mark._geologyByMassScaled(mark._geologyByMassColour(mixedShare), brightness)
	var asked = near(priceCell.get_color("font_color"), mixedText)
	mark.target = sClean
	mark._physics_process(shadeInterval / 2)
	var notYet = near(priceCell.get_color("font_color"), mixedText)
	mark._physics_process(shadeInterval / 2)
	var cleanText = mark._geologyByMassScaled(stops[0], brightness)
	check("each _GEOLOGY_BY_MASS_SHADE_INTERVAL the box asks its ship for its chunk's share and paints it, not before", asked and notYet and near(priceCell.get_color("font_color"), cleanText))
	var late2 = Label.new()
	cells.add_child(late2)
	mark._physics_process(shadeInterval)
	check("a Label the box adds later is painted at the next ask", late2.has_color_override("font_color") and near(late2.get_color("font_color"), cleanText))
	rs.reactiveMass = rs.reactiveMassMax
	rs._geologyByMassChosenAt = -1
	mark._physics_process(shadeInterval)
	check("its chunk no longer fuel: the game's look back", panel.get("custom_styles/panel") == gameStyle and not priceCell.has_color_override("font_color"))
	rs.reactiveMass = 0

	# The PopIn the box plays (MineralMark.gd _process plays the animation its `play` names): the game's
	# (harness/geology_popin.tres, from hud/MineralMark.tscn) on an AnimationPlayer where the scene has it, the mod's
	# _ready called directly (the game's only draws the box's error). While the mod applies, the box's own copy:
	# identifyValue alone, where the game calls identifyMinerals, so the ship gets the masses and the value in one record;
	# every key up to the GridContainer's last where the game has it, every later one (the Price Label's, the box's
	# margins) sooner by the time from identifyMinerals to identifyValue, and the animation as much shorter.
	var gamePopIn = load("res://harness/geology_popin.tres")
	var popPlayer = AnimationPlayer.new()
	popPlayer.name = "AnimationPlayer"
	popPlayer.add_animation("PopIn", gamePopIn.duplicate())
	mark.add_child(popPlayer)
	mark.animation = popPlayer
	mark._ready()
	var quickName = mark._GEOLOGY_BY_MASS_POP_IN
	var hasQuick = popPlayer.has_animation(quickName)
	check("while the mod applies, the box plays its own copy of PopIn, the game's left as it was", mark.play == quickName and hasQuick and sameAnimation(popPlayer.get_animation("PopIn"), gamePopIn), [mark.play, hasQuick])
	var quick = popPlayer.get_animation(quickName) if hasQuick else Animation.new()
	var mineralsAt = -1.0
	var valueAt = -1.0
	for pair in methodKeys(gamePopIn):
		if pair[1] == "identifyMinerals":
			mineralsAt = pair[0]
		elif pair[1] == "identifyValue":
			valueAt = pair[0]
	var cut = valueAt - mineralsAt
	var quickCalls = methodKeys(quick)
	check("its copy calls identifyValue alone, where the game calls identifyMinerals", mineralsAt >= 0 and cut > 0 and quickCalls.size() == 1 and quickCalls[0][1] == "identifyValue" and is_equal_approx(quickCalls[0][0], mineralsAt), [mineralsAt, valueAt, quickCalls])
	var gridShown = 0.0
	for track in gamePopIn.get_track_count():
		if gamePopIn.track_get_type(track) != Animation.TYPE_METHOD and str(gamePopIn.track_get_path(track)).begins_with("PanelContainer/GridContainer:"):
			for key in gamePopIn.track_get_key_count(track):
				gridShown = max(gridShown, gamePopIn.track_get_key_time(track, key))
	var keysAsExpected = true
	var keysMoved = 0
	for track in gamePopIn.get_track_count():
		if gamePopIn.track_get_type(track) == Animation.TYPE_METHOD:
			continue
		var quickTrack = quick.find_track(gamePopIn.track_get_path(track))
		if quickTrack < 0 or quick.track_get_key_count(quickTrack) != gamePopIn.track_get_key_count(track):
			keysAsExpected = false
			break
		for key in gamePopIn.track_get_key_count(track):
			var at = gamePopIn.track_get_key_time(track, key)
			if at > gridShown:
				at -= cut
				keysMoved += 1
			keysAsExpected = keysAsExpected and is_equal_approx(quick.track_get_key_time(quickTrack, key), at) and str(quick.track_get_key_value(quickTrack, key)) == str(gamePopIn.track_get_key_value(track, key)) and quick.track_get_key_transition(quickTrack, key) == gamePopIn.track_get_key_transition(track, key)
	check("every key up to the GridContainer's last where the game has it, every later one sooner by the time from identifyMinerals to identifyValue, the animation as much shorter", keysAsExpected and keysMoved > 0 and is_equal_approx(quick.length, gamePopIn.length - cut), [gridShown, cut, keysMoved, quick.length, gamePopIn.length])
	var priceOn = -1.0
	var priceVisible = quick.find_track(NodePath("PanelContainer/Price:visible"))
	for key in (quick.track_get_key_count(priceVisible) if priceVisible >= 0 else 0):
		if priceOn < 0 and quick.track_get_key_value(priceVisible, key) == true:
			priceOn = quick.track_get_key_time(priceVisible, key)
	check("the Price Label shown by the time the copy stores the masses and the value", priceOn >= 0 and priceOn <= mineralsAt, [priceOn, mineralsAt])
	# The game's PopIn while the mod doesn't apply (Bypass mode on, the switch off) and for a box without a ship; and
	# for a PopIn without either call or calling identifyValue first.
	var gamePlays = []
	for how in ["bypass", "off", "no ship"]:
		if popPlayer.has_animation(quickName):
			popPlayer.remove_animation(quickName)
		mark.play = "PopIn"
		if how == "bypass":
			rst.setBypassMode(true)
		elif how == "off":
			rst.setEnabled(false)
		else:
			mark.ship = null
		mark._ready()
		gamePlays.append(mark.play == "PopIn" and not popPlayer.has_animation(quickName))
		rst.setBypassMode(false)
		rst.setEnabled(true)
		mark.ship = rs
	check("the game's PopIn while the mod doesn't apply (Bypass mode on, the switch off), and for a box without a ship", gamePlays == [true, true, true], gamePlays)
	var oddPopIns = [movedCall(gamePopIn, "identifyValue"), movedCall(gamePopIn, "identifyMinerals"), movedCall(gamePopIn, "identifyValue", mineralsAt / 2)]
	var noCopies = []
	for odd in oddPopIns:
		noCopies.append(mark._geologyByMassQuickened(odd) == null)
	check("no copy of a PopIn without identifyValue, without identifyMinerals, or calling identifyValue first: the game's", noCopies == [true, true, true], noCopies)
	mark.free()
	for wideNode in [wHud] + wSlots:
		wideNode.free()

	# The full cargo alarm: the processed cargo list (the game's, with the mod its extension) on a stub ship whose W and
	# Fe storages are full, Fe switched off on the tab. The game drops a mineral from `alerted` only while it has a row
	# (at least `minimum`), so Fe goes below full, not to nothing, to be full again.
	var cargoShip = makeShip({"hud": {"config": row(CurrentGame.traceMinerals)}})
	var cs = load(SETTINGS).new(cargoShip)
	cs.setEnabled(true)
	cs.setMineralOn("Fe", false)
	cs.setSkipFullAlarm(true)
	cargoShip.processedCargo = {"Fe": cargoShip.processedCargoCapacity, "W": cargoShip.processedCargoCapacity}
	var manifest = cargoList(cargoShip)
	check("the list's script is the mod's extension", manifest.has_method("_geologyByMass"))
	yield(listFrames(manifest), "completed")
	check("the alarm's switch on: the alarm sounds for the full W, not for the full Fe, switched off; both rows still show", cargoShip.alerts == 1 and manifest.get_child_count() == 6 and manifest.alerted.has("Fe") and manifest.alerted.has("W"), [cargoShip.alerts, manifest.alerted.keys()])
	cs.setMineralOn("Fe", true)
	yield(listFrames(manifest), "completed")
	check("Fe switched back on, still full: the alarm sounds for it then, once", cargoShip.alerts == 2, cargoShip.alerts)
	cs.setMineralOn("Fe", false)
	cargoShip.processedCargo.Fe = cargoShip.processedCargoCapacity / 2
	yield(listFrames(manifest), "completed")
	cargoShip.processedCargo.Fe = cargoShip.processedCargoCapacity
	yield(listFrames(manifest), "completed")
	check("Fe off again, below full and full again: no alarm", cargoShip.alerts == 2, cargoShip.alerts)
	cs.setSkipFullAlarm(false)
	yield(listFrames(manifest), "completed")
	check("the alarm's switch off, Fe still full: the alarm sounds for it then", cargoShip.alerts == 3, cargoShip.alerts)
	cs.setSkipFullAlarm(true)
	cs.setEnabled(false)
	cargoShip.processedCargo.Fe = cargoShip.processedCargoCapacity / 2
	yield(listFrames(manifest), "completed")
	cargoShip.processedCargo.Fe = cargoShip.processedCargoCapacity
	yield(listFrames(manifest), "completed")
	check("the switch at the top off: the alarm sounds as in the game", cargoShip.alerts == 4, cargoShip.alerts)
	cs.setEnabled(true)
	cargoShip.playerControlled = false
	cargoShip.processedCargo.Fe = cargoShip.processedCargoCapacity / 2
	yield(listFrames(manifest), "completed")
	cargoShip.processedCargo.Fe = cargoShip.processedCargoCapacity
	yield(listFrames(manifest), "completed")
	check("another ship's list: the alarm sounds as in the game", cargoShip.alerts == 5, cargoShip.alerts)
	manifest.free()

	# The Geologist tab: the mineral switches and Minimum values of the rows the mod judges, disabled and dimmed while
	# the switch is on. The rows: the HUD itself, an arm and a cargo container's dock, whose Minimum value the game hides.
	settings.setEnabled(false)
	var list = makeGeologist(tabs)
	var arm = system(ship, false, 3000.0)
	var dock = system(ship, true)
	ship.mineralSystems = {"hud": {"ref": hud, "name": "SYSTEM_HUD"}, "arm": {"ref": arm, "name": "SYSTEM_SALVAGE_ARM"}, "dock": {"ref": dock, "name": "SYSTEM_EXSTORAGE"}}
	ship.emit_signal("systemsChanged", ship.getSystems())
	var geologistIndex = names(tabs).find(GEOLOGIST)
	tabs.current_tab = geologistIndex
	yield(idle(), "completed")
	var prices = controls(list, "value")
	var switches = mineralSwitches(list)
	var gameLook = look(list)
	check("switched off, the Geologist tab as the game: the HUD's and the arm's Minimum value shown, not the dock's, and each row's mineral switches", prices.size() == 3 and shown(prices[hud]) and shown(prices[arm]) and not shown(prices[dock]) and switches.size() == 3 and not switches[hud].empty() and not switches[arm].empty() and not switches[dock].empty())
	var priceTitle = header(list)
	var priceTitleFocus = priceTitle.focus_mode
	var listWidth = list.get_combined_minimum_size().x
	check("switched off, the Minimum value column's title as the game's, taking focus", priceTitle.text == "HUD_MIN_PRICE" and priceTitleFocus != Control.FOCUS_NONE, [priceTitle.text, priceTitleFocus])
	tabs.current_tab = index
	yield(idle(), "completed")
	settings.setEnabled(true)
	var configBefore = JSON.print(ship.shipConfig)
	tabs.current_tab = geologistIndex
	yield(idle(), "completed")
	var dim = list.modulateDisabled
	var off = true
	for sys in [hud, arm]:
		for mineralSwitch in switches[sys]:
			off = off and mineralSwitch.disabled and mineralSwitch.modulate == dim and mineralSwitch.pressed == gameLook[mineralSwitch][0]
	check("switched on, once the Geologist tab shows: every mineral switch of the HUD's and the arm's rows disabled and dimmed, as the game dims a switch a row can't use, still showing its state", off)
	var dimmed = true
	for p in [prices[hud], prices[arm]]:
		dimmed = dimmed and shown(p) and p.value == gameLook[p][1] and p.get_node(PRICE_VALUE).disabled and not p.get_node(PRICE_BAR).editable and p.modulate == dim
	check("their Minimum values still shown, with their values, dimmed, the value's button disabled and the bar not draggable", dimmed)
	var nowLook = look(list)
	var dockNodes = switches[dock] + [prices[dock]]
	check("the dock's row as the game set it", same(lookOf(nowLook, dockNodes), lookOf(gameLook, dockNodes)))
	var albedos = controls(list, "albedo").values()
	check("the Minimum Albedo controls as the game set them", albedos.size() == 3 and same(lookOf(nowLook, albedos), lookOf(gameLook, albedos)))
	check("the column's title as the game's, taking focus, and the list as wide", priceTitle.text == "HUD_MIN_PRICE" and priceTitle.focus_mode == priceTitleFocus and list.get_combined_minimum_size().x == listWidth, [priceTitle.text, priceTitle.focus_mode, list.get_combined_minimum_size().x, listWidth])
	var hudSwitch = switches[hud][0]
	var armValue = prices[arm].get_node(PRICE_VALUE)
	var armBar = prices[arm].get_node(PRICE_BAR)
	hudSwitch.grab_focus()
	yield(tapJoy(JOY_BUTTON_0), "completed")
	var switchHeld = tabs.get_focus_owner() == hudSwitch and hudSwitch.pressed == gameLook[hudSwitch][0]
	armValue.grab_focus()
	yield(tapJoy(JOY_BUTTON_0), "completed")
	check("a disabled switch keeps its focus, and A changes nothing; A on a disabled Minimum value doesn't open its bar", switchHeld and tabs.get_focus_owner() == armValue, tabs.get_focus_owner())
	check("the Geologist tab stores nothing", JSON.print(ship.shipConfig) == configBefore)
	tabs.current_tab = index
	yield(idle(), "completed")
	settings.setEnabled(false)
	tabs.current_tab = geologistIndex
	yield(idle(), "completed")
	check("switched off again: every control back as the game set it, with its value", same(look(list), gameLook) and prices[arm].value == arm.getMinValue() and prices[hud].value == hud.getMinValue())
	armValue.grab_focus()
	yield(tapJoy(JOY_BUTTON_0), "completed")
	var opened = tabs.get_focus_owner() == armBar
	yield(tapJoy(JOY_BUTTON_0), "completed")
	check("and A on the arm's Minimum value opens its bar again, as in the game", opened)
	settings.setEnabled(true)
	ship.emit_signal("systemsChanged", ship.getSystems())
	var rebuiltPrices = controls(list, "value")
	var rebuiltSwitches = mineralSwitches(list)
	var atOnce = rebuiltPrices.size() == 3 and rebuiltPrices[hud] != prices[hud] and shown(rebuiltPrices[hud]) and rebuiltPrices[hud].get_node(PRICE_VALUE).disabled and rebuiltPrices[arm].get_node(PRICE_VALUE).disabled and not shown(rebuiltPrices[dock])
	for sys in [hud, arm]:
		for mineralSwitch in rebuiltSwitches[sys]:
			atOnce = atOnce and mineralSwitch.disabled and mineralSwitch.modulate == dim
	check("rows built anew while it is on: disabled and dimmed at once", atOnce)
	ship.playerControlled = false
	yield(idle(), "completed")
	var asGameAgain = not rebuiltPrices[hud].get_node(PRICE_VALUE).disabled and rebuiltPrices[arm].get_node(PRICE_BAR).editable and rebuiltPrices[arm].modulate != dim
	for mineralSwitch in rebuiltSwitches[arm]:
		asGameAgain = asGameAgain and not mineralSwitch.disabled
	check("another ship's Geologist tab: as the game", asGameAgain)
	ship.playerControlled = true
	settings.setEnabled(false)

	# The start of a dive: Godot runs Code.gd's _ready as Game.gd _respawn_ship adds the player's ship to the ring scene.
	# Called directly, it runs the mod's alone (a direct call takes the most derived), not the game's, which needs a whole
	# ship.
	var diving = diveShip(modId, k, true, "rings")
	diving._ready()
	var dived = diving._geologyByMass()
	var divedDefaults = true
	for m in dived.minerals():
		divedDefaults = divedDefaults and dived.isMineralOn(m) == dived.mineralDefault(m)
	check("a dive starts (the player's ship in the rings, initialize on), the switch for it on: every mineral's switch back to its default, the trace minerals on", divedDefaults and dived.isMineralOn(CurrentGame.traceMinerals[0]), diving.shipConfig.hud.config[modId].mineralOn)
	check("and the switch at the top, the least masses and the switch for the start of a dive as they were", dived.isEnabled() and dived.getMinMass("Be") == k and dived.getMinMass("Fe") == float(mass.default) and dived.isResetAtDive())
	var untouched = []
	for built in [diveShip(modId, k, false, "rings"), diveShip(modId, k, true, ""), diveShip(modId, k, true, "sim"), diveShip(modId, k, true, "rings", false), diveShip(modId, k, true, "rings", true, false)]:
		var beforeDive = JSON.print(built.shipConfig)
		built._ready()
		untouched.append(JSON.print(built.shipConfig) == beforeDive)
	check("nothing changes, nor is stored: the switch for it off, the station's ship (no zone), the simulator's (sim), a teleport's copy (initialize off), another ship", untouched == [true, true, true, true, true], untouched)
	var noRow = gameShip(load(SHIP), {}, true)
	noRow.zone = "rings"
	noRow._ready()
	check("a ship whose HUD keeps no Geologist tab settings: nothing stored", noRow.shipConfig.hud.config.empty(), noRow.shipConfig)

	# A HUD without mineral targeting: no tab
	var shipBare = makeShip()
	var hudBare = load(HUD_SCENE).instance()
	hudBare.mineralTargetting = false
	shipBare.add_child(hudBare)
	hudBare.set_process(false)
	hudBare.set_physics_process(false)
	yield(buildOms(shipBare), "completed")
	var tabsBare = hudBare.inventory.get_node(TABS)
	check("a HUD without mineral targeting gets no tab", not tabsBare.has_node(tabName), names(tabsBare))

	# The settings
	var ship2 = makeShip()
	var hud2 = makeHud(ship2)
	var s2 = hud2._geologyByMass()
	var config = hud2.mineralConfig
	var defaults = s2.isEnabled() == enabledDesc.default and s2.isResetAtDive() == model.RESET_AT_DIVE.default and s2.isSkipFullAlarm() == model.SKIP_FULL_ALARM.default and s2.isRefuelingMode() == model.REFUELING.default and s2.getRefuelTarget() == float(targetDesc.default) and s2.isCountHold() == model.COUNT_HOLD.default and s2.isIronRule() == model.IRON_RULE.default and s2.getIronTarget() == float(ironDesc.default) and s2.isRefuelTransit() == model.REFUEL_TRANSIT.default
	for m in s2.minerals():
		defaults = defaults and s2.getMinMass(m) == float(mass.default) and s2.isMineralOn(m) == CurrentGame.traceMinerals.has(m) and s2.mineralDefault(m) == CurrentGame.traceMinerals.has(m)
	check("a ship without the mod's entry gets the defaults, the switches the game's own for a new row", defaults)
	s2.setEnabled(enabledDesc.default)
	s2.setResetAtDive(model.RESET_AT_DIVE.default)
	s2.setSkipFullAlarm(model.SKIP_FULL_ALARM.default)
	s2.setRefuelingMode(model.REFUELING.default)
	s2.setRefuelTarget(targetDesc.default)
	s2.setCountHold(model.COUNT_HOLD.default)
	s2.setIronRule(model.IRON_RULE.default)
	s2.setIronTarget(ironDesc.default)
	s2.setRefuelTransit(model.REFUEL_TRANSIT.default)
	s2.setMinMass("Be", mass.default)
	s2.setMineralOn("Be", true)
	check("reading, or setting a value already held, stores nothing", not config.has(modId), config.keys())
	var marketMinerals = CurrentGame.mineralPrices.keys()
	marketMinerals.erase("H2O")
	check("the minerals are every one of the market but H2O (WATER)", s2.minerals() == marketMinerals and model.WATER == "H2O", s2.minerals())
	s2.setMinMass("Be", mass.min - mass.step)
	var low = s2.getMinMass("Be")
	s2.setMinMass("Be", mass.max + mass.step)
	var high = s2.getMinMass("Be")
	s2.setMinMass("Be", mass.min + mass.step * 1.4)
	var between = s2.getMinMass("Be")
	s2.setMinMass("Be", "lots")
	var text = s2.getMinMass("Be")
	check("a mass set is clamped to the range, snapped to a step, a non-number gives the default", low == mass.min and high == mass.max and between == mass.min + mass.step and text == float(mass.default), [low, high, between, text])
	var targets = []
	for value in [targetDesc.min - targetDesc.step, targetDesc.max + targetDesc.step, targetDesc.min + targetDesc.step * 1.4, "lots"]:
		s2.setRefuelTarget(value)
		targets.append(s2.getRefuelTarget())
	check("the target set is clamped to the range, snapped to a step, a non-number gives the default", targets == [float(targetDesc.min), float(targetDesc.max), float(targetDesc.min + targetDesc.step), float(targetDesc.default)], targets)
	var irons = []
	for value in [ironDesc.min - ironDesc.step, ironDesc.max + ironDesc.step, ironDesc.min + ironDesc.step * 1.4, "lots"]:
		s2.setIronTarget(value)
		irons.append(s2.getIronTarget())
	check("the iron to keep set is clamped to the range, snapped to a step, a non-number gives the default", irons == [float(ironDesc.min), float(ironDesc.max), float(ironDesc.min + ironDesc.step), float(ironDesc.default)], irons)
	var game = {"minerals": config.minerals.duplicate(), "minValue": config.minValue, "albedo": config.albedo}
	var otherIron2 = ironDesc.min + ironDesc.step
	s2.setEnabled(not enabledDesc.default)
	s2.setResetAtDive(not model.RESET_AT_DIVE.default)
	s2.setSkipFullAlarm(not model.SKIP_FULL_ALARM.default)
	s2.setRefuelingMode(not model.REFUELING.default)
	s2.setRefuelTarget(otherTarget)
	s2.setMinMass("Be", k)
	s2.setMineralOn("Fe", false)
	s2.setAutoDisable(not model.AUTO_DISABLE.default)
	s2.setReenableFree(model.REENABLE_FREE.min)
	s2.setCountHold(not model.COUNT_HOLD.default)
	s2.setIronRule(not model.IRON_RULE.default)
	s2.setIronTarget(otherIron2)
	s2.setRefuelTransit(not model.REFUEL_TRANSIT.default)
	var entry = config.get(modId, {})
	var everyMineral = entry.get("minMass", {}).keys() == s2.minerals() and entry.get("mineralOn", {}).keys() == s2.minerals()
	var newKeys = entry.get("countHold") == (not model.COUNT_HOLD.default) and entry.get("ironRule") == (not model.IRON_RULE.default) and entry.get("ironTarget") == float(otherIron2) and entry.get("refuelTransit") == (not model.REFUEL_TRANSIT.default)
	check("stored under the mod's id, with the format and the mod's version, every switch, the target, the free space, the iron to keep, no mark for a mineral switched off by hand, and every mineral's mass and switch, H2O's not", entry.get("formatVersion") == model.FORMAT_VERSION and entry.get("modVersion") == manifestVersion() and s2.modVersion() == manifestVersion() and entry.get("enabled") == (not enabledDesc.default) and entry.get("resetAtDive") == (not model.RESET_AT_DIVE.default) and entry.get("skipFullAlarm") == (not model.SKIP_FULL_ALARM.default) and entry.get("refueling") == (not model.REFUELING.default) and entry.get("refuelTarget") == otherTarget and entry.get("autoDisable") == (not model.AUTO_DISABLE.default) and entry.get("reenableFree") == float(model.REENABLE_FREE.min) and newKeys and same(entry.get("autoOff"), {}) and entry.get("minMass", {}).get("Be") == k and entry.get("mineralOn", {}).get("Fe") == false and everyMineral and entry.size() == 16, entry)
	check("the Geologist tab's own settings are untouched", config.minerals == game.minerals and config.minValue == game.minValue and config.albedo == game.albedo and config.size() == 4, config.keys())
	check("stored in the ship's config itself (hud.config), as the game's are", ship2.getConfig("hud.config") == config and ship2.shipConfig.hud.config.has(modId))
	var ship3 = makeShip(JSON.parse(JSON.print(ship2.shipConfig)).result)
	var s3 = makeHud(ship3)._geologyByMass()
	check("after a save and load (JSON) the values are back", s3.isEnabled() == (not enabledDesc.default) and s3.isResetAtDive() == (not model.RESET_AT_DIVE.default) and s3.isSkipFullAlarm() == (not model.SKIP_FULL_ALARM.default) and s3.isRefuelingMode() == (not model.REFUELING.default) and s3.getRefuelTarget() == otherTarget and s3.isAutoDisable() == (not model.AUTO_DISABLE.default) and s3.getReenableFree() == model.REENABLE_FREE.min and s3.isCountHold() == (not model.COUNT_HOLD.default) and s3.isIronRule() == (not model.IRON_RULE.default) and s3.getIronTarget() == otherIron2 and s3.isRefuelTransit() == (not model.REFUEL_TRANSIT.default) and s3.getMinMass("Be") == k and not s3.isMineralOn("Fe") and s3.isMineralOn("Be"), [s3.isEnabled(), s3.isResetAtDive(), s3.getRefuelTarget(), s3.getIronTarget(), s3.getMinMass("Be"), s3.isMineralOn("Fe")])
	config[modId] = {"enabled": "yes", "resetAtDive": 1, "autoDisable": "yes", "countHold": "yes", "reenableFree": model.REENABLE_FREE.max + 5, "ironRule": 1, "ironTarget": ironDesc.min + ironDesc.step * 2.6, "autoOff": ["Fe"], "skipFullAlarm": "yes", "refueling": 1, "refuelTarget": targetDesc.min + targetDesc.step * 2.6, "refuelTransit": "yes", "minMass": {"Be": mass.min - mass.step, "Fe": "lots", "Pd": mass.max * 2, "V": mass.min + mass.step * 2.6}, "mineralOn": {"Be": "yes", "Fe": false}}
	var editedNew = s2.isCountHold() == model.COUNT_HOLD.default and s2.isIronRule() == model.IRON_RULE.default and s2.getIronTarget() == ironDesc.min + 3 * ironDesc.step and s2.isRefuelTransit() == model.REFUEL_TRANSIT.default
	check("a hand-edited entry is clamped, snapped, and non-values give the defaults", editedNew and s2.isEnabled() == enabledDesc.default and s2.isResetAtDive() == model.RESET_AT_DIVE.default and s2.isSkipFullAlarm() == model.SKIP_FULL_ALARM.default and s2.isAutoDisable() == model.AUTO_DISABLE.default and s2.getReenableFree() == model.REENABLE_FREE.max and s2.switchStates().autoOff.empty() and s2.isRefuelingMode() == model.REFUELING.default and s2.getRefuelTarget() == targetDesc.min + 3 * targetDesc.step and s2.getMinMass("Be") == mass.min and s2.getMinMass("Fe") == float(mass.default) and s2.getMinMass("Pd") == mass.max and s2.getMinMass("V") == mass.min + 3 * mass.step and s2.isMineralOn("Be") and not s2.isMineralOn("Fe"), [s2.isEnabled(), s2.getRefuelTarget(), s2.getIronTarget(), s2.getMinMass("Be"), s2.getMinMass("Fe"), s2.getMinMass("Pd"), s2.getMinMass("V"), s2.isMineralOn("Be")])
	config[modId] = {"enabled": true, "minMass": [1, 2], "mineralOn": "all"}
	var notDictionaries = true
	for m in s2.minerals():
		notDictionaries = notDictionaries and s2.getMinMass(m) == float(mass.default) and s2.isMineralOn(m) == s2.mineralDefault(m)
	check("masses or switches that aren't a dictionary give the defaults", notDictionaries)

	# Entries stored by earlier formats: format 1 kept each mineral's least mass in minMass, format 2 a base for every
	# mineral (baseMass) and each mineral's extra mass on top of it (extraMass); neither had mineral switches. None had
	# the alarm's switch, Refueling mode or its target, nor the switch that switches minerals off when their storage is
	# full, its free space and its marks, nor what format 7 added (below), which read as their defaults.
	var changed = mass.max if mass.default != mass.max else mass.min # a mass other than the default
	config[modId] = {"formatVersion": 1, "modVersion": "stored", "enabled": true, "minMass": {"Be": k}}
	var oldSwitches = true
	for m in s2.minerals():
		oldSwitches = oldSwitches and s2.isMineralOn(m) == s2.mineralDefault(m)
	check("a format-1 entry's minMass reads as the least masses, the switches as their defaults", s2.isEnabled() and s2.getMinMass("Be") == k and s2.getMinMass("Fe") == float(mass.default) and oldSwitches and s2.isResetAtDive() == model.RESET_AT_DIVE.default and s2.isSkipFullAlarm() == model.SKIP_FULL_ALARM.default and s2.isRefuelingMode() == model.REFUELING.default and s2.getRefuelTarget() == float(targetDesc.default))
	s2.setMinMass("Fe", changed)
	entry = config.get(modId, {})
	check("its first change stores it in this format", entry.get("formatVersion") == model.FORMAT_VERSION and entry.get("enabled") == true and entry.get("resetAtDive") == model.RESET_AT_DIVE.default and entry.get("skipFullAlarm") == model.SKIP_FULL_ALARM.default and entry.get("refueling") == model.REFUELING.default and entry.get("refuelTarget") == float(targetDesc.default) and entry.get("autoDisable") == model.AUTO_DISABLE.default and entry.get("reenableFree") == float(model.REENABLE_FREE.default) and same(entry.get("autoOff"), {}) and entry.get("minMass", {}).get("Be") == k and entry.get("minMass", {}).get("Fe") == changed and not entry.get("mineralOn", {}).has("H2O") and entry.size() == 16, entry)
	var base = mass.step # a base and an extra mass, and a pair whose sum is past the range
	var extra = k
	var stored2 = {"formatVersion": 2, "modVersion": "stored", "enabled": true, "baseMass": base, "extraMass": {"Be": extra, "Pt": mass.max}}
	config[modId] = stored2.duplicate(true)
	oldSwitches = true
	for m in s2.minerals():
		oldSwitches = oldSwitches and s2.isMineralOn(m) == s2.mineralDefault(m)
	check("a format-2 entry keeps every threshold: the base plus each extra, the base alone without one, the slider's most past it", s2.isEnabled() and s2.getMinMass("Be") == base + extra and s2.getMinMass("Fe") == base and s2.getMinMass("Pt") == mass.max and oldSwitches, [s2.getMinMass("Be"), s2.getMinMass("Fe"), s2.getMinMass("Pt")])
	check("reading it stores nothing", same(config[modId], stored2), config[modId])
	s2.setMineralOn("V", false)
	entry = config.get(modId, {})
	check("its first change stores it in this format, with every mineral's least mass", entry.get("formatVersion") == model.FORMAT_VERSION and entry.get("minMass", {}).get("Be") == base + extra and entry.get("minMass", {}).get("Fe") == base and entry.get("mineralOn", {}).get("V") == false and entry.get("resetAtDive") == model.RESET_AT_DIVE.default and not entry.has("baseMass") and not entry.has("extraMass") and entry.size() == 16, entry)
	# Format 3 kept the switch for the start of a dive as allAtDive.
	var stored3 = {"formatVersion": 3, "modVersion": "stored", "enabled": true, "allAtDive": not model.RESET_AT_DIVE.default, "minMass": {"Be": k}, "mineralOn": {"Fe": false}}
	config[modId] = stored3.duplicate(true)
	var read3 = s2.isResetAtDive() == (not model.RESET_AT_DIVE.default) and same(config[modId], stored3)
	s2.setMinMass("Fe", changed)
	entry = config.get(modId, {})
	check("a format-3 entry's allAtDive reads as the switch for the start of a dive, storing nothing; its first change stores it in this format, as resetAtDive", read3 and entry.get("formatVersion") == model.FORMAT_VERSION and entry.get("resetAtDive") == (not model.RESET_AT_DIVE.default) and not entry.has("allAtDive") and entry.get("minMass", {}).get("Be") == k and entry.get("mineralOn", {}).get("Fe") == false and entry.size() == 16, entry)
	# Format 4 had H2O among the minerals.
	var stored4 = {"formatVersion": 4, "modVersion": "stored", "enabled": true, "resetAtDive": not model.RESET_AT_DIVE.default, "minMass": {"Be": k, "H2O": mass.min}, "mineralOn": {"H2O": true, "Fe": false}}
	config[modId] = stored4.duplicate(true)
	var read4 = not s2.massRule().has("H2O") and s2.isResetAtDive() == (not model.RESET_AT_DIVE.default) and s2.getMinMass("Be") == k and not s2.isMineralOn("Fe") and s2.isRefuelingMode() == model.REFUELING.default and same(config[modId], stored4)
	s2.setMinMass("Fe", changed)
	entry = config.get(modId, {})
	check("a format-4 entry: H2O ignored, the rest read, storing nothing; its first change stores it in this format, without H2O", read4 and entry.get("formatVersion") == model.FORMAT_VERSION and not entry.get("minMass", {}).has("H2O") and not entry.get("mineralOn", {}).has("H2O") and entry.get("minMass", {}).get("Be") == k and entry.get("mineralOn", {}).get("Fe") == false and entry.get("refuelTarget") == float(targetDesc.default) and entry.size() == 16, entry)
	# Format 5 had no switch that switches minerals off when their storage fills, no free space and no marks.
	var stored5 = {"formatVersion": 5, "modVersion": "stored", "enabled": true, "resetAtDive": model.RESET_AT_DIVE.default, "skipFullAlarm": true, "refueling": false, "refuelTarget": otherTarget, "minMass": {"Be": k}, "mineralOn": {"Fe": false}}
	config[modId] = stored5.duplicate(true)
	var read5 = s2.isAutoDisable() == model.AUTO_DISABLE.default and s2.getReenableFree() == float(model.REENABLE_FREE.default) and s2.switchStates().autoOff.empty() and s2.isSkipFullAlarm() and s2.getRefuelTarget() == otherTarget and not s2.isMineralOn("Fe") and same(config[modId], stored5)
	s2.setMinMass("Fe", changed)
	entry = config.get(modId, {})
	check("a format-5 entry: the switch that switches minerals off and its free space at their defaults, nothing marked, storing nothing; its first change stores it in this format", read5 and entry.get("formatVersion") == model.FORMAT_VERSION and entry.get("autoDisable") == model.AUTO_DISABLE.default and entry.get("reenableFree") == float(model.REENABLE_FREE.default) and same(entry.get("autoOff"), {}) and entry.get("skipFullAlarm") == true and entry.get("refuelTarget") == otherTarget and entry.get("mineralOn", {}).get("Fe") == false and entry.size() == 16, entry)
	# Format 6 had no switch for the hold, no Iron rule and iron to keep, and no switch for the Transit reserve.
	var stored6 = {"formatVersion": 6, "modVersion": "stored", "enabled": true, "resetAtDive": model.RESET_AT_DIVE.default, "autoDisable": true, "reenableFree": model.REENABLE_FREE.min, "autoOff": {"W": true}, "skipFullAlarm": true, "refueling": true, "refuelTarget": otherTarget, "minMass": {"Be": k}, "mineralOn": {"Fe": false, "W": false}}
	config[modId] = stored6.duplicate(true)
	var read6 = s2.isCountHold() == model.COUNT_HOLD.default and s2.isIronRule() == model.IRON_RULE.default and s2.getIronTarget() == float(ironDesc.default) and s2.isRefuelTransit() == model.REFUEL_TRANSIT.default and s2.isAutoDisable() and s2.switchStates().autoOff == ["W"] and s2.getRefuelTarget() == otherTarget and same(config[modId], stored6)
	s2.setMinMass("Fe", changed)
	entry = config.get(modId, {})
	check("a format-6 entry: the switch for the hold, the Iron rule, the iron to keep and the Transit reserve's switch at their defaults, the rest read, storing nothing; its first change stores it in this format", read6 and entry.get("formatVersion") == model.FORMAT_VERSION and entry.get("countHold") == model.COUNT_HOLD.default and entry.get("ironRule") == model.IRON_RULE.default and entry.get("ironTarget") == float(ironDesc.default) and entry.get("refuelTransit") == model.REFUEL_TRANSIT.default and same(entry.get("autoOff"), {"W": true}) and entry.get("reenableFree") == float(model.REENABLE_FREE.min) and entry.get("mineralOn", {}).get("W") == false and entry.size() == 16, entry)

	# A preheated ship: the HUD's _ready builds the OMS before it loads mineralConfig from the ship
	var stored = {"formatVersion": model.FORMAT_VERSION, "modVersion": "stored", "enabled": not enabledDesc.default, "resetAtDive": not model.RESET_AT_DIVE.default, "countHold": not model.COUNT_HOLD.default, "ironRule": not model.IRON_RULE.default, "skipFullAlarm": not model.SKIP_FULL_ALARM.default, "refueling": not model.REFUELING.default, "refuelTarget": otherTarget, "refuelTransit": not model.REFUEL_TRANSIT.default, "minMass": {"Be": k}, "mineralOn": {"Be": false}}
	var hot = {"minerals": CurrentGame.traceMinerals.duplicate(), "minValue": 0, "albedo": 0}
	hot[modId] = stored
	var ship4 = makeShip({"hud": {"config": hot}}, true)
	var hud4 = makeHud(ship4)
	yield(idle(), "completed")
	var tabs4 = hud4.inventory.get_node(TABS) if hud4.inventory != null else null
	var tab4 = tabs4.get_node_or_null(tabName) if tabs4 != null else null
	check("a preheated ship's OMS gets the tab", tab4 != null)
	if tab4 != null:
		var beSlider = tab4._sliders.get("Be")
		var beValue = tab4._values.get("Be")
		check("and it shows the ship's stored values", tab4._toggle.pressed == stored.enabled and tab4._resetAtDive.pressed == stored.resetAtDive and tab4._countHold.pressed == stored.countHold and tab4._ironRule.pressed == stored.ironRule and tab4._refuelTransit.pressed == stored.refuelTransit and tab4._skipAlarm.pressed == stored.skipFullAlarm and tab4._refueling.pressed == stored.refueling and tab4._refuelTarget.value == otherTarget and not tab4._switches.Be.pressed and tab4._switches.Fe.pressed and beSlider != null and beSlider.value == k and beValue != null and beValue.text == worthText(tab4, "Be", k) and (tab4._grid.modulate == Color.white) == stored.enabled, [tab4._toggle.pressed, beSlider.value if beSlider != null else null, beValue.text if beValue != null else null])
		check("and stores nothing on its own", hud4.mineralConfig[modId] == stored and stored.modVersion == "stored")

	# The texts (i18n/en.po), also in a language without them (Godot's fallback, en)
	var ui = load(UI)
	var keys = [tabName, enabledDesc.label, model.RESET_AT_DIVE.label, model.AUTO_DISABLE.label, model.COUNT_HOLD.label, model.REENABLE_FREE.label, model.IRON_RULE.label, model.SKIP_FULL_ALARM.label, model.REFUELING.label, targetDesc.label, model.REFUEL_TRANSIT.label, model.BYPASS.label, model.REFUELING_NO_MPU, model.REFUELING_NO_REMASS, model.REFUELING_MPU_OFF, model.MINERAL_SWITCH.label, mass.label, ui.NO_GEOLOGIST, ui.MANUAL_OFF]
	var translated = true
	for key in keys:
		translated = translated and tr(key) != key
	check("the tab's texts are translated", translated, keys)
	var locale = TranslationServer.get_locale()
	TranslationServer.set_locale("de")
	translated = true
	for key in keys:
		translated = translated and tr(key) != key
	check("a language without them shows the English texts", translated)
	TranslationServer.set_locale(locale)

	# Auto-disable ores when full, on a ship of the game's ship-ctrl.gd (with the mod, its extension) with a divided hold:
	# a storage filling (addProcessedCargo, the one way ore comes into it) switches its mineral off, marked; back on once
	# the storage has the free space set (REENABLE_FREE), checked every _GEOLOGY_BY_MASS_REENABLE_INTERVAL.
	if mod:
		var filling = row(CurrentGame.traceMinerals)
		filling[modId] = {"enabled": true, "autoDisable": true, "skipFullAlarm": true, "resetAtDive": true}
		var fs = refuelShip(filling)[0]
		var fst = model.new(fs)
		var cap = fs.getProcessedCargoCapacity("Pt")
		var freeKg = fst.reenableFreeKg()
		var interval = fs._GEOLOGY_BY_MASS_REENABLE_INTERVAL
		fs.addProcessedCargo("Pt", cap - 1, cap)
		check("auto-disable: a storage below its capacity leaves its mineral on", fst.isMineralOn("Pt"))
		fs.addProcessedCargo("Pt", freeKg, cap)
		check("auto-disable: the storage filling switches its mineral off, marked as switched off by the mod", not fst.isMineralOn("Pt") and fst.switchStates().autoOff == ["Pt"], fst.switchStates())
		check("auto-disable: its alarm is skipped with the alarm's switch on", "Pt" in fst.alarmSkipped(), fst.alarmSkipped())
		fs.removeProcessedCargo("Pt", freeKg / 2)
		fs._physics_process(interval)
		check("auto-disable: with less room than the free space set, it stays off", not fst.isMineralOn("Pt"))
		fs.removeProcessedCargo("Pt", freeKg)
		fs._physics_process(interval / 2)
		check("auto-disable: with the room, before the interval is up, still off", not fst.isMineralOn("Pt"))
		fs._physics_process(interval / 2)
		check("auto-disable: once it is up, back on, the mark forgotten", fst.isMineralOn("Pt") and fst.switchStates().autoOff.empty(), fst.switchStates())
		fs.addProcessedCargo("Pt", cap, cap)
		check("auto-disable: filling again switches it off again", not fst.isMineralOn("Pt") and "Pt" in fst.switchStates().autoOff)
		fst.setMineralOn("Fe", false)
		fs.addProcessedCargo("Fe", cap, cap)
		check("auto-disable: a mineral switched off by hand isn't marked when its storage fills", not fst.isMineralOn("Fe") and not "Fe" in fst.switchStates().autoOff)
		fs.removeProcessedCargo("Fe", cap)
		fs._physics_process(interval)
		check("auto-disable: and stays off with room", not fst.isMineralOn("Fe"))
		fs.addProcessedCargo("V", cap, cap)
		var vOff = not fst.isMineralOn("V")
		fst.setMineralOn("V", true)
		var vUnmarked = fst.isMineralOn("V") and not "V" in fst.switchStates().autoOff
		fs.addProcessedCargo("V", 1, cap)
		check("auto-disable: a mineral switched back on by hand while full is unmarked; more ore while full switches it off again, marked", vOff and vUnmarked and not fst.isMineralOn("V") and "V" in fst.switchStates().autoOff)
		var free = model.REENABLE_FREE
		fst.setReenableFree(free.min)
		var atMin = fst.reenableFreeKg() == pow(10, free.min) and fst.getReenableFree() == float(free.min)
		fst.setReenableFree(free.max)
		var atMax = fst.reenableFreeKg() == pow(10, free.max)
		fst.setReenableFree(free.max + 4 * free.step)
		check("auto-disable: the free space in kg is 10 to the power its slider holds, kept in its range", atMin and atMax and fst.getReenableFree() == float(free.max), [fst.getReenableFree(), fst.reenableFreeKg()])

		# The tags on the tab: MANUAL_OFF after a mineral switched off by hand, only while the switch is on.
		hud.mineralConfig[modId] = {"enabled": true, "autoDisable": true, "mineralOn": {"Fe": false, "Pt": false}, "autoOff": {"Pt": true}}
		tab._followSwitches()
		check("the tag: MANUAL_OFF on a mineral switched off by hand only, none on one the mod switched off or one on", tab._tags["Fe"].text == tab.MANUAL_OFF and tab._tags["Pt"].text == "" and tab._tags["Be"].text == "", [tab._tags["Fe"].text, tab._tags["Pt"].text, tab._tags["Be"].text])
		check("the tab's mineral switches follow the stored state", not tab._switches["Fe"].pressed and not tab._switches["Pt"].pressed and tab._switches["Be"].pressed)
		check("following them stores nothing", hud.mineralConfig[modId].autoOff.has("Pt") and not hud.mineralConfig[modId].has("formatVersion"))
		hud.mineralConfig[modId]["autoDisable"] = false
		tab._followSwitches()
		check("the tag: none while the switch is off", tab._tags["Fe"].text == "" and tab._tags["Pt"].text == "")
		hud.mineralConfig.erase(modId)
		tab._followSwitches()

		# A dive's start, with its switch on: the switches at their defaults, no marks left.
		var marksBefore = fst.switchStates().autoOff
		fst.diveStarted()
		check("auto-disable: a dive's start forgets the marks and puts the switches back", not marksBefore.empty() and fst.switchStates().autoOff.empty() and fst.isMineralOn("Pt") and fst.isMineralOn("Fe"), [marksBefore, fst.switchStates()])

		# None of it without the switches, on a shared storage or on another ship.
		for case in [{"enabled": false, "autoDisable": true}, {"enabled": true, "autoDisable": false}]:
			var r = row(CurrentGame.traceMinerals)
			r[modId] = case
			var other = refuelShip(r)[0]
			other.addProcessedCargo("W", cap, cap)
			check("auto-disable: no switching off with " + str(case), model.new(other).isMineralOn("W"))
		var sharedRow = row(CurrentGame.traceMinerals)
		sharedRow[modId] = {"enabled": true, "autoDisable": true}
		var amorphic = refuelShip(sharedRow)[0]
		amorphic.processedCargoStorageType = "amorphic"
		amorphic.addProcessedCargo("W", cap, cap)
		check("auto-disable: none on a ship whose minerals share their storage", model.new(amorphic).isMineralOn("W") and model.new(amorphic).hasSharedStorage())
		var aiRow = row(CurrentGame.traceMinerals)
		aiRow[modId] = {"enabled": true, "autoDisable": true}
		var ai = refuelShip(aiRow)[0]
		ai.playerControlled = false
		ai.addProcessedCargo("W", cap, cap)
		check("auto-disable: none on another ship", model.new(ai).isMineralOn("W"))
		fs.addProcessedCargo("H2O", 100, 0)
		check("auto-disable: water still goes to the tank", fs.reactiveMass == 100, fs.reactiveMass)

		# The switch for the hold (COUNT_HOLD): the ore the hold's chunks will give the MPU counts as stored, as a chunk
		# comes into the hold (Code.gd processEnteringCargoBay, after the game's) and for the free space. 0.5 t of pure
		# Pt gives 400 kg at the stub MPU's ore efficiency.
		var holdRow = row(CurrentGame.traceMinerals)
		holdRow[modId] = {"enabled": true, "autoDisable": true, "countHold": true}
		var hs = refuelShip(holdRow)[0]
		var hst = model.new(hs)
		var hFree = hst.reenableFreeKg()
		var oreOf = 0.5 * 1000 * hs._geologyByMassEfficiencies(hst.mpu())[1]
		hs.addProcessedCargo("Pt", cap - oreOf - 100, cap)
		var ptFirst = loose("Pt", 0.5, 1.0)
		hs.processEnteringCargoBay(ptFirst)
		var stillOn = hst.isMineralOn("Pt") and hs.cargo.has(ptFirst)
		var ptSecond = loose("Pt", 0.5, 1.0)
		hs.processEnteringCargoBay(ptSecond)
		check("the hold counted: a chunk coming into the hold leaves its mineral on while the stored ore and the hold's stay below the storage; the next one, reaching it, switches it off, marked", stillOn and not hst.isMineralOn("Pt") and "Pt" in hst.switchStates().autoOff, hst.switchStates())
		hst.setMineralOn("Pt", true)
		hs.processEnteringCargoBay(ptSecond)
		check("a chunk already in the hold, entering another of its areas, counts no more: the mineral switched back on stays on", hst.isMineralOn("Pt"))
		hs.addProcessedCargo("Pt", 1, cap)
		check("storing ore counts the storage alone (the chunk being stored is still in the hold): not full, still on", hst.isMineralOn("Pt"))
		hs.cargo.clear()
		hs.addProcessedCargo("Pt", cap, cap)
		var hFull = not hst.isMineralOn("Pt")
		var comingPt = 2 * oreOf
		hs.cargo.append(ptFirst)
		hs.cargo.append(ptSecond)
		hs.removeProcessedCargo("Pt", hFree + comingPt / 2)
		hs._physics_process(interval)
		var heldBack = not hst.isMineralOn("Pt")
		hs.removeProcessedCargo("Pt", comingPt)
		hs._physics_process(interval)
		check("the free space less the hold's ore to come: off while that is short of it, back on once there is room for both", hFull and heldBack and hst.isMineralOn("Pt") and hst.switchStates().autoOff.empty())
		hs.cargo.clear()
		hst.setCountHold(false)
		hs.addProcessedCargo("W", cap - 1, cap)
		hs.processEnteringCargoBay(loose("W", 0.5, 1.0))
		check("the hold's switch off: a chunk coming into the hold switches nothing off", hst.isMineralOn("W") and not hst.countsHold())
		hst.setCountHold(true)
		hst.setAutoDisable(false)
		check("the hold counts only while the switch that switches minerals off applies", not hst.countsHold() and hst.isCountHold())
		hst.setAutoDisable(true)
		hs.processedCargoStorageType = "amorphic"
		check("nor on a ship whose minerals share their storage", not hst.countsHold())
		hs.processedCargoStorageType = "divided"

		# The Iron rule (IRON_RULE): iron's switch the mod's, on below the iron to keep (ironTargetKg), off from it on,
		# at each check (_GEOLOGY_BY_MASS_REENABLE_INTERVAL), counting the hold's iron with the switch for the hold.
		var ironRow = row(CurrentGame.traceMinerals)
		ironRow[modId] = {"enabled": true, "autoDisable": true, "ironRule": true}
		var irs = refuelShip(ironRow)[0]
		var irst = model.new(irs)
		var keep = irst.ironTargetKg()
		irs.addProcessedCargo("Fe", keep - 1, irs.getProcessedCargoCapacity("Fe"))
		irst.setMineralOn("Fe", false)
		irs._physics_process(interval)
		var ironOn = irst.isMineralOn("Fe")
		irs.addProcessedCargo("Fe", 1, irs.getProcessedCargoCapacity("Fe"))
		irs._physics_process(interval)
		check("the Iron rule: iron on below the iron to keep, even switched off by hand; off once it is reached, marked as the mod's (no MANUAL tag)", ironOn and not irst.isMineralOn("Fe") and "Fe" in irst.switchStates().autoOff, irst.switchStates())
		irst.setMineralOn("Fe", true)
		irs._physics_process(interval)
		check("switched on by hand above it: set back off at the next check", not irst.isMineralOn("Fe") and "Fe" in irst.switchStates().autoOff)
		check("never switched back on as a mineral full storage switched off, with room to spare", not "Fe" in irst.autoReenabling() and irs.getProcessedCargoCapacity("Fe") - irs.getProcessedCargo("Fe") >= irst.reenableFreeKg())
		irs.removeProcessedCargo("Fe", 1)
		irs._physics_process(interval)
		check("iron used (the Fabrication Plant's prints) below it: back on at the next check, the mark forgotten", irst.isMineralOn("Fe") and irst.switchStates().autoOff.empty())
		irst.setCountHold(true)
		var feChunk = loose("Fe", 0.5, 1.0)
		irs.processEnteringCargoBay(feChunk)
		check("with the switch for the hold: an iron chunk coming into the hold counts at once, off", not irst.isMineralOn("Fe"))
		irs.cargo.clear()
		irs._physics_process(interval)
		check("the chunk gone from the hold uncounted: back on", irst.isMineralOn("Fe"))
		irs.addProcessedCargo("Fe", 1, irs.getProcessedCargoCapacity("Fe"))
		irs._physics_process(interval)
		irst.setIronRule(false)
		check("the Iron rule switched off: iron's switch left as it was, now the player's (no mark)", not irst.isMineralOn("Fe") and irst.switchStates().autoOff.empty() and not irst.ironRuling())
		irs.removeProcessedCargo("Fe", irs.getProcessedCargo("Fe"))
		irs._physics_process(interval)
		check("and nothing switches it back on", not irst.isMineralOn("Fe"))
		irst.setIronRule(true)
		irst.setIronTarget(model.IRON_TARGET.min)
		irst.setMineralOn("Fe", true)
		irs._physics_process(interval)
		var leastKeep = irst.ironTargetKg()
		check("the iron to keep at its least, with no iron stored: iron off exactly when that is 0, even switched on by hand, marked as the mod's", irst.isMineralOn("Fe") == (leastKeep > 0) and (leastKeep > 0 or "Fe" in irst.switchStates().autoOff), leastKeep)
		irst.setIronTarget(model.IRON_TARGET.default)
		irst.setMineralOn("Fe", false)
		irst.setAutoDisable(false)
		irs._physics_process(interval)
		check("the Iron rule acts only while the switch that switches minerals off applies", not irst.isMineralOn("Fe") and not irst.ironRuling() and irst.isIronRule())
		irst.setAutoDisable(true)
		irs.processedCargoStorageType = "amorphic"
		irs._physics_process(interval)
		check("nor on a ship whose minerals share their storage", not irst.isMineralOn("Fe") and not irst.ironRuling())

	# Bypass mode: the mod acting as with its switch off, for the dive only, kept as a meta of the ship, never in its
	# config.
	if mod:
		var bpRow = row(CurrentGame.traceMinerals)
		bpRow[modId] = {"enabled": true, "autoDisable": true, "skipFullAlarm": true, "refueling": true, "mineralOn": {"Fe": false}}
		var bpShip = refuelShip(bpRow)[0]
		var bpSet = model.new(bpShip)
		var bpOther = model.new(bpShip)
		var bpCap = bpShip.getProcessedCargoCapacity("Pt")
		var bpInterval = bpShip._GEOLOGY_BY_MASS_REENABLE_INTERVAL
		check("Bypass mode: off at first (its default), the mod applying", bpSet.isBypassMode() == model.BYPASS.default and not bpSet.isBypassMode() and bpSet.applies() and bpSet.massRule() != null and bpSet.isRefueling() and "Fe" in bpSet.alarmSkipped())
		var bpRich = chunk(bpShip, {"Be": 1.0}, 1.0)
		var bpAsked = row(CurrentGame.traceMinerals, 2.0)
		check("Bypass mode: (control) not bypassed, the mod's answer differs from the game's", bpShip.isValidMineralTarget(bpRich, bpAsked) and not gameAnswer(bpShip, bpRich, bpAsked))
		var bpStored = JSON.print(bpRow)
		bpSet.setBypassMode(true)
		check("Bypass mode: switched on: every instance for the ship sees it, the switch at the top still on, the mod not applying", bpSet.isBypassMode() and bpOther.isBypassMode() and bpOther.isEnabled() and not bpOther.applies())
		check("Bypass mode: the ship's config untouched: never saved", JSON.print(bpRow) == bpStored, bpRow[modId])
		check("Bypass mode: bypassed: no rule, no Refueling, no skipped alarm", bpSet.massRule() == null and not bpSet.isRefueling() and bpSet.alarmSkipped().empty())
		var bpLow = row(CurrentGame.traceMinerals, 0.5)
		check("Bypass mode: bypassed: the ship answers as the game", bpShip.isValidMineralTarget(bpRich, bpAsked) == gameAnswer(bpShip, bpRich, bpAsked) and bpShip.isValidMineralTarget(bpRich, bpLow) == gameAnswer(bpShip, bpRich, bpLow) and gameAnswer(bpShip, bpRich, bpLow))
		bpShip.addProcessedCargo("Pt", bpCap, bpCap)
		check("Bypass mode: a storage filling while bypassed: not switched off, not marked", bpSet.isMineralOn("Pt") and bpSet.switchStates().autoOff.empty())
		bpSet.setBypassMode(false)
		var bpStillOn = bpSet.isMineralOn("Pt")
		bpShip.addProcessedCargo("Pt", 1, bpCap)
		check("Bypass mode: once it is off, the full mineral stays on until more of its ore comes, which switches it off, marked", bpStillOn and not bpSet.isMineralOn("Pt") and "Pt" in bpSet.switchStates().autoOff)
		bpShip.addProcessedCargo("W", bpCap, bpCap)
		check("Bypass mode: off again, a storage filling switches its mineral off again, marked", not bpSet.isMineralOn("W") and "W" in bpSet.switchStates().autoOff)
		bpShip.removeProcessedCargo("W", bpCap)
		bpShip.removeProcessedCargo("Pt", bpCap)
		bpSet.setBypassMode(true)
		bpShip._physics_process(bpInterval)
		check("Bypass mode: bypassed, with room: not switched back on, the marks kept", not bpSet.isMineralOn("W") and "W" in bpSet.switchStates().autoOff and not bpSet.isMineralOn("Pt"))
		bpSet.setBypassMode(false)
		bpShip._physics_process(bpInterval)
		check("Bypass mode: back on once Bypass mode is off", bpSet.isMineralOn("W") and bpSet.isMineralOn("Pt") and bpSet.switchStates().autoOff.empty())
		bpSet.setBypassMode(true)
		var bpFresh = refuelShip(bpRow)[0]
		check("Bypass mode: a new ship (a new dive) with the same config: Bypass mode off, the mod applying", not model.new(bpFresh).isBypassMode() and model.new(bpFresh).applies())
		var bpNoHud = gameShip(load(SHIP), {})
		var bpNo = model.new(bpNoHud)
		bpNo.setBypassMode(true)
		check("Bypass mode: a ship without settings: Bypass mode isn't set", not bpNo.isBypassMode() and not bpNoHud.has_meta(model.BYPASS_META))

		# The tab.
		settings.setEnabled(true)
		settings.setBypassMode(false)
		yield(reopen(tabs, index), "completed")
		var bpControls = [tab._switches[minerals[0]], tab._resetAtDive, tab._autoDisable, tab._countHold, tab._ironRule, tab._skipAlarm, tab._refueling, tab._refuelTransit, tab._bypass, tab._sliders[minerals[0]].get_node(PRICE_VALUE), tab._reenableFree.get_node(PRICE_VALUE), tab._ironTarget.get_node(PRICE_VALUE), tab._refuelTarget.get_node(PRICE_VALUE)]
		var bpUsable = []
		for bpC in bpControls:
			bpUsable.append(bpC.disabled)
		tab._bypass.pressed = true
		check("Bypass mode: pressing it sets Bypass mode, storing nothing", settings.isBypassMode() and JSON.print(hud.mineralConfig).findn("bypass") == -1, hud.mineralConfig.get(modId))
		var bpParts = [grid, tab._resetAtDiveRow, tab._autoDisableRow, tab._countHoldRow, tab._reenableFreeRow, tab._ironRuleRow, tab._ironTarget, tab._skipAlarmRow, tab._refuelingRow, tab._refuelTargetRow, tab._refuelTransitRow]
		var bpBypassed = []
		for bpP in bpParts:
			bpBypassed.append(bpP.modulate)
		var bpUsableBypassed = []
		for bpC in bpControls:
			bpUsableBypassed.append(bpC.disabled)
		check("Bypass mode: bypassed: the rows and the bottom rows dimmed, Bypass mode and the top switch not", grid.modulate == tab.DIMMED and tab._resetAtDiveRow.modulate == tab.DIMMED and tab._skipAlarmRow.modulate == tab.DIMMED and tab._autoDisableRow.modulate == tab.DIMMED and tab._bypassRow.modulate == Color.white and header.modulate == Color.white, bpBypassed)
		check("Bypass mode: and Bypass mode disables nothing", bpUsable == bpUsableBypassed and not tab._bypass.disabled and not tab._resetAtDive.disabled and not tab._switches[minerals[0]].disabled, [bpUsable, bpUsableBypassed])
		tab._bypass.pressed = false
		toggle.pressed = false
		var bpOff = []
		for bpP in bpParts:
			bpOff.append(bpP.modulate)
		check("Bypass mode: bypassed, the tab dims exactly as with the switch at the top off", bpBypassed == bpOff, [bpBypassed, bpOff])
		check("Bypass mode: with the switch at the top off, Bypass mode dimmed too, still usable", tab._bypassRow.modulate == tab.DIMMED and not tab._bypass.disabled)
		toggle.pressed = true
		check("Bypass mode: the switch at the top on and Bypass mode off, nothing dimmed by them", grid.modulate == Color.white and tab._bypassRow.modulate == Color.white and tab._resetAtDiveRow.modulate == Color.white)
		settings.setBypassMode(true)
		yield(reopen(tabs, index), "completed")
		check("Bypass mode: each time the tab shows, it shows Bypass mode as set", tab._bypass.pressed and grid.modulate == tab.DIMMED)
		settings.setBypassMode(false)

		# The Geologist tab while bypassed: its controls as the game set them.
		tabs.current_tab = index
		yield(idle(), "completed")
		settings.setEnabled(false)
		tabs.current_tab = geologistIndex
		yield(idle(), "completed")
		var bpGame = look(list)
		var bpPrices = controls(list, "value")
		settings.setEnabled(true)
		yield(idle(), "completed")
		var bpOverridden = bpPrices[hud].get_node(PRICE_VALUE).disabled
		settings.setBypassMode(true)
		yield(idle(), "completed")
		check("Bypass mode: (control) the switch on: the HUD's Minimum value disabled; bypassed: every Geologist tab control as the game set it", bpOverridden and same(look(list), bpGame))
		settings.setBypassMode(false)
		yield(idle(), "completed")
		check("Bypass mode: off again, the Geologist tab's controls disabled again", bpPrices[hud].get_node(PRICE_VALUE).disabled and not bpPrices[hud].get_node(PRICE_BAR).editable)
		settings.setEnabled(false)
		tabs.current_tab = index
		yield(idle(), "completed")

		# The alarm: a skipped full mineral's alarm sounds once Bypass is on, as with the switch at the top off.
		var bpAlarmShip = makeShip({"hud": {"config": row(CurrentGame.traceMinerals)}})
		var bpAlarm = model.new(bpAlarmShip)
		bpAlarm.setEnabled(true)
		bpAlarm.setMineralOn("Fe", false)
		bpAlarm.setSkipFullAlarm(true)
		bpAlarmShip.processedCargo = {"Fe": bpAlarmShip.processedCargoCapacity}
		var bpList = cargoList(bpAlarmShip)
		yield(listFrames(bpList), "completed")
		var bpQuiet = bpAlarmShip.alerts == 0
		bpAlarm.setBypassMode(true)
		yield(listFrames(bpList), "completed")
		check("Bypass mode: the full Fe, switched off and skipped: quiet, then the alarm once Bypass mode is on", bpQuiet and bpAlarmShip.alerts == 1, bpAlarmShip.alerts)
		bpList.free()
	_free()

func _free():
	for body in _bodies:
		body.free()
	_bodies = []
	for s in _ships:
		s.free()
	_ships = []
