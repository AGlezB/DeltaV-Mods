extends "res://harness/suite.gd"

# DealerNotifier: the station menu's Dealer entry (the `ShipMarket` Button of the game's enceladus/EnceladusMenu.tscn,
# with no script and the translation key ENCELADUS_SHIP_MARKET as its text) shows the mod's alert text while the dealer
# has a ship of a model switched on in its settings, new or used (as the Dealer marks it NEW) with that condition's
# switch on too, that came after the switches went on and after the Dealer screen was last open, and that the player
# didn't sell. Opening the Dealer screen clears it, and gives the entries of those ships a badge until the station is
# left.
#
# The station is built in code as enceladus/Enceladus.tscn nests it: the menu, and the right-hand screens' container
# (the game's HidingMarginContainer.gd) with the station's Dealer screen (harness/station_dealer.tscn: the stub of
# enceladus/Dealer.tscn, whose root has the game's Dealer.gd, with the station's values), Fleet (the stub of
# enceladus/Owned.tscn) and a Tuning screen stub. The Dealer's entries are the game's SystemBuyUI.gd in a stub of its
# scene with the game's tooltip node (harness/dealer_entry.tscn); the dealer's stock is the CurrentGame stub's
# (`forSale`, harness/fleet_ship.gd ships), refreshed as the game refreshes it (hourPassed). The ship models are the
# suite's own scenes (harness/dealer/*.tscn, harness/dealer_ship.gd) in the Shipyard stub, with the game's model keys,
# so the mod's NEW_STOCK finds some of them; their names are test keys, translated here in two languages, in a
# different order in each. The mod's texts are its i18n/en.po, and every expected text is built with tr() from the
# mod's keys, so any wording passes. The control checks run on the game's own scripts: with the mod loaded, those are
# the bases of the extensions. ShipSortByTypeAndPrice and ShipHighlightTypeAndPrice, where loaded, are checked on the
# same Dealer and Fleet entries (shipLists), with or without DealerNotifier.

const KEY = "ENCELADUS_SHIP_MARKET"
const TEXT_EN = "Dealer"
const TEXT_DE = "Haendler"
const CREW_KEY = "ENCELADUS_CREW"
const DIVE_KEY = "ENCELADUS_RETURN_TO_RING"
const MINERALS_KEY = "ENCELADUS_MINERAL_MARKET"
const SERVICES_KEY = "ENCELADUS_SERVICES"
const MANIFEST = "res://DealerNotifier/Mod.manifest"
const SETTINGS_SCRIPT = "res://DealerNotifier/Settings.gd"

# The scripts the mod extends: once installed, its extensions load by these paths (take_over_path).
const MENU_SCRIPT = "res://enceladus/EnceladusMenu.gd"
const DEALER_SCRIPT = "res://enceladus/Dealer.gd"
const SHIP_SCRIPT = "res://harness/dealer_ship.gd"
const STOCK_SHIP = "res://harness/fleet_ship.gd"
const WATCHED = "watched"
const WATCH_NEW = "watchNew"
const WATCH_USED = "watchUsed"

# The suite's ship models: the game's keys, the suite's scenes. Two series with a variant each (TRTL-R of TRTL,
# PROSPECTOR-VP of PROSPECTOR), two models alone in their series. AT225 (in the mod's NEW_STOCK) and NOSCENE (in the
# pool) have no scene, UNUSED has a scene but the dealer never offers it: none of the three is listed.
const SCENES = {
	"TRTL": "res://harness/dealer/trtl.tscn",
	"TRTL-R": "res://harness/dealer/trtl_r.tscn",
	"PROSPECTOR": "res://harness/dealer/prospector.tscn",
	"PROSPECTOR-VP": "res://harness/dealer/prospector_vp.tscn",
	"EIME": "res://harness/dealer/eime.tscn",
	"KITSUNE": "res://harness/dealer/kitsune.tscn",
	"UNUSED": "res://harness/dealer/unused.tscn",
}
const ALIASES = {"TRTL-R": "TRTL", "PROSPECTOR-VP": "PROSPECTOR"}
const POOL = ["TRTL", "TRTL", "TRTL-R", "PROSPECTOR-VP", "KITSUNE", "KITSUNE", "NOSCENE"]

# Each model's names, as its scene gives them (shipName, baseShipName): set in the scene; in the scene it inherits from
# (TRTL-R's base); left to the script's defaults (PROSPECTOR, and EIME's base), which only an instance gives.
const NAMES = {
	"TRTL": ["TEST_SHIP_TRTL", "TEST_SHIP_TRTL"],
	"TRTL-R": ["TEST_SHIP_TRTL_R", "TEST_SHIP_TRTL"],
	"PROSPECTOR": ["TEST_SHIP_DEFAULT", ""],
	"PROSPECTOR-VP": ["TEST_SHIP_PROSPECTOR_VP", "TEST_SHIP_DEFAULT"],
	"EIME": ["TEST_SHIP_EIME", ""],
	"KITSUNE": ["TEST_SHIP_KITSUNE", "TEST_SHIP_KITSUNE"],
}
const MADE_FOR_NAMES = 2 # PROSPECTOR and EIME: a name only an instance gives

# The names in the two test languages. One English name is lowercase: sorted by case, it would come last.
const NAMES_EN = {"TEST_SHIP_TRTL": "Tortoise", "TEST_SHIP_TRTL_R": "runner", "TEST_SHIP_DEFAULT": "Eagle", "TEST_SHIP_PROSPECTOR_VP": "Vulture", "TEST_SHIP_EIME": "Model E", "TEST_SHIP_KITSUNE": "Fox"}
const NAMES_DE = {"TEST_SHIP_TRTL": "Kroete", "TEST_SHIP_TRTL_R": "Renner", "TEST_SHIP_DEFAULT": "Seeadler", "TEST_SHIP_PROSPECTOR_VP": "Geier", "TEST_SHIP_EIME": "Modell E", "TEST_SHIP_KITSUNE": "Fuchs"}

# The settings screen's groups in each language: [title key, the models' rows in order]; null stands for the mod's
# OTHERS_LABEL.
const GROUPS_EN = [["TEST_SHIP_DEFAULT", ["PROSPECTOR", "PROSPECTOR-VP"]], ["TEST_SHIP_TRTL", ["TRTL-R", "TRTL"]], [null, ["KITSUNE", "EIME"]]]
const GROUPS_DE = [["TEST_SHIP_TRTL", ["TRTL", "TRTL-R"]], ["TEST_SHIP_DEFAULT", ["PROSPECTOR-VP", "PROSPECTOR"]], [null, ["KITSUNE", "EIME"]]]

# A German text for the mod's settings tooltip, which its en.po has only in English.
const SETTINGS_TOOLTIP_DE = "Mit %s klicken: Einstellungen von %s"

# The models' default configs, as the game's Shipyard.gd defaultShipConfig: TRTL's (TRTL-R's too, through its base
# model) fits a system on its left hardpoint, with settings of the hardpoint's own, as the Antonoff-Titan K225's fits
# THI Cargo Containers, and has thrusters and propellant; the others fit nothing.
const DEALER_CONFIGS = {"TRTL": {"config": {"weaponSlot": {"left": {"type": "SYSTEM_TEST_CONTAINER", "config": {"test": true}}}, "propulsion": {"rcs": "SYSTEM_TEST_RCS"}, "fuel": {"capacity": 30000.0, "initial": 30000.0}}}}

# The config two models' ships enter the tree with: the dealer's, with every hardpoint empty. TRTL
# (harness/dealer/trtl.tscn): its inline left hardpoint, where the dealer fits a system, keeping its other settings; its
# main one, a placeholder that leaves its slot to the hardpoint scene and has a gun as its default; not its other
# placeholder's slot, which isn't a hardpoint's; its thrusters and propellant kept. KITSUNE: a nested inline hardpoint
# and a placeholder that names its slot.
const PICTURED = {
	"TRTL": {"weaponSlot": {"left": {"type": "SYSTEM_NONE", "config": {"test": true}}, "main": {"type": "SYSTEM_NONE"}}, "propulsion": {"rcs": "SYSTEM_TEST_RCS"}, "fuel": {"capacity": 30000.0, "initial": 30000.0}},
	"KITSUNE": {"weaponSlot": {"mainLow": {"type": "SYSTEM_NONE"}, "right": {"type": "SYSTEM_NONE"}}},
}

var settings = null
var changes = 0 # settingsChanged signals counted
var made = [] # the stock ships the suite made, freed at the end

func _countChange():
	changes += 1

func addTranslation(locale, text, names):
	var t = Translation.new()
	t.locale = locale
	t.add_message(KEY, text)
	for key in names:
		t.add_message(key, names[key])
	TranslationServer.add_translation(t)

func manifestValue(section, key):
	var manifest = ConfigFile.new()
	manifest.load(MANIFEST)
	return manifest.get_value(section, key)

func shipsMade() -> int:
	var script = load(SHIP_SCRIPT)
	return script.get_meta("made") if script.has_meta("made") else 0

# A ship for sale, as CurrentGame.gd getShipsAvailableForSale returns them (Shipyard.gd keeps the config by reference).
func offer(model, transponder):
	var ship = load(STOCK_SHIP).new()
	ship.useConfig({"config": {}, "model": model, "transponder": transponder, "faction": "dealer"})
	made.append(ship)
	return ship

# The age under which the Dealer marks a ship NEW, as the mod reads it (DealerScreen.gd, which now loads by the game
# script's path: loaded again by its own, it would extend itself).
func newAge():
	return load(DEALER_SCRIPT).get_script_constant_map()._DN_GAME_NEW_AGE

