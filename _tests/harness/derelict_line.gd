extends "res://comms/ConversationPlayer.gd"

# A line of a conversation, on the game's ConversationPlayer.gd, that counts how often the game runs it (execute) and
# asks whether a ship can say it (canBeUsed, which getOptions calls for every line it tests, logging each), for the
# derelict suite. Both call the game's.

var executed = 0
var tested = 0

func execute():
	executed += 1
	.execute()

func canBeUsed(by) -> bool:
	tested += 1
	return .canBeUsed(by)
