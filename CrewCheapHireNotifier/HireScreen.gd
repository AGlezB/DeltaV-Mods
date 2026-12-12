extends "res://enceladus/HireableCrew.gd"

# The Hire screen: everyone who counts (the settings model's isCheapHire and isBetterMentor, the rules that mark the
# station menu's Crew entry) gets a badge above the values of their entry's details, right-aligned with them: the
# capitals of the mod's name and how many crew members with their job you have hired out of its limit, then, for a
# better mentor, a word saying so, in an outline. Its tooltip gives the salary limit for their job, or tells that the
# job is full, for a cheap hire; their Education against your highest, for a better mentor; and those two numbers in
# words.

# The settings and the rules: their model, shared with the station menu and the settings screen.
const CrewCheapHireNotifier = preload("res://CrewCheapHireNotifier/Settings.gd")

# The badge tooltip's first line, translation keys of i18n/en.po; the first %s is the job, in the game's language. The
# second is the limit, or, in a full job (isJobFull), the salary of your best-paid crew member in it.
const _CHEAP_HIRE_LIMIT_TOOLTIP = "CREWCHEAPHIRENOTIFIER_LIMIT_TOOLTIP"
const _CHEAP_HIRE_FULL_TOOLTIP = "CREWCHEAPHIRENOTIFIER_FULL_TOOLTIP"

# The line for a better mentor (isBetterMentor): the %s is the job, the first %d their Education, the second that of
# your most educated crew member in the job (mostEducatedOf, its mentor or not), both in whole percent.
const _CHEAP_HIRE_MENTOR_TOOLTIP = "CREWCHEAPHIRENOTIFIER_MENTOR_TOOLTIP"

# The last line: the %d is how many crew members with the job you have hired (crewCount), the %s its limit
# (_cheapHireLimitText).
const _CHEAP_HIRE_HIRED_TOOLTIP = "CREWCHEAPHIRENOTIFIER_HIRED_TOOLTIP"

# The badge's text, a translation key of i18n/en.po: the first %s is the capitals of the mod's name, the %d how many
# crew members with the job you have hired (crewCount), the second %s its limit (_cheapHireLimitText).
const _CHEAP_HIRE_BADGE_TEXT = "CREWCHEAPHIRENOTIFIER_BADGE"

# The badge's text for a better mentor: the %s is the text above.
const _CHEAP_HIRE_MENTOR_BADGE = "CREWCHEAPHIRENOTIFIER_MENTOR_BADGE"

# A job's limit while it has a mentor slot (hasMentorSlot): the %s is its crew limit, and the text adds the mentor.
const _CHEAP_HIRE_MENTOR_LIMIT = "CREWCHEAPHIRENOTIFIER_MENTOR_LIMIT"

# Education, from 0 to 1, in the percent the mentor's line shows.
const _CHEAP_HIRE_PERCENT = 100

# What follows a salary, as the game writes one (enceladus/CrewBio.gd fillData).
const _CHEAP_HIRE_CURRENCY = " E$"

# The badge's node name in an entry, so that a refresh finds the badge it made.
const _CHEAP_HIRE_BADGE = "CrewCheapHireNotifierBadge"

# The game calls fillCrew on every new day (dayPassed), after a hire and when the screen is first shown, from its hire
# list (CurrentGame.getAvailableCrew), which the station menu judges too. A dismissal puts that crew member back on
# the list while their time for hire lasts, which the game would show only on the next fill: so the list is filled
# again on every change of the crew (employmentChanged), which the game also sends with a hire. A hire or a dismissal
# changes a job's limit and can fill or free the job, and so does a setting. The crew's Education grows after
# dayPassed (daysPassed, grantXpAtStation), and the mentor is judged by it.
func _ready():
	CurrentGame.connect("employmentChanged", self, "fillCrew")
	CurrentGame.connect("xpChanged", self, "_markCheapHires")
	CrewCheapHireNotifier.shared().connect("settingsChanged", self, "_markCheapHires")

# The tooltip holds the job's name already translated.
func _notification(what):
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		_markCheapHires()

func fillCrew():
	.fillCrew()
	_markCheapHires()

# Entries are told apart from other children by `fullName`, as fillCrew does. The game keeps an entry from one day to
# the next, so each is judged again; the game never touches the badge, so hiding it is enough. The badge's text holds
# counts that change, so it is set on every mark; the badge follows its size by itself, narrower as well as wider.
func _markCheapHires():
	if hireableCrew == null:
		return
	var settings = CrewCheapHireNotifier.shared()
	for entry in hireableCrew.get_children():
		if not "fullName" in entry or entry.is_queued_for_deletion() or entry.hireButton == null:
			continue
		var badge = _cheapHireAnchor(entry).get_node_or_null(_CHEAP_HIRE_BADGE)
		var cheap = settings.isCheapHire(entry)
		var mentor = settings.isBetterMentor(entry)
		if cheap or mentor:
			badge = _cheapHireBadge(entry)
			badge.get_child(0).text = _cheapHireBadgeText(settings, entry.occupation, mentor)
			badge.hint_tooltip = _cheapHireTooltip(settings, entry, cheap, mentor)
			badge.visible = true
		elif badge != null:
			badge.visible = false