# A ship for sale of `model` at `price` E$, with its model's name (offer() gives every ship the stub's name and price).
func pricedOffer(model, transponder, price):
	var ship = offer(model, transponder)
	ship.shipName = NAMES[model][0]
	ship.value = price
	return ship

# A ship for sale made `age` seconds ago (offer() makes them now).
func agedOffer(model, transponder, age):
	var ship = offer(model, transponder)
	ship.madeTimestamp = CurrentGame.getInGameTimestamp() - age
	return ship

# The stock as the settings model has it, each "<transponder>:new" or "<transponder>:used", sorted.
func stockConditions() -> Array:
	var out = []
	for ship in settings.stock:
		out.append("%s:%s" % [ship.transponder, "used" if ship.used else "new"])
	out.sort()
	return out

# The transponders of the ships that mark the Dealer entry, sorted.
func marking() -> Array:
	var out = []
	for ship in settings.newShips():
		out.append(ship.transponder)
	out.sort()
	return out

# A new in-game hour, with the dealer's stock as `ships`: the game's refreshes the Dealer and Fleet screens on it.
func hour(ships):
	CurrentGame.forSale = ships
	CurrentGame.emit_signal("hourPassed")
	yield(settle(), "completed")

# Long enough for a refresh of a hidden screen, which waits an idle physics frame per ship (Dealer.gd doAddShips), and
# for its entries to add their ships.
func settle():
	yield(frames(CurrentGame.forSale.size() + CurrentGame.ownedShips.size() + 8), "completed")

func entry(s) -> String:
	return s.market.text

func marked(s) -> String:
	return tr(s.menu._DN_ALERT) % tr(KEY)

func settingsTip(s) -> String:
	return tr(s.menu._DN_SETTINGS_TOOLTIP) % [OS.get_scancode_string(KEY_SHIFT), manifestValue("mod_information", "name")]

# The station as enceladus/Enceladus.tscn nests the menu and the right-hand screens: MarginContainer > HBoxContainer >
# Options (the menu, the game's EnceladusMenu.gd, with its ShipMarket, OwnedShips and Logs entries, and the Crew,
# RingDive and MineralMarket entries of the other mods loaded), and MarginContainer > CanvasLayer > MarginContainer
# (HidingMarginContainer.gd) > the Dealer screen (wired to the entry's `pressed` as the scene does), Fleet, and the
# Tuning screen with its description window nested as enceladus/Tuning.tscn nests it (CrewCheapHireNotifier's,
# DiveSkipTransit's and MarketAdvisor's screens copy it), the Crew screen stub when CrewCheapHireNotifier is loaded,
# the Mineral Market (the stub of enceladus/MineralMarket.tscn, whose frame MarketAdvisor's screen copies) when
# MarketAdvisor is, and the Services screen (nested as enceladus/Services.tscn nests its rows, with The Twins' row) when
# ServiceNotifier is.
func station(withDealer = true):
	var root = MarginContainer.new()
	root.name = "MarginContainer"
	root.anchor_right = 1.0
	root.anchor_bottom = 1.0
	var hbox = HBoxContainer.new(); hbox.name = "HBoxContainer"
	root.add_child(hbox)
	var menu = VBoxContainer.new(); menu.name = "Options"
	menu.set_script(load(MENU_SCRIPT))
	var market = Button.new(); market.name = "ShipMarket"; market.text = KEY
	menu.add_child(market)
	var owned = Button.new(); owned.name = "OwnedShips"; owned.text = "ENCELADUS_OWNED_SHIPS"
	menu.add_child(owned)
	var crew = null
	if hasMod("CrewCheapHireNotifier"):
		crew = Button.new(); crew.name = "Crew"; crew.text = CREW_KEY
		menu.add_child(crew)
	var dive = null
	if hasMod("DiveSkipTransit"):
		dive = Button.new(); dive.name = "RingDive"; dive.text = DIVE_KEY
		menu.add_child(dive)
	var minerals = null
	if hasMod("MarketAdvisor"):
		minerals = Button.new(); minerals.name = "MineralMarket"; minerals.text = MINERALS_KEY
		menu.add_child(minerals)
	var services = null
	if hasMod("ServiceNotifier"):
		services = Button.new(); services.name = "Services"; services.text = SERVICES_KEY
		menu.add_child(services)
	var logs = Button.new(); logs.name = "Logs"; logs.text = "ENCELADUS_LOGS"
	addMenuTooltips(menu)
	menu.add_child(logs)
	hbox.add_child(menu)
	var layer = CanvasLayer.new(); layer.name = "CanvasLayer"
	root.add_child(layer)
	var screens = MarginContainer.new(); screens.name = "MarginContainer"
	screens.set_script(load("res://enceladus/HidingMarginContainer.gd"))
	screens.hideOnFocusOf = NodePath("../../HBoxContainer/Options")
	screens.anchor_right = 1.0
	screens.anchor_bottom = 1.0
	screens.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(screens)
	var dealer = null
	if withDealer:
		dealer = load("res://harness/station_dealer.tscn").instance()
		dealer.name = "Dealer"
		screens.add_child(dealer)
		market.connect("pressed", dealer, "show")
	var fleet = load("res://harness/station_owned.tscn").instance()
	fleet.name = "Owned"
	screens.add_child(fleet)
	owned.connect("pressed", fleet, "show")
	if crew != null:
		var crewScreen = Control.new(); crewScreen.name = "Crew"; crewScreen.visible = false
		crewScreen.set_script(load("res://harness/crew_screen.gd"))
		screens.add_child(crewScreen)
		crew.connect("pressed", crewScreen, "_on_Crew_pressed")
	if minerals != null:
		var mineralMarket = load("res://enceladus/MineralMarket.tscn").instance(); mineralMarket.name = "MineralMarket"
		mineralMarket.visible = false
		mineralMarket.rect_min_size = Vector2(600, 0)
		mineralMarket.size_flags_horizontal = Control.SIZE_SHRINK_END
		screens.add_child(mineralMarket)
		minerals.connect("pressed", mineralMarket, "_on_MineralMarket_pressed")
	if services != null:
		var servicesScreen = PanelContainer.new(); servicesScreen.name = "Services"; servicesScreen.visible = false
		servicesScreen.add_stylebox_override("panel", StyleBoxFlat.new())
		servicesScreen.rect_min_size = Vector2(600, 0)
		servicesScreen.size_flags_horizontal = Control.SIZE_SHRINK_END
		var node = servicesScreen
		for part in [["VB", VBoxContainer], ["MarginContainer", MarginContainer], ["ScrollContainer", ScrollContainer], ["MarginContainer", MarginContainer], ["Items", VBoxContainer]]:
			var child = part[1].new()
			child.name = part[0]
			node.add_child(child)
			node = child
		var twins = load("res://enceladus/ServiceUI.tscn").instance()
		twins.name = "SERVICE_BAR_TWINS"
		twins.serviceName = "SERVICE_BAR_TWINS"
		twins.serviceHours = 4
		twins.cooldownHours = 24
		twins.flatPrice = 300.0
		node.add_child(twins)
		screens.add_child(servicesScreen)
	var tuning = PanelContainer.new(); tuning.name = "Tuning"; tuning.visible = false
	tuning.theme = Theme.new()
	tuning.add_stylebox_override("panel", StyleBoxFlat.new())
	tuning.rect_min_size = Vector2(600, 0)
	tuning.size_flags_horizontal = Control.SIZE_SHRINK_END
	var tuningVb = VBoxContainer.new(); tuningVb.name = "VB"
	tuning.add_child(tuningVb)
	var windowMargin = MarginContainer.new(); windowMargin.name = "WindowMargin"
	tuningVb.add_child(windowMargin)
	var window = PanelContainer.new(); window.name = "Window"
	windowMargin.add_child(window)
	var windowVb = VBoxContainer.new(); windowVb.name = "VBoxContainer"
	window.add_child(windowVb)
	var inside = MarginContainer.new(); inside.name = "MarginContainer"
	windowVb.add_child(inside)
	screens.add_child(tuning)
	add_child(root)
	return {"root": root, "menu": menu, "market": market, "owned": owned, "crew": crew, "dive": dive, "minerals": minerals, "services": services, "logs": logs, "screens": screens, "dealer": dealer, "fleet": fleet, "tuning": tuning}

func freeStation(s):
	s.root.queue_free()
	yield(frames(2), "completed")

# A left click on `button` through the scene tree's input, as the mouse makes it: the press, then the release.
func click(button, shift):
	for pressed in [true, false]:
		var event = InputEventMouseButton.new()
		event.button_index = BUTTON_LEFT
		event.pressed = pressed
		event.shift = shift
		event.position = button.rect_global_position + button.rect_size / 2
		event.global_position = event.position
		get_tree().input_event(event)

# A press and release of a key or button, as Input delivers a player's, in the idle part of a frame (crew suite's tap).
func tap(event):
	yield(get_tree(), "idle_frame")
	for pressed in [true, false]:
		var e = event.duplicate()
		e.pressed = pressed
		Input.parse_input_event(e)

func escKey():
	var event = InputEventKey.new()
	event.scancode = KEY_ESCAPE
	return event

func joyButton(index):
	var event = InputEventJoypadButton.new()
	event.button_index = index
	return event

# A press and release of a gamepad button (JOY_*), then a frame: Input hands parsed events on at the next one.
func tapJoy(index):
	yield(tap(joyButton(index)), "completed")
	yield(get_tree(), "idle_frame")

# A gamepad button pressed, or released, and left so, as Input delivers it (Input.is_joy_button_pressed follows).
func holdJoy(index, pressed):
	yield(get_tree(), "idle_frame")
	var event = joyButton(index)
	event.pressed = pressed
	Input.parse_input_event(event)
	yield(get_tree(), "idle_frame")

