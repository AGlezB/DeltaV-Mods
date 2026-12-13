extends "res://ships/ship-ctrl.gd"

# GeologyByMass: judges an identified chunk by the mass of each mineral in it instead of its value, for every row of
# the Geologist tab, when the switch on the mod's OMS tab is on and its Bypass mode off (Settings.gd applies); with
# Refueling mode, the rows also let through chunks that would refill the remass tank up to its target: the info boxes
# and the arm every one, each box coloured by how much of its chunk would be wasted, the other systems the best.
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
# masses refuse can still pass the rows, as fuel to refill the tank. The MPU (ships/modules/MineralProcessingUnit.gd
# _physics_process) strips a chunk's water first, into remass at its remass efficiency, of which the tank takes what
# fits and the rest is vented, while the chunk's share of water is above 5 % and it weighs more than 20 kg, so the
# water left then is never stripped (_geologyByMassStripped); then it stores its mineral at its mineral efficiency, as
# much as that mineral's storage takes, venting the rest, and the chunk is gone; both efficiencies follow its tuned
# speed. The target is REFUEL_TARGET of the tank or, with REFUEL_TRANSIT, the Transit reserve where that is more (the
# HUD's figure, sensor return.fuel: the remass the trip back burns on the main drives at the ship's mass, ship-ctrl.gd
# getRemassRequiredForDv), never more than the tank; the remass still wanted is the target less the tank and the
# remass the chunks already in the hold will give, so nothing is let through at or above the target. The chunks the arm
# holds don't count, since it can still lose them. Once it is reached, nothing is let through until the remass wanted
# is more than one step of REFUEL_TARGET's slider (_geologyByMassFueling): every chunk taken in brings the wanted remass
# down and every burn takes it back up, so without that gap Refueling mode would stop and start over and over at the
# target, its info boxes shrinking and growing back one by one as each asks. The candidates are the identified chunks
# the masses refuse, with water the MPU will strip, not in the hold (_geologyByMassChoose).
#
# Two rows let every candidate through, wherever it is (_geologyByMassRows): the HUD's, so each keeps a full info box,
# coloured by its shade (InfoBox.gd, _geologyByMassShade), and the AR-1500 arm's, which reaches only what is close.
# Reaching a chunk costs remass, which the mod can't weigh, so the player picks among them by flying. The shade comes
# from the chunk's waste share, the kg of it wasted over those and its water: the ore the MPU would vent, its storage
# full once the hold has given its ore, and all of its minerals switched off in the mod's tab, which the player wants
# no more of (iron too, once the Iron rule has switched it off). Iron the Iron rule has switched off, of which the
# player already has enough, is worse to take than ore to vent: while the rule acts (Settings.gd ironRuling), the share
# of a chunk without that iron is shown below _GEOLOGY_BY_MASS_IRON_SHADE on the box's scale and that of a chunk with it
# above, so every box with unneeded iron is redder than every box without; otherwise the shade is the share. The other
# rows (the drone plants, the NT Mining Companion's cradle), whose systems fly out for their chunks, let through only
# the pick, the best candidates until their remass covers what is wanted. Those the ship is already working on, held
# (temporaryCargo: by the arm once it locks on, DockingArm.gd targetAsCargo) or targeted by one of its systems
# (systemTargets: the arm, the drone plants and the NT Mining Companion register theirs, DockingArm.gd,
# weapons/drone-plant.gd sanbus, ship-ctrl.gd aiHomeCradle), are taken first, wherever they are, so that a system
# doesn't let go of its chunk when the pick changes or the chunk leaves the screen; the others count only on screen
# (_geologyByMassOnScreen): only what the player can see. A candidate whose minerals are all switched on in the mod's
# tab (it is under their least masses) is judged by the ore the MPU would vent, its storage full: the least of it per
# kg of water first, then the most water, then the most mineral; each one taken uses up its storage (per mineral, or
# shared by every mineral on a ship whose hold is one store), which can make the ones after it vent more
# (_geologyByMassTakeOn). A candidate with a mineral switched off is taken only after every candidate of the first
# kind, while what is wanted isn't covered yet, and one with iron the Iron rule has switched off only after all of
# those: the least of that mineral, or of that iron, per kg of water first, then the most water.
#
# With the mod's switch for it on (Settings.gd AUTO_DISABLE), on a ship whose minerals each have a storage of their own,
# a mineral switched on is switched off in the mod's tab (Settings.gd cargoFilled) whenever its ore comes into its
# processed storage while that storage is full: its stored ore at least its capacity, the full cargo alarm's own test
# (hud/trtl/ProcessedCargoManifest.gd), in the call that stores it (addProcessedCargo), through which all the ore that
# comes into the storage passes: the MPU's (ships/modules/MineralProcessingUnit.gd), which makes it for every chunk it
# finishes, venting what doesn't fit, the arm's from what it holds (ships/modules/DockingArm.gd) and a habitat's trade
# (story/habitat/TradingHub.gd). So the mineral is off before the cargo list next looks, and its alarm follows the mod's
# switch for it (CargoManifest.gd); one switched back on by hand while full goes off again with the next ore of it.
# With the switch for the hold on too (Settings.gd COUNT_HOLD), the ore the hold's chunks will still give counts as
# stored: a chunk coming into the hold (processEnteringCargoBay) switches its mineral off once the stored ore and the
# ore the hold will give (_geologyByMassHoldOre) reach its capacity. Each chunk counts as Refueling mode counts the hold
# (_geologyByMassHold): by what the MPU will store of it, its mineral content as the chunk holds it (not the info box's
# estimate) at the MPU's ore efficiency at its tuned speed. The storing call counts the storage alone: the chunk being
# stored is still in the hold then. A mineral switched off that way goes back on once its storage has REENABLE_FREE
# free, less the ore the hold will give while the switch for the hold counts it (Settings.gd autoReenabling,
# autoReenable, countsHold), checked every _GEOLOGY_BY_MASS_REENABLE_INTERVAL, since ore leaves the storage in many ways
# (the Fabrication Plant's prints, cargo containers carrying it off, the arm handing it over, the station between
# dives). One switched off by hand is never switched back on. While the mod doesn't apply (the switch off, or Bypass
# mode on), nothing is switched off or back on; a storage that fills meanwhile switches its mineral off with the next
# ore of it once the mod applies again.
#
# With the Iron rule on too (Settings.gd IRON_RULE), iron's switch is the mod's alone: on while the stored iron, with
# what the hold will give while the switch for the hold counts it, is below the iron to keep (Settings.gd ironTargetKg),
# off from it on (_geologyByMassIronRule), at every check, which sets back a change by hand, and as an iron chunk comes
# into the hold while the hold counts. The Fabrication Plant prints nanodrone parts and mass driver slugs from iron
# (ships/modules/MineralProcessingUnit.gd tryToDraw), so the stored iron drops below it as they are printed.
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
# isValidMineralTarget falls through to the parent with `.isValidMineralTarget()`, and addProcessedCargo and
# processEnteringCargoBay always call the parent's; new members start with `_`.

