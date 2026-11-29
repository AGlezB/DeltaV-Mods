# ShipSortByTypeAndPrice - Changes

## 1.0.8
- The code has a blank line above every comment on a declaration, so that none reads as part of the line before it;
  no behaviour changed.

## 1.0.7
- Licensed under the MIT License instead of the GNU GPLv3: the LICENSE in the zip and the README's *About* and
  *Disclaimer* say so.

## 1.0.6
- The highlight the Dealer puts on the entry it lists first, for the keyboard and the gamepad, moves to the new first
  entry after the sort, if the old first one still has it.
- How long the entries are collected before a sort is the constant `SETTLE_TIME`.
- The README is laid out as the others: *What it does and why*, *For modders*.

## 1.0.5
- The README's *Disclaimer* no longer names the author.

## 1.0.4
- The README has a new *Disclaimer*: the game belongs to Kodera Software, the author has no tie to it or to the
  company, and the mod is provided as is, for free, without warranty.

## 1.0.3
- The code moved from `ModMain.gd` to `ShipSortByTypeAndPrice/Code.gd`, which `ModMain.gd` now adds as a node. No
  change in behaviour.
- Adds this CHANGES.md.
- The README no longer states the version (it is in `Mod.manifest` and here), and its Install step says to remove
  any other version of the mod from the `mods` folder.
- The mod's id is now `AGlezB.ShipSortByTypeAndPrice`, and its author is capitalized the same way (both were lowercase).

## 1.0.2
- Adds a `Mod.manifest` (ManifestV2.2).
- The README ends with a note: made with the help of Claude, licensed under the GNU GPLv3.

## 1.0.1
- Fix: a ship fills in its type and price a few frames after it is added to the dealer list, but the mod sorted
  only once, after a fixed wait. On a fresh start it could sort before that data was there, and the list stayed out
  of order until the next in-game hour. It now also sorts again when each entry finishes filling in (its `done`
  signal).
