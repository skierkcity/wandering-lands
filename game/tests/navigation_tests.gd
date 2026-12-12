extends RefCounted
## M1-02 navigation tests, run from tests/smoke.gd (CI only runs smoke.gd).
## run_unit() needs no scene; run_scene() checks the graybox village layout
## and simulated taps against a live instance.

const Status := TileGrid.Status

var failures: Array[String] = []


func run_unit() -> void:
    _test_path_around_wall()
    _test_path_around_well()
    _test_blocked_target()
    _test_out_of_bounds()
    _test_start_equals_target()
    _test_unreachable()
    _test_retarget()
    _test_tile_conversion()
    _test_pick_shapes()


## `scene` is an instantiated graybox_village.tscn already in `tree`.
func run_scene(tree: SceneTree, scene: Node) -> void:
    _test_footprints_cover_obstacles(scene)
    _test_pick_obstacle_tops(scene)
    await _test_input(tree, scene)


func _fail(message: String) -> void:
    failures.append(message)


func _pass(message: String) -> void:
    print("PASS: " + message)


# --- Unit tests -------------------------------------------------------------

func _test_path_around_wall() -> void:
    # 5 x 5 grid, wall at x = 2 for z 0..3, gap at z = 4.
    var grid := TileGrid.new(Rect2i(0, 0, 5, 5))
    grid.add_obstacle(Rect2i(2, 0, 1, 4))
    var route := grid.find_route(Vector2i(0, 0), Vector2i(4, 0))
    if not _check_route(grid, route, Vector2i(0, 0), Vector2i(4, 0), "wall detour"):
        return
    if not route.tiles.has(Vector2i(2, 4)):
        _fail("wall detour does not pass through the gap: %s" % [route.tiles])
        return
    _pass("route goes around a wall through its only gap (%d tiles)" % route.tiles.size())


func _test_path_around_well() -> void:
    var grid := GrayboxVillageLayout.build_grid()
    var from := Vector2i(0, -1)
    var to := Vector2i(4, -1)
    var route := grid.find_route(from, to)
    if not _check_route(grid, route, from, to, "well detour"):
        return
    # The straight line would be 5 tiles; the well forces a detour.
    if route.tiles.size() <= 5:
        _fail("well detour is not longer than the blocked straight line: %s" % [route.tiles])
        return
    var long_route := grid.find_route(GrayboxVillageLayout.PLAYER_START, Vector2i(-10, -6))
    if not _check_route(grid, long_route, GrayboxVillageLayout.PLAYER_START, Vector2i(-10, -6), "village crossing"):
        return
    _pass("village routes avoid the well and houses without cutting corners")


func _test_blocked_target() -> void:
    var grid := GrayboxVillageLayout.build_grid()
    for target: Vector2i in [Vector2i(2, -1), Vector2i(-6, -5), Vector2i(1, -2), Vector2i(9, 2)]:
        var route := grid.find_route(GrayboxVillageLayout.PLAYER_START, target)
        if route.status != Status.BLOCKED or not route.tiles.is_empty():
            _fail("target %s should be BLOCKED, got %s" % [target, Status.keys()[route.status]])
            return
    var walker := GridWalker.new(grid, GrayboxVillageLayout.PLAYER_START)
    walker.request_move(Vector2i(2, -1))
    if walker.is_moving() or walker.tile != GrayboxVillageLayout.PLAYER_START:
        _fail("blocked target moved the walker")
        return
    _pass("blocked targets (well, house, fence) are rejected and do not move the hero")


func _test_out_of_bounds() -> void:
    var grid := GrayboxVillageLayout.build_grid()
    var start := GrayboxVillageLayout.PLAYER_START
    for target: Vector2i in [Vector2i(12, 0), Vector2i(-12, 0), Vector2i(0, 12), Vector2i(0, -12), Vector2i(100, -100)]:
        var route := grid.find_route(start, target)
        if route.status != Status.OUT_OF_BOUNDS or not route.tiles.is_empty():
            _fail("target %s should be OUT_OF_BOUNDS, got %s" % [target, Status.keys()[route.status]])
            return
    if grid.find_route(Vector2i(30, 0), start).status != Status.OUT_OF_BOUNDS:
        _fail("out-of-bounds start should be OUT_OF_BOUNDS")
        return
    # Corners of the bounds are still inside.
    if grid.find_route(start, Vector2i(11, -6)).status != Status.OK:
        _fail("edge tile (11, -6) should be reachable")
        return
    _pass("out-of-bounds targets are rejected; edge tiles stay reachable")


