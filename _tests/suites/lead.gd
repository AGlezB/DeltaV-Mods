extends "res://harness/suite.gd"

# MassDriverLeadAim: a mass driver on a gimballed mount (the game's ships/modules/PDT.gd, with the mod's Code.gd on top)
# aims where its target will be when the round gets there. The mount: as the NDPT-4205's scene nests it
# (ships/modules/PDT-minigun.tscn: the mount's values, its Pivot and the weapon on it) on a stub hardpoint
# (harness/turret_slot.gd) of a stub ship (LeadShip, below: harness/turret_ship.gd with a velocity, the recoil the weapon
# pushes on it and the tuned power it reads), its weapon the game's weapons/massdriver.gd with the minirail's values
# (weapons/minirail.tscn), given its script once in the tree, so its _ready never runs (the suite sets the nodes and
# members that _ready and its onready vars would), and its round a stub (harness/lead_round.gd) with the minigun round's
# mass (weapons/projectiles/minigunProjectile.tscn). A shot, in one physics frame, from the callback of a node of the
# suite's own (Trigger, below): the mount's getTarget, the pivot turned to the aim as PDT.gd _physics_process turns it
# (at once), then the weapon's own _physics_process run until it spawns the round, which, added during that frame's
# callbacks, drifts one physics step before its push, as in the game. Then the engine's physics moves the round and the
# target (a body with no collisions, gravity or damping), and the suite measures how close the round passes to the
# target's centre, between physics frames included. The control checks run on the game's own script (with the mod
# loaded, the extension's base): there a target moving across the line of fire is missed.

const WeaponStub = preload("res://harness/turret_weapon.gd")
const SlotScript = preload("res://harness/turret_slot.gd")
const RoundScript = preload("res://harness/lead_round.gd")
const MOUNT = "res://ships/modules/PDT.gd"
const MASS_DRIVER = "res://weapons/massdriver.gd"
const TLF_SHARED = "res://TurretLockableFacing/Shared.gd"
const MOD = "MassDriverLeadAim"
const TLF = "TurretLockableFacing"

# The NDPT-4205's mount (ships/modules/PDT-minigun.tscn): its values, where its Pivot sits and where the weapon sits on
# the Pivot.
const MINIGUN = {"gimbalLimit": -1, "autoFire": false, "fireWithNoLock": false, "returnToDefault": true, "rotationPerSecond": 0.785, "accurancy": 0.05, "aimOffset": 270.0}
const PIVOT_AT = Vector2(0, 140)
const WEAPON_AT = Vector2(0, -28)

# Its weapon's values (weapons/minirail.tscn, over massdriver.gd's defaults) and its round's mass
# (weapons/projectiles/minigunProjectile.tscn).
const MINIRAIL = {"constantSpawnDistanceRange": 256, "thrust": 1500, "timeFire": 0.05, "powerDraw": 400000.0, "systemName": "SYSTEM_MINIGUN", "mass": 1000}
const ROUND_MASS = 0.00204082

# How close, in world units, a round must pass to its target's centre to count as on target: 1 m.
const HIT = 10.0

# How far, in world units, a round must pass from its target's centre to count as a miss: 3 m.
const MISS = 30.0

# A ship (ships/ship-ctrl.gd) for the mounts: the turret suite's stub, with the velocity a mass driver gives its round,
# the push it takes back (apply_impulse, which massdriver.gd needs to fire at all), and the Mass driver power the weapon
# reads (TUNE_MASSDRIVER_POWER, in MW; null for its default).
class LeadShip extends "res://harness/turret_ship.gd":
	var linear_velocity = Vector2.ZERO
	var tunedPower = null
	var pushed = Vector2.ZERO

	func apply_impulse(_offset, impulse):
		pushed += impulse

	func isRealShip():
		return false

	func getTunedValue(slot, key, default):
		if key == "TUNE_MASSDRIVER_POWER" and tunedPower != null:
			return tunedPower
		return default

