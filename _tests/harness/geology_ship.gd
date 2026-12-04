extends Node2D

# Stub of a ship (ships/ship-ctrl.gd) for the geology suite: what hud/Hud.gd _ready and instance() reach (the same
# signals and members), its config with the game's dotted keys (getConfig / setConfig: "hud.config" is the HUD's
# mineralConfig), the identified chunks (identifiedObjects: [kg by mineral, value, position, object] by the object's
# hash, as addIdentifiedObject stores them), and isValidMineralTarget, which records each call and returns `answer`
# instead of the game's rule. For the Geologist tab (hud/SystemMineralList.gd): the signals it connects
# (systemsChanged, setup) and its systems (getSystems: {key: {"ref", "name"}}, as ship-ctrl.gd lists them). For the
# processed cargo list (hud/trtl/ProcessedCargoManifest.gd), added as the ship's child: the reader it looks for up the
# tree (getSensorReadout, getShip), the stored ore (getProcessedCargoTypes, getProcessedCargo,
# getProcessedCargoCapacity: `processedCargo` against `processedCargoCapacity`, every mineral's alike, as a divided
# hold) and the alarm (soundAlert, counted in `alerts`).

signal damageImpact(power, point, delta)
signal damageThermal(power, point, delta)
signal damageEMP(power, point, delta)
signal instance()
signal playerControllChanged(how)
signal frozen(how)
signal systemsChanged(to)
signal setup()

var shipConfig = {}
var identifiedObjects = {}
var playerControlled = true
var preheat = false # true: the HUD boots at once, and its _ready builds the OMS
var frozen = false
var forceHud = false
var fullSimulation = false
var ageWithSeed = 0
var mineralSystems = {} # what getSystems returns

var answer = true # what isValidMineralTarget returns
var calls = [] # each isValidMineralTarget call: [object, config]

var processedCargo = {} # kg by mineral
var processedCargoCapacity = 1000.0
var alerts = 0 # soundAlert calls

func isPlayerControlled():
	return playerControlled

func getConfig(key, default = null):
	var c = shipConfig
	for k in key.split("."):
		if not (c is Dictionary and k in c):
			return default
		c = c[k]
	return default if c == null else c

func setConfig(key, value):
	var c = shipConfig
	var path = key.split(".")
	for n in range(path.size() - 1):
		if not path[n] in c:
			c[path[n]] = {}
		c = c[path[n]]
	c[path[path.size() - 1]] = value

func isValidMineralTarget(object, config):
	calls.append([object, config])
	return answer

func getSystems():
	return mineralSystems

func getSensorReadout(_sensor):
	return 0.0

func getShip():
	return self

func getProcessedCargoTypes(_includeTemporary = false):
	return processedCargo.keys()

func getProcessedCargo(mineral, _includeTemporary = false):
	return processedCargo.get(mineral, 0.0)

func getProcessedCargoCapacity(_mineral):
	return processedCargoCapacity

func soundAlert():
	alerts += 1