# A stick's axis moved to `value` and left there, as Input delivers it (the actions' strength follows).
func holdAxis(axis, value):
	yield(get_tree(), "idle_frame")
	var event = InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	Input.parse_input_event(event)
	yield(get_tree(), "idle_frame")

# The game's bindings (its project.godot): ui_cancel is Esc, pause is Esc too; ui_scroll_up2 and ui_scroll_down2 are
# the right stick's vertical axis, with a dead zone of 0.1.
func bindGameKeys():
	var up = InputEventJoypadMotion.new()
	up.axis = JOY_AXIS_3
	up.axis_value = -1.0
	var down = up.duplicate()
	down.axis_value = 1.0
	for binding in [["ui_cancel", escKey()], ["pause", escKey()], ["ui_scroll_up2", up], ["ui_scroll_down2", down]]:
		if not InputMap.has_action(binding[0]):
			InputMap.add_action(binding[0], 0.1 if binding[0].begins_with("ui_scroll") else 0.5)
		if not InputMap.action_has_event(binding[0], binding[1]):
			InputMap.action_add_event(binding[0], binding[1])

# The Dealer screen's entries of ships for sale, in order.
func offers(dealer) -> Array:
	var out = []
	for e in dealer.items.get_children():
		if "ship" in e and not e.is_queued_for_deletion() and not e.owned:
			out.append(e)
	return out

func entryOf(dealer, transponder):
	for e in offers(dealer):
		if e.ship.transponder == transponder:
			return e
	return null

func badgeOf(dealer, e):
	return e.get_node_or_null("HBox/ShipName/" + dealer._DN_BADGE)

func badged(dealer, transponder) -> bool:
	var e = entryOf(dealer, transponder)
	var badge = badgeOf(dealer, e) if e != null else null
	return badge != null and badge.visible

# The transponders of the entries with a visible badge, sorted (ShipSortByTypeAndPrice, loaded too, reorders the
# entries).
func badges(dealer) -> Array:
	var out = []
	for e in offers(dealer):
		var badge = badgeOf(dealer, e)
		if badge != null and badge.visible:
			out.append(e.ship.transponder)
	out.sort()
	return out

func screenOf(s):
	return s.screens.get_node_or_null("DealerNotifierSettings")

# The settings screen's groups (the game's TuningItems), in order, in its Items box (as Tuning.tscn's).
func groups(screen) -> Array:
	var out = []
	for items in screen.get_node("VB/ScrollContainer").get_children():
		if items.is_queued_for_deletion() or items.name != "Items":
			continue
		for group in items.get_children():
			if "tuning" in group and not group.is_queued_for_deletion():
				out.append(group)
	return out

func rowsOf(group) -> Array:
	var out = []
	for row in group.get_children():
		if "tune" in row:
			out.append(row)
	return out

# The groups of the settings that aren't per model (New and Used), as the screen should show them first: [their
# `group`, [their labels]], in the order of the mod's SETTINGS.
func keyGroups() -> Array:
	var descriptions = load(SETTINGS_SCRIPT).SETTINGS
	var out = []
	var byTitle = {}
	for key in descriptions:
		if descriptions[key].get("perModel", false):
			continue
		var title = descriptions[key].group
		if not byTitle.has(title):
			byTitle[title] = []
			out.append([title, byTitle[title]])
		byTitle[title].append(descriptions[key].label)
	return out

func isKeyRow(row) -> bool:
	for g in keyGroups():
		if row.tuningItem in g[1]:
			return true
	return false

# The rows of the settings that aren't per model, and the ships' rows.
func keyRows(screen) -> Array:
	var out = []
	for group in groups(screen):
		for row in rowsOf(group):
			if isKeyRow(row):
				out.append(row)
	return out

func shipRows(screen) -> Array:
	var out = []
	for group in groups(screen):
		for row in rowsOf(group):
			if not isKeyRow(row):
				out.append(row)
	return out

# The groups the screen should show: [title, [row names]], those of keyGroups(), then the ships' from the suite's
# expectations in the language set.
func expectedGroups(spec, others) -> Array:
	var out = keyGroups()
	for g in spec:
		var names = []
		for model in g[1]:
			names.append(NAMES[model][0])
		out.append([g[0] if g[0] != null else others, names])
	return out

func shownGroups(screen) -> Array:
	var out = []
	for group in groups(screen):
		var names = []
		for row in rowsOf(group):
			names.append(row.tuningItem)
		out.append([group.system, names])
	return out

func rowOf(screen, model):
	for row in shipRows(screen):
		if row.tuningItem == NAMES[model][0]:
			return row
	return null

func run():
	var mod = hasMod("DealerNotifier")
	addTranslation("en", TEXT_EN, NAMES_EN)
	addTranslation("de", TEXT_DE, NAMES_DE)
	TranslationServer.set_locale("en")
	for model in SCENES:
		Shipyard.ships[model] = load(SCENES[model])
	Shipyard.configAlias = ALIASES.duplicate()
	Shipyard.defaults = DEALER_CONFIGS.duplicate(true)
	CurrentGame.usedShipsPool = []
	for model in POOL:
		CurrentGame.usedShipsPool.append({"name": model, "age": 0})
	CurrentGame.state.erase("soldShips")
	CurrentGame.state.erase("transponders")
	# The player's ship, which the game's state always has (Fleet entries, and ShipCopyPaste's, read it).
	CurrentGame.state.ship = {"transponder": "OWN-0", "model": "TRTL", "config": {}}
	Input.set_use_accumulated_input(false)
	bindGameKeys()
	if mod:
		yield(model(), "completed")
		yield(rule(), "completed")
		yield(conditions(), "completed")
		yield(screen(), "completed")
		yield(together(), "completed")
	else:
		yield(controls(), "completed")
	yield(shipLists(), "completed")
	freeMade()

func freeMade():
	for ship in made:
		if is_instance_valid(ship) and not ship.is_inside_tree():
			ship.free()
	made.clear()

# The control checks, on the game's own scripts: the Dealer entry keeps its key, the Dealer screen lists the stock, and
# no entry gets a badge.
func controls():
	var s = station()
	CurrentGame.forSale = [offer("TRTL", "C-1"), offer("EIME", "C-2")]
	yield(settle(), "completed")
	yield(hour([offer("TRTL", "C-1"), offer("TRTL", "C-3")]), "completed")
	check("control: the Dealer entry keeps its key", entry(s) == KEY, entry(s))
	click(s.market, false)
	yield(settle(), "completed")
	var added = 0
	for e in offers(s.dealer):
		for child in e.get_node("HBox/ShipName").get_children():
			if child is Control:
				added += 1
	check("control: the Dealer screen opens and lists the stock, and no entry gets a badge", s.dealer.visible and offers(s.dealer).size() == 2 and added == 0, [offers(s.dealer).size(), added])
	yield(freeStation(s), "completed")

# The settings model: one shared instance, the models and their names, the defaults, what is stored and read back.
func model():
	var script = load(SETTINGS_SCRIPT)
	settings = script.shared()
	settings.connect("settingsChanged", self, "_countChange")
	check("the settings model is one shared instance", settings == script.shared())
	check("the mod's texts are loaded (i18n/en.po)", tr("DEALERNOTIFIER_ALERT") != "DEALERNOTIFIER_ALERT" and tr("DEALERNOTIFIER_OTHERS") != "DEALERNOTIFIER_OTHERS")
	# The models: NEW_STOCK, then the pool in order, each once, only those with a scene.
	var expected = []
	for m in script.NEW_STOCK + POOL:
		if not m in expected and SCENES.has(m):
			expected.append(m)
	check("the models are the weekly ones (NEW_STOCK) and the pool's, each once, only those the game has a scene for", settings.models() == expected and not "UNUSED" in settings.models(), settings.models())
	check("a variant's series is its base model (Shipyard.getShipAlias), a base model's itself", settings.series("TRTL-R") == "TRTL" and settings.series("TRTL") == "TRTL" and settings.series("EIME") == "EIME")
	var before = shipsMade()
	var namesOk = true
	for m in NAMES:
		namesOk = namesOk and settings.shipNameKey(m) == NAMES[m][0] and settings.baseShipNameKey(m) == NAMES[m][1]
	check("each model's names are its scene's: set in it, in the scene it inherits from, or the script's default", namesOk)
	check("a ship is made only for a name the scenes leave to the script", shipsMade() - before == MADE_FOR_NAMES, shipsMade() - before)
	before = shipsMade()
	for m in NAMES:
		settings.shipNameKey(m)
	check("and only once", shipsMade() == before)
	CurrentGame.state.ui = {}
	settings.loadFromState()
	var off = true
	for m in settings.models():
		off = off and settings.getValue(WATCHED, m) == false
	check("every model starts switched off (the setting's default)", off and script.SETTINGS[WATCHED].default == false)
	check("New and Used start on (their defaults), so every ship of a model switched on counts", settings.getValue(WATCH_NEW) == true and settings.getValue(WATCH_USED) == true and script.SETTINGS[WATCH_NEW].default == true and script.SETTINGS[WATCH_USED].default == true)
	changes = 0
	var id = manifestValue("mod_information", "id")
	settings.setValue(WATCHED, "yes", "TRTL")
	settings.setValue(WATCHED, 1, "TRTL")
	check("a value that isn't a switch's gives the default, storing nothing", settings.getValue(WATCHED, "TRTL") == false and changes == 0 and not CurrentGame.state.ui.has(id), CurrentGame.state.ui)
	settings.setValue(WATCHED, true, "TRTL")
	var saved = CurrentGame.state.ui.get(id, {})
	check("switching a model on stores it in the save game, under the manifest's id, signalling once", changes == 1 and saved.get(WATCHED, {}).get("TRTL") == true and saved.get(WATCHED, {}).get("EIME") == false, saved)
	var version = "%d.%d.%d" % [manifestValue("version", "version_major"), manifestValue("version", "version_minor"), manifestValue("version", "version_bugfix")]
	check("with the format and mod versions and the ships seen", saved.get("formatVersion") == script.FORMAT_VERSION and saved.get("modVersion") == version and saved.get("known") is Array, saved)
	check("and New and Used, under their keys", saved.get(WATCH_NEW) == true and saved.get(WATCH_USED) == true, saved)
	settings.setValue(WATCHED, true, "TRTL")
	check("setting it again signals nothing", changes == 1)
	settings.cfg[WATCHED]["EIME"] = true
	check("the saved entry is a copy", saved[WATCHED].get("EIME") == false)
	settings.cfg[WATCHED]["EIME"] = false
	settings.setValue(WATCH_USED, false)
	check("switching Used off stores it, signalling once", changes == 2 and CurrentGame.state.ui.get(id, {}).get(WATCH_USED) == false, CurrentGame.state.ui)
	# Read back after a JSON round trip, as the game saves and loads.
	CurrentGame.state = parse_json(to_json(CurrentGame.state))
	settings.cfg[WATCHED]["TRTL"] = false
	settings.cfg[WATCH_USED] = true
	settings.loadFromState()
	check("a save game's switches are read back", settings.getValue(WATCHED, "TRTL") == true and settings.getValue(WATCHED, "EIME") == false and settings.getValue(WATCH_USED) == false and settings.getValue(WATCH_NEW) == true)
	# A hand-edited entry can't break it.
	CurrentGame.state.ui[id] = {WATCHED: {"TRTL": "on", "EIME": true}, "known": ["A", 5, "A", null, "B"]}
	settings.loadFromState()
	check("a hand-edited entry: a switch that isn't one gives the default, the ships seen keep only transponders, once", settings.getValue(WATCHED, "TRTL") == false and settings.getValue(WATCHED, "EIME") == true and settings.known == ["A", "B"], [settings.cfg[WATCHED], settings.known])
	CurrentGame.state.ui[id] = {WATCHED: "all", "known": "A"}
	settings.loadFromState()
	check("and switches or ships seen that aren't a dictionary or a list give the defaults", settings.getValue(WATCHED, "EIME") == false and settings.known.empty())
	CurrentGame.state.ui[id] = {WATCH_NEW: false, WATCH_USED: false}
	settings.loadFromState()
	CurrentGame.state.ui[id] = {WATCH_NEW: "off"}
	settings.loadFromState()
	check("a save without New or Used (one made before them), or with a value that isn't a switch's, gives their defaults", settings.getValue(WATCH_NEW) == true and settings.getValue(WATCH_USED) == true)
	CurrentGame.state.ui = {}
	settings.loadFromState()
	yield(frames(1), "completed")