func _test_start_equals_target() -> void:
    var grid := GrayboxVillageLayout.build_grid()
    var start := GrayboxVillageLayout.PLAYER_START
    var route := grid.find_route(start, start)
    if route.status != Status.OK or route.tiles != ([start] as Array[Vector2i]):
        _fail("start == target should be OK with a one-tile route, got %s %s" % [Status.keys()[route.status], route.tiles])
        return
    var walker := GridWalker.new(grid, start)
    walker.request_move(start)
    if walker.is_moving() or walker.destination() != start:
        _fail("start == target should leave the walker idle")
        return
    _pass("start == target is OK and leaves the hero idle")


func _test_unreachable() -> void:
    # (4, 4) is a corner tile walled off by its three neighbours.
    var grid := TileGrid.new(Rect2i(0, 0, 5, 5))
    grid.add_obstacle(Rect2i(3, 3, 2, 1))
    grid.add_obstacle(Rect2i(3, 4, 1, 1))
    var route := grid.find_route(Vector2i(0, 0), Vector2i(4, 4))
    if route.status != Status.UNREACHABLE or not route.tiles.is_empty():
        _fail("enclosed tile should be UNREACHABLE, got %s" % Status.keys()[route.status])
        return
    _pass("enclosed walkable tile is UNREACHABLE")


func _test_retarget() -> void:
    var grid := GrayboxVillageLayout.build_grid()
    var start := GrayboxVillageLayout.PLAYER_START
    var walker := GridWalker.new(grid, start)
    if walker.request_move(Vector2i(5, 3)).status != Status.OK:
        _fail("retarget: first target (5, 3) not reachable")
        return
    walker.advance()
    walker.advance()
    var mid := walker.tile
    var remaining := walker.remaining_steps()
    # A rejected tap mid-walk leaves the current route alone.
    walker.request_move(Vector2i(2, -1))
    if walker.destination() != Vector2i(5, 3) or walker.remaining_steps() != remaining:
        _fail("retarget: blocked tap changed the current route")
        return
    var second := walker.request_move(Vector2i(-3, 3))
    if second.status != Status.OK or second.tiles.front() != mid:
        _fail("retarget: new route does not start from the committed tile %s" % mid)
        return
    var visited: Array[Vector2i] = [mid]
    while walker.is_moving():
        visited.append(walker.advance())
    if walker.tile != Vector2i(-3, 3):
        _fail("retarget: walker ended at %s, expected (-3, 3)" % walker.tile)
        return
    var replay := TileGrid.Route.new(Status.OK, visited)
    if not _check_route(grid, replay, mid, Vector2i(-3, 3), "retarget walk"):
        return
    # Tapping the hero's own tile cancels the rest of the route.
    walker.request_move(Vector2i(5, 3))
    walker.advance()
    walker.request_move(walker.tile)
    if walker.is_moving():
        _fail("retarget: tapping the current tile did not stop the walk")
        return
    _pass("re-targeting replans from the committed tile; blocked taps keep the route; own tile stops")


func _test_tile_conversion() -> void:
    var cases := {
        Vector3(0.0, 0.0, 0.0): Vector2i(0, 0),
        Vector3(0.49, 0.0, -0.49): Vector2i(0, 0),
        Vector3(0.5, 0.0, -0.5): Vector2i(1, 0),
        Vector3(-0.51, 2.0, 3.2): Vector2i(-1, 3),
    }
    for point: Vector3 in cases:
        if TileGrid.world_to_tile(point) != cases[point]:
            _fail("world_to_tile(%s) = %s, expected %s" % [point, TileGrid.world_to_tile(point), cases[point]])
            return
    if TileGrid.world_to_tile(TileGrid.tile_to_world(Vector2i(-7, 9))) != Vector2i(-7, 9):
        _fail("tile_to_world/world_to_tile do not round-trip")
        return
    _pass("tile/world conversion uses 1 m tiles centred on whole metres")