const GeologyByMass = preload("res://GeologyByMass/Settings.gd")

# How often, in seconds, Refueling mode works out its chunks anew: each info box asks about its chunk about once a second
# (hud/MineralMark.gd mineralConfigReexamine), up to 200 boxes (hud/AutopilotOverlay.gd), so the choice is kept in
# between.
const _GEOLOGY_BY_MASS_REFUEL_INTERVAL = 0.5

# The share of water below which the MPU no longer strips a chunk (ships/modules/MineralProcessingUnit.gd
# _physics_process: fillerContent > 0.05).
const _GEOLOGY_BY_MASS_WATER_LEFT = 0.05

# The mass, in kg, at or below which the MPU no longer strips a chunk (ships/modules/MineralProcessingUnit.gd
# _physics_process: mass > 0.02, in tonnes).
const _GEOLOGY_BY_MASS_MASS_LEFT = 20.0

# Where, while the Iron rule acts, the shades of the chunks with iron it has switched off start on the info box's
# scale, from 0 to 1: those of the chunks without it lie below, those of the chunks with it above. The middle of the
# box's evenly spaced colours, its yellow (InfoBox.gd _GEOLOGY_BY_MASS_SHADES).
const _GEOLOGY_BY_MASS_IRON_SHADE = 0.5

# How often, in seconds, the minerals the mod switched off when their storage filled are checked for room to go back on,
# and the Iron rule applied.
const _GEOLOGY_BY_MASS_REENABLE_INTERVAL = 1.0

