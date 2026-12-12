extends "res://harness/suite.gd"

# CrewCheapHireNotifier: the station menu's Crew entry (the `Crew` Button of the game's enceladus/EnceladusMenu.tscn,
# with no script and the translation key ENCELADUS_CREW as its text) shows the mod's alert text while someone for
# hire earns at most the higher of the salary threshold and the salary of the best-paid hired member with the same job
# changed by the salary tolerance, which never touches the threshold; in a job whose hired crew has reached its crew
# limit, only while they earn less than that best-paid member. Those are settings (the mod's Settings.gd): their
# defaults, ranges and steps are read from its SETTINGS, the jobs from CurrentGame.occupations, and every salary and
# slider value is built from them, so any value of them passes. The mod's texts are its i18n/en.po, and every expected
# text is built with tr() from the mod's keys, so any wording passes. The hire list, the crew and the save game's UI
# store are the CurrentGame stub's. The control checks run on the game's own script: with the mod loaded, that is the
# base of the extension.
#
# The Hire screen: the Crew screen's Hire tab built as enceladus/Crew.tscn nests it, around the game's HireableCrew.gd,
# whose entries are the game's CrewBio.gd in a stub of its scene (run.ps1). Everyone the same rule counts gets a badge
# above the values of their details, with the limit for their job (or, in a full job, the best-paid salary) in the
# game's tooltip (the entry's PlaySoundsOnTheseButtons), which a mouse moved through the scene tree's input shows. The
# tab's theme has a Button font color and a flat frame with an overbright border, as the game's has, for the badge to
# be built from.
#
# The settings screen opens on Shift+Click in a station tree built as enceladus/Enceladus.tscn nests it: the menu, and
# the right-hand screens' container (the game's HidingMarginContainer.gd) with stubs of the Crew and Tuning screens.
# Clicks go through the scene tree's input, as the game's do.

const KEY = "ENCELADUS_CREW"
const LOGS_KEY = "ENCELADUS_LOGS"
const PILOT = "CREW_OCCUPATION_PILOT"
const MECHANIC = "CREW_OCCUPATION_MECHANIC"
const TEXT_EN = "Crew"
const TEXT_DE = "Besatzung"
const PILOT_EN = "Pilot"
const PILOT_DE = "Pilotin"
const GEOLOGIST = "CREW_OCCUPATION_GEOLOGIST"
const ASTROGATOR = "CREW_OCCUPATION_ASTROGATOR"
const PASSENGER = "CREW_OCCUPATION_PASSENGER"

# The Crew screen's tabs (enceladus/Crew.tscn), named by their titles' keys, with test titles in the two languages.
const YOUR_CREW_TAB = "ENCELADUS_CREW_CURRENT"
const HIRE_TAB = "ENCELADUS_CREW_HIRE"
const TABS_EN = {YOUR_CREW_TAB: "Your Crew", HIRE_TAB: "Hire"}
const TABS_DE = {YOUR_CREW_TAB: "Deine Crew", HIRE_TAB: "Anheuern"}

# The jobs' names in the two test languages, in a different alphabetical order in each, and neither the game's
# (CurrentGame.occupations); the German one isn't the keys' either. One English name is lowercase: sorted by case
# (uppercase first), it would come last.
const JOBS_EN = {PILOT: PILOT_EN, MECHANIC: "Mechanic", GEOLOGIST: "Geologist", ASTROGATOR: "astrogator"}
const JOBS_DE = {PILOT: PILOT_DE, MECHANIC: "Technikerin", GEOLOGIST: "Geologin", ASTROGATOR: "Navigatorin"}

# A German text for the mod's settings tooltip, which its en.po has only in English.
const SETTINGS_TOOLTIP_DE = "Mit %s klicken: Einstellungen von %s"

# The Hire screen theme's Button font color and frame border.
const HIRE_FONT_COLOR = Color(0.8, 0.7, 0.6, 1.0)
const HIRE_FRAME_BORDER = Color(2, 2, 2, 1)

const SETTINGS_SCRIPT = "res://CrewCheapHireNotifier/Settings.gd"

# The scripts the mod extends: once installed, its extensions load by these paths (take_over_path), and loading them by
# their own path would parse them again on top of themselves.
const MENU_SCRIPT = "res://enceladus/EnceladusMenu.gd"
const HIRE_TAB_SCRIPT = "res://enceladus/HireableCrew.gd"
const CREW_TAB_SCRIPT = "res://enceladus/CurrentCrewManagement.gd"
const UI_SCRIPT = "res://CrewCheapHireNotifier/SettingsUI.gd"
const MANIFEST = "res://CrewCheapHireNotifier/Mod.manifest"
const TOLERANCE = "salaryTolerance"
const CREW_LIMIT = "crewLimit"

var tol = 0.0 # the salary tolerance's default
var changes = 0 # settingsChanged signals counted

func _countChange():
	changes += 1

# A best-paid salary changed by the tolerance's default, worked out as the mod does, so a salary right at it compares
# equal.
func capped(salary):
	return salary * (1.0 + tol)

# The menu as enceladus/EnceladusMenu.tscn nests it (two of its ten Buttons), added in one go, as instance() does,
# so the buttons are ready before the menu.
func make(script = null, withCrew = true):
	var menu = VBoxContainer.new()
	menu.name = "Options"
	menu.set_script(script if script != null else load("res://enceladus/EnceladusMenu.gd"))
	if withCrew:
		var crew = Button.new(); crew.name = "Crew"; crew.text = KEY
		menu.add_child(crew)
	var logs = Button.new(); logs.name = "Logs"; logs.text = LOGS_KEY
	menu.add_child(logs)
	add_child(menu)
	return menu

# A hire list member as CurrentGame.randomizeAvailableCrewMember makes one: the Hire screen names its entry after the
# first two `details`.
func member(fullName, occupation, salary):
	var names = fullName.split(" ", true, 1)
	var details = [names[0], names[1] if names.size() > 1 else "", 0]
	return {"fullName": fullName, "details": details, "occupation": occupation, "salary": salary, "talent": 0.5, "experience": 0.5}

func setCrew(forHire, hired):
	CurrentGame.availableCrew = forHire
	CurrentGame.state.crew = {}
	for m in hired:
		CurrentGame.state.crew[m.fullName] = m

# A new day: a new hire list, as CurrentGame.advanceTimeBySeconds announces it.
func day(forHire, hired = []):
	setCrew(forHire, hired)
	CurrentGame.emit_signal("dayPassed")

func entry(menu) -> String:
	return menu.get_node("Crew").text

func addTranslation(locale, text, jobs):
	var t = Translation.new()
	t.locale = locale
	t.add_message(KEY, text)
	for job in jobs:
		t.add_message(job, jobs[job])
	TranslationServer.add_translation(t)

# The Crew screen's Hire tab as enceladus/Crew.tscn nests it: the HireableCrew MarginContainer (`script`, or what
# loading the game's script gives), its Scroll with the Items list the entries go in, and its visibility_changed wired
# as the scene wires it. Added hidden: showing it fills the list, as opening the tab does. It fills the viewport, so
# its scroll area shows the entries and the mouse reaches them.
func hireTab(script = null):
	var tab = MarginContainer.new()
	tab.name = "HireableCrew"
	tab.visible = false
	tab.rect_size = get_viewport().size
	var theme = Theme.new()
	theme.set_color("font_color", "Button", HIRE_FONT_COLOR)
	var frame = StyleBoxFlat.new()
	frame.bg_color = Color(0, 0, 0, 0.9)
	frame.border_color = HIRE_FRAME_BORDER
	frame.set_border_width_all(1)
	frame.corner_radius_top_left = 20
	frame.corner_radius_bottom_right = 20
	frame.content_margin_left = 16
	frame.content_margin_right = 16
	theme.set_stylebox("normal", "Button", frame)
	tab.theme = theme
	tab.set_script(script if script != null else load("res://enceladus/HireableCrew.gd"))
	tab.hireableCrewContainterPath = NodePath("Scroll/Items")
	tab.crewDisplayResource = load("res://enceladus/CrewBio.tscn")
	var scroll = ScrollContainer.new(); scroll.name = "Scroll"
	tab.add_child(scroll)
	var items = VBoxContainer.new(); items.name = "Items"
	scroll.add_child(items)
	tab.connect("visibility_changed", tab, "_on_HireableCrew_visibility_changed")
	add_child(tab)
	return tab

# The entry of a hire list member, as HireableCrew.gd names it.
func hireEntry(tab, m):
	var fullName = "%s %s" % [m.details[0], m.details[1]]
	for e in tab.hireableCrew.get_children():
		if "fullName" in e and e.fullName == fullName and not e.is_queued_for_deletion():
			return e
	return null

# The entry's badge, by the mod's node name, on the top value of the details grid (the game's fullNameNode).
func badgeOf(tab, e):
	return e.fullNameNode.get_node_or_null(tab._CHEAP_HIRE_BADGE) if e != null else null

# A visible badge, with the limit for `job` as the tooltip the game shows for it.
func badged(tab, e, job, limit) -> bool:
	return badgedWith(tab, e, limitTip(tab, job, limit))

# A visible badge, reading badgeText(), with `text` as the first line of the tooltip the game shows for it, and
# hiredLine() as its second.
func badgedWith(tab, e, text) -> bool:
	var badge = badgeOf(tab, e)
	return badge != null and badge.visible and letters(tab, e) == badgeText(tab, e) and shownTip(tab, e) == text + "\n" + hiredLine(tab, e)

# How many of my crew have `job`: counted here, everyone in CurrentGame.state.crew.
func hiredCount(job) -> int:
	var count = 0
	for memberName in CurrentGame.state.crew:
		if CurrentGame.state.crew[memberName].occupation == job:
			count += 1
	return count

# The colour a crew limit row's value should have for `job` at `limit`: the crew screens' (the game's CrewBio.gd)
# worse-stat colour with more of the job hired than the limit, their better-stat colour with as many, white with fewer.
func limitColor(job, limit) -> Color:
	var crewEntry = load("res://enceladus/CrewBio.gd").new()
	var color = Color(1, 1, 1)
	if hiredCount(job) > limit:
		color = crewEntry.colorWorse
	elif hiredCount(job) == limit:
		color = crewEntry.colorBetter
	crewEntry.free()
	return color

# How many of my crew have the entry's job (hiredCount), and its crew limit (the stored setting).
func jobCounts(e) -> Array:
	return [hiredCount(e.occupation), load(SETTINGS_SCRIPT).shared().getValue(CREW_LIMIT, e.occupation)]

# The tooltip's second line for the entry's job: jobCounts(), as how many hired out of the crew limit.
func hiredLine(tab, e) -> String:
	return tr(tab._CHEAP_HIRE_HIRED_TOOLTIP) % jobCounts(e)

# The text the entry's badge should read: the capitals of the mod's name, then jobCounts().
func badgeText(tab, e) -> String:
	return tr(tab._CHEAP_HIRE_BADGE_TEXT) % ([initials()] + jobCounts(e))

# The capitals of the mod's name in its manifest.
func initials() -> String:
	var text = ""
	for c in manifestValue("mod_information", "name"):
		if c != c.to_lower():
			text += c
	return text

# The text the entry's badge reads.
func letters(tab, e) -> String:
	var badge = badgeOf(tab, e)
	var label = badge.get_child(0) if badge != null and badge.get_child_count() > 0 else null
	return label.text if label is Label else "(no label)"

# The mouse moved to `at` through the scene tree's input, as the player moves it. Controls get the mouse's enter and
# exit only once the window has had the mouse enter it (Godot 3.6, found in the harness), which the OS reports with
# NOTIFICATION_WM_MOUSE_ENTER and a window-less run never does: the Hire screen's checks send it first.
func moveMouse(at):
	var event = InputEventMouseMotion.new()
	event.position = at
	event.global_position = at
	get_tree().input_event(event)

# The tooltip the game shows for the entry's badge: the mouse onto the badge's center, the text of the entry's
# PlaySoundsOnTheseButtons tooltip while it is shown, then the mouse off the screen, which hides it.
func shownTip(tab, e) -> String:
	var badge = badgeOf(tab, e)
	if badge == null or not badge.visible:
		return "(no badge)"
	var tooltips = e.get_node("PlaySoundsOnTheseButtons")
	moveMouse(badge.rect_global_position + badge.rect_size / 2)
	var text = tooltips.tooltipLabel.text if tooltips.tooltipPosition.visible else "(no tooltip)"
	moveMouse(Vector2(-10, -10))
	return text

# The badge where the mod puts it: above the entry's values (the game's fullNameNode), right-aligned with them, one
# grid row gap above the details, at its minimum size.
func placed(badge, e) -> bool:
	var values = e.fullNameNode
	var grid = values.get_parent()
	var bottom = badge.rect_global_position.y + badge.rect_size.y
	var right = badge.rect_global_position.x + badge.rect_size.x
	var valuesRight = values.rect_global_position.x + values.rect_size.x
	return is_equal_approx(right, valuesRight) and badge.rect_global_position.x >= values.rect_global_position.x and is_equal_approx(bottom, grid.rect_global_position.y - grid.get_constant("vseparation")) and badge.rect_size == badge.get_combined_minimum_size()

func placement(badge, e) -> String:
	return "%s %s (least %s), values at %s %s" % [badge.rect_global_position, badge.rect_size, badge.get_combined_minimum_size(), e.fullNameNode.rect_global_position, e.fullNameNode.rect_size]

# the Your Crew tab as enceladus/Crew.tscn nests it: the CurrentCrewManagement MarginContainer, the crew stats'
# grid its script reads, and the list the entries go in, with the Hire tab's theme. Its script is the game's, with
# the mod's extension, under a subclass whose fillStats does nothing: the CurrentGame stub derives none of the stats
# it shows. Its entries are the Hire entry stub with the Active switch a hired entry has (CrewBioHired.tscn).
func yourCrewTab():
	var tab = MarginContainer.new()
	tab.name = "CurrentCrewManagement"
	tab.visible = false
	tab.rect_size = get_viewport().size
	var theme = Theme.new()
	theme.set_color("font_color", "Button", HIRE_FONT_COLOR)
	var frame = StyleBoxFlat.new()
	frame.bg_color = Color(0, 0, 0, 0.9)
	frame.border_color = HIRE_FRAME_BORDER
	frame.set_border_width_all(1)
	frame.content_margin_left = 16
	frame.content_margin_right = 16
	theme.set_stylebox("normal", "Button", frame)
	tab.theme = theme
	var vbox = VBoxContainer.new(); vbox.name = "VBoxContainer"
	tab.add_child(vbox)
	var margin = MarginContainer.new(); margin.name = "MarginContainer"
	vbox.add_child(margin)
	var grid = GridContainer.new(); grid.name = "GridContainer"
	margin.add_child(grid)
	for pair in [["Active", "ActiveValue"], ["Salary", "SalaryValue"], ["Adrenaline", "PilotAdrenalineValue"], ["Anticipation", "PilotAnticipationValue"], ["Fix", "MechanicFixValue"], ["JuryRig", "MechanicJuryRigValue"], ["Prediction", "GeologistPredictionValue"], ["GeologistRange", "GeologistRangeValue"], ["AstrogatorRange", "AstrogatorRangeValue"], ["AstrogatorTime", "AstrogatorTimeValue"]]:
		var box = HBoxContainer.new(); box.name = pair[0]
		grid.add_child(box)
		var value = Label.new(); value.name = pair[1]; value.text = "%s"
		box.add_child(value)
	var scroll = ScrollContainer.new(); scroll.name = "Scroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)
	var items = VBoxContainer.new(); items.name = "Items"
	items.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(items)
	var script = GDScript.new()
	script.source_code = "extends \"res://enceladus/CurrentCrewManagement.gd\"\n\nfunc fillStats():\n\tpass\n"
	script.reload()
	tab.set_script(script)
	tab.crewPath = NodePath("VBoxContainer/Scroll/Items")
	var entry = load("res://enceladus/CrewBio.tscn").instance()
	entry.showStats = false # the stats compare a job's, which a passenger hasn't (CrewBioPassenger.tscn shows none)
	var buttons = HBoxContainer.new(); buttons.name = "HBoxContainer2"
	entry.get_node("Margin/HBoxContainer/VBoxContainer").add_child(buttons)
	buttons.owner = entry
	var active = CheckButton.new(); active.name = "Active"
	buttons.add_child(active)
	active.owner = entry
	var hired = PackedScene.new()
	hired.pack(entry)
	entry.free()
	tab.crewDisplayResource = hired
	tab.passengerDisplayResource = hired
	tab.connect("visibility_changed", tab, "_on_CurrentCrewManagement_visibility_changed")
	add_child(tab)
	return tab

