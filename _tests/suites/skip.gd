extends "res://harness/suite.gd"

# DiveSkipTransit: a dive starts in the ring at once and the return goes straight to the station, each skip by its own
# setting. The station (the game's enceladus/Enceladus.gd) cuts its launch sequence as soon as it starts, as the game
# does on Esc. The ring scene (run.ps1's Game.tscn: the game's Game.gd with the scene's root values and the "intro" and
# "exit" title cards) starts with the ship where the arrival cutscene leaves it, the game's own _process ends the
# cutscene on its first frame, and once the ship is set up the cutscene's braking, turbine remass and in-game time are
# charged; with the arrival velocity kept, there is no arrival, and astrogation ends with the ship's velocity held. On
# the way out, the "exit" cutscene's method keys run at once, in order, each after the departure's burn,
# the turbines and the time of the stretch before it. What the game's notification panel (a stand-in,
# harness/skip_notices.gd) is still showing when the ring scene goes to the station, the station's panel gets. The
# settings model is game-wide, in a file the suite points into its own project;
# Shift+Click on the station menu's dive entry (the game's EnceladusMenu.gd) opens its screen. The ship is
# harness/skip_ship.gd, holding nodes of the game's reactor scripts and harness/skip_thruster.gd thrusters. The control
# checks run on the game's own scripts: with the mod loaded, the bases of the extensions.

const GAME_SCENE = "res://Game.tscn"
const STATION_SCENE = "res://enceladus/Enceladus.tscn" # where Game.gd goToEnceladus goes
const SHIP = preload("res://harness/skip_ship.gd")
const THRUSTER = preload("res://harness/skip_thruster.gd")
const PANEL = preload("res://harness/skip_notices.gd")
const NOTICE_SECONDS = 0.5 # how long the stand-in notification panel's notice lasts, in real time
const SALVAGED = "Salvaged stub" # the name of the ship the arm held, in the notice of its salvage
const FISSION = "res://ships/Reactor.gd"
const FUSION = "res://ships/modules/FusionReactor.gd"
const TOLERANCE = 0.001
const SETTINGS_FILE = "res://skip_settings.cfg" # the mod's settings file during the suite, in its own project

# ships/ship-ctrl.gd escapeTheRing: the autopilot's desired velocity on the way out, in world units/s.
const ESCAPE_VELOCITY = Vector2(-5000, 0)
const DIVE_KEY = "ENCELADUS_RETURN_TO_RING" # the dive entry's text (enceladus/EnceladusMenu.tscn)
const CREW_KEY = "ENCELADUS_CREW"

var recorded = [] # what _record was given, in order
var settings = null # the mod's shared settings, with the mod loaded

func _record(what):
	recorded.append(what)

func _recordCutscene(how):
	recorded.append(["cutscene", how])

func run():
	var mod = hasMod("DiveSkipTransit")
	bindGameKeys()
	if mod:
		settings = load("res://DiveSkipTransit/Settings.gd").shared()
		settings.filePath = SETTINGS_FILE
		removeSettingsFile()
		settings.loadFromFile()
	launch(mod)
	var state = null
	for section in ["arrival", "exits", "rescue", "gameOver", "astrogation", "fadeIn"]:
		state = call(section, mod)
		if state is GDScriptFunctionState:
			yield(state, "completed")
	if not mod:
		return
	model()
	for section in ["switchesOff", "keepVelocity", "pacing", "settingsScreen"]:
		state = call(section)
		if state is GDScriptFunctionState:
			yield(state, "completed")
	Engine.time_scale = 1.0
	removeSettingsFile()

# With the mods' zips mounted as resource packs, a Directory opened on res:// sees the packs, read-only: it neither
# finds nor removes the file, which ConfigFile writes to the project folder. Opened on that folder's own path, it does.
func removeSettingsFile():
	var dir = Directory.new()
	if dir.open(ProjectSettings.globalize_path(SETTINGS_FILE.get_base_dir())) == OK and dir.file_exists(SETTINGS_FILE.get_file()):
		dir.remove(SETTINGS_FILE.get_file())

# The game's bindings (its project.godot): cutscene_ff is Space, the left mouse button and buttons 0 and 1; pause is
# Esc and Start; ui_cancel is Esc, B (button 1) and Start. Game.gd _process reads cutscene_ff every frame.
func bindGameKeys():
	var space = InputEventKey.new()
	space.scancode = KEY_SPACE
	var click = InputEventMouseButton.new()
	click.button_index = BUTTON_LEFT
	var bindings = [["cutscene_ff", space], ["cutscene_ff", click], ["pause", escKey()], ["ui_cancel", escKey()]]
	for button in [JOY_BUTTON_0, JOY_BUTTON_1]:
		bindings.append(["cutscene_ff", joyButton(button)])
	bindings += [["pause", joyButton(JOY_START)], ["ui_cancel", joyButton(JOY_BUTTON_1)], ["ui_cancel", joyButton(JOY_START)]]
	for binding in bindings:
		if not InputMap.has_action(binding[0]):
			InputMap.add_action(binding[0])
		if not InputMap.action_has_event(binding[0], binding[1]):
			InputMap.action_add_event(binding[0], binding[1])

func escKey():
	var event = InputEventKey.new()
	event.scancode = KEY_ESCAPE
	return event

func joyButton(index):
	var event = InputEventJoypadButton.new()
	event.button_index = index
	return event

# The game's own script under a chain of extensions: the one at its root. Other mods loaded too extend the same game
# scripts (CombatSimulator the station, GeologyByMass the ship), so the extension's base isn't always the game's.
func rootScript(script):
	while script.get_base_script() != null:
		script = script.get_base_script()
	return script

# A press and release of a gamepad button (JOY_*), then a frame: Input hands parsed events on at the next one.
func tapJoy(index):
	yield(tap(joyButton(index)), "completed")
	yield(get_tree(), "idle_frame")

# A gamepad button pressed, or released, and left so, as Input delivers it (Input.is_joy_button_pressed follows).
func holdJoy(index, pressed):
	yield(get_tree(), "idle_frame")
	var event = joyButton(index)
	event.pressed = pressed
	Input.parse_input_event(event)
	yield(get_tree(), "idle_frame")

# ---- The launch ----

# A station with `script` (the game's Enceladus.gd), given after the node is in the tree: its _ready needs the whole
# station, and without it nothing processes. It gets what _on_DiveTarget_launch uses: the three players, the ring
# scene's path (what Loader.prepare returns) and the ship.
func makeStation(script):
	var station = Node.new()
	station.name = "Enceladus"
	for playerName in ["ExitPlayer", "Autopilot", "AnimationPlayer"]:
		var player = AnimationPlayer.new()
		player.name = playerName
		station.add_child(player)
	station.get_node("ExitPlayer").add_animation("LaunchSequence", Animation.new())
	station.get_node("Autopilot").add_animation("GoToRing", Animation.new())
	add_child(station)
	station.set_script(script)
	station.nodeExitPlayer = station.get_node("ExitPlayer")
	station.nodeAutopilot = station.get_node("Autopilot")
	station.game = GAME_SCENE
	station.ship = SHIP.new()
	station.connect("launch", self, "_record", ["launch"])
	station.ship.connect("instance", self, "_record", ["instance"])
	return station

func freeStation(station):
	station.ship.free()
	station.free()

# Whether a launch from a new station with `script` goes to the ring at once (the station is freed after).
func launchesAtOnce(script) -> bool:
	Loader.calls.clear()
	var station = makeStation(script)
	station._on_DiveTarget_launch()
	var atOnce = Loader.calls.count("go " + GAME_SCENE) == 1 and not station.nodeExitPlayer.is_playing()
	freeStation(station)
	return atOnce

func launch(mod):
	var script = load("res://enceladus/Enceladus.gd")
	var game = rootScript(script) if mod else script
	Loader.calls.clear()
	recorded.clear()
	var control = makeStation(game)
	control._on_DiveTarget_launch()
	check("control: the game alone plays the launch sequence", control.nodeExitPlayer.is_playing() and control.nodeExitPlayer.current_animation == "LaunchSequence")
	check("control: the game alone doesn't go to the ring yet", not ("go " + GAME_SCENE) in Loader.calls, Loader.calls)
	freeStation(control)
	if not mod:
		return
	Loader.calls.clear()
	recorded.clear()
	var station = makeStation(script)
	station._on_DiveTarget_launch()
	check("launch: the game's own launch runs first (the ship's instance signal, the launch signal, the ring scene loading)", recorded == ["instance", "launch"] and Loader.calls.size() > 0 and Loader.calls[0] == "prepare " + GAME_SCENE, [recorded, Loader.calls])
	check("launch: the game goes to the ring scene at once", Loader.calls.count("go " + GAME_SCENE) == 1, Loader.calls)
	check("launch: the launch sequence and the autopilot's sequence are stopped", not station.nodeExitPlayer.is_playing() and not station.nodeAutopilot.is_playing())
	check("launch: the ship still gets the station's power handler, as the game connects it", station.ship.is_connected("shipPowerToggle", station, "shipPower"))
	freeStation(station)

# ---- The ring scene ----

# A node of the game's reactor script at `path`, with the turbine state given.
func reactor(path, consumption, enabled):
	var script = load(path)
	var node = ClassDB.instance(script.get_instance_base_type())
	node.set_script(script)
	node.turbineConsumption = consumption
	node.enabled = enabled
	return node

# A thruster of `ship`, as the game keys its own (ship-ctrl.gd setupShip): `vector` is its push in the ship's frame.
func addThruster(ship, thrusterName, vector, thrust, exhaust, choke = 1.0):
	var node = THRUSTER.new()
	node.name = thrusterName
	node.thrust = thrust
	node.specificImpulse = exhaust
	node.choke = choke
	ship.add_child(node)
	ship.thrusters[thrusterName] = {"node": node, "vector": vector}

