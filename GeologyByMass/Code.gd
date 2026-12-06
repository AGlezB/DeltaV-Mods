extends "res://ships/ship-ctrl.gd"

# GeologyByMass: judges an identified chunk by the mass of each mineral in it instead of its value, for every row of
# the Geologist tab, when the switch on the mod's OMS tab is on and its Bypass mode off (Settings.gd applies); with
# Refueling mode, every row also lets through the chunks that would best refill the remass tank up to its target.
#
# The Geologist tab has one row per system with mineral targeting, each kept in that system's own config: which
# minerals it goes for and its Minimum value (hud/SystemMineralList.gd). Every system asks the ship whether a chunk
# passes its row (ships/ship-ctrl.gd isValidMineralTarget(object, config)): the HUD for its info boxes (hud/Hud.gd
# isValidMineralTarget, which hud/MineralMark.gd asks about once a second; a "no" shrinks the box), the AR-1500 arm
# (ships/modules/DockingArm.gd isValidTarget), the tug and haul drone plants (weapons/drone-plant.gd scanForTarget), the
# NT Mining Companion for its cradle's row and a ship's AI catching a chunk with its haul drones (ship-ctrl.gd). The
# game's rule, for the player's ship: an identified chunk passes when its estimated value is at least the row's Minimum
# value and it holds a mineral switched on in the row; a chunk not yet identified, when its LIDAR return reaches the
# row's albedo (GAME.md, Geologist).
#
# While the mod applies, for the player's ship, an identified chunk passes every row when it holds, of some mineral
# switched on in the mod's tab, at least that mineral's least mass (Settings.gd massRule); the row's own mineral
# switches, its Minimum value and the chunk's value no longer count (GeologistTab.gd disables those controls meanwhile).
# One set of switches and masses serves every row; Water is not among them. The masses are the info box's own
# (MineralMark.gd scanParent, with the geologist's error), which the box stores in the ship's identifiedObjects
# (identifyMinerals / identifyValue -> ship-ctrl.gd addIdentifiedObject). A chunk not yet identified, the switch off
# or Bypass mode on, a row without mineral targeting or another ship: the game decides.
#
# Refueling mode (Settings.gd isRefueling, with an MPU that makes remass, switched on: refuelingProblem): a chunk the
# masses refuse still passes every row, so it keeps a full info box and the arm and the drones go for it, when it is
# among the chunks chosen to refill the tank (_geologyByMassChoose). The MPU (ships/modules/MineralProcessingUnit.gd
# _physics_process) strips a chunk's water first, into remass at its remass efficiency, of which the tank takes what
# fits and the rest is vented, then stores its mineral at its mineral efficiency, as much as that mineral's storage
# takes, venting the rest, and the chunk is gone; both efficiencies follow its tuned speed. The choice:
# the remass still wanted is REFUEL_TARGET of the tank less the tank and the remass the chunks already in the hold will
# give, so nothing is let through at or above the target. The candidates are the identified chunks the masses refuse,
# with water, not in the hold. Those the ship is already working on, held (temporaryCargo: by the arm once it locks on,
# DockingArm.gd targetAsCargo) or targeted by one of its systems (systemTargets: the arm, the drone plants and the NT
# Mining Companion register theirs, DockingArm.gd, weapons/drone-plant.gd sanbus, ship-ctrl.gd aiHomeCradle), are taken
# first, wherever they are, so that a system doesn't let go of its chunk when the choice changes or the chunk leaves the
# screen; the others count only on screen (_geologyByMassOnScreen): only what the player can see. A candidate whose
# minerals are all switched on in the mod's tab (it is under their least masses) is judged by the ore the MPU would
# vent, its storage full: the least of it per kg of water first, then the most mineral, then the most water; each one
# taken uses up its storage (per mineral, or shared by every mineral on a ship whose hold is one store), which can make
# the ones after it vent more (_geologyByMassTakeOn). A candidate with a mineral switched off, which the player wants no
# more of, is judged only while no candidate of the first kind is left to take: the least of that mineral per kg of
# water first, then the most water. Either way, candidates are taken until their remass covers what is wanted.
#
# With the mod's switch for it on (Settings.gd AUTO_DISABLE), on a ship whose minerals each have a storage of their own,
# a mineral whose processed storage fills is switched off in the mod's tab (Settings.gd cargoFilled): the moment its
# stored ore reaches its capacity, the full cargo alarm's own test (hud/trtl/ProcessedCargoManifest.gd), in the same
# call that stores it (addProcessedCargo), through which all the ore that comes into the storage passes: the MPU's
# (ships/modules/MineralProcessingUnit.gd), the arm's from what it holds (ships/modules/DockingArm.gd) and a habitat's
# trade (story/habitat/TradingHub.gd). So the mineral is off before the cargo list next looks, and its alarm follows the
# mod's switch for it (CargoManifest.gd). Only that moment counts: a storage already full, or a mineral switched back on
# by hand while full, is left alone. A mineral switched off that way goes back on once its storage has REENABLE_FREE
# free (Settings.gd autoReenabling, autoReenable), checked every _GEOLOGY_BY_MASS_REENABLE_INTERVAL, since ore leaves
# the storage in many ways (the Fabrication Plant's prints, cargo containers carrying it off, the arm handing it over,
# the station between dives). One switched off by hand is never switched back on. While the mod doesn't apply (the
# switch off, or Bypass mode on), nothing is switched off or back on, and a storage that fills meanwhile is left alone.
#
# At the start of a dive, with the mod's switch for it on, every mineral's switch in the mod's tab goes back to its
# default (Settings.gd diveStarted). A dive starts in the ring scene: Game.gd _ready builds the player's ship anew
# (_respawn_ship -> CurrentGame.recreatePlayerShip) with zone "rings" and initialize true, before adding it to the tree.
# Its HUD, a child of the ship, has made hud.config, where the settings live, by the ship's _ready. The game's other
# builds of the player's ship don't match: the station's (enceladus/Enceladus.gd, Upgrades.gd: no zone), the
# simulator's (zone "sim") and a teleport mid-dive (Game.gd _respawn_ship with `previous`: initialize false). A save
# always loads at the station (menu/TitleMenu.gd), so the ring scene comes only with a new dive.
#
# Stacking: the parent's _ready, _physics_process etc. are never called (Godot runs every level by itself);
# isValidMineralTarget falls through to the parent with `.isValidMineralTarget()`, and addProcessedCargo always calls
# the parent's; new members start with `_`.

