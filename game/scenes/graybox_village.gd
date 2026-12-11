extends Node3D
## M1-01 graybox village: static primitive layout, elevated camera and an
## on-screen frame-rate readout for measuring performance on real devices.
## No gameplay rules live here.

const BOOTSTRAP_SCENE := "res://scenes/bootstrap.tscn"
## Seconds between frame-rate samples shown on screen.
const SAMPLE_INTERVAL := 1.0
## Samples taken this soon after load or app resume are ignored for "lowest".
const WARMUP := 2.0

@onready var fps_label: Label = %FpsLabel
@onready var back_button: Button = %BackButton

var _since_start := 0.0
var _since_sample := 0.0
var _lowest_fps := -1


func _ready() -> void:
    back_button.pressed.connect(_on_back_pressed)
    _show_fps(roundi(Engine.get_frames_per_second()))


func _process(delta: float) -> void:
    # Clamp so one long frame (e.g. the first after leaving the background)
    # cannot skip the warm-up window by itself.
    _since_start += minf(delta, SAMPLE_INTERVAL)
    _since_sample += delta
    if _since_sample < SAMPLE_INTERVAL:
        return
    _since_sample = 0.0
    var fps := roundi(Engine.get_frames_per_second())
    if _since_start >= WARMUP and (_lowest_fps < 0 or fps < _lowest_fps):
        _lowest_fps = fps
    _show_fps(fps)


func _notification(what: int) -> void:
    # Returning from the background produces a few slow frames that do not
    # reflect steady-state performance; restart the warm-up window.
    if what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN:
        _since_start = 0.0
        _since_sample = 0.0


func _show_fps(fps: int) -> void:
    var lowest := "--" if _lowest_fps < 0 else str(_lowest_fps)
    fps_label.text = "FPS %d  /  lowest %s" % [fps, lowest]


func _on_back_pressed() -> void:
    get_tree().change_scene_to_file(BOOTSTRAP_SCENE)