# The ship the ring scene gets (CurrentGame.recreatePlayerShip): a running fission reactor, one switched off but still
# at its coldLimit, one switched off and below it, one exploding, and a fusion reactor; each with its own consumption,
# so the sum tells which ones were charged. Four thrusters: ahead, angled, sideways and behind, `strength` scaling the
# thrust. Its transits cost remass and time, which Game.gd charges.
func makeShip(strength = 1.0):
	var ship = SHIP.new()
	var running = reactor(FISSION, 0.25, true)
	var hot = reactor(FISSION, 0.5, false)
	hot.temperature = hot.coldLimit
	var cold = reactor(FISSION, 2.0, false)
	cold.temperature = cold.coldLimit - 1
	var exploding = reactor(FISSION, 4.0, true)
	exploding.exploding = true
	var fusion = reactor(FUSION, 8.0, true)
	ship.reactors = [running, hot, cold, exploding, fusion]
	ship.interlunarRemass = 1000.0
	ship.interlunarTime = 3600.0
	ship.transitRemass = 5000.0
	ship.transitTime = 7200.0
	addThruster(ship, "Main", Vector2(0, -1), 90000.0 * strength, 30.0)
	addThruster(ship, "Angled", Vector2(0.6, -0.8), 20000.0 * strength, 20.0, 0.5)
	addThruster(ship, "Side", Vector2(1, 0), 50000.0 * strength, 10.0)
	addThruster(ship, "Retro", Vector2(0, 1), 70000.0 * strength, 10.0)
	return ship

# The ring scene with a new ship; with `script`, the scene's root gets it instead, keeping the scene's values.
func makeRing(script = null, strength = 1.0):
	CurrentGame.state["time"] = 0.0
	CurrentGame.advanced.clear()
	var ship = makeShip(strength)
	CurrentGame.nextShip = ship
	CurrentGame.playerShip = ship
	var scene = load(GAME_SCENE).instance()
	if script != null:
		var values = {}
		for property in scene.get_property_list():
			if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
				values[property.name] = scene.get(property.name)
		scene.set_script(script)
		for key in values:
			scene.set(key, values[key])
	add_child(scene)
	scene.get_node("AsteroidField").events = ship.events
	return [scene, ship]

func freeRing(ring):
	for r in ring[1].reactors:
		r.free()
	ring[0].queue_free()

func introHidden(scene):
	return not scene.get_node("TitleAnimPlayer/SubtitleLayer/IntroContainer").visible

# The turbines the mod should charge per second: the running and the still-hot fission reactors (makeShip's first two).
func turbinesPerSecond(ship):
	return ship.reactors[0].turbineConsumption + ship.reactors[1].turbineConsumption

func arrival(mod):
	var script = load("res://Game.gd")
	var game = rootScript(script) if mod else null
	var control = makeRing(game)
	var cScene = control[0]
	var cShip = control[1]
	check("control: the game alone spawns the ship for the cutscene", cShip.position == cScene.initialPosition and cShip.linear_velocity == cScene.initialSpeed and cShip.cutscene and cScene.cutscene, [cShip.position, cShip.linear_velocity])
	yield(frames(3), "completed")
	check("control: the game alone keeps the cutscene going", cShip.cutscene and cScene.cutscene)
	check("control: the game alone shows the title card", not introHidden(cScene))
	var cBefore = cShip.reactiveMass
	cShip.emit_signal("setup")
	check("control: the game alone charges the transit only", is_equal_approx(cBefore - cShip.reactiveMass, cShip.interlunarRemass) and is_equal_approx(CurrentGame.state.time, cShip.interlunarTime), [cBefore - cShip.reactiveMass, CurrentGame.state.time])
	freeRing(control)
	yield(frames(1), "completed")
	if not mod:
		return

	var ring = makeRing()
	var scene = ring[0]
	var ship = ring[1]
	check("arrival: the ring scene gets the extension", scene.get_script() == script and script.get_base_script() != null)
	var seconds = scene.totalCutsceneTime
	var braking = Vector2(1, 0) * scene.desiredAcceleration
	var position = scene.initialPosition + scene.initialSpeed * seconds - braking * seconds * seconds / 2
	var velocity = scene.initialSpeed - braking * seconds
	check("arrival: the ship starts where the cutscene's braking leaves it", ship.position.distance_to(position) < TOLERANCE, [ship.position, position])
	check("arrival: the ship starts at the speed the braking leaves it", ship.linear_velocity.distance_to(velocity) < TOLERANCE, [ship.linear_velocity, velocity])
	check("arrival: the title card is at its end, hidden", introHidden(scene))
	yield(frames(3), "completed")
	check("arrival: the game's _process ends the cutscene on its first frame", not ship.cutscene and not scene.cutscene and ship.fastTravelDirection == 0)
	check("arrival: the ship already faces where the game turns it", is_equal_approx(ship.rotation, ship.autopilotDesiredRotation), [ship.rotation, ship.autopilotDesiredRotation])
	check("arrival: the ship has the grace a cutscene's end leaves it, though it was never set up in the cutscene", ship.cutsceneDamagePrevention > 0 and ship.cutsceneDamagePrevention == ship.cutscenePreventDamage, [ship.cutsceneDamagePrevention, ship.cutscenePreventDamage])
	var before = ship.reactiveMass
	var dv = braking.length() * seconds / load("res://DiveSkipTransit/Settings.gd").UNITS_PER_METRE
	var expected = ship.interlunarRemass + ship.getRemassRequiredForDv(dv) + turbinesPerSecond(ship) * seconds
	ship.emit_signal("setup")
	check("arrival: after setup, the transit, the braking and the running or still-hot fission turbines are charged", abs(before - ship.reactiveMass - expected) < TOLERANCE, [before - ship.reactiveMass, expected])
	check("arrival: after setup, the transit's time and the cutscene's are charged", is_equal_approx(CurrentGame.state.time, ship.interlunarTime + seconds), CurrentGame.advanced)
	freeRing(ring)
	yield(frames(1), "completed")

# ---- The exit ----

# The method keys of the scene's title card `animName`, in time order: [time, method].
func cardKeys(scene, animName = "exit") -> Array:
	var card = scene.get_node("TitleAnimPlayer").get_animation(animName)
	var keys = []
	for track in card.get_track_count():
		if card.track_get_type(track) == Animation.TYPE_METHOD:
			for key in card.track_get_key_count(track):
				keys.append([card.track_get_key_time(track, key), card.method_track_get_name(track, key)])
	keys.sort_custom(self, "_earlier")
	return keys

# Whether the scene's title card shows its last frame, black.
func cardBlack(scene) -> bool:
	return is_equal_approx(scene.get_node("TitleAnimPlayer/SubtitleLayer/IntroContainer/CoverOfDark").color.a, 1.0)

func _earlier(a, b):
	return a[0] < b[0]

# What the exit should leave, worked out here from the game's formulas: the full-throttle push and flow of the
# thrusters along the ship's forward axis, each fired at its alignment (ship-ctrl.gd fireVector) with a push of
# realThrust * cf and a flow of cf * realThrust * power / (specificImpulse * 10) kg/s (sfx/thruster.gd); the rocket
# equation at push / flow (a push of 1 is 1 t speeding up 1 world unit/s every second: 100 N) up to the change of speed
# still needed; the turbines; and the transit at its key. [the remass at the transit, the remass at the end, the burn's
# remass, the remass full throttle would burn over the whole cutscene].
func expectedExit(ship, keys) -> Array:
	var push = 0.0
	var flow = 0.0
	for thrusterName in ship.thrusters:
		var t = ship.thrusters[thrusterName]
		var alignment = t.vector.normalized().dot(Vector2(0, -1))
		if alignment > 0:
			var power = min(1.0, alignment)
			var thrust = t.node.thrust * t.node.choke
			push += thrust * power * alignment
			flow += thrust * power / (t.node.specificImpulse * 10)
	var exhaust = push * 100.0 / flow
	var mass0 = ship.currentMass * 1000 + ship.cargoMass
	var remass0 = ship.reactiveMass
	var remass = remass0
	var dv = (ship.autopilotDesiredVelocity - ship.linear_velocity).length() / 10.0
	var burned = 0.0
	var elapsed = 0.0
	var atTransit = null
	for key in keys:
		var gap = key[0] - elapsed
		if gap > 0:
			var mass = mass0 - (remass0 - remass)
			var reach = INF
			if flow * gap < mass:
				reach = exhaust * log(mass / (mass - flow * gap))
			var step = min(dv, reach)
			dv -= step
			var burn = min(remass, mass * (1 - exp(- step / exhaust)))
			burned += burn
			remass -= burn
			remass -= min(remass, turbinesPerSecond(ship) * gap)
		elapsed = max(elapsed, key[0])
		if key[1] == "interlunarToEnceladus":
			atTransit = remass
			remass -= min(remass, ship.transitRemass)
	return [atTransit, remass, burned, flow * elapsed]

# A ring two frames in, its ship set up, then leaving as escapeTheRing leaves (the escape velocity, the cutscene) from
# `velocity`: [scene, ship, the remass and in-game time just before, whether the arrival cutscene was over].
func leave(script, strength, velocity):
	var ring = makeRing(script, strength)
	yield(frames(2), "completed")
	ring[1].emit_signal("setup")
	yield(frames(1), "completed")
	var ship = ring[1]
	var arrived = not ship.cutscene and not ring[0].cutscene
	ship.linear_velocity = velocity
	ship.autopilotDesiredVelocity = ESCAPE_VELOCITY
	ship.cutscene = true
	ship.events.clear()
	Loader.calls.clear()
	CurrentGame.saves = 0
	return ring + [ship.reactiveMass, CurrentGame.state.time, arrived]

func exits(mod):
	var script = load("res://Game.gd")
	var game = rootScript(script) if mod else null
	var state = leave(game, 1.0, Vector2(0, 0))
	var control = yield(state, "completed")
	var cShip = control[1]
	cShip.emit_signal("exitingRing")
	check("control: the game alone plays the exit cutscene", control[0].get_node("TitleAnimPlayer").current_animation == "exit")
	check("control: the game alone charges nothing yet and stays in the ring", cShip.events.empty() and Loader.calls.empty() and CurrentGame.saves == 0 and is_equal_approx(cShip.reactiveMass, control[2]), [cShip.events, Loader.calls, CurrentGame.saves])
	freeRing(control)
	yield(frames(1), "completed")
	if not mod:
		return
	# Diving back: from a full stop, on a ship that reaches the escape speed within the cutscene. Overspeed: heading into
	# the rings, on a ship too weak to turn round in time, which burns throughout.
	for case in [["dive back", 1.0, Vector2(0, 0), true], ["overspeed", 0.1, Vector2(2500, 0), false]]:
		state = leave(null, case[1], case[2])
		var ring = yield(state, "completed")
		var scene = ring[0]
		var ship = ring[1]
		var keys = cardKeys(scene)
		var last = keys[keys.size() - 1][0]
		var expected = expectedExit(ship, keys)
		ship.emit_signal("exitingRing")
		var transit = []
		for e in ship.events:
			if e is Array and e[0] == "transit":
				transit = e
		check("exit, %s: the cutscene's calls run at once, in order: the transit, the asteroids, the station" % case[0], ship.events.size() == 2 and transit.size() == 3 and ship.events[1] == "despawnAllAsteroids" and Loader.calls.count("go " + STATION_SCENE) == 1 and CurrentGame.saves == 1, [ship.events, Loader.calls, CurrentGame.saves])
		if transit.size() == 3:
			check("exit, %s: the transit is charged from what the departure's first stretch leaves" % case[0], abs(transit[1] - expected[0]) < TOLERANCE, [transit[1], expected[0]])
		check("exit, %s: the departure, the turbines and the transit are charged" % case[0], abs(ship.reactiveMass - expected[1]) < TOLERANCE, [ship.reactiveMass, expected[1]])
		check("exit, %s: %s" % [case[0], "the burn stops at the escape speed, short of full throttle all along" if case[3] else "the burn lasts the whole cutscene"], (expected[2] < expected[3] - 1.0) == case[3], [expected[2], expected[3]])
		check("exit, %s: the cutscene's in-game time and the transit's are charged" % case[0], is_equal_approx(CurrentGame.state.time, ring[3] + last + ship.transitTime), [CurrentGame.state.time - ring[3]])
		check("exit, %s: the title card is at its last frame, black" % case[0], cardBlack(scene))
		freeRing(ring)
		yield(frames(1), "completed")
	state = carriedExits(script, game)
	if state is GDScriptFunctionState:
		yield(state, "completed")

