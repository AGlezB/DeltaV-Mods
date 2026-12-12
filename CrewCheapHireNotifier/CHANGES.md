# CrewCheapHireNotifier - Changes

## 1.13.0
- New setting, *Minimum mentor lead*, in the *Cheap hire alert* group right under *Mentor hiring*, which it needs: its
  row is dimmed and disabled while that switch is off. A job's mentor is its most educated crew member only while
  their Education leads everyone else's in the job by at least this much: the game raises everyone else's towards
  theirs every day, so what a mentor still adds shrinks with that lead. With a smaller lead, or two crew members tied
  at the top, the job has no mentor: no *Mentor* badge, no place beyond the *Crew limit*, and the old mentor counts for
  *Excess* like everyone else, usually first, as the best-paid, so you can let them go. Alone in a job, a crew member
  is still its mentor.
- Someone for hire makes a better mentor only with an Education at least the *Minimum mentor lead* above your most
  educated crew member in the job, mentor or not; their tooltip compares them with that crew member
  (`CREWCHEAPHIRENOTIFIER_MENTOR_TOOLTIP`: "your highest").
- *Your Crew*'s badges also update when the crew's Education grows (`CurrentGame`'s `xpChanged`), since that closes a
  mentor's lead.
- Fix: on the settings screen, the *Mentor hiring* switch switched back when it got the focus again after a change.
  The game's Tuning switch never updates the value it sends on focus; the screen now does.
- `CREWCHEAPHIRENOTIFIER_MIN_MENTOR_LEAD` and `CREWCHEAPHIRENOTIFIER_MIN_MENTOR_LEAD_DESC`;
  `CREWCHEAPHIRENOTIFIER_MENTOR_HIRING_DESC` says so.
- `Settings.gd`: `minMentorLead` in `SETTINGS`, with `enabledWhen`, the switch it needs; `mostEducatedOf()` (the rule
  `mentorOf()` had), `mentorOf()` with the lead; `FORMAT_VERSION` up by one (an older save loads the default).
- `SettingsUI.gd`: `DIMMED`, `GAME_ROW_SLIDER`, `GAME_ROW_RESET`, `_generalRows` and `_enableRows()`.
- README: mentors and their lead, the setting; for modders, the rules, Your Crew's updates, the settings screen.

## 1.12.1
- Fix: with *Mentor hiring* on, hiring a better mentor paid less than the old one marked one more crew member *Excess*
  on *Your Crew* besides the old mentor. The mentor now keeps the place beyond the crew limit while earning at least as
  much as everyone the crew limit keeps: those beyond it don't count, since they are beyond it whether the mentor has
  the place or not (`hasMentorSlot()`).
- Fix: in a full job, hires were judged by the salaries of crew beyond the job's limit too, so a dear crew member
  marked *Excess* let almost anyone with that job count. The best-paid salary hires are judged by now leaves them out
  (`bestPaid()`), in every job, with *Mentor hiring* on or off. With a *Crew limit* of 0, everyone in the job is beyond
  it, so nobody for hire in it counts any more.
- `CREWCHEAPHIRENOTIFIER_SALARY_THRESHOLD_DESC`, `CREWCHEAPHIRENOTIFIER_MENTOR_HIRING_DESC` and
  `CREWCHEAPHIRENOTIFIER_CREW_LIMIT_DESC` say so.
- `Settings.gd`: `_rankedBut()` replaces `_bestPaidBut()`.
- README: the full jobs, the mentor's place and the crew beyond a job's limit; for modders, the rules and why.

## 1.12.0
- Crew beyond a job's limit: while a job has more crew members than its limit (its *Crew limit*, one more for a mentor
  holding the extra place), the best-paid beyond it get a badge on *Your Crew*, left of their salary, in the red of a
  worse stat (`CREWCHEAPHIRENOTIFIER_EXCESS`); of equal salaries, the lower Education first. While *Mentor hiring*
  applies to the job, its mentor is never one of them. The player then dismisses them or raises the limit.