const GeologyByMass = preload("res://GeologyByMass/Settings.gd")

# How often, in seconds, Refueling mode works out its chunks anew: each info box asks about its chunk about once a second
# (hud/MineralMark.gd mineralConfigReexamine), up to 200 boxes (hud/AutopilotOverlay.gd), so the choice is kept in
# between.
const _GEOLOGY_BY_MASS_REFUEL_INTERVAL = 0.5

# The share of water below which the MPU no longer strips a chunk (ships/modules/MineralProcessingUnit.gd
# _physics_process: fillerContent > 0.05).
const _GEOLOGY_BY_MASS_WATER_LEFT = 0.05

# How often, in seconds, the minerals the mod switched off when their storage filled are checked for room to go back on.
const _GEOLOGY_BY_MASS_REENABLE_INTERVAL = 1.0

var _geologyByMassSettings = null

# The seconds until the next check for room (_GEOLOGY_BY_MASS_REENABLE_INTERVAL).
var _geologyByMassReenableIn = 0.0

# The chunks Refueling mode lets through, by hash, and when they were worked out (OS.get_ticks_msec; -1: never).
var _geologyByMassChosen = {}
var _geologyByMassChosenAt = -1

func _ready():
	if playerControlled and zone == "rings" and initialize:
		_geologyByMass().diveStarted()

# The minerals the mod switched off when their storage filled, back on once the storage has REENABLE_FREE free.
func _physics_process(delta):
	if not playerControlled:
		return
	_geologyByMassReenableIn -= delta
	if _geologyByMassReenableIn > 0:
		return
	_geologyByMassReenableIn = _GEOLOGY_BY_MASS_REENABLE_INTERVAL
	var settings = _geologyByMass()
	var marked = settings.autoReenabling()
	if marked.empty():
		return
	var free = settings.reenableFreeKg()
	for mineral in marked:
		if getProcessedCargoCapacity(mineral) - getProcessedCargo(mineral) >= free:
			settings.autoReenable(mineral)