# The game's notification panel, a stand-in (harness/skip_notices.gd) at the path the mod reads it from: Code.gd
# _DST_NOTICES in the ring scene (as BulletTimer.tscn holds it), Station.gd _DST_STATION_NOTICES at the station.
func addPanel(scene, path: String, seconds = NOTICE_SECONDS):
	var parts = path.split("/")
	var parent = scene
	for i in parts.size() - 1:
		var node = parent.get_node_or_null(parts[i])
		if node == null:
			node = Node.new()
			node.name = parts[i]
			parent.add_child(node)
		parent = node
	var panel = PANEL.new(seconds)
	panel.name = parts[parts.size() - 1]
	parent.add_child(panel)
	return panel

# A notice the game signals and the ring's panel shows: by default the salvage of the ship the arm holds, which
# ships/ship-ctrl.gd escapeTheRing signals (CurrentGame.addShip: newShip) just before the way out.
func signalNotice(panel, signalName = "newShip", args = [SALVAGED]):
	CurrentGame.callv("emit_signal", [signalName] + args)
	panel.notify()

# Waits until the stand-in panel's notice is over (at most `limit` frames), then a few frames for the mod to see it.
func noticeOver(panel, limit = 600):
	while limit > 0 and panel.animation.is_playing():
		yield(get_tree(), "idle_frame")
		limit -= 1
	yield(frames(3), "completed")

func wentTo(scene) -> int:
	return Loader.calls.count("go " + scene)

# What the ring scene handed to the station's panel (the mod's shared settings, carriedNotices).
func carried() -> Array:
	return settings.carriedNotices

# The way to the station while the notification panel shows a notice the game signalled: the station at once, the
# notice handed to the station's panel, the ring's hidden and stopped, the charges as without it. A notice the panel
# showed in full isn't handed on; every notice of the mod's list is, in order, with its handler and arguments. The game
# alone hands nothing on.
func carriedExits(script, game):
	var path = script.get_script_constant_map()["_DST_NOTICES"]
	settings.carriedNotices = []
	var state = leave(game, 1.0, Vector2(0, 0))
	var control = yield(state, "completed")
	signalNotice(addPanel(control[0], path))
	control[0].goToEnceladus()
	check("control: the game alone goes to the station handing nothing on, even while the notification panel shows a notice", wentTo(STATION_SCENE) == 1 and carried().empty(), [Loader.calls, carried()])
	freeRing(control)
	yield(frames(1), "completed")

	state = leave(null, 1.0, Vector2(0, 0))
	var ring = yield(state, "completed")
	var scene = ring[0]
	var ship = ring[1]
	var keys = cardKeys(scene)
	var expected = expectedExit(ship, keys)
	var panel = addPanel(scene, path)
	signalNotice(panel)
	ship.emit_signal("exitingRing")
	check("exit with a notice showing: the cutscene's calls run, and the station at once, once, saved once", ship.events.size() == 2 and ship.events[1] == "despawnAllAsteroids" and wentTo(STATION_SCENE) == 1 and CurrentGame.saves == 1, [ship.events, Loader.calls, CurrentGame.saves])
	check("exit with a notice showing: the notice goes to the station's panel, its handler and what the game signalled", carried() == [["_newShip", [SALVAGED]]], carried())
	check("exit with a notice showing: the ring's panel is hidden and stopped", not panel.visible and not panel.animation.is_playing())
	var time = ring[3] + keys[keys.size() - 1][0] + ship.transitTime
	check("exit with a notice showing: the departure, the turbines, the transit and the time are charged as without it", abs(ship.reactiveMass - expected[1]) < TOLERANCE and is_equal_approx(CurrentGame.state.time, time), [ship.reactiveMass, expected[1], CurrentGame.state.time - time])
	freeRing(ring)
	yield(frames(1), "completed")

	settings.carriedNotices = []
	state = leave(null, 1.0, Vector2(0, 0))
	ring = yield(state, "completed")
	panel = addPanel(ring[0], path)
	signalNotice(panel)
	yield(noticeOver(panel), "completed")
	ring[1].emit_signal("exitingRing")
	check("exit after a notice shown in full: the station at once, nothing handed on", wentTo(STATION_SCENE) == 1 and carried().empty() and panel.visible, [Loader.calls, carried()])
	freeRing(ring)
	yield(frames(1), "completed")

	settings.carriedNotices = []
	state = leave(null, 1.0, Vector2(0, 0))
	ring = yield(state, "completed")
	panel = addPanel(ring[0], path)
	panel.notify()
	var signalled = []
	for notice in load("res://DiveSkipTransit/Settings.gd").NOTICES:
		var source = get_node("/root/" + notice[0])
		var args = []
		for info in source.get_signal_list():
			if info.name == notice[1]:
				for i in info.args.size():
					args.append("%s %d" % [notice[1], i])
		source.callv("emit_signal", [notice[1]] + args)
		signalled.append([notice[2], args])
	ring[1].emit_signal("exitingRing")
	check("exit with every kind of notice showing: each goes to the station's panel, in the order signalled, its handler and the signal's arguments", carried() == signalled, carried())
	freeRing(ring)
	yield(frames(1), "completed")
	settings.carriedNotices = []

# ---- The rescue ----

# A ring whose arrival is over and its ship set up, then out of remass: one frame short of the game's rescue (Game.gd
# _process plays "helpless" once the ship has been helpless for longer than helplessTimeLimit). The game's own
# arrival is ended early too, so the control ring gets there.
func strand(script):
	var ring = makeRing(script)
	ring[0].eclapsedTime = ring[0].totalCutsceneTime
	yield(frames(2), "completed")
	ring[1].emit_signal("setup")
	yield(frames(1), "completed")
	ring[1].events.clear()
	Loader.calls.clear()
	CurrentGame.saves = 0
	CurrentGame.advanced.clear()
	Shipyard.created.clear()
	ring[1].helpless = true
	ring[0].helplessTime = ring[0].helplessTimeLimit
	return ring

func rescue(mod):
	var script = load("res://Game.gd")
	var game = rootScript(script) if mod else null
	var state = strand(game)
	var control = yield(state, "completed")
	yield(frames(3), "completed")
	check("control: the game alone plays the rescue cutscene", control[0].get_node("TitleAnimPlayer").current_animation == "helpless" and control[1].cutscene)
	check("control: the game alone calls no rescue ship yet and stays in the ring", Shipyard.created.empty() and Loader.calls.empty(), [Shipyard.created, Loader.calls])
	freeRing(control)
	yield(frames(1), "completed")
	if not mod:
		return
	state = strand(null)
	var ring = yield(state, "completed")
	yield(frames(3), "completed")
	var keys = cardKeys(ring[0], "helpless")
	var first = keys[0][0]
	var last = keys[keys.size() - 1][0]
	check("rescue: the game sets it up as it does (the cutscene on, the reactor off, the cargo claimed)", ring[1].cutscene and not ring[1].reactors[0].enabled and ring[1].events.has("claimCargo"), ring[1].events)
	check("rescue: the rescue ship is called and the game goes to the station at once", Shipyard.created == [["MADCERF", "helper"]] and ring[1].events.has("spawnByBlueprint") and Loader.calls.count("go " + STATION_SCENE) == 1 and CurrentGame.saves == 1, [Shipyard.created, ring[1].events, Loader.calls])
	var advanced = CurrentGame.advanced
	check("rescue: its in-game time is charged stretch by stretch, around the game's stranded time", advanced.size() == 3 and is_equal_approx(advanced[0], first) and is_equal_approx(advanced[2], last - first) and advanced[1] >= 0 and advanced[1] <= ring[0].strandedTIme, advanced)
	check("rescue: the title card is at its last frame, black", cardBlack(ring[0]))
	freeRing(ring)
	yield(frames(1), "completed")
	settings.carriedNotices = []
	state = strand(null)
	ring = yield(state, "completed")
	signalNotice(addPanel(ring[0], script.get_script_constant_map()["_DST_NOTICES"]), "transit")
	yield(frames(3), "completed")
	check("rescue with a notice showing: the rescue ship called and the station at once, the notice handed to the station's panel", Shipyard.created == [["MADCERF", "helper"]] and wentTo(STATION_SCENE) == 1 and CurrentGame.saves == 1 and carried() == [["_transit", [SALVAGED]]], [Shipyard.created, Loader.calls, carried()])
	freeRing(ring)
	yield(frames(1), "completed")
	settings.carriedNotices = []
	settings.setValue("skipRescue", false)
	state = strand(null)
	ring = yield(state, "completed")
	yield(frames(3), "completed")
	check("rescue switch off: the rescue cutscene plays and nothing is called yet", ring[0].get_node("TitleAnimPlayer").current_animation == "helpless" and Shipyard.created.empty() and Loader.calls.empty())
	freeRing(ring)
	yield(frames(1), "completed")
	settings.setValue("skipRescue", true)

# ---- The game over ----

# Where Game.gd gameOverScreen goes: its `title` (Loader.prepare returns the path).
const TITLE_SCENE = "res://TitleScreen.tscn"

