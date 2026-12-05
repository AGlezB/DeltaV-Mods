extends "res://PauseLayer.gd"

# CombatSimulator's extension of the pause menu (res://PauseLayer.gd, the station's PauseMenuEnceladus and the ring
# scene's PauseMenu). During a run, the station's pause menu shows over the arena as the dive's shows over a dive: the
# arena opens it on pause (Esc, the gamepad's Start; CombatLayer.gd pause), and the game on focus loss (_notification,
# unless the game's streaming setting is on), a gamepad disconnect or the Steam overlay (CurrentGame's pauseGame
# signal). While a run lasts, it is dressed for it:
# - without its background (enceladus/PauseLayerEnceladus.tscn's ColorRect; the dive's menu has none), so the paused
#   arena shows behind it;
# - with only Resume and Settings of the game's buttons: saving would write into the save the tables the arena changes
#   (CombatLayer.gd SAVE_TABLES), and leaving the game is for outside a run;
# - Resume named for the run, and the mod's End button right after Settings, which ends the run.
# Everything else is the game's own: the pause, the music's filter, the cursor, the focus, the Settings popup, pause
# again to resume. Outside a run, the next pause puts the menu back as the game made it. A pause while the arena can't
# show the menu (it is still filling, or ending) goes to the arena instead. The dive's pause menu never sees a run.

# The menu's background, its list of buttons, and the two buttons of the list a run keeps.
const _CS_BACKGROUND = "PauseContainer/ColorRect"
const _CS_LIST = "PauseContainer/MarginContainer/VBoxContainer"
const _CS_RESUME = "Resume"
const _CS_SETTINGS = "Settings"

# The list's node that gives its buttons their sounds (menu/sfx/PlaySoundsOnTheseButtons.gd connectSounds).
const _CS_SOUNDS = "PlaySoundsOnTheseButtons"

# The End button's node name, and the texts of a run, keys of i18n/en.po: Resume's and the End button's.
const _CS_END = "CombatSimulatorEnd"
const _CS_RESUME_TEXT = "COMBATSIMULATOR_PAUSE_RESUME"
const _CS_END_TEXT = "COMBATSIMULATOR_PAUSE_END"

var _csDressed = false
var _csHidden = [] # the game's nodes the run hid, shown again after it
var _csResumeText = null # Resume's own text, while the run's replaces it

func pauseGame(pause):
	var arena = _csArena()
	if pause and arena != null and not arena.canPause():
		arena.pause()
		return
	if pause:
		_csDress(arena != null)
	.pauseGame(pause)

# The running arena (CurrentGame.gd _csArena), or null.
func _csArena():
	var arena = CurrentGame.get("_csArena")
	if arena != null and is_instance_valid(arena) and arena.isRunning():
		return arena
	return null

# The menu dressed for a run (`running`), or back as the game made it; only a change is made.
func _csDress(running: bool):
	if running == _csDressed:
		return
	_csDressed = running
	var list = get_node_or_null(_CS_LIST)
	var resume = list.get_node_or_null(_CS_RESUME) if list != null else null
	if running:
		_csHidden = []
		_csHide(get_node_or_null(_CS_BACKGROUND))
		if list != null:
			for node in list.get_children():
				if node is BaseButton and not node.name in [_CS_RESUME, _CS_SETTINGS, _CS_END]:
					_csHide(node)
		if resume is Button:
			_csResumeText = resume.text
			resume.text = _CS_RESUME_TEXT
		var end = _csEndButton(list, resume)
		if end != null:
			end.visible = true
	else:
		for node in _csHidden:
			if is_instance_valid(node):
				node.visible = true
		_csHidden = []
		if resume is Button and _csResumeText != null:
			resume.text = _csResumeText
		_csResumeText = null
		var end = list.get_node_or_null(_CS_END) if list != null else null
		if end != null:
			end.visible = false

func _csHide(node):
	if node is CanvasItem and node.visible:
		node.visible = false
		_csHidden.append(node)

# The End button, made the first time: a copy of Resume (its look, as the menu's theme gives it), without the scene's
# connection that resumes (no DUPLICATE_SIGNALS), right after Settings, with the sounds the list's buttons have.
func _csEndButton(list, resume):
	if list == null:
		return null
	var end = list.get_node_or_null(_CS_END)
	if end != null or not resume is Button:
		return end
	end = resume.duplicate(Node.DUPLICATE_GROUPS | Node.DUPLICATE_SCRIPTS)
	end.name = _CS_END
	end.text = _CS_END_TEXT
	var settings = list.get_node_or_null(_CS_SETTINGS)
	list.add_child_below_node(settings if settings != null else resume, end)
	end.connect("pressed", self, "_csOnEndPressed")
	var sounds = list.get_node_or_null(_CS_SOUNDS)
	if sounds != null and sounds.has_method("connectSounds"):
		sounds.connectSounds(end)
	return end

func _csOnEndPressed():
	var arena = _csArena()
	if arena != null:
		arena.end()
	else:
		pauseGame(false)
