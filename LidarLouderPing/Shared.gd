extends Reference

# The code LidarLouderPing's scripts share, static: never instanced. The boost, which Code.gd (the LIDAR's ping) and
# PingDemo.gd (the slider's pings) apply, SettingsScreen.gd (its row in the settings) sets and GameSettings.gd (the
# game's settings) loads and saves; and the bus that applies it.

# How much louder the LIDAR's ping for sensor contacts plays, in dB, on top of the game's own volume: the slider
# "LIDAR ping boost" in the game's Accessibility settings, one value for the whole game. Its default, range and step.
# About every 10 dB sounds twice as loud; 0 leaves the game's volume, and the mod changes nothing. With a large boost
# the game holds the pings back and briefly lowers other sounds along with them.
const DEFAULT = 0.0
const MIN = 0.0
const MAX = 50.0
const STEP = 1.0

# The boost is kept in the game's settings (Settings.gd cfg, saved in user://settings.cfg), as one entry under the
# mod's id, next to the game's own sections: the game loads and saves it with them, and its settings screen changes it
# as it changes its own sliders (Cancel puts it back).
const KEY = "boostDb"
const FORMAT_VERSION = 1
const MANIFEST = "res://LidarLouderPing/Mod.manifest"
const _MANIFEST_META = "LidarLouderPingManifest"

# The mod's buses are named for the bus they send to, with this after it.
const BUS_SUFFIX = " (LidarLouderPing)"

# The boost in the game's settings (the Settings autoload's cfg).
static func boostDb() -> float:
	return boostDbIn(Settings.cfg) if Settings != null else DEFAULT

# The boost in a cfg of the game's settings. Reading never writes; anything that isn't a number gives the default, and
# the rest is kept in range, so a settings file edited by hand can't break anything.
static func boostDbIn(cfg) -> float:
	if not (cfg is Dictionary):
		return DEFAULT
	var entry = cfg.get(modId())
	if not (entry is Dictionary):
		return DEFAULT
	var value = entry.get(KEY)
	if not (value is int or value is float):
		return DEFAULT
	return clamp(value, MIN, MAX)

# Makes the mod's entry in the game's settings whole: a dictionary with the current format and mod version, and the
# boost, a number in range (the default for anything else).
static func ensureEntry(cfg: Dictionary):
	var entry = cfg.get(modId())
	if not (entry is Dictionary):
		entry = {}
		cfg[modId()] = entry
	entry.formatVersion = FORMAT_VERSION
	entry.modVersion = modVersion()
	entry[KEY] = boostDbIn(cfg)

# Plays `player` louder by `gain` dB. The game sets the ping's volume_db before every ping (hud/LIDAR.gd
# _physics_process), so a gain on the player itself would be overwritten. The player is moved instead to a bus of the
# mod's, which sends to the player's own bus with the gain; from there on the sound goes the game's way (its effects,
# the volume settings). A gain of 0 leaves the player on its own bus. The own bus is the player's bus without the mod's
# suffix, so the gain is never added twice. A missing player is left alone.
static func route(player, gain: float):
	if player == null:
		return
	var own = player.bus.trim_suffix(BUS_SUFFIX)
	var target = own if gain == 0.0 else _bus(own, gain)
	if player.bus != target:
		player.bus = target

# The mod's bus that sends to `original`, added on first use and shared by every player on that bus, all with the same
# gain since the boost is game-wide. It goes last: a bus can only send to one before it. The game never changes its
# buses (no add_bus, remove_bus or set_bus_layout), so it stays.
static func _bus(original: String, gain: float) -> String:
	var busName = original + BUS_SUFFIX
	var index = AudioServer.get_bus_index(busName)
	if index == -1:
		index = AudioServer.bus_count
		AudioServer.add_bus(index)
		AudioServer.set_bus_name(index, busName)
		AudioServer.set_bus_send(index, original)
	if AudioServer.get_bus_volume_db(index) != gain:
		AudioServer.set_bus_volume_db(index, gain)
	return busName

# The mod's id and version, from Mod.manifest, as the mods' Settings.gd read them. The file is read once, and kept as
# metadata of this script (a static script has no members of its own).
static func modId() -> String:
	return str(_manifest().get_value("mod_information", "id", MANIFEST.get_base_dir().get_file()))

static func modVersion() -> String:
	var file = _manifest()
	return "%d.%d.%d" % [
		file.get_value("version", "version_major", 0),
		file.get_value("version", "version_minor", 0),
		file.get_value("version", "version_bugfix", 0)]

static func _manifest() -> ConfigFile:
	var script = load(MANIFEST.get_base_dir().plus_file("Shared.gd"))
	if not script.has_meta(_MANIFEST_META):
		var file = ConfigFile.new()
		file.load(MANIFEST)
		script.set_meta(_MANIFEST_META, file)
	return script.get_meta(_MANIFEST_META)
