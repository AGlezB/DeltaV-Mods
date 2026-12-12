extends Reference

# CrewCheapHireNotifier's settings model, shared by Code.gd, HireScreen.gd, YourCrewScreen.gd and SettingsUI.gd: one
# instance (shared()) holds the current values, and the rules they define (isCheapHire, isBetterMentor, isMentor,
# isExcess, hasExcess); the crew screens' badges share their look (entryBadge). The values are kept per save game, in
# the game's UI store (CurrentGame.state.ui, which CurrentGame.saveToFile writes with the rest of the state), under the
# mod's id from Mod.manifest.

signal settingsChanged()

# The most a job's crew limit can be, and its default: a limit no crew reaches in practice, so a job counts as full
# only once the player lowers its limit.
const CREW_LIMIT_MAX = 10

# One description per setting, in the order the settings screen lists them. `type` "float" is a slider: its values are
# in the units the code uses, and the screen shows them multiplied by `shown`; "bool" is a switch, with no range, unit
# or conversion. Each default is declared here only. `label` is a translation key of i18n/en.po. A setting with
# `perJob` holds one value for each job (jobs()), all sharing its default, range and step. `enabledWhen` names the
# switch without which a setting doesn't apply: while it is off, the settings screen dims the setting's row and disables
# it.
const SETTINGS = {
	"salaryThreshold": {
		"type": "float",
		"label": "CREWCHEAPHIRENOTIFIER_SALARY_THRESHOLD",
		"default": 1000,
		"min": 0,
		"max": 10000,
		"step": 500,
		"unit": "E$",
		"shown": 1,
	},
	"salaryTolerance": {
		"type": "float",
		"label": "CREWCHEAPHIRENOTIFIER_SALARY_TOLERANCE",
		"default": 0.10,
		"min": -0.5,
		"max": 1.0,
		"step": 0.05,
		"unit": "%",
		"shown": 100,
	},

	# Whether each job may have a mentor beyond its crew limit (hasMentorSlot), and whether someone for hire who would
	# make a better mentor counts (isBetterMentor).
	"mentorHiring": {
		"type": "bool",
		"label": "CREWCHEAPHIRENOTIFIER_MENTOR_HIRING",
		"default": false,
	},

	# How far a job's most educated crew member must lead the next most educated in it, in Education (talent), to be
	# its mentor (mentorOf), and how far someone for hire must lead your most educated there to make a better mentor
	# (isBetterMentor). What a mentor still adds is in proportion to that lead, which the game closes every day.
	"minMentorLead": {
		"type": "float",
		"label": "CREWCHEAPHIRENOTIFIER_MIN_MENTOR_LEAD",
		"default": 0.02,
		"min": 0.01,
		"max": 0.10,
		"step": 0.01,
		"unit": "%",
		"shown": 100,
		"enabledWhen": "mentorHiring",
	},

	# How many crew members with a job you want: once you have that many, the job is full (isJobFull).
	"crewLimit": {
		"type": "float",
		"label": "CREWCHEAPHIRENOTIFIER_CREW_LIMIT",
		"default": CREW_LIMIT_MAX,
		"min": 0,
		"max": CREW_LIMIT_MAX,
		"step": 1,
		"unit": "",
		"shown": 1,
		"perJob": true,
	},
}

# The layout of the saved entry. Renaming a saved key without a migration is a major version.
# 1: one number per setting. 2: as 1, plus the crew limit as a dictionary by job key. 3: as 2, plus the mentor hiring
# switch, a bool. 4: as 3, plus the minimum mentor lead, a number.
const FORMAT_VERSION = 4

# The badges' script (entryBadge): their tooltip as their only interaction.
const _BADGE_SCRIPT = preload("res://CrewCheapHireNotifier/Badge.gd")

var cfg = {}
var _manifest = null