# A mineral's storage filling switches the mineral off in the mod's tab, with its switch for it on (see the header).
func addProcessedCargo(mineral: String, amount: float, capacity: float) -> float:
	if not playerControlled or mineral == GeologyByMass.WATER or _geologyByMass().hasSharedStorage():
		return .addProcessedCargo(mineral, amount, capacity)
	var wasFull = getProcessedCargo(mineral) >= getProcessedCargoCapacity(mineral)
	var stored = .addProcessedCargo(mineral, amount, capacity)
	if not wasFull and getProcessedCargo(mineral) >= getProcessedCargoCapacity(mineral):
		_geologyByMass().cargoFilled(mineral)
	return stored

func isValidMineralTarget(object: RigidBody2D, config: Dictionary) -> bool:
	if not playerControlled or not ("minerals" in config and "minValue" in config):
		return .isValidMineralTarget(object, config)
	var identified = identifiedObjects.get(hash(object))
	if identified == null or not identified[0] is Dictionary:
		return .isValidMineralTarget(object, config)
	var rule = _geologyByMass().massRule()
	if rule == null:
		return .isValidMineralTarget(object, config)
	if _geologyByMassPasses(identified[0], rule):
		return true
	return _geologyByMassRefuels(object)

func _geologyByMass():
	if _geologyByMassSettings == null:
		_geologyByMassSettings = GeologyByMass.new(self)
	return _geologyByMassSettings

# Whether a chunk's estimated masses (kg by mineral) pass the mass rule (Settings.gd massRule).
func _geologyByMassPasses(masses: Dictionary, rule: Dictionary) -> bool:
	for mineral in rule:
		if mineral in masses and masses[mineral] >= rule[mineral]:
			return true
	return false

# Whether Refueling mode lets `object` through, from the chunks last chosen.
func _geologyByMassRefuels(object) -> bool:
	var now = OS.get_ticks_msec()
	if _geologyByMassChosenAt < 0 or now - _geologyByMassChosenAt >= _GEOLOGY_BY_MASS_REFUEL_INTERVAL * 1000:
		_geologyByMassChosenAt = now
		_geologyByMassChosen = _geologyByMassChoose()
	return hash(object) in _geologyByMassChosen

# The MPU's efficiencies at its tuned speed, as it applies them (MineralProcessingUnit.gd _physics_process, and the
# Tuning screen's figures, getParameters): [remass from water, ore]. The ore's is 0 for an MPU that leaves the chunks
# whole (removeChunks off: the Antonoff Ore Purifier), which stores no ore and loses none.
func _geologyByMassEfficiencies(unit) -> Array:
	var ratio = 1.0
	if unit.has_method("getKgps") and unit.kgps > 0:
		ratio = unit.getKgps() / float(unit.kgps)
	var ore = pow(unit.mineralEfficiency, ratio) if unit.removeChunks else 0.0
	return [pow(unit.remassEfficiency, 2.0 - ratio), ore]

# What the chunks already in the hold (cargo) will still give the MPU `unit`: "remass" in kg, from the water it will
# still strip (fillerContent × mass, as it measures it), and "ore", kg by mineral, from their minerals (mass ×
# mineralContent, which stripping leaves as it is).
func _geologyByMassHold(unit) -> Dictionary:
	var efficiency = _geologyByMassEfficiencies(unit)
	var remass = 0.0
	var ore = {}
	for body in Tool.multiClaimWhatYouCanAndReturnIt(cargo):
		if not ("fillerContent" in body and "mineralContent" in body and "mineral" in body):
			continue
		if body.fillerContent > _GEOLOGY_BY_MASS_WATER_LEFT:
			remass += body.fillerContent * body.mass * 1000 * efficiency[0]
		if efficiency[1] > 0:
			ore[body.mineral] = ore.get(body.mineral, 0.0) + body.mass * body.mineralContent * 1000 * efficiency[1]
	Tool.multiReleaseGlobal()
	return {"remass": remass, "ore": ore}

