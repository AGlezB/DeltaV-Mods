# CrewCheapHireNotifier - ΔV: Rings of Saturn

Marks the Crew entry of the Enceladus Prime menu while someone cheap is for hire, or while a job has more crew than you
want, and shows who: on the Hire screen, and on Your Crew.

## What it does and why
- **What:** the limit for a job is the higher of the *Salary threshold* setting and the salary of your best-paid crew
  member with that job changed by the *Salary tolerance* setting. While the Hire list has someone whose salary is at
  most the limit for their job (equal counts), the station menu's Crew entry gets a mark: it reads as the
  `CREWCHEAPHIRENOTIFIER_ALERT` text says, with the entry's own text (in the game's language) in place of `%s`. It is
  marked the same way while a job has crew beyond its limit (below). While neither is the case, the entry is the
  game's own.
- **Full jobs:** each job (Pilot, Mechanic, Geologist, Astrogator: the jobs the game draws everyone for hire from) has
  a *Crew limit*, how many crew members with that job you want. Once you have that many or more, the job is full, and
  a hire in it counts only while earning less than your best-paid crew member in that job, leaving out those beyond
  its limit (below), who are going: hiring them would mean replacing someone, and only a cheaper hire saves money. The
  threshold and the tolerance don't apply to a full job. With a limit of 0, nobody for hire in the job counts: everyone
  in it is beyond the limit. Each limit starts at the most it can be (`CREW_LIMIT_MAX`), so no job is full until you
  lower its limit.
