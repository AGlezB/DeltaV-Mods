extends "res://enceladus/EnceladusMenu.gd"

# The settings (the salary threshold and tolerance, mentor hiring, and the crew limit for each job): their model,
# shared with the settings screen.
const CrewCheapHireNotifier = preload("res://CrewCheapHireNotifier/Settings.gd")

# Translation keys of i18n/en.po. The alert mark: the Crew entry's text while someone cheap is for hire or more crew
# are hired than a job's limit, and a Crew screen tab's title while that tab has someone to look at, whose %s is the
# entry's or the tab's own text in the game's language; and the Shift badge's tooltip, whose first %s is the key to hold
# while clicking the entry, the second the mod's name.
const _CHEAP_HIRE_ALERT = "CREWCHEAPHIRENOTIFIER_ALERT"
const _CHEAP_HIRE_SETTINGS_TOOLTIP = "CREWCHEAPHIRENOTIFIER_SETTINGS_TOOLTIP"

# The same while the game is played with a gamepad (Badge.gd setShiftTooltips): the button to press, the one to hold,
# the mod's name.
const _CHEAP_HIRE_SETTINGS_TOOLTIP_PAD = "CREWCHEAPHIRENOTIFIER_SETTINGS_TOOLTIP_PAD"

# The station's Tuning screen among its right-hand screens (enceladus/Enceladus.tscn), whose frame and place the
# settings screen copies.
const _CHEAP_HIRE_TUNING_SCREEN = "Tuning"

# The station's Crew screen among its right-hand screens (enceladus/Enceladus.tscn), its tabs (enceladus/Crew.tscn: a
# TabContainer) and the two tabs it marks, Your Crew and Hire, whose node names are their titles' translation keys.
const _CHEAP_HIRE_CREW_SCREEN = "Crew"
const _CHEAP_HIRE_CREW_TABS = "TabHintContainer/Tabs"
const _CHEAP_HIRE_YOUR_CREW_TAB = "ENCELADUS_CREW_CURRENT"
const _CHEAP_HIRE_HIRE_TAB = "ENCELADUS_CREW_HIRE"

const _CHEAP_HIRE_SETTINGS_UI = preload("res://CrewCheapHireNotifier/SettingsUI.gd")

# The badges' script: their look, and their tooltip as their only interaction.
const _CHEAP_HIRE_BADGE_SCRIPT = preload("res://CrewCheapHireNotifier/Badge.gd")

var _cheapHireButton = null # the menu's Crew entry
var _cheapHireKey = "" # its text, a translation key
var _cheapHireShiftBadge = null # the Shift badge beside the Crew entry
var _cheapHireSettings = null # the settings screen, made on first use
var _cheapHireScreens = null # the station's container of right-hand screens (enceladus/HidingMarginContainer.gd)
var _cheapHireTuning = null # the station's Tuning screen, whose frame and place the settings screen copies
var _cheapHireModel = null # the settings (Settings.gd), the save game's
var _cheapHireYourCrewTab = null # the Crew screen's Your Crew tab
var _cheapHireHireTab = null # the Crew screen's Hire tab

# The menu's `Crew` button has no script of its own; its text is a translation key that the button translates itself.
func _ready():
	var button = get_node_or_null("Crew")
	if not button is Button:
		return
	_cheapHireButton = button
	_cheapHireKey = button.text
	# The station is built anew after every load and new game, so this is the save game's own settings.
	_cheapHireModel = CrewCheapHireNotifier.shared()
	_cheapHireModel.loadFromState()
	_cheapHireModel.connect("settingsChanged", self, "_updateCheapHire")
	CurrentGame.connect("dayPassed", self, "_updateCheapHire")
	CurrentGame.connect("employmentChanged", self, "_updateCheapHire")
	# The crew's Education grows after dayPassed (daysPassed, grantXpAtStation), and the mentor is judged by it.
	CurrentGame.connect("xpChanged", self, "_updateCheapHire")
	# Enceladus.tscn: the screens container's hideOnFocusOf is "../../HBoxContainer/Options", this menu.
	var screens = get_node_or_null("../../CanvasLayer/MarginContainer")
	var tabs = screens.get_node_or_null(_CHEAP_HIRE_CREW_SCREEN.plus_file(_CHEAP_HIRE_CREW_TABS)) if screens != null else null
	if tabs is TabContainer:
		_cheapHireYourCrewTab = tabs.get_node_or_null(_CHEAP_HIRE_YOUR_CREW_TAB)
		_cheapHireHireTab = tabs.get_node_or_null(_CHEAP_HIRE_HIRE_TAB)
	var tuning = screens.get_node_or_null(_CHEAP_HIRE_TUNING_SCREEN) if screens != null else null
	if screens != null and screens.has_signal("hidefoka") and tuning is Control:
		_cheapHireScreens = screens
		_cheapHireTuning = tuning
		_cheapHireButton.connect("gui_input", self, "_onCrewInput")
		_cheapHireShiftBadge = _makeCheapHireShiftBadge(_cheapHireButton)
	_updateCheapHire()

