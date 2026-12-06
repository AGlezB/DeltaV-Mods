extends "res://ships/ship-ctrl.gd"

# DerelictPatientCrew - when a question of a derelict's conversation (comms/conversation/DerelictConversation.tscn)
# gets no answer within its wait, the crew member asks the same question again, with the same replies, until the
# player answers. In the game, the silence ends the EVA, and the derelict never talks again.
#
# The game calls aiDialogImpatient when a wait runs out (aiHandleImpatience), which goes on to the next line
# (aiDialogSendMessage): an impatience line, or none, which ends the conversation. At a derelict's question, this
# broadcasts the same line again with the replies it was broadcast with, without executing it, and its wait starts
# over. The ship hears its own lines (aiDialogGotReply, on CurrentGame's broadcast), where the question and its replies
# are kept: working the replies out again would log every line tested (ConversationPlayer.gd getOptions).
#
# aiHandleImpatience cuts every wait to aiImpatienceWhenAstrogatingAway while the player's ship astrogates away, and
# also while this ship's AI is off, as it is on the ND-LIS Kitsune while another ship is close (DisableAI.gd). Only
# leaving counts here: at a derelict's question the wait keeps its full length while the AI is off. Everything else
# falls through to the game: lines that need no reply, the agenda lines (AGENDA_*), other conversations, and leaving.
#
# Other mods may extend ship-ctrl.gd too: this one overrides only aiDialogGotReply, aiHandleImpatience and
# aiDialogImpatient, each falling through to the game's, and changes them only at a derelict's question.

# The conversation the derelict events give a derelict (its dialogTree node, an instance of this scene).
const _DPC_CONVERSATION_SCENE = "res://comms/conversation/DerelictConversation.tscn"

# The prefix of the generic derelict lines, the only ones asked again.
const _DPC_LINE_PREFIX = "DIALOG_DERELICT_"

# The derelict question this ship broadcast last, while it is the last line it broadcast; null otherwise.
var _dpcAsked = null

# The replies _dpcAsked was broadcast with.
var _dpcReplies = []


func aiDialogGotReply(from, to, reply, options):
	if from == self:
		_dpcAsked = reply if _dpcIsQuestion(reply, options) else null
		_dpcReplies = options if _dpcAsked != null else []
	.aiDialogGotReply(from, to, reply, options)


func aiHandleImpatience(delta):
	if not _dpcAsking():
		return .aiHandleImpatience(delta)
	aiDialogImpatience -= delta
	if aiDialogImpatience < 0:
		aiDialogImpatient()


func aiDialogImpatient():
	if not _dpcAsking():
		return .aiDialogImpatient()
	var msg = _dpcAsked
	var replies = _dpcReplies
	var tw = talkingWith
	if Tool.claim(tw):
		CurrentGame.emit_signal("broadcast", self, tw, msg, replies)
		Tool.release(tw)
	aiDialogImpatience = msg.timeout


# Whether a line this ship broadcasts, with its replies, is a question of a derelict's conversation.
func _dpcIsQuestion(line, replies) -> bool:
	if isPlayerControlled() or line == null or replies.empty():
		return false
	if not line.name.begins_with(_DPC_LINE_PREFIX):
		return false
	var dialog = get_node_or_null(dialogTree)
	return dialog != null and dialog.filename == _DPC_CONVERSATION_SCENE


# Whether this ship waits at the derelict question it broadcast last, the player's ship not astrogating away.
func _dpcAsking() -> bool:
	var msg = _dpcAsked
	if msg == null or not is_instance_valid(msg) or msg != aiDialogImpatientlyAt:
		return false
	var dialog = get_node_or_null(dialogTree)
	if dialog == null or dialog.at != msg:
		return false
	var asking = false
	var tw = talkingWith
	if Tool.claim(tw):
		asking = not tw.isAstrogatingAway()
		Tool.release(tw)
	return asking