# The one instance, kept as metadata of this script: Godot 3 has no static variables, and every script that preloads
# this file gets the same cached resource.
static func shared():
	var script = load("res://CrewCheapHireNotifier/Settings.gd")
	if not script.has_meta("shared"):
		script.set_meta("shared", script.new())
	return script.get_meta("shared")

func _init():
	for key in SETTINGS:
		if isPerJob(key):
			cfg[key] = {}
			for job in jobs():
				cfg[key][job] = SETTINGS[key].default
		else:
			cfg[key] = SETTINGS[key].default

# The jobs a per-job setting has a value for, in the game's order (the settings screen sorts them by name): the
# occupations CurrentGame.randomizeAvailableCrewMember draws everyone for hire from (translation keys,
# CREW_OCCUPATION_*).
func jobs() -> Array:
	return CurrentGame.occupations.duplicate()

func isPerJob(key) -> bool:
	return SETTINGS[key].get("perJob", false)

# A per-job setting's value for `job`: the default for a job it holds no value for.
func getValue(key, job = null):
	if isPerJob(key):
		return cfg[key].get(job, SETTINGS[key].default)
	return cfg[key]

func setValue(key, value, job = null):
	value = _clamped(key, value)
	if value == getValue(key, job):
		return
	if isPerJob(key):
		cfg[key][job] = value
	else:
		cfg[key] = value
	saveToState()
	emit_signal("settingsChanged")

# A switch is shown as it is stored.
func toShown(key, value):
	if SETTINGS[key].type == "bool":
		return value
	return value * SETTINGS[key].shown

func fromShown(key, shown):
	if SETTINGS[key].type == "bool":
		return shown
	return shown / float(SETTINGS[key].shown)

# The rule the settings define, shared by the station menu and the Hire screen. Your crew is everyone hired (active,
# benched or on leave: all of them draw wages), in CurrentGame.state.crew.

# How many of your crew have `occupation`.
func crewCount(occupation) -> int:
	var count = 0
	for memberName in CurrentGame.state.crew:
		if CurrentGame.state.crew[memberName].occupation == occupation:
			count += 1
	return count

# The salary of your best-paid crew member with `occupation` that the job keeps, or -1 with nobody kept. The crew
# beyond the job's limit (excessOf) are left out: they are going, and judging cheap hires by their salaries would let
# hires count that cost more than the crew kept. While the job has a mentor slot (hasMentorSlot), its mentor is left
# out too: their salary is what the slot takes, and judging cheap hires by it would let every hire count. Then the crew
# left earn no more than the mentor (hasMentorSlot compares the mentor with the same crew), so a hire that counts never
# takes the slot away. The members left out are told apart by reference: excessOf gives the members of
# CurrentGame.state.crew themselves, and Godot 3 compares dictionaries by reference, even ones with the same values.
func bestPaid(occupation) -> float:
	var leftOut = excessOf(occupation)
	if hasMentorSlot(occupation):
		leftOut.append(mentorOf(occupation))
	var best = -1.0
	for memberName in CurrentGame.state.crew:
		var member = CurrentGame.state.crew[memberName]
		if member.occupation == occupation and not leftOut.has(member):
			best = max(best, member.salary)
	return best

# Whether you have as many crew members with `occupation` as its limit (jobLimit), or more.
func isJobFull(occupation) -> bool:
	return crewCount(occupation) >= jobLimit(occupation)

# How many crew members with `occupation` you want: its crew limit, and one more while the job has a mentor slot. A
# whole number: the crew limit comes back from the save as a float.
func jobLimit(occupation) -> int:
	return int(getValue("crewLimit", occupation)) + (1 if hasMentorSlot(occupation) else 0)

# Your crew member with `occupation` whose Education (talent) is the highest, towards which the game raises everyone
# else's in the job every day (CurrentGame.gd giveXp, from grantXpAtStation, which counts everyone hired, benched and
# on leave too); null with nobody in the job. Of equals, the best-paid.
func mostEducatedOf(occupation):
	var best = null
	for memberName in CurrentGame.state.crew:
		var member = CurrentGame.state.crew[memberName]
		if member.occupation != occupation:
			continue
		if best == null or member.talent > best.talent or (member.talent == best.talent and member.salary > best.salary):
			best = member
	return best

