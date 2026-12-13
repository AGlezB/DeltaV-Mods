extends "res://ships/modules/DockingArm.gd"

# Systems that take targets in, tried in this order (see _entry).
const ENTRY_SYSTEMS = ["SYSTEM_GRINDER", "SYSTEM_EXCAVATOR"]

# The red line is this many chunk radii ahead of the front of the rotors / claws. While feeding, a target that comes
# from the side or at a steep angle goes in on a straight path from there (see _pathAt); while not feeding, a target
# behind it beside the hull is moved forward first. It is also the room kept from the hull (see _hitsHull).
const CHUNK_RADIUS_CLEARENCE_FACTOR = 4.0

# Where a mineral chunk's largest size is read from. All the game's mineral scenes
# (res://asteroids/mineral-*.tscn) have the same collision circle (radius 10.4048), and the game
# scales a chunk by 1.0 at most (`scaleMax` of mineral.gd), so one scene is enough.
const CHUNK_SCENE = "res://asteroids/mineral-fe-1.tscn"

# The radius found in all those scenes, used if the scene cannot be read (the game changed).
const CHUNK_RADIUS_FALLBACK = 10.4048

# How fast, per second, the mod closes the difference between the speed it wants the target to move at (relative to
# the hull: along its path while feeding, towards the place it is held at otherwise) and the speed it moves at (see
# _pullTo). Near a place it is held at, the speed it wants slows down a quarter of this per second of distance, which
# brings it there without overshooting (critically damped). Tuned value.
const RESPONSE_RATE = 8.0

# Over how many seconds the ship's measured acceleration is smoothed (see _measureShip), so a knock on the hull does not
# jerk the target. Tuned value.
const ACCEL_SMOOTHING = 0.05

# The share of the arm's strength left over, after it holds the target against the ship's motion, that the target's own
# movement relative to the hull may use: to brake before the place it is held at, and against the sideways throw a
# turning ship gives a moving target (see _parkVelocity). Tuned value.
const BRAKE_SHARE = 0.5

# While the ship turns or accelerates backwards, a target lighter than this (in the game's mass units, tonnes: every
# mineral chunk, lifepod, AI core, drone and frozen body; no ship) is held closer to the ship than the dock slot (see
# _updateCloser). A heavier one, such as a ship, stays at the dock slot: brought closer, it would hit the ship holding
# it.
const CLOSER_MASS_LIMIT = 10.0

# The share of the arm's limits at which a light target is held all the way in (see _updateCloser): of the fastest turn
# it can hold the target through at the dock slot, and of the most backward acceleration it can make up for. Below 1,
# so the target moves in while the arm still has strength to spare: moving in while the ship turns takes a sideways
# push, and near the dock slot's limit there is none left. Tuned value.
const CLOSER_FULL_SHARE = 0.3

# How many seconds the place a target is held at takes to go back out to the dock slot once the ship stops turning and
# accelerating backwards (see _updateCloser), so a ship turning back and forth doesn't send the target out and in at
# every change. Tuned value.
const CLOSER_RELEASE_TIME = 4.0

# While feeding, a target outside the straight zone heads for the join point turned aside by this fraction of the angle
# it still has to come round to be in line with the steepest straight path (see _pathAt). 1 gives circles through the
# join point; less gives paths that are straighter far away and bend more near the join point. Tuned value: below it the
# last bend gets too tight for the arm, and targets touch a rotor's outer half (the author's path simulation, a 3 t
# chunk on the Eagle-Prospector-VP).
const TURN_FACTOR = 0.5

# How close to the join point, in chunk radii, a target that has come round to within the margin of the steepest
# straight path is taken along that path (see _pathAt).
const JOIN_DISTANCE_FACTOR = 2.0

# While the arm holds a target, the share of the arm's strength that the ship's turn may take at the target (its turning
# speed squared times its distance from the ship's centre): the ship's flight computer turns it no faster than that
# (see _updateTurnLimit, Ship.gd). What loses a target is mostly the end of a turn, which the flight computer stops far
# faster than the arm can slow the target: the target slides on sideways, about this share times half its distance from
# the ship's centre, before the arm brings it back. Tuned value: the highest share at which, in the real game, the arm
# kept chunks of up to about 4.5 t and derelicts through turns started at the moment of the grab.
const TURN_SHARE = 1.0

# The share of the fastest turn that keeps the game's lock on the arm's target that the ship may turn at (see
# _lockTurnLimit). Below 1, as the flight computer overshoots a turn limit at the start of a turn. Tuned value.
const LOCK_TURN_SHARE = 0.8

# While feeding, the share of the arm's strength at the target's speed (see _strengthAt) that the target's own movement
# relative to the hull may use, once it is held against the ship's motion: the bend's pull, the turn's sideways throw
# and the braking before the rotors / claws (see _pullTo). Below 1, as the arm's pull falls short of the formula when
# the ship's energy runs short. Tuned value: in the test harness, chunks came in about as fast as at 1.0, and faster
# than at 0.5; in the real game, no chunk fed at it, on any ship with a grinder or an excavator that can mount the arm,
# hit the hull hard enough to count as an impact or was lost.
const FEED_STRENGTH_SHARE = 0.7

# How the game counts a hit on the ship's hull (ships/ship-ctrl.gd _integrate_forces): the speed of the body that hits
# it relative to the hull at the point of contact, squared, times the lighter one's mass, over IMPACT_ENERGY_DIVISOR;
# above IMPACT_ENERGY_LIMIT it is an impact, which damages the ship's systems near it: its thrusters, its arm, its
# reactor. A chunk's hits count until it is cargo, a moment after it enters the hold (processCargoBodyEntry). The
# game's own values, which it keeps in no variable the mod could read (see _hitSpeed).
const IMPACT_ENERGY_DIVISOR = 2000.0
const IMPACT_ENERGY_LIMIT = 100.0

