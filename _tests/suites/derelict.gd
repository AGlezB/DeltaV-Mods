extends "res://harness/suite.gd"

# DerelictPatientCrew: when a question of a derelict's conversation (comms/conversation/DerelictConversation.tscn) gets
# no answer within its wait, the derelict asks the same question again, with the same replies, until the player
# answers; in the game it says its impatience line instead, and the conversation ends. A derelict and the player's
# ship are ships of the game's ship-ctrl.gd (with the mod, its extension), given their script once in the tree, so
# neither their _ready nor their processing runs, and static, so physics leaves them alone; each is connected to
# CurrentGame's broadcast as ship-ctrl.gd _ready connects it. The derelict's conversation is an instance of the game's
# scene, its own lines taken out (their subtrees are placeholders of scenes the harness doesn't copy), with lines of the
# game's ConversationPlayer.gd that count how often they run and are tested (harness/derelict_line.gd), built as the
# game's derelict subtrees are (DIALOG_DERELICT_BRICK.tscn), simplified: a question of the derelict's whose children
# are the player's two replies (myLine off), each leading to a final line, and one impatience line ("Captain?",
# DIALOG_DERELICT_IMPATIENT_CONTINUE), here final, where the game's leads to DIALOG_DERELICT_ABORTING. The conversation
# starts as aiStartDialog starts it once both ships are free; time passes as _physics_process passes it, through
# aiHandleImpatience while the derelict waits or its AI is on; the player answers with a broadcast of its own, as its
# reply buttons do, and the derelict's next line comes at the next physics frame (Tool.deferCallInPhysics). The waits
# are read from the lines and the ship (timeout, noReplyTimeout, aiImpatienceWhenAstrogatingAway), so any values pass.
# The control checks run on the game's own ship-ctrl.gd.

const MOD = "DerelictPatientCrew"
const SHIP = "res://ships/ship-ctrl.gd"
const SCENE = "res://comms/conversation/DerelictConversation.tscn"
const CONVERSATION = "res://comms/ConversationPlayer.gd"
const LINE = "res://harness/derelict_line.gd"

# The time each call of aiHandleImpatience passes, as _physics_process passes its frame's.
const STEP = 0.25

# How many times in a row a question goes unanswered.
const REPEATS = 3

# Every broadcast, in order: {from, to, msg, replies}.
var heard = []

func near(a, b) -> bool:
	return abs(float(a) - float(b)) < 0.0001

func run():
	CurrentGame.connect("broadcast", self, "_heard")
	if hasMod(MOD):
		var ship = makeField()
		check("the ships' script is the mod's extension of ship-ctrl.gd", extended(ship[1].get_script()))
		yield(done(ship), "completed")
		yield(repeating(), "completed")
		yield(aiOff(), "completed")
		yield(leaving(), "completed")
		yield(fallingThrough(), "completed")
	else:
		yield(control(), "completed")
	CurrentGame.disconnect("broadcast", self, "_heard")

func _heard(from, to, msg, replies):
	heard.append({"from": from, "to": to, "msg": msg, "replies": replies})

# Whether the mod's extension is in `script`'s chain: installed, it holds the game script's path (take_over_path), so
# it is found by its constant, in its own constant map; other mods' extensions of ship-ctrl.gd can sit around it.
func extended(script) -> bool:
	while script != null:
		if script.get_script_constant_map().has("_DPC_CONVERSATION_SCENE"):
			return true
		script = script.get_base_script()
	return false

# ---- Ships and conversations ----

# A ship of the game's ship-ctrl.gd (with the mod loaded, its extension) in `field`, given its script once in the tree,
# so neither its _ready nor its processing runs, and static, so physics leaves it alone; connected to CurrentGame's
# broadcast as ship-ctrl.gd _ready connects it. The derelict, `helpless` with its AI on, or the player's ship.
func makeShip(field, player):
	var ship = RigidBody2D.new()
	ship.mode = RigidBody2D.MODE_STATIC
	ship.gravity_scale = 0
	ship.position = Vector2(200, 0) if player else Vector2(0, 0)
	field.add_child(ship)
	ship.set_script(load(SHIP))
	ship.playerControlled = player
	ship.faction = "player" if player else "helpless"
	ship.transponder = "DPC-PLAYER" if player else "DPC-DERELICT"
	ship.ai = not player
	CurrentGame.connect("broadcast", ship, "aiDialogGotReply")
	return ship

# [a field, the derelict in it, the player's ship in it].
func makeField():
	var field = Node2D.new()
	add_child(field)
	return [field, makeShip(field, false), makeShip(field, true)]

func done(t):
	t[0].queue_free()
	yield(frames(1), "completed")

# A derelict's conversation: an instance of the game's scene, its own lines taken out, or (`fromScene` false) a
# conversation of another scene, a plain node on the game's ConversationPlayer.gd.
func conversation(fromScene = true):
	var root
	if fromScene:
		root = load(SCENE).instance()
		for child in root.get_children():
			root.remove_child(child)
			child.free()
	else:
		root = Node.new()
		root.set_script(load(CONVERSATION))
	root.name = "Conversation"
	return root

