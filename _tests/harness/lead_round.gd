extends RigidBody2D

# Stub of a mass driver's round (weapons/projectiles/projectile.gd) for the lead suite: what massdriver.gd sets on it
# (shooter, lingeringImpulse), and the push it gets in its first physics frame, as projectile.gd _physics_process gives
# it. No collisions, and no gravity or damping, as the game's rounds fly (the game's project.godot has neither; the
# harness's project has Godot's defaults).

var shooter = null
var lingeringImpulse = null

func _init():
	gravity_scale = 0.0
	linear_damp = 0.0
	angular_damp = 0.0
	collision_layer = 0
	collision_mask = 0
	can_sleep = false

func _physics_process(_delta):
	if lingeringImpulse:
		apply_central_impulse(lingeringImpulse)
		lingeringImpulse = null