# A node between a mount and its weapon, as a hardpoint (ships/WeaponSlot.gd) is when a mount's weapon path leads to
# one: it holds the weapon as its system.
class Holder extends Node2D:
	var systemName = "SYSTEM_TEST"
	var command = "w"
	var system = null

	func fire(_power):
		pass

# Runs a shot from inside a frame's physics callbacks, as the game's code fires one: a node added then (the round) gets
# no callback of its own until the next frame.
class Trigger extends Node:
	var shot = null

	func _physics_process(_delta):
		if shot != null:
			var pending = shot
			shot = null
			pending.call_func()

var roundScene
var trigger
var slotCount = 0

# The shot under way: the mount, its weapon and its target; then the lead it aimed with (degrees, aimOffset less the
# scene's), the round, and where the round and the target were as it spawned.
var shotMount
var shotWeapon
var shotTarget
var shotLead = 0.0
var shotRound
var shotStart = []

func run():
	roundScene = makeRoundScene()
	trigger = Trigger.new()
	add_child(trigger)
	var script = load(MOUNT)
	var game = bottom(script)
	var mod = hasMod(MOD)
	if mod:
		var probe = script.new()
		check("the mod's Code.gd took over PDT.gd's path", probe.has_method("_mdlaLeadAngle"))
		probe.free()
	yield(trials(game, false), "completed")
	if not mod:
		return cleanup()
	yield(trials(script, true), "completed")
	yield(window(script), "completed")
	yield(scoring(script, game), "completed")
	yield(safety(script, game), "completed")
	yield(otherMounts(script), "completed")
	if hasMod(TLF):
		yield(facingLock(script), "completed")
	cleanup()

func bottom(script):
	while script.get_base_script() != null:
		script = script.get_base_script()
	return script

func cleanup():
	if is_instance_valid(trigger):
		trigger.queue_free()

# ---- the shots ----

# Each case shot once on a mount of `script`: with the mod (`withMod`) every round on target, without it the ones
# whose target moves across the line of fire missed.
func trials(script, withMod):
	var prefix = "" if withMod else "control: "
	var pivot = PIVOT_AT
	var cases = [
		# name, the ship's velocity, the target's offset from the pivot, its velocity, whether the game misses it,
		# whether the ship is the player's, the weapon's wear (chokeCache) and tuned power (MW, or null)
		["a roid 300 m ahead crossing at 100 m/s", Vector2.ZERO, Vector2(0, -3000), Vector2(1000, 0), true, false, 0.0, null],
		["the same, on the player's ship", Vector2.ZERO, Vector2(0, -3000), Vector2(1000, 0), true, true, 0.0, null],
		["flying at 150 m/s past a still roid ahead to the side", Vector2(0, -1500), Vector2(1500, -1500), Vector2.ZERO, true, false, 0.0, null],
		["a roid keeping pace with the ship", Vector2(1000, 0), Vector2(0, -3000), Vector2(1000, 0), false, false, 0.0, null],
		["a roid coming straight at the ship", Vector2.ZERO, Vector2(0, -3000), Vector2(0, 1000), false, false, 0.0, null],
		["a crossing roid, the weapon worn and at a higher power", Vector2.ZERO, Vector2(0, -3000), Vector2(1000, 0), true, false, 0.5, MINIRAIL.powerDraw * 1.5 / 1000],
	]
	for c in cases:
		var ship = makeShip(c[1], c[5])
		ship.tunedPower = c[7]
		var mount = makeMount(ship, script)
		mount.system.chokeCache = c[6]
		var target = makeTarget(pivot + c[2], c[3])
		mount.queue.append(target)
		var state = shoot(mount, target)
		yield(state, "completed")
		var miss = shotMiss
		if withMod:
			check("%s: on target" % c[0], miss < HIT, [miss, shotLead])
			if c[4]:
				check("%s: aimed off the target" % c[0], abs(shotLead) > 0.01, shotLead)
			else:
				check("%s: aimed at the target" % c[0], abs(shotLead) < 1e-6, shotLead)
		elif c[4]:
			check(prefix + "%s: missed" % c[0], miss > MISS, miss)
		else:
			check(prefix + "%s: on target" % c[0], miss < HIT, miss)
		ship.free()
		target.free()

