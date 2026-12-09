# LidarContactCallout - Changes

## 1.2.0
- The hostile callout reads "Approaching hostile, …" instead of "Hostile approaching, …": the ring is crossed whether
  the contact or the ship moves.
- Hostile contacts at most `CALLOUT_HOSTILE_GROUP` apart, in a chain, are one group, called out as one contact: a ring
  is called out once for the group, from its nearest member to cross it, as "Approaching hostiles, <count> contacts,
  bearing <bearing>, distance <ring>", and only a ring nearer than any of its members has been inside. A minefield or
  a hive's drones no longer give one line per contact at each ring, each replacing the one before. A hostile contact
  on its own is called out as before.
- New constant `CALLOUT_HOSTILE_GROUP`, which may be edited inside the zip, and `_CALLOUT_HOSTILE_GROUP`; new function
  `_calloutGroups()`; `_calloutSay()` takes the callouts as pairs of a text key and its values, so one list can mix
  texts. New text `LIDARCONTACTCALLOUT_HOSTILE_GROUP` in `i18n/en.po`.
- The README describes the groups.

## 1.1.0
- A marked contact the ship is hostile to, as the astrogator's mark shows it, is called out at once each time it
  crosses a ring coming closer: rings `CALLOUT_HOSTILE_STEP` apart, from `CALLOUT_HOSTILE_RANGE` in. The line is
  "Hostile approaching, {identified <transponder>|UIO}, bearing <bearing>, distance <ring>", with the Pilot tab's
  bearing and the ring crossed as the distance. Hostile is the mark's test (`hud/ShipMark.gd` `handleIff`): the ship's
  fear or hostility towards the contact, less its support, above the mark's `iffMin`, so the IFF slider counts. Only a
  ring nearer than any the contact has been inside is called out, until it goes back beyond the outermost ring by one
  step; a contact first marked, or turning hostile, inside a ring is called out from the next ring on. The line waits
  for no settle time, conversation or comms line, and the regular callouts wait `CALLOUT_AFTER_COMMS` behind it;
  during a cutscene it is left unsaid.
- New constants `CALLOUT_HOSTILE_RANGE` and `CALLOUT_HOSTILE_STEP`, which may be edited inside the zip, and
  `_CALLOUT_HOSTILE`, `_CALLOUT_SHIP_MARK`, `_CALLOUT_SHIP_MARK_PROPERTY` and `_CALLOUT_HOSTILE_MIN_FALLBACK`; new
  variables `_calloutHostileMin` and `_calloutNearest`; new functions `_calloutReadHostileMin()`, `_calloutRing()`,
  `_calloutIsHostile()`, `_calloutHostiles()` and `_calloutCanSay()`; `_calloutSay()` takes the callout's text key. New
  text `LIDARCONTACTCALLOUT_HOSTILE` in `i18n/en.po`.
- The README describes the hostile callouts.

## 1.0.4
- The code has a blank line above every comment on a declaration, so that none reads as part of the line before it;
  no behaviour changed.

## 1.0.3
- The README and the code's comments no longer name other mods: where the mod meets another one, they say what it
  does there in general terms.

## 1.0.2
- Licensed under the MIT License instead of the GNU GPLv3: the LICENSE in the zip and the README's *About* and
  *Disclaimer* say so.

## 1.0.1
- A contact first found nearer than `CALLOUT_MIN_RANGE` to the ship, by its exact distance, is no longer called out:
  a ship the arm lets go of (its Pilot tab row went while it was held, and the LIDAR finds it again when let go) or
  something out of the hold. A row found that close isn't said while it stays, even once beyond that range; an object
  with no row, for the rest of the dive. One whose row goes and is found again farther out is New, and one said from
  farther out still gets its Updated callout when marked close.
- New constant `CALLOUT_MIN_RANGE`, which may be edited inside the zip; new function `_calloutTooClose()` and constant
  `_CALLOUT_UNITS_PER_METRE`, which `_calloutValues()` uses too.
