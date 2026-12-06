Makes the LIDAR's ping louder, by as much as you choose, so you don't miss what it finds.

## What changes

Your LIDAR plays a ping for each thing it finds around the ship: chunks of ore, ships, equipment, even shots. Over the
rest of the ship's sounds, that ping is easy to miss. With the mod, it plays louder, by the boost you set.

The game plays the ping louder and lower for contacts far away, and quieter and higher for close ones. The mod keeps
that: it adds the same boost to both. About every 10 dB sounds twice as loud, and 0 dB leaves the game's volume. With
a big boost, the game holds the pings back a little and briefly turns other sounds down with them.

## Settings

Open *Settings*, from the title screen or from the pause menu during a dive, and go to the *Accessibility* tab. Below
its switches there is a new slider: **LIDAR ping boost**. It goes from 0 dB to 50 dB, and starts at 0 dB: until you
raise it, the ping sounds as in the game.

It works like the game's sliders: the boost changes as soon as you move it, so you can try it in the middle of a dive.
*Save settings* keeps it, and *Cancel* puts it back as it was. It is kept with the game's settings, the same for all
your saves and all your ships.

While the slider is selected, it plays a ping from a far, a halfway and a close contact, again and again, so you can
hear how the boost will sound in flight. The switch *Audible feedback for sensor contacts*, in each ship's Tuning,
still turns the ping on and off.

**Without the mod:**

![The Accessibility tab of the game's settings](images/LidarLouderPing-settings-without.png)

**With the mod:**

![The same tab, with the LIDAR ping boost slider under Reduce Flickering, at 0 dB](images/LidarLouderPing-settings-with.png)

## Install

See [Installing mods](Home#installing-mods).

<!-- wiki-values (checked by wiki.ps1)
game-checked: 1.93.1
LidarLouderPing/Shared.gd DEFAULT = 0.0 -> 0 dB | images/LidarLouderPing-settings-with.png
LidarLouderPing/Shared.gd MIN = 0.0 -> 0 dB
LidarLouderPing/Shared.gd MAX = 50.0 -> 50 dB
LidarLouderPing/i18n/en.po LIDARLOUDERPING_BOOST = "LIDAR ping boost" | images/LidarLouderPing-settings-with.png
LidarLouderPing/PingDemo.gd LOUDER_PING_DEMO_RANGES = [1.0, 0.5, 0.1] -> a far, a halfway and a close contact
note: 10 dB, about twice as loud: a rule of thumb about hearing, not a value of the mod
game: Settings, the title screen's and the pause menu's button for the game's settings (i18n/en.po MENU_SETTINGS)
game: Accessibility, a tab of the game's settings (i18n/en.po SETTINGS_ACCESSIBILITY, menu/SettingsLayer.tscn)
game: Reduce Flickering, the last of the game's switches there, which the slider goes under (i18n/en.po SETTINGS_REDUCE_FLICKER)
game: Save settings and Cancel, the settings' buttons (i18n/en.po SETTINGS_SAVE, SETTINGS_CANCEL; menu/SettingsLayer.gd)
game: Audible feedback for sensor contacts, the LIDAR's sound switch in the ship's Tuning (i18n/en.po TUNE_AUDIO_LIDAR)
-->