# The share of IMPACT_ENERGY_LIMIT that a hit on the hull by a target the mod pulls may reach (see _hitSpeed). Below 1,
# to allow for the target's spin (the grinder's rotors spin it) and the ship's turn at the point of contact. Tuned
# value: in the real game, chunks fed into the Vulture Prospector's hold (every mineral, from ahead, from the side and
# from beside the nose, the ship steady or turning, at 60 and 165 physics steps a second) hit the hull hard enough to
# count as an impact at 1.0, and came within a tenth of one at 0.8; at this share the hardest hit, on any ship with a
# grinder or an excavator that can mount the arm, stayed under three quarters of one.
const HIT_ENERGY_SHARE = 0.7

var _active = false # a salvage arm on a ship
var _radius = 0.0 # a mineral chunk's radius
var _clearance = 0.0 # how far ahead of the rotors / claws the red line is
var _sweep = null # a circle with the radius _clearance, swept along a path to test it against the hull
var _body = null # a circle as big as a chunk, swept along the way a fed target is about to go (see _outside)
var _maxThrust = 0.0 # the arm's own, as maxThrust is switched off while the mod pulls the target
var _parking = false # not feeding: the target is held at the dock slot, not moved forward first (see _outside)
var _feedIn = false # feeding: the target is in line with the opening and pulled straight in (see _pathAt)
var _passThrough = false # the place _outside gives is only to be passed on the way, not stopped at (see _pullTo)
var _way = null # feeding: the path the target is on (see _pathAt), or null
var _lastTarget = null
var _shipSeen = false # the ship's velocity was read last frame (see _measureShip)
var _lastShipVelocity = Vector2()
var _lastImpulse = Vector2() # the impulse the mod gave the target last frame (the ship got the opposite)
var _shipAccel = Vector2() # the ship's acceleration from everything but the mod's own pull, smoothed
var _closer = 0.0 # how far the place the target is held at has moved in from the dock slot, 0 to 1 (see _updateCloser)
var _parkAt = Vector2() # not feeding: the place the target is held at (see _outside)
var _claws = {} # each excavator's claws, by the excavator's instance id (see _clawsOf)
var _drawn = 0.0 # the energy the mod's pull drew this physics frame (see _cost), shown as the arm's power
var _turnLimit = INF # the fastest turn (rad/s) the ship may make while the arm is locked on (see _physics_process)
var _toFront = 0.0 # how far ahead of the front of the rotors / claws the target is (see _outside, _hitSpeed)

func _ready():
	_active = systemName == "SYSTEM_SALVAGE_ARM" and ship != null
	if _active:
		# the ship's flight computer reads _turnLimit (Ship.gd)
		if "_apbArms" in ship and not ship._apbArms.has(self):
			ship._apbArms.append(self)
		_maxThrust = maxThrust
		_radius = _readChunkRadius()
		if _radius <= 0.0:
			_radius = CHUNK_RADIUS_FALLBACK
		_clearance = CHUNK_RADIUS_CLEARENCE_FACTOR * _radius
		_sweep = CircleShape2D.new()
		_sweep.radius = _clearance
		_body = CircleShape2D.new()
		_body.radius = _radius

# Radius of the chunk's collision circle, read from the scene file without creating the chunk
# (0 if it cannot be read).
func _readChunkRadius() -> float:
	var scene = load(CHUNK_SCENE)
	if scene == null:
		return 0.0
	var state = scene.get_state()
	for i in state.get_node_count():
		if state.get_node_name(i) == "Collision":
			for j in state.get_node_property_count(i):
				if state.get_node_property_name(i, j) == "shape":
					var shape = state.get_node_property_value(i, j)
					return shape.radius if shape is CircleShape2D else 0.0
	return 0.0

# Where targets may be brought in: an opening in the red line, and a corridor as wide as the opening
# that runs on from it towards the ship, along the direction the arm faces (its local up).
# The opening is measured from tip to tip, between the points of the two rotors / claws of the ship's
# grinder or excavator that reach farthest ahead. The red line is the front of the rotors / claws moved forward by
# _clearance. The rotors and claws move (the beak opens), so this is measured every time.
# Returns [tip (the middle of the two), half the width of the opening, how far ahead of the tip the
# red line is, how far ahead of the tip the front of the rotors / claws is], or null for a ship without a grinder or
# excavator with two rotors / claws (the OCP-209, for one): the mod leaves such ships to the game.
func _entry():
	var axis = Vector2(0, -1).rotated(global_rotation)
	var lateral = axis.rotated(PI / 2)
	for system in ENTRY_SYSTEMS:
		var s = ship.hasSystem(system)
		if s != null and "ref" in s and Tool.ov(s.ref):
			var claws = _clawsOf(s.ref) if system != "SYSTEM_GRINDER" else []
			var a = s.ref.get("grinder1node") if system == "SYSTEM_GRINDER" else claws[0]
			var b = s.ref.get("grinder2node") if system == "SYSTEM_GRINDER" else claws[1]
			if Tool.ov(a) and Tool.ov(b):
				var tip = (a.global_position + b.global_position) / 2.0
				var fa = _frontPoint(a, axis)
				var fb = _frontPoint(b, axis)
				var half = abs((fa - fb).dot(lateral)) / 2.0
				var front = max(0.0, max((fa - tip).dot(axis), (fb - tip).dot(axis)))
				return [tip, half, front + _clearance, front]
	return null

# An excavator's two claws, [left, right], each null if missing. _entry runs every physics frame and find_node searches
# the whole excavator, so they are found once per excavator, and again only if one found is gone.
func _clawsOf(excavator) -> Array:
	var id = excavator.get_instance_id()
	var claws = _claws.get(id)
	if claws == null or (claws[0] != null and not Tool.ov(claws[0])) or (claws[1] != null and not Tool.ov(claws[1])):
		claws = [excavator.find_node("Claw Left", true, false), excavator.find_node("Claw Right", true, false)]
		_claws[id] = claws
	return claws

