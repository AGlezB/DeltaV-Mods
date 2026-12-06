extends "res://ships/modules/PDT.gd"

# MassDriverLeadAim's extension of the gimballed mounts (ships/modules/PDT.gd): a mount whose weapon is a mass driver
# (weapons/massdriver.gd: the NDPT-4205's minigun, the AEMD-14, or one a mount's hardpoint holds), on any ship, aims
# where its target will be when the round gets there, not where the target is now. The game aims straight at the
# target, so a target moving across the line of fire (a rock the ship flies past fast) is missed by how far it moves
# relative to the ship while the round flies; that is the only miss this removes. Everything else that makes a round
# miss stays as the game has it: the spread, a bent barrel, a round slowed because the ship's stored power ran dry
# during its shot, a target that speeds up or turns, how fast the mount turns. The lead is worked out for a round that
# gets all the energy its shot draws and a target that keeps its velocity; a round slowed that way needs more lead
# still, so it passes closer than the game's would, or hits.
#
# What leads: everything that works out where the round goes uses the same lead point: where the mount turns and the
# lock check that lets it fire (PDT.gd _physics_process), the angle part of its target choice (score), and the traces
# of its Safety Protocol and Ignore obscured targets (isSafeToFireWithAngleAdjustment, which isSafeToFire calls), which
# still meet the target where it is now, as the game's do.
#
# How: the game's _physics_process runs at every level of the script chain and aims at the target's angle plus
# aimOffset, so the lead goes in aimOffset, only from getTarget, which the game's code calls right before it aims, to
# the end of that physics frame (a deferred call, which runs once every node's _physics_process is done). Outside that
# window aimOffset is the scene's. score puts each candidate's own lead in it for the call, then puts back what was
# there.
#
# The lead point follows how the game fires the round (massdriver.gd _physics_process,
# weapons/projectiles/projectile.gd): the round leaves with the ship's velocity, so in the frame moving with the ship it
# flies straight along the barrel; it spawns ahead of the weapon, drifts one physics step at the ship's velocity, then
# gets its muzzle impulse, which the weapon builds over the physics frames of its timeFire with its tuned power and
# loses to wear; nothing slows it down after that (no damping, no gravity). The mount aims where the target, moving at
# its velocity relative to the ship, meets the round.
#
# Stacking: getTarget, score and isSafeToFireWithAngleAdjustment call the parent's; _ready never does (Godot runs it
# at every level); new members start with `_mdla`. A mount whose weapon isn't a mass driver is left to the game.

# The share of a weapon's random spawn distance (randomSpawnDistanceRange, of which a round spawns randf() further
# ahead) that a round spawns at on average.
const _MDLA_MEAN_RANDOM_SPAWN = 0.5

# The members of a weapon that the lead reads: a weapon with all of them, and getPowerDraw, is a mass driver.
const _MDLA_WEAPON_MEMBERS = ["bullet", "thrust", "timeFire", "powerDraw", "chokeCache", "velOffsetFactor",
	"constantSpawnDistanceRange", "randomSpawnDistanceRange"]

# The scene's aimOffset, which the mount aims with outside the lead's window.
var _mdlaSceneOffset = 0.0

# Whether aimOffset holds a lead, until the deferred call puts the scene's back.
var _mdlaLeading = false

# The mass driver the mount fires (_mdlaWeapon), once found, and the mass of its round.
var _mdlaWeaponNode = null
var _mdlaRoundMass = 0.0

func _ready():
	_mdlaSceneOffset = aimOffset

# The game's code calls it right before it aims at what it returns (PDT.gd _physics_process): that target's lead goes
# in aimOffset until the end of the physics frame.
func getTarget():
	_mdlaRestore()
	var target = .getTarget()
	if target != null:
		var lead = _mdlaLeadAngle(target)
		if lead != 0.0:
			aimOffset = _mdlaSceneOffset + rad2deg(lead)
			_mdlaLeading = true
			call_deferred("_mdlaRestore")
	return target

# The angle part of the score measures the turn to the candidate's own lead point.
func score(target, disp = null):
	var lead = _mdlaLeadAngle(target)
	if lead == 0.0:
		return .score(target, disp)
	var offset = aimOffset
	aimOffset = _mdlaSceneOffset + rad2deg(lead)
	var result = .score(target, disp)
	aimOffset = offset
	return result

# The safety traces follow the line the round leaves on, towards the lead point, with the game's range and its rule
# that a first hit on the target counts as clear.
func isSafeToFireWithAngleAdjustment(on, adj = 0.0, rng = 10000.0, start = safetyDistance):
	return .isSafeToFireWithAngleAdjustment(on, adj + _mdlaLeadAngle(on), rng, start)

func _mdlaRestore():
	if _mdlaLeading:
		aimOffset = _mdlaSceneOffset
		_mdlaLeading = false