# The rule, on a station: the mark, opening the Dealer screen, the badges, Fleet, a new station after a save and a load.
func rule():
	var s = station()
	var dealer = s.dealer
	CurrentGame.forSale = [offer("TRTL", "T-1"), offer("EIME", "E-1")]
	yield(settle(), "completed")
	check("the Dealer screen lists the stock (the game's refresh)", offers(dealer).size() == 2, offers(dealer).size())
	check("nothing switched on: the Dealer entry keeps its key", entry(s) == KEY, entry(s))
	check("the Dealer entry's Shift badge has the tooltip, which tells about Shift+Click; the entry has none of its own", badgeTip(s.market) == settingsTip(s) and s.market.hint_tooltip == "", [badgeTip(s.market), s.market.hint_tooltip])
	check("the stock reached the settings model", settings.stock.size() == 2, settings.stock)
	settings.setValue(WATCHED, true, "TRTL")
	check("switching a model on doesn't mark the ships of it the dealer has already", entry(s) == KEY and "T-1" in settings.known and not "E-1" in settings.known, settings.known)
	yield(hour([offer("TRTL", "T-1"), offer("EIME", "E-1"), offer("EIME", "E-2")]), "completed")
	check("a new ship of a model switched off doesn't mark it", entry(s) == KEY, entry(s))
	CurrentGame.state.soldShips = [{"at": 0, "config": {"transponder": "S-1", "model": "TRTL"}}]
	yield(hour([offer("TRTL", "T-1"), offer("EIME", "E-1"), offer("EIME", "E-2"), offer("TRTL", "S-1")]), "completed")
	check("a ship the player sold, back at the dealer, doesn't mark it", entry(s) == KEY, entry(s))
	yield(hour([offer("TRTL", "T-1"), offer("EIME", "E-1"), offer("EIME", "E-2"), offer("TRTL", "S-1"), offer("TRTL", "T-2")]), "completed")
	check("a new ship of a model switched on marks the Dealer entry at the refresh", entry(s) == marked(s), entry(s))
	var german = Translation.new()
	german.locale = "de"
	german.add_message(s.menu._DN_SETTINGS_TOOLTIP, SETTINGS_TOOLTIP_DE)
	TranslationServer.add_translation(german)
	TranslationServer.set_locale("de")
	check("after a language change the mark is in the new language", entry(s) == marked(s) and entry(s).find(TEXT_DE) >= 0, entry(s))
	check("and so is the tooltip", badgeTip(s.market) == SETTINGS_TOOLTIP_DE % [OS.get_scancode_string(KEY_SHIFT), manifestValue("mod_information", "name")], badgeTip(s.market))
	TranslationServer.set_locale("en")
	check("and back", entry(s) == marked(s) and badgeTip(s.market) == settingsTip(s), [entry(s), badgeTip(s.market)])
	settings.setValue(WATCHED, false, "TRTL")
	check("switching the model off unmarks it", entry(s) == KEY, entry(s))
	settings.setValue(WATCHED, true, "TRTL")
	check("and on again doesn't mark it: the ship was there when the switch went on", entry(s) == KEY and "T-2" in settings.known, entry(s))
	yield(hour([offer("TRTL", "T-1"), offer("EIME", "E-1"), offer("EIME", "E-2"), offer("TRTL", "S-1"), offer("TRTL", "T-2"), offer("TRTL", "T-3")]), "completed")
	check("a ship that comes later marks it", entry(s) == marked(s), entry(s))
	# Fleet's refreshes and its opening change nothing.
	CurrentGame.ownedShips = [offer("KITSUNE", "O-1")]
	var stock = settings.stock.duplicate()
	var known = settings.known.duplicate()
	s.fleet.addShips()
	yield(settle(), "completed")
	click(s.owned, false)
	yield(settle(), "completed")
	check("Fleet (the same script, listing no stock) changes neither the stock nor the ships seen", settings.stock == stock and settings.known == known and entry(s) == marked(s), settings.stock)
	var fleetBadges = 0
	for e in s.fleet.items.get_children():
		if badgeOf(dealer, e) != null:
			fleetBadges += 1
	check("and its entries get no badge", fleetBadges == 0 and s.fleet.items.get_child_count() > 0, s.fleet.items.get_child_count())
	CurrentGame.ownedShips = []
	# The harness's window is narrower than the game's, so an open screen covers the menu: closed first.
	s.fleet.hide()
	yield(frames(40), "completed")
	# Opening the Dealer screen (a plain click, the entry's `pressed`) clears the mark and badges the ship.
	click(s.market, false)
	check("a plain click opens the Dealer screen", dealer.visible and screenOf(s) == null)
	check("opening the Dealer screen clears the mark at once", entry(s) == KEY, entry(s))
	check("everything the dealer has is seen", "T-1" in settings.known and "T-3" in settings.known and "E-2" in settings.known and "S-1" in settings.known, settings.known)
	check("the ship that marked it gets a badge, and only it", badges(dealer) == ["T-3"], badges(dealer))
	yield(settle(), "completed")
	check("the refresh the screen's opening makes keeps it so", entry(s) == KEY and badges(dealer) == ["T-3"], [entry(s), badges(dealer)])
	var e = entryOf(dealer, "T-3")
	var badge = badgeOf(dealer, e) if e != null else null
	if badge == null:
		yield(freeStation(s), "completed")
		return
	# The badge: CrewCheapHireNotifier's, in the entry's name column, coloured as its Owned label.
	var initials = ""
	for c in manifestValue("mod_information", "name"):
		if c != c.to_lower():
			initials += c
	var label = badge.get_child(0)
	var buy = e.get_node("HBox/Buy")
	var owned = e.get_node("HBox/V/Owned").modulate
	check("the badge shows the capitals of the manifest's name, in the Buy button's font colour times the Owned label's", label is Label and label.text == initials and label.get_color("font_color") == buy.get_color("font_color") * owned, label.text if label is Label else label)
	var pictureFont = e.get_node("HBox/Margin").get_font("font", "Label")
	var nameFont = e.get_node("HBox/ShipName").get_font("font")
	check("in the font a Label gets in the entry's picture, smaller than the name's", label is Label and label.get_font("font") == pictureFont and pictureFont.get_height() < nameFont.get_height(), [pictureFont.get_height(), nameFont.get_height()])
	var frame = badge.get_stylebox("panel")
	var buyFrame = buy.get_stylebox("normal")
	check("in a copy of the Buy button's frame, its border in the Owned label's colour, the button's own frame unchanged", frame is StyleBoxFlat and frame != buyFrame and frame.border_color == owned and buyFrame.border_color != owned, frame)
	var shipName = e.get_node("HBox/ShipName")
	check("letting the mouse through to the entry's name", badge.mouse_filter == Control.MOUSE_FILTER_PASS and badge.get_parent() == shipName)
	var text = shipName.get_stylebox("normal")
	var right = text.get_margin(MARGIN_RIGHT) if text != null else 0.0
	var nameRect = shipName.get_global_rect()
	var badgeRect = badge.get_global_rect()
	var placed = is_equal_approx(badgeRect.end.x, nameRect.end.x - right) and abs(badgeRect.get_center().y - nameRect.get_center().y) <= 0.5
	check("at the right end of the entry's name, inside the right margin around its text, centred from top to bottom, at its least size", nameRect.encloses(badgeRect) and placed and badge.rect_size == badge.get_combined_minimum_size(), [badgeRect, nameRect, right])
	var tooltips = e.get_node("PlaySoundsOnTheseButtons")
	check("its tooltip is the game's (the entry's PlaySoundsOnTheseButtons registered it)", tooltips.tooltips.has(badge) and badge.hint_tooltip == tr(dealer._DN_BADGE_TOOLTIP) and tr(dealer._DN_BADGE_TOOLTIP) != dealer._DN_BADGE_TOOLTIP, badge.hint_tooltip)
	# A gamepad shows no hover: the tooltip shows while the entry's name, where the D-pad lands, has the focus.
	shipName.grab_focus()
	var keyFocus = tooltips.tooltipPosition.visible
	shipName.release_focus()
	Settings.controlScheme = Settings.control.gamepad
	shipName.grab_focus()
	var padShown = tooltips.tooltipLabel.text if tooltips.tooltipPosition.visible else "(no tooltip)"
	shipName.release_focus()
	var padHidden = not tooltips.tooltipPosition.visible
	var plain = entryOf(dealer, "T-1")
	var plainTips = plain.get_node("PlaySoundsOnTheseButtons") if plain != null else null
	if plain != null:
		plain.get_node("HBox/ShipName").grab_focus()
	var plainShown = plainTips != null and plainTips.tooltipPosition.visible
	if plain != null:
		plain.get_node("HBox/ShipName").release_focus()
	Settings.controlScheme = Settings.control.keyMouse
	check("gamepad: with keyboard and mouse, focusing the entry's name shows no tooltip", not keyFocus)
	check("gamepad: with a gamepad, it shows the badge's tooltip while the name has the focus", padShown == dealer._DN_BADGE_TOOLTIP or padShown == tr(dealer._DN_BADGE_TOOLTIP), padShown)
	check("gamepad: and hides it when the name loses the focus", padHidden)
	check("gamepad: an entry without a badge shows none", plain != null and not badged(dealer, "T-1") and not plainShown)
	# Closed, a later ship marks it again; the badge stays; opened again, both have one.
	dealer.hide()
	yield(frames(40), "completed")
	yield(hour([offer("TRTL", "T-1"), offer("EIME", "E-2"), offer("TRTL", "S-1"), offer("TRTL", "T-2"), offer("TRTL", "T-3"), offer("TRTL", "T-4")]), "completed")
	check("a later ship of a model switched on marks the entry again", entry(s) == marked(s), entry(s))
	check("ships no longer for sale are forgotten from the ships seen", not "E-1" in settings.known and "E-2" in settings.known, settings.known)
	check("the badge stays through hourly refreshes, and the new ship has none yet", badges(dealer) == ["T-3"], badges(dealer))
	click(s.market, false)
	yield(settle(), "completed")
	check("opened again: the mark is cleared, and both ships have a badge", entry(s) == KEY and badges(dealer) == ["T-3", "T-4"], badges(dealer))
	# After a save and a load (CurrentGame writes the state as JSON and reads it back), a new station has the switches
	# and the ships seen, and no badges.
	dealer.hide()
	yield(frames(40), "completed")
	CurrentGame.state = parse_json(to_json(CurrentGame.state))
	settings.cfg[WATCHED]["TRTL"] = false
	settings.known = []
	yield(freeStation(s), "completed")
	# The ships went with the station's entries, as the game frees its ships for sale on leaving the station
	# (CurrentGame.gd freeShipInstanceCache): the same ships anew, as the next visit makes them.
	CurrentGame.forSale = [offer("TRTL", "T-1"), offer("EIME", "E-2"), offer("TRTL", "S-1"), offer("TRTL", "T-2"), offer("TRTL", "T-3"), offer("TRTL", "T-4")]
	s = station()
	dealer = s.dealer
	check("a new station reads the save game's switches and ships seen", settings.getValue(WATCHED, "TRTL") == true and "T-4" in settings.known and settings.stock.empty(), settings.known)
	yield(settle(), "completed")
	check("the same stock: nothing new, no mark", entry(s) == KEY and settings.stock.size() == CurrentGame.forSale.size(), entry(s))
	click(s.market, false)
	yield(settle(), "completed")
	check("and no badges: they last until the station is left", badges(dealer).empty(), badges(dealer))
	dealer.hide()
	yield(frames(40), "completed")
	yield(freeStation(s), "completed")
	CurrentGame.state.erase("soldShips")