# How close the round passed to the target's centre (INF with no round), and the mount's aimOffset at the start of the
# physics frame after the shot.
var shotMiss = INF
var shotAfter = 0.0

# One shot of `mount` at `target`.
func shoot(mount, target):
	shotMount = mount
	shotWeapon = weaponOf(mount)
	shotTarget = target
	shotRound = null
	shotMiss = INF
	trigger.shot = funcref(self, "_fire")
	yield(get_tree(), "physics_frame")
	yield(get_tree(), "physics_frame")
	shotAfter = mount.aimOffset
	if shotRound == null:
		return
	var slug = shotRound
	var prev = shotStart
	for i in 120:
		var now = [slug.global_position, target.global_position]
		shotMiss = min(shotMiss, closest(prev, now))
		if i > 2 and (now[0] - now[1]).length() > (prev[0] - prev[1]).length():
			break
		prev = now
		yield(get_tree(), "physics_frame")
	slug.queue_free()

# Runs in the trigger's physics callback.
func _fire():
	var mount = shotMount
	var weapon = shotWeapon
	var target = mount.getTarget()
	shotLead = mount.aimOffset - MINIGUN.aimOffset
	shotWindow = mount.aimOffset
	if target == null:
		return
	# The turn, at once.
	mount.pivot.global_rotation = mount.pivot.global_position.angle_to_point(target.global_position) + deg2rad(mount.aimOffset)
	var known = get_children()
	weapon.firing = true
	weapon.fired = false
	weapon.stage = 0
	weapon.totalImpulse = Vector2.ZERO
	var guard = 0
	while not weapon.fired and guard < 100:
		weapon._physics_process(get_physics_process_delta_time())
		guard += 1
	weapon.firing = false
	for child in get_children():
		if not (child in known) and child.get_script() == RoundScript:
			shotRound = child
	if shotRound != null:
		shotStart = [shotRound.global_position, target.global_position]

# The mount's aimOffset as the shot was aimed.
var shotWindow = 0.0

# The least distance between the round and the target while each moves in a straight line from where it is in `a` to
# where it is in `b` ([round, target]).
func closest(a, b) -> float:
	var d0 = a[0] - a[1]
	var step = (b[0] - b[1]) - d0
	var t = 0.0
	if step.length_squared() > 0.0:
		t = clamp(- d0.dot(step) / step.length_squared(), 0.0, 1.0)
	return (d0 + step * t).length()

# ---- the mod's parts ----

# The lead lives in aimOffset only from getTarget to the end of that physics frame.
func window(script):
	var ship = makeShip(Vector2.ZERO, false)
	var mount = makeMount(ship, script)
	var target = makeTarget(PIVOT_AT + Vector2(0, -3000), Vector2(1000, 0))
	mount.queue.append(target)
	yield(shoot(mount, target), "completed")
	check("the lead in aimOffset while the shot is aimed", abs(shotWindow - MINIGUN.aimOffset) > 0.01, shotWindow)
	check("the scene's aimOffset back by the next physics frame", shotAfter == MINIGUN.aimOffset, shotAfter)
	ship.free()
	target.free()

# The angle part of the score measures the turn to each candidate's own lead point, and leaves aimOffset as it was. The
# target stands still and the ship has the velocity, so nothing moves between frames.
func scoring(script, game):
	var ship = makeShip(Vector2(-1000, 0), false)
	var mount = makeMount(ship, script)
	var plain = makeMount(ship, game)
	var target = makeTarget(PIVOT_AT + Vector2(0, -3000), Vector2.ZERO)
	mount.queue.append(target)
	yield(get_tree(), "physics_frame")
	mount.getTarget()
	var lead = mount.aimOffset - MINIGUN.aimOffset
	yield(get_tree(), "physics_frame")
	var score = mount.score(target)
	check("score leaves aimOffset as it was", mount.aimOffset == MINIGUN.aimOffset, mount.aimOffset)
	var straight = plain.score(target)
	plain.aimOffset = MINIGUN.aimOffset + lead
	var led = plain.score(target)
	plain.aimOffset = MINIGUN.aimOffset
	check("score: the game's score with the candidate's lead in aimOffset", abs(score - led) < 1e-9 and abs(score - straight) > 1e-6, [score, led, straight])
	ship.free()
	target.free()