# The angle, in radians, from the target to its lead point as seen from the mount's pivot, wrapped to -PI..PI; 0 for
# a mount whose weapon isn't a mass driver, or when the round can't meet the target.
func _mdlaLeadAngle(target) -> float:
	if target == null or not is_instance_valid(target) or not ("linear_velocity" in target):
		return 0.0
	if pivot == null or ship == null or not is_instance_valid(ship) or not ("linear_velocity" in ship):
		return 0.0
	var weapon = _mdlaWeapon()
	if weapon == null:
		return 0.0
	var delta = get_physics_process_delta_time()
	if delta <= 0.0:
		return 0.0
	var speed = _mdlaMuzzleSpeed(weapon, delta)
	if speed <= 0.0:
		return 0.0
	var origin = pivot.global_position
	var toTarget = target.global_position - origin
	var relative = target.linear_velocity - ship.linear_velocity
	var ahead = (weapon.global_position - origin).dot(toTarget.normalized()) \
		+ ship.linear_velocity.length() * weapon.velOffsetFactor + weapon.constantSpawnDistanceRange \
		+ weapon.randomSpawnDistanceRange * _MDLA_MEAN_RANDOM_SPAWN
	var time = _mdlaInterceptTime(toTarget, relative, speed, ahead - speed * delta)
	if time <= 0.0:
		return 0.0
	return wrapf((toTarget + relative * time).angle() - toTarget.angle(), - PI, PI)

# The mass driver the mount fires, or null: its weapon (system), or the weapon its hardpoint holds (ships/WeaponSlot.gd
# system, there once the hardpoint has loaded it). Found once, with the mass of its round, read from one instance of
# the round's scene, as massdriver.gd _ready reads it.
func _mdlaWeapon():
	if _mdlaWeaponNode != null and is_instance_valid(_mdlaWeaponNode):
		return _mdlaWeaponNode
	_mdlaWeaponNode = null
	var weapon = system
	if weapon != null and is_instance_valid(weapon) and not _mdlaIsMassDriver(weapon) and "system" in weapon:
		weapon = weapon.system
	if weapon == null or not is_instance_valid(weapon) or not _mdlaIsMassDriver(weapon) or weapon.bullet == null:
		return null
	var shot = weapon.bullet.instance()
	var mass = shot.mass if "mass" in shot else 0.0
	shot.free()
	if mass <= 0.0:
		return null
	_mdlaRoundMass = mass
	_mdlaWeaponNode = weapon
	return weapon

func _mdlaIsMassDriver(weapon) -> bool:
	if not weapon.has_method("getPowerDraw"):
		return false
	for member in _MDLA_WEAPON_MEMBERS:
		if not (member in weapon):
			return false
	return true

# The round's speed along the barrel, relative to the ship, in world units a second, as massdriver.gd _physics_process
# builds its muzzle impulse: one push of its tuned thrust each physics frame while its stage is within timeFire (the
# game's own loop, so the count follows the physics step, which the physics rate and bullet time change), with all the
# energy each push draws (the game's got at 1; a shot that runs the ship's stored power dry flies slower, as in the
# game), less what wear takes (chokeCache), over the round's mass (_mdlaWeapon reads it); 0 before that.
func _mdlaMuzzleSpeed(weapon, delta: float) -> float:
	if weapon.powerDraw <= 0 or _mdlaRoundMass <= 0.0:
		return 0.0
	var pd = weapon.getPowerDraw() * 1000
	var th = sqrt(pd / weapon.powerDraw) * weapon.thrust
	var frames = 0
	var stage = 0.0
	while stage <= weapon.timeFire:
		frames += 1
		stage += delta
	return th * delta * frames * (1 - min(pow(weapon.chokeCache, 2), 0.95)) / _mdlaRoundMass

# The time the round takes to meet the target: the smallest t > 0 with |r + w t| = c + s t, where r is the target's
# offset from the pivot, w its velocity relative to the ship, s the round's speed along the barrel and c how far ahead
# of the pivot it starts (the step it drifts first counted back); 0 when there is none.
func _mdlaInterceptTime(r: Vector2, w: Vector2, s: float, c: float) -> float:
	var a = w.dot(w) - s * s
	var b = 2.0 * (r.dot(w) - c * s)
	var k = r.dot(r) - c * c
	var roots = []
	if a == 0.0:
		if b != 0.0:
			roots.append(- k / b)
	else:
		var discriminant = b * b - 4.0 * a * k
		if discriminant < 0.0:
			return 0.0
		var root = sqrt(discriminant)
		roots.append((- b - root) / (2.0 * a))
		roots.append((- b + root) / (2.0 * a))
	var best = 0.0
	for t in roots:
		if t > 0.0 and c + s * t >= 0.0 and (best == 0.0 or t < best):
			best = t
	return best