- The alert mark on the Crew screen's tabs: *Hire* while someone there has a badge, *Your Crew* while a job has crew
  beyond its limit. The station menu's Crew entry is marked in either case (before, only for someone for hire).
- `CREWCHEAPHIRENOTIFIER_CREW_LIMIT_DESC` says so.
- `Settings.gd`: `excessOf()`, `isExcess()` and `hasExcess()`; `entryBadge()` takes the badge's colour, by default the
  green of a better stat.
- `Code.gd`: the tabs' marks, `_markCheapHireTab()`, with `_CHEAP_HIRE_CREW_SCREEN`, `_CHEAP_HIRE_CREW_TABS`,
  `_CHEAP_HIRE_YOUR_CREW_TAB`, `_CHEAP_HIRE_HIRE_TAB`, `_cheapHireYourCrewTab` and `_cheapHireHireTab`.
- `YourCrewScreen.gd`: `_CHEAP_HIRE_EXCESS_TEXT` and `_CHEAP_HIRE_EXCESS_BADGE`; `_markCheapHireCrew()` (was
  `_markCheapHireMentor()`), `_cheapHireValueBadge()` (was `_cheapHireMentorBadge()`) and `_placeCheapHireBadge()` (was
  `_placeCheapHireMentorBadge()`), shared by both badges.
- The manifest's `description` and the README: crew beyond a job's limit, and the tabs' marks.

## 1.11.0
- New setting, *Mentor hiring*, a switch in the *Cheap hire alert* group, off at first. A job's mentor is the crew
  member with the highest Education in it (of equals, the best-paid), towards whom the game raises everyone else's in
  the job every day. While it is on:
  - someone for hire with a higher Education than the job's mentor, whatever their salary, marks the Crew entry, and
    gets a Hire screen badge saying so (`CREWCHEAPHIRENOTIFIER_MENTOR_BADGE`), whose tooltip gives both Educations
    (`CREWCHEAPHIRENOTIFIER_MENTOR_TOOLTIP`);
  - while the mentor is also the job's best-paid (equal counts), the job's limit is one more
    (`CREWCHEAPHIRENOTIFIER_MENTOR_LIMIT`, on the badge, its tooltip and the *Crew limit* rows, coloured by that limit),
    the mentor's salary is left out of the best-paid that cheap hires are judged by, and a hire counts only if they
    earn no more than the mentor, whatever the threshold and the tolerance say: earning more, they would become the
    best-paid, and the mentor would lose the extra place;
  - *Your Crew* marks each job's mentor with a badge left of their Education (`CREWCHEAPHIRENOTIFIER_MENTOR`, or
    `CREWCHEAPHIRENOTIFIER_MENTOR_SLOT` while they hold the extra place);
  - a job with a *Crew limit* of 0, or nobody in it, has no mentor.
- The mark and the badges also update when the crew's Education grows (`CurrentGame`'s `xpChanged`).
- Fix: a crew member dismissed while still for hire shows on the Hire screen at once, with their badge, instead of on
  the next day: the screen is filled again on every change of the crew (`employmentChanged`), and the menu was already
  marked for them.
- `CREWCHEAPHIRENOTIFIER_BADGE` and `CREWCHEAPHIRENOTIFIER_HIRED_TOOLTIP` take the limit as a text (`%s`), which may
  hold the mentor's +1.
- The saved settings hold the switch too (`FORMAT_VERSION` up by one); an older save loads with it off.
- New script, `YourCrewScreen.gd`, a script extension of `enceladus/CurrentCrewManagement.gd` (*Your Crew*).
- `Settings.gd`: each setting in `SETTINGS` has a `type` (`"float"` for a slider, `"bool"` for a switch);
  `mentorHiring`; `jobLimit()`, `mentorOf()`, `hasMentorSlot()`, `isBetterMentor()` and `isMentor()`; the static
  `entryBadge()`, the look the Hire screen's badge and *Your Crew*'s share, moved from `HireScreen.gd`
  `_cheapHireBadge()`, with `_BADGE_SCRIPT` (was `HireScreen.gd` `_CHEAP_HIRE_BADGE_SCRIPT`).