# The safety traces (Safety Protocol, Ignore obscured targets) follow the line to the lead point: a body on it blocks
# the shot, one on the line straight to the target doesn't; the game's traces the other way round.
func safety(script, game):
	var ship = makeShip(Vector2(-2000, 0), false)
	var mount = makeMount(ship, script)
	var plain = makeMount(ship, game)
	var target = makeTarget(PIVOT_AT + Vector2(0, -3000), Vector2.ZERO)
	mount.queue.append(target)
	yield(get_tree(), "physics_frame")
	mount.getTarget()
	var lead = deg2rad(mount.aimOffset - MINIGUN.aimOffset)
	var straight = Vector2(0, -1)
	var block = StaticBody2D.new()
	block.collision_layer = 1
	block.collision_mask = 0
	var shape = CollisionShape2D.new()
	shape.shape = CircleShape2D.new()
	shape.shape.radius = 25.0
	block.add_child(shape)
	add_child(block)
	block.global_position = PIVOT_AT + straight.rotated(lead) * 1500
	yield(frames(2), "completed")
	check("a body on the line to the lead point: not safe to fire", not mount.isSafeToFire(target))
	check("control: a body off the line straight to the target: safe to fire", plain.isSafeToFire(target))
	block.global_position = PIVOT_AT + straight * 1500
	yield(frames(2), "completed")
	check("a body on the line straight to the target: safe to fire", mount.isSafeToFire(target))
	check("control: a body on the line straight to the target: not safe to fire", not plain.isSafeToFire(target))
	block.free()
	ship.free()
	target.free()

# A mount whose weapon isn't a mass driver is left to the game; one whose weapon path leads to a hardpoint holding the
# mass driver leads as one holding it directly.
func otherMounts(script):
	var ship = makeShip(Vector2.ZERO, false)
	var direct = makeMount(ship, script)
	var held = makeMount(ship, script, "held")
	var other = makeMount(ship, script, "stub")
	var target = makeTarget(PIVOT_AT + Vector2(0, -3000), Vector2(1000, 0))
	for m in [direct, held, other]:
		m.queue.append(target)
	yield(get_tree(), "physics_frame")
	direct.getTarget()
	held.getTarget()
	other.getTarget()
	check("a mount whose weapon isn't a mass driver: aimOffset left as the scene's", other.aimOffset == MINIGUN.aimOffset, other.aimOffset)
	check("a mount holding its mass driver through a hardpoint: the same lead", abs(held.aimOffset - direct.aimOffset) < 1e-6 and direct.aimOffset != MINIGUN.aimOffset, [held.aimOffset, direct.aimOffset])
	yield(get_tree(), "physics_frame")
	ship.free()
	target.free()

# With TurretLockableFacing too: a locked turret finds no target, so no lead; unlocked, it leads again.
func facingLock(script):
	var shared = load(TLF_SHARED)
	var ship = makeShip(Vector2.ZERO, true)
	var mount = makeMount(ship, script)
	var target = makeTarget(PIVOT_AT + Vector2(0, -3000), Vector2(1000, 0))
	mount.queue.append(target)
	yield(get_tree(), "physics_frame")
	shared.setLocked(ship, true)
	var locked = mount.getTarget()
	check("with the facing lock on: no target, aimOffset left as the scene's", locked == null and mount.aimOffset == MINIGUN.aimOffset, [locked, mount.aimOffset])
	shared.setLocked(ship, false)
	var unlocked = mount.getTarget()
	check("with the facing lock off again: the target, with its lead", unlocked == target and mount.aimOffset != MINIGUN.aimOffset, mount.aimOffset)
	yield(get_tree(), "physics_frame")
	ship.free()
	target.free()

