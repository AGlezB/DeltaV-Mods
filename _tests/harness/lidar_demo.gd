extends "res://LidarLouderPing/PingDemo.gd"

# The lidar suite's demo: LidarLouderPing's PingDemo.gd on a clock the suite sets (`clock`, in seconds) instead of real
# time, which records every play() in `played` as [clock, volume_db, pitch_scale, bus] instead of playing it.

var clock = 0.0
var played = []

func _now() -> float:
	return clock

func play(_from = 0.0):
	played.append([clock, volume_db, pitch_scale, bus])