- **Mentors** (with the *Mentor hiring* setting on; it starts off): a job's mentor is your crew member with the highest
  Education in it, while that Education leads everyone else's in the job by at least the *Minimum mentor lead*
  setting. Every day the game raises everyone else's Education in the job towards the mentor's (`CurrentGame.gd`
  `giveXp`), so a better mentor raises the whole job. It raises the mentor's too, but more slowly, so the lead shrinks
  every day, ever more slowly, and never quite closes (see GAME.md [Crew stats](../_docs/GAME.md#crew-stats)). What a
  mentor still adds is in proportion to that lead: once it is below the setting, the job has no mentor, and the old
  one counts with the rest of the crew (below), so you can let them go. Two crew members tied at the top have no lead,
  so neither is the mentor; one alone in a job is its mentor. Then:
  - someone for hire with an Education at least the *Minimum mentor lead* above your most educated crew member in the
    job (its mentor or not) counts, whatever their salary: they would make a better mentor;
  - while the mentor is also your best-paid in the job (equal counts), leaving out those beyond the limit, the job has
    a place for them beyond its crew limit: its limit is one more (+1), and the mentor's salary is left out of the
    best-paid salary cheap hires are judged by, so a mentor hired at a price, for their Education, takes no cheap place
    and doesn't let every hire count. A hire then counts only if they earn no more than the mentor, whatever the
    threshold and the tolerance say: earning more, they would become the best-paid, and the mentor would lose the place,
    taking the job over its limit. A cheap hire never takes the place away;
  - those beyond the limit don't count against the mentor: they are beyond it whether the mentor has the place or not,
    so a new mentor paid less than the old one keeps the place, and only the old one is beyond the limit;
  - a mentor paid less than someone the crew limit keeps is one of the cheap crew, and the job counts as it does with
    the setting off;
  - a job with a crew limit of 0, or nobody in it, has no mentor: nobody to teach.
- **On the Hire screen:** everyone who qualifies gets a badge above the values of their details (their name,
  occupation, …), right-aligned with them: the capitals of the mod's name (CCHN), then how many crew members with
  their job you have hired out of its limit, as the `CREWCHEAPHIRENOTIFIER_BADGE` text says, with the mentor's place as
  the `CREWCHEAPHIRENOTIFIER_MENTOR_LIMIT` text adds it while the job has one; for a better mentor, followed by a word
  saying so, as the `CREWCHEAPHIRENOTIFIER_MENTOR_BADGE` text says. It is drawn in the game's button frame, outlined and
  lettered in the light green the screen already uses for a better stat. Hovering the badge shows the limit for their
  job in the game's own tooltip, as the `CREWCHEAPHIRENOTIFIER_LIMIT_TOOLTIP` text says; in a full job, that the job is
  full and the salary to beat, as the `CREWCHEAPHIRENOTIFIER_FULL_TOOLTIP` text says; for a better mentor, their
  Education and that of your most educated crew member in the job, in whole percent, as the
  `CREWCHEAPHIRENOTIFIER_MENTOR_TOOLTIP` text says (the game shows Education only as a level, too coarse to compare
  them by). A last line spells out the badge's two numbers, as the
  `CREWCHEAPHIRENOTIFIER_HIRED_TOOLTIP` text says. With a gamepad, the tooltip shows while the entry's Hire button is
  highlighted. The rules are the menu entry's, so the menu is marked exactly when someone there has a badge.
- **On Your Crew** (with *Mentor hiring* on): each job's mentor gets a badge in the same look, left of their Education,
  reading as the `CREWCHEAPHIRENOTIFIER_MENTOR` text says, or as the `CREWCHEAPHIRENOTIFIER_MENTOR_SLOT` one while they
  hold the place beyond the crew limit.
- **Crew beyond a job's limit:** while you have more crew members with a job than its limit (the *Crew limit*, one
  more while the job's mentor holds the place beyond it), the ones beyond it get a badge on Your Crew, left of their
  salary, reading as the `CREWCHEAPHIRENOTIFIER_EXCESS` text says, in the same frame outlined and lettered in the light
  red the crew screens use for a worse stat. They are the best-paid in the job, and of equal salaries the one with the
  lower Education; while *Mentor hiring* applies to the job, never its mentor, who is there for their Education. Once
  the mentor's lead falls below the *Minimum mentor lead*, the job has no mentor, and the old one, usually the
  best-paid, is the first beyond the limit. You then decide whether to dismiss them or raise the limit. Meanwhile they
  don't count as your best-paid for cheap hires (above). A job with a limit of 0 has no mentor, so everyone in it is
  beyond it.
- **The Crew screen's tabs** get the same mark as the menu entry, the `CREWCHEAPHIRENOTIFIER_ALERT` text with the tab's
  own title: Hire while someone there has a badge, Your Crew while a job has crew beyond its limit. The menu entry is
  marked in either case, so the tabs say which screen to look at.
- **The tolerance:** a percentage of your best-paid crew member's salary in that job. A positive one lets a hire earn
  up to that much more and still count (50 % would let a salary up to half as much again count); a negative one
  requires them to earn at least that much less (−20 %: a fifth less, or more); 0 % means as much or less. Its range is
  in `SETTINGS` (see *Settings*).
- **The threshold** is a floor of its own, whatever crew you have hired: the tolerance never changes it. With nobody in
  a job, or with your best-paid in it below the threshold even after the tolerance, a hire counts at or below the
  threshold. The one cap on it is a mentor's place (above).
- **Who counts as your crew:** everyone you have hired, active, benched or on leave, since all of them draw wages. That
  goes for the crew limit too.
- **When it updates:** as you arrive at the station, every in-game day (the Hire list only changes from one day to the
  next), whenever you hire or fire someone, when the crew's Education grows, when you change a setting, and when the
  game's language changes. The Hire screen also when it is first opened, and it is filled again whenever you hire or
  fire someone: someone you fire while still for hire is back on the list at once.
- **Why:** so you know when the Hire screen is worth a look without opening it every day, and who to look at once
  there. The crew limit keeps it quiet about jobs you already have enough people in, except for a cheaper
  replacement, and points out the crew you pay beyond it, the dearest first, when you lower it. *Mentor hiring* points
  out the one hire worth paying more for, and keeps that hire from crowding out the cheap ones; the *Minimum mentor
  lead* tells you when that mentor has taught the job most of what they can, so you pay them no longer than worth it.
- **Settings:**
  - **Shift+Click** the Crew entry to open them, or use its gamepad twin: highlight the entry, hold the `PAD_MODIFIER`
    button and press the `PAD_BUTTON` one (constants of `CrewCheapHireNotifier/Badge.gd`). A plain click still opens
    the Crew screen. A small badge beside the entry says so: it reads Shift, or the gamepad twin as `PAD_TEXT` names it
    while the game is played with a gamepad (the game's *Controls* setting, or with *Auto* the device last used).
    Hovering it shows the `CREWCHEAPHIRENOTIFIER_SETTINGS_TOOLTIP` text; with a gamepad, which shows no hover,
    highlighting the entry shows the `CREWCHEAPHIRENOTIFIER_SETTINGS_TOOLTIP_PAD` one. The settings open where the
    Tuning screen does, with the same frame and the game's own Tuning sliders, and close the way the game's screens do:
    Esc, the gamepad's B or Start button, or picking another entry of the menu.
  - Under the title, a window shows what the selected setting does, then the details, as the game's Tuning screen
    describes its own settings.
  - Two groups: *Cheap hire alert* with the *Salary threshold*, the *Salary tolerance*, *Mentor hiring* and the
    *Minimum mentor lead*, then *Crew limit* with one row per job, in alphabetical order of the jobs' names in the
    game's language. Each row has a slider, or for *Mentor hiring* the game's Tuning switch, and a button that resets
    it to its default. The *Minimum mentor lead* applies only with *Mentor hiring* on: while it is off, its row is
    dimmed, and its slider and reset button do nothing. A change applies at once. A *Crew limit* row shows how many
    crew members with that job you have hired before the limit, as the `CREWCHEAPHIRENOTIFIER_CREW_LIMIT_VALUE` text
    says, counted as the screen opens, with the mentor's place as the `CREWCHEAPHIRENOTIFIER_MENTOR_LIMIT` text adds it
    while the job has one. The two numbers turn light red, the crew screens' colour for a worse stat, while you have
    hired more than the limit (the mentor's place included), and green, their colour for a better stat, when exactly
    as many. A crew limit lowered below the crew hired marks the crew beyond it on Your Crew at once.
  - They are kept in your save game, each save with its own, and written to disk the next time the game saves (when
    you launch a dive, or quit through the pause menu). A new game, or a save made before the mod, starts from the
    defaults.
  - Each setting's default, range and step are in `SETTINGS` at the top of `CrewCheapHireNotifier/Settings.gd`, inside
    the zip, with `CREW_LIMIT_MAX` above it; a crew limit's apply to every job. The mod's texts (the mark, the Hire
    screen and Your Crew badges, the tooltips, the settings' names and descriptions, the crew limit rows' value) are in
    `CrewCheapHireNotifier/i18n/en.po`.

## For modders
- Six scripts: `Code.gd` (the station menu's script extension: the Crew entry and the Crew screen's tabs, opening the
  settings), `HireScreen.gd`
  (the Hire screen's script extension), `YourCrewScreen.gd` (Your Crew's script extension), `SettingsUI.gd` (the
  settings screen), `Settings.gd` (the settings model, the rules and the crew screens' badge look, which the other four
  share) and `Badge.gd` (the badges: the Shift badge beside the Crew entry and the crew screens', and the gamepad's twin
  of Shift+Click). The texts are in `i18n/en.po`.
- Script extension of `res://enceladus/EnceladusMenu.gd` (`installScriptExtension` in `ModMain.gd`): the script of the
  station menu, the `Options` root of `enceladus/EnceladusMenu.tscn` instanced in `enceladus/Enceladus.tscn`. Its only
  function is `disable()`, which the mod leaves alone. The tag `group = EnceladusMenu` in `Mod.manifest` names that
  game script.
- The Crew entry is the menu's `Crew` child, a plain `Button` with no script whose text is the translation key
  `ENCELADUS_CREW`. A Godot 3 `Button` translates its own text. The mod reads the key from the button and puts it back
  while there is nothing to mark, so the game shows its own label. While marked, the text is
  `tr(_CHEAP_HIRE_ALERT) % tr(key)`. A language change (`Settings.gd` calls `TranslationServer.set_locale`) sends
  every node `NOTIFICATION_TRANSLATION_CHANGED`, and the mod then sets the text again, because the button cannot
  translate text that is already translated.
- **The Crew screen's tabs:** the Crew screen is the station's right-hand screen `_CHEAP_HIRE_CREW_SCREEN`
  (`enceladus/Crew.tscn` in `enceladus/Enceladus.tscn`); its tabs, a `TabContainer` at `_CHEAP_HIRE_CREW_TABS`, are
  `Tabs` nodes named by their titles' translation keys, `_CHEAP_HIRE_YOUR_CREW_TAB` and `_CHEAP_HIRE_HIRE_TAB`. A
  Godot 3 `TabContainer` draws a tab's title through `tr()`: the node's name until `set_tab_title` sets one. Marked, a tab's
  title is `tr(_CHEAP_HIRE_ALERT) % tr(name)` (`_markCheapHireTab()`); unmarked, its name again, so the game's own
  title comes back. The game never sets those titles. `_updateCheapHire()` sets the entry and both tabs together, from
  `_cheapHireAvailable()` (Hire) and the settings model's `hasExcess()` (Your Crew), so they can't disagree, also
  before the Crew screen is first opened; on a language change too, since a marked title is already translated. The
  station builds the menu and the Crew screen together, so `_ready` finds the tabs; without them, they are left alone.
- The data are the game's own: `CurrentGame.getAvailableCrew()`, the call `HireableCrew.gd` `fillCrew` fills the Hire
  list with, and `CurrentGame.state.crew`, your crew by full name. Every entry has `occupation` and `salary`. A salary
  never changes once someone is hired (`randomizeAvailableCrewMember` sets it, in whole hundreds).
- **The rules** are the settings model's, so the menu and the crew screens can't disagree. Over
  `CurrentGame.state.crew`: `crewCount(occupation)` (your crew with that job), `mostEducatedOf(occupation)` (the one
  with the highest `talent`, shown as Education, of equals the best-paid; null with nobody), `mentorOf(occupation)`
  (`mostEducatedOf`, while their `talent` leads everyone else's in the job by at least `minMentorLead`, or alone in it;
  null otherwise, a tie at the top included), `hasMentorSlot(occupation)` (while
  mentor hiring applies to the job: the switch on, the occupation one of `jobs()`, since passengers are listed with the
  crew, and its crew limit at least 1; only while the mentor's salary is at least that of everyone else in the job the
  crew limit keeps: the others sorted as `excessOf` sorts them (`_rankedBut()`), but the first ones, those `excessOf`
  gives with the slot), `bestPaid(occupation)` (the highest salary among them, leaving out `excessOf`'s and, while the
  job has the slot, the mentor; -1 with nobody left), `jobLimit(occupation)` (the crew limit, one more with the slot),
  `isJobFull(occupation)` (`crewCount` at least `jobLimit`) and `limitFor(occupation)` (the higher of the threshold
  and `bestPaid` times one plus the tolerance, the tolerance never applying to the threshold, then, with the slot, no
  more than the mentor's salary). `isCheapHire(member)`: in a full job, `salary` below `bestPaid` (never with nobody
  left, as with a crew limit of 0); otherwise `salary` at most `limitFor`. `isBetterMentor(member)`: while mentor
  hiring applies to the job, a `talent` at least `minMentorLead` above `mostEducatedOf`'s, the job's mentor or not, so
  that once hired they would be its mentor. Both take a hire list member or a Hire screen entry alike, since both have
  `occupation`, `salary` and `talent`.
  `isMentor(member)` (a crew entry or a member of the crew, told apart by `fullName`) is the mentor while mentor hiring
  applies. Every rule that names the mentor takes `mentorOf`, so a job whose mentor's lead fell below the minimum
  counts as one without a mentor: no slot, no cap, and the old mentor among the rest for `excessOf`.
  `excessOf(occupation)`: your crew with that job beyond `jobLimit`, empty for anything but one of `jobs()`
  and for a job within its limit; everyone in the job but the mentor while mentor hiring applies, sorted by `salary`
  (highest first), then `talent` (lowest first), then `fullName`, so the same people are picked every time, and the
  first `crewCount` less `jobLimit` of them. While mentor hiring applies the crew limit is at least 1, so everyone else
  is enough. `isExcess(member)` (either kind `isMentor` takes) is one of them; `hasExcess()`, some job of `jobs()` with
  `crewCount` above `jobLimit`.
- **Why the best-paid are excess:** a job beyond its limit costs more wages than you want to pay, and dismissing the
  best-paid saves the most. The mentor is kept, since a mentor is hired for their Education and raises everyone else's
  in the job, until their lead falls below the minimum.
- **Why a minimum lead:** each day the game moves everyone else's Education a share of the way to the job's best
  (`mentorXpGain`), and everyone's, the best's too, a share of the way to 1 (`normalXpGain`), so the gap between the
  mentor and each other crew member shrinks by the same share every day, whatever its size, and never closes. Letting
  the mentor go leaves the next most educated as the job's best, so it costs everyone else in the job the same: a share
  of the mentor's lead over that crew member, at most, and less as time goes by (GAME.md
  [Crew stats](../_docs/GAME.md#crew-stats) gives the figures). Below a small lead the mentor adds little, while their
  salary, usually the job's highest, stays the same.
- **Why `bestPaid` leaves the excess out:** they are going, and judged by their salaries, hires dearer than the crew
  kept would count: a dear crew member beyond the limit would let almost anyone in the job count.
- **Why the slot needs the mentor to be the best-paid:** a mentor is hired at a price, for their Education, and the
  slot keeps that hire from taking a cheap place or raising the salary cheap hires are judged by. A mentor paid less
  than someone the crew limit keeps costs no more than the cheap crew, so the job counts as with the switch off. Those
  beyond the crew limit don't count: they are beyond it whether the mentor has the slot or not, and once they go the
  mentor is the best-paid again; counting them would take the slot away and mark one more crew member as excess.
  `hasMentorSlot` skips the same crew members `excessOf` then gives, so letting them go never takes it away. A cheap
  hire earning more than the mentor would become the best-paid and end the slot, taking the job over its limit, hence
  the cap in `limitFor`; in a full job, `bestPaid` without the mentor and the excess is never above the mentor's
  salary.
- It updates on `CurrentGame`'s `dayPassed` (`advanceTimeBySeconds` emits it once the clock has moved, so the new
  day's list is ready), `employmentChanged` (`hireCrewmember`, `fireCrewmember`, `setMemberActive`, among others) and
  `xpChanged` (`giveXp`, after `dayPassed`: the mentor is judged by Education), and on the settings'
  `settingsChanged`. The menu is rebuilt on every return to the station, and its connections go with it.
- **Shift+Click:** Godot 3 emits a Control's `gui_input` signal before it calls the Control's own `_gui_input`, and
  `accept_event()` there stops the event (`Viewport::_gui_call_input`). The mod accepts a left press with Shift on the
  enabled Crew entry, so the button never presses and the Crew screen stays closed, and opens the settings instead.
- **Its gamepad twin:** a gamepad's buttons reach the highlighted (focused) control's `gui_input` too, and the
  same handler (`_onCrewInput()`) takes `Badge.gd` `isPadShortcut(event)`: `PAD_BUTTON` pressed while `PAD_MODIFIER`
  is held on the same gamepad (Godot 3.6 maps each trigger to a button, held while the trigger is past half its
  travel). At the station the game gives neither button a use (both are flight actions in its `project.godot`), its
  controls settings can't bind them to anything else (`Settings.gd` `eventToString` and `stringToEvent` handle keys
  and mouse buttons only), and `PAD_BUTTON` does nothing to a button, so the entry stays as it is.
- **The Shift badge** (`_makeCheapHireShiftBadge()`, kept in `_cheapHireShiftBadge`) is a `Badge.gd`, a
  `PanelContainer`. `dress()` gives it the entry's `normal` frame (shared as is, since nothing in it changes) and a
  Label in the entry's `font_color` and the small font of `SMALL_FONT_THEME`, reading
  `OS.get_scancode_string(KEY_SHIFT)`, the key the check uses, or `PAD_TEXT` while the game is played with a gamepad,
  that is while `Settings.controlScheme` is `control.gamepad`: the scheme the game's own control hints follow
  (`hud/components/ContextSensitiveControlDisplay.gd`: the *Controls* setting, or with *Auto* the device last used,
  `menu/Mouse.gd`), read again on every `controlSchemeChaged`. `hangBeside()` hangs it from the entry, the menu's gap
  between entries (its `separation`) to the right of it, centred from top to bottom: a Button neither lays out nor
  clips its children, and a child outside its parent's rect still gets the mouse. The badge stops the mouse, so a click
  on it does nothing. The game's `Settings` autoload is read at run time (`_gameSettings()`): the mods' scripts are
  compiled before the engine creates it.
- **Its tooltip** (`setShiftTooltips()`) is `tr(_CHEAP_HIRE_SETTINGS_TOOLTIP)` with the key and the mod's name from
  `Mod.manifest`, or with a gamepad `tr(_CHEAP_HIRE_SETTINGS_TOOLTIP_PAD)` with `PAD_BUTTON_NAME`, `PAD_MODIFIER_NAME`
  and the name, set again on every change of control scheme and of language (the badge's `_notification`). The Crew
  entry itself has no tooltip. The menu's own tooltip node (`PlaySoundsOnTheseButtons`, in
  `enceladus/EnceladusMenu.tscn`) shows it through `attachTooltip()`, as it shows the Hire screen badge's (below): on
  hover, and with a gamepad, which shows no hover, while the Crew entry, its `focusOwner`, has the focus.
- **The Hire screen:** `HireScreen.gd` is a script extension of `res://enceladus/HireableCrew.gd` (also installed in
  `ModMain.gd`), the script of the `HireableCrew` node of the Hire tab in `enceladus/Crew.tscn`. Each person is an
  `enceladus/CrewBio.tscn` entry (`CrewBio.gd`) in its `hireableCrew` list. The game keeps an entry from one day to
  the next while that person is still for hire.
  - Overrides `fillCrew`, which the game calls on `dayPassed`, after a hire and when the tab is first shown. It calls
    the parent's, then marks. It also marks again on `CurrentGame`'s `xpChanged`, on the settings' `settingsChanged`,
    and on `NOTIFICATION_TRANSLATION_CHANGED`, since the tooltip holds the job's name already translated. Every entry is
    judged each time, as the game keeps entries from one day to the next.
  - **Filled again on `employmentChanged`:** the game fills the list from `CurrentGame.getAvailableCrew()`, which the
    menu judges too, and a dismissal puts that crew member back on it while their time for hire lasts. The game would
    show them only at its next fill, the next day, so the menu would be marked with nobody badged; the mod connects
    `employmentChanged`, which the game also sends with a hire, to `fillCrew` itself.
  - **The badge** is the settings model's `entryBadge()`, a `Badge.gd` (a `PanelContainer`) named `_CHEAP_HIRE_BADGE`,
    a child of the entry's top value (`_cheapHireAnchor()`: the game's `fullNameNode`, which spans the details grid's
    values column to its right edge, its text right-aligned, in `CrewBio.tscn`). The mod makes it the first time the
    entry qualifies, and then only shows or hides it and sets its text; the game never touches it.
  - **Where:** a Label is no container, so it leaves the badge where its anchors and margins put it: anchored to the
    top value's top-right corner (`PRESET_TOP_RIGHT`), its bottom edge one grid row gap (the grid's `vseparation`)
    above the value, and both grow directions set to `GROW_DIRECTION_BEGIN`, so it grows left and up to its minimum
    size and its right edge stays on the values' right edge. Godot keeps it at its minimum size as its text changes,
    narrower as well as wider (within the frame, once the controls' deferred size updates have run). It follows the
    values wherever the layout puts them (font, language), and no game node is moved, so the paths of the game's
    `hire` animation still hold. The space above the
    details is empty: they sit at the bottom of the entry and the portrait sets its height (`CrewBio.tscn`), so the
    badge takes no room. As a child of the details it flashes and fades with them in the `hire` animation, and with
    the entry in its `grow` animation.
  - **Look** (`entryBadge()`, shared with Your Crew's badge): its frame is a copy of the entry's Hire button's `normal`
    stylebox (`menu/ButtonRoundCorners.tres` through `enceladus/Subwindow.theme`; Your Crew's entries have the button
    too, hidden), duplicated so the game's shared resource is never edited. A `StyleBoxFlat` frame gets its border in
    the entry's `colorBetter`: the game's border is an overbright white, and the game renders without HDR, so tinting it
    would clip to white. The letters are a Label in the entry's font, colored the Hire button's `font_color` times
    `colorBetter`. That is the green the entry shows for a better stat: `CrewBio.gd` `compareStats` sets `colorBetter`
    as that stat button's `modulate`.
  - **The text** is `_cheapHireBadgeText()`: `tr(_CHEAP_HIRE_BADGE_TEXT)` with `_cheapHireInitials()` (the capitals of
    `modName()`), `crewCount` and the job's limit as `_cheapHireLimitText()` writes it (the crew limit, made a whole
    number since the save gives it back as a float, inside `tr(_CHEAP_HIRE_MENTOR_LIMIT)` while the job has the slot),
    the same two as the tooltip's last line; for a better mentor, inside `tr(_CHEAP_HIRE_MENTOR_BADGE)`. The counts
    change with hires, dismissals and the settings, so `_markCheapHires` sets the text every time it marks.
  - **The tooltip** is the badge's `hint_tooltip` (`_cheapHireTooltip()`), one line each: for a cheap hire,
    `tr(_CHEAP_HIRE_LIMIT_TOOLTIP)` with the job, translated, and `limitFor`, or in a full job
    `tr(_CHEAP_HIRE_FULL_TOOLTIP)` with the job and `bestPaid`; for a better mentor, `tr(_CHEAP_HIRE_MENTOR_TOOLTIP)`
    with the job and both `talent`s in whole percent, rounded down (`_cheapHirePercent()`, `_CHEAP_HIRE_PERCENT`), both
    lines for someone who is both; last, `tr(_CHEAP_HIRE_HIRED_TOOLTIP)` with `crewCount` and `_cheapHireLimitText()`.
    Salaries are formatted as `CrewBio.gd` formats one (`CurrentGame.formatThousands` and `_CHEAP_HIRE_CURRENCY`),
    rounded down. They are whole hundreds, so that is exact. One sentence per line is how the game writes its own
    tooltips (`i18n/en.po`, e.g. `DAMAGE_WEAR_TOOLTIP`); the tooltip's Label has no autowrap and grows with them.
  - **How the game shows it:** the released game shows no Godot tooltips. Its `project.godot` sets
    `display/mouse_cursor/tooltip_position_offset.release` off screen and a long `gui/timers/tooltip_delay_sec.release`.
    Its own tooltips come from the entry's `PlaySoundsOnTheseButtons` (`menu/sfx/PlaySoundsOnTheseButtons.gd`), which
    registers only the buttons and sliders it finds when the entry is made. `Badge.gd` `attachTooltip()` registers the
    badge with its `connectSounds`: that takes over the badge's `hint_tooltip`, reads it again on every hover (so the
    mod keeps setting it), shows it below the badge, and hides it on exit and when the badge hides. It then disconnects
    the node's `_on_hover`, which would also play the hover sound: the badge's own `_notification` shows the tooltip on
    the mouse's enter, silently, with `TOOLTIP_DELAY` and `TOOLTIP_FADE` in place of the node's wait and fade-in while
    the badge is hovered (given back on exit, when the badge hides and when it leaves the tree). A gamepad shows no
    hover, so with the entry's `hireButton` as `focusOwner` the tooltip also shows while that button has the focus,
    which the D-pad moves from entry to entry, and the game is played with a gamepad.
  - The badge's `mouse_filter` is `PASS`, so it gets the mouse's enter and exit and the mouse wheel still scrolls the
    list.
  - The Hire button and the entry's labels are left as the game draws them, so other mods can change them too.
  - Another mod that extends the same script and overrides `fillCrew` too, calling the parent's first and only
    reordering the entries, keeps the badges, in either load order (tested).
- **Your Crew:** `YourCrewScreen.gd` is a script extension of `res://enceladus/CurrentCrewManagement.gd` (also
  installed in `ModMain.gd`), the script of the `CurrentCrewManagement` node of the Your Crew tab in
  `enceladus/Crew.tscn`. Each crew member is a `CrewBio.gd` entry in its `crewNode`.
  - Overrides `fillCrew`, which the game calls on every `employmentChanged` and whenever the tab shows: it calls the
    parent's, then marks (`_markCheapHireCrew()`). It also marks again on the settings' `settingsChanged` (the switch,
    the minimum mentor lead and the crew limits decide who is the mentor, whether they hold the slot and who is beyond
    a job's limit) and on `CurrentGame`'s `xpChanged`: everyone else's Education only grows towards the mentor's, so
    nobody overtakes them, but the mentor's lead shrinks, and once it is below the minimum the job has no mentor. A
    salary never changes. The game keeps an entry while its crew member stays and plays the dismissal's animation
    before freeing one, so each entry is judged again, and one being freed is skipped; a dismissed crew member is no
    longer in the crew, so neither the mentor nor beyond a limit.
  - **The badges** are `entryBadge()`s (`_cheapHireValueBadge()`), made the first time they show and only shown or
    hidden afterwards; the game never touches them. The mentor's, named `_CHEAP_HIRE_MENTOR_BADGE`, a child of the
    entry's Education value (`educationNode`), in `colorBetter`, reads the key `_CHEAP_HIRE_MENTOR_TEXT`, or
    `_CHEAP_HIRE_MENTOR_SLOT_TEXT` while `hasMentorSlot`. The excess one, named `_CHEAP_HIRE_EXCESS_BADGE`, a child of
    the entry's salary value (`salaryNode`), the figure that picked them, in `colorWorse`, reads the key
    `_CHEAP_HIRE_EXCESS_TEXT` while `isExcess`. Their Labels translate the keys. A mentor is never excess, so no entry
    has both.
  - **Where:** each value is a Label spanning the values' column to the details grid's right edge, its text
    right-aligned (`CrewBio.tscn`), and a Label leaves its children where they put themselves. A badge is anchored to
    the middle of its right side (`PRESET_CENTER_RIGHT`), growing left, up and down to its minimum size, centred on the
    row, and `_placeCheapHireBadge()` puts its right edge one grid column gap (the grid's `hseparation`) left of the
    text, whose translated width is the Label's minimum width. The game sets the text a frame after it fills an entry,
    and a Label redraws on every change of its text, language or visibility, so the badge is placed again on the
    Label's every `draw`. Its `mouse_filter` is `IGNORE`, so the wheel still scrolls the list.
  - Another mod that extends the same script and overrides `fillCrew` too, calling the parent's first and only
    reordering the entries, keeps the badges, in either load order (tested).
- **The settings screen** is one more of the station's right-hand screens: a child of
  `EnceladusMenu/MenuContainer/MarginContainer/CanvasLayer/MarginContainer` (`enceladus/HidingMarginContainer.gd`,
  whose `hideOnFocusOf` is the menu, so it is `../../CanvasLayer/MarginContainer` from there). It copies the live
  Tuning screen's (`_CHEAP_HIRE_TUNING_SCREEN`) theme, panel style, minimum size and size flags, so it opens in the same
  place with the same frame, and is built from the game's parts as `enceladus/Tuning.tscn` nests them:
  `enceladus/Shower.tscn` (the fade), `enceladus/HeaderWithMoney.tscn` (the title: the Crew entry's key), the
  description window, and an `Items` box in the scroll with `enceladus/Tuning/TuningItems.tscn` groups of
  `TuningFloatValue.tscn` rows and, for the switch, a `TuningBoolValue.tscn` row (`TuningItems.gd` `addTuneables`
  builds either by the description's `type`), filled from `SETTINGS` as `Tuning.gd` `fillTuneableSystems` fills its
  groups. Its
  `show()`, `hide()`, `_ready`, `_input` and `unfocus()` are those of `enceladus/Tuning.gd` and `enceladus/Crew.gd`:
  `ui_cancel` or `pause` closes it, and the container's `hidefoka` (a menu entry took the focus) hides it. The mod
  creates it on first use and calls `hidefoka()` before showing it, as focusing an entry does. Without the container
  or its Tuning screen (the demo's menu), there is no settings screen and no Shift badge, Shift+Click is a plain click
  and its gamepad twin does nothing.
  - **The description window** (`_descriptionWindow()`), nested as `Tuning.tscn` nests its own, without the simulator's
    parts, with the live Tuning screen's theme, margins and panel (`GAME_WINDOW_MARGIN`, `GAME_WINDOW`,
    `GAME_WINDOW_INSIDE`). On every `tuningChanged` (a row emits it when it gets the focus too) it shows the row's
    setting's `label` + `DESCRIPTION_SUFFIX`, a key the Label translates, as `Tuning.gd` `tuningChanged` does: for a
    crew limit row, the crew limit's. It keeps room for `DESCRIPTION_LINES` lines (`_keepDescriptionHeight()`), so the
    groups below don't move as it changes; a longer description makes it grow. On opening, it shows the first row's,
    which takes the focus.
  - **The groups:** the first holds the settings that are not per job (the threshold, the tolerance, the switch and
    the minimum mentor lead), titled `GROUP_LABEL`, one row per setting named by its `label`. Each per-job setting
    (the crew limit) has a group of its own, titled by its `label`, with one row per job named by the job's key
    (`CREW_OCCUPATION_*`), sorted by the jobs' names in the game's language, ignoring case (`_jobsByName()`). The
    screen is filled each time it opens, so the order follows a language change. Titles and row names are translation
    keys, which the game's Labels translate themselves. A group's `key` comes back as the first argument of its
    `tuningChanged`: null for the first group, whose rows the screen maps to their settings by label, or the per-job
    setting's key, whose rows are its jobs.
  - **A setting that needs a switch** (`enabledWhen` in `SETTINGS`: the minimum mentor lead needs *Mentor hiring*):
    while the switch is off, `_enableRows()` dims its row to `DIMMED` and disables it, its slider (`GAME_ROW_SLIDER`)
    not `editable` and its reset button (`GAME_ROW_RESET`) disabled. It still takes the focus, so the window shows its
    description, which says what it needs. The first group's rows are kept in `_generalRows` by key, and the screen
    applies this as it fills and after every change of that group.
  - **The switch's value:** the game's switch row (`TuningBoolValue.gd`) sends its dictionary's `current` when it gets
    the focus, and never updates it itself (a slider row does, `TuningFloatValue.gd` `changed`), so after a change the
    switch would send its old value on its next focus and switch the setting back. The screen sets the row's `current`
    on every change of the first group.
  - **The crew limit rows' value:** the game's row (`TuningFloatValue.gd` `changed`) shows its value as
    `format % value` when its description has a `format`, else with `formatThousands`, and does it again on every move
    of its slider. A crew limit row gets `_hiredFormat()`: `tr(CREW_LIMIT_VALUE)` with `crewCount` in its first `%s`
    and a literal `%d` in its second, inside `tr(MENTOR_LIMIT)` while the job has the mentor slot, which the row then
    fills with its value, so the number hired stays in front of the limit while the slider moves. It is counted as the
    screen opens, and can't go stale while it is open: the crew changes only on screens that close it (a menu entry's
    focus, `hidefoka`). The slot can: a crew limit set to 0 takes it away, and the switch and the minimum mentor lead
    add or take away every job's, so `_refreshCrewLimit()` sets the row's format, its value's text and its colour
    again after a crew limit row's change, and every crew limit row's after a change of either.
  - **Its colour** (`_colorCrewLimit()`): the value label's `modulate` (the row's `GAME_ROW_VALUE`; the rows are kept
    in `_limitRows` by job) is the crew screens' `colorWorse` with more of the job hired than its limit (`jobLimit`,
    the mentor slot included), their `colorBetter` with as many, and their `colorSame` (white in the game) with fewer,
    set through `modulate` as
    `CrewBio.gd` `compareStats` colours a stat. The three colours are read in `setup` from a throwaway instance of the
    crew entries' script (`GAME_CREW_ENTRY`, `enceladus/CrewBio.gd`), which is safe: the script has no `_init`, and
    `CrewBio.tscn` sets none of them. The rows' first `tuningChanged`, from their `_ready`, comes before the screen
    connects to their group, so `_fill` colours them first; then every `tuningChanged` of a crew limit row (a slider
    move, its reset, its focus) colours it again.
- **The settings model** (`Settings.gd`, a `Reference`): `shared()` returns the one instance, kept as metadata of the
  script, since Godot 3 has no static variables. `SETTINGS` describes each setting: its `type` (`"float"`, a slider,
  or `"bool"`, a switch), label and default, and for a slider min, max, step, unit, `shown` (the factor between the
  stored value and the one shown: a fraction is shown as %), `perJob` and `enabledWhen` (the switch without which it
  doesn't apply, above). A switch has no range, unit or conversion, and anything saved for it that isn't a bool gives
  its default. `CREW_LIMIT_MAX` is the crew limit's maximum and
  default. `cfg` holds the current values, a dictionary by job key
  for a per-job setting. `jobs()` lists the jobs: the game's `CurrentGame.occupations`, which
  `randomizeAvailableCrewMember` draws everyone for hire from, so a job a game update adds gets its own crew limit by
  itself. `isPerJob(key)`, `getValue(key, job)` (the default for a job with no value), `setValue(key, value, job)`
  (clamps and snaps to the step; on a change saves and emits `settingsChanged`), where `job` is only for a per-job
  setting; `toShown` / `fromShown`, `loadFromState()` (the defaults, overlaid by the saved values, each clamped and
  snapped, so a save edited by hand can't break anything) and `saveToState()`. `modId()`, `modName()` and
  `modVersion()` read `Mod.manifest`. Scripts reach it through the preload constant `CrewCheapHireNotifier`, never
  `Settings`, which would hide the game's autoload. It also holds the rules (above) and the static
  `entryBadge(entry, color)` (`_BADGE_SCRIPT`), the crew screens' badge look, in the entry's `colorBetter` unless
  another colour is given (Your Crew's excess badge: `colorWorse`).
- **The save:** `CurrentGame.state.ui` is the game's per-save store for UI values (`setUiValue` / `getUiValue`, used by
  `enceladus/CheckButtonWithSavedState.gd`); `CurrentGame.saveToFile` writes it with the state as JSON, so numbers
  come back as floats. The mod's entry is keyed by its id from `Mod.manifest`, so it can't collide with another
  author's mod, and holds `formatVersion` (`FORMAT_VERSION`), `modVersion` and one value per setting: for a per-job
  setting, a dictionary by job key (a copy, so the entry never shares the model's), and for the switch a bool, which
  JSON keeps. A saved key renamed without a migration, or a new id, would lose the saved values; a setting missing from
  an older save gives its default.
- **The texts.** `i18n/en.po` (the game keeps its own in `i18n/` too) holds every text the mod shows, under keys that
  start with `CREWCHEAPHIRENOTIFIER_`: the mark (on the Crew entry and the Crew screen's tabs), the Hire screen badge
  and its better mentor's form, a limit with the mentor's place, Your Crew's badges (the mentor's two and the excess
  one), the six tooltip texts (the Shift badge's two, one per control scheme, and the
  Hire screen badge's four), the settings group's title, each setting's name (its `label`) and description (its
  `label` + `DESCRIPTION_SUFFIX`), and the crew limit rows' value. `ModMain.gd` loads it
  with `load()` and `TranslationServer.add_translation`, as the game loads its own `.po` files. English is Godot's
  fallback language, so every language shows it until it gets its own file. The mod loader's `addTranslationsFromCSV`
  is not used: it reads nothing from a mod's zip, because a file in a zip reports its end before the first read, and
  `get_csv_line` checks for the end first.
- The menu's and the Hire screen's extensions override `_ready` and `_notification`, Your Crew's `_ready`, and none
  calls the parent's (`HireableCrew.gd` and `CurrentCrewManagement.gd` have a `_ready`, `EnceladusMenu.gd` neither):
  Godot runs every level of them by itself, `_ready` base first. A menu without a `Crew` button is left alone.
- Other mods may extend `EnceladusMenu.gd` for their own entries: this one writes only the Crew entry's text and the
  Crew screen's tab titles, and opening another screen hides its settings screen (`hidefoka`), as opening its own
  hides the others.
- Members of the menu's extension (`Code.gd`): `CrewCheapHireNotifier`, `_CHEAP_HIRE_SETTINGS_UI` and
  `_CHEAP_HIRE_BADGE_SCRIPT` (preloads), `_CHEAP_HIRE_ALERT`, `_CHEAP_HIRE_SETTINGS_TOOLTIP` and
  `_CHEAP_HIRE_SETTINGS_TOOLTIP_PAD` (translation keys), `_CHEAP_HIRE_TUNING_SCREEN`, `_CHEAP_HIRE_CREW_SCREEN`,
  `_CHEAP_HIRE_CREW_TABS`, `_CHEAP_HIRE_YOUR_CREW_TAB`, `_CHEAP_HIRE_HIRE_TAB`, `_cheapHireButton`, `_cheapHireKey`,
  `_cheapHireShiftBadge`, `_cheapHireSettings`, `_cheapHireScreens`, `_cheapHireTuning`, `_cheapHireModel`,
  `_cheapHireYourCrewTab`, `_cheapHireHireTab`, `_updateCheapHire()`, `_markCheapHireTab()`,
  `_makeCheapHireShiftBadge()`, `_cheapHireAvailable()`, `_onCrewInput()` and `_openCheapHireSettings()`.
- Members of the Hire screen's extension (`HireScreen.gd`): `CrewCheapHireNotifier` (preload),
  `_CHEAP_HIRE_LIMIT_TOOLTIP`, `_CHEAP_HIRE_FULL_TOOLTIP`, `_CHEAP_HIRE_MENTOR_TOOLTIP`, `_CHEAP_HIRE_HIRED_TOOLTIP`,
  `_CHEAP_HIRE_BADGE_TEXT`, `_CHEAP_HIRE_MENTOR_BADGE` and `_CHEAP_HIRE_MENTOR_LIMIT` (translation keys),
  `_CHEAP_HIRE_PERCENT`, `_CHEAP_HIRE_CURRENCY`, `_CHEAP_HIRE_BADGE`, `_markCheapHires()`, `_cheapHireBadgeText()`,
  `_cheapHireLimitText()`, `_cheapHireTooltip()`, `_cheapHirePercent()`, `_cheapHireAnchor()`, `_cheapHireBadge()` and
  `_cheapHireInitials()`.
- Members of Your Crew's extension (`YourCrewScreen.gd`): `CrewCheapHireNotifier` (preload),
  `_CHEAP_HIRE_MENTOR_TEXT`, `_CHEAP_HIRE_MENTOR_SLOT_TEXT` and `_CHEAP_HIRE_EXCESS_TEXT` (translation keys),
  `_CHEAP_HIRE_MENTOR_BADGE`, `_CHEAP_HIRE_EXCESS_BADGE`, `_markCheapHireCrew()`, `_cheapHireValueBadge()` and
  `_placeCheapHireBadge()`.
- **`Badge.gd`** is the same file in every mod of the repository that has a Shift badge: keep the copies identical.
  Constants: `SMALL_FONT_THEME`, `TOOLTIP_DELAY`, `TOOLTIP_FADE`, `BUTTON_HOVER_MUTE` (how long the game's tooltip node
  keeps its hover sound off as the mouse crosses the edge of a badge that lets it through to a button), `PAD_MODIFIER`,
  `PAD_BUTTON`, `PAD_MODIFIER_NAME` and `PAD_BUTTON_NAME` (as the game's gamepad glyphs name them,
  `hud/components/controls-xbox-key-sheet.png`) and `PAD_TEXT`. Functions: the static `isPadShortcut(event)`,
  `dress(button, text, padText)`, `hangBeside(button, gap)`, `setShiftTooltips(keyKey, padKey, modName)` and
  `attachTooltip(tooltips, focusOwner)`.
- Tested only outside the game, in a headless Godot 3.6 with the game's `EnceladusMenu.gd`, `HidingMarginContainer.gd`,
  `TuningItems.gd`, `TuningFloatValue.gd`, `TuningBoolValue.gd`, `AnalogControlSlider.gd`, `HireableCrew.gd`,
  `CurrentCrewManagement.gd`, `CrewBio.gd`, `PlaySoundsOnTheseButtons.gd` and `Shower.tscn`. The station, the Hire tab
  and the Your Crew tab are built in code as their scenes nest them, with a stub of a crew entry's scene and stubs of
  `CurrentGame` and of the Crew and Tuning screens (the `crew` suite of the repository's test harness), alone and, in
  both load orders, with another mod that reorders the crew screens' entries. The mentor rules are checked at their
  edges (ties, the minimum lead from either side, a crew member alone in a job, the slot, its cap, a crew limit of 0,
  nobody hired, passengers), and so are the crew beyond a job's
  limit (their order, equal salaries and Educations, benched and on-leave crew, the mentor kept with and without the
  slot, the slot kept with a dearer crew member beyond the limit, the best-paid without them, a limit of 0, a dismissed
  crew member, passengers). The badges' text is checked wherever it is shown, Your
  Crew's mentor badge's place beside an Education of any width and its excess badge's beside the salary; the Hire
  screen badge's size when the text gets shorter, and its tooltip with a mouse moved through the scene tree's input,
  and with a gamepad on the Hire button's focus. The Crew screen's tabs are built as `enceladus/Crew.tscn` nests them,
  and their marks checked with the entry's, in two languages.
  A dismissal is checked to bring the crew member back to the Hire screen at once. The Shift badge's text and tooltip
  are checked with each control scheme and after a language change, and Shift+Click's gamepad twin with gamepad button
  events. The crew limit rows' value and its colours are checked on opening, as a slider moves and as the switch and
  the minimum mentor lead change, the descriptions on opening and on a row's focus, the minimum mentor lead's row
  dimmed and disabled with the switch off, and the switch keeping its value when it gets the focus again. Your Crew's
  badges are checked to follow the crew's Education. The real check is playing the game.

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