# A ring two frames in, its game over just signalled (CurrentGame.gameOver, as a meltdown signals it). With `notices`
# (the mod's _DST_NOTICES), the notification panel shows a notice the game signalled just before, as the ship lost.
func meltDown(script, notices = ""):
	var ring = makeRing(script)
	yield(frames(2), "completed")
	Loader.calls.clear()
	if notices != "":
		signalNotice(addPanel(ring[0], notices), "lostShip")
	CurrentGame.emit_signal("gameOver")
	return ring

func gameOver(mod):
	var script = load("res://Game.gd")
	var game = rootScript(script) if mod else null
	var state = meltDown(game)
	var control = yield(state, "completed")
	check("control: the game alone plays the game over cutscene and stays in the ring", control[0].get_node("TitleAnimPlayer").current_animation == "gameover" and not ("go " + TITLE_SCENE) in Loader.calls, Loader.calls)
	freeRing(control)
	yield(frames(1), "completed")
	if not mod:
		return
	state = meltDown(null)
	var ring = yield(state, "completed")
	check("game over: the title screen at once", Loader.calls.count("go " + TITLE_SCENE) == 1 and cardBlack(ring[0]), Loader.calls)
	CurrentGame.emit_signal("gameOver")
	check("game over: a second game over changes nothing", Loader.calls.count("go " + TITLE_SCENE) == 1, Loader.calls)
	freeRing(ring)
	yield(frames(1), "completed")
	settings.carriedNotices = []
	state = meltDown(null, script.get_script_constant_map()["_DST_NOTICES"])
	ring = yield(state, "completed")
	check("game over with a notice showing: the title screen at once, which has no panel, so nothing is handed on", wentTo(TITLE_SCENE) == 1 and carried().empty(), [Loader.calls, carried()])
	freeRing(ring)
	yield(frames(1), "completed")
	settings.setValue("skipGameOver", false)
	state = meltDown(null)
	ring = yield(state, "completed")
	check("game over switch off: the cutscene plays", ring[0].get_node("TitleAnimPlayer").current_animation == "gameover" and not ("go " + TITLE_SCENE) in Loader.calls, Loader.calls)
	freeRing(ring)
	yield(frames(1), "completed")
	settings.setValue("skipGameOver", true)

# ---- Astrogation ----

# A ship of `script` (the game's ships/ship-ctrl.gd: with the mod loaded, the extension), given once it is in the tree,
# so neither its _ready nor its processing runs, and static, so physics leaves it alone. It holds what fastTravelTo and
# the charges read: a running fission reactor, one thruster ahead, its mass, remass and speed. A body beside it shows
# space folding. [the field, the ship, the body].
func makeAstrogator(script, player = true):
	CurrentGame.globalOffset = Vector2(0, 0)
	CurrentGame.state["time"] = 0.0
	CurrentGame.advanced.clear()
	var field = Node2D.new()
	add_child(field)
	var ship = RigidBody2D.new()
	ship.mode = RigidBody2D.MODE_STATIC
	ship.gravity_scale = 0
	ship.position = Vector2(1000, 2000)
	field.add_child(ship)
	var body = RigidBody2D.new()
	body.mode = RigidBody2D.MODE_STATIC
	body.position = Vector2(3000, -500)
	field.add_child(body)
	ship.set_script(script)
	ship.playerControlled = player
	ship.reactors = [reactor(FISSION, 0.25, true)]
	var thruster = THRUSTER.new()
	thruster.thrust = 90000.0
	thruster.specificImpulse = 30.0
	ship.add_child(thruster)
	ship.thrusters = {"Main": {"node": thruster, "vector": Vector2(0, -1)}}
	ship.currentMass = 150.0
	ship.reactiveMass = 40000.0
	ship.linear_velocity = Vector2(300, 100)
	ship.connect("fastTraveling", self, "_record", ["fastTraveling"])
	ship.connect("cutscene", self, "_recordCutscene")
	return [field, ship, body]

func freeAstrogator(a):
	for r in a[1].reactors:
		r.free()
	a[0].queue_free()

# A plotted course, as the Astrogator tab makes it (Game.gd initiateFastTravel): a destination in the ring.
func course():
	return {"name": "SKIP_TEST_DESTINATION", "vector": Vector2(150000, 80000), "init": Vector2(0, 0)}

func astrogation(mod):
	var shipScript = load("res://ships/ship-ctrl.gd")
	var game = rootScript(shipScript) if mod else shipScript
	var control = makeAstrogator(game)
	recorded.clear()
	var waiting = control[1].fastTravelTo(course())
	check("control: the game's astrogation waits (fastTravelTo yields) and hasn't jumped yet", waiting is GDScriptFunctionState and CurrentGame.globalOffset == Vector2(0, 0) and recorded.has("fastTraveling"), recorded)
	yield(frames(2), "completed")
	freeAstrogator(control)
	yield(frames(1), "completed")
	if not mod:
		return

	var a = makeAstrogator(shipScript)
	var ship = a[1]
	var target = course()
	var start = CurrentGame.globalCoords(ship.global_position)
	var dvec = CurrentGame.getInRingVectorTowards(target.vector, start)
	var velocity = dvec.normalized() * ship.astrogationVelocity
	# The extension's constants, from the installed script (it took over ship-ctrl.gd's path) and the ones under it: a
	# script's constant map holds only its own, and another mod's extension of ship-ctrl.gd can sit on top.
	var consts = {}
	var holder = shipScript
	while holder != null:
		var own = holder.get_script_constant_map()
		for key in own:
			if not consts.has(key):
				consts[key] = own[key]
		holder = holder.get_base_script()
	var waits = consts._DST_ASTROGATION_BEFORE_JUMP + consts._DST_ASTROGATION_AFTER_JUMP
	var arrival = target.vector - velocity.normalized() * min(ship.astrogationMinDistance, velocity.length() * 10) + velocity * consts._DST_ASTROGATION_AFTER_JUMP
	var remass = ship.reactiveMass
	var expected = ship.getRemassRequiredForDv((velocity - ship.linear_velocity).length() / 10.0) + ship.reactors[0].turbineConsumption * waits
	var bodyBefore = a[2].position
	recorded.clear()
	var result = ship.fastTravelTo(target)
	check("astrogation: the trip is made at once (fastTravelTo doesn't yield)", not result is GDScriptFunctionState)
	check("astrogation: the ship lands where the game's would when the cutscene ends", CurrentGame.globalCoords(ship.global_position).distance_to(arrival) < TOLERANCE, [CurrentGame.globalCoords(ship.global_position), arrival])
	check("astrogation: space folds as the game folds it: the world moves, not the ship", a[2].position.distance_to(bodyBefore - (arrival - start)) < TOLERANCE and ship.position == Vector2(1000, 2000), [a[2].position, bodyBefore - (arrival - start)])
	check("astrogation: the game's end state (travel velocity, the autopilot stopped, the course done)", ship.linear_velocity.distance_to(velocity) < TOLERANCE and ship.autopilotDesiredVelocity == Vector2(0, 0) and ship.fastTravelDirection == -1 and ship.trajectoryTarget == null and ship.trajectoryProgress == null)
	check("astrogation: fastTraveling is signalled, and the cutscene flag never is", recorded == ["fastTraveling"], recorded)
	check("astrogation: the ship has the grace the cutscene's end would leave it", ship.cutsceneDamagePrevention > 0 and ship.cutsceneDamagePrevention == ship.cutscenePreventDamage, [ship.cutsceneDamagePrevention, ship.cutscenePreventDamage])
	check("astrogation: the travel time and the waits are charged", is_equal_approx(CurrentGame.state.time, dvec.length() / ship.astrogationVelocity + waits), CurrentGame.advanced)
	check("astrogation: the turbine over the waits and the speed change are charged", abs(remass - ship.reactiveMass - expected) < TOLERANCE, [remass - ship.reactiveMass, expected])
	freeAstrogator(a)
	yield(frames(1), "completed")

	a = makeAstrogator(shipScript, false)
	recorded.clear()
	check("astrogation: another ship's is the game's", a[1].fastTravelTo(course()) is GDScriptFunctionState)
	yield(frames(2), "completed")
	freeAstrogator(a)
	yield(frames(1), "completed")

	var ring = makeRing()
	yield(frames(2), "completed")
	ring[1].emit_signal("fastTraveling")
	check("astrogation: the ring's title card is jumped to its end", introHidden(ring[0]))
	freeRing(ring)
	yield(frames(1), "completed")

	settings.setValue("skipAstrogation", false)
	a = makeAstrogator(shipScript)
	check("astrogation switch off: the game's trip, with its waits", a[1].fastTravelTo(course()) is GDScriptFunctionState and CurrentGame.globalOffset == Vector2(0, 0))
	yield(frames(2), "completed")
	freeAstrogator(a)
	yield(frames(1), "completed")
	ring = makeRing()
	yield(frames(2), "completed")
	ring[1].emit_signal("fastTraveling")
	yield(frames(1), "completed")
	check("astrogation switch off: the ring's title card plays", not introHidden(ring[0]) and ring[0].get_node("TitleAnimPlayer").current_animation == "fasttravel")
	freeRing(ring)
	yield(frames(1), "completed")
	settings.setValue("skipAstrogation", true)

# ---- The station's fade-in ----

# A station with `script` (the game's Enceladus.gd), given once in the tree: the menu where Enceladus.tscn nests it
# (the game's EnceladusMenu.gd, its entries disabled as the scene has them), and the AnimationPlayer playing the game's
# "FadeInCRT", without the tracks whose nodes this station doesn't have.
func fadeInStation(script):
	var station = Node.new()
	station.name = "Enceladus"
	var parent = station
	for nodeName in ["EnceladusMenu", "MenuContainer", "MarginContainer", "HBoxContainer"]:
		var node = Control.new()
		node.name = nodeName
		parent.add_child(node)
		parent = node
	var menu = VBoxContainer.new()
	menu.name = "Options"
	menu.set_script(load("res://enceladus/EnceladusMenu.gd"))
	for entry in ["RingDive", "Logs"]:
		var button = Button.new()
		button.name = entry
		button.disabled = true
		menu.add_child(button)
	parent.add_child(menu)
	var player = AnimationPlayer.new()
	player.name = "AnimationPlayer"
	station.add_child(player)
	var fade = load("res://harness/station_fadein.tres").duplicate()
	for track in range(fade.get_track_count() - 1, -1, -1):
		if station.get_node_or_null(NodePath(String(fade.track_get_path(track)).split(":")[0])) == null:
			fade.remove_track(track)
	player.add_animation("FadeInCRT", fade)
	add_child(station)
	player.play("FadeInCRT")
	station.set_script(script)
	return station