# New and Used, on a station: the stock tells each ship's condition as the Dealer marks it NEW (younger than the mod's
# _DN_GAME_NEW_AGE), and a watched model's ship marks the entry only while its condition is switched on. Switching a
# condition on doesn't mark the ships of it the dealer has already, as switching a model on doesn't.
func conditions():
	CurrentGame.state.ui = {}
	settings.loadFromState()
	var age = newAge()
	CurrentGame.forSale = [agedOffer("TRTL", "N-1", age - 1), agedOffer("TRTL", "U-1", age)]
	var s = station()
	yield(settle(), "completed")
	check("the stock tells a new ship (younger than the age the Dealer marks NEW under) from a used one", stockConditions() == ["N-1:new", "U-1:used"], stockConditions())
	settings.setValue(WATCHED, true, "TRTL")
	settings.setValue(WATCH_USED, false)
	yield(hour([offer("TRTL", "N-1"), agedOffer("TRTL", "U-1", age), agedOffer("TRTL", "U-2", age), offer("TRTL", "N-2")]), "completed")
	check("with Used off, a later new ship of a model switched on marks the entry, and a later used one doesn't", marking() == ["N-2"] and entry(s) == marked(s), [marking(), entry(s)])
	settings.setValue(WATCH_NEW, false)
	check("with New off too, nothing marks it", marking().empty() and entry(s) == KEY, [marking(), entry(s)])
	settings.setValue(WATCH_USED, true)
	check("switching Used on doesn't mark the used ships the dealer has already", marking().empty() and entry(s) == KEY and "U-2" in settings.known, settings.known)
	yield(hour([offer("TRTL", "N-1"), agedOffer("TRTL", "U-1", age), agedOffer("TRTL", "U-2", age), offer("TRTL", "N-2"), agedOffer("TRTL", "U-3", age)]), "completed")
	check("a used ship that comes later marks it", marking() == ["U-3"] and entry(s) == marked(s), marking())
	settings.setValue(WATCH_NEW, true)
	check("switching New on doesn't mark the new ships the dealer has already", marking() == ["U-3"] and "N-2" in settings.known, [marking(), settings.known])
	yield(freeStation(s), "completed")
	CurrentGame.state.ui = {}
	settings.loadFromState()