func line(parent, lineName, mine = true):
	var node = Node.new()
	node.set_script(load(LINE))
	node.name = lineName
	node.myLine = mine
	parent.add_child(node)
	return node

# A question of the derelict's under `parent`: {line, replies (the player's two), after (each reply's line), impatient}.
func question(parent, lineName):
	var q = line(parent, lineName)
	var replies = []
	var after = []
	for i in 2:
		var reply = line(q, "%s_REPLY_%d" % [lineName, i + 1], false)
		replies.append(reply)
		after.append(line(reply, "%s_AFTER_%d" % [lineName, i + 1]))
	return {"line": q, "replies": replies, "after": after, "impatient": line(q, lineName + "_IMPATIENT")}

# The derelict and the player's ship talking, `root` the derelict's conversation (its dialogTree), started as
# aiStartDialog starts it once both ships are free: each talking with the other, the conversation started, its first
# line sent. [field, derelict, player], with only that line heard.
func talk(root):
	var t = makeField()
	var derelict = t[1]
	var player = t[2]
	derelict.add_child(root)
	derelict.dialogTree = NodePath(root.name)
	heard.clear()
	derelict.talkingWith = player
	player.talkingWith = derelict
	root.start(derelict, player)
	derelict.aiDialogSendMessage()
	return t

# `seconds` of the conversation on `derelict`, in steps of STEP, as its _physics_process passes them: the countdown
# runs while it waits for a reply or its AI is on (ship-ctrl.gd).
func wait(derelict, seconds):
	for i in int(round(seconds / STEP)):
		if derelict.aiDialogImpatientlyAt or derelict.ai:
			derelict.aiHandleImpatience(STEP)

# The player's ship answering with `reply`, as its reply buttons broadcast it; the derelict's next line comes at the
# next physics frame.
func answer(t, reply):
	CurrentGame.emit_signal("broadcast", t[2], t[1], reply, [])
	yield(frames(2), "completed")

# The names of the lines the derelict said since `heard` was cleared, null for the end of the conversation.
func said(derelict) -> Array:
	var out = []
	for h in heard:
		if h.from == derelict:
			out.append(h.msg.name if h.msg != null else null)
	return out

func names(lines) -> Array:
	var out = []
	for l in lines:
		out.append(l.name if l != null else null)
	return out

func tested(lines) -> int:
	var count = 0
	for l in lines:
		count += l.tested
	return count

# Whether `h` is `msg` from the derelict to the player's ship, with `replies` in that order.
func isLine(h, t, msg, replies) -> bool:
	return h.from == t[1] and h.to == t[2] and h.msg == msg and h.replies == replies

func talking(t) -> bool:
	return t[1].talkingWith == t[2] and t[2].talkingWith == t[1]

func ended(t) -> bool:
	return t[1].talkingWith == null and t[2].talkingWith == null

# Waits out `seconds` but a step and checks the derelict said nothing, then another two steps; what it said in those.
func waitOut(t, seconds, what) -> Array:
	heard.clear()
	wait(t[1], seconds - STEP)
	check("%s: nothing said before the wait runs out" % what, said(t[1]).empty(), said(t[1]))
	wait(t[1], 2 * STEP)
	return said(t[1])

# ---- With the mod ----

func repeating():
	var root = conversation()
	var q = question(root, "DIALOG_DERELICT_TEST_QUESTION")
	var t = talk(root)
	var derelict = t[1]
	var asked = q.line
	var timeout = asked.timeout
	check("a derelict's question: said once, to the player's ship, with its two replies", heard.size() == 1 and isLine(heard[0], t, asked, q.replies), said(derelict))
	check("and it waits the line's timeout, as the game sets it", derelict.aiDialogImpatientlyAt == asked and near(derelict.aiDialogImpatience, timeout))
	var replies = heard[0].replies
	var testedBefore = tested(q.replies)
	for n in REPEATS:
		var what = "unanswered %d" % (n + 1)
		heard.clear()
		wait(derelict, timeout - STEP)
		check("%s: nothing said before the wait runs out" % what, heard.empty(), said(derelict))
		wait(derelict, 2 * STEP)
		check("%s: then the same question again, to the player's ship, with the same replies in the same order" % what, heard.size() == 1 and isLine(heard[0], t, asked, replies), said(derelict))
		check("%s: the conversation still at the question, its wait back at the timeout" % what, root.at == asked and derelict.aiDialogImpatientlyAt == asked and near(derelict.aiDialogImpatience, timeout), [root.at, derelict.aiDialogImpatience])
		check("%s: both ships still talking" % what, talking(t))
	check("the question ran once (not again with each repeat), the impatience line never", asked.executed == 1 and q.impatient.executed == 0, [asked.executed, q.impatient.executed])
	check("no reply tested again while the question waited and was asked again (nothing logged)", tested(q.replies) == testedBefore, [testedBefore, tested(q.replies)])

	heard.clear()
	yield(answer(t, q.replies[0]), "completed")
	check("answered after the repeats: that reply's line, then the end of the conversation, as in the game", said(derelict) == names([q.after[0], null]), said(derelict))
	check("both ships stop talking", ended(t))
	check("that reply ran once, the other and the impatience line never", q.replies[0].executed == 1 and q.replies[1].executed == 0 and q.impatient.executed == 0)
	heard.clear()
	wait(derelict, timeout + 2 * STEP)
	check("nothing more said after the end, a wait later", heard.empty(), said(derelict))
	yield(done(t), "completed")