# The job's mentor: its most educated crew member (mostEducatedOf), while their Education leads everyone else's in the
# job by at least the minimum mentor lead; null with nobody in the job, or a smaller lead. Alone in the job, they are
# its mentor: nobody's Education to compare. The game raises everyone else's towards theirs, and everyone's, theirs
# too, towards 1 alike, so what a mentor adds is in proportion to that lead: once the lead is small, letting them go
# costs the crew little, and the next most educated, whose Education the others then grow towards, takes over. Two
# equals at the top lead by nothing, so neither is the mentor.
func mentorOf(occupation):
	var best = mostEducatedOf(occupation)
	if best == null:
		return null
	for memberName in CurrentGame.state.crew:
		var member = CurrentGame.state.crew[memberName]
		if member.occupation == occupation and member != best and best.talent - member.talent < getValue("minMentorLead"):
			return null
	return best

# Whether the job's mentor has a place beyond its crew limit and is left out of the salary rules (bestPaid): while
# mentor hiring applies to the job (_mentorHiringFor) and the job has a mentor (mentorOf: their lead over everyone
# else's Education at least the minimum), only while the mentor earns at least as much as every other crew
# member in the job that its crew limit keeps (equal counts). The others beyond the crew limit, the first of them as
# excessOf ranks them (_rankedBut), don't count: they are beyond it whether the mentor has the place or not, and once
# they go the mentor is the best-paid again. Counting them would take the place away and mark one more crew member
# beyond the limit. The place is there for a hire made, at a price, for their Education, so that it takes no cheap
# place and doesn't raise the salary cheap hires are judged by. A cheap hire never earns more than the mentor (limitFor,
# bestPaid), so it never takes the slot away. A mentor paid less than someone the crew limit keeps is one of the cheap
# crew, and the job counts as it does with the switch off.
func hasMentorSlot(occupation) -> bool:
	if not _mentorHiringFor(occupation):
		return false
	var mentor = mentorOf(occupation)
	if mentor == null:
		return false
	var others = _rankedBut(occupation, mentor)
	var beyond = int(max(0, others.size() - getValue("crewLimit", occupation)))
	return beyond >= others.size() or mentor.salary >= others[beyond].salary

# Whether someone for hire would make a better mentor than the job's own, while mentor hiring applies to the job: an
# Education at least the minimum mentor lead above your most educated crew member in the job (mostEducatedOf), the
# job's mentor or not, whatever their salary, so that once hired they would be its mentor (mentorOf). A job with
# nobody in it has nobody to teach, and no one counts as its mentor. Their own salary decides, once hired, whether they
# get the mentor's place (hasMentorSlot). `member` is either kind isCheapHire takes: both have `talent` too.
func isBetterMentor(member) -> bool:
	if not _mentorHiringFor(member.occupation):
		return false
	var best = mostEducatedOf(member.occupation)
	return best != null and member.talent - best.talent >= getValue("minMentorLead")

# Whether `member` is the job's mentor (mentorOf) while mentor hiring applies to the job. `member` is a crew entry
# (enceladus/CrewBio.gd) or a member of CurrentGame.state.crew: both have `fullName`, which tells crew members apart.
func isMentor(member) -> bool:
	if not _mentorHiringFor(member.occupation):
		return false
	var mentor = mentorOf(member.occupation)
	return mentor != null and mentor.fullName == member.fullName

