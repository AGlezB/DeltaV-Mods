# CrewHighlightJobAndSalary - Changes

## 1.0.7
- The code has a blank line above every comment on a declaration, so that none reads as part of the line before it;
  no behaviour changed.

## 1.0.6
- Licensed under the MIT License instead of the GNU GPLv3: the LICENSE in the zip and the README's *About* and
  *Disclaimer* say so.

## 1.0.5
- How long a new entry is left before it is painted is the constant `SETTLE_TIME`.
- The README is laid out as the others: *What it does and why*, *For modders*.

## 1.0.4
- The README's *Disclaimer* no longer names the author.

## 1.0.3
- The README has a new *Disclaimer*: the game belongs to Kodera Software, the author has no tie to it or to the
  company, and the mod is provided as is, for free, without warranty.

## 1.0.2
- The code moved from `ModMain.gd` to `CrewHighlightJobAndSalary/Code.gd`, which `ModMain.gd` now adds as a node:
  edit `JOB_COLOR`, `SALARY_COLOR` and `DIM_COLOR` there. No change in behaviour.
- Adds this CHANGES.md.
- The README no longer states the version (it is in `Mod.manifest` and here), and its Install step says to remove
  any other version of the mod from the `mods` folder.
- The mod's id is now `AGlezB.CrewHighlightJobAndSalary`, and its author is capitalized the same way (both were
  lowercase).

## 1.0.1
- Adds a `Mod.manifest` (ManifestV2.2).
- The README ends with a note: made with the help of Claude, licensed under the GNU GPLv3.
