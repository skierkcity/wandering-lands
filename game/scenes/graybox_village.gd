extends Node3D
## Graybox village: static primitive layout (M1-01), tap-to-move on the tile
## grid (M1-02) and an on-screen frame-rate readout for device measurements.
##
## Presentation only. Routes come from TileGrid/GridWalker; this script turns
## taps into tiles, interpolates the hero between tiles, follows with the
## camera and shows tap feedback.

const BOOTSTRAP_SCENE := "res://scenes/bootstrap.tscn"
## Seconds between frame-rate samples shown on screen.
const SAMPLE_INTERVAL := 1.0
## Samples taken this soon after load or app resume are ignored for "lowest".
const WARMUP := 2.0
## Hero walking speed in metres (tiles) per second.
const WALK_SPEED := 3.5
## A press that moves further than this many pixels is a drag, not a tap.
const TAP_SLOP := 24.0
## Longest frame step applied to movement, so a hitch cannot teleport the hero.
const MAX_MOVE_DELTA := 0.1
const CAMERA_FOLLOW_RATE := 4.0
const TURN_RATE := 12.0
## Seconds the blocked-tap marker stays visible.
const BLOCKED_MARKER_TIME := 0.8

@onready var fps_label: Label = %FpsLabel
@onready var back_button: Button = %BackButton
@onready var player: Node3D = $Player
@onready var camera_rig: Node3D = $CameraRig
@onready var camera: Camera3D = $CameraRig/Camera3D
@onready var destination_marker: Node3D = %DestinationMarker
@onready var blocked_marker: Node3D = %BlockedMarker

var grid: TileGrid
var walker: GridWalker
## Status of the most recent world tap, or -1 before the first one.
var last_tap_status := -1

var _since_start := 0.0
var _since_sample := 0.0
var _lowest_fps := -1

var _pressing := false
var _press_position := Vector2.ZERO
var _dragged := false

var _stepping := false
var _step_from := Vector3.ZERO
var _step_to := Vector3.ZERO
var _step_progress := 0.0
var _target_yaw := 0.0
var _blocked_marker_left := 0.0


func _ready() -> void:
    back_button.pressed.connect(_on_back_pressed)
    grid = GrayboxVillageLayout.build_grid()
    _add_pick_shapes()
    var start := TileGrid.world_to_tile(player.position)
    if not grid.is_walkable(start):
        push_error("Graybox: player starts on unwalkable tile %s" % start)
    walker = GridWalker.new(grid, start)
    player.position = TileGrid.tile_to_world(start)
    _target_yaw = player.rotation.y
    _show_fps(roundi(Engine.get_frames_per_second()))


func _process(delta: float) -> void:
    var move_delta := minf(delta, MAX_MOVE_DELTA)
    _update_walk(move_delta)
    player.rotation.y = lerp_angle(player.rotation.y, _target_yaw, 1.0 - exp(-TURN_RATE * move_delta))
    camera_rig.position = camera_rig.position.lerp(player.position, 1.0 - exp(-CAMERA_FOLLOW_RATE * move_delta))
    if _blocked_marker_left > 0.0:
        _blocked_marker_left -= delta
        if _blocked_marker_left <= 0.0:
            blocked_marker.visible = false
    _update_fps(delta)


func _unhandled_input(event: InputEvent) -> void:
    # Touch arrives as emulated mouse events (project default). Controls that
    # stop the mouse (the Back button) consume events before they get here.
    var button := event as InputEventMouseButton
    if button != null and button.button_index == MOUSE_BUTTON_LEFT:
        if button.pressed:
            _pressing = true
            _dragged = false
            _press_position = button.position
        elif _pressing:
            _pressing = false
            # A canceled release (e.g. the OS took the touch) or one that ends
            # away from the press is not a tap, even without motion events.
            var moved := button.position.distance_to(_press_position) > TAP_SLOP
            if not _dragged and not moved and not button.canceled:
                tap_world(button.position)
        return
    var motion := event as InputEventMouseMotion
    if motion != null and _pressing and motion.position.distance_to(_press_position) > TAP_SLOP:
        _dragged = true


## Handles a tap at a viewport position: re-target on a reachable tile,
## otherwise leave movement unchanged and show blocked feedback.
func tap_world(screen_position: Vector2) -> void:
    var picked := grid.pick(camera.project_ray_origin(screen_position), camera.project_ray_normal(screen_position))
    if picked == null:
        return
    var route := walker.request_move(picked.tile)
    last_tap_status = route.status
    if route.status == TileGrid.Status.OK:
        blocked_marker.visible = false
        _blocked_marker_left = 0.0
        _show_destination()
    else:
        blocked_marker.position = picked.point + Vector3.UP * 0.05
        blocked_marker.visible = true
        blocked_marker.look_at(camera.global_position)
        _blocked_marker_left = BLOCKED_MARKER_TIME


## Tap picking uses each obstacle's visible triangles so a tap selects what is
## on screen. Blocked tiles still come only from the layout footprints.
func _add_pick_shapes() -> void:
    for obstacle in $Obstacles.get_children():
        if not GrayboxVillageLayout.FOOTPRINTS.has(obstacle.name):
            push_error("Graybox: obstacle %s has no footprint" % obstacle.name)
            continue
        var faces := PackedVector3Array()
        var meshes: Array[Node] = obstacle.find_children("*", "MeshInstance3D", true, false)
        if obstacle is MeshInstance3D:
            meshes.append(obstacle)
        for node in meshes:
            var mesh_instance := node as MeshInstance3D
            faces.append_array(mesh_instance.global_transform * mesh_instance.mesh.get_faces())
        grid.add_pick_shape(GrayboxVillageLayout.FOOTPRINTS[obstacle.name] as Rect2i, faces)


func _update_walk(delta: float) -> void:
    var travel := WALK_SPEED * delta
    while travel > 0.0:
        if not _stepping:
            if not walker.is_moving():
                break
            _begin_step()
        var length := _step_from.distance_to(_step_to)
        var left := length - _step_progress
        if travel < left:
            _step_progress += travel
            travel = 0.0
        else:
            _step_progress = length
            travel -= left
            _stepping = false
        player.position = _step_from.lerp(_step_to, _step_progress / length) if length > 0.0 else _step_to
    if not _stepping and not walker.is_moving():
        destination_marker.visible = false


func _begin_step() -> void:
    _step_from = player.position
    _step_to = TileGrid.tile_to_world(walker.advance())
    _step_progress = 0.0
    _stepping = true
    var direction := _step_to - _step_from
    if direction.length_squared() > 0.0:
        _target_yaw = atan2(-direction.x, -direction.z)


func _show_destination() -> void:
    var arrived := not walker.is_moving() and not _stepping
    destination_marker.visible = not arrived
    destination_marker.position = TileGrid.tile_to_world(walker.destination()) + Vector3.UP * 0.04


func _update_fps(delta: float) -> void:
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
    # Leaving the app (or tab) drops the rest of the route: the hero finishes
    # the step in progress and then waits for a new tap instead of walking on
    # unattended.
    if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
        if walker != null:
            walker.stop()
        _pressing = false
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