# The point of a rotor or claw that reaches farthest ahead (along the axis), from its collision
# shapes (its own position if it has none).
func _frontPoint(part, axis: Vector2) -> Vector2:
	var best = part.global_position
	var bestAhead = - INF
	for c in part.get_children():
		var points = []
		if c is CollisionPolygon2D:
			for p in c.polygon:
				points.append(c.global_transform.xform(p))
		elif c is CollisionShape2D and c.shape is CircleShape2D:
			points.append(c.global_position + axis * c.shape.radius * c.global_scale.x)
		elif c is CollisionShape2D and c.shape is RectangleShape2D:
			for k in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
				points.append(c.global_transform.xform(k * c.shape.extents))
		for p in points:
			if p.dot(axis) > bestAhead:
				best = p
				bestAhead = p.dot(axis)
	return best

# The game pulls a target in a straight line to its dock slot, well ahead of the red line, and only
# while the player feeds (the excavator command, `feed`) does it also push the target in along the
# direction the arm faces, through the opening. The mod takes a target over where that would drag it
# across the rotors / claws or the hull:
# - While feeding, with an opening wide enough for a chunk, the mod always pulls the target, along the path
#   _pathAt gives for where it is: straight in where it can be, otherwise round and in, never stopping it.
#   Outside the opening, where a chunk moved that way for the red line's clearance would touch the hull, the target is
#   pulled straight forward instead, in the direction the arm faces, at least to a chunk's radius past the red line. In
#   the opening (between the rotors / claws, behind their front) the way in is the hold, never forward: a chunk that
#   comes in at an angle runs on across the opening before the arm turns it, and pulled forward there it would go back
#   out and round again.
# - While not feeding, the mod holds the target at the dock slot, as the game would, but against the
#   ship's motion (see _pullTo); while the ship turns or brakes, a light target is held closer to the ship (see
#   _updateCloser), on the way from the dock slot to the middle of the opening a chunk's radius past the
#   red line. Behind the red line and outside the corridor, where the straight line to the place it is held
#   at comes too close to the hull (see _hitsHull), the target is pulled straight forward first, to a
#   chunk's radius past the red line, until that line is clear. Once held at the dock slot it goes
#   back to straight forward only when it is a little (a chunk's radius, or half the opening if that is
#   less) outside the corridor and a chunk's radius behind the red line, so a target near the line or the
#   corridor's edge does not switch back and forth.
# - Where the opening is narrower than a chunk (a closed beak), a fed target is pulled straight forward to a chunk's
#   radius past the red line and held there until the beak opens.
# `entry` is _entry()'s result (it is measured here if not given).
# Returns the offset from the place the target is pulled to (the pull goes against it; while feeding,
# the offset from the middle of the rotors / claws), or null if the ship is not covered by the mod.
func _outside(entry = null):
	_feedIn = false
	_passThrough = false
	_way = null
	if not Tool.ov(target):
		return null
	if entry == null:
		entry = _entry()
		if entry == null:
			return null
	var axis = Vector2(0, -1).rotated(global_rotation)
	var lateral = axis.rotated(PI / 2)
	var off = target.global_position - entry[0]
	var ahead = off.dot(axis) - entry[2] # how far ahead of the red line
	_toFront = off.dot(axis) - entry[3]
	var outside = abs(off.dot(lateral)) - entry[1] # how far outside the corridor
	var open = entry[1] >= _radius
	var margin = min(_radius, entry[1] / 2.0)
	var feeding = feed > 0
	if feeding and open:
		_lastTarget = target
		_parking = false
		var way = _pathAt(off, entry)
		var inOpening = outside <= 0 and off.dot(axis) <= entry[3]
		if not inOpening and _hitsHull(target.global_position, target.global_position + way[0] * _clearance, _body):
			_passThrough = ahead < _radius
			return - axis * max(_radius - ahead, _radius)
		_way = way
		_feedIn = outside <= 0
		return off
	if feeding:
		# a closed beak holds it where it is pulled to
		_lastTarget = target
		_parking = false
		return axis * (ahead - _radius)
	# the place it is held at: the dock slot, or closer while the ship turns or brakes (see _updateCloser), towards the
	# middle of the opening a chunk's radius past the red line
	var hold = entry[0] + axis * (entry[2] + _radius)
	var centre = ship.global_position
	_parkAt = areaDockSlot.global_position
	if hold.distance_to(centre) < _parkAt.distance_to(centre):
		_parkAt = _parkAt.linear_interpolate(hold, _closer)
	var blocked = _hitsHull(target.global_position, _parkAt)
	if target != _lastTarget:
		_lastTarget = target
		_parking = ahead >= 0 or (open and outside <= 0) or not blocked
	elif _parking:
		if (not open or outside > margin) and ahead < - _radius and blocked:
			_parking = false
	else:
		_parking = ahead >= 0 or (open and outside <= 0) or not blocked
	if _parking:
		return target.global_position - _parkAt
	_passThrough = true
	return axis * (ahead - _radius)