func _test_pick_shapes() -> void:
    # A 1 m cube on tile (2, 2) in a 6 x 6 grid; its footprint pads to the
    # whole tile, but picking must follow the cube itself.
    var grid := TileGrid.new(Rect2i(0, 0, 6, 6))
    var footprint := Rect2i(2, 2, 1, 1)
    grid.add_obstacle(footprint)
    var cube := BoxMesh.new()
    cube.size = Vector3(0.6, 1.0, 0.6)
    grid.add_pick_shape(footprint, Transform3D(Basis(), Vector3(2.0, 0.5, 2.0)) * cube.get_faces())
    var origin := Vector3(2.0, 10.0, 8.0)
    var on_top := grid.pick(origin, (Vector3(2.0, 1.0, 2.0) - origin).normalized())
    if on_top == null or not on_top.hit_obstacle or on_top.tile != Vector2i(2, 2):
        _fail("pick shapes: ray at the cube top did not pick the cube")
        return
    # Passes beside the cube (inside its padded tile column) to the ground
    # behind it: the ground tile must be picked.
    # This ray stays at x = 2.42: outside the cube (x <= 2.3) but inside the
    # padded tile column (x <= 2.5), which it crosses below cube height.
    var side_origin := Vector3(2.42, 10.0, 8.0)
    var beside := grid.pick(side_origin, (Vector3(2.42, 0.0, 1.3) - side_origin).normalized())
    if beside == null or beside.hit_obstacle or beside.tile != Vector2i(2, 1):
        _fail("pick shapes: ray past the cube did not reach ground tile (2, 1), got %s" % (beside.tile if beside else "no hit"))
        return
    _pass("picking follows the obstacle's shape, not its padded footprint")


## Route starts and ends where expected, every step goes to a neighbouring
## walkable tile and diagonal steps never cut a blocked corner.
func _check_route(grid: TileGrid, route: TileGrid.Route, from: Vector2i, to: Vector2i, label: String) -> bool:
    if route.status != Status.OK:
        _fail("%s: expected OK, got %s" % [label, Status.keys()[route.status]])
        return false
    if route.tiles.is_empty() or route.tiles.front() != from or route.tiles.back() != to:
        _fail("%s: route does not run from %s to %s: %s" % [label, from, to, route.tiles])
        return false
    for i in route.tiles.size():
        var tile := route.tiles[i]
        if not grid.is_walkable(tile):
            _fail("%s: route enters unwalkable tile %s" % [label, tile])
            return false
        if i == 0:
            continue
        var step := tile - route.tiles[i - 1]
        if maxi(absi(step.x), absi(step.y)) != 1:
            _fail("%s: step %s -> %s is not to a neighbour" % [label, route.tiles[i - 1], tile])
            return false
        if step.x != 0 and step.y != 0:
            var side_a := route.tiles[i - 1] + Vector2i(step.x, 0)
            var side_b := route.tiles[i - 1] + Vector2i(0, step.y)
            if not grid.is_walkable(side_a) or not grid.is_walkable(side_b):
                _fail("%s: diagonal step %s -> %s cuts a corner" % [label, route.tiles[i - 1], tile])
                return false
    return true


# --- Scene tests ------------------------------------------------------------

func _test_footprints_cover_obstacles(scene: Node) -> void:
    var obstacles := scene.get_node("Obstacles")
    var footprints := GrayboxVillageLayout.FOOTPRINTS
    if obstacles.get_child_count() != footprints.size():
        _fail("footprints: %d obstacles but %d footprints" % [obstacles.get_child_count(), footprints.size()])
        return
    var grid := GrayboxVillageLayout.build_grid()
    var expected_blocked := {}
    for obstacle in obstacles.get_children():
        if not footprints.has(obstacle.name):
            _fail("footprints: obstacle %s has no footprint" % obstacle.name)
            return
        var box := _mesh_bounds(obstacle)
        if box.size == Vector3.ZERO:
            _fail("footprints: obstacle %s has no mesh" % obstacle.name)
            return
        # Every tile the visible mesh overlaps (seen from above) must be in
        # the footprint, and the footprint must not reach further.
        var eps := 0.01
        var low := TileGrid.world_to_tile(box.position + Vector3(eps, 0.0, eps))
        var high := TileGrid.world_to_tile(box.end - Vector3(eps, 0.0, eps))
        var overlap := Rect2i(low, high - low + Vector2i.ONE)
        var rect: Rect2i = footprints[obstacle.name]
        if rect != overlap:
            _fail("footprints: %s footprint %s, mesh covers tiles %s" % [obstacle.name, rect, overlap])
            return
        for z in range(rect.position.y, rect.end.y):
            for x in range(rect.position.x, rect.end.x):
                var tile := Vector2i(x, z)
                if not grid.is_blocked(tile):
                    _fail("footprints: %s tile %s is not blocked" % [obstacle.name, tile])
                    return
                expected_blocked[tile] = true
    # Nothing else in the grid is blocked.
    for z in range(grid.bounds.position.y, grid.bounds.end.y):
        for x in range(grid.bounds.position.x, grid.bounds.end.x):
            var tile := Vector2i(x, z)
            if grid.is_blocked(tile) and not expected_blocked.has(tile):
                _fail("footprints: stray blocked tile %s" % tile)
                return
    if not grid.is_walkable(TileGrid.world_to_tile((scene.get_node("Player") as Node3D).global_position)):
        _fail("footprints: player does not start on a walkable tile")
        return
    _pass("blocked tiles exactly cover all %d visible obstacles (%d tiles)" % [obstacles.get_child_count(), expected_blocked.size()])


