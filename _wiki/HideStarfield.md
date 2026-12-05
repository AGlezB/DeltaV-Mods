Adds a switch to the game's settings that hides the starry sky behind the rings, for a plain black background.

## What changes

Behind the rocks of the rings, the game draws a starry sky: in every dive, and on the title screen. With the mod, a
new switch in the game's settings hides it, so the space behind the rocks is plain black. The switch starts off: until
you turn it on, the game looks as usual.

**Without the mod:**

![A dive, with the starry sky behind the rocks](images/HideStarfield-sky-without.png)

**With the mod, the switch on:**

![The same dive, with a plain black sky behind the rocks](images/HideStarfield-sky-with.png)

## Settings

Open *Settings*, from the title screen or from the pause menu during a dive, and go to the *Accessibility* tab. Right
under *Reduce Flickering* there is a new switch: **Hide Starfield**. The switch starts off: until you turn it on, the
sky shows.

It works like the game's switches there: the sky goes, or comes back, as soon as you click it, so you can try it in
the middle of a dive. *Save settings* keeps your choice, and *Cancel* puts it back as it was. It is kept with the
game's settings, the same for all your saves.

With the switch off, the game decides as usual. The game can already hide the sky itself, with *Postprocessing* off or
*Lights* at its lowest, but those turn off a lot more than the sky.

**Without the mod:**

![The Accessibility tab of the game's settings](images/HideStarfield-settings-without.png)

**With the mod:**

![The same tab, with the Hide Starfield switch under Reduce Flickering, off](images/HideStarfield-settings-with.png)

## Install

See [Installing mods](Home#installing-mods).

<!-- wiki-values (checked by wiki.ps1)
game-checked: 1.93.1
HideStarfield/Shared.gd DEFAULT = false -> off | images/HideStarfield-settings-with.png
HideStarfield/i18n/en.po HIDESTARFIELD_HIDE_STARFIELD = "Hide Starfield" | images/HideStarfield-settings-with.png
game: Settings, the title screen's and the pause menu's button for the game's settings (i18n/en.po MENU_SETTINGS)
game: Accessibility, a tab of the game's settings (i18n/en.po SETTINGS_ACCESSIBILITY, menu/SettingsLayer.tscn)
game: Reduce Flickering, the switch the mod's goes under (i18n/en.po SETTINGS_REDUCE_FLICKER)
game: Save settings and Cancel, the settings' buttons (i18n/en.po SETTINGS_SAVE, SETTINGS_CANCEL; menu/SettingsLayer.gd)
game: Postprocessing and Lights, the game's settings that already hide the sky, off and at their lowest (i18n/en.po SETTINGS_POSTPROCESSING, SETTINGS_LIGHTS; sfx/GalaxyBackground.gd setup)
-->