# The path a fed target is on, from its offset from the middle of the rotors / claws (`off`) and _entry()'s result.
# Only the outer half of each rotor / claw (the side away from the opening) has to be kept clear: between them is
# where chunks go in. A chunk clears the near one's outer half if its centre passes at or inside the gate point, a
# chunk's radius ahead of that rotor's / claw's front point, so a chunk coming at an angle aims towards the opposite
# one, but no farther than the line through the opposite one's front point, or it would reach that one's outer half.
# The paths keep a margin inside both (a chunk's radius, or half the opening's half-width if that is less): the arm
# turns a chunk slowly, and a ship turning under its pull moves the opening sideways.
# - Between the rotors / claws already: in, towards the middle of the hold, the red line's clearance deeper in, so a
#   chunk that comes in at an angle is turned in before it runs across the opening.
# - The straight zone: where a straight path into the opening passes inside the gate point, at most as steep as the
#   steepest one, from the gate point to the opposite side's line through the middle. The target goes straight in,
#   aiming at the middle, or along the line past the gate point when it comes in steeper.
# - Anywhere else (more to the side, or behind): the target heads for the join point, where the steepest straight
#   path crosses the red line, turned aside by TURN_FACTOR times the angle it still has to come round (seen from the
#   join point) to be in line with that path. The heading depends only on that angle, not on how far the target is,
#   so a path has the same shape at every distance, like a logarithmic spiral: nearly straight far away, bending more
#   and more near the join point, and arriving in line with the steepest straight path. Along it
#   sin(TURN_FACTOR * angle) stays proportional to distance^TURN_FACTOR (`k`), and the curvature is
#   (1 + TURN_FACTOR) * sin(TURN_FACTOR * angle) / distance. Close to the join point (JOIN_DISTANCE_FACTOR chunk
#   radii), within the margin of the steepest straight path, the target goes straight in past the gate point, as in
#   the straight zone, if that is no steeper than the steepest straight path; if it is, it keeps turning until the
#   join point, and past it goes straight to the opposite side's line.
# Returns [direction, curvature, direction to the centre of the bend, k, distance to the join point, the distance to
# it where the turned aim hands over to the straight path]; the curvature is 0 on a straight path.
func _pathAt(off: Vector2, entry) -> Array:
	var axis = Vector2(0, -1).rotated(global_rotation)
	var lateral = axis.rotated(PI / 2)
	var p = Vector2(off.dot(lateral), off.dot(axis)) # across, and ahead of the middle of the rotors / claws
	var half = entry[1]
	if abs(p.x) <= half and p.y <= 0.0:
		var inward = Vector2(- p.x, - _clearance).normalized()
		return [lateral * inward.x + axis * inward.y, 0.0, Vector2(), 0.0, 0.0, 0.0]
	var gate = entry[3] + _radius
	var margin = min(_radius, half / 2.0)
	var s = sign(p.x)
	var opposite = - s * (half - margin) # the opposite side's line, moved in by the margin, through the middle
	var inside = s * (half - margin) # the gate point, moved in by the margin
	var e = Vector2(opposite - inside, - gate).normalized() # along the steepest straight path, inwards
	var join = Vector2(opposite + (inside - opposite) * entry[2] / gate, entry[2])
	var w = p - join
	var d = w.length()
	var straight = p.y > 0.0 and (s * p.x <= half - margin or s * p.x <= s * (opposite + (inside - opposite) * p.y / gate))
	var aim = null
	if not straight and s != 0.0 and p.y > 0.0 and w.dot(e) > - JOIN_DISTANCE_FACTOR * _radius and abs(e.x * p.y - e.y * (p.x - opposite)) < margin:
		# straight in past the gate point if that is no steeper than the steepest straight path; if it is, the target
		# keeps turning until the join point, and only past it goes straight to the opposite side's line
		var past = inside + (inside - p.x) * gate / (p.y - gate) if p.y > gate else opposite
		if s * past >= s * opposite:
			aim = Vector2(past, 0.0)
		elif w.dot(e) >= 0.0:
			aim = Vector2(opposite, 0.0)
	if not straight and aim == null and d < 0.001:
		aim = Vector2(opposite, 0.0)
	if straight or aim != null:
		if aim == null:
			if s == 0.0 or p.y <= gate or s * p.x * gate / p.y <= half - margin:
				aim = Vector2()
			else:
				aim = Vector2(inside + (inside - p.x) * gate / (p.y - gate), 0.0)
		var to = aim - p
		var dir = to.normalized() if to.length() > 0.001 else Vector2(0, -1)
		return [lateral * dir.x + axis * dir.y, 0.0, Vector2(), 0.0, 0.0, 0.0]
	var o = - e # the steepest straight path, outwards
	var n = Vector2(- e.y, e.x) # across it, away from the middle
	if n.x * s < 0:
		n = - n
	var r = w / d
	var angle = atan2(max(0.0, r.dot(n)), r.dot(o))
	var turn = TURN_FACTOR * angle
	var growing = - sin(angle) * o + cos(angle) * n # the way the angle grows
	var t = - cos(turn) * r - sin(turn) * growing
	var centre = t.dot(n) * o - t.dot(o) * n # the heading turns from across the path towards along it
	var k = sin(turn) / pow(d, TURN_FACTOR)
	# where the target comes within the margin of the steepest straight path, and goes on along it
	var lo = 0.05 * _radius
	var hi = d
	for i in 30:
		var mid = (lo + hi) / 2.0
		if mid * sin(asin(min(1.0, k * pow(mid, TURN_FACTOR))) / TURN_FACTOR) > margin:
			hi = mid
		else:
			lo = mid
	return [lateral * t.x + axis * t.y, (1.0 + TURN_FACTOR) * sin(turn) / d, lateral * centre.x + axis * centre.y, k, d, lo]

# The speed a fed target is pulled at: the feed's (feed times the length of feedVelocity), plus the game's own pull
# where that points in too (ahead of the dock slot), so never slower than the game would take it.
func _inwardSpeed() -> float:
	var axis = Vector2(0, -1).rotated(global_rotation)
	var fromSlot = target.global_position - areaDockSlot.global_position
	var gamePull = (fromSlot.normalized() * clamp(fromSlot.length() / easeDistance, 0, 1) * maxVelocity).dot(axis)
	return feed * feedVelocity.length() + max(0.0, gamePull)

# The arm's strength on a fed target moving at `speed` relative to the hull, as an acceleration relative to the hull:
# what the game's formula gives at a speed difference of that speed plus maxVelocity plus the feed (the most _pullTo
# asks of it), no more than maxThrust and the power limit allow at that speed (see _cost), weakened as a worn or
# overheated arm is on average (see _updateTurnLimit).
func _strengthAt(speed: float) -> float:
	var mass = target.mass
	var vadj = clamp((speed - maxVelocity) / (maxVelocityConsidered - maxVelocity), 0, 1)
	var f = min(_maxThrust, lerp(max(thrust, mass * targetMassThrust), fullThrust, vadj) * (speed + maxVelocity + feed * feedVelocity.length()) / easeDistance)
	var pl = getPowerLimit() * 1000.0
	if pl > 0 and powerDraw > 0:
		f = min(f, pl * 10.0 / (powerDraw * max(stallDrawVelocityEquivalent, speed)))
	var weakening = (1.0 + wearCache) / 2.0 * overheatCache if damageModel else 1.0
	return f * weakening * (1.0 / mass + 1.0 / ship.mass)