# The chunks Refueling mode lets through, by hash (see the header): none unless it applies and the tank still wants
# remass.
func _geologyByMassChoose() -> Dictionary:
	var chosen = {}
	var settings = _geologyByMass()
	var rule = settings.massRule()
	if rule == null or not settings.isRefueling() or settings.refuelingProblem() != "":
		return chosen
	var unit = settings.mpu()
	var efficiency = _geologyByMassEfficiencies(unit)
	var hold = _geologyByMassHold(unit)
	var wanted = reactiveMassMax * settings.getRefuelTarget() / 100.0 - reactiveMass - hold.remass
	if wanted <= 0:
		return chosen

	# The candidates, each {"hash", "water", "remass", "mineral", "ore"} (kg; "remass" from the water): those whose
	# minerals are all switched on, with "mineral" the kg of them all and "ore" their kg by mineral, and those with a
	# mineral switched off, with "mineral" the kg of those switched off. Those the ship is working on go in `working`, of
	# either kind; the others count only on screen.
	var working = []
	var switchedOn = []
	var switchedOff = []
	var bodies = []
	for known in identifiedObjects.values():
		if known.size() > 3 and known[0] is Dictionary:
			bodies.append(known[3])
	for body in Tool.multiClaimWhatYouCanAndReturnIt(bodies):
		var h = hash(body)
		var masses = identifiedObjects.get(h, [null])[0]
		if not masses is Dictionary or cargo.has(body) or _geologyByMassPasses(masses, rule):
			continue
		var water = masses.get(GeologyByMass.WATER, 0.0)
		var worked = temporaryCargo.has(body) or systemTargets.has(h)
		if water <= 0 or not (worked or _geologyByMassOnScreen(body)):
			continue
		var ore = {}
		var mineralMass = 0.0
		var unwanted = 0.0
		for mineral in masses:
			if mineral == GeologyByMass.WATER or masses[mineral] <= 0:
				continue
			mineralMass += masses[mineral]
			if mineral in rule:
				ore[mineral] = masses[mineral]
			else:
				unwanted += masses[mineral]
		var candidate = {"hash": h, "water": water, "remass": water * efficiency[0]}
		if unwanted > 0:
			candidate["mineral"] = unwanted
		else:
			candidate["mineral"] = mineralMass
			candidate["ore"] = ore
		if worked:
			working.append(candidate)
		elif unwanted > 0:
			switchedOff.append(candidate)
		else:
			switchedOn.append(candidate)
	Tool.multiReleaseGlobal()

	# What the ore of each candidate with every mineral switched on takes of the storage left in `free`
	# (_geologyByMassUse); the chunks being worked on are taken first, using up theirs.
	var shared = settings.hasSharedStorage()
	var free = {}
	for candidate in working + switchedOn:
		if candidate.has("ore"):
			candidate["use"] = _geologyByMassUse(candidate.ore, efficiency[1], shared, free, unit, hold.ore)
	var covered = 0.0
	for candidate in working:
		covered += _geologyByMassTake(candidate, chosen, free)
	if not switchedOn.empty():
		_geologyByMassTakeOn(switchedOn, covered, wanted, chosen, free, efficiency[1])
		return chosen
	switchedOff.sort_custom(self, "_geologyByMassWetter")
	for candidate in switchedOff:
		if covered >= wanted:
			break
		covered += _geologyByMassTake(candidate, chosen, free)
	return chosen

# Takes `candidate` (_geologyByMassChoose) into `chosen`, the storage its ore takes ("use", if it has any) coming off
# what is left in `free`, and gives its remass.
func _geologyByMassTake(candidate: Dictionary, chosen: Dictionary, free: Dictionary) -> float:
	chosen[candidate.hash] = true
	var use = candidate.get("use", {})
	for store in use:
		free[store] -= use[store]
	return candidate.remass