# Your crew members with `occupation` beyond its limit (jobLimit), members of CurrentGame.state.crew: the best-paid
# first, of equal salaries the lower Education, then by full name, so the same people are picked every time. While
# mentor hiring applies to the job, its mentor is never one of them: a mentor is there for their Education. Then the
# crew limit is at least 1, so everyone else is enough, and jobLimit counts the mentor's slot as hasMentorSlot judges
# it, without the first of these, so letting them go never takes the slot away. Once the mentor's lead falls below the
# minimum, the job has no mentor (mentorOf), and the old one counts with the rest: usually first, as the best-paid,
# ready to let go. Empty for anything but a job (passengers are listed with the crew) and for a job within its limit.
func excessOf(occupation) -> Array:
	if not jobs().has(occupation):
		return []
	var extra = crewCount(occupation) - jobLimit(occupation)
	if extra <= 0:
		return []
	var members = _rankedBut(occupation, mentorOf(occupation) if _mentorHiringFor(occupation) else null)
	members.resize(int(min(extra, members.size())))
	return members

# Whether `member` is one of the crew beyond their job's limit (excessOf). `member` is a crew entry
# (enceladus/CrewBio.gd) or a member of CurrentGame.state.crew: both have `fullName`, which tells crew members apart. A
# dismissed crew member is no longer in the crew, so never beyond the limit.
func isExcess(member) -> bool:
	for excess in excessOf(member.occupation):
		if excess.fullName == member.fullName:
			return true
	return false

# Whether some job has more crew members than its limit (jobLimit).
func hasExcess() -> bool:
	for job in jobs():
		if crewCount(job) > jobLimit(job):
			return true
	return false

# Whether mentor hiring applies to `occupation`: its switch is on, the occupation is a job (passengers are listed with
# the crew, and a job's setting would give them its default), and the job's crew limit leaves someone to teach.
func _mentorHiringFor(occupation) -> bool:
	return getValue("mentorHiring") and jobs().has(occupation) and getValue("crewLimit", occupation) >= 1

# Your crew members with `occupation` other than `except` (a member of CurrentGame.state.crew, or null), in the order
# excessOf picks them (_excessBefore): the best-paid first. Godot 3 compares dictionaries by reference, so this tells
# `except` apart even from someone with the same values.
func _rankedBut(occupation, except) -> Array:
	var members = []
	for memberName in CurrentGame.state.crew:
		var member = CurrentGame.state.crew[memberName]
		if member.occupation == occupation and member != except:
			members.append(member)
	members.sort_custom(self, "_excessBefore")
	return members

# The order excessOf picks crew members in (sort_custom): the higher salary first, of equals the lower Education, then
# the full name.
func _excessBefore(a, b) -> bool:
	if a.salary != b.salary:
		return a.salary > b.salary
	if a.talent != b.talent:
		return a.talent < b.talent
	return a.fullName < b.fullName

# The most a hire with `occupation` may earn and still count while the job isn't full: the higher of the salary
# threshold and the best-paid salary in that job changed by the salary tolerance, up when positive, down when negative.
# The tolerance never touches the threshold, a floor of its own whatever crew is hired, but while the job has a mentor
# slot (hasMentorSlot), never above the mentor's salary: a hire earning more would become the job's best-paid, and the
# mentor would lose the slot, taking the job over its limit. Equal keeps the slot, so it counts. The factor stays
# positive.
func limitFor(occupation) -> float:
	var limit = float(getValue("salaryThreshold"))
	var best = bestPaid(occupation)
	if best >= 0:
		limit = max(limit, best * (1.0 + getValue("salaryTolerance")))
	if hasMentorSlot(occupation):
		limit = min(limit, mentorOf(occupation).salary)
	return limit

# Whether a hire counts: a member of CurrentGame.getAvailableCrew() or a Hire screen entry (enceladus/CrewBio.gd);
# both have `occupation` and `salary`. In a job that isn't full, a salary at most limitFor (equal counts), which a
# mentor holding the job's slot caps at their own salary. In a full job, only a salary below the best-paid's of the
# crew the job keeps (bestPaid: those beyond its limit left out, and a mentor holding the slot), whatever the threshold
# and the tolerance say: a hire there would replace someone, and only a cheaper one saves money. A full job with nobody
# kept in it (a limit of 0, where everyone is beyond it) never counts.
func isCheapHire(member) -> bool:
	if isJobFull(member.occupation):
		var best = bestPaid(member.occupation)
		return best >= 0 and member.salary < best
	return member.salary <= limitFor(member.occupation)