# The settings screen.
func screen():
	var script = load(SETTINGS_SCRIPT)
	CurrentGame.state.ui = {}
	settings.loadFromState()
	var s = station()
	CurrentGame.forSale = [offer("TRTL", "T-1"), offer("KITSUNE", "K-1")]
	yield(settle(), "completed")
	s.market.disabled = true
	click(s.market, true)
	yield(frames(2), "completed")
	check("Shift+Click on a disabled Dealer entry does nothing", screenOf(s) == null and not s.dealer.visible)
	s.market.disabled = false
	Shipyard.configs.clear()
	CurrentGame.state.erase("transponders")
	load(SHIP_SCRIPT).set_meta("drawn", [])
	var before = shipsMade()
	click(s.market, true)
	yield(frames(5), "completed")
	var screen = screenOf(s)
	check("Shift+Click on the Dealer entry opens the settings screen", screen != null and screen.visible)
	check("and not the Dealer screen", not s.dealer.visible)
	if screen == null:
		yield(freeStation(s), "completed")
		return
	var viewports = 0
	var holder = screen.get_node_or_null("Pictures")
	for child in (holder.get_children() if holder != null else []):
		if child is Viewport:
			viewports += 1
	check("the pictures are drawn all at once, as the Dealer draws its entries': a viewport for each model", viewports == settings.models().size(), viewports)
	var ui = screen.get_script().get_script_constant_map()
	# What other mods store on their own as the station is built (MarketAdvisor's parked tonnes) isn't this screen's.
	check("opening it stores nothing", not CurrentGame.state.ui.has(settings.modId()), CurrentGame.state.ui)
	check("it has the Dealer screen's theme and frame", screen.theme == s.dealer.theme and screen.get_stylebox("panel") == s.dealer.get_stylebox("panel") and screen.theme != null)
	check("and its size and size flags", screen.rect_min_size == s.dealer.rect_min_size and screen.size_flags_horizontal == s.dealer.size_flags_horizontal and screen.size_flags_vertical == s.dealer.size_flags_vertical)
	check("its title is the Dealer entry's", screen.get_node("VB/HeaderWithMoney/MarketLabel").text == KEY)
	var order = []
	for child in screen.get_node("VB").get_children():
		order.append(child.name)
	check("under the header, the description's window, then the groups, then the buttons: no note", order == ["HeaderWithMoney", "WindowMargin", "ScrollContainer", "Buttons"], order)
	# The window copies the Dealer's.
	var margin = screen.get_node("VB/WindowMargin")
	var window = screen.get_node("VB/WindowMargin/Window")
	var inside = screen.get_node("VB/WindowMargin/Window/MarginContainer")
	var textScroll = screen.get_node("VB/WindowMargin/Window/MarginContainer/ScrollContainer")
	var texts = textScroll.get_node("VBoxContainer")
	var gameMargin = s.dealer.get_node(ui.GAME_WINDOW_MARGIN)
	var gameWindow = s.dealer.get_node(ui.GAME_WINDOW)
	var gameInside = s.dealer.get_node(ui.GAME_WINDOW_INSIDE)
	var copied = margin.theme == gameMargin.theme and margin.theme != null and window.get_stylebox("panel") == gameWindow.get_stylebox("panel") and window.rect_min_size == gameWindow.rect_min_size and window.rect_min_size.y > 0
	for side in ["left", "top", "right", "bottom"]:
		copied = copied and margin.get_constant("margin_" + side) == gameMargin.get_constant("margin_" + side) and inside.get_constant("margin_" + side) == gameInside.get_constant("margin_" + side)
	copied = copied and texts.get_constant("separation") == s.dealer.get_node(ui.GAME_WINDOW_TEXTS).get_constant("separation")
	check("the description's window copies the Dealer's: theme, margins around and inside, panel, least height, the texts' spacing", copied)
	check("its texts wrap, in a ScrollContainer with no horizontal scroll", textScroll is ScrollContainer and not textScroll.scroll_horizontal_enabled and texts.get_node("Base").autowrap and texts.get_node("Description").autowrap)
	check("which fills the window at the Dealer's least height", is_equal_approx(window.get_combined_minimum_size().y, window.rect_min_size.y), [window.get_combined_minimum_size().y, window.rect_min_size.y])
	# The groups: first New and Used, under their `group`; then one per series, titled by its base model's name, then
	# the models alone in their series, under Others.
	var others = ui.OTHERS_LABEL
	check("first New and Used, in a group titled by their `group`; then one Tuning group per series, titled by its name, in alphabetical order of the names; the models alone in their series last, under Others", shownGroups(screen) == expectedGroups(GROUPS_EN, others) and keyGroups().size() == 1 and keyGroups()[0][1].size() == 2, shownGroups(screen))
	check("in an Items box in the scroll, as the Tuning screen's", screen.get_node_or_null("VB/ScrollContainer/Items") is VBoxContainer)
	var titled = true
	for g in keyGroups():
		titled = titled and tr(g[0]) != g[0]
		for label in g[1]:
			titled = titled and tr(label) != label
	check("Others, and the title and names of New and Used, are in i18n/en.po", tr(others) != others and titled)
	var rows = shipRows(screen)
	var conditionRows = keyRows(screen)
	var first = conditionRows[0] if conditionRows.size() > 0 else null
	check("the first switch (New's) has the focus", first != null and first.get_node("HBoxContainer/Value").has_focus())
	check("and the list starts at the top, with the first group's title", screen.get_node("VB/ScrollContainer").scroll_vertical == 0, screen.get_node("VB/ScrollContainer").scroll_vertical)
	check("each switch shows its model's setting", rowOf(screen, "TRTL").get_node("HBoxContainer/Value").pressed == false and rowOf(screen, "EIME").get_node("HBoxContainer/Value").pressed == false)
	var conditionsShown = conditionRows.size() == 2
	for row in conditionRows:
		var key = WATCH_NEW if row.tuningItem == script.SETTINGS[WATCH_NEW].label else WATCH_USED
		conditionsShown = conditionsShown and row.get_node("HBoxContainer/Value").pressed == settings.getValue(key)
	check("and New and Used theirs", conditionsShown)
	# Each row dressed as a Dealer entry.
	var entry = load("res://enceladus/SystemBuyUI.tscn").instance()
	var gamePicture = entry.get_node(ui.GAME_ENTRY_PICTURE)
	var gameSprite = entry.get_node(ui.GAME_ENTRY_SPRITE)
	var buyWidth = entry.get_node(ui.GAME_ENTRY_BUY).rect_size.x
	var pictureSize = gamePicture.rect_min_size
	var spriteProps = [gameSprite.position, gameSprite.scale, gameSprite.flip_v]
	entry.free()
	var dressed = rows.size() == settings.models().size()
	var atEnd = dressed
	for row in rows:
		var hbox = row.get_node("HBoxContainer")
		var picture = hbox.get_child(0)
		var sprite = picture.get_node_or_null("Sprite")
		var value = hbox.get_node("Value")
		dressed = dressed and picture.name == "Picture" and picture.rect_min_size == pictureSize and picture.rect_clip_content and sprite is Sprite and [sprite.position, sprite.scale, sprite.flip_v] == spriteProps
		dressed = dressed and not hbox.get_node("Reset").visible and value.rect_min_size.x >= buyWidth and value.hint_tooltip == script.SETTINGS[WATCHED].label
		atEnd = atEnd and is_equal_approx(value.rect_position.x + value.rect_size.x, hbox.rect_size.x) and value.rect_size.x >= buyWidth
	check("each row: the ship's picture first, as a Dealer entry's (size, sprite), no reset, the switch's tooltip the setting's label", dressed and buyWidth > 0, [pictureSize, spriteProps, buyWidth])
	check("the switch at the row's right end, as wide as the entry's Buy button at least", atEnd)
	var lined = conditionRows.size() == 2
	for row in conditionRows:
		var hbox = row.get_node("HBoxContainer")
		var value = hbox.get_node("Value")
		lined = lined and hbox.get_node_or_null("Picture") == null and not hbox.get_node("Reset").visible and value.hint_tooltip == ""
		lined = lined and is_equal_approx(value.rect_position.x + value.rect_size.x, hbox.rect_size.x) and value.rect_size.x >= buyWidth
	check("New's and Used's switches line up with the ships' (no reset, at the row's right end, as wide as the Buy button at least), with no picture and no tooltip", lined)
	check("the switch's tooltip is in i18n/en.po", tr(script.SETTINGS[WATCHED].label) != script.SETTINGS[WATCHED].label)
	# The window: the focused ship's description, as Dealer.gd displayShip shows it.
	var base = texts.get_node("Base")
	var description = texts.get_node("Description")
	var described = true
	for m in ["TRTL-R", "TRTL", "PROSPECTOR", "PROSPECTOR-VP", "EIME"]:
		rowOf(screen, m).get_node("HBoxContainer/Value").grab_focus()
		yield(frames(1), "completed")
		var differs = NAMES[m][1] != "" and NAMES[m][1] != NAMES[m][0]
		described = described and description.text == NAMES[m][0] + ui.DESCRIPTION_SUFFIX and base.visible == differs and (not differs or base.text == NAMES[m][1] + ui.DESCRIPTION_SUFFIX)
	check("focusing a row shows its ship's description, after its series' where that differs", described, [base.text, base.visible, description.text])
	var emptied = true
	for row in conditionRows:
		rowOf(screen, "TRTL-R").get_node("HBoxContainer/Value").grab_focus()
		yield(frames(1), "completed")
		row.get_node("HBoxContainer/Value").grab_focus()
		yield(frames(1), "completed")
		emptied = emptied and description.text == "" and not base.visible
	check("focusing New or Used empties the window: no ship is selected", emptied and conditionRows.size() == 2, [base.text, description.text])
	# A description longer than the window scrolls in it, on the right stick too, and starts at the top for every ship.
	var lines = PoolStringArray()
	for i in range(40):
		lines.append("Line %d" % i)
	var windowHeight = window.rect_size.y
	description.text = lines.join("\n")
	yield(frames(2), "completed")
	check("a long description keeps the window's height and scrolls", is_equal_approx(window.rect_size.y, windowHeight) and textScroll.get_v_scrollbar().max_value > textScroll.rect_size.y, [windowHeight, window.rect_size.y])
	yield(holdAxis(JOY_AXIS_3, 1.0), "completed")
	yield(frames(10), "completed")
	var down = textScroll.scroll_vertical
	yield(holdAxis(JOY_AXIS_3, 0.0), "completed")
	yield(frames(5), "completed")
	var still = textScroll.scroll_vertical
	yield(holdAxis(JOY_AXIS_3, -1.0), "completed")
	yield(frames(60), "completed")
	var up = textScroll.scroll_vertical
	yield(holdAxis(JOY_AXIS_3, 0.0), "completed")
	check("gamepad: the right stick scrolls it down, stops when let go, and scrolls it back up", down > 0 and still == down and up == 0, [down, still, up])
	yield(holdAxis(JOY_AXIS_3, 1.0), "completed")
	yield(frames(10), "completed")
	yield(holdAxis(JOY_AXIS_3, 0.0), "completed")
	var scrolled = textScroll.scroll_vertical
	rowOf(screen, "EIME").get_node("HBoxContainer/Value").grab_focus()
	yield(frames(1), "completed")
	check("another ship's description starts at the top", scrolled > 0 and textScroll.scroll_vertical == 0, [scrolled, textScroll.scroll_vertical])
	conditionRows[0].get_node("HBoxContainer/Value").grab_focus()
	yield(frames(1), "completed")
	# Switching a model on stores it; a ship of it the dealer has now doesn't mark.
	var kitsune = rowOf(screen, "KITSUNE").get_node("HBoxContainer/Value")
	kitsune.pressed = true
	check("switching a model on stores it at once", settings.getValue(WATCHED, "KITSUNE") == true and CurrentGame.state.ui.get(manifestValue("mod_information", "id"), {}).get(WATCHED, {}).get("KITSUNE") == true)
	check("and shows its description", description.text == NAMES["KITSUNE"][0] + ui.DESCRIPTION_SUFFIX)
	check("the ship of it the dealer has doesn't mark the entry", entry(s) == KEY and "K-1" in settings.known)
	first.get_node("HBoxContainer/Value").grab_focus()
	kitsune.grab_focus()
	yield(frames(1), "completed")
	check("focusing it again doesn't switch it back", settings.getValue(WATCHED, "KITSUNE") == true and kitsune.pressed)
	yield(hour([offer("TRTL", "T-1"), offer("KITSUNE", "K-1"), offer("KITSUNE", "K-2")]), "completed")
	check("a later ship of it marks the entry", entry(s) == marked(s), entry(s))
	# Select all and Select none: every switch, New's and Used's too, each as if clicked; the window stays.
	var usedSwitch = conditionRows[1].get_node("HBoxContainer/Value")
	usedSwitch.pressed = false
	check("switching Used off on the screen stores it", settings.getValue(WATCH_USED) == false and CurrentGame.state.ui.get(manifestValue("mod_information", "id"), {}).get(WATCH_USED) == false)
	var selectAll = screen.get_node_or_null("VB/Buttons/SelectAll")
	var selectNone = screen.get_node_or_null("VB/Buttons/SelectNone")
	check("under the groups, Select all and Select none, their texts in i18n/en.po", selectAll is Button and selectNone is Button and selectAll.text == ui.SELECT_ALL and selectNone.text == ui.SELECT_NONE and tr(ui.SELECT_ALL) != ui.SELECT_ALL and tr(ui.SELECT_NONE) != ui.SELECT_NONE)
	if not selectAll is Button or not selectNone is Button:
		yield(freeStation(s), "completed")
		return
	rowOf(screen, "EIME").get_node("HBoxContainer/Value").grab_focus()
	yield(frames(1), "completed")
	var shown = description.text
	var marks = marking()
	selectAll.emit_signal("pressed")
	var allOn = settings.getValue(WATCH_NEW) == true and settings.getValue(WATCH_USED) == true
	for m in settings.models():
		allOn = allOn and settings.getValue(WATCHED, m) == true
	for row in shipRows(screen) + conditionRows:
		allOn = allOn and row.get_node("HBoxContainer/Value").pressed and row.tune.current == true
	check("Select all switches every switch on, New's and Used's too, on the screen and in the settings", allOn, settings.cfg)
	check("the ships the dealer has already don't mark the entry", marking() == marks and "T-1" in settings.known, [marking(), marks])
	check("and the window stays as it was", description.text == shown and shown != "", [description.text, shown])
	selectNone.emit_signal("pressed")
	var allOff = settings.getValue(WATCH_NEW) == false and settings.getValue(WATCH_USED) == false
	for m in settings.models():
		allOff = allOff and settings.getValue(WATCHED, m) == false
	for row in shipRows(screen) + conditionRows:
		allOff = allOff and not row.get_node("HBoxContainer/Value").pressed and row.tune.current == false
	var saved = CurrentGame.state.ui.get(manifestValue("mod_information", "id"), {})
	check("Select none switches every switch off, on the screen, in the settings and in the save game", allOff and saved.get(WATCH_NEW) == false and saved.get(WATCH_USED) == false and saved.get(WATCHED, {}).get("KITSUNE") == false, saved)
	check("which unmarks the entry, and leaves the window as it was", entry(s) == KEY and description.text == shown, [entry(s), description.text])
	# The pictures: one ship of each model, each in a Dealer entry's viewport of its own, nothing written to the save
	# game; made from the dealer's config, with every hardpoint emptied before it enters the tree.
	var waited = yield(_waitForPictures(screen), "completed")
	var drawn = []
	for config in Shipyard.configs:
		drawn.append(config.model)
	check("one ship of each model is made to draw, in the screen's order, from the dealer's config", drawn == _screenModels(screen) and _asSold(Shipyard.configs), drawn)
	var clean = true
	for config in Shipyard.configs:
		clean = clean and config.get("transponder") == settings.modId() and config.get("shipName") == settings.modName() and config.get("madeIn") == CurrentGame.getInGameTimestamp() and config.get("faction") == ui.GAME_DEALER_FACTION
	check("with a transponder, a name and a making time, so the game writes nothing to the save game", clean and not CurrentGame.state.has("transponders"), Shipyard.configs)
	var parents = {}
	for ship in _drawn():
		parents[ship.parent] = true
	check("each ship in a viewport of its own", _drawn().size() == drawn.size() and parents.size() == drawn.size(), _drawn().size())
	for m in PICTURED:
		var config = _drawnConfig(m)
		check("%s enters the tree with every hardpoint empty, its scene's nodes' and placeholders' too, the rest as the dealer sells it (see PICTURED)" % m, same(config, PICTURED[m]), config)
	check("every row shows its picture", _allPictures(screen), waited)
	check("the ships drawn are gone once the pictures are taken", screen.get_node_or_null("Pictures") == null or screen.get_node("Pictures").is_queued_for_deletion())
	check("only the ships drawn and those read for names were made", shipsMade() - before == settings.models().size(), shipsMade() - before)
	# Closing, as the game's screens close.
	yield(tap(escKey()), "completed")
	yield(frames(40), "completed")
	check("Esc closes it after the game's fade", not screen.visible)
	check("the focus goes back to the Dealer entry", s.market.has_focus())
	# Opened in another language, the groups follow its names; the pictures are kept.
	TranslationServer.set_locale("de")
	Shipyard.configs.clear()
	click(s.market, true)
	yield(frames(5), "completed")
	check("opened in another language, the groups and rows follow its names", shownGroups(screen) == expectedGroups(GROUPS_DE, others) and GROUPS_DE != GROUPS_EN, shownGroups(screen))
	check("the pictures are kept: no ship is made again", Shipyard.configs.empty() and _allPictures(screen), Shipyard.configs.size())
	TranslationServer.set_locale("en")
	s.logs.grab_focus()
	yield(frames(40), "completed")
	check("focusing another menu entry hides it, as it hides the game's screens", not screen.visible)
	# With a gamepad: the Shift badge reads the gamepad twin while the game is played with one, and PAD_BUTTON pressed on
	# the highlighted entry while PAD_MODIFIER is held opens the settings, as Shift+Click does (Badge.gd).
	var shiftBadge = s.menu._dnShiftBadge
	var padModifier = shiftBadge.PAD_MODIFIER
	var padButton = shiftBadge.PAD_BUTTON
	var keyText = OS.get_scancode_string(KEY_SHIFT)
	var keyRead = shiftBadge._label.text
	Settings.controlScheme = Settings.control.gamepad
	var padRead = shiftBadge._label.text
	var padTip = shiftBadge.hint_tooltip
	Settings.controlScheme = Settings.control.keyMouse
	var keyTip = shiftBadge.hint_tooltip
	check("gamepad: the Shift badge reads Shift with keyboard and mouse, the gamepad twin with a gamepad, and Shift again", keyRead == keyText and padRead == shiftBadge.PAD_TEXT and shiftBadge._label.text == keyText, [keyRead, padRead, shiftBadge._label.text])
	var padExpected = tr(s.menu._DN_SETTINGS_TOOLTIP_PAD) % [shiftBadge.PAD_BUTTON_NAME, shiftBadge.PAD_MODIFIER_NAME, manifestValue("mod_information", "name")]
	check("gamepad: its tooltip tells about the gamepad twin with a gamepad, and about Shift+Click again with keyboard and mouse", padTip == padExpected and keyTip == settingsTip(s) and tr(s.menu._DN_SETTINGS_TOOLTIP_PAD) != s.menu._DN_SETTINGS_TOOLTIP_PAD, [padTip, keyTip])
	# A gamepad shows no hover: with one, the badge's tooltip shows while the entry, where the D-pad lands, has the focus.
	shiftBadgeTipChecks("tooltip", s.market, s.owned, s.menu.get_node("PlaySoundsOnTheseButtons"), settingsTip(s), padExpected)
	Settings.controlScheme = Settings.control.gamepad
	s.market.grab_focus()
	yield(tapJoy(padButton), "completed")
	yield(frames(5), "completed")
	check("gamepad: PAD_BUTTON alone on the highlighted entry does nothing", not screen.visible and not s.dealer.visible)
	yield(holdJoy(padModifier, true), "completed")
	s.market.disabled = true
	yield(tapJoy(padButton), "completed")
	yield(frames(5), "completed")
	check("gamepad: PAD_MODIFIER+PAD_BUTTON on a disabled entry does nothing", not screen.visible and not s.dealer.visible)
	s.market.disabled = false
	s.logs.grab_focus()
	yield(tapJoy(padButton), "completed")
	yield(frames(5), "completed")
	check("gamepad: PAD_MODIFIER+PAD_BUTTON with another entry highlighted doesn't open these settings", not screen.visible and not s.dealer.visible)
	s.market.grab_focus()
	yield(tapJoy(padButton), "completed")
	yield(frames(5), "completed")
	check("gamepad: PAD_MODIFIER+PAD_BUTTON on the highlighted Dealer entry opens the settings, not the Dealer screen", screen.visible and not s.dealer.visible)
	yield(holdJoy(padModifier, false), "completed")
	yield(tap(escKey()), "completed")
	yield(frames(40), "completed")
	check("gamepad: closing them highlights the entry again", not screen.visible and s.market.has_focus())
	Settings.controlScheme = Settings.control.keyMouse
	click(s.market, false)
	yield(settle(), "completed")
	check("a plain click still opens the Dealer screen, clearing the mark", s.dealer.visible and not screen.visible and entry(s) == KEY)
	s.dealer.hide()
	yield(frames(40), "completed")
	yield(freeStation(s), "completed")
	s = station(false)
	yield(frames(2), "completed")
	check("without a Dealer screen there is no tooltip", s.market.hint_tooltip == "", s.market.hint_tooltip)
	click(s.market, true)
	yield(frames(2), "completed")
	check("and Shift+Click opens no settings", screenOf(s) == null)
	yield(freeStation(s), "completed")