func menuDisabled(station) -> bool:
	var menu = station.get_node("EnceladusMenu/MenuContainer/MarginContainer/HBoxContainer/Options")
	return menu.get_node("RingDive").disabled and menu.get_node("Logs").disabled

func fadeIn(mod):
	var script = load("res://enceladus/Enceladus.gd")
	var game = rootScript(script) if mod else script
	var control = fadeInStation(game)
	yield(frames(2), "completed")
	check("control: the game alone keeps the station's menu disabled while it fades in", menuDisabled(control) and control.get_node("AnimationPlayer").current_animation == "FadeInCRT")
	control.queue_free()
	yield(frames(1), "completed")
	if not mod:
		return
	# The extension's _ready, as the engine calls it after the base's (which needs the whole station). A call reaches only
	# the top of the script chain: with CombatSimulator loaded after this mod (not the game's order, which goes by path),
	# its extension of the station is on top, and this mod's _ready can't be called on its own.
	var stationMods = []
	for name in mods:
		if name in ["DiveSkipTransit", "CombatSimulator"]:
			stationMods.append(name)
	if stationMods.back() != "DiveSkipTransit":
		note("fade-in: not checked with %s's station extension above this mod's (load it first, as the game does)" % stationMods.back())
		return
	var station = fadeInStation(script)
	station._ready()
	var player = station.get_node("AnimationPlayer")
	check("fade-in: the menu is usable at once", not station.get_node("EnceladusMenu/MenuContainer/MarginContainer/HBoxContainer/Options/RingDive").disabled and not station.get_node("EnceladusMenu/MenuContainer/MarginContainer/HBoxContainer/Options/Logs").disabled)
	check("fade-in: the fade-in is at its last frame", is_equal_approx(player.current_animation_position, player.current_animation_length))
	station.queue_free()
	yield(frames(1), "completed")
	settings.setValue("skipStationFadeIn", false)
	station = fadeInStation(script)
	station._ready()
	yield(frames(1), "completed")
	check("fade-in switch off: the menu stays disabled while it fades in", menuDisabled(station))
	station.queue_free()
	yield(frames(1), "completed")
	settings.setValue("skipStationFadeIn", true)

	# The notices the ring scene handed on (Code.gd goToEnceladus), shown by the station's panel through its own handlers.
	var path = script.get_script_constant_map()["_DST_STATION_NOTICES"]
	var notices = [["_newShip", [SALVAGED]], ["_levelUp", ["crew", "type", "from", "to"]], ["_transit", [SALVAGED]]]
	for skipped in [true, false]:
		settings.setValue("skipStationFadeIn", skipped)
		settings.carriedNotices = notices.duplicate(true)
		station = fadeInStation(script)
		var panel = addPanel(station, path)
		station._ready()
		check("station%s: the notices handed on from the ring go to its panel's handlers, in order, and only once" % ("" if skipped else ", fade-in switch off"), panel.calls == notices and settings.carriedNotices.empty(), panel.calls)
		station.queue_free()
		yield(frames(1), "completed")
	settings.setValue("skipStationFadeIn", true)
	station = fadeInStation(script)
	var idle = addPanel(station, path)
	station._ready()
	check("station: with nothing handed on, its panel gets nothing", idle.calls.empty(), idle.calls)
	station.queue_free()
	yield(frames(1), "completed")

# ---- The settings ----

func model():
	var script = load("res://DiveSkipTransit/Settings.gd")
	var keys = script.SETTINGS.keys()
	var defaults = true
	for key in keys:
		defaults = defaults and settings.getValue(key) == script.SETTINGS[key].default
	var transit = []
	for key in keys:
		if script.SETTINGS[key].group == "transit":
			transit.append(key)
	check("settings: every setting starts at its default, in a dive's order, the transit's in a group of their own", defaults and keys == ["skipTransit", "transitSpeed", "skipLaunch", "skipAstrogation", "keepVelocity", "skipRescue", "skipGameOver", "skipStationFadeIn"] and transit == ["skipTransit", "transitSpeed"], [keys, transit])
	recorded.clear()
	settings.connect("settingsChanged", self, "_record", ["changed"])
	settings.setValue("skipLaunch", not script.SETTINGS.skipLaunch.default)
	settings.setValue("skipLaunch", not script.SETTINGS.skipLaunch.default)
	check("settings: a change is stored and signalled once", settings.getValue("skipLaunch") != script.SETTINGS.skipLaunch.default and recorded == ["changed"], recorded)
	var file = ConfigFile.new()
	var loaded = file.load(SETTINGS_FILE) == OK
	var id = settings.modId()
	check("settings: written at once, in a section named by the mod's id, with the format and mod versions", loaded and file.get_value(id, "skipLaunch", null) == settings.getValue("skipLaunch") and file.get_value(id, "formatVersion", null) == script.FORMAT_VERSION and file.get_value(id, "modVersion", null) == settings.modVersion(), [loaded, id])
	var other = script.new()
	other.filePath = SETTINGS_FILE
	other.loadFromFile()
	check("settings: a new instance reads them back from the file", other.getValue("skipLaunch") == settings.getValue("skipLaunch"))
	settings.setValue("skipLaunch", "off")
	check("settings: a value that isn't a switch's gives the default", settings.getValue("skipLaunch") == script.SETTINGS.skipLaunch.default)
	var speed = script.SETTINGS.transitSpeed
	var between = speed.min + speed.step * 2.3
	settings.setValue("transitSpeed", between)
	var snapped = settings.getValue("transitSpeed") == clamp(stepify(between, speed.step), speed.min, speed.max)
	settings.setValue("transitSpeed", speed.max + speed.step * 3)
	var high = settings.getValue("transitSpeed") == speed.max
	settings.setValue("transitSpeed", speed.min - speed.step * 3)
	var low = settings.getValue("transitSpeed") == speed.min
	settings.setValue("transitSpeed", speed.max)
	settings.setValue("transitSpeed", "fast")
	check("settings: the speed is snapped to its step and kept in its range, and anything not a number gives the default", snapped and high and low and settings.getValue("transitSpeed") == speed.default)
	file.set_value(id, "skipLaunch", 7)
	file.set_value(id, "skipAstrogation", false)
	file.save(SETTINGS_FILE)
	other.loadFromFile()
	check("settings: a hand-edited file loads its switches and keeps the default for anything else", other.getValue("skipLaunch") == script.SETTINGS.skipLaunch.default and other.getValue("skipAstrogation") == false)
	# A file of format 2: a switch each for the arrival and the exit.
	var migrated = []
	for old in [[true, true], [true, false], [false, true]]:
		var older = ConfigFile.new()
		older.set_value(id, "formatVersion", 2)
		older.set_value(id, "skipArrival", old[0])
		older.set_value(id, "skipExit", old[1])
		older.save(SETTINGS_FILE)
		other.loadFromFile()
		migrated.append(other.getValue("skipTransit"))
	check("settings: a format-2 file's arrival and exit switches become the transit's, skipped only if both were", migrated == [true, false, false], migrated)
	settings.disconnect("settingsChanged", self, "_record")
	removeSettingsFile()
	settings.loadFromFile()

# Each switch off: that sequence plays as in the game, while the others are still skipped.
func switchesOff():
	settings.setValue("skipLaunch", false)
	check("launch switch off: the launch sequence plays", not launchesAtOnce(load("res://enceladus/Enceladus.gd")))
	settings.setValue("skipLaunch", true)

	# The transit switch off, at the speed's default: both ways play as in the game.
	settings.setValue("skipTransit", false)
	check("transit switch off: the launch is still cut", launchesAtOnce(load("res://enceladus/Enceladus.gd")))
	var ring = makeRing()
	check("transit switch off: the ship is spawned for the arrival cutscene", ring[1].position == ring[0].initialPosition and ring[1].cutscene)
	yield(frames(3), "completed")
	check("transit switch off: the arrival goes on under the title card, at the game's speed", ring[1].cutscene and not introHidden(ring[0]) and Engine.time_scale == 1.0)
	var before = ring[1].reactiveMass
	ring[1].emit_signal("setup")
	check("transit switch off: only the transit to the rings is charged", is_equal_approx(before - ring[1].reactiveMass, ring[1].interlunarRemass))
	ring[0].eclapsedTime = ring[0].totalCutsceneTime
	yield(frames(2), "completed")
	ring[1].autopilotDesiredVelocity = ESCAPE_VELOCITY
	ring[1].cutscene = true
	ring[1].events.clear()
	Loader.calls.clear()
	before = ring[1].reactiveMass
	ring[1].emit_signal("exitingRing")
	check("transit switch off: the exit cutscene plays and nothing is charged yet", ring[0].get_node("TitleAnimPlayer").current_animation == "exit" and ring[1].events.empty() and Loader.calls.empty() and is_equal_approx(ring[1].reactiveMass, before))
	freeRing(ring)
	yield(frames(1), "completed")
	settings.setValue("skipTransit", true)

# ---- The arrival velocity kept ----

