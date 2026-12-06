extends AudioStreamPlayer

# The pings the slider "LIDAR ping boost" plays while it has the focus, so the boost sounds as it will in flight: a
# sequence of pings from contacts at these distances, as fractions of the LIDAR's range: at its edge (the game's
# loudest ping), halfway, and close (the quietest). Between two pings there are LOUDER_PING_DEMO_GAP seconds of
# silence, and a sequence starts every LOUDER_PING_DEMO_INTERVAL seconds.
const LOUDER_PING_DEMO_RANGES = [1.0, 0.5, 0.1]
const LOUDER_PING_DEMO_GAP = 0.25
const LOUDER_PING_DEMO_INTERVAL = 3.0

const LidarLouderPing = preload("res://LidarLouderPing/Shared.gd")

# The game's LIDAR scene, whose ping, its Bleep node, the demo plays: the same sound on the same bus, the one most
# ships' ping uses, read from the scene without instancing it.
const _LIDAR_SCENE = "res://hud/components/LIDAR.tscn"
const _BLEEP_NODE = "Bleep"

var _next = 0 # the next ping, an index into LOUDER_PING_DEMO_RANGES
var _due = 0.0 # when it plays, in seconds of real time (_now)

# The demo is a child of its slider (SettingsScreen.gd). Without the game's ping, it stays silent.
func _ready():
	_copyBleep()
	set_process(false)
	var slider = get_parent()
	slider.connect("focus_entered", self, "_onFocusEntered")
	slider.connect("focus_exited", self, "_onFocusExited")

func _copyBleep():
	var scene = load(_LIDAR_SCENE)
	if not (scene is PackedScene):
		return
	var state = scene.get_state()
	for node in state.get_node_count():
		if state.get_node_name(node) != _BLEEP_NODE:
			continue
		for property in state.get_node_property_count(node):
			match state.get_node_property_name(node, property):
				"stream":
					stream = state.get_node_property_value(node, property)
				"bus":
					bus = state.get_node_property_value(node, property)
		return

# From the first ping as soon as the slider gets the focus, until it loses it (also when the screen closes or switches
# tabs, which takes the focus away).
func _onFocusEntered():
	_next = 0
	_due = _now()
	set_process(stream != null)

func _onFocusExited():
	set_process(false)

# Each ping waits for the previous one to end (the sound is never longer than the stream: a demo ping plays at pitch 1
# or higher) plus LOUDER_PING_DEMO_GAP. The time is real time, so bullet time, which slows the game's, doesn't slow it.
func _process(_delta):
	var count = LOUDER_PING_DEMO_RANGES.size()
	if count == 0 or not get_parent().has_focus():
		set_process(false)
		return
	var now = _now()
	if now < _due:
		return
	var spacing = stream.get_length() + LOUDER_PING_DEMO_GAP
	_playAt(LOUDER_PING_DEMO_RANGES[_next])
	_next += 1
	if _next < count:
		_due = now + spacing
	else:
		_next = 0
		_due = now + max(LOUDER_PING_DEMO_INTERVAL - (count - 1) * spacing, spacing)

# Plays the ping as the game's LIDAR plays it for a contact at `fraction` of its range (hud/LIDAR.gd _physics_process,
# with w 1 at the LIDAR and 0 at its range), through the mod's bus with the boost the slider holds now. The pitch is
# not scaled by the game's speed, as the LIDAR's player (sfx/PitchAdjustedAudio.gd) does, so it sounds as at full speed.
func _playAt(fraction: float):
	LidarLouderPing.route(self, LidarLouderPing.boostDb())
	var w = 1 - clamp(fraction, 0, 1)
	pitch_scale = max(1 + 0.5 * w, 0.1)
	volume_db = w * -30 - 10
	play()

func _now() -> float:
	return OS.get_ticks_msec() / 1000.0