# ---- building ----

func makeRoundScene():
	var body = RigidBody2D.new()
	body.set_script(RoundScript)
	body.mass = ROUND_MASS
	var scene = PackedScene.new()
	scene.pack(body)
	body.free()
	return scene

func makeShip(velocity, player):
	var ship = LeadShip.new()
	ship.linear_velocity = velocity
	ship.playerControlled = player
	add_child(ship)
	return ship

# A mount of `script` on a new hardpoint of `ship`, as the NDPT-4205's scene nests it, with a mass driver ("direct"),
# a hardpoint holding one ("held") or a weapon that isn't one ("stub").
func makeMount(ship, script, kind = "direct"):
	var slot = Node2D.new()
	slot.set_script(SlotScript)
	slotCount += 1
	slot.slot = "slot%d" % slotCount
	ship.add_child(slot)
	var mount = Node2D.new()
	mount.set_script(script)
	for k in MINIGUN:
		mount.set(k, MINIGUN[k])
	var pivot = Node2D.new()
	pivot.name = "Pivot"
	pivot.position = PIVOT_AT
	mount.add_child(pivot)
	var weapon = Sprite.new()
	weapon.name = "Weapon"
	weapon.set_script(WeaponStub)
	if kind == "held":
		var holder = Holder.new()
		holder.name = "Holder"
		holder.position = WEAPON_AT
		pivot.add_child(holder)
		holder.add_child(weapon)
		mount.weaponPath = NodePath("Pivot/Holder")
	else:
		weapon.position = WEAPON_AT
		pivot.add_child(weapon)
		mount.weaponPath = NodePath("Pivot/Weapon")
	slot.add_child(mount)
	mount.systemName = "SYSTEM_PDT"
	mount.slotName = "weaponSlot.%s.type_%s" % [slot.slot, mount.systemName]
	if kind != "stub":
		weapon.set_script(load(MASS_DRIVER))
		dress(weapon, ship)
		if kind == "held":
			mount.system.system = weapon
	return mount

# The mass driver a mount fires: its system, or what its hardpoint holds.
func weaponOf(mount):
	var system = mount.system
	return system.system if "system" in system and system.system != null else system

# The members of a massdriver.gd node given its script in the tree that its _ready and onready vars would set, with
# the minirail's values, the suite's round, no wear rolls, and stand-ins for its sounds and particles.
func dress(weapon, ship):
	for k in MINIRAIL:
		weapon.set(k, MINIRAIL[k])
	weapon.bullet = roundScene
	weapon.ship = ship
	weapon.slotName = weapon.name
	weapon.initialOffset = weapon.offset - weapon.recoil
	weapon.myOffset = Vector2.ZERO
	weapon.wearChance = 0.0
	weapon.totalImpulse = Vector2.ZERO
	for n in ["AudioFire", "AudioReload"]:
		var player = AudioStreamPlayer.new()
		player.name = n
		weapon.add_child(player)
	for n in ["P1", "P2"]:
		var particles = CPUParticles2D.new()
		particles.name = n
		particles.emitting = false
		weapon.add_child(particles)
	weapon.audioFireNode = weapon.get_node("AudioFire")
	weapon.audioFireNodePS = 1.0
	weapon.audioReloadNode = weapon.get_node("AudioReload")
	weapon.audioReloadNodePS = 1.0
	weapon.p1node = weapon.get_node("P1")
	weapon.p2node = weapon.get_node("P2")

# A body that moves at `velocity` with no collisions, gravity or damping.
func makeTarget(pos, velocity):
	var body = RigidBody2D.new()
	body.gravity_scale = 0.0
	body.linear_damp = 0.0
	body.angular_damp = 0.0
	body.collision_layer = 0
	body.collision_mask = 0
	body.can_sleep = false
	body.mass = 100
	add_child(body)
	body.global_position = pos
	body.linear_velocity = velocity
	return body