# Takes switched-on candidates (_geologyByMassChoose) into `chosen` until their remass, with the `covered` already
# taken, covers `wanted`, in the order of _geologyByMassLessWaste. Each one taken uses up the storage its ore takes
# (`free`), so a candidate's vented ore can only grow: it is worked out again when the candidate's turn comes, and a
# candidate that now ranks below the next one goes back into the list at its new place.
func _geologyByMassTakeOn(candidates: Array, covered: float, wanted: float, chosen: Dictionary, free: Dictionary, oreEfficiency: float):
	for candidate in candidates:
		candidate["waste"] = _geologyByMassVented(candidate.use, free, oreEfficiency)
	candidates.sort_custom(self, "_geologyByMassLessWaste")
	while covered < wanted and not candidates.empty():
		var best = candidates.pop_front()
		var waste = _geologyByMassVented(best.use, free, oreEfficiency)
		if waste > best.waste and not candidates.empty():
			best["waste"] = waste
			if _geologyByMassLessWaste(candidates[0], best):
				candidates.insert(candidates.bsearch_custom(best, self, "_geologyByMassLessWaste"), best)
				continue
		covered += _geologyByMassTake(best, chosen, free)

# The order of switched-on candidates: the least ore vented per kg of water first, then the most mineral, then the most
# water.
func _geologyByMassLessWaste(a, b) -> bool:
	var wasteA = a.waste / a.water
	var wasteB = b.waste / b.water
	if wasteA != wasteB:
		return wasteA < wasteB
	if a.mineral != b.mineral:
		return a.mineral > b.mineral
	return a.water > b.water

# The order of switched-off candidates: the least switched-off mineral per kg of water first, then the most water.
func _geologyByMassWetter(a, b) -> bool:
	var shareA = a.mineral / a.water
	var shareB = b.mineral / b.water
	if shareA != shareB:
		return shareA < shareB
	return a.water > b.water

# Whether `body` is on screen: its position on the screen, where hud/MineralMark.gd _process places its info box, inside
# its viewport's visible rect, which follows the camera's zoom. A body out of the tree is not.
func _geologyByMassOnScreen(body) -> bool:
	if not body.is_inside_tree():
		return false
	return body.get_viewport().get_visible_rect().has_point(body.get_global_transform_with_canvas().origin)

# What a chunk's ore (`ore`, kg by mineral) takes of each store once the MPU has processed it, in kg, by store: by
# mineral, or under "" for every mineral when the hold is one store (`shared`). The room each store has left is worked
# out into `free` when first needed (_geologyByMassFree).
func _geologyByMassUse(ore: Dictionary, oreEfficiency: float, shared: bool, free: Dictionary, unit, holdOre: Dictionary) -> Dictionary:
	var use = {}
	for mineral in ore:
		var store = "" if shared else mineral
		if not store in free:
			free[store] = _geologyByMassFree(mineral, unit, holdOre, shared)
		use[store] = use.get(store, 0.0) + ore[mineral] * oreEfficiency
	return use

# The kg of a chunk's ore the MPU would vent, counted as in the chunk, from what its ore takes of each store (`use`, from
# _geologyByMassUse) and the room the stores have left (`free`). An MPU that stores no ore vents none.
func _geologyByMassVented(use: Dictionary, free: Dictionary, oreEfficiency: float) -> float:
	if oreEfficiency <= 0:
		return 0.0
	var vented = 0.0
	for store in use:
		vented += max(0.0, use[store] - max(0.0, free[store]))
	return vented / oreEfficiency

# The storage the MPU `unit` has left for `mineral`, in kg: what it may store (MineralProcessingUnit.gd, with its own
# internalStorage; getProcessedCargoCapacity counts a hold that is one store), less what is stored and the ore the
# hold's chunks will still add to it (`holdOre`, by mineral; all of it when `shared`).
func _geologyByMassFree(mineral, unit, holdOre: Dictionary, shared: bool) -> float:
	var coming = 0.0
	if shared:
		for each in holdOre:
			coming += holdOre[each]
	else:
		coming = holdOre.get(mineral, 0.0)
	return getProcessedCargoCapacity(mineral) + unit.internalStorage - getProcessedCargo(mineral) - coming