func _screenModels(screen) -> Array:
	var out = []
	for row in shipRows(screen):
		for m in NAMES:
			if NAMES[m][0] == row.tuningItem:
				out.append(m)
	return out

# Waits until every row shows its picture, or for 600 frames; the frames waited. The viewport draws only when told to:
# the harness runs without the render loop.
func _waitForPictures(screen):
	yield(frames(1), "completed")
	var waited = 0
	while waited < 600 and not _allPictures(screen):
		VisualServer.force_draw(false)
		yield(frames(5), "completed")
		waited += 5
	return waited

# The ships that entered the tree since `drawn` was cleared (harness/dealer_ship.gd): model, config, parent.
func _drawn() -> Array:
	var script = load(SHIP_SCRIPT)
	return script.get_meta("drawn") if script.has_meta("drawn") else []

# The config the ship of `model` entered the tree with, {} if none did.
func _drawnConfig(model) -> Dictionary:
	for ship in _drawn():
		if ship.model == model:
			return ship.config
	return {}

# Whether each config is its model's default config, as the dealer sells it.
func _asSold(configs: Array) -> bool:
	for config in configs:
		if not same(config.config, Shipyard.getDefaultConfigByName(config.model).config):
			return false
	return not configs.empty()

func _allPictures(screen) -> bool:
	var rows = shipRows(screen)
	if rows.empty():
		return false
	for row in rows:
		var sprite = row.get_node_or_null("HBoxContainer/Picture/Sprite")
		if sprite == null or not sprite.texture is ImageTexture:
			return false
	return true