# Whether a circle (`shape`, or one as big as the room the red line keeps: _clearance,
# CHUNK_RADIUS_CLEARENCE_FACTOR chunk radii), moved in a straight line from `from` to `to`, touches the ship's hull
# (the ship's own collision shapes) anywhere on the way, the start included.
func _hitsHull(from: Vector2, to: Vector2, shape = null) -> bool:
	var circle = _sweep if shape == null else shape
	var start = Transform2D(0.0, from)
	for owner in ship.get_shape_owners():
		if not ship.is_shape_owner_disabled(owner):
			var xf = ship.global_transform * ship.shape_owner_get_transform(owner)
			for i in ship.shape_owner_get_shape_count(owner):
				if circle.collide_with_motion(start, to - from, ship.shape_owner_get_shape(owner, i), xf, Vector2()):
					return true
	return false

# The original pull, with the same thrust, towards what _outside() gives instead of the dock slot. `rel` is the ship's
# velocity at the target (see _shipVelocityAt) relative to the target's. Returns the impulse before its cost (see
# _cost). The mod holds the target against the ship's motion: it works out the force the target needs and has the
# game's formula give it, by choosing the speed difference that makes the formula give that force.
# - What the target should do relative to the hull:
#   - Feeding (_way, see _pathAt): move along its path at the speed the pull in goes at (_inwardSpeed), but no faster
#     than the bend and the ship's turn leave room for in the arm's strength (see _roomFor): the bend's pull towards
#     its centre (the speed squared times the curvature; a bend tightens towards its end, so that is the tightest
#     curvature the target reaches while the arm slows it down to the speed that allows) and the turn's sideways throw.
#     The bend's pull is added to what the target needs. Feeding, the strength is FEED_STRENGTH_SHARE of what the arm
#     has at the target's speed (_strengthAt), at the speed it is about to move at; otherwise its spare strength at
#     rest relative to the hull.
#   - A place to hold the target at (the dock slot, a closed beak's hold point): the speed _parkVelocity wants. A place
#     only to be passed on the way (_passThrough: straight forward): maxVelocity towards it, cut by the turn's throw.
#   - Whichever it is, never faster than a hit on the hull could be without the game counting it as an impact, where
#     the target can reach the hull (see _hitSpeed).
#   - Either way the target needs RESPONSE_RATE times the difference between that speed and its own.
# - What the ship's motion asks of it:
#   - The point of the hull under the target accelerates with the ship (_shipAccel, measured by _measureShip) and is
#     pulled towards the ship's centre as the ship turns (its turning speed squared times the distance). A target
#     moving relative to a turning hull is also thrown sideways (twice the turning speed times its speed). The target
#     needs all of that too.
#   - The ship's turning acceleration is left out, and so is the way the ship turns when the arm pushes it back at the
#     target: the ship's own control holds its heading against the arm, so a measured turning acceleration is mostly
#     that tug of war, and allowing for it pushes the target the wrong way. The turning speed itself is read as it
#     is, not worked out from changes, so its two terms above follow the ship at once.
#   - Pushing the target pushes the ship back (1 over its mass, see _forceFor); the force allows for it.
#   - The force is never more than the game's own pull could give at the target's speed relative to the hull: the
#     speed difference stays within that speed plus maxVelocity, plus feed times the length of feedVelocity while
#     feeding (the game's feed adds that much). Beyond that the ship moves faster than the arm can follow, and the
#     target falls behind until the ship's motion eases. Not feeding, the pull back towards the arm base gets the
#     arm's strength first, since the game lets go once the arm runs out of reach, so the target drifts out as slowly
#     as the arm allows; feeding, the push across the path does, so the target slows down on its path instead of
#     leaving it near the rotors / claws.
func _pullTo(side: Vector2, rel: Vector2, delta) -> Vector2:
	var mass = target.mass
	var push = max(thrust, mass * targetMassThrust) / mass / easeDistance
	var vadj = clamp((rel.length() - maxVelocity) / (maxVelocityConsidered - maxVelocity), 0, 1)
	var force = lerp(max(thrust, mass * targetMassThrust), fullThrust, vadj)
	var moving = - rel # the target's velocity relative to the hull under it
	var r = target.global_position - ship.global_position
	var spin = ship.angular_velocity
	var hull = _shipAccel - r * spin * spin
	var thrown = Vector2(- moving.y, moving.x) * 2.0 * spin
	# what is left of the arm's strength (at rest relative to the hull) once the target is held against the ship
	var spare = max(0.0, push * maxVelocity - hull.length())
	var feeding = feed > 0
	# what the target's own movement may use of the arm's strength: feeding, FEED_STRENGTH_SHARE of it at the target's
	# speed, and to brake down to the speed of a hit, of it at the slower of the two (the formula weakens as it slows,
	# the power limit as it speeds up)
	var share = BRAKE_SHARE * spare
	var brake = share
	if feeding:
		var now = moving.length()
		share = max(0.0, FEED_STRENGTH_SHARE * _strengthAt(now) - hull.length())
		brake = max(0.0, FEED_STRENGTH_SHARE * min(_strengthAt(_hitSpeedBare()), _strengthAt(now)) - hull.length())
	var u
	var bend = Vector2()
	var cap = rel.length() + maxVelocity
	if _way != null:
		var along = max(0.0, moving.dot(_way[0]))
		# how far the target goes while the arm slows it down: its lag behind the speed wanted, then the braking
		var slowing = along / RESPONSE_RATE + along * along / (2.0 * max(share, 0.001))
		var tightest = 0.0
		if _way[1] > 0.0:
			tightest = max(_way[1], (1.0 + TURN_FACTOR) * _way[3] * pow(max(_way[5], _way[4] - slowing), TURN_FACTOR - 1.0))
		var speed = min(min(_inwardSpeed(), _hitSpeed(brake, true)), _roomFor(tightest, abs(spin), share))
		# the bend and the turn's throw within the arm's strength at the speed it is about to move at
		var then = max(0.0, FEED_STRENGTH_SHARE * _strengthAt(speed) - hull.length())
		u = _way[0] * min(min(_inwardSpeed(), _hitSpeed(brake, true)), _roomFor(tightest, abs(spin), then))
		bend = _way[2] * along * along * _way[1]
		cap += feed * feedVelocity.length()
	elif _passThrough:
		u = - side.normalized() * min(min(maxVelocity, _hitSpeed(brake, feeding)), _roomFor(0.0, abs(spin), share))
	else:
		u = _parkVelocity(side, spare, spin)
	var f = _forceFor(hull + thrown + bend + (u - moving) * RESPONSE_RATE, mass)
	var vd = f * easeDistance / force
	if vd.length() > cap:
		var first = Vector2()
		if _way != null:
			first = vd - _way[0] * vd.dot(_way[0])
		else:
			var back = global_position - target.global_position
			if back.length() > 0.001 and vd.dot(back) > 0.0:
				first = back.normalized() * vd.dot(back.normalized())
		vd = _shorten(vd, cap, first)
	return vd.normalized() * min(_maxThrust, force * vd.length() / easeDistance) * delta

