extends SceneTree

const BOOTSTRAP_SCENE := "res://scenes/bootstrap.tscn"
const GRAYBOX_SCENE := "res://scenes/graybox_village.tscn"
## Camera pitch below the horizon, in degrees, that counts as "elevated".
const MIN_CAMERA_PITCH := 30.0
const MAX_CAMERA_PITCH := 75.0
const MIN_OBSTACLES := 6
const NAVIGATION_TESTS := "res://tests/navigation_tests.gd"

var _failed := false


func _initialize() -> void:
    call_deferred("_run")


func _run() -> void:
    _check_bootstrap()
    if not _failed:
        _check_graybox()
    if not _failed:
        await _check_navigation()
    quit(1 if _failed else 0)


func _fail(message: String) -> void:
    push_error("Smoke: " + message)
    _failed = true


func _check_bootstrap() -> void:
    var scene := _instantiate(BOOTSTRAP_SCENE)
    if scene == null:
        return
    var button := scene.get_node_or_null("Center/Stack/TestButton") as Button
    var status := scene.get_node_or_null("Center/Stack/Status") as Label
    var graybox_button := scene.get_node_or_null("Center/Stack/GrayboxButton") as Button
    var build_label := scene.get_node_or_null("BuildLabel") as Label
    if build_label == null or build_label.text != "build dev":
        _fail("launch build label missing or not 'build dev' outside a CI web build")
        return
    if button == null or status == null or graybox_button == null:
        _fail("launch controls missing")
        return
    button.pressed.emit()
    if status.text != "Input received. The launch scene is working.":
        _fail("button response incorrect")
        return
    var target: Variant = scene.get_script().get_script_constant_map().get("GRAYBOX_SCENE")
    if target != GRAYBOX_SCENE:
        _fail("launch scene does not point at the graybox village")
        return
    scene.queue_free()
    print("PASS: bootstrap scene loads and input signal updates status")


func _check_graybox() -> void:
    var scene := _instantiate(GRAYBOX_SCENE)
    if scene == null:
        return
    var ground := scene.get_node_or_null("Ground") as MeshInstance3D
    var player := scene.get_node_or_null("Player") as Node3D
    var camera := scene.get_node_or_null("CameraRig/Camera3D") as Camera3D
    var obstacles := scene.get_node_or_null("Obstacles")
    var fps_label := scene.get_node_or_null("Hud/Margin/Bar/Info/FpsLabel") as Label
    var back_button := scene.get_node_or_null("Hud/Margin/Bar/BackButton") as Button
    if ground == null or player == null or camera == null or obstacles == null:
        _fail("graybox world nodes missing")
        return
    if fps_label == null or back_button == null:
        _fail("graybox HUD missing")
        return
    var back_target: Variant = scene.get_script().get_script_constant_map().get("BOOTSTRAP_SCENE")
    if back_target != BOOTSTRAP_SCENE:
        _fail("graybox Back does not return to the launch scene")
        return
    if obstacles.get_child_count() < MIN_OBSTACLES:
        _fail("graybox has %d obstacles, expected at least %d" % [obstacles.get_child_count(), MIN_OBSTACLES])
        return
    if not camera.is_current():
        _fail("graybox camera is not the current camera")
        return
    var to_player := player.global_position - camera.global_position
    var pitch := rad_to_deg(asin(-to_player.normalized().y))
    if pitch < MIN_CAMERA_PITCH or pitch > MAX_CAMERA_PITCH:
        _fail("camera pitch %.1f deg is not an elevated view" % pitch)
        return
    var forward := -camera.global_transform.basis.z
    if forward.dot(to_player.normalized()) < 0.99:
        _fail("camera is not aimed at the player")
        return
    if not camera.is_position_in_frustum(player.global_position):
        _fail("player is outside the camera view")
        return
    var half := (ground.mesh as PlaneMesh).size / 2.0
    if absf(player.global_position.x) > half.x or absf(player.global_position.z) > half.y:
        _fail("player is not standing on the ground")
        return
    scene.queue_free()
    print("PASS: graybox village loads with elevated camera, player, ground and %d obstacles" % obstacles.get_child_count())


func _check_navigation() -> void:
    # Load at run time so a script error fails the smoke run instead of
    # silently skipping the navigation tests.
    var script := load(NAVIGATION_TESTS) as GDScript
    if script == null or not script.can_instantiate():
        _fail("navigation tests failed to load: " + NAVIGATION_TESTS)
        return
    var tests: Object = script.new()
    tests.run_unit()
    if tests.failures.is_empty():
        var scene := _instantiate(GRAYBOX_SCENE)
        if scene == null:
            return
        await tests.run_scene(self, scene)
        scene.queue_free()
    for message in tests.failures:
        _fail("navigation: " + message)


func _instantiate(path: String) -> Node:
    var packed := load(path) as PackedScene
    if packed == null:
        _fail("scene could not be loaded: " + path)
        return null
    var scene := packed.instantiate()
    root.add_child(scene)
    return scene