- `HireScreen.gd`: `_CHEAP_HIRE_MENTOR_TOOLTIP`, `_CHEAP_HIRE_MENTOR_BADGE`, `_CHEAP_HIRE_MENTOR_LIMIT`,
  `_CHEAP_HIRE_PERCENT`, `_cheapHireLimitText()` and `_cheapHirePercent()`. `SettingsUI.gd`: `MENTOR_LIMIT` and
  `_refreshCrewLimit()`; `_limitRows` replaces `_valueLabels`.
- README: *Mentor hiring*, *Your Crew*'s badge, and the Hire screen filled again on a change of the crew.

## 1.10.4
- The code has a blank line above every comment on a declaration, so that none reads as part of the line before it;
  no behaviour changed.

## 1.10.3
- The README and the code's comments no longer name other mods: where the mod meets another one, they say what it
  does there in general terms.

## 1.10.2
- Licensed under the MIT License instead of the GNU GPLv3: the LICENSE in the zip and the README's *About* and
  *Disclaimer* say so.

## 1.10.1
- With a gamepad, the Shift badge's tooltip shows while the Crew entry is highlighted: a gamepad shows no hover
  (`attachTooltip()` with the entry as its `focusOwner`).
- Comments in `Code.gd` name `Badge.gd`'s `PAD_BUTTON` instead of the button it holds.
- This file: 1.10.0's entry on `Badge.gd` corrected: of the Hire screen badge it holds only the tooltip, and
  `HireScreen.gd` `_cheapHireBadge()` still builds its look.
- README: the badge's tooltip with a gamepad.

## 1.10.0
- Shift+Click has a gamepad twin: on the highlighted Crew entry, the `PAD_BUTTON` button pressed while the
  `PAD_MODIFIER` one is held opens the settings too (constants of the new `Badge.gd`).
- A small badge beside the station menu's Crew entry tells how to open the settings: it reads Shift, or the gamepad
  twin (`PAD_TEXT`) while the game is played with a gamepad (the game's Controls setting, or with Auto the device last
  used). Hovering it shows how, in a tooltip that follows the control scheme too. The tooltip was the Crew entry's: the
  entry has none now.
- The settings screen has a description window, as the game's Tuning screen does: under the title, what the selected
  setting does, then the details.
- The Hire screen badge's tooltip shows sooner, without the hover sound; with a gamepad, it shows while the entry's
  Hire button has the focus.
- New script, `Badge.gd` (the same file in every mod that has a Shift badge): the Shift badge's look and tooltip, the
  Hire screen badge's tooltip, and the gamepad's twin of Shift+Click. Constants `PAD_MODIFIER`, `PAD_BUTTON`,
  `PAD_MODIFIER_NAME`, `PAD_BUTTON_NAME`, `PAD_TEXT`, `SMALL_FONT_THEME`, `TOOLTIP_DELAY`, `TOOLTIP_FADE` and
  `BUTTON_HOVER_MUTE`; `isPadShortcut()`, `dress()`, `hangBeside()`, `setShiftTooltips()` and `attachTooltip()`.
