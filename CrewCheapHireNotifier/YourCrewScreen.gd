extends "res://enceladus/CurrentCrewManagement.gd"

# The Your Crew screen: while mentor hiring applies to a job, its mentor (the settings model's isMentor) gets a badge
# to the left of their Education, reading that they are the mentor, and that they hold the place beyond the job's crew
# limit (hasMentorSlot) while they do.

# The settings and the rules: their model, shared with the station menu, the Hire screen and the settings screen.
const CrewCheapHireNotifier = preload("res://CrewCheapHireNotifier/Settings.gd")

# The badge's text, translation keys of i18n/en.po, which its Label translates by itself: the mentor, and the mentor
# holding the place beyond the crew limit.
const _CHEAP_HIRE_MENTOR_TEXT = "CREWCHEAPHIRENOTIFIER_MENTOR"
const _CHEAP_HIRE_MENTOR_SLOT_TEXT = "CREWCHEAPHIRENOTIFIER_MENTOR_SLOT"

# The badge's node name in an entry's Education, so that a refresh finds the badge it made.
const _CHEAP_HIRE_MENTOR_BADGE = "CrewCheapHireNotifierMentor"

# The game calls fillCrew on every change of the crew (employmentChanged) and whenever the screen shows. A setting (the
# switch, a crew limit) changes who counts as the mentor and whether they hold the place. Education doesn't: everyone
# else's only grows towards the mentor's (CurrentGame.gd giveXp), so no one overtakes them.
func _ready():
	CrewCheapHireNotifier.shared().connect("settingsChanged", self, "_markCheapHireMentor")

func fillCrew():
	.fillCrew()
	_markCheapHireMentor()

# The game keeps an entry while its crew member stays, and plays the dismissal's animation before it frees one, so each
# is judged again; the game never touches the badge, so hiding it is enough. A dismissed crew member is no longer in
# the crew, so never the mentor.
func _markCheapHireMentor():
	if crewNode == null:
		return
	var settings = CrewCheapHireNotifier.shared()
	for entry in crewNode.get_children():
		if not "educationNode" in entry or entry.educationNode == null or entry.is_queued_for_deletion():
			continue
		var badge = entry.educationNode.get_node_or_null(_CHEAP_HIRE_MENTOR_BADGE)
		if settings.isMentor(entry):
			if badge == null:
				badge = _cheapHireMentorBadge(entry)
			badge.get_child(0).text = _CHEAP_HIRE_MENTOR_SLOT_TEXT if settings.hasMentorSlot(entry.occupation) else _CHEAP_HIRE_MENTOR_TEXT
			badge.visible = true
			_placeCheapHireMentorBadge(badge, entry.educationNode)
		elif badge != null:
			badge.visible = false

# The entry's badge (the settings model's entryBadge), its text left to _markCheapHireMentor: in the Education row,
# left of the value. The value is a Label spanning the values' column to the details grid's right edge, its text
# right-aligned (CrewBio.tscn), and a Label is no container, so it leaves the badge where the badge puts itself:
# anchored to the middle of the Label's right side, the badge grows left, up and down to its minimum size, centred on
# the row. The game sets the text a frame after it fills an entry, and a Label redraws on every change of its text,
# language or visibility, so the badge is placed again on each redraw (`draw`). It takes no mouse, so the wheel still
# scrolls the list.
func _cheapHireMentorBadge(entry):
	var label = entry.educationNode
	var badge = CrewCheapHireNotifier.entryBadge(entry)
	badge.name = _CHEAP_HIRE_MENTOR_BADGE
	badge.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	badge.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	badge.grow_vertical = Control.GROW_DIRECTION_BOTH
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_child(badge)
	label.connect("draw", self, "_placeCheapHireMentorBadge", [badge, label])
	return badge

# The badge's right edge one grid column gap (the details grid's hseparation) left of the value's text, whose width,
# translated, is the Label's minimum width.
func _placeCheapHireMentorBadge(badge, label):
	var right = -(label.get_minimum_size().x + label.get_parent().get_constant("hseparation"))
	badge.margin_left = right
	badge.margin_right = right
	badge.margin_top = 0
	badge.margin_bottom = 0