var _geologyByMassSettings = null

# The seconds until the next check for room (_GEOLOGY_BY_MASS_REENABLE_INTERVAL).
var _geologyByMassReenableIn = 0.0

# Refueling mode's pick, by hash; every candidate's shade, by hash (_geologyByMassShade); the rows that let every
# candidate through (_geologyByMassRows); and when they were worked out (OS.get_ticks_msec; -1: never).
var _geologyByMassChosen = {}
var _geologyByMassFuel = {}
var _geologyByMassWideRows = []
var _geologyByMassChosenAt = -1

# Whether Refueling mode is letting candidates through: from more than one step of REFUEL_TARGET's slider wanted down
# to none (see the header).
var _geologyByMassFueling = false

func _ready():
	if playerControlled and zone == "rings" and initialize:
		_geologyByMass().diveStarted()

# The Iron rule, then the minerals the mod switched off when their storage was full back on once the storage has
# REENABLE_FREE free, both counting the ore the hold will give while the switch for the hold counts it.
func _physics_process(delta):
	if not playerControlled:
		return
	_geologyByMassReenableIn -= delta
	if _geologyByMassReenableIn > 0:
		return
	_geologyByMassReenableIn = _GEOLOGY_BY_MASS_REENABLE_INTERVAL
	var settings = _geologyByMass()
	var ruling = settings.ironRuling()
	var marked = settings.autoReenabling()
	if not ruling and marked.empty():
		return
	var coming = _geologyByMassHoldOre() if settings.countsHold() else {}
	if ruling:
		_geologyByMassIronRule(coming)
	var free = settings.reenableFreeKg()
	for mineral in marked:
		if getProcessedCargoCapacity(mineral) - getProcessedCargo(mineral) - coming.get(mineral, 0.0) >= free:
			settings.autoReenable(mineral)

# Ore coming into a full storage switches its mineral off in the mod's tab, with its switch for it on (see the header).
func addProcessedCargo(mineral: String, amount: float, capacity: float) -> float:
	var stored = .addProcessedCargo(mineral, amount, capacity)
	if not playerControlled or mineral == GeologyByMass.WATER or _geologyByMass().hasSharedStorage():
		return stored
	if getProcessedCargo(mineral) >= getProcessedCargoCapacity(mineral):
		_geologyByMass().cargoFilled(mineral)
	return stored

# A chunk coming into the hold, with the switch for the hold on: an iron chunk applies the Iron rule, and its mineral is
# switched off in the mod's tab once the stored ore and the ore the hold will give, the chunk's included, reach its
# capacity (see the header). Only once per chunk: the parent counts each area of the hold it enters.
func processEnteringCargoBay(body):
	if not playerControlled:
		.processEnteringCargoBay(body)
		return
	var h = hash(body)
	var wasIn = h in cargoLut
	.processEnteringCargoBay(body)
	if wasIn or not h in cargoLut or not ("mineral" in body and "mineralContent" in body):
		return
	var mineral = body.mineral
	var settings = _geologyByMass()
	if mineral == GeologyByMass.WATER or not settings.countsHold():
		return
	var coming = _geologyByMassHoldOre()
	if mineral == GeologyByMass.IRON:
		_geologyByMassIronRule(coming)
	if getProcessedCargo(mineral) + coming.get(mineral, 0.0) >= getProcessedCargoCapacity(mineral):
		settings.cargoFilled(mineral)

# The ore the hold's chunks will still give the ship's MPU, in kg by mineral (_geologyByMassHold): none without an MPU.
func _geologyByMassHoldOre() -> Dictionary:
	var unit = _geologyByMass().mpu()
	return _geologyByMassHold(unit, cargo).ore if unit != null else {}

# The Iron rule (Settings.gd IRON_RULE): iron on while the stored iron, with `coming` (the ore the hold will give, kg by
# mineral; empty while the hold doesn't count), is below the iron to keep, and off from it on. Nothing unless the rule
# acts (Settings.gd setIronByRule).
func _geologyByMassIronRule(coming: Dictionary):
	var settings = _geologyByMass()
	var iron = getProcessedCargo(GeologyByMass.IRON) + coming.get(GeologyByMass.IRON, 0.0)
	settings.setIronByRule(iron < settings.ironTargetKg())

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
	return _geologyByMassRefuels(object, config)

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

