When a derelict's crew member asks you something and you don't answer in time, they ask again, until you answer.

## What changes

A derelict is a ship left adrift in the rings. When you come close to one, a member of your crew reports it, and you
can send someone over in a space suit to get it running: an EVA. While they talk to you about it, they ask you
questions, and you pick your reply in the *Comms* log of the Onboard Maintenance System (press **J**).

Without the mod, each question waits 30 seconds for your reply. If none comes, the crew member gives up: before
boarding, the derelict is left as it is, and once on board, they head back. Either way the derelict never talks again,
so you lose the EVA, and only your arm can still bring that ship home.

With the mod, when the wait runs out, the crew member asks the same question again, with the same replies, and waits
again, as many times as it takes. Every time it is asked shows in the *Comms* log; reply to the newest one. Your
answer then goes on as it would in the game, so your answers decide how the EVA ends, not how fast you saw the
question.

Near an *ND-LIS Kitsune* derelict, the game gives you only 3 seconds to answer while your ship is within 30 m of it, as
it is while your arm holds it. With the mod, its questions wait the whole 30 seconds there too.

Some things stay as they are in the game:

- Lines that don't ask you anything.
- The talks about a crew member's own story, where saying nothing is part of the story.
- Every other ship's talk.
- Leaving: while you astrogate away, the crew member gives up after 3 seconds, as before.

## Changes how the game plays

In the game, not answering a derelict's question in time ends its EVA, and the derelict never talks again. With the
mod, a question is asked again until you answer, so the EVA only ends the way your answers lead. At an *ND-LIS Kitsune*
derelict, the game's short wait while your ship is close is gone too.

If a derelict's talk does something wrong, try again without the mod before you report a bug to the game's
developers.

## Install

See [Installing mods](Home#installing-mods).

<!-- wiki-values (checked by wiki.ps1)
game-checked: 1.93.1
game: 30 seconds, how long a derelict's question waits for a reply (comms/ConversationPlayer.gd timeout, its default; no derelict line changes it)
game: 3 seconds, the wait while you astrogate away, or while the derelict's AI is off (ships/ship-ctrl.gd aiImpatienceWhenAstrogatingAway, aiHandleImpatience)
game: 30 m, the area around an ND-LIS Kitsune that turns its AI off while your ship is in it (ships/modules/DisableAI.tscn radius 300, on ships/kitsune.tscn)
-->