# A Your Crew entry, by its crew member's full name.
func crewEntry(tab, m):
	for e in tab.crewNode.get_children():
		if e.fullName == m.fullName and not e.is_queued_for_deletion():
			return e
	return null

# The entry's mentor badge, by the mod's node name, on its Education value.
func mentorBadge(tab, e):
	return e.educationNode.get_node_or_null(tab._CHEAP_HIRE_MENTOR_BADGE) if e != null else null

# The key a visible mentor badge reads, or "" for no badge or a hidden one.
func mentorKey(tab, m) -> String:
	var badge = mentorBadge(tab, crewEntry(tab, m))
	return badge.get_child(0).text if badge != null and badge.visible else ""

# The entry's excess badge, by the mod's node name, on its salary value.
func excessBadge(tab, e):
	return e.salaryNode.get_node_or_null(tab._CHEAP_HIRE_EXCESS_BADGE) if e != null else null

# The key a visible excess badge reads, or "" for no badge or a hidden one.
func excessKey(tab, m) -> String:
	var badge = excessBadge(tab, crewEntry(tab, m))
	return badge.get_child(0).text if badge != null and badge.visible else ""

# The crew members of `members` with a visible excess badge.
func excessShown(tab, members) -> Array:
	var out = []
	for m in members:
		if excessKey(tab, m) != "":
			out.append(m.fullName)
	return out

# A badge where the mod puts it: in a value's row (`label`), centred on it, its right edge one grid column gap left of
# the value's text (right-aligned), at its minimum size.
func placedLeftOf(badge, label) -> bool:
	var font = label.get_font("font")
	var textLeft = label.rect_global_position.x + label.rect_size.x - font.get_string_size(tr(label.text)).x
	var right = badge.rect_global_position.x + badge.rect_size.x
	var middle = badge.rect_global_position.y + badge.rect_size.y / 2
	var rowMiddle = label.rect_global_position.y + label.rect_size.y / 2
	return is_equal_approx(right, textLeft - label.get_parent().get_constant("hseparation")) and is_equal_approx(middle, rowMiddle) and badge.rect_size == badge.get_combined_minimum_size()

func placementLeftOf(badge, label) -> String:
	return "badge %s %s (least %s), value %s %s reading %s (%s px)" % [badge.rect_global_position, badge.rect_size, badge.get_combined_minimum_size(), label.rect_global_position, label.rect_size, tr(label.text), label.get_font("font").get_string_size(tr(label.text)).x]

# The mentor badge, left of the Education.
func mentorPlaced(badge, e) -> bool:
	return placedLeftOf(badge, e.educationNode)

func mentorPlacement(badge, e) -> String:
	return placementLeftOf(badge, e.educationNode)

# No badge, or a hidden one.
func unbadged(tab, e) -> bool:
	if e == null:
		return false
	var badge = badgeOf(tab, e)
	return badge == null or not badge.visible

# The panels anywhere in the entry but its tooltip node: the stub has no others, so any is a badge.
func panels(node) -> int:
	var count = 0
	for child in node.get_children():
		if child.name == "PlaySoundsOnTheseButtons":
			continue
		if child is PanelContainer:
			count += 1
		count += panels(child)
	return count

# The Hire button as the game leaves it: no color override, no tooltip.
func untouched(e) -> bool:
	return e != null and not e.hireButton.has_color_override("font_color") and e.hireButton.hint_tooltip == ""

# What the entry's badge reads, then the tooltip the game shows for it.
func tip(tab, e) -> String:
	var badge = badgeOf(tab, e)
	if badge == null:
		return "(no badge)"
	return "%s | %s" % [letters(tab, e), shownTip(tab, e)] if badge.visible else "(hidden)"

# The tooltip the mod's format gives for a job's name and limit, shown as the game shows a salary.
func limitTip(tab, job, limit) -> String:
	return tr(tab._CHEAP_HIRE_LIMIT_TOOLTIP) % [job, CurrentGame.formatThousands(floor(limit)) + " E$"]

# The tooltip the mod's format gives for a full job's name and best-paid salary.
func fullTip(tab, job, best) -> String:
	return tr(tab._CHEAP_HIRE_FULL_TOOLTIP) % [job, CurrentGame.formatThousands(floor(best)) + " E$"]

# Whether every job's crew limit is `value`, in the shared settings.
func everyJob(settings, value) -> bool:
	for job in CurrentGame.occupations:
		if settings.getValue(CREW_LIMIT, job) != value:
			return false
	return true

# A hired member who is benched (not active) or on leave (CurrentGame.isCrewOnLeave: `leave`, an in-game timestamp,
# after now; here far in the future), as the game keeps them in CurrentGame.state.crew.
func benched(m):
	m["active"] = false
	return m

func onLeave(m):
	m["leave"] = 1e12
	return m

# The same for a saved per-job dictionary.
func everySavedJob(saved, value) -> bool:
	if not saved is Dictionary:
		return false
	for job in CurrentGame.occupations:
		if not (job in saved and is_equal_approx(saved[job], value)):
			return false
	return true

# The Crew entry's tooltip, in the language set now.
func settingsTip(menu) -> String:
	return tr(menu._CHEAP_HIRE_SETTINGS_TOOLTIP) % [OS.get_scancode_string(KEY_SHIFT), manifestValue("mod_information", "name")]

# The game's own script under a chain of extensions: the one at its root.
func rootScript(script):
	while script.get_base_script() != null:
		script = script.get_base_script()
	return script

# The station as enceladus/Enceladus.tscn nests the menu and the right-hand screens: MarginContainer > HBoxContainer >
# Options (the menu), and MarginContainer > CanvasLayer > MarginContainer (HidingMarginContainer.gd, hiding its screens
# when a menu entry takes focus) > the Crew screen (wired to the entry's `pressed` as the scene does; its tabs nested as
# enceladus/Crew.tscn nests them, TabHintContainer > Tabs, a TabContainer, > the Your Crew and Hire tabs, named by
# their titles' keys) and the Tuning screen, hidden, with a frame of its own for the settings screen to copy.
func station(withTuning = true):
	var root = MarginContainer.new()
	root.name = "MarginContainer"
	root.anchor_right = 1.0
	root.anchor_bottom = 1.0
	var hbox = HBoxContainer.new(); hbox.name = "HBoxContainer"
	root.add_child(hbox)
	var menu = VBoxContainer.new(); menu.name = "Options"
	menu.set_script(load("res://enceladus/EnceladusMenu.gd"))
	var crew = Button.new(); crew.name = "Crew"; crew.text = KEY
	menu.add_child(crew)
	var logs = Button.new(); logs.name = "Logs"; logs.text = LOGS_KEY
	menu.add_child(logs)
	addMenuTooltips(menu)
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
	var crewScreen = Control.new(); crewScreen.name = "Crew"; crewScreen.visible = false
	crewScreen.set_script(load("res://harness/crew_screen.gd"))
	screens.add_child(crewScreen)
	var hints = Control.new(); hints.name = "TabHintContainer"
	crewScreen.add_child(hints)
	var tabs = TabContainer.new(); tabs.name = "Tabs"
	hints.add_child(tabs)
	for key in [YOUR_CREW_TAB, HIRE_TAB]:
		var tab = Tabs.new(); tab.name = key
		tabs.add_child(tab)
	crew.connect("pressed", crewScreen, "_on_Crew_pressed")
	var tuning = null
	if withTuning:
		tuning = PanelContainer.new(); tuning.name = "Tuning"; tuning.visible = false
		tuning.theme = Theme.new()
		tuning.add_stylebox_override("panel", StyleBoxFlat.new())
		tuning.rect_min_size = Vector2(600, 0)
		tuning.size_flags_horizontal = Control.SIZE_SHRINK_END
		screens.add_child(tuning)
	add_child(root)
	return {"root": root, "menu": menu, "crew": crew, "logs": logs, "screens": screens, "crewScreen": crewScreen, "tabs": tabs, "tuning": tuning}

# The title a Crew screen tab has, by its key: its node name until the mod sets one.
func tabTitle(s, key) -> String:
	return s.tabs.get_tab_title(s.tabs.get_node(key).get_index())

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

# A press and release of a key or button, as Input delivers a player's: it updates the actions the key is bound to
# (Input.is_action_just_pressed), then passes the event on. A bare InputEventAction would not update them. The game
# takes input in the idle part of a frame, not during physics, where is_action_just_pressed counts physics frames.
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

# The game's bindings (its project.godot): ui_cancel is Esc, B (button 1) and Start (button 11); pause is Esc and Start.
func bindGameKeys():
	if not InputMap.has_action("pause"):
		InputMap.add_action("pause")
	for binding in [["ui_cancel", escKey()], ["ui_cancel", joyButton(JOY_BUTTON_1)], ["ui_cancel", joyButton(JOY_START)], ["pause", escKey()], ["pause", joyButton(JOY_START)]]:
		if not InputMap.action_has_event(binding[0], binding[1]):
			InputMap.action_add_event(binding[0], binding[1])

func settingsScreen(s):
	return s.screens.get_node_or_null("CrewCheapHireNotifierSettings")

# The settings screen's groups (the game's TuningItems), in order, in its Items box (as Tuning.tscn's).
func groups(screen):
	var out = []
	for items in screen.get_node("VB/ScrollContainer").get_children():
		if items.is_queued_for_deletion() or items.name != "Items":
			continue
		for group in items.get_children():
			if "tuning" in group and not group.is_queued_for_deletion():
				out.append(group)
	return out

# The settings screen's rows (the game's TuningFloatValue), in order.
func rows(screen):
	var out = []
	for group in groups(screen):
		for row in group.get_children():
			if "tune" in row:
				out.append(row)
	return out

# The rows the settings screen should have, in order: each setting that is not per job, then each per-job setting's
# jobs, in the game's order. Each is [the row's name, the setting's key, the job or null].
func expectedRows(model):
	var out = []
	for key in model.SETTINGS:
		if not model.SETTINGS[key].get("perJob", false):
			out.append([model.SETTINGS[key].label, key, null])
	for key in model.SETTINGS:
		if model.SETTINGS[key].get("perJob", false):
			for job in jobsByName():
				out.append([job, key, job])
	return out

# The game's jobs in alphabetical order of their names in the language set now, whatever the case.
func jobsByName() -> Array:
	var out = CurrentGame.occupations.duplicate()
	out.sort_custom(self, "_jobNameBefore")
	return out

func _jobNameBefore(a, b) -> bool:
	return tr(a).to_lower() < tr(b).to_lower()

# The jobs a group's rows are for (its rows' names, the jobs' keys), in order.
func rowJobs(group) -> Array:
	var out = []
	for row in group.get_children():
		if "tune" in row:
			out.append(row.get_node("HBoxContainer/Name").text)
	return out

# The index of the row of `job` for a per-job setting `key`.
func rowOf(model, key, job) -> int:
	var expected = expectedRows(model)
	for i in range(expected.size()):
		if expected[i][1] == key and expected[i][2] == job:
			return i
	return -1

func manifestValue(section, key):
	var manifest = ConfigFile.new()
	manifest.load(MANIFEST)
	return manifest.get_value(section, key)

func freeStation(s):
	s.root.queue_free()

# A hired member aboard (CurrentGame.isCrewMemberActive: `active`, and no leave).
func aboard(m):
	m["active"] = true
	return m

func fullNames(members) -> Array:
	var out = []
	for m in members:
		out.append(m.fullName if m != null else null)
	return out

# CrewPerfectSort: the derelict conversation's choice of who goes on EVA (EvaCrewSorted.gd). Its replies ask
# getSpecificMemberNr for the n-th crew member aboard (comms/ConversationPlayer.gd getAgendaMember, agenda "CREW/<n>"),
# from the game's CurrentGame.gd with the extension, instanced out of the tree, its state set as entering the tree would
# set it (`onready var state`: initialState, at in-game time 0).
func evaChecks():
	var cg = load("res://CurrentGame.gd").new()
	cg.state = cg.initialState.duplicate(true)
	check("with CrewPerfectSort, res://CurrentGame.gd has its EVA extension", cg.has_method("_cpsBefore"))
	var dearPilot = aboard(member("Dear Pilot", PILOT, 3000))
	var cheapMechanic = aboard(member("Cheap Mechanic", MECHANIC, 1000))
	var benchedGeologist = benched(member("Benched Geologist", GEOLOGIST, 500))
	var bellPilot = aboard(member("Bell Pilot", PILOT, 2000))
	var leaveAstrogator = onLeave(aboard(member("Leave Astrogator", ASTROGATOR, 500)))
	var dearMechanic = aboard(member("Dear Mechanic", MECHANIC, 2500))
	var ashPilot = aboard(member("Ash Pilot", PILOT, 2000))
	# Hired in this order, which isn't the Your Crew order.
	for m in [dearPilot, cheapMechanic, benchedGeologist, bellPilot, leaveAstrogator, dearMechanic, ashPilot]:
		cg.state.crew[m.fullName] = m
	# The Your Crew order: by job (its key), then salary, lowest first, then name; benched and on-leave crew aren't aboard.
	var expected = [cheapMechanic, dearMechanic, ashPilot, bellPilot, dearPilot]
	var picked = []
	for nr in range(expected.size() + 1):
		picked.append(cg.getSpecificMemberNr(nr))
	check("with CrewPerfectSort, the EVA choice lists the crew aboard by job, then salary (lowest first), then name, and nobody past the last", fullNames(picked) == fullNames(expected) + [null], fullNames(picked))
	var hireOrder = [dearPilot, cheapMechanic, bellPilot, dearMechanic, ashPilot]
	check("and getActiveMembers keeps the hire order, so who reports the derelict (getRandomMember) is the game's pick", fullNames(cg.getActiveMembers()) == fullNames(hireOrder), fullNames(cg.getActiveMembers()))
	cg.free()