# Whether Refueling mode lets `object` through the row `config`: every candidate through the rows of
# _geologyByMassRows, only the pick through the others.
func _geologyByMassRefuels(object, config: Dictionary) -> bool:
	_geologyByMassRefresh()
	if config in _geologyByMassWideRows:
		return hash(object) in _geologyByMassFuel
	return hash(object) in _geologyByMassChosen

# The shade of `body` as Refueling mode's candidate, from 0 to 1, for its info box (InfoBox.gd), or -1 for a chunk that
# is none (see the header).
func _geologyByMassShade(body) -> float:
	if not playerControlled:
		return -1.0
	_geologyByMassRefresh()
	return _geologyByMassFuel.get(hash(body), -1.0)

# Works out Refueling mode's rows, pick and candidates anew once they are _GEOLOGY_BY_MASS_REFUEL_INTERVAL old.
func _geologyByMassRefresh():
	var now = OS.get_ticks_msec()
	if _geologyByMassChosenAt >= 0 and now - _geologyByMassChosenAt < _GEOLOGY_BY_MASS_REFUEL_INTERVAL * 1000:
		return
	_geologyByMassChosenAt = now
	_geologyByMassWideRows = _geologyByMassRows()
	_geologyByMassChosen = _geologyByMassChoose()

# The rows that let every candidate of Refueling mode through, each its system's own mineralConfig, which the system
# passes as it is (Godot 3 compares dictionaries by reference): the HUD's (hud/Hud.gd isValidMineralTarget, which the
# info boxes ask through hud/AutopilotOverlay.gd) and the AR-1500 arm's (ships/modules/DockingArm.gd with
# pickupOnlyMineralTargets: ships/modules/SalvageArm.tscn). The NT Mining Companion's cradle is a DockingArm without it.
# Both are among the ship's pieces (Settings.gd pieces): the HUD is a child of the ship; the arm is the piece mounted on
# a hardpoint, which holds it as its `system` (ships/WeaponSlot.gd, weapons/WeaponSlot.tscn), as the Geologist tab reads
# its rows (hud/SystemMineralList.gd).
func _geologyByMassRows() -> Array:
	var rows = []
	for piece in _geologyByMass().pieces():
		var node = piece
		if "system" in piece and is_instance_valid(piece.system):
			node = piece.system
		if not "mineralConfig" in node or node.is_queued_for_deletion():
			continue
		var arm = "pickupOnlyMineralTargets" in node and node.pickupOnlyMineralTargets
		if arm or node.has_method("isValidMineralTarget"):
			rows.append(node.mineralConfig)
	return rows

# The MPU's efficiencies at its tuned speed, as it applies them (MineralProcessingUnit.gd _physics_process, and the
# Tuning screen's figures, getParameters): [remass from water, ore]. The ore's is 0 for an MPU that leaves the chunks
# whole (removeChunks off: the Antonoff Ore Purifier), which stores no ore and loses none.
func _geologyByMassEfficiencies(unit) -> Array:
	var ratio = 1.0
	if unit.has_method("getKgps") and unit.kgps > 0:
		ratio = unit.getKgps() / float(unit.kgps)
	var ore = pow(unit.mineralEfficiency, ratio) if unit.removeChunks else 0.0
	return [pow(unit.remassEfficiency, 2.0 - ratio), ore]

# What the chunks `bodies` will still give the MPU `unit`: those in the hold (cargo), for the switch for the hold
# (_geologyByMassHoldOre) and for Refueling mode. "remass" in kg, from the water it will still strip
# (_geologyByMassStripped, from fillerContent and mineralContent × mass, as it measures them), and "ore", kg by mineral,
# from their minerals (mass × mineralContent, which stripping leaves as it is). Only the chunks the game can still
# claim: one the MPU has finished is queued for removal (MineralProcessingUnit.gd, Tool.remove) before it leaves the
# hold's list.
func _geologyByMassHold(unit, bodies: Array) -> Dictionary:
	var efficiency = _geologyByMassEfficiencies(unit)
	var remass = 0.0
	var ore = {}
	for body in Tool.multiClaimWhatYouCanAndReturnIt(bodies):
		if not ("fillerContent" in body and "mineralContent" in body and "mineral" in body):
			continue
		var kg = body.mass * 1000
		remass += _geologyByMassStripped(body.fillerContent * kg, body.mineralContent * kg) * efficiency[0]
		if efficiency[1] > 0:
			ore[body.mineral] = ore.get(body.mineral, 0.0) + kg * body.mineralContent * efficiency[1]
	Tool.multiReleaseGlobal()
	return {"remass": remass, "ore": ore}