# The badge's text for a job: the capitals of the mod's name, then how many crew members with the job you have hired
# out of its limit, wrapped in the better mentor's text for one.
func _cheapHireBadgeText(settings, occupation, mentor) -> String:
	var text = tr(_CHEAP_HIRE_BADGE_TEXT) % [_cheapHireInitials(), settings.crewCount(occupation), _cheapHireLimitText(settings, occupation)]
	return tr(_CHEAP_HIRE_MENTOR_BADGE) % text if mentor else text

# A job's limit as the badge and its tooltip show it: its crew limit, a whole number (it comes back from the save as a
# float), with the mentor added while the job has a mentor slot.
func _cheapHireLimitText(settings, occupation) -> String:
	var limit = str(int(settings.getValue("crewLimit", occupation)))
	return tr(_CHEAP_HIRE_MENTOR_LIMIT) % limit if settings.hasMentorSlot(occupation) else limit

# The badge's tooltip for an entry: for a cheap hire, the salary limit, formatted as CrewBio.gd formats a salary,
# rounded down; for a better mentor, their Education against your highest; then how many of the job you have hired out
# of its limit. Each sentence on its own line, as the game's own tooltips are; the tooltip's Label grows with them.
func _cheapHireTooltip(settings, entry, cheap, mentor) -> String:
	var occupation = entry.occupation
	var lines = []
	if cheap and settings.isJobFull(occupation):
		lines.append(tr(_CHEAP_HIRE_FULL_TOOLTIP) % [tr(occupation), CurrentGame.formatThousands(floor(settings.bestPaid(occupation))) + _CHEAP_HIRE_CURRENCY])
	elif cheap:
		lines.append(tr(_CHEAP_HIRE_LIMIT_TOOLTIP) % [tr(occupation), CurrentGame.formatThousands(floor(settings.limitFor(occupation))) + _CHEAP_HIRE_CURRENCY])
	if mentor:
		lines.append(tr(_CHEAP_HIRE_MENTOR_TOOLTIP) % [tr(occupation), _cheapHirePercent(entry.talent), _cheapHirePercent(settings.mostEducatedOf(occupation).talent)])
	lines.append(tr(_CHEAP_HIRE_HIRED_TOOLTIP) % [settings.crewCount(occupation), _cheapHireLimitText(settings, occupation)])
	return PoolStringArray(lines).join("\n")

# An Education in whole percent, rounded down. The game shows Education only as a level (CrewBio.gd, translateLevel),
# too coarse to compare mentors by.
func _cheapHirePercent(education) -> int:
	return int(floor(education * _CHEAP_HIRE_PERCENT))

# What the badge hangs from: the game's fullNameNode, the top value of the entry's details grid, which spans the
# values' column to the grid's right edge, its text right-aligned (CrewBio.tscn). A Label is no container, so it
# leaves the badge where the badge puts itself.
func _cheapHireAnchor(entry):
	return entry.fullNameNode

# The entry's badge (the settings model's entryBadge), made on first use, its text left to _markCheapHires: above the
# values, right-aligned with them. Anchored to the top value's top-right corner, its bottom edge one grid row gap (the
# grid's vseparation) above it, it grows left and up to its minimum size, so it follows the values wherever the layout
# puts them, in the empty band above the details (the portrait sets the entry's height). As a child of the details it
# fades with them in the game's hire animation. It lets the mouse through, so the wheel still scrolls the list, and
# still gets the mouse's enter and exit.
# The tooltip (Badge.gd): the entry's PlaySoundsOnTheseButtons (menu/sfx/PlaySoundsOnTheseButtons.gd) shows it below the
# badge on hover, silently, and reads it again on every hover, so _markCheapHires keeps setting it. With a gamepad, it
# shows while the entry's Hire button has the focus, which the D-pad moves from entry to entry.
func _cheapHireBadge(entry):
	var anchor = _cheapHireAnchor(entry)
	var badge = anchor.get_node_or_null(_CHEAP_HIRE_BADGE)
	if badge != null:
		return badge
	badge = CrewCheapHireNotifier.entryBadge(entry)
	badge.name = _CHEAP_HIRE_BADGE
	var gap = anchor.get_parent().get_constant("vseparation")
	badge.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	badge.margin_left = 0
	badge.margin_right = 0
	badge.margin_top = -gap
	badge.margin_bottom = -gap
	badge.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	badge.grow_vertical = Control.GROW_DIRECTION_BEGIN
	badge.mouse_filter = Control.MOUSE_FILTER_PASS
	anchor.add_child(badge)
	badge.attachTooltip(entry.get_node_or_null("PlaySoundsOnTheseButtons"), entry.hireButton)
	return badge

# The capitals of the mod's name in Mod.manifest.
func _cheapHireInitials() -> String:
	var initials = ""
	for c in CrewCheapHireNotifier.shared().modName():
		if c != c.to_lower():
			initials += c
	return initials