- `i18n/en.po`: `CREWCHEAPHIRENOTIFIER_SETTINGS_TOOLTIP` reworded (it is the badge's); new
  `CREWCHEAPHIRENOTIFIER_SETTINGS_TOOLTIP_PAD`, `CREWCHEAPHIRENOTIFIER_SALARY_THRESHOLD_DESC`,
  `CREWCHEAPHIRENOTIFIER_SALARY_TOLERANCE_DESC` and `CREWCHEAPHIRENOTIFIER_CREW_LIMIT_DESC`.
- `Code.gd`: `_crewButton`, `_crewKey` and `_settings` renamed `_cheapHireButton`, `_cheapHireKey` and
  `_cheapHireModel`; new `_CHEAP_HIRE_SETTINGS_TOOLTIP_PAD`, `_CHEAP_HIRE_TUNING_SCREEN`, `_CHEAP_HIRE_BADGE_SCRIPT`,
  `_cheapHireShiftBadge` and `_makeCheapHireShiftBadge()`.
- `HireScreen.gd`: new `_CHEAP_HIRE_CURRENCY` and `_CHEAP_HIRE_BADGE_SCRIPT`; the badge is a `Badge.gd`.
- `SettingsUI.gd`: new `GAME_ROW_VALUE`, `GAME_WINDOW_MARGIN`, `GAME_WINDOW`, `GAME_WINDOW_INSIDE`,
  `DESCRIPTION_SUFFIX`, `DESCRIPTION_LINES`, `_description`, `_descriptionWindow()`, `_copyMargins()` and
  `_keepDescriptionHeight()`; `_colorBelowLimit`, the crew screens' colour for an equal stat, colours a Crew limit row
  with fewer hired than its limit (white, as before).
- README: the Shift badge, the gamepad twin, the descriptions, `Badge.gd`; the other mods on the station menu.

## 1.9.2
- The README's *Disclaimer* no longer names the author.

## 1.9.1
- The README has a new *Disclaimer*: the game belongs to Kodera Software, the author has no tie to it or to the
  company, and the mod is provided as is, for free, without warranty.

## 1.9.0
- On the settings screen, a Crew limit row's value turns light red (the crew screens' colour for a worse stat) while
  more crew members with that job are hired than its limit, and green (their colour for a better stat) when exactly as
  many.
- `SettingsUI.gd`: `GAME_CREW_ENTRY` and `_colorCrewLimit()` added.
- README: the colours.

## 1.8.0
- On the settings screen, each Crew limit row shows how many crew members with that job you have hired before the
  limit, as the Hire screen badge does.
- `i18n/en.po`: `CREWCHEAPHIRENOTIFIER_CREW_LIMIT_VALUE` added. `SettingsUI.gd`: `CREW_LIMIT_VALUE` and
  `_hiredFormat()` added.
- README: the Crew limit rows' value.

## 1.7.0
- The Hire screen badge shows, after the capitals of the mod's name, how many crew members with that job you have
  hired (active, benched or on leave) out of its crew limit, the same two numbers as its tooltip's second line.
- `i18n/en.po`: `CREWCHEAPHIRENOTIFIER_BADGE` added. `HireScreen.gd`: `_CHEAP_HIRE_BADGE_TEXT` and
  `_cheapHireBadgeText()` added.
- README: the badge's text.

## 1.6.1
- The mod's id is now `AGlezB.CrewCheapHireNotifier`, and its author is capitalized the same way (both were lowercase).
  Settings saved under the old id are not read: they start from the defaults.

## 1.6.0
- The Hire screen badge's tooltip has a second line: how many crew members with that job you have hired (active,
  benched or on leave) out of its crew limit.
- `i18n/en.po`: `CREWCHEAPHIRENOTIFIER_HIRED_TOOLTIP` added. `HireScreen.gd`: `_CHEAP_HIRE_HIRED_TOOLTIP` added.
- README: the tooltip's second line.

## 1.5.0
- The settings screen lists the crew limits in alphabetical order of the jobs' names, in the game's language, instead
  of the game's order.
- `SettingsUI.gd`: `_jobsByName()` added. README: the order of the rows.