# The switch on: there is no arrival, the ship is the player's as Game.gd _respawn_ship spawns it, at the velocity and
# heading it comes in with, and the autopilot and the EIAA-1337's AI (aiImperativeDirection) hold both, with the grace a
# cutscene's end leaves it; with the transit skipped, and with it played at the most speed, whose pacing then never
# starts. Astrogation, skipped or played, ends with both holding the velocity the ship arrives with, where the switch
# off has them brake it.
func keepVelocity():
	var spec = load("res://DiveSkipTransit/Settings.gd").SETTINGS.transitSpeed
	var base = Engine.iterations_per_second
	settings.setValue("keepVelocity", true)
	for skipped in [true, false]:
		settings.setValue("skipTransit", skipped)
		settings.setValue("transitSpeed", spec.max)
		var how = "transit skipped" if skipped else "transit played at the most speed"
		var ring = makeRing()
		var scene = ring[0]
		var ship = ring[1]
		var forward = Vector2(0, -1).rotated(ship.rotation)
		check("keep velocity (%s): no arrival, the ship the player's where the game spawns it, at its velocity, tail first" % how, ship.position == scene.initialPosition and ship.linear_velocity == scene.initialSpeed and forward.dot(ship.linear_velocity.normalized()) < -0.999 and not ship.cutscene and not scene.cutscene and ship.fastTravelDirection == 0, [ship.position, ship.linear_velocity, ship.rotation, ship.cutscene, scene.cutscene])
		check("keep velocity (%s): the autopilot and its AI hold that velocity and heading" % how, ship.autopilot and ship.autopilotDesiredVelocity == scene.initialSpeed and ship.aiImperativeDirection == scene.initialSpeed and is_equal_approx(ship.autopilotDesiredRotation, ship.rotation), [ship.autopilotDesiredVelocity, ship.aiImperativeDirection, ship.autopilotDesiredRotation])
		check("keep velocity (%s): the title card is at its end, hidden" % how, introHidden(scene))
		check("keep velocity (%s): the ship has the grace a cutscene's end leaves it" % how, ship.cutsceneDamagePrevention > 0 and ship.cutsceneDamagePrevention == ship.cutscenePreventDamage, [ship.cutsceneDamagePrevention, ship.cutscenePreventDamage])
		yield(frames(3), "completed")
		check("keep velocity (%s): the game's _process brakes and turns nothing, in normal time with the game's rate and sound" % how, ship.autopilotDesiredVelocity == scene.initialSpeed and is_equal_approx(ship.autopilotDesiredRotation, ship.rotation) and CurrentGame.targetTimeScale == 1.0 and Engine.time_scale == 1.0 and Engine.iterations_per_second == base and not muted(), [ship.autopilotDesiredVelocity, ship.autopilotDesiredRotation, Engine.time_scale, Engine.iterations_per_second])
		var before = ship.reactiveMass
		ship.emit_signal("setup")
		check("keep velocity (%s): after setup, only the transit is charged" % how, is_equal_approx(before - ship.reactiveMass, ship.interlunarRemass) and is_equal_approx(CurrentGame.state.time, ship.interlunarTime), [before - ship.reactiveMass, CurrentGame.state.time])
		freeRing(ring)
		yield(frames(1), "completed")
	settings.setValue("skipTransit", true)
	settings.setValue("transitSpeed", spec.default)

	# Astrogation skipped, the switch off and on: [yielded, where it landed, the time, the remass charged, the velocity,
	# the autopilot's, the AI's].
	var shipScript = load("res://ships/ship-ctrl.gd")
	var trips = []
	for keep in [false, true]:
		settings.setValue("keepVelocity", keep)
		var a = makeAstrogator(shipScript)
		var remass = a[1].reactiveMass
		var result = a[1].fastTravelTo(course())
		trips.append([result is GDScriptFunctionState, CurrentGame.globalCoords(a[1].global_position), CurrentGame.state.time, remass - a[1].reactiveMass, a[1].linear_velocity, a[1].autopilotDesiredVelocity, a[1].aiImperativeDirection])
		freeAstrogator(a)
		yield(frames(1), "completed")
	var off = trips[0]
	var on = trips[1]
	check("keep velocity, astrogation skipped: the same trip, at once, landing and charged as with the switch off", not on[0] and on[1].distance_to(off[1]) < TOLERANCE and is_equal_approx(on[2], off[2]) and abs(on[3] - off[3]) < TOLERANCE, [on, off])
	check("keep velocity, astrogation skipped: the autopilot and its AI hold the travel velocity, where the switch off stops them", on[4] != Vector2(0, 0) and on[5] == on[4] and on[6] == on[4] and off[5] == Vector2(0, 0) and off[6] == Vector2(0, 0), [on, off])

	# Astrogation played, the switch off and on, its waits (game time) sped up: [yielded before the jump, still in the
	# cutscene at the end, jumped, the velocity, the autopilot's, the AI's].
	settings.setValue("skipAstrogation", false)
	Engine.time_scale = 10.0
	trips.clear()
	for keep in [false, true]:
		settings.setValue("keepVelocity", keep)
		var a = makeAstrogator(shipScript)
		var trip = a[1].fastTravelTo(course())
		var waiting = trip is GDScriptFunctionState and CurrentGame.globalOffset == Vector2(0, 0)
		if trip is GDScriptFunctionState:
			yield(trip, "completed")
		trips.append([waiting, a[1].cutscene, CurrentGame.globalOffset != Vector2(0, 0), a[1].linear_velocity, a[1].autopilotDesiredVelocity, a[1].aiImperativeDirection])
		freeAstrogator(a)
		yield(frames(1), "completed")
	Engine.time_scale = 1.0
	off = trips[0]
	on = trips[1]
	check("keep velocity, astrogation played: the game's trip, with its waits", on[0], on)
	check("keep velocity, astrogation played: at its end, the autopilot and its AI hold the velocity the ship arrives with, where the switch off has them brake it", off[2] and on[2] and not on[1] and on[3] != Vector2(0, 0) and on[4] == on[3] and on[5] == on[3] and off[4] == Vector2(0, 0) and off[5] == Vector2(0, 0), [on, off])
	settings.setValue("skipAstrogation", true)
	settings.setValue("keepVelocity", false)

# ---- The transit's speed, the transit switch off ----

# A ring with the transit played at `speed` (the transit switch off), its arrival under way.
func pacedRing(speed):
	settings.setValue("skipTransit", false)
	settings.setValue("transitSpeed", speed)
	var ring = makeRing()
	yield(frames(3), "completed")
	return ring

# The arrival's speed, tapering to 1x at its end as the game's Space speed does, for the scene's elapsed time.
func taper(scene, speed):
	return lerp(speed, 1.0, clamp(scene.eclapsedTime / scene.totalCutsceneTime, 0.0, 1.0))

func muted() -> bool:
	return AudioServer.is_bus_mute(0)

# Waits `count` (at least 1) idle frames. At a raised physics rate, several physics frames go by in one frame, and what
# Game.gd's _process does (ending the arrival) needs whole frames.
func idleFrames(count):
	for i in max(1, count):
		yield(get_tree(), "idle_frame")

func pacing():
	var spec = load("res://DiveSkipTransit/Settings.gd").SETTINGS.transitSpeed
	var space = load("res://Game.gd").get_script_constant_map()["_DST_SPACE_SPEED"]
	var base = Engine.iterations_per_second
	var slow = spec.min + spec.step * 2
	var state = pacedRing(slow)
	var ring = yield(state, "completed")
	check("pacing at %sx (up to the Space speed): the arrival plays at the speed, tapering to 1x, with no Space" % slow, Engine.time_scale > 1.0 and abs(Engine.time_scale - taper(ring[0], slow)) < 0.02, [Engine.time_scale, taper(ring[0], slow)])
	check("pacing at %sx: the physics rate stays the game's, the sound on" % slow, Engine.iterations_per_second == base and not muted(), Engine.iterations_per_second)
	Input.action_press("cutscene_ff")
	yield(frames(3), "completed")
	check("pacing at %sx: holding Space gives the game's own Space speed, which is higher" % slow, abs(Engine.time_scale - lerp(space, 1.0, ring[0].eclapsedTime / ring[0].totalCutsceneTime)) < 0.02, Engine.time_scale)
	Input.action_release("cutscene_ff")
	ring[0].eclapsedTime = ring[0].totalCutsceneTime
	yield(idleFrames(3), "completed")
	check("pacing: when the arrival ends, the game's rate, its sound and normal time", not ring[1].cutscene and Engine.time_scale == 1.0 and Engine.iterations_per_second == base and not muted())
	freeRing(ring)
	yield(frames(1), "completed")

	state = pacedRing(spec.max)
	ring = yield(state, "completed")
	var pace = taper(ring[0], spec.max)
	check("pacing at the most, %sx: the arrival plays at the speed, tapering" % spec.max, abs(Engine.time_scale - pace) < 0.05, [Engine.time_scale, pace])
	check("pacing at the most: the physics rate rises so each step keeps the Space speed's size, and the sound is muted", Engine.iterations_per_second == int(ceil(base * Engine.time_scale / space)) and muted(), [Engine.iterations_per_second, Engine.time_scale])
	yield(get_tree(), "idle_frame")
	Engine.iterations_per_second = base
	yield(get_tree(), "physics_frame")
	check("pacing at the most: a reset of the physics rate (as Settings.gd's) is undone before the next frame's physics", Engine.iterations_per_second > base, Engine.iterations_per_second)
	ring[0].eclapsedTime = ring[0].totalCutsceneTime
	yield(idleFrames(3), "completed")
	ring[1].emit_signal("setup")
	ring[1].autopilotDesiredVelocity = ESCAPE_VELOCITY
	ring[1].cutscene = true
	ring[1].emit_signal("exitingRing")
	yield(frames(3), "completed")
	check("pacing at the most: the exit plays at the speed, muted, at the raised rate", ring[0].get_node("TitleAnimPlayer").current_animation == "exit" and Engine.time_scale == spec.max and muted() and Engine.iterations_per_second == int(ceil(base * spec.max / space)), [Engine.time_scale, Engine.iterations_per_second])
	freeRing(ring)
	yield(frames(1), "completed")
	check("pacing: leaving the ring scene puts back the game's rate, its sound and normal time", Engine.time_scale == 1.0 and CurrentGame.targetTimeScale == 1.0 and Engine.iterations_per_second == base and not muted(), [Engine.time_scale, Engine.iterations_per_second])

	# At the most, with a notice showing as the ship leaves, longer than the panel's share of the exit (the exit's time
	# over the speed): the ring's panel is hidden as the exit starts, and the station comes as soon as the exit ends, the
	# notice handed to its panel.
	state = pacedExit(spec.max, 3.0)
	var leaving = yield(state, "completed")
	var titles = leaving[1]
	var panel = leaving[2]
	check("pacing at the most, a notice longer than the exit leaves the panel: the ring's panel is hidden and stopped as the exit starts", titles.current_animation == "exit" and titles.is_playing() and not panel.visible and not panel.animation.is_playing())
	state = exitOver(titles)
	yield(state, "completed")
	check("pacing at the most, a notice showing: the station as soon as the exit is over, once, the notice handed to its panel", not titles.is_playing() and wentTo(STATION_SCENE) == 1 and carried() == [["_newShip", [SALVAGED]]], [Loader.calls, carried()])
	freeRing(leaving[0])
	yield(frames(1), "completed")

	# A notice that fits the panel's share of the exit plays to its end in the ring, and isn't handed on.
	state = pacedExit(spec.max, 1.0 / 3)
	leaving = yield(state, "completed")
	titles = leaving[1]
	panel = leaving[2]
	var shown = panel.visible and panel.animation.is_playing()
	state = noticeOver(panel)
	yield(state, "completed")
	var during = titles.is_playing() and panel.visible
	state = exitOver(titles)
	yield(state, "completed")
	check("pacing at the most, a notice shorter than the exit leaves the panel: the ring's panel shows it to its end, and the station hands nothing on", shown and during and wentTo(STATION_SCENE) == 1 and carried().empty() and panel.visible, [shown, during, Loader.calls, carried()])
	freeRing(leaving[0])
	yield(frames(1), "completed")

	# A second notice halfway through the exit, which the panel's share left no longer fits: the ring's panel is hidden
	# then, and both notices go to the station's.
	state = pacedExit(spec.max, 0.6)
	leaving = yield(state, "completed")
	titles = leaving[1]
	panel = leaving[2]
	shown = panel.visible and panel.animation.is_playing()
	var left = 600
	while left > 0 and titles.is_playing() and titles.current_animation_position < titles.current_animation_length / 2:
		yield(get_tree(), "idle_frame")
		left -= 1
	var lost = "Lost stub"
	signalNotice(panel, "lostShip", [lost])
	var hidden = titles.is_playing() and not panel.visible
	state = exitOver(titles)
	yield(state, "completed")
	check("pacing at the most, a second notice halfway through the exit that no longer fits: the ring's panel is hidden then, and both go to the station's", shown and hidden and wentTo(STATION_SCENE) == 1 and carried() == [["_newShip", [SALVAGED]], ["_lostShip", [lost]]], [shown, hidden, Loader.calls, carried()])
	freeRing(leaving[0])
	yield(frames(1), "completed")
	settings.carriedNotices = []
	settings.setValue("transitSpeed", spec.default)
	settings.setValue("skipTransit", true)