func _test_pick_obstacle_tops(scene: Node) -> void:
    # A ray from the camera to a roof ridge reaches the ground behind the
    # house; the pick must still report the house as the tapped obstacle.
    var camera := scene.get_node("CameraRig/Camera3D") as Camera3D
    var grid: TileGrid = scene.get("grid")
    var origin := camera.global_position
    var targets := {
        "HouseWest": Vector3(-6.0, 4.1, -5.0),
        "Well": Vector3(2.0, 0.95, -1.0),
        "TreeSouth": Vector3(4.0, 3.0, 9.0),
    }
    for obstacle_name: String in targets:
        var direction := ((targets[obstacle_name] as Vector3) - origin).normalized()
        var picked := grid.pick(origin, direction)
        var rect: Rect2i = GrayboxVillageLayout.FOOTPRINTS[obstacle_name]
        if picked == null or not picked.hit_obstacle or not rect.has_point(picked.tile):
            _fail("pick: tap on top of %s did not select its tiles (%s)" % [obstacle_name, picked.tile if picked else "no hit"])
            return
        if grid.find_route(GrayboxVillageLayout.PLAYER_START, picked.tile).status != Status.BLOCKED:
            _fail("pick: tap on %s is not treated as blocked" % obstacle_name)
            return
    var up := grid.pick(origin, Vector3.UP)
    if up != null:
        _fail("pick: an upward ray should not pick a tile")
        return
    # Regression (review of PR #8): ground just past the west house's corner
    # was swallowed by a padded picking box.
    var behind := grid.pick(origin, (Vector3(-4.0, 0.0, -10.0) - origin).normalized())
    if behind == null or behind.hit_obstacle or behind.tile != Vector2i(-4, -10):
        _fail("pick: visible ground tile (-4, -10) not picked (%s)" % (behind.tile if behind else "no hit"))
        return
    # Every walkable tile centre: either the ground there is picked, or the
    # ray really hits an obstacle on the way and a blocked tile is picked.
    var hidden := 0
    for z in range(grid.bounds.position.y, grid.bounds.end.y):
        for x in range(grid.bounds.position.x, grid.bounds.end.x):
            var tile := Vector2i(x, z)
            if not grid.is_walkable(tile):
                continue
            var picked := grid.pick(origin, (TileGrid.tile_to_world(tile) - origin).normalized())
            if picked == null:
                _fail("pick: no pick for walkable tile %s" % tile)
                return
            if picked.hit_obstacle:
                hidden += 1
                if not grid.is_blocked(picked.tile):
                    _fail("pick: obstacle hit on the way to %s picked unblocked tile %s" % [tile, picked.tile])
                    return
            elif picked.tile != tile:
                _fail("pick: ground ray to %s picked %s" % [tile, picked.tile])
                return
    _pass("picks follow obstacle shapes: roofs, well and crowns block; visible ground (incl. (-4, -10)) routes; %d tile centres hidden behind obstacles" % hidden)