# The fastest a target can move along a path whose curvature is `curve` while the ship turns at `spin`, with `spare`
# (an acceleration) of the arm's strength for the bend's pull (the speed squared times the curvature) and the turn's
# sideways throw (twice the turning speed times the speed).
func _roomFor(curve: float, spin: float, spare: float) -> float:
	if curve > 0.0:
		return (sqrt(spin * spin + curve * spare) - spin) / curve
	if spin > 0.0001:
		return spare / (2.0 * spin)
	return INF

# `vd` shortened to `cap`, keeping its part `first` (a part of vd) whole as far as the cap allows and giving the rest
# what is left; plain shortening if `first` is nothing.
func _shorten(vd: Vector2, cap: float, first: Vector2) -> Vector2:
	if first.length() < 0.001:
		return vd.normalized() * cap
	var kept = first.normalized() * min(first.length(), cap)
	var rest = vd - first
	var room = sqrt(max(0.0, cap * cap - kept.length_squared()))
	return kept + (rest.normalized() * min(rest.length(), room) if rest.length() > 0.001 else Vector2())

# The fastest a target may move relative to the hull where it is, with `brake` (an acceleration) of the arm's strength
# to brake with (see _pullTo). From the front of the rotors / claws on (_toFront), where it can reach the hull (in the
# opening, the hold behind it, beside the hull), the speed of a hit (_hitSpeedBare). Ahead of that it may go faster, as
# long as `brake` can slow it down to that speed by the front of the rotors / claws. With `lead`, that much less as the
# target follows the speed wanted RESPONSE_RATE per second behind: braking, it runs brake / RESPONSE_RATE faster than
# wanted, and would reach the front that much faster than a hit may be.
func _hitSpeed(brake: float, lead = false) -> float:
	var bare = _hitSpeedBare()
	if _toFront <= 0.0:
		return bare
	return sqrt(bare * bare + 2.0 * brake * _toFront) - (brake / RESPONSE_RATE if lead else 0.0)

# The speed of a hit on the hull with HIT_ENERGY_SHARE of the energy the game counts as an impact (IMPACT_ENERGY_LIMIT;
# the lighter of the target and the ship counting, as in the game), so nothing on the ship is damaged by it, whatever
# the ship and its equipment.
func _hitSpeedBare() -> float:
	return sqrt(HIT_ENERGY_SHARE * IMPACT_ENERGY_LIMIT * IMPACT_ENERGY_DIVISOR / min(target.mass, ship.mass))

# The speed (relative to the hull) the mod wants a target to move at to come to rest at a place, from its offset from
# that place (`off`): towards it, slowing down a quarter of RESPONSE_RATE per second of distance near it, so it arrives
# without overshooting; never faster than maxVelocity, the game's own, or than _hitSpeed allows; never faster than it
# can brake from within BRAKE_SHARE of the arm's spare strength (`spare`, an acceleration), and, while the ship turns
# (`spin`), never so fast that the sideways throw of the turn (twice the turning speed times the speed) takes more than
# that share.
func _parkVelocity(off: Vector2, spare: float, spin: float) -> Vector2:
	var d = off.length()
	if d < 0.001:
		return Vector2()
	var share = BRAKE_SHARE * spare
	var speed = min(min(maxVelocity, _hitSpeed(share)), min(d * RESPONSE_RATE / 4.0, sqrt(2.0 * share * d)))
	if abs(spin) > 0.0001:
		speed = min(speed, share / (2.0 * abs(spin)))
	return - off / d * speed

# The force on a target of mass `mass` that gives it the acceleration `want` relative to the hull under it: the ship
# gets the opposite force, which moves it back by 1 over its mass, so the force solves (1/mass + 1/ship's mass) f =
# want.
func _forceFor(want: Vector2, mass: float) -> Vector2:
	return want / (1.0 / mass + 1.0 / ship.mass)

# How far in from the dock slot a target is held while the ship turns or brakes (_closer, 0 to 1; see _outside):
# - In proportion to the ship's turning speed: all the way in at CLOSER_FULL_SHARE of the fastest turn the arm can hold
#   the target through at the dock slot. Held closer, the turn pulls it outwards less (its turning speed squared times
#   its distance from the ship's centre), and the turn's changes swing it less, so the arm keeps it through faster
#   turns. That turn rate is the square root of the arm's strength there (what the game's formula gives at a speed
#   difference of maxVelocity, a share 1/mass + 1/ship's mass of it moving the target relative to the hull) over the
#   dock slot's distance from the ship's centre.
# - Plus, in proportion to the ship's backward acceleration (its measured acceleration, _shipAccel, along the arm from
#   the dock slot towards the arm base): all the way in at CLOSER_FULL_SHARE of the arm's strength. That leaves the
#   target out in front of the ship, the way the turn pulls it, so the two add up; held closer, it has more of the
#   arm's reach to spare before the game lets go of it (at two arm lengths from the arm base, DockingArm.gd
#   _physics_process). Accelerating forwards doesn't bring it in: that pushes it towards the ship, where it needs room
#   ahead of the intake.
# _closer goes in at once and back out within CLOSER_RELEASE_TIME (`delta` is the frame's). A target of
# CLOSER_MASS_LIMIT or more stays at the dock slot.
func _updateCloser(delta):
	if not Tool.ov(target) or target.mass >= CLOSER_MASS_LIMIT:
		_closer = 0.0
		return
	var strength = _strength(target.mass)
	var distance = areaDockSlot.global_position.distance_to(ship.global_position)
	var turning = abs(ship.angular_velocity) / (CLOSER_FULL_SHARE * sqrt(strength / distance)) if distance > 0.0 else 0.0
	var out = (areaDockSlot.global_position - global_position).normalized()
	var backwards = max(0.0, - _shipAccel.dot(out)) / (CLOSER_FULL_SHARE * strength)
	var want = clamp(turning + backwards, 0.0, 1.0)
	_closer = want if want > _closer else max(want, _closer - delta / CLOSER_RELEASE_TIME)