# The derelict's AI off, as the ND-LIS Kitsune's DisableAI.gd turns it off while another ship is close.
func aiOff():
	var root = conversation()
	var q = question(root, "DIALOG_DERELICT_TEST_QUESTION")
	var t = talk(root)
	var derelict = t[1]
	derelict.ai = false
	var timeout = q.line.timeout
	var short = derelict.aiImpatienceWhenAstrogatingAway
	heard.clear()
	wait(derelict, short + 2 * STEP)
	check("AI off: nothing said once the game's short wait (aiImpatienceWhenAstrogatingAway) is past", heard.empty(), said(derelict))
	wait(derelict, timeout - short - 3 * STEP)
	check("AI off: nothing said before the question's whole wait runs out", heard.empty(), said(derelict))
	wait(derelict, 2 * STEP)
	check("AI off: then the same question again, with the same replies", heard.size() == 1 and isLine(heard[0], t, q.line, q.replies), said(derelict))
	check("AI off: its wait back at the timeout", near(derelict.aiDialogImpatience, timeout), derelict.aiDialogImpatience)
	heard.clear()
	yield(answer(t, q.replies[1]), "completed")
	check("AI off: answered, that reply's line, then the end", said(derelict) == names([q.after[1], null]) and ended(t), said(derelict))
	yield(done(t), "completed")

# The player's ship astrogating away (its trajectory past the share ship-ctrl.gd isAstrogatingAway reads): the game's
# short wait and its impatience line, from the start and after a repeat.
func leaving():
	for afterRepeat in [false, true]:
		var what = "astrogating away" + (" after a repeat" if afterRepeat else "")
		var root = conversation()
		var q = question(root, "DIALOG_DERELICT_TEST_QUESTION")
		var t = talk(root)
		var derelict = t[1]
		var player = t[2]
		if afterRepeat:
			heard.clear()
			wait(derelict, q.line.timeout + STEP)
			check("%s: the question asked again first" % what, said(derelict) == names([q.line]), said(derelict))
		player.trajectoryTarget = Vector2(150000, 80000)
		player.trajectoryProgress = 0.7
		check("%s: the game reads the player's ship as astrogating away" % what, player.isAstrogatingAway())
		var lines = waitOut(t, derelict.aiImpatienceWhenAstrogatingAway, what)
		check("%s: after the game's short wait, its impatience line, then the end, as in the game" % what, lines == names([q.impatient, null]) and ended(t), lines)
		yield(done(t), "completed")

# Lines that aren't a derelict's question, and conversations that aren't a derelict's, go as in the game.
func fallingThrough():
	for off in [false, true]:
		var what = "a line that needs no reply" + (", AI off" if off else "")
		var root = conversation()
		var note = line(root, "DIALOG_DERELICT_TEST_NOTE")
		var next = line(note, "DIALOG_DERELICT_TEST_NOTE_NEXT")
		var t = talk(root)
		t[1].ai = not off
		check("%s: said with no replies" % what, heard.size() == 1 and isLine(heard[0], t, note, []), said(t[1]))
		var pause = t[1].aiImpatienceWhenAstrogatingAway if off else note.noReplyTimeout
		var lines = waitOut(t, pause, what)
		check("%s: after %s, the next line, then the end, as in the game" % [what, "the game's short wait" if off else "its noReplyTimeout"], lines == names([next, null]), lines)
		yield(done(t), "completed")
	for fromScene in [true, false]:
		var what = "an agenda question (AGENDA_*)" if fromScene else "a derelict question of another conversation"
		var root = conversation(fromScene)
		var q = question(root, "AGENDA_TEST_QUESTION" if fromScene else "DIALOG_DERELICT_TEST_QUESTION")
		var t = talk(root)
		var lines = waitOut(t, q.line.timeout, what)
		check("%s: its impatience line, then the end, as in the game" % what, lines == names([q.impatient, null]) and ended(t), lines)
		yield(done(t), "completed")

# ---- The game alone ----

func control():
	for off in [false, true]:
		var what = "control" + (", AI off" if off else "")
		var root = conversation()
		var q = question(root, "DIALOG_DERELICT_TEST_QUESTION")
		var t = talk(root)
		t[1].ai = not off
		var lines = waitOut(t, t[1].aiImpatienceWhenAstrogatingAway if off else q.line.timeout, what)
		check("%s: the game says the impatience line after %s, then ends the conversation" % [what, "aiImpatienceWhenAstrogatingAway" if off else "the line's timeout"], lines == names([q.impatient, null]) and ended(t), lines)
		yield(done(t), "completed")
