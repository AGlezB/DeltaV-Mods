extends Reference

# The code HideStarfield's scripts share, static: never instanced. The switch, which Code.gd (the starry sky) reads,
# SettingsScreen.gd (its row in the settings) sets and GameSettings.gd (the game's settings) loads and saves.

# The switch is kept in the game's settings (Settings.gd cfg, saved in user://settings.cfg), as one entry under the
# mod's id, next to the game's own sections: the game loads and saves it with them, and its settings screen changes it
# as it changes its own switches (Cancel puts it back).
const KEY = "hideStarfield"
const DEFAULT = false
const FORMAT_VERSION = 1
const MANIFEST = "res://HideStarfield/Mod.manifest"
const _MANIFEST_META = "HideStarfieldManifest"

# Whether the switch is on, in the game's settings (the Settings autoload's cfg).
static func isOn() -> bool:
	return Settings != null and isOnIn(Settings.cfg)

# Whether the switch is on in a cfg of the game's settings. Reading never writes; anything that isn't a bool gives the
# default.
static func isOnIn(cfg) -> bool:
	if not (cfg is Dictionary):
		return DEFAULT
	var entry = cfg.get(modId())
	if not (entry is Dictionary) or typeof(entry.get(KEY)) != TYPE_BOOL:
		return DEFAULT
	return entry[KEY]

# Makes the mod's entry in the game's settings whole: a dictionary with the current format and mod version, and the
# switch, a bool (the default for anything else, so a settings file edited by hand can't break anything).
static func ensureEntry(cfg: Dictionary):
	var entry = cfg.get(modId())
	if not (entry is Dictionary):
		entry = {}
		cfg[modId()] = entry
	entry.formatVersion = FORMAT_VERSION
	entry.modVersion = modVersion()
	if typeof(entry.get(KEY)) != TYPE_BOOL:
		entry[KEY] = DEFAULT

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