# The kg of a chunk's water (`water`) the MPU will strip, from it and the kg of its minerals (`mineral`): it strips
# only while the chunk's share of water is above _GEOLOGY_BY_MASS_WATER_LEFT and it weighs more than
# _GEOLOGY_BY_MASS_MASS_LEFT (MineralProcessingUnit.gd _physics_process), so the chunk ends at about the larger of the
# two masses that leaves, and the water still in it is never stripped.
func _geologyByMassStripped(water: float, mineral: float) -> float:
	var left = max(mineral / (1.0 - _GEOLOGY_BY_MASS_WATER_LEFT), _GEOLOGY_BY_MASS_MASS_LEFT)
	return max(0.0, water + mineral - left)

# Refueling mode's pick, by hash, with every candidate's shade put in _geologyByMassFuel (see the header): none unless
# it applies and the tank still wants remass, past the restart gap when it had stopped.
func _geologyByMassChoose() -> Dictionary:
	var chosen = {}
	_geologyByMassFuel = {}
	var settings = _geologyByMass()
	var rule = settings.massRule()
	if rule == null or not settings.isRefueling() or settings.refuelingProblem() != "":
		_geologyByMassFueling = false
		return chosen
	var unit = settings.mpu()
	var efficiency = _geologyByMassEfficiencies(unit)
	var hold = _geologyByMassHold(unit, cargo)
	var target = reactiveMassMax * settings.getRefuelTarget() / 100.0
	if settings.isRefuelTransit():
		target = min(reactiveMassMax, max(target, sensorGet("return.fuel")))
	var wanted = target - reactiveMass - hold.remass
	var gap = 0.0 if _geologyByMassFueling else reactiveMassMax * GeologyByMass.REFUEL_TARGET.step / 100.0
	_geologyByMassFueling = wanted > gap
	if not _geologyByMassFueling:
		return chosen

	# The candidates, each {"hash", "water", "remass", "ore", "unwanted", "iron", "mineral", "worked", "seen"} (kg;
	# "water" the water the MPU will strip, "remass" from it, "ore" the minerals switched on by mineral, "unwanted" the kg
	# of those switched off, "iron" the kg of iron among them while the Iron rule acts (`ironRuled`: it switched iron
	# off), "mineral" that iron if any, else the unwanted kg if any, else the kg of every mineral; "worked": the ship is
	# working on it; "seen": it counts for the pick, worked or on screen).
	var ironRuled = settings.ironRuling() and not GeologyByMass.IRON in rule
	var candidates = []
	var bodies = []
	for known in identifiedObjects.values():
		if known.size() > 3 and known[0] is Dictionary:
			bodies.append(known[3])
	for body in Tool.multiClaimWhatYouCanAndReturnIt(bodies):
		var h = hash(body)
		var masses = identifiedObjects.get(h, [null])[0]
		if not masses is Dictionary or cargo.has(body) or _geologyByMassPasses(masses, rule):
			continue
		if masses.get(GeologyByMass.WATER, 0.0) <= 0:
			continue
		var ore = {}
		var mineralMass = 0.0
		var unwanted = 0.0
		var iron = 0.0
		for mineral in masses:
			if mineral == GeologyByMass.WATER or masses[mineral] <= 0:
				continue
			mineralMass += masses[mineral]
			if mineral in rule:
				ore[mineral] = masses[mineral]
			else:
				unwanted += masses[mineral]
				if ironRuled and mineral == GeologyByMass.IRON:
					iron = masses[mineral]
		var water = _geologyByMassStripped(masses[GeologyByMass.WATER], mineralMass)
		if water <= 0:
			continue
		var worked = temporaryCargo.has(body) or systemTargets.has(h)
		var ranked = mineralMass
		if iron > 0:
			ranked = iron
		elif unwanted > 0:
			ranked = unwanted
		candidates.append({
			"hash": h,
			"water": water,
			"remass": water * efficiency[0],
			"ore": ore,
			"unwanted": unwanted,
			"iron": iron,
			"mineral": ranked,
			"worked": worked,
			"seen": worked or _geologyByMassOnScreen(body),
		})
	Tool.multiReleaseGlobal()

	# What each candidate's ore switched on takes of the storage left in `free` (_geologyByMassUse), and from it, before
	# any is taken, its waste share: what the MPU would vent of that ore and its minerals switched off, over those and
	# its water; while the Iron rule acts, its shade is that share below _GEOLOGY_BY_MASS_IRON_SHADE for a chunk without
	# the iron it switched off and above it for one with it. Of those that count for the pick, the chunks being worked
	# on are taken first, using up their storage, then those with every mineral switched on, those with a mineral
	# switched off only after all of them, and those with the iron the Iron rule switched off only after all of those,
	# while the want isn't covered.
	var shared = settings.hasSharedStorage()
	var free = {}
	for candidate in candidates:
		candidate["use"] = _geologyByMassUse(candidate.ore, efficiency[1], shared, free, unit, hold.ore)
	var working = []
	var switchedOn = []
	var switchedOff = []
	var ironed = []
	for candidate in candidates:
		var waste = _geologyByMassVented(candidate.use, free, efficiency[1]) + candidate.unwanted
		var shade = waste / (waste + candidate.water)
		if candidate.iron > 0:
			shade = _GEOLOGY_BY_MASS_IRON_SHADE + shade * (1.0 - _GEOLOGY_BY_MASS_IRON_SHADE)
		elif ironRuled:
			shade *= _GEOLOGY_BY_MASS_IRON_SHADE
		_geologyByMassFuel[candidate.hash] = shade
		if candidate.worked:
			working.append(candidate)
		elif not candidate.seen:
			continue
		elif candidate.iron > 0:
			ironed.append(candidate)
		elif candidate.unwanted > 0:
			switchedOff.append(candidate)
		else:
			switchedOn.append(candidate)
	var covered = 0.0
	for candidate in working:
		covered += _geologyByMassTake(candidate, chosen, free)
	covered = _geologyByMassTakeOn(switchedOn, covered, wanted, chosen, free, efficiency[1])
	switchedOff.sort_custom(self, "_geologyByMassWetter")
	ironed.sort_custom(self, "_geologyByMassWetter")
	for candidate in switchedOff + ironed:
		if covered >= wanted:
			break
		covered += _geologyByMassTake(candidate, chosen, free)
	return chosen

