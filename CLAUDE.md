# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Only `README.md` (the mods, for players) is imported below. To keep every session light, the repository's other docs
are not: read one only when what is asked needs it, and then the sections it needs.

- `_docs\MODDING.md`: the folders outside the repo, how the game loads a mod and how these mods hook in, the cross-mod
  dependencies, packaging and releasing, testing, the drone bench, the users' wiki, the conventions. Before changing a
  mod, read its Conventions and the sections the change touches, and follow them.
- `_docs\GLOSSARY.md`: the game's terms, one `##` section each. Read a term's section when a request uses it.
- `_docs\GAME.md`: how the game works behind those terms (formulas, figures, spawn rules, what decides what). Read a
  term's section before relying on how that part of the game works.
- `_docs\EVENTS.md`: every random event of the rings (when each one spawns, what it brings, how it ends). Read an
  event's section before relying on it.
- `_docs\FACTIONS.md`: every way to lose or win each faction's goodwill (its standing towards the player in the save),
  and by how much, and what else the player can do with each faction. Read a faction's section before relying on how
  it comes to treat the player or on what it offers.
- `_tests\README.md`: the test harness, which loads with `_tests\CLAUDE.md` when working in `_tests\`. Read it before
  running the tests, to compare with its baseline.

Keep these docs up to date as they ask.

[@README.md](README.md)

## For Claude

- This machine's folders outside the repo (MODDING.md
  [Folders outside the repo](_docs/MODDING.md#folders-outside-the-repo)) are in the git-ignored `paths.local.psd1`: read
  it before using any of them. It can't be imported here, because Claude Code doesn't import `.psd1` files.
- Imports in the repo's `CLAUDE.md` files are written as links, `[@README.md](README.md)`: Claude Code imports the
  link text, and GitHub shows a link instead of a bare `@` line.
- Don't read outside the repo and those folders without asking first.
- Find field names and game behaviour in the newest decompiled game (GAME.md holds what has been found so far); don't
  ship a logging-only build to discover them.
- A game term in a request means what its section of GLOSSARY.md says, with no further explanation: look it up there
  when a word may be one (the `##` headings list them); check a term's English text in the game's `i18n/en.po`, not
  from memory. When a request uses a game term that isn't there, find it in the decompiled game and add it, as a
  section of its own; a term explains every game term it uses, or that term has its own section. A term stays short:
  what it is, its key, where it lives in the game. How it works goes in GAME.md, in a section of the same name that the
  term links. Anything about a random event of the rings (when it spawns, what it brings, how it ends) goes in its
  section of EVENTS.md, the one place for event info, which GAME.md and the term link. What moves a faction's standing
  towards the player, and by how much, goes in its section of FACTIONS.md, and what else the player can do with the
  faction in that section's Other interactions, linking EVENTS.md for an event's details.
- In the repo's docs, italics mark text the game or a mod shows, and a reference to a section is a link
  (MODDING.md [Conventions](_docs/MODDING.md#conventions)).
- A change to anything a mod's page in the users' wiki says (behaviour, settings, a value or text its values block
  lists, a screen its pictures show) updates `_wiki\<ModName>.md` in the release that ships it, written for players as
  MODDING.md [The users' wiki](_docs/MODDING.md#the-users-wiki) says; then run `.\wiki.ps1`. A test build changes only
  what the mod needs to work, with a prerelease version; the release brings everything else up to date (MODDING.md
  [Packaging and releasing](_docs/MODDING.md#packaging-and-releasing)).