# A ring at `speed` whose arrival is over, the ship leaving while the stand-in panel shows the salvage's notice, which
# lasts `share` times the exit's time over the speed (what the exit gives the panel, which plays in real time):
# [the ring, its title card player, the panel].
func pacedExit(speed, share):
	settings.carriedNotices = []
	var state = pacedRing(speed)
	var ring = yield(state, "completed")
	ring[0].eclapsedTime = ring[0].totalCutsceneTime
	yield(idleFrames(3), "completed")
	ring[1].emit_signal("setup")
	ring[1].autopilotDesiredVelocity = ESCAPE_VELOCITY
	ring[1].cutscene = true
	Loader.calls.clear()
	var titles = ring[0].get_node("TitleAnimPlayer")
	var seconds = share * titles.get_animation("exit").length / speed
	var panel = addPanel(ring[0], load("res://Game.gd").get_script_constant_map()["_DST_NOTICES"], seconds)
	signalNotice(panel)
	ring[1].emit_signal("exitingRing")
	return [ring, titles, panel]

# Waits until the exit is over (at most `limit` frames), then a few frames for the station's call.
func exitOver(titles, limit = 600):
	while limit > 0 and titles.is_playing():
		yield(get_tree(), "idle_frame")
		limit -= 1
	yield(frames(3), "completed")

# The station as enceladus/Enceladus.tscn nests the menu and the right-hand screens (as the crew suite builds it):
# MarginContainer > HBoxContainer > Options (the menu, the game's EnceladusMenu.gd, with the dive entry and, when
# CrewCheapHireNotifier is loaded too, the Crew entry and its screen), and MarginContainer > CanvasLayer >
# MarginContainer (HidingMarginContainer.gd) > the Tuning screen, hidden, with a frame of its own to copy.
func menuStation(withCrew):
	var root = MarginContainer.new()
	root.name = "MarginContainer"
	root.anchor_right = 1.0
	root.anchor_bottom = 1.0
	var hbox = HBoxContainer.new(); hbox.name = "HBoxContainer"
	root.add_child(hbox)
	var menu = VBoxContainer.new(); menu.name = "Options"
	menu.set_script(load("res://enceladus/EnceladusMenu.gd"))
	addMenuTooltips(menu)
	var dive = Button.new(); dive.name = "RingDive"; dive.text = DIVE_KEY
	menu.add_child(dive)
	dive.connect("pressed", self, "_record", ["dive"])
	var crew = null
	if withCrew:
		crew = Button.new(); crew.name = "Crew"; crew.text = CREW_KEY
		menu.add_child(crew)
	var logs = Button.new(); logs.name = "Logs"; logs.text = "ENCELADUS_LOGS"
	menu.add_child(logs)
	hbox.add_child(menu)
	var layer = CanvasLayer.new(); layer.name = "CanvasLayer"
	root.add_child(layer)
	var screens = MarginContainer.new(); screens.name = "MarginContainer"
	screens.set_script(load("res://enceladus/HidingMarginContainer.gd"))
	screens.hideOnFocusOf = NodePath("../../HBoxContainer/Options")
	screens.anchor_right = 1.0
	screens.anchor_bottom = 1.0
	screens.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(screens)
	if withCrew:
		var crewScreen = Control.new(); crewScreen.name = "Crew"; crewScreen.visible = false
		crewScreen.set_script(load("res://harness/crew_screen.gd"))
		screens.add_child(crewScreen)
		crew.connect("pressed", crewScreen, "_on_Crew_pressed")
	var tuning = PanelContainer.new(); tuning.name = "Tuning"; tuning.visible = false
	tuning.theme = Theme.new()
	tuning.add_stylebox_override("panel", StyleBoxFlat.new())
	tuning.rect_min_size = Vector2(600, 0)
	tuning.size_flags_horizontal = Control.SIZE_SHRINK_END
	# Its description window, nested as enceladus/Tuning.tscn nests it, with a theme, margins and a panel to copy.
	var tuningVb = VBoxContainer.new(); tuningVb.name = "VB"
	tuning.add_child(tuningVb)
	var windowMargin = MarginContainer.new(); windowMargin.name = "WindowMargin"; windowMargin.theme = Theme.new()
	tuningVb.add_child(windowMargin)
	var window = PanelContainer.new(); window.name = "Window"; window.add_stylebox_override("panel", StyleBoxFlat.new())
	windowMargin.add_child(window)
	var windowVb = VBoxContainer.new(); windowVb.name = "VBoxContainer"
	window.add_child(windowVb)
	var inside = MarginContainer.new(); inside.name = "MarginContainer"
	windowVb.add_child(inside)
	var sides = ["left", "top", "right", "bottom"]
	for i in sides.size():
		windowMargin.add_constant_override("margin_" + sides[i], 11 + i)
		inside.add_constant_override("margin_" + sides[i], 5 + i)
	screens.add_child(tuning)
	add_child(root)
	return {"root": root, "menu": menu, "dive": dive, "crew": crew, "logs": logs, "screens": screens, "tuning": tuning}

# A left click on `button` through the scene tree's input, as the mouse makes it: the press, then the release.
func click(button, shift):
	for pressed in [true, false]:
		var event = InputEventMouseButton.new()
		event.button_index = BUTTON_LEFT
		event.pressed = pressed
		event.shift = shift
		event.position = button.rect_global_position + button.rect_size / 2
		event.global_position = event.position
		get_tree().input_event(event)

# A press and release of a key, as Input delivers a player's, in the idle part of a frame (crew suite's tap).
func tap(event):
	yield(get_tree(), "idle_frame")
	for pressed in [true, false]:
		var e = event.duplicate()
		e.pressed = pressed
		Input.parse_input_event(e)

func screenOf(s):
	return s.screens.get_node_or_null("DiveSkipTransitSettings")

# The settings screen's switches (the game's TuningBoolValue), in order, and its groups.
func switches(screen) -> Array:
	var out = []
	for group in screenGroups(screen):
		for row in group.get_children():
			if "tune" in row:
				out.append(row)
	return out

func screenGroups(screen) -> Array:
	var out = []
	for items in screen.get_node("VB/ScrollContainer").get_children():
		if items.is_queued_for_deletion() or items.name != "Items":
			continue
		for group in items.get_children():
			if "tuning" in group and not group.is_queued_for_deletion():
				out.append(group)
	return out