# The arm's strength on a target of mass `mass`, at rest relative to the hull: what the game's formula gives at a speed
# difference of maxVelocity (never more than the arm's maxThrust), as the acceleration it gives the target relative to
# the hull (a share 1/mass + 1/ship's mass of the force, see _forceFor).
func _strength(mass: float) -> float:
	return min(_maxThrust, max(thrust, mass * targetMassThrust) * maxVelocity / easeDistance) * (1.0 / mass + 1.0 / ship.mass)

# The fastest steady turn the arm can hold its target through where it is now (_turnLimit), within TURN_SHARE of its
# strength: the turn pulls the target outwards by its turning speed squared times its distance from the ship's centre.
# A worn or overheated arm pulls weaker on average (see _cost), so its limit is lower. As a light target is held closer
# while the ship turns (see _updateCloser), its distance shrinks and the limit rises.
func _updateTurnLimit():
	var r = target.global_position.distance_to(ship.global_position)
	if r < 0.001:
		return
	var weakening = (1.0 + wearCache) / 2.0 * overheatCache if damageModel else 1.0
	_turnLimit = sqrt(TURN_SHARE * _strength(target.mass) * weakening / r)

# The fastest turn, either way, that keeps the game's lock on the target, within LOCK_TURN_SHARE of it: the game lets go
# of a target that moves relative to the dock slot faster than maxVelocity plus (maxVelocityConsidered - maxVelocity)
# for each (conDist - maxDist) it is nearer than maxDist to the dock slot (DockingArm.gd _physics_process, pdv), and a
# turn swings the dock slot, far ahead of the ship's centre, faster than anything else on the ship. A turn rate w moves
# the dock slot by w times `b` relative to the target, so the target's velocity relative to the dock slot is a - w b:
# - Before the arm reaches the target (`grabbed` false, nodeArm.hasGrab()), nothing pulls it, so a turn leaves it where
#   it is: `a` is its velocity relative to the ship's own, `b` comes from the dock slot's offset from the ship's centre.
# - Once the arm pulls it, the mod moves it with the hull under it (see _pullTo): `a` is its velocity relative to that
#   hull, `b` comes from the dock slot's offset from the target. Just after the reach, while the target still moves fast
#   relative to the hull, that keeps the turn slow; once it moves with the hull, the turn the arm can hold it through
#   (_updateTurnLimit) is the lower limit wherever the arm holds or feeds it.
# The speed alone doesn't keep the lock: the game also lets go of a target more than maxDist from the dock slot, and a
# turn that swings the dock slot away from a target that doesn't move with the hull carries it there. So the target
# also moves away from the dock slot no faster than RESPONSE_RATE / 4 times how far it is from maxDist (the rule
# _parkVelocity comes to rest by): it nears that distance but doesn't reach it. That counts with the target keeping its
# velocity through the turn, as before the arm reaches it: once the arm pulls it, it takes the pull a while to bring the
# target up to the hull's speed. It holds before the arm reaches the target, and after while the target is farther from
# the dock slot than `inner`, the farthest the mod moves a target to (the opening): nearer, the target moving away from
# the dock slot is the mod's own feed, and the opening is within the lock. The cap is the same both ways, so the turn
# that brings the dock slot nearer is limited too; where even no turn keeps the target that slow, the ship doesn't
# turn. INF where the target already moves too fast for any turn to keep the lock, and the distance doesn't limit it.
func _lockTurnLimit(grabbed: bool, inner: float) -> float:
	var slot = areaDockSlot.global_position
	var off = target.global_position - slot
	var d = off.length()
	var allowed = maxVelocity + (maxDist - d) / (conDist - maxDist) * (maxVelocityConsidered - maxVelocity)
	var tv = target.linear_velocity
	var v = tv if tv != null else Vector2()
	# the target's velocity relative to the ship's own, and the dock slot's offset from the ship's centre turned a
	# quarter: before the arm reaches the target (and for the distance after), a - w b
	var a = v - ship.linear_velocity
	var r = slot - ship.global_position
	var b = Vector2(- r.y, r.x)
	var sa = a
	var sb = b
	if grabbed:
		sa = v - _shipVelocityAt(target.global_position)
		r = slot - target.global_position
		sb = Vector2(- r.y, r.x)
	var bb = sb.length_squared()
	var limit = INF
	var rest = sa.length_squared() - allowed * allowed
	if allowed > 0.0 and rest < 0.0 and bb > 0.0:
		# |sa - w sb| reaches `allowed` at w = (sa.sb - root) / bb below 0 and at w = (sa.sb + root) / bb above it
		var ab = sa.dot(sb)
		var root = sqrt(ab * ab - bb * rest)
		limit = min(root - ab, root + ab) / bb
	if d > 0.0 and (not grabbed or d > inner):
		# the speed away from the dock slot, (a - w b).u, reaches RESPONSE_RATE / 4 x (maxDist - d) at w = edge; the
		# turns beyond it on one side are too fast (above it where b.u < 0, below it where b.u > 0)
		var u = off / d
		var bu = b.dot(u)
		if bu != 0.0:
			var edge = (a.dot(u) - RESPONSE_RATE / 4.0 * (maxDist - d)) / bu
			limit = min(limit, max(0.0, edge if bu < 0.0 else - edge))
	return LOCK_TURN_SHARE * limit