# A marked entry or tab holds translated text, which the button or the tabs cannot translate again.
func _notification(what):
	if what == NOTIFICATION_TRANSLATION_CHANGED and _cheapHireButton != null:
		_updateCheapHire()

# The alert marks: the Hire tab while someone for hire counts (the Hire screen badges them), Your Crew while more crew
# are hired than a job's limit (the Your Crew screen badges the excess), and the Crew entry in either case. All three
# are set here from the same rules, so they can't disagree, also before the Crew screen is first opened.
func _updateCheapHire():
	var hire = _cheapHireAvailable()
	var excess = _cheapHireModel.hasExcess()
	if hire or excess:
		_cheapHireButton.text = tr(_CHEAP_HIRE_ALERT) % tr(_cheapHireKey)
	else:
		_cheapHireButton.text = _cheapHireKey
	_markCheapHireTab(_cheapHireYourCrewTab, excess)
	_markCheapHireTab(_cheapHireHireTab, hire)

# A tab's title is its node name, a translation key, until set_tab_title sets one, and a Godot 3 TabContainer
# translates whichever it draws: so the key gives the game's own title back.
func _markCheapHireTab(tab, marked):
	if tab == null:
		return
	var title = tr(_CHEAP_HIRE_ALERT) % tr(tab.name) if marked else tab.name
	var tabs = tab.get_parent()
	for index in tabs.get_tab_count():
		if tabs.get_tab_control(index) == tab:
			tabs.set_tab_title(index, title)

# The Shift badge (Badge.gd), in the entry's own frame and font colour, to the right of the entry, the menu's gap
# between entries away (Badge.gd hangBeside). Its tooltip, only where Shift+Click opens the settings, is shown by the
# menu's PlaySoundsOnTheseButtons: on hover, and with a gamepad, which shows no hover, while the entry is highlighted.
func _makeCheapHireShiftBadge(button):
	var badge = _CHEAP_HIRE_BADGE_SCRIPT.new()
	badge.dress(button, OS.get_scancode_string(KEY_SHIFT), _CHEAP_HIRE_BADGE_SCRIPT.PAD_TEXT)
	badge.hangBeside(button, get_constant("separation"))
	badge.attachTooltip(get_node_or_null("PlaySoundsOnTheseButtons"), button)
	badge.setShiftTooltips(_CHEAP_HIRE_SETTINGS_TOOLTIP, _CHEAP_HIRE_SETTINGS_TOOLTIP_PAD, _cheapHireModel.modName())
	return badge

# The rules are the settings model's (isCheapHire, isBetterMentor), so the Hire screen (HireScreen.gd) marks the same
# people.
func _cheapHireAvailable() -> bool:
	for member in CurrentGame.getAvailableCrew():
		if _cheapHireModel.isCheapHire(member) or _cheapHireModel.isBetterMentor(member):
			return true
	return false

# Shift+Click opens the settings instead of the Crew screen, and so does its gamepad twin on the highlighted entry
# (Badge.gd isPadShortcut). A click's gui_input signal comes before the button's own _gui_input, and accepting the
# press there keeps the button from pressing; Badge.gd's PAD_BUTTON does nothing to a button.
func _onCrewInput(event):
	var shiftClick = event is InputEventMouseButton and event.pressed and event.button_index == BUTTON_LEFT and event.shift
	if (shiftClick or _CHEAP_HIRE_BADGE_SCRIPT.isPadShortcut(event)) and not _cheapHireButton.disabled:
		_cheapHireButton.accept_event()
		_openCheapHireSettings()

# As a menu entry opens its screen: the click has focused the entry, which hides the other screens (`hidefoka`);
# hiding them here too covers an entry that already had the focus.
func _openCheapHireSettings():
	if _cheapHireSettings == null:
		_cheapHireSettings = _CHEAP_HIRE_SETTINGS_UI.new()
		_cheapHireSettings.setup(_cheapHireTuning, _cheapHireKey)
		_cheapHireScreens.add_child(_cheapHireSettings)
	_cheapHireScreens.hidefoka()
	_cheapHireSettings.show()