# A badge for a crew entry (enceladus/CrewBio.gd), the look the Hire screen's and Your Crew's share, its text and place
# left to the screen. The frame is a copy of the entry's Hire button's (menu/ButtonRoundCorners.tres in the game; Your
# Crew's entries have the button too, hidden) with its border in `color`: the game's border is overbright, and tinted
# it would clip to white. The letters are in `color` too, in the entry's font. `color` is the green the entry shows for
# a better stat (colorBetter; compareStats sets it as that stat button's modulate) unless given: the red of a worse
# stat (colorWorse) for crew beyond a job's limit.
static func entryBadge(entry, color = null):
	if color == null:
		color = entry.colorBetter
	var badge = _BADGE_SCRIPT.new()
	var frame = entry.hireButton.get_stylebox("normal").duplicate()
	if frame is StyleBoxFlat:
		frame.border_color = color
	badge.add_stylebox_override("panel", frame)
	var label = Label.new()
	label.add_color_override("font_color", entry.hireButton.get_color("font_color") * color)
	badge.add_child(label)
	return badge

# The defaults, overlaid by what this save game holds. A save made before the mod, or a new game, has nothing.
# A per-job setting is compared job by job: Godot 3 compares dictionaries by reference.
func loadFromState():
	var saved = CurrentGame.getUiValue(modId(), {})
	if not saved is Dictionary:
		saved = {}
	var changed = false
	for key in SETTINGS:
		var value = saved.get(key, SETTINGS[key].default)
		if isPerJob(key):
			for job in jobs():
				var jobValue = _clamped(key, _savedForJob(value, job))
				if jobValue != cfg[key].get(job):
					cfg[key][job] = jobValue
					changed = true
		else:
			value = _clamped(key, value)
			if value != cfg[key]:
				cfg[key] = value
				changed = true
	if changed:
		emit_signal("settingsChanged")

# A copy of a per-job setting's dictionary, so the save game's entry never shares the one this instance changes.
func saveToState():
	var saved = {"formatVersion": FORMAT_VERSION, "modVersion": modVersion()}
	for key in SETTINGS:
		saved[key] = cfg[key].duplicate() if isPerJob(key) else cfg[key]
	CurrentGame.setUiValue(modId(), saved)

func modId() -> String:
	return str(_manifestValue("mod_information", "id", _folder().get_file()))

func modName() -> String:
	return str(_manifestValue("mod_information", "name", _folder().get_file()))

func modVersion() -> String:
	return "%d.%d.%d" % [
		_manifestValue("version", "version_major", 0),
		_manifestValue("version", "version_minor", 0),
		_manifestValue("version", "version_bugfix", 0)]

# A saved or given value on a step of the setting and inside its range (a crew limit is a whole number), or a switch's
# bool; anything else gives the default (a save edited by hand can't break the code). The save is JSON, which keeps a
# bool a bool.
func _clamped(key, value):
	var setting = SETTINGS[key]
	if setting.type == "bool":
		return value if value is bool else setting.default
	if not (value is int or value is float):
		return setting.default
	return clamp(stepify(value, setting.step), setting.min, setting.max)

# What a save holds for one job of a per-job setting, still to be clamped: its dictionary by job key holds it, or
# nothing (null, so the default) when the save has no such dictionary.
func _savedForJob(saved, job):
	if saved is Dictionary:
		return saved.get(job)
	return null

func _manifestValue(section, key, default):
	if _manifest == null:
		_manifest = ConfigFile.new()
		_manifest.load(_folder().plus_file("Mod.manifest"))
	return _manifest.get_value(section, key, default)

# The mod's folder in the zip: res://<ModName>.
func _folder() -> String:
	return get_script().resource_path.get_base_dir()
