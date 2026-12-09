extends Node

func _init(modLoader = null):
	if modLoader != null:
		modLoader.installScriptExtension("res://ArmAltTargetSelection/Code.gd")
		modLoader.installScriptExtension("res://ArmAltTargetSelection/DronePlant.gd") # a workaround: see its header
