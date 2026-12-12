The station menu tells you when someone cheap is for hire, or when you have more crew in a job than you want, and the
crew screens show you who.

## What changes

- **The station menu.** Without the mod, the menu's Crew entry always reads *Crew*. With the mod, it reads
  **Crew (\*)** while someone cheap is for hire, or while you have more people in a job than you want (see
  [Too many in a job](#too-many-in-a-job)), so you know when the crew screens are worth a look without opening them
  every day. A small badge beside the entry tells you how to open the mod's settings (see [Settings](#settings)).
- **The Crew screen's tabs** get the same **(\*)** to show you where to look: **Hire (\*)** while someone there is
  cheap, **Your Crew (\*)** while you have more people in a job than you want.
- **The Hire screen.** Everyone cheap gets a small green badge on their entry: **CCHN**, then how many people with
  their job you have hired and how many you want (its **Crew limit**, see below). Point at the badge to see your limit
  for their job, with those two numbers in words; with a gamepad, highlight their **Hire** button.
- **Your Crew**, with **Mentor hiring** on (see [Mentors](#mentors)): each job's mentor gets a small green badge left
  of their Education: **Mentor**, or **Mentor +1** while they have the extra place.
- **Your Crew**, when you have more people in a job than you want: those over the limit get a small light red badge
  left of their salary, **Excess**.

| Without the mod | With the mod |
|---|---|
| ![The station menu, with the Crew entry as the game shows it](images/CrewCheapHireNotifier-menu-without.png) | ![The station menu, with the Crew entry marked while someone cheap is for hire, and the Shift badge beside it](images/CrewCheapHireNotifier-menu-with.png) |
| ![Someone on the Hire screen](images/CrewCheapHireNotifier-hire-without.png) | ![The same person, with the green CCHN badge above their details, giving how many of their job you have hired and want](images/CrewCheapHireNotifier-hire-with.png) |

### Who counts as cheap

Someone for hire is cheap when their salary is at most the limit for their job. The limit is the higher of two
numbers:

- the **Salary threshold**: anyone earning that much or less counts, whatever your crew earns;
- the salary of your best-paid crew member with that job, plus the **Salary tolerance**. With the default tolerance of
  10 %, if your best-paid pilot earns 2,000 E\$, a pilot for hire counts up to 2,200 E$.

Each job also has a **Crew limit**: how many people with that job you want. Once you have that many, the job is full,
and someone for hire with that job only counts if they earn less than your best-paid crew member in it, not counting
those over the limit (see [Too many in a job](#too-many-in-a-job)): hiring them would mean replacing someone, and
only a cheaper hire saves you money. With a Crew limit of 0, nobody for hire with that job counts.

Your crew means everyone you have hired, also those benched or on leave, because they all draw wages.

### Too many in a job

When you have more people in a job than its Crew limit, Your Crew marks the ones over the limit as **Excess**: your
best-paid in that job, since letting them go saves the most (of two with the same salary, the one with the lower
Education). With **Mentor hiring** on, the job's mentor is never one of them, until they are no longer its mentor
(see [Mentors](#mentors)): then they are usually the first. You then decide: dismiss them, or raise the Crew limit.
The badges go as soon as the job is back within its limit. Until then, they don't count as your best-paid when the
mod judges someone for hire: they are going.

### Mentors

Every day, the game raises the Education of everyone in a job a little towards the best Education in that job. With
the **Mentor hiring** setting on, the mod calls the crew member who has it the job's mentor, as long as they are ahead
of everyone else in the job by at least the **Minimum mentor lead**, and helps you find a better one.

The best raises everyone else's Education faster than their own grows, so their lead shrinks every day, more slowly
the smaller it gets, and never quite closes. By the time it is small, they have taught the job most of what they can.
Once their lead is below the Minimum mentor lead, the job has no mentor: their **Mentor** badge goes, and so does the
place of their own (below), so they are usually the first marked **Excess**, ready to let go. Two people with the same
Education at the top lead by nothing, so neither is the mentor; someone alone in a job is its mentor.

- Someone for hire with an Education at least the Minimum mentor lead above your highest in that job gets a badge too,
  whatever their salary: **CCHN**, the two numbers, then **Mentor**. Point at it to compare their Education with your
  highest, in percent.
- A good mentor costs more, so while your mentor is also your best-paid in that job (or paid the same), not counting
  those over the limit, they get a place of their own: the job takes one more person than its Crew limit, shown as
  **+1** after the limit, and the mentor's salary doesn't raise the limit for cheap hires. So when you hire a better
  mentor who earns less than the old one, the new mentor keeps the place, and only the old one is **Excess**.
- While your mentor has that place, someone for hire counts as cheap only if they earn no more than the mentor,
  whatever the Salary threshold says. Earning more, they would be your new best-paid, and the mentor would lose the
  place.
- A job with a Crew limit of 0, or nobody in it, has no mentor.
- While your mentor has that place, the job takes one more person before anyone is **Excess**.

The marks and the badges update when you arrive at the station, every in-game day, when you hire or fire someone, and
when you change a setting. Someone you fire is back on the Hire screen at once, if they are still looking for work.

## Settings

Hold **Shift** and click the Crew entry to open the settings (a plain click still opens the Crew screen). With a
gamepad, highlight the Crew entry, hold **LT** and press **X**. The small badge beside the entry reminds you: it reads
**Shift**, or **LT+X** while you play with a gamepad. Point at it with the mouse, or highlight the entry with a gamepad,
to see how to open the settings.

The settings show where the Tuning screen does, and close with Esc (B on a gamepad) or when you pick another entry of
the menu. At the top, a window tells you what the setting you have selected does. A change applies at once. Each save
game keeps its own settings.

The first group, *Cheap hire alert*:

| Setting | What it does | At first | Range |
|---|---|---|---|
| *Salary threshold* | Anyone earning this much or less counts as cheap. | 1,000 E$ | 0 E$ to 10,000 E$ |
| *Salary tolerance* | How much more than your best-paid crew member in that job a hire may earn and still count. Below 0 %, how much less they must earn. | 10 % | −50 % to 100 % |
| *Mentor hiring* | Gives each job a mentor, with a place of their own while they are also your best-paid there, and marks someone who would make a better mentor (see [Mentors](#mentors)). | off | on or off |
| *Minimum mentor lead* | How far ahead of everyone else in the job a mentor's Education must be for them to stay its mentor, and how far ahead of your highest someone for hire must be to make a better one. Dimmed, and can't be changed, while Mentor hiring is off. | 2 % | 1 % to 10 % |

Then *Crew limit*, one row per job: how many people with that job you want. It starts at 10, so no job is full until
you lower it, and goes from 0 to 10. Each row shows how many people with that job you have hired, then the limit, with
+1 while the job's mentor has a place of their own: in green when they are the same, in light red when you have hired
more. Lower a limit below the people you have, and Your Crew marks the ones over it as **Excess** at once.

![The settings screen, with the Salary threshold selected and its description at the top, then the Cheap hire alert and Crew limit groups at their starting values, the Minimum mentor lead dimmed while Mentor hiring is off, each Crew limit row after how many of that job you have hired](images/CrewCheapHireNotifier-settings.png)

## Works with other mods

It works with [CrewPerfectSort](CrewPerfectSort), which sorts the Hire screen and Your Crew (the badges stay on the
right people), and with [CrewHighlightJobAndSalary](CrewHighlightJobAndSalary).

## Install

See [Installing mods](Home#installing-mods).

<!-- wiki-values (checked by wiki.ps1)
game-checked: 1.93.1
CrewCheapHireNotifier/i18n/en.po CREWCHEAPHIRENOTIFIER_ALERT = "%s (*)" -> Crew (*) | images/CrewCheapHireNotifier-menu-with.png
CrewCheapHireNotifier/i18n/en.po CREWCHEAPHIRENOTIFIER_BADGE = "%s %d/%s" | images/CrewCheapHireNotifier-hire-with.png
CrewCheapHireNotifier/i18n/en.po CREWCHEAPHIRENOTIFIER_MENTOR_BADGE = "%s Mentor" -> Mentor
CrewCheapHireNotifier/i18n/en.po CREWCHEAPHIRENOTIFIER_MENTOR_LIMIT = "%s+1" -> +1
CrewCheapHireNotifier/i18n/en.po CREWCHEAPHIRENOTIFIER_MENTOR = "Mentor" -> Mentor
CrewCheapHireNotifier/i18n/en.po CREWCHEAPHIRENOTIFIER_MENTOR_SLOT = "Mentor +1" -> Mentor +1
CrewCheapHireNotifier/i18n/en.po CREWCHEAPHIRENOTIFIER_EXCESS = "Excess" -> Excess
CrewCheapHireNotifier/Badge.gd PAD_MODIFIER_NAME = "LT" -> LT
CrewCheapHireNotifier/Badge.gd PAD_BUTTON_NAME = "X" -> X
CrewCheapHireNotifier/i18n/en.po CREWCHEAPHIRENOTIFIER_GROUP = "Cheap hire alert" | images/CrewCheapHireNotifier-settings.png
CrewCheapHireNotifier/i18n/en.po CREWCHEAPHIRENOTIFIER_SALARY_THRESHOLD_DESC = "Marks Crew in the station menu while someone for hire earns this much or less.\n\nIn a job whose crew is full (see Crew limit), only someone earning less than your best-paid crew member in that job (leaving out those beyond the limit) counts, whatever this says." | images/CrewCheapHireNotifier-settings.png
CrewCheapHireNotifier/Settings.gd SETTINGS.salaryThreshold.default = 1000 -> 1,000 E$ | images/CrewCheapHireNotifier-settings.png
CrewCheapHireNotifier/Settings.gd SETTINGS.salaryThreshold.min = 0 -> 0 E$
CrewCheapHireNotifier/Settings.gd SETTINGS.salaryThreshold.max = 10000 -> 10,000 E$
CrewCheapHireNotifier/i18n/en.po CREWCHEAPHIRENOTIFIER_SALARY_THRESHOLD = "Salary threshold" | images/CrewCheapHireNotifier-settings.png
CrewCheapHireNotifier/Settings.gd SETTINGS.salaryTolerance.default = 0.10 -> 10 % | images/CrewCheapHireNotifier-settings.png
CrewCheapHireNotifier/Settings.gd SETTINGS.salaryTolerance.min = -0.5 -> −50 %
CrewCheapHireNotifier/Settings.gd SETTINGS.salaryTolerance.max = 1.0 -> 100 %
CrewCheapHireNotifier/i18n/en.po CREWCHEAPHIRENOTIFIER_SALARY_TOLERANCE = "Salary tolerance" | images/CrewCheapHireNotifier-settings.png
CrewCheapHireNotifier/Settings.gd SETTINGS.mentorHiring.default = false -> off | images/CrewCheapHireNotifier-settings.png
CrewCheapHireNotifier/i18n/en.po CREWCHEAPHIRENOTIFIER_MENTOR_HIRING = "Mentor hiring" | images/CrewCheapHireNotifier-settings.png
CrewCheapHireNotifier/Settings.gd SETTINGS.minMentorLead.default = 0.02 -> 2 % | images/CrewCheapHireNotifier-settings.png
CrewCheapHireNotifier/Settings.gd SETTINGS.minMentorLead.min = 0.01 -> 1 %
CrewCheapHireNotifier/Settings.gd SETTINGS.minMentorLead.max = 0.10 -> 10 %
CrewCheapHireNotifier/i18n/en.po CREWCHEAPHIRENOTIFIER_MIN_MENTOR_LEAD = "Minimum mentor lead" | images/CrewCheapHireNotifier-settings.png
CrewCheapHireNotifier/Settings.gd SETTINGS.crewLimit.default = 10 | images/CrewCheapHireNotifier-settings.png, images/CrewCheapHireNotifier-hire-with.png
CrewCheapHireNotifier/Settings.gd SETTINGS.crewLimit.min = 0
CrewCheapHireNotifier/Settings.gd SETTINGS.crewLimit.max = 10
CrewCheapHireNotifier/i18n/en.po CREWCHEAPHIRENOTIFIER_CREW_LIMIT = "Crew limit" | images/CrewCheapHireNotifier-settings.png
CrewCheapHireNotifier/i18n/en.po CREWCHEAPHIRENOTIFIER_CREW_LIMIT_VALUE = "%s/%s" | images/CrewCheapHireNotifier-settings.png
game: green and light red, the crew screens' colours for a better and a worse stat (enceladus/CrewBio.gd colorBetter, colorWorse)
note: 2,000 E$ and 2,200 E$, an example worked out from the tolerance's default: change it with that
-->