# Measures the ship's acceleration over the last frame (`delta`), from the change in its velocity, leaving out what the
# mod's own last impulse did to it (the ship got the opposite of it), so only the rest counts: its thrusters, knocks,
# another arm. Allowing for its own push too, the mod would push harder for every push it gave (an earlier version did,
# and flung targets away). Smoothed over ACCEL_SMOOTHING.
func _measureShip(delta):
	var velocity = ship.linear_velocity
	if _shipSeen:
		var accel = (velocity - _lastShipVelocity) / delta + _lastImpulse / ship.mass / delta
		_shipAccel = _shipAccel.linear_interpolate(accel, clamp(delta / ACCEL_SMOOTHING, 0.0, 1.0))
	_lastShipVelocity = velocity
	_shipSeen = true
	_lastImpulse = Vector2()

# What the game's own pull costs (DockingArm.gd), for an impulse of size `scalar`: the energy it
# draws, capped by the arm's power limit; wear, which grows with the square of the power used; and
# the weakening of a worn or overheated arm. The last two only where the game applies them
# (damageModel, set for the salvage arm), with the game's own chance per frame (wearChance).
# Returns the size of the impulse that is actually delivered.
func _cost(scalar: float, rel: Vector2, delta) -> float:
	var p = scalar * powerDraw * max(stallDrawVelocityEquivalent, rel.length()) / 10
	if p <= 0:
		return 0.0
	var pl = getPowerLimit() * 1000.0
	var pg = ship.drawEnergy(min(p, pl * delta) if pl > 0 else p)
	_drawn = pg
	if damageModel:
		if randf() < wearChance:
			var wpd = pow((pg / delta) / powerLimit, 2) * delta * powerLimit if powerLimit else pg
			ship.changeSystemDamage(key, "wear", wpd * powerWearRatio / wearChance, getDamageCapacity("wear"))
		scalar = lerp(scalar * randf(), scalar, wearCache) * overheatCache
	return scalar * pg / p

# The ship's velocity at `point`, as a point fixed to the ship: its own velocity plus what its turning
# adds there. The game's pull measures the target against its dock slot instead, 33.75 m ahead of the
# arm base; when the ship turns, that point moves far faster than a target close to the ship, and a
# target pulled to match it is flung away.
func _shipVelocityAt(point: Vector2) -> Vector2:
	var r = point - ship.global_position
	return ship.linear_velocity + Vector2(- r.y, r.x) * ship.angular_velocity

# Runs before the original _physics_process. Does nothing for a ship the mod does not cover (see
# _entry), so the game's own handling applies.
# While the mod pulls the target (see _outside), the original pull is switched off (maxThrust 0) and
# replaced by _pullTo, which costs what the game's pull would (_cost): energy, wear and weakening. From the moment the
# arm locks on, the ship's turn is limited to what the arm can hold the target through (_updateTurnLimit) and to what
# keeps the game's lock on it (_lockTurnLimit).
func _physics_process(delta):
	if not _active or delta <= 0:
		return
	_turnLimit = INF
	_measureShip(delta)
	_updateCloser(delta)
	var entry = _entry()
	if entry == null:
		maxThrust = _maxThrust
		return
	var side = _outside(entry)
	maxThrust = _maxThrust if side == null else 0.0
	if side != null and enabled and not hardLocked and Tool.claim(ship):
		if Tool.claim(target):
			# from the lock on, the frame the game locks on included, while the arm still reaches for the target too
			if locked or _locksOn():
				var grabbed = locked and nodeArm.hasGrab()
				_updateTurnLimit()
				_turnLimit = min(_turnLimit, _lockTurnLimit(grabbed, areaDockSlot.global_position.distance_to(entry[0])))
				# the pull waits for the arm to reach the target, as the game's does
				if grabbed:
					var tv = target.linear_velocity
					var rel = _shipVelocityAt(target.global_position) - (tv if tv != null else Vector2())
					var impulse = _pullTo(side, rel, delta)
					_drawn = 0.0
					if impulse.length() > 0:
						impulse *= _cost(impulse.length(), rel, delta) / impulse.length()
					target.apply_central_impulse(impulse)
					ship.apply_impulse(target.global_position - ship.global_position, - impulse)
					_lastImpulse = impulse
					call_deferred("_showPower")
			Tool.release(target)
		Tool.release(ship)

# Whether the game locks the arm on its target in this physics frame, in its _physics_process, which runs right after
# the mod's (DockingArm.gd: dv 0, the arm fully out): the target no farther than maxDist from the dock slot, nearer the
# faster it moves relative to the dock slot (by the ship's velocity there, which the game measures as the dock slot's
# change of place), and within two arm lengths of the arm base. So the turn limit starts in the frame of the lock, not
# a frame later, as the flight computer reads it in the next frame (see Ship.gd) and a turn of a frame at full speed
# could carry a target locked on at the edge out of the lock.
func _locksOn() -> bool:
	if engagement < 1.0:
		return false
	var slot = areaDockSlot.global_position
	var tv = target.linear_velocity
	var rvel = (tv if tv != null else Vector2()) - _shipVelocityAt(slot)
	var far = (slot.distance_to(target.global_position) - maxDist) / (conDist - maxDist)
	var fast = max(0.0, rvel.length() - maxVelocity) / (maxVelocityConsidered - maxVelocity)
	var reach = 2.0 * scale.x * nodeArm.scale.x * nodeArm.armLength
	return far + fast <= 0.0 and target.global_position.distance_to(global_position) <= reach

# The arm's power, which its OMS entry shows (hud/SystemList.gd, through ship-ctrl.gd's status of the system): the
# game's _physics_process, which runs right after the mod's, sets it from what its own pull drew this frame
# (DockingArm.gd: power = newPower / 1000), nothing while the mod pulls. A deferred call runs once every physics
# callback of the step is done, so it shows what the mod's pull drew instead, as the game's formula would.
func _showPower():
	power = clamp(_drawn / 1000, 0, 1)