func run():
	var mod = hasMod("CrewCheapHireNotifier")
	# The game's own menu script: at the root of the chain, which DealerNotifier, loaded too, extends as well.
	var game = rootScript(load("res://enceladus/EnceladusMenu.gd"))
	addTranslation("en", TEXT_EN, JOBS_EN)
	addTranslation("de", TEXT_DE, JOBS_DE)
	addTranslation("en", TEXT_EN, TABS_EN)
	addTranslation("de", TEXT_DE, TABS_DE)
	TranslationServer.set_locale("en")

	var t = 0 # the salary threshold's default; without the mod any salary will do
	if mod:
		var settings = load(SETTINGS_SCRIPT).SETTINGS
		t = settings.salaryThreshold.default
		tol = settings.salaryTolerance.default
	var top = t # the limit with nobody in that job: the threshold alone, which the tolerance never moves
	var h = t + 1000 # a hired pilot's salary, above the threshold, so it sets the pilots' limit
	setCrew([member("Cheap Pilot", PILOT, top - 100)], [])
	var control = make(game)
	yield(get_tree(), "physics_frame")
	check("control: without the mod a cheap hire leaves the entry as the game's key", entry(control) == KEY, entry(control))
	CurrentGame.emit_signal("dayPassed")
	check("control: without the mod a new day leaves it too", entry(control) == KEY, entry(control))
	var controlTab = hireTab(rootScript(load("res://enceladus/HireableCrew.gd")))
	controlTab.visible = true
	yield(frames(2), "completed")
	var controlEntry = hireEntry(controlTab, CurrentGame.availableCrew[0])
	check("control: without the mod a cheap hire's entry has no badge, and its Hire button is the game's", controlEntry != null and panels(controlEntry) == 0 and untouched(controlEntry))
	controlTab.queue_free()
	if not mod:
		return

	var menu = make()
	yield(get_tree(), "physics_frame")
	var marked = tr(menu._CHEAP_HIRE_ALERT) % TEXT_EN
	check("a cheap hire marks the entry as soon as the menu is ready, with the translated text", entry(menu) == marked, entry(menu))

	day([])
	check("nobody for hire: the entry keeps the game's key", entry(menu) == KEY, entry(menu))
	# Nobody in that job: the threshold alone; the tolerance never moves it.
	day([member("Pilot", PILOT, t)])
	check("a hire at the threshold, nobody in that job: marked", entry(menu) == marked, entry(menu))
	if tol > 0:
		day([member("Pilot", PILOT, (t + capped(t)) / 2.0)])
		check("a hire above the threshold but within the tolerance of it, nobody in that job: not marked, the tolerance doesn't raise the threshold", entry(menu) == KEY, entry(menu))
	else:
		note("the tolerance's default isn't positive: no salary lies within it above the threshold")
	day([member("Pilot", PILOT, t + 100)])
	check("a hire above the threshold, nobody in that job: not marked", entry(menu) == KEY, entry(menu))

	# My best-paid pilot sets the limit: that salary plus the tolerance.
	var hired = [member("Hired Pilot", PILOT, h)]
	day([member("Pilot", PILOT, h)], hired)
	check("a hire at my best-paid in that job: marked", entry(menu) == marked, entry(menu))
	if tol > 0:
		day([member("Pilot", PILOT, (h + capped(h)) / 2.0)], hired)
		check("a hire above my best-paid in that job but within the tolerance: marked", entry(menu) == marked, entry(menu))
	day([member("Pilot", PILOT, capped(h))], hired)
	check("a hire at exactly my best-paid in that job plus the tolerance: marked", entry(menu) == marked, entry(menu))
	day([member("Pilot", PILOT, capped(h) + 100)], hired)
	check("a hire above my best-paid in that job plus the tolerance: not marked", entry(menu) == KEY, entry(menu))

	day([member("Pilot", PILOT, top + 100)], [member("Hired Mechanic", MECHANIC, h)])
	check("only another job pays more: not marked", entry(menu) == KEY, entry(menu))
	var low = t / (1.0 + tol) - 200 # a best-paid pilot whose salary, with the tolerance, stays below the threshold
	day([member("Pilot", PILOT, t)], [member("Hired Pilot", PILOT, low)])
	check("my best-paid in that job earns less than the threshold, even with the tolerance: the threshold applies", entry(menu) == marked, entry(menu))
	day([member("Pilot", PILOT, t + 100)], [member("Hired Pilot", PILOT, low)])
	check("and the tolerance doesn't lift the threshold: a hire above it is not marked", entry(menu) == KEY, entry(menu))
	day([member("Pilot", PILOT, capped(h))], [member("Low Pilot", PILOT, h - 300), member("High Pilot", PILOT, h), member("Mid Pilot", PILOT, h - 100)])
	check("the best-paid in that job counts, whatever the order", entry(menu) == marked, entry(menu))
	day([member("Pilot A", PILOT, top + 300), member("Mechanic", MECHANIC, top - 100), member("Pilot B", PILOT, top + 500)])
	check("one cheap hire among several: marked", entry(menu) == marked, entry(menu))

	# The tolerance at its minimum (negative, unless SETTINGS says otherwise): it changes my best-paid salary only.
	var least = load(SETTINGS_SCRIPT).SETTINGS.salaryTolerance.min
	menu._cheapHireModel.setValue(TOLERANCE, least - 1.0)
	check("a tolerance set below its minimum is clamped to it", menu._cheapHireModel.getValue(TOLERANCE) == least, menu._cheapHireModel.getValue(TOLERANCE))
	var paid = (t + 500) / (1.0 + least) # a best-paid pilot whose salary, with the tolerance, stays above the threshold
	var paidPilot = [member("Hired Pilot", PILOT, paid)]
	day([member("Pilot", PILOT, paid * (1.0 + least))], paidPilot)
	check("at the tolerance's minimum, a hire at my best-paid in that job times it: marked", entry(menu) == marked, entry(menu))
	day([member("Pilot", PILOT, paid * (1.0 + least) + 100)], paidPilot)
	check("and above that: not marked", entry(menu) == KEY, entry(menu))
	if least < 0:
		day([member("Pilot", PILOT, paid)], paidPilot)
		check("a negative tolerance: a hire at my best-paid's own salary is not marked", entry(menu) == KEY, entry(menu))
		day([member("Pilot", PILOT, t)])
		check("and with nobody in that job a hire at the threshold still is: the tolerance never lowers it", entry(menu) == marked, entry(menu))
	else:
		note("the tolerance's minimum isn't negative")
	CurrentGame.state.ui = {}
	menu._cheapHireModel.loadFromState()

	# The crew limit: a job whose hired crew has reached it is full, and there only a hire earning less than my best-paid
	# in that job counts, whatever the threshold and the tolerance say. The limits used are 0 to 3.
	var crewLimit = load(SETTINGS_SCRIPT).SETTINGS.crewLimit
	check("every job's crew limit starts at its default, the most it can be", everyJob(menu._cheapHireModel, crewLimit.default) and crewLimit.default == crewLimit.max, crewLimit)
	if crewLimit.min > 0 or crewLimit.max < 3:
		note("the crew limit's range doesn't reach from 0 to 3: its checks are skipped")
	else:
		menu._cheapHireModel.setValue(CREW_LIMIT, 2, PILOT)
		day([member("Pilot", PILOT, capped(h))], hired)
		check("a job below its crew limit: the usual rule, a hire at my best-paid plus the tolerance is marked", entry(menu) == marked, entry(menu))
		menu._cheapHireModel.setValue(CREW_LIMIT, 1, PILOT)
		check("a limit lowered to the crew I have fills the job at once: that hire is no longer marked", entry(menu) == KEY, entry(menu))
		day([member("Pilot", PILOT, h)], hired)
		check("in a full job, a hire at my best-paid's salary: not marked", entry(menu) == KEY, entry(menu))
		day([member("Pilot", PILOT, h - 100)], hired)
		check("and one earning less: marked", entry(menu) == marked, entry(menu))
		var lowPilot = [member("Low Pilot", PILOT, t - 300)]
		day([member("Pilot", PILOT, t - 200)], lowPilot)
		check("in a full job the threshold doesn't apply: a hire below it but not below my best-paid is not marked", entry(menu) == KEY, entry(menu))
		day([member("Pilot", PILOT, t - 400)], lowPilot)
		check("and one below my best-paid is", entry(menu) == marked, entry(menu))
		menu._cheapHireModel.setValue(TOLERANCE, least)
		day([member("Pilot", PILOT, h - 100)], hired)
		check("nor does the tolerance: at its minimum, a hire earning less than my best-paid is still marked", entry(menu) == marked, entry(menu))
		menu._cheapHireModel.setValue(TOLERANCE, tol)
		day([member("Mechanic", MECHANIC, top - 100)], hired)
		check("another job is judged as usual while the pilots are full", entry(menu) == marked, entry(menu))
		menu._cheapHireModel.setValue(CREW_LIMIT, 3, PILOT)
		var away = [member("Hired Pilot", PILOT, h), benched(member("Benched Pilot", PILOT, h - 500)), onLeave(member("Away Pilot", PILOT, h - 400))]
		day([member("Pilot", PILOT, capped(h))], away)
		check("benched and on-leave crew count toward the limit: a job full with them takes no hire above my best-paid", entry(menu) == KEY, entry(menu))
		day([member("Pilot", PILOT, h - 100)], away)
		check("and takes a cheaper one", entry(menu) == marked, entry(menu))
		menu._cheapHireModel.setValue(CREW_LIMIT, 0, PILOT)
		day([member("Pilot", PILOT, t - 100)])
		check("a limit of 0 with nobody in the job: even a hire below the threshold is not marked", entry(menu) == KEY, entry(menu))
		# Someone in a job with a limit of 0 is beyond it, which marks the entry by itself: the rule is asked directly.
		var underPaid = member("Pilot", PILOT, h - 100)
		day([underPaid], hired)
		check("and with someone in it, who is beyond it, not even a hire earning less than them counts", not menu._cheapHireModel.isCheapHire(underPaid) and entry(menu) == marked, entry(menu))
		# Firing frees the job and hiring fills it, as CurrentGame.fireCrewmember and hireCrewmember announce it.
		menu._cheapHireModel.setValue(CREW_LIMIT, 1, PILOT)
		var atThreshold = member("Pilot", PILOT, t)
		var lowHired = member("Low Pilot", PILOT, t - 100)
		day([atThreshold], [lowHired])
		check("a full job: a hire at the threshold, above my best-paid there, is not marked", entry(menu) == KEY, entry(menu))
		setCrew([atThreshold], [])
		CurrentGame.emit_signal("employmentChanged")
		check("firing that crew member frees the job: the threshold applies again (employmentChanged)", entry(menu) == marked, entry(menu))
		setCrew([atThreshold], [lowHired])
		CurrentGame.emit_signal("employmentChanged")
		check("and hiring one fills it again", entry(menu) == KEY, entry(menu))
		# More crew in a job than its limit marks the entry too, whoever is for hire: Your Crew shows who is beyond it.
		var twoPilots = [member("Hired Pilot", PILOT, h), lowHired]
		day([], twoPilots)
		check("more crew in a job than its limit marks the entry, with nobody for hire", entry(menu) == marked, entry(menu))
		menu._cheapHireModel.setValue(CREW_LIMIT, 2, PILOT)
		check("raising the limit to the crew hired clears the mark at once", entry(menu) == KEY, entry(menu))
		menu._cheapHireModel.setValue(CREW_LIMIT, 1, PILOT)
		check("lowering it again marks it at once", entry(menu) == marked, entry(menu))
		setCrew([], [lowHired])
		CurrentGame.emit_signal("employmentChanged")
		check("dismissing the one too many clears it (employmentChanged)", entry(menu) == KEY, entry(menu))
		day([], [lowHired, member("Passenger One", PASSENGER, 0), member("Passenger Two", PASSENGER, 0)])
		check("passengers count toward no job's limit", entry(menu) == KEY, entry(menu))
	CurrentGame.state.ui = {}
	menu._cheapHireModel.loadFromState()
	check("a save game without the mod's settings gives every job the default crew limit again", everyJob(menu._cheapHireModel, crewLimit.default))

	# Hiring and firing, as CurrentGame.hireCrewmember and fireCrewmember announce them.
	var cheap = member("Pilot", PILOT, top + 100)
	var dear = member("Dear Pilot", PILOT, top + 200)
	day([cheap, dear])
	check("two pilots for hire, both above the threshold, nobody in that job: not marked", entry(menu) == KEY, entry(menu))
	setCrew([cheap], [dear])
	CurrentGame.emit_signal("employmentChanged")
	check("hiring the better-paid one marks the other (employmentChanged)", entry(menu) == marked, entry(menu))
	setCrew([cheap, dear], [])
	CurrentGame.emit_signal("employmentChanged")
	check("firing it clears the mark again", entry(menu) == KEY, entry(menu))

	day([member("Pilot", PILOT, top - 100)])
	TranslationServer.set_locale("de")
	check("after a language change a marked entry is in the new language", entry(menu) == tr(menu._CHEAP_HIRE_ALERT) % TEXT_DE, entry(menu))
	day([])
	check("and an unmarked one is the game's key again, which the button translates", entry(menu) == KEY, entry(menu))
	TranslationServer.set_locale("en")

	day([member("Pilot", PILOT, top - 100)])
	check("the other entries keep their text", menu.get_node("Logs").text == LOGS_KEY, menu.get_node("Logs").text)
	var bare = make(null, false)
	yield(get_tree(), "physics_frame")
	CurrentGame.emit_signal("dayPassed")
	check("a menu without a Crew entry is left alone", bare._cheapHireButton == null and bare.get_node("Logs").text == LOGS_KEY)
	menu.disable(true)
	check("the game's disable() still disables every entry", menu.get_node("Crew").disabled and menu.get_node("Logs").disabled)
	for m in [control, menu, bare]:
		m.queue_free()

	# The settings model (Settings.gd), kept per save game in CurrentGame.state.ui under the mod's id.
	var model = load(SETTINGS_SCRIPT)
	var settings = model.shared()
	var th = model.SETTINGS.salaryThreshold
	var to = model.SETTINGS.salaryTolerance
	var id = manifestValue("mod_information", "id")
	var version = "%d.%d.%d" % [manifestValue("version", "version_major"), manifestValue("version", "version_minor"), manifestValue("version", "version_bugfix")]
	check("there is one shared settings instance, and the menu uses it", model.shared() == settings and menu._cheapHireModel == settings)
	check("the mod's id and name come from its manifest", settings.modId() == id and settings.modName() == manifestValue("mod_information", "name"), "%s, %s" % [settings.modId(), settings.modName()])
	var cl = model.SETTINGS.crewLimit
	var third = CurrentGame.occupations[2] # a job besides the pilots and the mechanics
	check("the crew limit is per job, for each job the game draws hires from, and the salary settings are not", settings.isPerJob(CREW_LIMIT) and not settings.isPerJob(TOLERANCE) and not settings.isPerJob("salaryThreshold") and settings.jobs() == CurrentGame.occupations, settings.jobs())
	CurrentGame.state.ui = {"unrelated": 1}
	settings.loadFromState()
	check("a save game without the mod's settings gives the defaults, the crew limit's for every job", settings.getValue("salaryThreshold") == th.default and settings.getValue(TOLERANCE) == to.default and everyJob(settings, cl.default))
	CurrentGame.state.ui[id] = {"salaryThreshold": th.max + th.step, "salaryTolerance": "much", "crewLimit": "many"}
	settings.loadFromState()
	check("a saved value above its range is clamped to the maximum", settings.getValue("salaryThreshold") == th.max, settings.getValue("salaryThreshold"))
	check("a saved value that is not a number gives the default, and so does a crew limit that is not a dictionary", settings.getValue(TOLERANCE) == to.default and everyJob(settings, cl.default))
	CurrentGame.state.ui[id] = {"salaryThreshold": th.min - th.step}
	settings.loadFromState()
	check("a saved value below its range is clamped to the minimum", settings.getValue("salaryThreshold") == th.min, settings.getValue("salaryThreshold"))
	var newTol = to.default + to.step if to.default + to.step <= to.max else to.default - to.step
	CurrentGame.state.ui[id] = {"salaryThreshold": th.default, "salaryTolerance": newTol}
	settings.loadFromState()
	check("a save from before the crew limit keeps its tolerance, and every job gets the default limit", is_equal_approx(settings.getValue(TOLERANCE), newTol) and everyJob(settings, cl.default), settings.getValue(TOLERANCE))
	CurrentGame.state.ui[id] = {"salaryThreshold": th.default, "salaryTolerance": {PILOT: newTol, MECHANIC: newTol}}
	settings.loadFromState()
	check("a tolerance saved as a dictionary by job, as the rolled-back per-job tolerance saved it, gives the default tolerance", settings.getValue(TOLERANCE) == to.default, settings.getValue(TOLERANCE))
	CurrentGame.state.ui[id] = {"crewLimit": {PILOT: cl.max + 5, MECHANIC: "many", third: cl.min + 1.6 * cl.step}}
	settings.loadFromState()
	var others = true
	for job in CurrentGame.occupations:
		if not job in [PILOT, MECHANIC, third]:
			others = others and settings.getValue(CREW_LIMIT, job) == cl.default
	check("a saved job's crew limit above its range is clamped to the maximum", settings.getValue(CREW_LIMIT, PILOT) == cl.max, settings.getValue(CREW_LIMIT, PILOT))
	check("one that is not a number gives the default, and so does a job the save has no value for", settings.getValue(CREW_LIMIT, MECHANIC) == cl.default and others)
	check("one between steps is snapped to the nearest", settings.getValue(CREW_LIMIT, third) == cl.min + 2 * cl.step, settings.getValue(CREW_LIMIT, third))
	CurrentGame.state.ui = {}
	settings.loadFromState()
	settings.connect("settingsChanged", self, "_countChange")
	changes = 0
	settings.setValue("salaryThreshold", th.default)
	settings.setValue(CREW_LIMIT, cl.default, PILOT)
	check("setting the value a setting already has stores and signals nothing", changes == 0 and not CurrentGame.state.ui.has(id))
	var newT = th.default + th.step if th.default + th.step <= th.max else th.default - th.step
	settings.setValue("salaryThreshold", newT)
	var saved = CurrentGame.state.ui.get(id, {})
	check("a changed value signals once", changes == 1, changes)
	check("and is stored in the save game's UI store under the mod's id, with every setting and every job's crew limit", saved.get("salaryThreshold") == newT and saved.get(TOLERANCE) == to.default and everySavedJob(saved.get(CREW_LIMIT), cl.default), saved)
	check("with the format version and the manifest's version", saved.get("formatVersion") == model.FORMAT_VERSION and saved.get("modVersion") == version, saved)
	var newLimit = cl.default - cl.step if cl.default - cl.step >= cl.min else cl.default + cl.step
	settings.setValue(CREW_LIMIT, newLimit, PILOT)
	var savedLimits = CurrentGame.state.ui.get(id, {}).get(CREW_LIMIT, {})
	check("a job's changed crew limit signals once and is stored for that job only", changes == 2 and savedLimits.get(PILOT) == newLimit and savedLimits.get(MECHANIC) == cl.default and settings.getValue(CREW_LIMIT, MECHANIC) == cl.default, savedLimits)
	settings.setValue(CREW_LIMIT, cl.min - cl.step, MECHANIC)
	check("a job's crew limit set below the range is clamped", settings.getValue(CREW_LIMIT, MECHANIC) == cl.min, settings.getValue(CREW_LIMIT, MECHANIC))
	check("and what was stored before is a copy, which the change left alone", savedLimits.get(MECHANIC) == cl.default, savedLimits)
	settings.setValue(CREW_LIMIT, cl.min + 1.6 * cl.step, third)
	check("a crew limit set between steps is snapped to the nearest", settings.getValue(CREW_LIMIT, third) == cl.min + 2 * cl.step, settings.getValue(CREW_LIMIT, third))
	settings.setValue("salaryThreshold", th.max + th.step)
	check("a value set above the range is clamped", settings.getValue("salaryThreshold") == th.max)
	var shown = settings.toShown(TOLERANCE, to.default)
	check("the tolerance is shown multiplied by its `shown` (as %) and converted back", is_equal_approx(shown, to.default * to.shown) and is_equal_approx(settings.fromShown(TOLERANCE, shown), to.default), shown)
	settings.disconnect("settingsChanged", self, "_countChange")
	CurrentGame.state.ui = {}
	settings.loadFromState()

	# Mentor hiring in the model.
	var mk = "mentorHiring"
	check("mentor: the switch starts off, and is shown as stored", settings.getValue(mk) == false and settings.toShown(mk, true) == true and settings.fromShown(mk, false) == false)
	var pupil1 = member("Pupil One", PILOT, 1000); pupil1.talent = 0.1
	var pupil2 = member("Pupil Two", PILOT, 1200); pupil2.talent = 0.2
	var teacher = member("Teacher Pilot", PILOT, 9000); teacher.talent = 0.6
	var keen = member("Keen Pilot", PILOT, 20000); keen.talent = 0.7
	var same = member("Same Pilot", PILOT, 20000); same.talent = 0.6
	setCrew([], [pupil1, pupil2, teacher])
	settings.setValue(CREW_LIMIT, 2, PILOT)
	check("mentor: off, no slot, the limit is the crew limit, the one beyond it left out of the best-paid, nobody is a better mentor", not settings.hasMentorSlot(PILOT) and settings.jobLimit(PILOT) == 2 and settings.bestPaid(PILOT) == 1200 and settings.isJobFull(PILOT) and not settings.isBetterMentor(keen), settings.bestPaid(PILOT))
	check("mentor: off, in that full job a hire counts only below the best-paid of the crew kept, not below the one beyond the limit", settings.isCheapHire(member("Low Hire", PILOT, 1100)) and not settings.isCheapHire(member("Mid Hire", PILOT, 5000)))
	settings.setValue(mk, true)
	check("mentor: the switch is stored as a bool", CurrentGame.state.ui.get(id, {}).get(mk) == true and settings.getValue(mk) == true, CurrentGame.state.ui.get(id))
	check("mentor: the mentor is the highest Education", settings.mentorOf(PILOT) == teacher)
	check("mentor: a best-paid mentor gets the slot: the limit +1, left out of the best-paid, full at the limit +1", settings.hasMentorSlot(PILOT) and settings.jobLimit(PILOT) == 3 and settings.bestPaid(PILOT) == 1200 and settings.isJobFull(PILOT), [settings.jobLimit(PILOT), settings.bestPaid(PILOT)])
	check("mentor: in that full job, a hire counts only below the best-paid but the mentor", settings.isCheapHire(member("Low Hire", PILOT, 1100)) and not settings.isCheapHire(member("Mid Hire", PILOT, 1300)))
	check("mentor: a higher Education is a better mentor, an equal one isn't", settings.isBetterMentor(keen) and not settings.isBetterMentor(same))
	setCrew([], [pupil1, teacher])
	check("mentor: one pupil and the mentor, the job isn't full", not settings.isJobFull(PILOT) and settings.jobLimit(PILOT) == 3 and settings.crewCount(PILOT) == 2)
	# a cheap hire earning more than the mentor would become the best-paid, and the mentor would lose the slot.
	settings.setValue("salaryThreshold", th.max)
	check("mentor: a mentor with the slot caps the salary limit at their own salary, whatever the threshold", th.max > teacher.salary and settings.limitFor(PILOT) == teacher.salary, settings.limitFor(PILOT))
	check("mentor: a hire at the mentor's salary counts, one earning more doesn't", settings.isCheapHire(member("At Mentor", PILOT, teacher.salary)) and not settings.isCheapHire(member("Above Mentor", PILOT, teacher.salary + 100)))
	settings.setValue(mk, false)
	check("mentor: switched off, no cap", settings.limitFor(PILOT) > teacher.salary, settings.limitFor(PILOT))
	settings.setValue(mk, true)
	var richPupil = member("Rich Pupil", PILOT, 15000); richPupil.talent = 0.3
	setCrew([], [pupil1, richPupil, teacher])
	check("mentor: a mentor paid less than someone the crew limit keeps gets no slot, and counts for the best-paid, the one beyond the limit left out", settings.mentorOf(PILOT) == teacher and not settings.hasMentorSlot(PILOT) and settings.jobLimit(PILOT) == 2 and settings.bestPaid(PILOT) == 9000, settings.bestPaid(PILOT))
	check("mentor: without the slot, no cap at the mentor's salary", settings.limitFor(PILOT) > teacher.salary, settings.limitFor(PILOT))
	settings.setValue("salaryThreshold", th.default)
	check("mentor: a better mentor still counts there", settings.isBetterMentor(keen))
	var twin = member("Twin Pilot", PILOT, 9000); twin.talent = 0.3
	setCrew([], [twin, teacher])
	check("mentor: a mentor paid as much as the best-paid gets the slot", settings.hasMentorSlot(PILOT) and settings.bestPaid(PILOT) == 9000)
	var tieCheap = member("Tie Cheap", PILOT, 1000); tieCheap.talent = 0.6
	setCrew([], [tieCheap, teacher])
	check("mentor: of equal Educations, the best-paid is the most educated, but neither leads, so no mentor and no slot", settings.mostEducatedOf(PILOT) == teacher and settings.mentorOf(PILOT) == null and not settings.isMentor(teacher) and not settings.isMentor(tieCheap) and not settings.hasMentorSlot(PILOT))
	# The minimum mentor lead: how far the most educated must lead everyone else in the job to be its mentor. Just over
	# and just under it, by a hundredth of a step: the Educations are floats.
	var ml = "minMentorLead"
	var lead = model.SETTINGS[ml]
	var eps = lead.step / 100.0
	check("lead: a slider shown as %, at its default, which applies only with mentor hiring on", lead.type == "float" and settings.getValue(ml) == lead.default and is_equal_approx(settings.toShown(ml, lead.default), lead.default * lead.shown) and lead.get("enabledWhen") == mk, settings.getValue(ml))
	var close = member("Close Pilot", PILOT, 1000); close.talent = teacher.talent - lead.default - eps
	setCrew([], [pupil1, close, teacher])
	check("lead: leading everyone else by just over the minimum, the most educated is the mentor, with the slot", settings.mentorOf(PILOT) == teacher and settings.isMentor(teacher) and settings.hasMentorSlot(PILOT) and settings.jobLimit(PILOT) == 3, settings.jobLimit(PILOT))
	close.talent = teacher.talent - lead.default + eps
	check("lead: just under it, no mentor: no slot, the limit the crew limit, and the old mentor, the best-paid, the first beyond it", settings.mentorOf(PILOT) == null and not settings.isMentor(teacher) and not settings.hasMentorSlot(PILOT) and settings.jobLimit(PILOT) == 2 and fullNames(settings.excessOf(PILOT)) == [teacher.fullName] and settings.hasExcess(), fullNames(settings.excessOf(PILOT)))
	var near = member("Near Keen", PILOT, 20000); near.talent = teacher.talent + lead.default - eps
	var far = member("Far Keen", PILOT, 20000); far.talent = teacher.talent + lead.default + eps
	check("lead: in a job without a mentor, a hire just under the minimum above the most educated isn't a better mentor, one just over it is", not settings.isBetterMentor(near) and settings.isBetterMentor(far))
	if lead.default - lead.step >= lead.min:
		settings.setValue(ml, lead.default - lead.step)
		check("lead: a step lower, the same lead is enough: the mentor is back at once, with the slot", settings.mentorOf(PILOT) == teacher and settings.hasMentorSlot(PILOT) and fullNames(settings.excessOf(PILOT)).empty())
		settings.setValue(ml, lead.default)
	else:
		note("the minimum mentor lead's default is its minimum: a lower setting isn't checked")
	close.talent = pupil1.talent
	check("lead: with a mentor, the same: just under the minimum above them isn't a better mentor, just over it is", settings.mentorOf(PILOT) == teacher and not settings.isBetterMentor(near) and settings.isBetterMentor(far))
	setCrew([], [teacher])
	check("lead: alone in the job, the crew member is its mentor, with the slot", settings.mentorOf(PILOT) == teacher and settings.hasMentorSlot(PILOT))
	settings.setValue(ml, lead.max + lead.step)
	var leadStored = CurrentGame.state.ui.get(id, {})
	check("lead: set above its range, clamped, and stored with the format version", settings.getValue(ml) == lead.max and leadStored.get(ml) == lead.max and leadStored.get("formatVersion") == model.FORMAT_VERSION, leadStored)
	CurrentGame.state.ui[id] = {"formatVersion": model.FORMAT_VERSION - 1, mk: true}
	settings.loadFromState()
	check("lead: a save from before it loads its default", settings.getValue(ml) == lead.default and settings.getValue(mk) == true, settings.getValue(ml))
	settings.setValue(CREW_LIMIT, 2, PILOT)
	setCrew([], [])
	check("mentor: nobody hired, no mentor, no slot, nobody is a better mentor", settings.mentorOf(PILOT) == null and not settings.hasMentorSlot(PILOT) and not settings.isBetterMentor(keen) and settings.jobLimit(PILOT) == 2)
	setCrew([], [pupil1, teacher])
	settings.setValue(CREW_LIMIT, 0, PILOT)
	check("mentor: a crew limit of 0, no slot and no better mentor", not settings.hasMentorSlot(PILOT) and not settings.isBetterMentor(keen) and settings.jobLimit(PILOT) == 0)
	check("mentor: another job is untouched", not settings.hasMentorSlot(MECHANIC) and settings.mentorOf(MECHANIC) == null)

	# Crew beyond a job's limit in the model (excessOf, isExcess, hasExcess): the best-paid, never the mentor.
	settings.setValue(mk, false)
	settings.setValue(CREW_LIMIT, 3, PILOT)
	setCrew([], [pupil1, pupil2, teacher])
	check("excess: a job at its limit has nobody beyond it", settings.excessOf(PILOT).empty() and not settings.isExcess(teacher) and not settings.hasExcess())
	settings.setValue(CREW_LIMIT, 2, PILOT)
	check("excess: one over, its best-paid is beyond it", fullNames(settings.excessOf(PILOT)) == [teacher.fullName] and settings.isExcess(teacher) and not settings.isExcess(pupil2) and not settings.isExcess(pupil1) and settings.hasExcess(), fullNames(settings.excessOf(PILOT)))
	settings.setValue(CREW_LIMIT, 1, PILOT)
	check("excess: two over, the two best-paid, best-paid first", fullNames(settings.excessOf(PILOT)) == [teacher.fullName, pupil2.fullName], fullNames(settings.excessOf(PILOT)))
	check("excess: another job is untouched", settings.excessOf(MECHANIC).empty())
	var dull = member("Dull Pilot", PILOT, teacher.salary); dull.talent = teacher.talent - 0.2
	settings.setValue(CREW_LIMIT, 2, PILOT)
	setCrew([], [pupil1, teacher, dull])
	check("excess: of equal salaries, the lower Education first", fullNames(settings.excessOf(PILOT)) == [dull.fullName], fullNames(settings.excessOf(PILOT)))
	var dullTwin = member("Abel Pilot", PILOT, teacher.salary); dullTwin.talent = dull.talent
	setCrew([], [pupil1, dull, dullTwin])
	check("excess: of equal salaries and Educations, by full name", fullNames(settings.excessOf(PILOT)) == [dullTwin.fullName], fullNames(settings.excessOf(PILOT)))
	settings.setValue(CREW_LIMIT, 1, PILOT)
	var awayCrew = [pupil1, benched(member("Benched Pilot", PILOT, 3000)), onLeave(member("Away Pilot", PILOT, 2000))]
	setCrew([], awayCrew)
	check("excess: benched and on-leave crew count, and can be beyond the limit", fullNames(settings.excessOf(PILOT)) == [awayCrew[1].fullName, awayCrew[2].fullName], fullNames(settings.excessOf(PILOT)))
	settings.setValue(mk, true)
	setCrew([], [pupil1, pupil2, teacher])
	check("excess: with mentor hiring on, a best-paid mentor's slot raises the limit, and the mentor is kept: the best-paid but them is beyond it", settings.hasMentorSlot(PILOT) and fullNames(settings.excessOf(PILOT)) == [pupil2.fullName] and not settings.isExcess(teacher), fullNames(settings.excessOf(PILOT)))
	setCrew([], [pupil1, richPupil, teacher])
	check("excess: a mentor paid less only than someone beyond the limit still gets the slot, and only that one is beyond it, left out of the best-paid with the mentor", settings.hasMentorSlot(PILOT) and settings.jobLimit(PILOT) == 2 and fullNames(settings.excessOf(PILOT)) == [richPupil.fullName] and not settings.isExcess(teacher) and settings.bestPaid(PILOT) == pupil1.salary, [fullNames(settings.excessOf(PILOT)), settings.bestPaid(PILOT)])
	settings.setValue(CREW_LIMIT, 2, PILOT)
	check("excess: a mentor paid less than someone the crew limit keeps has no slot, and is still kept", not settings.hasMentorSlot(PILOT) and fullNames(settings.excessOf(PILOT)) == [richPupil.fullName] and not settings.isExcess(teacher), fullNames(settings.excessOf(PILOT)))
	settings.setValue(CREW_LIMIT, 0, PILOT)
	check("excess: a crew limit of 0 has no mentor: everyone is beyond it, best-paid first", fullNames(settings.excessOf(PILOT)) == [richPupil.fullName, teacher.fullName, pupil1.fullName], fullNames(settings.excessOf(PILOT)))
	setCrew([], [pupil1, teacher])
	check("excess: a crew member no longer in the crew (dismissed) is never beyond it", not settings.isExcess(richPupil) and settings.isExcess(teacher))
	var rider = member("Rider One", PASSENGER, 0)
	setCrew([], [rider, member("Rider Two", PASSENGER, 0)])
	check("excess: passengers are no job's crew: never beyond a limit", settings.excessOf(PASSENGER).empty() and not settings.isExcess(rider) and not settings.hasExcess())
	CurrentGame.state.ui[id] = {mk: "yes"}
	settings.loadFromState()
	check("mentor: a saved switch that isn't a bool gives the default", settings.getValue(mk) == false)
	CurrentGame.state.ui[id] = parse_json(to_json({mk: true}))
	settings.loadFromState()
	check("mentor: a saved switch comes back through JSON as a bool", settings.getValue(mk) == true)
	CurrentGame.state.ui = {}
	settings.loadFromState()
	setCrew([], [])

	# The texts (i18n/en.po), also in a language without them (Godot's fallback, en)
	var textKeys = [load(MENU_SCRIPT)._CHEAP_HIRE_ALERT, load(MENU_SCRIPT)._CHEAP_HIRE_SETTINGS_TOOLTIP, load(HIRE_TAB_SCRIPT)._CHEAP_HIRE_LIMIT_TOOLTIP, load(HIRE_TAB_SCRIPT)._CHEAP_HIRE_FULL_TOOLTIP, load(HIRE_TAB_SCRIPT)._CHEAP_HIRE_HIRED_TOOLTIP, load(HIRE_TAB_SCRIPT)._CHEAP_HIRE_BADGE_TEXT, load(HIRE_TAB_SCRIPT)._CHEAP_HIRE_MENTOR_TOOLTIP, load(HIRE_TAB_SCRIPT)._CHEAP_HIRE_MENTOR_BADGE, load(HIRE_TAB_SCRIPT)._CHEAP_HIRE_MENTOR_LIMIT, load(CREW_TAB_SCRIPT)._CHEAP_HIRE_MENTOR_TEXT, load(CREW_TAB_SCRIPT)._CHEAP_HIRE_MENTOR_SLOT_TEXT, load(CREW_TAB_SCRIPT)._CHEAP_HIRE_EXCESS_TEXT, load(UI_SCRIPT).GROUP_LABEL, load(UI_SCRIPT).CREW_LIMIT_VALUE, load(UI_SCRIPT).MENTOR_LIMIT]
	for key in model.SETTINGS:
		textKeys.append(model.SETTINGS[key].label)
	var translated = true
	for key in textKeys:
		translated = translated and tr(key) != key
	check("the mod's texts are translated", translated, textKeys)
	TranslationServer.set_locale("fr")
	translated = true
	for key in textKeys:
		translated = translated and tr(key) != key
	check("a language without them shows the English texts", translated)
	TranslationServer.set_locale("en")

	# The Hire screen (HireScreen.gd), with the station menu beside it.
	var cheapPilot = member("Cheap Pilot", PILOT, top - 100)
	var edgeMechanic = member("Edge Mechanic", MECHANIC, top)
	var dearPilot = member("Dear Pilot", PILOT, top + 100)
	setCrew([dearPilot, cheapPilot, edgeMechanic], []) # not in salary order, as CrewPerfectSort would sort it
	var tab = hireTab()
	var beside = make()
	get_tree().notification(MainLoop.NOTIFICATION_WM_MOUSE_ENTER)
	yield(get_tree(), "physics_frame")
	tab.visible = true
	yield(frames(2), "completed")
	var e = hireEntry(tab, cheapPilot)
	var badge = badgeOf(tab, e)
	check("a cheap hire's entry has a visible badge", badge != null and badge.visible)
	if badge != null:
		check("above the values, right-aligned with them, one grid row gap above the details, at its minimum size", placed(badge, e), placement(badge, e))
		check("inside the entry, in the empty band above the details", badge.rect_global_position.y >= e.rect_global_position.y, "%s, entry at %s" % [badge.rect_global_position, e.rect_global_position])
		var label = badge.get_child(0) if badge.get_child_count() > 0 else null
		check("reading the capitals of the mod's name, then how many of that job I've hired out of its crew limit", label is Label and label.text == badgeText(tab, e), letters(tab, e))
		check("in the Hire button's font color times the entry's colorBetter", label is Label and label.get_color("font_color").is_equal_approx(HIRE_FONT_COLOR * e.colorBetter))
		var frame = tab.theme.get_stylebox("normal", "Button")
		var copy = badge.get_stylebox("panel")
		check("its frame is a copy of the Hire button's, its border in the entry's colorBetter", copy is StyleBoxFlat and copy != frame and copy.border_color == e.colorBetter and copy.bg_color == frame.bg_color and copy.corner_radius_top_left == frame.corner_radius_top_left and copy.corner_radius_bottom_right == frame.corner_radius_bottom_right and copy.content_margin_left == frame.content_margin_left)
		check("and the theme's frame is left as it was", frame.border_color == HIRE_FRAME_BORDER)
		check("it lets the mouse through to the list (the wheel) and still gets the mouse's enter and exit", badge.mouse_filter == Control.MOUSE_FILTER_PASS)
		var hovered = shownTip(tab, e)
		check("moving the mouse over it shows the game's tooltip, giving the limit for their job, in the game's language, and how many of that job I've hired out of its crew limit", hovered == limitTip(tab, PILOT_EN, top) + "\n" + hiredLine(tab, e), hovered)
		check("the game's tooltip took over its hint_tooltip, so Godot's own (off screen in the released game) shows nothing", badge.hint_tooltip == "", badge.hint_tooltip)
		check("moving the mouse away hides the game's tooltip", not e.get_node("PlaySoundsOnTheseButtons").tooltipPosition.visible)
		# A gamepad shows no hover: the tooltip shows while the entry's Hire button, where the D-pad lands, has the focus.
		var tooltips = e.get_node("PlaySoundsOnTheseButtons")
		e.hireButton.grab_focus()
		var keyFocus = tooltips.tooltipPosition.visible
		e.hireButton.release_focus()
		Settings.controlScheme = Settings.control.gamepad
		e.hireButton.grab_focus()
		var padShown = tooltips.tooltipLabel.text if tooltips.tooltipPosition.visible else "(no tooltip)"
		e.hireButton.release_focus()
		var padHidden = not tooltips.tooltipPosition.visible
		var plain = hireEntry(tab, dearPilot)
		var plainTips = plain.get_node("PlaySoundsOnTheseButtons") if plain != null else null
		if plain != null:
			plain.hireButton.grab_focus()
		var plainShown = plainTips != null and plainTips.tooltipPosition.visible
		if plain != null:
			plain.hireButton.release_focus()
		Settings.controlScheme = Settings.control.keyMouse
		check("gamepad: with keyboard and mouse, focusing the entry's Hire button shows no tooltip", not keyFocus)
		check("gamepad: with a gamepad, it shows the badge's tooltip while the Hire button has the focus", padShown == hovered, padShown)
		check("gamepad: and hides it when the button loses the focus", padHidden)
		check("gamepad: an entry without a badge shows none", plain != null and unbadged(tab, plain) and not plainShown)
	check("the Hire button is the game's: no color override, no tooltip", untouched(e))
	check("and the entry is as tall as one without a badge", e != null and hireEntry(tab, dearPilot) != null and is_equal_approx(e.rect_size.y, hireEntry(tab, dearPilot).rect_size.y))
	e = hireEntry(tab, edgeMechanic)
	check("a hire at exactly the limit has a badge too, with their own job's limit", badged(tab, e, tr(MECHANIC), top), tip(tab, e))
	e = hireEntry(tab, dearPilot)
	check("a hire above the limit has none", unbadged(tab, e) and untouched(e), tip(tab, e))
	check("someone has a badge, and the menu is marked", entry(beside) != KEY, entry(beside))
	if hasMod("CrewPerfectSort"):
		var order = []
		for child in tab.hireableCrew.get_children():
			if not child.is_queued_for_deletion():
				order.append(child.salary)
		var sorted = order.duplicate()
		sorted.sort()
		check("with CrewPerfectSort the list is sorted by salary, and the badges stay", order == sorted and badged(tab, hireEntry(tab, cheapPilot), PILOT_EN, top) and unbadged(tab, hireEntry(tab, dearPilot)), order)
		evaChecks()

	# A new day: the game keeps the entries of those still for hire, and the mod judges them again.
	var hiredPilot = member("Hired Pilot", PILOT, h)
	var kept = hireEntry(tab, dearPilot)
	day([cheapPilot, dearPilot], [hiredPilot])
	e = hireEntry(tab, dearPilot)
	check("a new day judges a kept entry again: my better-paid pilot raises the pilots' limit and gives it a badge", e == kept and badged(tab, e, PILOT_EN, capped(h)), tip(tab, e))
	e = hireEntry(tab, cheapPilot)
	check("an entry with a badge kept to the next day still has exactly one, with the new limit", e != null and panels(e) == 1 and badged(tab, e, PILOT_EN, capped(h)), tip(tab, e))
	setCrew([cheapPilot, dearPilot], [])
	CurrentGame.emit_signal("employmentChanged")
	e = hireEntry(tab, dearPilot)
	check("firing that pilot (employmentChanged) hides its badge", unbadged(tab, e), tip(tab, e))

	# Hiring on the Hire screen (HireableCrew.gd hire: CurrentGame.hireCrewmember, then fillCrew).
	var pilotA = member("Pilot A", PILOT, top + 100)
	var pilotB = member("Pilot B", PILOT, top + 200)
	day([pilotA, pilotB])
	check("nobody counts: no entry has a badge, and the menu isn't marked", unbadged(tab, hireEntry(tab, pilotA)) and unbadged(tab, hireEntry(tab, pilotB)) and entry(beside) == KEY, entry(beside))
	tab.hire(pilotB)
	yield(frames(1), "completed") # Pilot A's entry is new this frame: its containers lay it out at the frame's end
	e = hireEntry(tab, pilotA)
	check("hiring the better-paid pilot there gives the other a badge, with the new limit", badged(tab, e, PILOT_EN, capped(top + 200)), tip(tab, e))

	# A setting changed (settingsChanged) applies at once: a hire between the old and the new limit flips.
	var between = member("Between Pilot", PILOT, (t + newT) / 2.0)
	day([between])
	e = hireEntry(tab, between)
	var hadBadge = not unbadged(tab, e)
	settings.setValue("salaryThreshold", newT)
	check("changing the threshold shows or hides the badge at once", unbadged(tab, e) == hadBadge, tip(tab, e))
	settings.setValue("salaryThreshold", th.default)
	check("and changing it back undoes it", unbadged(tab, e) != hadBadge, tip(tab, e))
	CurrentGame.state.ui = {}
	settings.loadFromState()

	# A full job: the badge says so, with my best-paid salary there; with room again, it gives the limit.
	if cl.min <= 1 and cl.max >= 2:
		var cheaperPilot = member("Cheaper Pilot", PILOT, h - 100)
		day([cheaperPilot], [hiredPilot])
		yield(frames(1), "completed") # a new entry, laid out at the frame's end
		e = hireEntry(tab, cheaperPilot)
		var wide = badgeOf(tab, e).rect_size.x if badgeOf(tab, e) != null else 0.0
		var wideText = letters(tab, e)
		settings.setValue(CREW_LIMIT, 1, PILOT)
		check("in a full job, a cheaper hire's badge tells the job is full, with my best-paid salary there", badgedWith(tab, e, fullTip(tab, PILOT_EN, h)), tip(tab, e))
		check("and, on a second line, that I've hired 1 pilot out of 1", tip(tab, e).ends_with("\n" + tr(tab._CHEAP_HIRE_HIRED_TOOLTIP) % [1, 1]), tip(tab, e))
		yield(frames(1), "completed") # the controls' deferred minimum size updates
		badge = badgeOf(tab, e)
		check("the badge's shorter text (the lower crew limit) shrinks it: at its minimum size, still right-aligned with the values, one grid row gap above them", badge != null and placed(badge, e), placement(badge, e) if badge != null else "(no badge)")
		if badge != null and badge.rect_size.x >= wide:
			note("the badge got no narrower with the lower crew limit (%s, %s wide, then %s, %s wide): the shrink isn't checked" % [wideText, wide, letters(tab, e), badge.rect_size.x])
		settings.setValue(CREW_LIMIT, 2, PILOT)
		check("with room in the job again, the badge gives the limit", badged(tab, e, PILOT_EN, capped(h)), tip(tab, e))
		check("and that I've hired 1 out of 2", tip(tab, e).ends_with("\n" + tr(tab._CHEAP_HIRE_HIRED_TOOLTIP) % [1, 2]), tip(tab, e))
		CurrentGame.state.ui = {}
		settings.loadFromState()
		day([cheaperPilot], [hiredPilot, benched(member("Benched Pilot", PILOT, h - 500)), onLeave(member("Away Pilot", PILOT, h - 400))])
		yield(frames(1), "completed")
		e = hireEntry(tab, cheaperPilot)
		check("benched and on-leave pilots count in that line and on the badge too, out of the default limit", tip(tab, e).ends_with("\n" + tr(tab._CHEAP_HIRE_HIRED_TOOLTIP) % [3, cl.default]) and letters(tab, e) == tr(tab._CHEAP_HIRE_BADGE_TEXT) % [initials(), 3, cl.default], tip(tab, e))
	else:
		note("the crew limit's range doesn't reach from 1 to 2: the full job's badge isn't checked")

	day([cheapPilot])
	yield(frames(1), "completed") # a new entry, laid out at the frame's end
	TranslationServer.set_locale("de")
	e = hireEntry(tab, cheapPilot)
	check("after a language change the badge's tooltip names the job in the new language", badged(tab, e, PILOT_DE, top), tip(tab, e))
	TranslationServer.set_locale("en")
	yield(frames(2), "completed")

	# Mentor hiring on the Hire screen.
	var mPupil = member("Mentor Pupil", PILOT, 1000); mPupil.talent = 0.1
	var mTeacher = member("Mentor Teacher", PILOT, 9000); mTeacher.talent = 0.4
	var mKeen = member("Mentor Keen", PILOT, 30000); mKeen.talent = 0.75
	settings.setValue(CREW_LIMIT, 2, PILOT)
	settings.setValue("mentorHiring", true)
	day([mKeen], [mPupil, mTeacher])
	yield(frames(1), "completed")
	e = hireEntry(tab, mKeen)
	var mLimit = tr(tab._CHEAP_HIRE_MENTOR_LIMIT) % "2"
	var mentorText = tr(tab._CHEAP_HIRE_MENTOR_BADGE) % (tr(tab._CHEAP_HIRE_BADGE_TEXT) % [initials(), 2, mLimit])
	check("mentor: a better mentor gets a badge reading the counts out of the limit +1, then Mentor", badgeOf(tab, e) != null and badgeOf(tab, e).visible and letters(tab, e) == mentorText, letters(tab, e))
	var mentorTip = tr(tab._CHEAP_HIRE_MENTOR_TOOLTIP) % [PILOT_EN, 75, 40] + "\n" + tr(tab._CHEAP_HIRE_HIRED_TOOLTIP) % [2, mLimit]
	check("mentor: its tooltip gives both Educations and the counts, without a salary line", shownTip(tab, e) == mentorTip, tip(tab, e))
	check("mentor: the menu is marked", entry(beside) != KEY, entry(beside))
	var mTwin = member("Mentor Twin", PILOT, 1000); mTwin.talent = mTeacher.talent
	day([mKeen], [mPupil, mTwin, mTeacher])
	yield(frames(1), "completed")
	e = hireEntry(tab, mKeen)
	check("mentor: in a job without a mentor (two tied at the top), a better mentor's tooltip compares them with the most educated", settings.mentorOf(PILOT) == null and shownTip(tab, e).begins_with(tr(tab._CHEAP_HIRE_MENTOR_TOOLTIP) % [PILOT_EN, 75, 40] + "\n"), tip(tab, e))
	var mCheap = member("Mentor Cheap", PILOT, 1050); mCheap.talent = 0.05
	day([mKeen, mCheap], [mPupil, mTeacher])
	yield(frames(1), "completed")
	var ce = hireEntry(tab, mCheap)
	check("mentor: a cheap hire is judged by the best-paid but the mentor, its badge reads the limit +1", letters(tab, ce) == tr(tab._CHEAP_HIRE_BADGE_TEXT) % [initials(), 2, mLimit] and shownTip(tab, ce) == limitTip(tab, PILOT_EN, max(t, 1000 * (1.0 + tol))) + "\n" + tr(tab._CHEAP_HIRE_HIRED_TOOLTIP) % [2, mLimit], tip(tab, ce))
	# under a threshold above the mentor's salary, a hire earning more than the mentor doesn't count.
	var mDear = member("Mentor Dear", PILOT, mTeacher.salary + 500); mDear.talent = 0.05
	settings.setValue("salaryThreshold", th.max)
	day([mDear], [mPupil, mTeacher])
	yield(frames(1), "completed")
	check("mentor: a hire earning more than the mentor, under the threshold, gets no badge, and the menu isn't marked", th.max >= mDear.salary and unbadged(tab, hireEntry(tab, mDear)) and entry(beside) == KEY, entry(beside))
	day([mKeen, mCheap, mDear], [mPupil, mTeacher])
	yield(frames(1), "completed")
	ce = hireEntry(tab, mCheap)
	check("mentor: a cheap hire's tooltip gives the mentor's salary as the limit", shownTip(tab, ce) == limitTip(tab, PILOT_EN, mTeacher.salary) + "\n" + tr(tab._CHEAP_HIRE_HIRED_TOOLTIP) % [2, mLimit], tip(tab, ce))
	settings.setValue("salaryThreshold", th.default)
	e = hireEntry(tab, mKeen)
	settings.setValue("mentorHiring", false)
	check("mentor: switched off, the mentor's badge goes, and the job is full again, judged by the mentor's salary", unbadged(tab, e) and shownTip(tab, ce) == fullTip(tab, PILOT_EN, 9000) + "\n" + tr(tab._CHEAP_HIRE_HIRED_TOOLTIP) % [2, "2"], [tip(tab, e), tip(tab, ce)])
	# a dismissal puts that crew member back on the game's hire list (getAvailableCrew); the Hire screen lists
	# them at once (employmentChanged), badged where they count, as the menu marks them.
	settings.setValue("mentorHiring", true)
	day([mCheap], [mPupil, mTeacher, mKeen])
	yield(frames(1), "completed")
	check("dismissal: once hired, the better mentor is off the Hire screen", hireEntry(tab, mKeen) == null)
	setCrew([mCheap, mKeen], [mPupil, mTeacher])
	CurrentGame.emit_signal("employmentChanged")
	yield(frames(1), "completed")
	var back = hireEntry(tab, mKeen)
	check("dismissal: dismissed, they are on the Hire screen again at once, badged as a better mentor, and the menu is marked", back != null and badgeOf(tab, back) != null and badgeOf(tab, back).visible and letters(tab, back) == mentorText and entry(beside) != KEY, [letters(tab, back) if back != null else "(no entry)", entry(beside)])
	check("dismissal: the other entries are kept, one each", hireEntry(tab, mCheap) == ce and tab.hireableCrew.get_child_count() == 2, tab.hireableCrew.get_child_count())
	CurrentGame.state.ui = {}
	settings.loadFromState()
	setCrew([], [])
	yield(frames(2), "completed")

	for node in [tab, beside]:
		node.queue_free()
	setCrew([], [])
	yield(frames(2), "completed")

	# Your Crew (YourCrewScreen.gd): each job's mentor gets a badge left of their Education.
	var yPupil = member("Your Pupil", PILOT, 1000); yPupil.talent = 0.1
	var yTeacher = member("Your Teacher", PILOT, 9000); yTeacher.talent = 0.4
	var yKeen = member("Your Keen", PILOT, 30000); yKeen.talent = 0.8
	var yMentor = member("Your Mechanic", MECHANIC, 1000); yMentor.talent = 0.6
	var yDear = member("Your Dear", MECHANIC, 5000); yDear.talent = 0.3
	var yPassenger = member("Your Passenger", "CREW_OCCUPATION_PASSENGER", 0); yPassenger.talent = 0.9
	for m in [yPupil, yTeacher, yKeen, yMentor, yDear, yPassenger]:
		m["active"] = true # a benched entry's Active switch asks the player's ship how many it seats
	settings.setValue(CREW_LIMIT, 2, PILOT)
	setCrew([], [yPupil, yTeacher, yMentor, yDear, yPassenger])
	var levels = Translation.new() # Education levels as short as the game's English ones
	levels.locale = "en"
	for i in range(CurrentGame.talentLevels.size()):
		levels.add_message(CurrentGame.talentLevels[i], ["None", "Basic", "High", "Master"][i])
	TranslationServer.add_translation(levels)
	var yc = yourCrewTab()
	yield(frames(1), "completed")
	yc.visible = true
	yield(frames(3), "completed")
	check("your crew: with the switch off, nobody has a mentor badge", crewEntry(yc, yTeacher) != null and mentorKey(yc, yTeacher) == "" and mentorKey(yc, yMentor) == "", [mentorKey(yc, yTeacher), mentorKey(yc, yMentor)])
	var everyone = [yPupil, yTeacher, yMentor, yDear, yPassenger]
	check("your crew: every job within its limit, nobody has an excess badge", excessShown(yc, everyone).empty(), excessShown(yc, everyone))
	settings.setValue(CREW_LIMIT, 1, PILOT)
	yield(frames(2), "completed")
	var xe = crewEntry(yc, yTeacher)
	var xb = excessBadge(yc, xe)
	check("your crew: a crew limit lowered below the pilots hired gives their best-paid an excess badge, and nobody else", excessShown(yc, everyone) == [yTeacher.fullName] and excessKey(yc, yTeacher) == yc._CHEAP_HIRE_EXCESS_TEXT and tr(yc._CHEAP_HIRE_EXCESS_TEXT) != yc._CHEAP_HIRE_EXCESS_TEXT, excessShown(yc, everyone))
	if xb != null:
		check("your crew: the excess badge is left of the salary, one column gap from its text, centred on its row, at its minimum size", xe.salaryNode.text != "" and placedLeftOf(xb, xe.salaryNode), placementLeftOf(xb, xe.salaryNode))
		var xLabel = xb.get_child(0)
		check("your crew: in the red of a worse stat: the Hire button's font color times colorWorse, a copy of its frame with a colorWorse border", xLabel.get_color("font_color").is_equal_approx(HIRE_FONT_COLOR * xe.colorWorse) and xb.get_stylebox("panel") is StyleBoxFlat and xb.get_stylebox("panel").border_color == xe.colorWorse and yc.theme.get_stylebox("normal", "Button").border_color == HIRE_FRAME_BORDER)
		check("your crew: it takes no mouse", xb.mouse_filter == Control.MOUSE_FILTER_IGNORE)
	settings.setValue(CREW_LIMIT, 2, PILOT)
	check("your crew: the limit raised back, the badge hides", excessShown(yc, everyone).empty(), excessShown(yc, everyone))
	settings.setValue("mentorHiring", true)
	yield(frames(2), "completed")
	var te = crewEntry(yc, yTeacher)
	var tb = mentorBadge(yc, te)
	check("your crew: switched on, the pilots' mentor, also their best-paid, reads Mentor +1", mentorKey(yc, yTeacher) == yc._CHEAP_HIRE_MENTOR_SLOT_TEXT and tr(yc._CHEAP_HIRE_MENTOR_SLOT_TEXT) != yc._CHEAP_HIRE_MENTOR_SLOT_TEXT, mentorKey(yc, yTeacher))
	check("your crew: the mechanics' mentor, not their best-paid, reads Mentor", mentorKey(yc, yMentor) == yc._CHEAP_HIRE_MENTOR_TEXT and tr(yc._CHEAP_HIRE_MENTOR_TEXT) != yc._CHEAP_HIRE_MENTOR_TEXT, mentorKey(yc, yMentor))
	check("your crew: nobody else has one, nor the passenger, whatever their Education", mentorKey(yc, yPupil) == "" and mentorKey(yc, yDear) == "" and mentorKey(yc, yPassenger) == "", [mentorKey(yc, yPupil), mentorKey(yc, yDear), mentorKey(yc, yPassenger)])
	if tb != null:
		check("your crew: the badge's Education shows the game's level, set a frame after the entry was made", te.educationNode.text == CurrentGame.translateLevel(yTeacher.talent, CurrentGame.talentLevels), te.educationNode.text)
		check("your crew: left of the Education, one column gap from its text, centred on its row, at its minimum size", mentorPlaced(tb, te), mentorPlacement(tb, te))
		check("your crew: inside the Education value's cell", tb.rect_global_position.x >= te.educationNode.rect_global_position.x, mentorPlacement(tb, te))
		var label = tb.get_child(0)
		check("your crew: the Hire screen badge's look: the Hire button's font color times colorBetter, a copy of its frame with a colorBetter border", label.get_color("font_color").is_equal_approx(HIRE_FONT_COLOR * te.colorBetter) and tb.get_stylebox("panel") is StyleBoxFlat and tb.get_stylebox("panel").border_color == te.colorBetter and yc.theme.get_stylebox("normal", "Button").border_color == HIRE_FRAME_BORDER)
		check("your crew: it takes no mouse", tb.mouse_filter == Control.MOUSE_FILTER_IGNORE)
		te.educationNode.text = "A much longer Education than any level"
		yield(frames(2), "completed")
		check("your crew: a longer Education text moves it left with the text", mentorPlaced(tb, te), mentorPlacement(tb, te))
		te.educationNode.text = CurrentGame.translateLevel(yTeacher.talent, CurrentGame.talentLevels)
		yield(frames(2), "completed")
		check("your crew: and back", mentorPlaced(tb, te), mentorPlacement(tb, te))
	settings.setValue(CREW_LIMIT, 0, PILOT)
	check("your crew: a crew limit of 0 hides the pilots' badge, not the mechanics'", mentorKey(yc, yTeacher) == "" and mentorKey(yc, yMentor) == yc._CHEAP_HIRE_MENTOR_TEXT, [mentorKey(yc, yTeacher), mentorKey(yc, yMentor)])
	check("your crew: and both pilots are beyond it, the former mentor too", excessShown(yc, everyone) == [yPupil.fullName, yTeacher.fullName], excessShown(yc, everyone))
	settings.setValue(CREW_LIMIT, 2, PILOT)
	setCrew([], [yPupil, yTeacher, yKeen, yMentor, yDear, yPassenger])
	CurrentGame.emit_signal("employmentChanged")
	yield(frames(3), "completed")
	check("your crew: hiring a better mentor moves the badge to them (employmentChanged), one badge per job", mentorKey(yc, yKeen) == yc._CHEAP_HIRE_MENTOR_SLOT_TEXT and mentorKey(yc, yTeacher) == "" and mentorKey(yc, yMentor) == yc._CHEAP_HIRE_MENTOR_TEXT, [mentorKey(yc, yKeen), mentorKey(yc, yTeacher), mentorKey(yc, yMentor)])
	var ke = crewEntry(yc, yKeen)
	if ke != null and mentorBadge(yc, ke) != null:
		check("your crew: the new entry's badge is placed once its Education is set", mentorPlaced(mentorBadge(yc, ke), ke), mentorPlacement(mentorBadge(yc, ke), ke))
	var hiredNow = [yPupil, yTeacher, yKeen, yMentor, yDear, yPassenger]
	check("your crew: the mentor's slot keeps three pilots within a crew limit of 2: no excess badge", excessShown(yc, hiredNow).empty(), excessShown(yc, hiredNow))
	# The game raises the others' Education (giveXp), then signals xpChanged: the mentor's lead falls below the minimum.
	var teacherTalent = yTeacher.talent
	yTeacher.talent = yKeen.talent - model.SETTINGS.minMentorLead.default / 2.0
	CurrentGame.emit_signal("xpChanged")
	yield(frames(1), "completed")
	check("your crew: once the Education grows (xpChanged) and the mentor's lead falls below the minimum, their badge goes, and the pilots are one over: the old mentor, their best-paid, gets the excess badge", mentorKey(yc, yKeen) == "" and excessShown(yc, hiredNow) == [yKeen.fullName], [mentorKey(yc, yKeen), excessShown(yc, hiredNow)])
	yTeacher.talent = teacherTalent
	CurrentGame.emit_signal("xpChanged")
	yield(frames(1), "completed")
	check("your crew: back, the mentor's badge is back, with no excess badge", mentorKey(yc, yKeen) == yc._CHEAP_HIRE_MENTOR_SLOT_TEXT and excessShown(yc, hiredNow).empty(), [mentorKey(yc, yKeen), excessShown(yc, hiredNow)])
	settings.setValue(CREW_LIMIT, 1, PILOT)
	check("your crew: lowered to 1, the mentor, the best-paid, is kept: the best-paid but them gets the excess badge", excessShown(yc, hiredNow) == [yTeacher.fullName] and mentorKey(yc, yKeen) == yc._CHEAP_HIRE_MENTOR_SLOT_TEXT, excessShown(yc, hiredNow))
	settings.setValue(CREW_LIMIT, 2, PILOT)
	settings.setValue("mentorHiring", false)
	check("your crew: switched off, every badge hides", mentorKey(yc, yKeen) == "" and mentorKey(yc, yMentor) == "", [mentorKey(yc, yKeen), mentorKey(yc, yMentor)])
	check("your crew: and without the slot the pilots are one over: the former mentor, their best-paid, gets the excess badge", excessShown(yc, hiredNow) == [yKeen.fullName], excessShown(yc, hiredNow))
	yc.queue_free()
	TranslationServer.remove_translation(levels)
	yield(frames(2), "completed")
	CurrentGame.state.ui = {}
	settings.loadFromState()
	setCrew([], [])

	# The settings screen, in a station built as Enceladus.tscn nests it.
	Input.set_use_accumulated_input(false)
	bindGameKeys()
	var probe = Node.new()
	probe.set_script(load("res://harness/unhandled_probe.gd"))
	add_child(probe)
	setCrew([], [])
	var s = station()
	yield(frames(2), "completed")
	check("the Crew entry's Shift badge has the tooltip, which tells about Shift+Click; the entry has none of its own", badgeTip(s.crew) == settingsTip(s.menu) and s.crew.hint_tooltip == "", [badgeTip(s.crew), s.crew.hint_tooltip])
	var german = Translation.new()
	german.locale = "de"
	german.add_message(s.menu._CHEAP_HIRE_SETTINGS_TOOLTIP, SETTINGS_TOOLTIP_DE)
	TranslationServer.add_translation(german)
	TranslationServer.set_locale("de")
	check("after a language change the tooltip is in the new language", badgeTip(s.crew) == SETTINGS_TOOLTIP_DE % [OS.get_scancode_string(KEY_SHIFT), manifestValue("mod_information", "name")], badgeTip(s.crew))
	TranslationServer.set_locale("en")
	check("and back", badgeTip(s.crew) == settingsTip(s.menu), badgeTip(s.crew))

	# The Crew screen's tabs: Hire marked while someone for hire counts, Your Crew while a job has more crew than its
	# limit, the entry in either case; unmarked, a tab's title is its key again, which the TabContainer translates.
	var alert = s.menu._CHEAP_HIRE_ALERT
	check("the Crew screen's tabs keep their keys, and the entry its own, with nobody to look at", tabTitle(s, YOUR_CREW_TAB) == YOUR_CREW_TAB and tabTitle(s, HIRE_TAB) == HIRE_TAB and entry(s.menu) == KEY, [tabTitle(s, YOUR_CREW_TAB), tabTitle(s, HIRE_TAB)])
	var tabHire = member("Cheap Pilot", PILOT, top - 100)
	day([tabHire])
	check("a cheap hire marks the Hire tab and the entry, not Your Crew", tabTitle(s, HIRE_TAB) == tr(alert) % TABS_EN[HIRE_TAB] and tabTitle(s, YOUR_CREW_TAB) == YOUR_CREW_TAB and entry(s.menu) == marked, [tabTitle(s, YOUR_CREW_TAB), tabTitle(s, HIRE_TAB), entry(s.menu)])
	var tabPilots = [member("Hired Pilot", PILOT, h), member("Low Pilot", PILOT, t - 100)]
	settings.setValue(CREW_LIMIT, 1, PILOT)
	day([], tabPilots)
	check("more pilots than their limit, nobody for hire: Your Crew and the entry are marked, not Hire", tabTitle(s, YOUR_CREW_TAB) == tr(alert) % TABS_EN[YOUR_CREW_TAB] and tabTitle(s, HIRE_TAB) == HIRE_TAB and entry(s.menu) == marked, [tabTitle(s, YOUR_CREW_TAB), tabTitle(s, HIRE_TAB), entry(s.menu)])
	var lowHire = member("Lower Pilot", PILOT, t - 200)
	day([lowHire], tabPilots)
	check("both: both tabs and the entry are marked", tabTitle(s, YOUR_CREW_TAB) == tr(alert) % TABS_EN[YOUR_CREW_TAB] and tabTitle(s, HIRE_TAB) == tr(alert) % TABS_EN[HIRE_TAB] and entry(s.menu) == marked, [tabTitle(s, YOUR_CREW_TAB), tabTitle(s, HIRE_TAB), entry(s.menu)])
	TranslationServer.set_locale("de")
	check("after a language change both marked tabs are in the new language", tabTitle(s, YOUR_CREW_TAB) == tr(alert) % TABS_DE[YOUR_CREW_TAB] and tabTitle(s, HIRE_TAB) == tr(alert) % TABS_DE[HIRE_TAB], [tabTitle(s, YOUR_CREW_TAB), tabTitle(s, HIRE_TAB)])
	TranslationServer.set_locale("en")
	settings.setValue(CREW_LIMIT, 2, PILOT)
	check("the limit raised to the pilots hired: Your Crew gets its key back at once, Hire stays marked", tabTitle(s, YOUR_CREW_TAB) == YOUR_CREW_TAB and tabTitle(s, HIRE_TAB) == tr(alert) % TABS_EN[HIRE_TAB], [tabTitle(s, YOUR_CREW_TAB), tabTitle(s, HIRE_TAB)])
	day([])
	check("nobody to look at again: both tabs and the entry have their keys back", tabTitle(s, YOUR_CREW_TAB) == YOUR_CREW_TAB and tabTitle(s, HIRE_TAB) == HIRE_TAB and entry(s.menu) == KEY, [tabTitle(s, YOUR_CREW_TAB), tabTitle(s, HIRE_TAB), entry(s.menu)])
	CurrentGame.state.ui = {}
	settings.loadFromState()
	setCrew([], [])
	click(s.crew, false)
	yield(frames(2), "completed")
	check("a plain click on Crew opens the Crew screen and not the settings", s.crewScreen.opened == 1 and settingsScreen(s) == null, s.crewScreen.opened)
	s.crew.disabled = true
	click(s.crew, true)
	yield(frames(2), "completed")
	check("Shift+Click on a disabled Crew entry does nothing", s.crewScreen.opened == 1 and settingsScreen(s) == null)
	s.crew.disabled = false
	click(s.crew, true)
	yield(frames(5), "completed")
	var screen = settingsScreen(s)
	check("Shift+Click on Crew opens the settings screen", screen != null and screen.visible)
	check("and not the Crew screen", s.crewScreen.opened == 1, s.crewScreen.opened)
	if screen == null:
		return
	check("the settings screen has the Tuning screen's theme and frame", screen.theme == s.tuning.theme and screen.get_stylebox("panel") == s.tuning.get_stylebox("panel"))
	check("and its size and size flags", screen.rect_min_size == s.tuning.rect_min_size and screen.size_flags_horizontal == s.tuning.size_flags_horizontal and screen.size_flags_vertical == s.tuning.size_flags_vertical)
	check("so it opens at the right edge, where Tuning does", is_equal_approx(screen.rect_position.x + screen.rect_size.x, s.screens.rect_size.x) and is_equal_approx(screen.rect_size.x, s.tuning.rect_min_size.x), "%s of %s" % [screen.get_rect(), s.screens.rect_size])
	check("its title is the Crew entry's", screen.get_node("VB/HeaderWithMoney/MarketLabel").text == KEY)
	var g = groups(screen)
	check("two Tuning groups: the settings that are not per job, then the crew limit, one row per job", g.size() == 2 and g[0].get_node("Label").text == load(UI_SCRIPT).GROUP_LABEL and g[1].get_node("Label").text == cl.label, g.size())
	check("in an Items box in the scroll, as the Tuning screen's", screen.get_node_or_null("VB/ScrollContainer/Items") is VBoxContainer)
	var order = []
	for child in screen.get_node("VB").get_children():
		order.append(child.name)
	check("under the header, the description's window, then the groups", order == ["HeaderWithMoney", "WindowMargin", "ScrollContainer"], order)
	var description = screen.get_node_or_null("VB/WindowMargin/Window/MarginContainer/Description")
	var suffix = load(UI_SCRIPT).DESCRIPTION_SUFFIX
	var missing = []
	for key in model.SETTINGS:
		if tr(model.SETTINGS[key].label + suffix) == model.SETTINGS[key].label + suffix:
			missing.append(key)
	check("every setting has a description in i18n/en.po (its label and DESCRIPTION_SUFFIX)", missing.empty(), missing)
	check("on opening, the window shows the first row's description", description is Label and description.autowrap and description.text == th.label + suffix, description.text if description is Label else null)
	var limitRows = groups(screen)[1].get_children() if groups(screen).size() > 1 else []
	for row in limitRows:
		if "tune" in row:
			row.get_node("HSlider").grab_focus()
			break
	yield(frames(1), "completed")
	check("focusing a crew limit row shows the crew limit's description", description is Label and description.text == cl.label + suffix, description.text if description is Label else null)
	# A different crew limit for each job, so each row shows its own, and a different number hired: more pilots than
	# their limit, as many mechanics as theirs, nobody else.
	var step = 0
	for job in CurrentGame.occupations:
		settings.setValue(CREW_LIMIT, clamp(cl.max - step * cl.step, cl.min, cl.max), job)
		step += 1
	var hiredCrew = []
	for i in range(int(settings.getValue(CREW_LIMIT, PILOT)) + 1):
		hiredCrew.append(member("Pilot %d" % i, PILOT, t))
	# The first pilot leads the others by twice the minimum mentor lead's default: the pilots' mentor, with Mentor hiring.
	hiredCrew[0].talent += 2 * model.SETTINGS.minMentorLead.default
	for i in range(int(settings.getValue(CREW_LIMIT, MECHANIC))):
		hiredCrew.append(member("Mechanic %d" % i, MECHANIC, t))
	setCrew([], hiredCrew)
	screen.hide()
	yield(frames(40), "completed")
	click(s.crew, true)
	yield(frames(5), "completed")
	var r = rows(screen)
	var expected = expectedRows(model)
	var labelsOk = r.size() == expected.size()
	var rangesOk = labelsOk
	var valuesOk = labelsOk
	for i in range(min(r.size(), expected.size())):
		var key = expected[i][1]
		var setting = model.SETTINGS[key]
		if setting.get("type") == "bool":
			labelsOk = labelsOk and r[i].get_node("HBoxContainer/Name").text == expected[i][0]
			valuesOk = valuesOk and r[i].get_node("HBoxContainer/Value").pressed == settings.getValue(key)
			continue
		var slider = r[i].get_node("HSlider")
		labelsOk = labelsOk and r[i].get_node("HBoxContainer/Name").text == expected[i][0] and r[i].get_node("HBoxContainer/Unit").text == setting.unit
		rangesOk = rangesOk and is_equal_approx(slider.min_value, settings.toShown(key, setting.min)) and is_equal_approx(slider.max_value, settings.toShown(key, setting.max)) and is_equal_approx(slider.step, settings.toShown(key, setting.step))
		valuesOk = valuesOk and is_equal_approx(slider.value, settings.toShown(key, settings.getValue(key, expected[i][2])))
	check("one Tuning row per setting, a crew-limit row per job, named by its key, with the setting's unit", labelsOk, r.size())
	check("each slider has its setting's range and step, in the units shown", rangesOk)
	check("and starts from the current value, its job's for a crew limit", valuesOk)
	check("the first slider has the focus", r.size() > 0 and r[0].get_node("HSlider").has_focus())
	# A crew limit row's value: how many of its job I've hired, then the limit, as the mod's text puts them.
	var hiredOk = labelsOk
	var othersOk = labelsOk
	var shownValues = []
	for i in range(min(r.size(), expected.size())):
		var key = expected[i][1]
		if model.SETTINGS[key].get("type") == "bool":
			continue
		var valueText = r[i].get_node("HBoxContainer/Value").text
		shownValues.append(valueText)
		if key == CREW_LIMIT:
			var job = expected[i][2]
			hiredOk = hiredOk and valueText == tr(load(UI_SCRIPT).CREW_LIMIT_VALUE) % [hiredCount(job), int(settings.getValue(key, job))]
		else:
			othersOk = othersOk and not "format" in r[i].tune and valueText == CurrentGame.formatThousands(r[i].get_node("HSlider").value)
	check("each crew limit row shows how many of its job I've hired before its limit", hiredOk, shownValues)
	check("and the other rows show their value as the game does", othersOk, shownValues)
	# Its colour: the crew screens' for a worse stat with more hired than the limit, for a better one with as many.
	var colorsOk = labelsOk
	var states = {}
	var colorsShown = []
	for i in range(min(r.size(), expected.size())):
		if expected[i][1] == CREW_LIMIT:
			var job = expected[i][2]
			var limit = settings.getValue(CREW_LIMIT, job)
			var color = r[i].get_node("HBoxContainer/Value").modulate
			colorsShown.append(color)
			colorsOk = colorsOk and color == limitColor(job, limit)
			states[sign(hiredCount(job) - limit)] = true
	check("on opening, a crew limit row's value has the crew screens' worse-stat colour with more of its job hired than its limit, their better-stat colour with as many, and the game's own with fewer", colorsOk, colorsShown)
	if states.size() < 3:
		note("the crew limits don't give a row over, at and under its limit: %s" % [states.keys()])
	var mechanicLimitRow = rowOf(model, CREW_LIMIT, MECHANIC)
	var mechanicLimit = settings.getValue(CREW_LIMIT, MECHANIC)
	if mechanicLimitRow < 0 or mechanicLimitRow >= r.size():
		check("the mechanics' crew limit row is there", false, mechanicLimitRow)
	elif mechanicLimit + cl.step > cl.max or mechanicLimit - cl.step < cl.min:
		note("the crew limit's range has no step above and below the mechanics' limit: its colours aren't checked as the slider moves")
	else:
		var mechanicSlider = r[mechanicLimitRow].get_node("HSlider")
		var mechanicValue = r[mechanicLimitRow].get_node("HBoxContainer/Value")
		mechanicSlider.value = settings.toShown(CREW_LIMIT, mechanicLimit + cl.step)
		check("moving the mechanics' crew limit slider keeps the number hired before the new limit", mechanicValue.text == tr(load(UI_SCRIPT).CREW_LIMIT_VALUE) % [hiredCount(MECHANIC), int(mechanicLimit + cl.step)], mechanicValue.text)
		check("and its colour follows: the game's own with fewer hired than the limit", mechanicValue.modulate == Color(1, 1, 1), mechanicValue.modulate)
		mechanicSlider.value = settings.toShown(CREW_LIMIT, mechanicLimit)
		check("the crew screens' better-stat colour with as many", mechanicValue.modulate == limitColor(MECHANIC, mechanicLimit) and mechanicValue.modulate != Color(1, 1, 1), mechanicValue.modulate)
		mechanicSlider.value = settings.toShown(CREW_LIMIT, mechanicLimit - cl.step)
		check("their worse-stat colour with more", mechanicValue.modulate == limitColor(MECHANIC, mechanicLimit - cl.step) and mechanicValue.modulate != Color(1, 1, 1), mechanicValue.modulate)
	# the mentor switch's row refreshes the crew limit rows.
	var switchRow = rowOf(model, "mentorHiring", null)
	var leadRow = rowOf(model, "minMentorLead", null)
	var pilotLimitRow = rowOf(model, CREW_LIMIT, PILOT)
	if switchRow >= 0 and switchRow < r.size() and leadRow >= 0 and leadRow < r.size() and pilotLimitRow < r.size():
		var pValue = r[pilotLimitRow].get_node("HBoxContainer/Value")
		var pLimit = int(settings.getValue(CREW_LIMIT, PILOT))
		var leadSetting = model.SETTINGS.minMentorLead
		var leadSlider = r[leadRow].get_node("HSlider")
		var leadReset = r[leadRow].get_node("HBoxContainer/Reset")
		var dimmed = load(UI_SCRIPT).DIMMED
		check("lead: its row comes right after the switch's", leadRow == switchRow + 1, [switchRow, leadRow])
		check("lead: with the switch off, its row is dimmed, its slider not editable and its reset button disabled", is_equal_approx(r[leadRow].modulate.a, dimmed) and not leadSlider.editable and leadReset.disabled, [r[leadRow].modulate.a, leadSlider.editable, leadReset.disabled])
		r[switchRow].get_node("HBoxContainer/Value").pressed = true
		yield(frames(1), "completed")
		check("mentor: switching it on stores it, and adds +1 to a job with a mentor", settings.getValue("mentorHiring") == true and pValue.text == tr(load(UI_SCRIPT).CREW_LIMIT_VALUE) % [hiredCount(PILOT), tr(load(UI_SCRIPT).MENTOR_LIMIT) % str(pLimit)], pValue.text)
		check("mentor: and colours it by the limit +1", pValue.modulate == limitColor(PILOT, pLimit + 1), pValue.modulate)
		check("mentor: the description is the switch's", screen._description.text == model.SETTINGS.mentorHiring.label + load(UI_SCRIPT).DESCRIPTION_SUFFIX, screen._description.text)
		check("lead: with the switch on, its row is neither dimmed nor disabled", r[leadRow].modulate.a == 1.0 and leadSlider.editable and not leadReset.disabled, [r[leadRow].modulate.a, leadSlider.editable, leadReset.disabled])
		# The game's switch row sends the value it was built with when it gets the focus again (TuningBoolValue.gd).
		leadSlider.grab_focus()
		yield(frames(1), "completed")
		check("lead: focused, the window shows its description", screen._description.text == leadSetting.label + load(UI_SCRIPT).DESCRIPTION_SUFFIX, screen._description.text)
		r[switchRow].get_node("HBoxContainer/Value").grab_focus()
		yield(frames(1), "completed")
		check("mentor: the switch, focused again, stays on", settings.getValue("mentorHiring") == true and r[switchRow].get_node("HBoxContainer/Value").pressed and r[leadRow].modulate.a == 1.0, settings.getValue("mentorHiring"))
		var aboveLead = 2 * leadSetting.default + leadSetting.step
		if aboveLead <= leadSetting.max:
			leadSlider.value = settings.toShown("minMentorLead", aboveLead)
			yield(frames(1), "completed")
			check("lead: moved above the pilots' lead, stored, and the pilots' row loses the +1, coloured by the limit", is_equal_approx(settings.getValue("minMentorLead"), aboveLead) and pValue.text == tr(load(UI_SCRIPT).CREW_LIMIT_VALUE) % [hiredCount(PILOT), pLimit] and pValue.modulate == limitColor(PILOT, pLimit), pValue.text)
			leadReset.emit_signal("pressed")
			yield(frames(1), "completed")
			check("lead: its reset button puts the default back, and the +1 with it", settings.getValue("minMentorLead") == leadSetting.default and pValue.text == tr(load(UI_SCRIPT).CREW_LIMIT_VALUE) % [hiredCount(PILOT), tr(load(UI_SCRIPT).MENTOR_LIMIT) % str(pLimit)], pValue.text)
		else:
			note("the minimum mentor lead's range ends below twice its default and a step: its slider isn't checked against the pilots' lead")
		r[switchRow].get_node("HBoxContainer/Value").pressed = false
		yield(frames(1), "completed")
		check("mentor: switching it off takes the +1 away", settings.getValue("mentorHiring") == false and pValue.text == tr(load(UI_SCRIPT).CREW_LIMIT_VALUE) % [hiredCount(PILOT), pLimit] and pValue.modulate == limitColor(PILOT, pLimit), pValue.text)
		check("lead: and dims and disables its row again", is_equal_approx(r[leadRow].modulate.a, dimmed) and not leadSlider.editable and leadReset.disabled)
	else:
		check("mentor: the switch's and the minimum mentor lead's rows are there", false, [switchRow, leadRow])
	# The crew limit's rows by the jobs' names, in the language the screen opens in.
	g = groups(screen)
	var orderEn = rowJobs(g[1]) if g.size() > 1 else []
	check("the crew limit's rows are in alphabetical order of the jobs' names, whatever the case", orderEn == jobsByName() and orderEn != CurrentGame.occupations, orderEn)
	screen.hide()
	yield(frames(40), "completed")
	TranslationServer.set_locale("de")
	click(s.crew, true)
	yield(frames(5), "completed")
	g = groups(screen)
	var orderDe = rowJobs(g[1]) if g.size() > 1 else []
	check("opened in another language, they follow its names", orderDe == jobsByName() and orderDe != orderEn, orderDe)
	TranslationServer.set_locale("en")
	CurrentGame.state.ui = {}
	settings.loadFromState()
	screen.hide()
	yield(frames(40), "completed")
	click(s.crew, true)
	yield(frames(5), "completed")
	r = rows(screen)
	check("opening the screen stores nothing", not CurrentGame.state.ui.has(id), CurrentGame.state.ui)
	var toleranceRow = rowOf(model, TOLERANCE, null)
	var pilotRow = rowOf(model, CREW_LIMIT, PILOT)

	# Moving a slider applies at once: a hire between the old and the new limit flips the mark.
	day([member("Pilot", PILOT, (t + newT) / 2.0)])
	var before = entry(s.menu)
	r[0].get_node("HSlider").value = settings.toShown("salaryThreshold", newT)
	check("moving the threshold slider flips the mark at once", entry(s.menu) != before, "%s -> %s" % [before, entry(s.menu)])
	check("and stores the value in the save game", CurrentGame.state.ui.get(id, {}).get("salaryThreshold") == newT, CurrentGame.state.ui)
	# The tolerance changes only my best-paid salary: a hired pilot, paid so that with either tolerance the limit is
	# above the threshold, and a hire between the two limits.
	var paidMore = 2 * newT + 1000
	day([member("Pilot", PILOT, paidMore * (1.0 + (tol + newTol) / 2.0))], [member("Hired Pilot", PILOT, paidMore)])
	before = entry(s.menu)
	if toleranceRow < r.size():
		r[toleranceRow].get_node("HSlider").value = settings.toShown(TOLERANCE, newTol)
	check("moving the tolerance slider flips the mark at once", entry(s.menu) != before, "%s -> %s" % [before, entry(s.menu)])
	check("and stores it as a fraction", is_equal_approx(CurrentGame.state.ui.get(id, {}).get(TOLERANCE, -1.0), newTol), CurrentGame.state.ui)
	r[0].get_node("HBoxContainer/Reset").emit_signal("pressed")
	check("a row's reset button brings the default back, and stores it", settings.getValue("salaryThreshold") == th.default and CurrentGame.state.ui.get(id, {}).get("salaryThreshold") == th.default, settings.getValue("salaryThreshold"))
	# The pilots' crew limit down to the one pilot I have: a hire below the threshold but not below my best-paid there.
	if cl.min <= 1 and cl.max >= 1:
		day([member("Pilot", PILOT, t - 200)], [member("Low Pilot", PILOT, t - 300)])
		before = entry(s.menu)
		if pilotRow < r.size():
			r[pilotRow].get_node("HSlider").value = settings.toShown(CREW_LIMIT, 1)
		check("moving the pilots' crew limit slider flips the mark at once", entry(s.menu) != before, "%s -> %s" % [before, entry(s.menu)])
		var stored = CurrentGame.state.ui.get(id, {}).get(CREW_LIMIT, {})
		check("and stores it for the pilots only", stored is Dictionary and stored.get(PILOT) == 1 and stored.get(MECHANIC) == cl.default and settings.getValue(CREW_LIMIT, MECHANIC) == cl.default, stored)
	else:
		note("the crew limit's range doesn't hold 1: its slider isn't checked")

	# Closing, as the game's screens close: Esc, or the controller's B or Start.
	var unhandled = probe.count
	yield(tap(escKey()), "completed")
	check("Esc is handled by the screen, so the pause menu doesn't get it", probe.count == unhandled, probe.count - unhandled)
	yield(frames(40), "completed")
	check("and closes it after the game's fade", not screen.visible)
	check("the focus goes back to the Crew entry", s.crew.has_focus())
	yield(tap(escKey()), "completed")
	check("control: with no screen open, Esc reaches the pause menu", probe.count == unhandled + 1, probe.count - unhandled)
	click(s.crew, true)
	yield(frames(5), "completed")
	check("Shift+Click opens it again", screen.visible and settingsScreen(s) == screen and screen.get_node("Shower").current_animation == "show")
	yield(tap(joyButton(JOY_BUTTON_1)), "completed")
	yield(frames(40), "completed")
	check("the controller's B button closes it", not screen.visible)
	click(s.crew, true)
	yield(frames(5), "completed")
	var opening = screen.visible and screen.get_node("Shower").current_animation == "show"
	yield(tap(joyButton(JOY_START)), "completed")
	yield(frames(40), "completed")
	check("and so does its Start button", opening and not screen.visible)
	click(s.crew, true)
	yield(frames(5), "completed")
	opening = screen.visible and screen.get_node("Shower").current_animation == "show"
	s.logs.grab_focus()
	yield(frames(40), "completed")
	check("focusing another menu entry hides it, as it hides the game's screens", opening and not screen.visible)

	# With a gamepad: the Shift badge reads the gamepad twin while the game is played with one, and PAD_BUTTON pressed on
	# the highlighted entry while PAD_MODIFIER is held opens the settings, as Shift+Click does (Badge.gd).
	var shiftBadge = s.menu._cheapHireShiftBadge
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
	var padExpected = tr(s.menu._CHEAP_HIRE_SETTINGS_TOOLTIP_PAD) % [shiftBadge.PAD_BUTTON_NAME, shiftBadge.PAD_MODIFIER_NAME, manifestValue("mod_information", "name")]
	check("gamepad: its tooltip tells about the gamepad twin with a gamepad, and about Shift+Click again with keyboard and mouse", padTip == padExpected and keyTip == settingsTip(s.menu) and tr(s.menu._CHEAP_HIRE_SETTINGS_TOOLTIP_PAD) != s.menu._CHEAP_HIRE_SETTINGS_TOOLTIP_PAD, [padTip, keyTip])
	TranslationServer.set_locale("de")
	var germanTip = shiftBadge.hint_tooltip
	TranslationServer.set_locale("en")
	check("the badge's tooltip follows a change of language by itself, and back", germanTip == SETTINGS_TOOLTIP_DE % [keyText, manifestValue("mod_information", "name")] and shiftBadge.hint_tooltip == settingsTip(s.menu), [germanTip, shiftBadge.hint_tooltip])
	# A gamepad shows no hover: with one, the badge's tooltip shows while the entry, where the D-pad lands, has the focus.
	shiftBadgeTipChecks("tooltip", s.crew, s.logs, s.menu.get_node("PlaySoundsOnTheseButtons"), settingsTip(s.menu), padExpected, true)
	Settings.controlScheme = Settings.control.gamepad
	var opened = s.crewScreen.opened
	s.crew.grab_focus()
	yield(tapJoy(padButton), "completed")
	yield(frames(5), "completed")
	check("gamepad: PAD_BUTTON alone on the highlighted entry does nothing", not screen.visible and s.crewScreen.opened == opened)
	yield(holdJoy(padModifier, true), "completed")
	s.crew.disabled = true
	yield(tapJoy(padButton), "completed")
	yield(frames(5), "completed")
	check("gamepad: PAD_MODIFIER+PAD_BUTTON on a disabled entry does nothing", not screen.visible and s.crewScreen.opened == opened)
	s.crew.disabled = false
	s.logs.grab_focus()
	yield(tapJoy(padButton), "completed")
	yield(frames(5), "completed")
	check("gamepad: PAD_MODIFIER+PAD_BUTTON with another entry highlighted doesn't open these settings", not screen.visible and s.crewScreen.opened == opened)
	s.crew.grab_focus()
	yield(tapJoy(padButton), "completed")
	yield(frames(5), "completed")
	check("gamepad: PAD_MODIFIER+PAD_BUTTON on the highlighted Crew entry opens the settings, not the Crew screen", screen.visible and screen.get_node("Shower").current_animation == "show" and s.crewScreen.opened == opened)
	yield(holdJoy(padModifier, false), "completed")
	yield(tapJoy(JOY_BUTTON_1), "completed")
	yield(frames(40), "completed")
	check("gamepad: B closes them, and the entry is highlighted again", not screen.visible and s.crew.has_focus())
	Settings.controlScheme = Settings.control.keyMouse

	# After a save and a load (CurrentGame writes the state as JSON and reads it back), a new station has the values.
	settings.setValue("salaryThreshold", newT)
	settings.setValue(CREW_LIMIT, newLimit, PILOT)
	CurrentGame.state = parse_json(to_json(CurrentGame.state))
	# What another save game would leave in the shared instance.
	settings.cfg.salaryThreshold = th.default
	settings.cfg.crewLimit[PILOT] = cl.default
	freeStation(s)
	yield(frames(1), "completed")
	s = station()
	yield(frames(2), "completed")
	check("after a save and a load, a new station uses the saved values", settings.getValue("salaryThreshold") == newT and settings.getValue(CREW_LIMIT, PILOT) == newLimit and settings.getValue(CREW_LIMIT, MECHANIC) == cl.default, [settings.getValue("salaryThreshold"), settings.getValue(CREW_LIMIT, PILOT)])
	click(s.crew, true)
	yield(frames(5), "completed")
	screen = settingsScreen(s)
	r = rows(screen) if screen != null else []
	check("and the settings screen opens on them", r.size() > pilotRow and is_equal_approx(r[0].get_node("HSlider").value, settings.toShown("salaryThreshold", newT)) and is_equal_approx(r[pilotRow].get_node("HSlider").value, settings.toShown(CREW_LIMIT, newLimit)))
	freeStation(s)
	yield(frames(1), "completed")

	s = station(false)
	yield(frames(2), "completed")
	check("without a Tuning screen there is no tooltip", s.crew.hint_tooltip == "", s.crew.hint_tooltip)
	click(s.crew, true)
	yield(frames(2), "completed")
	check("and Shift+Click is a plain click", s.crewScreen.opened == 1 and settingsScreen(s) == null, s.crewScreen.opened)