func settingsScreen():
	var script = load("res://DiveSkipTransit/Settings.gd")
	Input.set_use_accumulated_input(false)
	var withCrew = hasMod("CrewCheapHireNotifier")
	recorded.clear()
	var s = menuStation(withCrew)
	yield(frames(2), "completed")
	var tip = tr("DIVESKIPTRANSIT_SETTINGS_TOOLTIP")
	check("screen: the mod's texts are loaded (i18n/en.po)", tip != "DIVESKIPTRANSIT_SETTINGS_TOOLTIP" and tr("DIVESKIPTRANSIT_SKIP_TRANSIT") != "DIVESKIPTRANSIT_SKIP_TRANSIT")
	check("screen: the dive entry's Shift badge has the tooltip, which tells about Shift+Click; the entry has none of its own", badgeTip(s.dive) == tip % [OS.get_scancode_string(KEY_SHIFT), settings.modName()] and s.dive.hint_tooltip == "", [badgeTip(s.dive), s.dive.hint_tooltip])
	click(s.dive, false)
	yield(frames(2), "completed")
	check("screen: a plain click on the dive entry launches and opens no settings", recorded == ["dive"] and screenOf(s) == null, recorded)
	s.dive.disabled = true
	click(s.dive, true)
	yield(frames(2), "completed")
	check("screen: Shift+Click on a disabled dive entry does nothing", recorded == ["dive"] and screenOf(s) == null, recorded)
	s.dive.disabled = false
	click(s.dive, true)
	yield(frames(5), "completed")
	var screen = screenOf(s)
	check("screen: Shift+Click on the dive entry opens the settings and doesn't launch", screen != null and screen.visible and recorded == ["dive"], recorded)
	if screen == null:
		freeMenuStation(s)
		return
	var ui = load("res://DiveSkipTransit/SettingsUI.gd").get_script_constant_map()
	var groups = screenGroups(screen)
	var rows = switches(screen)
	# The rows the screen should have, in order: each group of GROUPS, its settings in SETTINGS order.
	var keys = []
	var labels = []
	var marked = 0
	var titles = []
	for entry in ui.GROUPS:
		titles.append(entry[1])
		for key in script.SETTINGS:
			var setting = script.SETTINGS[key]
			if setting.group != entry[0]:
				continue
			keys.append(key)
			labels.append(tr(setting.label) + (" " + ui.REMASS_MARK if setting.get("remass", false) else ""))
			if setting.get("remass", false):
				marked += 1
	var names = []
	var shown = true
	var groupTitles = []
	for group in groups:
		groupTitles.append(group.system)
	for i in rows.size():
		names.append(rows[i].tuningItem)
		if i < keys.size() and script.SETTINGS[keys[i]].type == "bool":
			shown = shown and rows[i].get_node("HBoxContainer/Value").pressed == settings.getValue(keys[i])
	check("screen: a group per GROUPS entry, in order, titled by it, with a row per setting of that group named by its label in the game's language", groupTitles == titles and names.size() == labels.size() and groups[0].get_child_count() > 0, [groupTitles, names])
	check("screen: the switches whose skip charges remass (SETTINGS' remass), and only those, end with the mark", names == labels and marked > 0, [names, marked])
	check("screen: each switch shows its setting", shown)
	check("screen: its header is the dive entry's text", screen.get_node("VB/HeaderWithMoney/MarketLabel").text == DIVE_KEY)
	# Under the header: the description of the selected setting in a window framed as the Tuning screen's, the note that
	# explains the mark, then the groups.
	var order = []
	for child in screen.get_node("VB").get_children():
		order.append(child.name)
	var windowMargin = screen.get_node_or_null("VB/WindowMargin")
	var description = screen.get_node_or_null("VB/WindowMargin/Window/MarginContainer/Description")
	check("screen: under the header, the description's window, then the note, then the groups", order == ["HeaderWithMoney", "WindowMargin", "RemassNote", "ScrollContainer"] and description is Label and description.autowrap, order)
	if description == null:
		freeMenuStation(s)
		return
	var note = screen.get_node("VB/RemassNote")
	check("screen: the note explains the mark", note.text == tr(ui.REMASS_NOTE) % ui.REMASS_MARK and note.text.begins_with(ui.REMASS_MARK) and note.autowrap, note.text)
	var gameMargin = s.tuning.get_node("VB/WindowMargin")
	var gameInside = s.tuning.get_node("VB/WindowMargin/Window/VBoxContainer/MarginContainer")
	var inside = description.get_parent()
	var copied = windowMargin.theme == gameMargin.theme and inside.get_parent().get_stylebox("panel") == s.tuning.get_node("VB/WindowMargin/Window").get_stylebox("panel")
	for side in ["left", "top", "right", "bottom"]:
		copied = copied and windowMargin.get_constant("margin_" + side) == gameMargin.get_constant("margin_" + side) and inside.get_constant("margin_" + side) == gameInside.get_constant("margin_" + side)
	check("screen: the description's window copies the Tuning screen's: theme, margins around and inside, panel", copied)
	var missing = []
	for key in script.SETTINGS:
		var text = script.SETTINGS[key].label + ui.DESCRIPTION_SUFFIX
		if tr(text) == text:
			missing.append(text)
	check("screen: every setting has a description in i18n/en.po (its label and DESCRIPTION_SUFFIX)", missing.empty(), missing)
	check("screen: on opening, the window shows the first row's description", description.text == script.SETTINGS[keys[0]].label + ui.DESCRIPTION_SUFFIX, description.text)
	# Each row in turn, as a mouse click or a controller selects it: the switch, or the slider.
	var described = true
	var heights = []
	for i in rows.size():
		var control = rows[i].get_node("HSlider") if script.SETTINGS[keys[i]].type == "float" else rows[i].get_node("HBoxContainer/Value")
		control.grab_focus()
		yield(frames(1), "completed")
		described = described and description.text == script.SETTINGS[keys[i]].label + ui.DESCRIPTION_SUFFIX
		heights.append(windowMargin.rect_size.y)
	check("screen: focusing a row, a switch or the slider, shows its description", described and rows.size() == keys.size())
	check("screen: the window keeps its height whatever the description (room for DESCRIPTION_LINES lines)", heights.min() == heights.max() and description.rect_min_size.y > 0, heights)
	# The transit's speed: a slider with the setting's range, step, unit and format, dimmed while the transit is skipped.
	var spec = script.SETTINGS.transitSpeed
	var speedRow = rows[keys.find("transitSpeed")]
	var slider = speedRow.get_node("HSlider")
	check("screen: the transit's speed is a game's slider with its range, step, unit and format", speedRow.get_script().resource_path.ends_with("TuningFloatValue.gd") and slider.min_value == spec.min and slider.max_value == spec.max and slider.step == spec.step and speedRow.get_node("HBoxContainer/Unit").text == spec.unit and speedRow.get_node("HBoxContainer/Value").text == spec.format % settings.getValue("transitSpeed"))
	var transitSwitch = rows[keys.find("skipTransit")].get_node("HBoxContainer/Value")
	check("screen: the slider is dimmed while the transit is skipped", settings.getValue("skipTransit") and is_equal_approx(speedRow.modulate.a, ui.DIMMED))
	transitSwitch.pressed = false
	check("screen: switching the transit skip off undims it", settings.getValue("skipTransit") == false and is_equal_approx(speedRow.modulate.a, 1.0))
	check("screen: changing a row shows its description", description.text == script.SETTINGS.skipTransit.label + ui.DESCRIPTION_SUFFIX, description.text)
	slider.value = spec.max
	check("screen: moving the slider stores the speed", settings.getValue("transitSpeed") == spec.max and speedRow.get_node("HBoxContainer/Value").text == spec.format % spec.max)
	transitSwitch.pressed = true
	check("screen: switching the transit skip on dims it again", is_equal_approx(speedRow.modulate.a, ui.DIMMED))
	speedRow.get_node("HBoxContainer/Reset").emit_signal("pressed")
	check("screen: the slider's reset button puts back the default speed", settings.getValue("transitSpeed") == spec.default)
	var launchRow = rows[keys.find("skipLaunch")]
	var launchSwitch = launchRow.get_node("HBoxContainer/Value")
	launchSwitch.pressed = false
	check("screen: switching one off stores it at once", settings.getValue("skipLaunch") == false and ConfigFile.new().load(SETTINGS_FILE) == OK)
	rows[0].get_node("HBoxContainer/Value").grab_focus()
	launchSwitch.grab_focus()
	yield(frames(1), "completed")
	check("screen: focusing it again doesn't switch it back", settings.getValue("skipLaunch") == false and not launchSwitch.pressed)
	launchRow.get_node("HBoxContainer/Reset").emit_signal("pressed")
	check("screen: its reset button puts it back to the default", settings.getValue("skipLaunch") == script.SETTINGS.skipLaunch.default and launchSwitch.pressed == script.SETTINGS.skipLaunch.default)
	yield(tap(escKey()), "completed")
	yield(frames(40), "completed")
	check("screen: Esc closes it after the game's fade", not screen.visible)
	# With a gamepad: the Shift badge reads the gamepad twin while the game is played with one, and PAD_BUTTON pressed on
	# the highlighted entry while PAD_MODIFIER is held opens the settings, as Shift+Click does (Badge.gd).
	var shiftBadge = s.menu._dstShiftBadge
	var padModifier = shiftBadge.PAD_MODIFIER
	var padButton = shiftBadge.PAD_BUTTON
	var keyText = OS.get_scancode_string(KEY_SHIFT)
	var keyRead = shiftBadge._label.text
	Settings.controlScheme = Settings.control.gamepad
	var padRead = shiftBadge._label.text
	var padTip = shiftBadge.hint_tooltip
	Settings.controlScheme = Settings.control.keyMouse
	var keyTip = shiftBadge.hint_tooltip
	check("gamepad: the Shift badge reads Shift with keyboard and mouse, the gamepad twin with a gamepad, and Shift again", keyRead == keyText and padRead == shiftBadge.PAD_TEXT and shiftBadge._label.text == keyText, [keyRead, padRead, shiftBadge._label.text])
	var padKey = s.menu._DST_SETTINGS_TOOLTIP_PAD
	var padExpected = tr(padKey) % [shiftBadge.PAD_BUTTON_NAME, shiftBadge.PAD_MODIFIER_NAME, settings.modName()]
	check("gamepad: its tooltip tells about the gamepad twin with a gamepad, and about Shift+Click again with keyboard and mouse", padTip == padExpected and keyTip == tip % [keyText, settings.modName()] and tr(padKey) != padKey, [padTip, keyTip])
	# A gamepad shows no hover: with one, the badge's tooltip shows while the entry, where the D-pad lands, has the focus.
	shiftBadgeTipChecks("tooltip", s.dive, s.logs, s.menu.get_node("PlaySoundsOnTheseButtons"), tip % [keyText, settings.modName()], padExpected)
	Settings.controlScheme = Settings.control.gamepad
	var launched = recorded.size()
	s.dive.grab_focus()
	yield(tapJoy(padButton), "completed")
	yield(frames(5), "completed")
	check("gamepad: PAD_BUTTON alone on the highlighted entry does nothing", not screen.visible and recorded.size() == launched, recorded)
	yield(holdJoy(padModifier, true), "completed")
	s.dive.disabled = true
	yield(tapJoy(padButton), "completed")
	yield(frames(5), "completed")
	check("gamepad: PAD_MODIFIER+PAD_BUTTON on a disabled entry does nothing", not screen.visible and recorded.size() == launched, recorded)
	s.dive.disabled = false
	s.logs.grab_focus()
	yield(tapJoy(padButton), "completed")
	yield(frames(5), "completed")
	check("gamepad: PAD_MODIFIER+PAD_BUTTON with another entry highlighted doesn't open these settings", not screen.visible and recorded.size() == launched, recorded)
	s.dive.grab_focus()
	yield(tapJoy(padButton), "completed")
	yield(frames(5), "completed")
	check("gamepad: PAD_MODIFIER+PAD_BUTTON on the highlighted dive entry opens the settings and doesn't launch", screen.visible and recorded.size() == launched, recorded)
	yield(holdJoy(padModifier, false), "completed")
	yield(tapJoy(JOY_BUTTON_1), "completed")
	yield(frames(40), "completed")
	check("gamepad: B closes them, and the entry is highlighted again", not screen.visible and s.dive.has_focus())
	Settings.controlScheme = Settings.control.keyMouse
	if withCrew:
		click(s.crew, true)
		yield(frames(40), "completed")
		var crewSettings = s.screens.get_node_or_null("CrewCheapHireNotifierSettings")
		check("with CrewCheapHireNotifier: Shift+Click on Crew opens its settings, not these", crewSettings != null and crewSettings.visible and not screen.visible)
		click(s.dive, true)
		yield(frames(40), "completed")
		check("with CrewCheapHireNotifier: Shift+Click on the dive entry opens these and hides its", screen.visible and not crewSettings.visible)
		check("with CrewCheapHireNotifier: both entries' Shift badges keep their own tooltip", badgeTip(s.dive).find(settings.modName()) >= 0 and badgeTip(s.crew).find("CrewCheapHireNotifier") >= 0, [badgeTip(s.dive), badgeTip(s.crew)])
	freeMenuStation(s)

func freeMenuStation(s):
	s.root.queue_free()
	yield(frames(1), "completed")
