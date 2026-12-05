extends "res://hud/Hud.gd"

# DroneAltPriorities's OMS tab, added right after the Geologist tab of the OMS of a ship with tug or haul plants: the
# settings for those plants (SettingsUI.gd), which the plants read from the ship's config (Settings.gd).
#
# Stacking: instance falls through to the parent with `.instance()`; new members start with `_`.

const DroneAltPriorities = preload("res://DroneAltPriorities/Settings.gd")
const _DRONE_ALT_PRIORITIES_UI = preload("res://DroneAltPriorities/SettingsUI.gd")

# The mod's tab: its node name, which the game's TabContainer shows translated as the tab's title (as it shows the
# OMS's own tabs, named CREW_OCCUPATION_*), and the Geologist tab it follows (hud/OMS.tscn).
const _DRONE_ALT_PRIORITIES_TAB = "DRONEALTPRIORITIES_TAB"
const _DRONE_ALT_PRIORITIES_AFTER = "CREW_OCCUPATION_GEOLOGIST"

var _droneAltPrioritiesSettings = null

# The game builds the OMS here (the HUD's `Inventory` placeholder of hud/OMS.tscn). The tab is added once the frame is
# idle: the HUD's _ready can call this before it loads mineralConfig from the ship (a preheated ship), and the tab shows
# the values stored there. It can also come before the ship has listed its systems (ship-ctrl.gd setupShip), so the tab
# is tried again when it does, as the Geologist tab follows them (hud/SystemMineralList.gd: systemsChanged, setup).
func instance():
	.instance()
	if ship != null:
		if not ship.is_connected("systemsChanged", self, "_addDroneAltPrioritiesTab"):
			ship.connect("systemsChanged", self, "_addDroneAltPrioritiesTab")
		if not ship.is_connected("setup", self, "_addDroneAltPrioritiesTab"):
			ship.connect("setup", self, "_addDroneAltPrioritiesTab")
	call_deferred("_addDroneAltPrioritiesTab")

func _droneAltPriorities():
	if _droneAltPrioritiesSettings == null:
		_droneAltPrioritiesSettings = DroneAltPriorities.new(ship)
	return _droneAltPrioritiesSettings

# At most once per OMS, only on a HUD that keeps the Geologist tab's settings (mineral targeting), where the mod's go
# too, and only on a ship with a tug or haul plant among `systems` (ship-ctrl.gd getSystems, which is empty until the
# ship is set up). Its equipment can't change while the OMS lasts, so the tab is never taken away. The TabContainer is
# the OMS's own `tabsPath` (hud/OMS.gd).
func _addDroneAltPrioritiesTab(systems = null):
	if not mineralTargetting or ship == null:
		return
	var settings = _droneAltPriorities()
	if not is_instance_valid(inventory) or not ("tabsPath" in inventory) or not settings.available():
		return
	var tabs = inventory.get_node_or_null(inventory.tabsPath)
	if not tabs is TabContainer or tabs.has_node(_DRONE_ALT_PRIORITIES_TAB):
		return
	var fitted = _droneAltPrioritiesFitted(systems if systems is Dictionary else ship.getSystems())
	if fitted.empty():
		return
	var tab = _DRONE_ALT_PRIORITIES_UI.new()
	tab.name = _DRONE_ALT_PRIORITIES_TAB
	var geologist = tabs.get_node_or_null(_DRONE_ALT_PRIORITIES_AFTER)
	if geologist is Control:
		tab.theme = geologist.theme
		tab.rect_clip_content = geologist.rect_clip_content
	tab.setup(settings, fitted)
	tabs.add_child(tab)
	if geologist != null:
		tabs.move_child(tab, _droneAltPrioritiesPlace(tabs, geologist))

# The ship's plants the settings apply to (Settings.gd DRONE_FUNCTIONS), each function once. A plant sits in a
# hardpoint, the system's `ref`, which holds it as its `system` (hud/SystemMineralList.gd updateSystems reads it so).
func _droneAltPrioritiesFitted(systems: Dictionary) -> Array:
	var fitted = []
	for key in systems:
		var entry = systems[key]
		var ref = entry.get("ref") if entry is Dictionary else null
		if not is_instance_valid(ref):
			continue
		if "system" in ref and is_instance_valid(ref.system):
			ref = ref.system
		if "droneFunction" in ref and ref.droneFunction in DroneAltPriorities.DRONE_FUNCTIONS and not (ref.droneFunction in fitted):
			fitted.append(ref.droneFunction)
	return fitted

# Right after the Geologist tab and the tabs other mods added after it (tabs not from the OMS's scene, so not owned by
# it), so the tab keeps its place whether it comes before or after them. Nothing in the game refers to the OMS's tabs by
# index.
func _droneAltPrioritiesPlace(tabs, geologist) -> int:
	var at = geologist.get_index() + 1
	while at < tabs.get_child_count() - 1 and tabs.get_child(at).owner != inventory:
		at += 1
	return at