# With CrewCheapHireNotifier, DiveSkipTransit, MarketAdvisor and ServiceNotifier loaded too: five extensions of
# EnceladusMenu.gd, each opening its own screen (MarketAdvisor's from the Mineral Market's Trade button), which hides
# the others, and keeping its own tooltip. Theirs are as wide as the Tuning stub, the Mineral Market or the Services
# screen, which leave the menu free to click, so they are opened first.
# ShipSortByTypeAndPrice and ShipHighlightTypeAndPrice, where loaded: scene-tree observers of the Dealer's and Fleet's
# entries (enceladus/SystemBuyUI.gd), with or without DealerNotifier. The sort: the Dealer's offers by their type as
# shown, then by price; the highlight the Dealer put on its first entry moved to the new first one; Fleet's entries left
# in the game's order. The highlight: on every entry of both screens, the type in its colour and in a bold copy of the
# game's font, one copy for every entry (also after the Dealer adds its entries again), the game's font untouched; the
# registration and year dimmed; the name and price as they were; the picture behind the row transparent. Each waits its
# mod's SETTLE_TIME after the entries come.
func shipLists():
	var sorting = hasMod("ShipSortByTypeAndPrice")
	var highlighting = hasMod("ShipHighlightTypeAndPrice")
	yield(frames(1), "completed")
	if not sorting and not highlighting:
		return
	var wait = 0.0
	for modName in ["ShipSortByTypeAndPrice", "ShipHighlightTypeAndPrice"]:
		if hasMod(modName):
			wait = max(wait, load("res://%s/Code.gd" % modName).get_script_constant_map().SETTLE_TIME)
	TranslationServer.set_locale("en")
	var s = station()
	var dealer = s.dealer
	# By type as shown in English: Fox (KITSUNE), Model E (EIME), Tortoise (TRTL); in each, the cheapest first.
	CurrentGame.forSale = [pricedOffer("TRTL", "L-1", 3000000), pricedOffer("EIME", "L-2", 2000000), pricedOffer("TRTL", "L-3", 1000000), pricedOffer("KITSUNE", "L-4", 5000000), pricedOffer("EIME", "L-5", 1500000)]
	var sorted = ["L-4", "L-5", "L-2", "L-3", "L-1"]
	CurrentGame.ownedShips = [pricedOffer("TRTL", "M-1", 4000000), pricedOffer("KITSUNE", "M-2", 1000000)]
	yield(settle(), "completed")
	click(s.market, false)
	yield(settle(), "completed")
	yield(get_tree().create_timer(wait + 0.1), "timeout")
	var order = []
	for e in offers(dealer):
		order.append(e.ship.transponder)
	if sorting:
		check("ShipSortByTypeAndPrice: the Dealer's offers by type as shown, then by price", order == sorted, order)
		var first = offers(dealer)[0] if offers(dealer).size() > 0 else null
		check("ShipSortByTypeAndPrice: the highlight the Dealer put on its first entry moves to the new first one", first != null and first.get_node("HBox/ShipName").has_focus(), dealer.get_focus_owner())
	# A new hour: the Dealer adds the same entries again.
	yield(hour(CurrentGame.forSale.duplicate()), "completed")
	yield(get_tree().create_timer(wait + 0.1), "timeout")
	var dealerEntries = offers(dealer)
	dealer.hide()
	yield(frames(40), "completed")
	s.fleet.addShips()
	yield(settle(), "completed")
	click(s.owned, false)
	yield(settle(), "completed")
	yield(get_tree().create_timer(wait + 0.1), "timeout")
	var fleetEntries = []
	var fleetOrder = []
	for e in s.fleet.items.get_children():
		if "ship" in e and not e.is_queued_for_deletion() and e.owned:
			fleetEntries.append(e)
			fleetOrder.append(e.ship.transponder)
	if sorting:
		check("ShipSortByTypeAndPrice: Fleet's entries stay in the game's order", fleetOrder == ["M-1", "M-2"], fleetOrder)
	if highlighting:
		var c = load("res://ShipHighlightTypeAndPrice/Code.gd").get_script_constant_map()
		# The font the type's Label has from the game's theme.
		var gameEntry = load("res://enceladus/SystemBuyUI.tscn").instance()
		var gameTheme = gameEntry.get_node("HBox/V").theme
		var plainFont = gameTheme.get_font("font", "Label") if gameTheme != null else null
		gameEntry.free()
		var painted = dealerEntries.size() == sorted.size() and fleetEntries.size() == 2
		var bold = painted
		var fonts = []
		for e in dealerEntries + fleetEntries:
			painted = painted and e.shipLabel.get_color("font_color") == c.TYPE_COLOR and e.transponder.get_color("font_color") == c.DIM_COLOR and e.makeYearLabel.get_color("font_color") == c.DIM_COLOR
			painted = painted and not e.stickerPriceLabel.has_color_override("font_color") and not e.get_node("HBox/ShipName").has_color_override("font_color") and e.background.self_modulate.a == 0.0
			var font = e.shipLabel.get_font("font")
			var outline = c.TYPE_COLOR
			outline.a = c.BOLD_OUTLINE_ALPHA
			bold = bold and e.shipLabel.has_font_override("font") and font is DynamicFont and font.outline_size == c.BOLD_OUTLINE_SIZE and font.outline_color == outline
			if not font in fonts:
				fonts.append(font)
		check("ShipHighlightTypeAndPrice: on every entry of the Dealer and Fleet, the type in its colour, the registration and year dimmed, the name and price as they were, the picture behind transparent", painted, [dealerEntries.size(), fleetEntries.size()])
		check("ShipHighlightTypeAndPrice: the type in a bold copy of the game's font, one copy for every entry, also after the Dealer adds them again", bold and fonts.size() == 1, fonts)
		# The game's font as its file has it, loaded again without the cache.
		var fileFont = ResourceLoader.load(plainFont.resource_path, "", true) if plainFont is DynamicFont else null
		var untouched = fileFont is DynamicFont and not plainFont in fonts and plainFont.outline_size == fileFont.outline_size and plainFont.outline_color == fileFont.outline_color
		check("ShipHighlightTypeAndPrice: the game's font is untouched", untouched, plainFont)
	s.fleet.hide()
	CurrentGame.ownedShips = []
	CurrentGame.forSale = []
	yield(freeStation(s), "completed")

func together():
	var others = []
	if hasMod("CrewCheapHireNotifier"):
		others.append(["crew", "CrewCheapHireNotifierSettings", "CrewCheapHireNotifier"])
	if hasMod("DiveSkipTransit"):
		others.append(["dive", "DiveSkipTransitSettings", "DiveSkipTransit"])
	if hasMod("MarketAdvisor"):
		others.append(["minerals", "MarketAdvisorSettings", "MarketAdvisor"])
	if hasMod("ServiceNotifier"):
		others.append(["services", "ServiceNotifierSettings", "ServiceNotifier"])
	yield(frames(1), "completed")
	if others.empty():
		return
	var s = station()
	yield(settle(), "completed")
	var tips = true
	for other in others:
		var button = s[other[0]]
		# MarketAdvisor's settings open from its Trade button, at the bottom of the Mineral Market its entry opens; the
		# entry itself has no badge.
		if other[2] == "MarketAdvisor":
			check("with MarketAdvisor: the Mineral Market entry has no Shift badge", shiftBadge(button) == null)
			click(button, false)
			yield(frames(40), "completed")
			button = s.screens.get_node("MineralMarket")._maButton
		click(button, true)
		yield(frames(40), "completed")
		var theirs = s.screens.get_node_or_null(other[1])
		var opened = theirs != null and theirs.visible
		click(s.market, true)
		yield(frames(40), "completed")
		var mine = screenOf(s)
		check("with %s: Shift+Click on its entry (MarketAdvisor: on its Trade button) opens its settings, then Shift+Click on Dealer opens these and hides its" % other[2], opened and mine != null and mine.visible and not theirs.visible)
		tips = tips and badgeTip(button).find(other[2]) >= 0
		yield(tap(escKey()), "completed")
		yield(frames(40), "completed")
	check("every entry's Shift badge keeps its own tooltip", tips and badgeTip(s.market).find(settings.modName()) >= 0, badgeTip(s.market))
	yield(freeStation(s), "completed")
