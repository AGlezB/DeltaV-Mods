# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

The repository's documentation is imported below: `README.md` (the mods, for players), `MODDING.md` (the folders
outside the repo, how the game loads a mod and how these mods hook in, packaging and releasing, testing, the drone
bench, the users' wiki, the conventions) and `GLOSSARY.md` (the game's terms). `GAME.md`, how the game works behind
those terms (formulas, figures, spawn rules, what decides what), isn't imported, to keep every session light: read a
term's section there before relying on how that part of the game works. Nor is `EVENTS.md`, every random event of the
rings (when each one spawns, what it brings, how it ends): read an event's section there before relying on it. The
test harness's documentation, `_tests\README.md`, loads with `_tests\CLAUDE.md` when working in `_tests\`; read it
before running the tests to compare with its baseline. Follow the conventions in every change, and keep these docs up
to date as they ask.

[@README.md](README.md)

[@MODDING.md](MODDING.md)

[@GLOSSARY.md](GLOSSARY.md)

## For Claude

- This machine's folders outside the repo (MODDING.md
  [Folders outside the repo](MODDING.md#folders-outside-the-repo)) are in the git-ignored `paths.local.psd1`: read it
  before using any of them. It can't be imported here, because Claude Code doesn't import `.psd1` files.
- Imports in the repo's `CLAUDE.md` files are written as links, `[@README.md](README.md)`: Claude Code imports the
  link text, and GitHub shows a link instead of a bare `@` line.
- Don't read outside the repo and those folders without asking first.
- Find field names and game behaviour in the newest decompiled game (GAME.md holds what has been found so far); don't
  ship a logging-only build to discover them.
- A game term in a request means what GLOSSARY.md says, with no further explanation; check a term's English text in
  the game's `i18n/en.po`, not from memory. When a request uses a game term that isn't there, find it in the decompiled
  game and add it, as a section of its own; a term explains every game term it uses, or that term has its own section.
  A term stays short: what it is, its key, where it lives in the game. How it works goes in GAME.md, in a section of
  the same name that the term links. Anything about a random event of the rings (when it spawns, what it brings, how it
  ends) goes in its section of EVENTS.md, the one place for event info, which GAME.md and the term link.
- In the repo's docs, italics mark text the game or a mod shows, and a reference to a section is a link
  (MODDING.md [Conventions](MODDING.md#conventions)).
- A change to anything a mod's page in the users' wiki says (behaviour, settings, a value or text its values block
  lists, a screen its pictures show) updates `_wiki\<ModName>.md` in the release that ships it, written for players as
  MODDING.md [The users' wiki](MODDING.md#the-users-wiki) says; then run `.\wiki.ps1`. A test build changes only what
  the mod needs to work, with a prerelease version; the release brings everything else up to date (MODDING.md
  [Packaging and releasing](MODDING.md#packaging-and-releasing)).