## 1.4.0
- New *Crew limit* for each job (the game's jobs, `CurrentGame.occupations`), in a second group of the settings
  screen, starting at `CREW_LIMIT_MAX`. A job with that many crew members or more (active, benched or on leave) is
  full: a hire in it counts only while earning less than your best-paid crew member in that job, whatever the
  threshold and the tolerance say. With a limit of 0 and nobody in the job, nobody in it counts.
- On the Hire screen, a full job's badge says the job is full and gives the salary to beat.
- The mod's texts are in `i18n/en.po`, loaded by `ModMain.gd`, so they can be translated. The Crew entry's tooltip
  now follows a language change too.
- `Code.gd`: `ALERT_FORMAT` and `SETTINGS_TOOLTIP_FORMAT` are replaced by the translation keys `_CHEAP_HIRE_ALERT`
  and `_CHEAP_HIRE_SETTINGS_TOOLTIP`. `HireScreen.gd`: `LIMIT_TOOLTIP_FORMAT` by `_CHEAP_HIRE_LIMIT_TOOLTIP`;
  `_CHEAP_HIRE_FULL_TOOLTIP` and `_cheapHireTooltip()` added. Their texts are edited in `en.po`.
- `Settings.gd`:
  - every `label` in `SETTINGS` is a translation key; `perJob` added, for a setting with one value per job;
  - `CREW_LIMIT_MAX`, `jobs()`, `isPerJob()`, `crewCount()`, `bestPaid()` and `isJobFull()` added; `getValue()` and
    `setValue()` take the job of a per-job setting;
  - values are snapped to their step;
  - `FORMAT_VERSION` raised: the crew limit is saved as a dictionary by job key.
- `SettingsUI.gd`: `GROUP_LABEL` is a translation key; the groups are in an `Items` box, as in the Tuning screen.
- README: the crew limit, the settings screen, the texts, the rule, the model and the members.

## 1.3.0
- The *Salary tolerance* can be negative, down to the minimum in `SETTINGS`: a hire must then earn at least that much
  less than your best-paid crew member in that job.
- The tolerance applies only to that salary, never to the *Salary threshold*, which is now a floor of its own: with
  nobody in a job, or a best-paid below the threshold even after the tolerance, a hire counts at or below the
  threshold. Before, the tolerance raised the threshold too.
- Fix: hovering the Hire screen badge shows its tooltip in the game. The released game shows no Godot tooltips; the
  badge is now registered with the game's own tooltip node (`PlaySoundsOnTheseButtons`), which also plays its hover
  sound.
- `Settings.gd`: `limitFor()` changed accordingly. README: the tolerance, the threshold and the tooltip.

## 1.2.2
- The Hire screen's badge sits above the values of the entry's details, right-aligned with them, instead of above the
  labels.
- README: where the badge sits and how it is placed.

## 1.2.1
- The Hire screen's badge sits directly above the entry's details (Name, Occupation, …), left-aligned with them,
  instead of in the entry's top-left corner.
- `HireScreen.gd`: `_cheapHireAnchor()` added.
- README: where the badge sits and how it is placed.

## 1.2.0
- The Hire screen's mark is now a badge in the top-left corner of each qualifying entry: the capitals of the mod's
  name in the game's button frame, outlined and lettered in the entry's `colorBetter`. It replaces the green Hire
  button label, which was hard to notice; the Hire button is the game's again.
- The limit's tooltip (`LIMIT_TOOLTIP_FORMAT`) is on the badge.
- `HireScreen.gd`: `_HIRE_COLOR_NAMES`, `_markCheapHire()` and `_unmarkCheapHire()` removed; `_CHEAP_HIRE_BADGE`,
  `_cheapHireBadge()` and `_cheapHireInitials()` added.
- README: the badge, how it is placed and drawn, and the members.

## 1.1.0
- The Hire screen shows who triggered the mark: everyone who qualifies has their Hire button's label in the screen's
  "better" green (each state's color tinted with the entry's `colorBetter`), and a tooltip on it with the limit for
  their job (`LIMIT_TOOLTIP_FORMAT`).
- New script extension `HireScreen.gd`, of `res://enceladus/HireableCrew.gd`, installed by `ModMain.gd`. It stacks with
  CrewPerfectSort, which extends the same script, in either load order.
- The rule moved from `Code.gd` into the settings model, as `limitFor(occupation)` and `isCheapHire(member)`, shared by
  the menu and the Hire screen; `_cheapHireAvailable()` uses it. No change in behaviour.
- README: the Hire screen's mark, the new constant, the new members and how they were tested. `Mod.manifest`'s
  description mentions the Hire screen.
