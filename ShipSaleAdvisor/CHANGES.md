# ShipSaleAdvisor - Changes

## 1.0.6
- README: its links to the repository's docs point to `_docs\`, where the docs moved.

## 1.0.5
- After *Prepare*, the Fleet screen's list no longer scrolls to the top. The game's refresh gives the focus to the ship
  you fly, at the top, and the list glides there unless it has moved since its last glide. A sale near the bottom moves
  it, by taking a row out; *Prepare* only replaces a row, so nothing stopped the glide. The list is now put back where
  it was, and the glide stopped, right after that focus, before anything is drawn.
- After *Prepare*, the prepared ship's row no longer disappears and fades back in. The game builds a new row for it,
  which starts transparent, waits for its ship, then flashes in. The new row now shows the old row's look at once
  (picture, texts, markers, and the colours and fonts other mods gave it), skips the fade-in, and takes its picture of
  the prepared ship when the fade-in would have ended.
- The README (*Prepare*, *For modders*) says so.

## 1.0.4
- README: the sections of the repository's docs it points to are links instead of italics, which in those docs now mark
  only text the game shows.

## 1.0.3
- The code has a blank line above every comment on a declaration, so that none reads as part of the line before it;
  no behaviour changed.

## 1.0.2
- The README and the code's comments no longer name other mods: where the mod meets another one, they say what it
  does there in general terms.

## 1.0.1
- Licensed under the MIT License instead of the GNU GPLv3: the LICENSE in the zip and the README's *About* and
  *Disclaimer* say so.
