# DerelictPatientCrew - ΔV: Rings of Saturn

When a derelict's crew member asks you a question and no answer comes in time, they ask it again, with the same
replies, until you answer: a derelict's EVA never ends because you were slow to reply.

## Warning
This mod changes how the game plays. Compared to vanilla:
- leaving a derelict's question unanswered no longer ends its EVA. In the game, before boarding the crew member who
  reported it gives up (or the conversation ends without a word), on board the one sent over heads back, and the
  derelict never talks again;
- at an *ND-LIS Kitsune* derelict, the game gives you only a few seconds to answer while your ship is close to it, as
  when your arm holds it (its AI is off then, and the game cuts every wait while a ship's AI is off): the question
  waits its full time there too.

Before reporting a bug with a derelict's conversation to the game's developers, check that it also happens without
the mod.

## What it does and why
- **What:** a derelict's conversation (`comms/conversation/DerelictConversation.tscn`, the one the derelict events
  give a derelict) waits for each reply (the line's `timeout`). When the wait runs out on one of its questions (a
  generic derelict line, `DIALOG_DERELICT_*`, offered with replies), the derelict says the same line again, with the
  same replies, and waits again, for as long as it takes. Older copies stay in the OMS's *Comms* log, where the
  replies are. Your answer then goes on as in the game.
- **Why:** in the game, silence at a question gets the impatience lines ("Captain?", then a line that ends it), or no
  line at all, and the derelict never talks again: one missed reply loses the EVA, and only the arm can still bring
  the derelict home. How an EVA ends should depend on your answers, never on whether you saw the question in time.
- Left as in the game: lines that need no reply (their pause is the line's `noReplyTimeout`), the agenda lines
  (`AGENDA_*`, a crew member's own story), where a silence is part of the story, every other conversation, and
  leaving: while your ship astrogates away, the game's short wait applies and the conversation ends as before.
- The answers that end an EVA (sending nobody, the crew member coming back with nothing or hurt) still end it: the mod
  never changes what a line does, only that a question is asked again.

## For modders
- Script extension of `res://ships/ship-ctrl.gd` (`installScriptExtension` in `ModMain.gd`), every ship's script,
  where the game runs an NPC ship's side of a conversation. The tag `group = Derelict` in `Mod.manifest` names the part
  of the game it changes.
- How the game waits for a reply: `aiDialogSendMessage` picks the next line (`ConversationPlayer.gd` `next`), works
  out the player's replies to it (`getOptions`), broadcasts both (`CurrentGame`'s `broadcast`) and sets
  `aiDialogImpatientlyAt` to the line and `aiDialogImpatience` to its `timeout`, or to its `noReplyTimeout` when it
  has no replies. `aiHandleImpatience`, called every physics frame while the ship waits or its AI is on, counts it
  down, and first cuts it to `aiImpatienceWhenAstrogatingAway` while the player's ship astrogates away
  (`isAstrogatingAway`) or while the ship's `ai` is off; at 0 it calls `aiDialogImpatient`, which goes on with
  `aiDialogSendMessage`: the line's impatience line, or no line, which ends the conversation (`aiEndDialog`, after
  which the ship knows the player's ship and doesn't talk to it again).
- The *ND-LIS Kitsune* (`ships/kitsune.tscn`) carries `ships/modules/DisableAI.tscn`, an area that turns the ship's
  `ai` off while any body is in it (`DisableAI.gd` `checkAI`): the player's ship close by keeps it off, so the game
  cuts every wait of that derelict's conversation. Only astrogating away counts as leaving for the mod.
- Overrides, each falling through to the parent's where the mod doesn't apply:
  - `aiDialogGotReply`: the ship's handler of `CurrentGame`'s `broadcast` (connected in `_ready`), which also hears
    the ship's own lines. A line of its own that is a derelict's question is kept with the replies it was broadcast
    with (`_dpcAsked`, `_dpcReplies`); any other line, or the end of the conversation (a null line), clears it. Then
    the game's.
  - `aiHandleImpatience`: while the ship waits at that question (`_dpcAsking`), the game's countdown without its cut
    for the AI being off; otherwise the game's.
  - `aiDialogImpatient`: while the ship waits at that question, the same line broadcast again with the same replies,
    as `aiDialogSendMessage` broadcasts a line but without running it (`execute`) or picking a new one, and the wait
    set back to its `timeout`; otherwise the game's.
- The replies are kept, not worked out again: `getOptions` logs every line it tests (`Debug.l`), and the game itself
  works them out only once per line.
- A derelict's question: a line this ship broadcasts, not being the player's, named `_DPC_LINE_PREFIX…`, with at least
  one reply, in a conversation (the ship's `dialogTree` node) whose `filename` is `_DPC_CONVERSATION_SCENE`. The ship
  waits at it (`_dpcAsking`) while it is still `aiDialogImpatientlyAt` and the conversation's current line (`at`), and
  the player's ship isn't astrogating away.
- Constants: `_DPC_CONVERSATION_SCENE`, `_DPC_LINE_PREFIX`. Members: `_dpcAsked`, `_dpcReplies`; helpers
  `_dpcIsQuestion`, `_dpcAsking`. No tunables. Other mods may extend `ship-ctrl.gd` too: this one overrides only the
  three functions above, and changes them only at a derelict's question.
- Tested in the harness (`_tests\`, suite `derelict`): a headless Godot 3.6 with the game's `ship-ctrl.gd`,
  `ConversationPlayer.gd` and `DerelictConversation.tscn`, and stubs. The real check is playing the game; it was played
  at an *ND-LIS Kitsune* derelict held by the arm.

## Install
1. In the game folder (next to `Delta-V.exe`), create a folder named `mods`.
2. Put the mod's zip in it, and remove any other version of the mod from there: they would all load. Do not unzip it.
3. Launch the game with `--enable-mods`.

Mods are unofficial and can break after game updates. Keep a backup of your save.

## About
Made with the help of AI (Claude, by Anthropic).
Licensed under the MIT License.

## Disclaimer
ΔV: Rings of Saturn is made and owned by Kodera Software. The game's name, and everything from the game this mod uses
or shows, belong to Kodera Software.

The author of this mod has no tie of any kind to the game or to Kodera Software. Kodera Software didn't make,
check or approve this mod, and doesn't support it.

This mod is provided as is, for free, and without warranty of any kind, express or implied: use it at your own risk.
The MIT License it is licensed under says so in full.
