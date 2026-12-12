extends "res://enceladus/CurrentCrewManagement.gd"

# The Your Crew screen: while mentor hiring applies to a job, its mentor (the settings model's isMentor) gets a badge
# to the left of their Education, reading that they are the mentor, and that they hold the place beyond the job's crew
# limit (hasMentorSlot) while they do. Crew members beyond their job's limit (isExcess) get a badge in the red of a
# worse stat to the left of their salary, reading that they are excess: the player then dismisses them or raises the
# limit.

# The settings and the rules: their model, shared with the station menu, the Hire screen and the settings screen.
const CrewCheapHireNotifier = preload("res://CrewCheapHireNotifier/Settings.gd")

# The mentor badge's text, translation keys of i18n/en.po, which its Label translates by itself: the mentor, and the
# mentor holding the place beyond the crew limit.
const _CHEAP_HIRE_MENTOR_TEXT = "CREWCHEAPHIRENOTIFIER_MENTOR"
const _CHEAP_HIRE_MENTOR_SLOT_TEXT = "CREWCHEAPHIRENOTIFIER_MENTOR_SLOT"

# The excess badge's text, likewise.
const _CHEAP_HIRE_EXCESS_TEXT = "CREWCHEAPHIRENOTIFIER_EXCESS"

# The badges' node names in an entry's Education and salary, so that a refresh finds the badges it made.
const _CHEAP_HIRE_MENTOR_BADGE = "CrewCheapHireNotifierMentor"
const _CHEAP_HIRE_EXCESS_BADGE = "CrewCheapHireNotifierExcess"

# The game calls fillCrew on every change of the crew (employmentChanged) and whenever the screen shows. A setting (the
# switch, the minimum mentor lead, a crew limit) changes who counts as the mentor, whether they hold the place, and who
# is beyond a job's limit. So does Education (xpChanged): everyone else's grows towards the mentor's every day
# (CurrentGame.gd giveXp), so no one overtakes them, but the mentor's lead shrinks, and once it falls below the minimum
# the job has no mentor. Salaries never change once someone is hired.
func _ready():
	CurrentGame.connect("xpChanged", self, "_markCheapHireCrew")
	CrewCheapHireNotifier.shared().connect("settingsChanged", self, "_markCheapHireCrew")

func fillCrew():
	.fillCrew()
	_markCheapHireCrew()

# The game keeps an entry while its crew member stays, and plays the dismissal's animation before it frees one, so each
# is judged again; the game never touches the badges, so hiding them is enough. A dismissed crew member is no longer in
# the crew, so neither the mentor nor beyond a job's limit. Nobody is both: a mentor is never excess.
func _markCheapHireCrew():
	if crewNode == null:
		return
	var settings = CrewCheapHireNotifier.shared()
	for entry in crewNode.get_children():
		if not "educationNode" in entry or entry.educationNode == null or entry.salaryNode == null or entry.is_queued_for_deletion():
			continue
		var mentor = entry.educationNode.get_node_or_null(_CHEAP_HIRE_MENTOR_BADGE)
		if settings.isMentor(entry):
			if mentor == null:
				mentor = _cheapHireValueBadge(entry, entry.educationNode, _CHEAP_HIRE_MENTOR_BADGE, entry.colorBetter)
			mentor.get_child(0).text = _CHEAP_HIRE_MENTOR_SLOT_TEXT if settings.hasMentorSlot(entry.occupation) else _CHEAP_HIRE_MENTOR_TEXT
			mentor.visible = true
			_placeCheapHireBadge(mentor, entry.educationNode)
		elif mentor != null:
			mentor.visible = false
		var excess = entry.salaryNode.get_node_or_null(_CHEAP_HIRE_EXCESS_BADGE)
		if settings.isExcess(entry):
			if excess == null:
				excess = _cheapHireValueBadge(entry, entry.salaryNode, _CHEAP_HIRE_EXCESS_BADGE, entry.colorWorse)
				excess.get_child(0).text = _CHEAP_HIRE_EXCESS_TEXT
			excess.visible = true
			_placeCheapHireBadge(excess, entry.salaryNode)
		elif excess != null:
			excess.visible = false

# A badge (the settings model's entryBadge, in `color`) named `nodeName` in one of the entry's values, `label`, left of
# its text; its text left to _markCheapHireCrew. The value is a Label spanning the values' column to the details grid's
# right edge, its text right-aligned (CrewBio.tscn), and a Label is no container, so it leaves the badge where the badge
# puts itself: anchored to the middle of the Label's right side, the badge grows left, up and down to its minimum size,
# centred on the row. The game sets the text a frame after it fills an entry, and a Label redraws on every change of its
# text, language or visibility, so the badge is placed again on each redraw (`draw`). It takes no mouse, so the wheel
# still scrolls the list.
func _cheapHireValueBadge(entry, label, nodeName, color):
	var badge = CrewCheapHireNotifier.entryBadge(entry, color)
	badge.name = nodeName
	badge.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	badge.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	badge.grow_vertical = Control.GROW_DIRECTION_BOTH
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_child(badge)
	label.connect("draw", self, "_placeCheapHireBadge", [badge, label])
	return badge

# The badge's right edge one grid column gap (the details grid's hseparation) left of the value's text, whose width,
# translated, is the Label's minimum width.
func _placeCheapHireBadge(badge, label):
	var right = -(label.get_minimum_size().x + label.get_parent().get_constant("hseparation"))
	badge.margin_left = right
	badge.margin_right = right
	badge.margin_top = 0
	badge.margin_bottom = 0
