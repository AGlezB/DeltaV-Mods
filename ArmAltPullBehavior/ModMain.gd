extends Node

func _init(modLoader = null):
	if modLoader != null:
		modLoader.installScriptExtension("res://ArmAltPullBehavior/Code.gd")
		modLoader.installScriptExtension("res://ArmAltPullBehavior/Ship.gd")