func _test_input(tree: SceneTree, scene: Node) -> void:
    var viewport := scene.get_viewport()
    var camera := scene.get_node("CameraRig/Camera3D") as Camera3D
    var back := scene.get_node("Hud/Margin/Bar/BackButton") as Button
    var walker: GridWalker = scene.get("walker")
    var start := walker.tile
    await tree.process_frame
    await tree.process_frame

    # Tap on the Back button: the button gets it, the world does not.
    var back_pressed := [false]
    back.pressed.disconnect(Callable(scene, "_on_back_pressed"))
    back.pressed.connect(func() -> void: back_pressed[0] = true)
    var back_point := back.get_global_rect().get_center()
    _tap(viewport, back_point, back_point)
    if not back_pressed[0]:
        _fail("input: simulated tap did not reach the Back button at %s" % back_point)
        return
    if walker.is_moving() or scene.get("last_tap_status") != -1:
        _fail("input: tap on the Back button reached the world")
        return

    # Drag across the world: not a tap.
    var target := Vector2i(0, 6)
    var target_point := camera.unproject_position(TileGrid.tile_to_world(target))
    _tap(viewport, target_point, target_point + Vector2(120.0, 0.0))
    if walker.is_moving() or scene.get("last_tap_status") != -1:
        _fail("input: a drag was treated as a tap")
        return

    # Release far from the press with no motion event in between: not a tap.
    _tap(viewport, target_point, target_point + Vector2(173.0, 0.0), false)
    if walker.is_moving() or scene.get("last_tap_status") != -1:
        _fail("input: a press and release 173 px apart was treated as a tap")
        return

    # Canceled release (the OS took the touch): not a tap.
    _tap(viewport, target_point, target_point, false, true)
    if walker.is_moving() or scene.get("last_tap_status") != -1:
        _fail("input: a canceled release was treated as a tap")
        return

    # Tap on open ground: route to that tile.
    _tap(viewport, target_point, target_point)
    if scene.get("last_tap_status") != Status.OK or walker.destination() != target:
        _fail("input: world tap at %s did not route to %s (destination %s)" % [target_point, target, walker.destination()])
        return
    if not (scene.get("destination_marker") as Node3D).visible:
        _fail("input: destination marker not shown")
        return

    # Tap on a house: blocked feedback, route unchanged.
    var house_point := camera.unproject_position(Vector3(-6.0, 4.1, -5.0))
    _tap(viewport, house_point, house_point)
    if scene.get("last_tap_status") != Status.BLOCKED or walker.destination() != target:
        _fail("input: tap on a house was not blocked or changed the route")
        return
    if not (scene.get("blocked_marker") as Node3D).visible:
        _fail("input: blocked marker not shown")
        return

    for i in 5:
        await tree.process_frame
    var player := scene.get_node("Player") as Node3D
    if player.position.distance_to(TileGrid.tile_to_world(start)) <= 0.0:
        _fail("input: player did not start walking")
        return
    _pass("input: Back tap stays in the UI, drags, far releases and canceled releases are ignored, world taps route, house taps are blocked")


func _tap(viewport: Viewport, press_at: Vector2, release_at: Vector2, send_motion := true, canceled := false) -> void:
    var press := InputEventMouseButton.new()
    press.button_index = MOUSE_BUTTON_LEFT
    press.button_mask = MOUSE_BUTTON_MASK_LEFT
    press.pressed = true
    press.position = press_at
    press.global_position = press_at
    viewport.push_input(press, true)
    if send_motion and release_at != press_at:
        var motion := InputEventMouseMotion.new()
        motion.button_mask = MOUSE_BUTTON_MASK_LEFT
        motion.position = release_at
        motion.global_position = release_at
        motion.relative = release_at - press_at
        viewport.push_input(motion, true)
    var release := InputEventMouseButton.new()
    release.button_index = MOUSE_BUTTON_LEFT
    release.pressed = false
    release.canceled = canceled
    release.position = release_at
    release.global_position = release_at
    viewport.push_input(release, true)


## World-space bounds of all meshes under `node`.
func _mesh_bounds(node: Node) -> AABB:
    var box := AABB()
    var first := true
    for child in node.find_children("*", "MeshInstance3D", true, false) + ([node] if node is MeshInstance3D else []):
        var mesh_instance := child as MeshInstance3D
        var child_box := mesh_instance.global_transform * mesh_instance.mesh.get_aabb()
        box = child_box if first else box.merge(child_box)
        first = false
    return box