# Takes `candidate` (_geologyByMassChoose) into `chosen`, the storage its ore switched on takes ("use") coming off what
# is left in `free`, and gives its remass.
func _geologyByMassTake(candidate: Dictionary, chosen: Dictionary, free: Dictionary) -> float:
	chosen[candidate.hash] = true
	var use = candidate.use
	for store in use:
		free[store] -= use[store]
	return candidate.remass

# Takes switched-on candidates (_geologyByMassChoose) into `chosen` until their remass, with the `covered` already
# taken, covers `wanted`, in the order of _geologyByMassLessWaste, and gives the remass covered then. Each one taken
# uses up the storage its ore takes (`free`), so a candidate's vented ore can only grow: it is worked out again when
# the candidate's turn comes, and a candidate that now ranks below the next one goes back into the list at its new
# place.
func _geologyByMassTakeOn(candidates: Array, covered: float, wanted: float, chosen: Dictionary, free: Dictionary, oreEfficiency: float) -> float:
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
	return covered

# The order of switched-on candidates: the least ore vented per kg of water first, then the most water (the fewest trips
# for the remass), then the most mineral.
func _geologyByMassLessWaste(a, b) -> bool:
	var wasteA = a.waste / a.water
	var wasteB = b.waste / b.water
	if wasteA != wasteB:
		return wasteA < wasteB
	if a.water != b.water:
		return a.water > b.water
	return a.mineral > b.mineral

# The order of switched-off candidates, and of those with the iron the Iron rule switched off: the least switched-off
# mineral, or of that iron ("mineral"), per kg of water first, then the most water.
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
