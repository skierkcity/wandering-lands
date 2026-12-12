class_name TileGrid
extends RefCounted
## Authoritative walkable grid on the XZ plane (M1-02).
##
## Tiles are Vector2i(x, z). Tile size is 1 m and tile centres sit on whole
## metres, so tile (x, z) covers world [x - 0.5, x + 0.5) x [z - 0.5, z + 0.5).
## Obstacles are explicit tile rectangles with a height; nothing is inferred
## from meshes. Pure logic: no nodes, safe to use headlessly.

enum Status { OK, OUT_OF_BOUNDS, BLOCKED, UNREACHABLE }

## Result of a path request. `tiles` starts at the start tile and ends at the
## target; it is empty unless `status` is OK.
class Route:
    extends RefCounted
    var status: Status
    var tiles: Array[Vector2i] = []

    func _init(route_status: Status, route_tiles: Array[Vector2i] = []) -> void:
        status = route_status
        tiles = route_tiles


## Result of picking a tile with a screen ray. `point` is where the ray hit
## (ground or obstacle surface), for placing feedback.
class Pick:
    extends RefCounted
    var tile: Vector2i
    var point: Vector3
    var hit_obstacle: bool

    func _init(pick_tile: Vector2i, pick_point: Vector3, obstacle: bool) -> void:
        tile = pick_tile
        point = pick_point
        hit_obstacle = obstacle


var bounds: Rect2i
var _astar := AStarGrid2D.new()
## World-space boxes of the obstacles, used only for ray picking.
var _obstacle_boxes: Array[AABB] = []


func _init(grid_bounds: Rect2i) -> void:
    bounds = grid_bounds
    _astar.region = grid_bounds
    _astar.cell_size = Vector2.ONE
    # Diagonal steps only when both side tiles are free: no corner cutting.
    _astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
    _astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
    _astar.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
    _astar.update()


## Marks every in-bounds tile of `rect` as blocked and records its box of
## `height` metres for ray picking.
func add_obstacle(rect: Rect2i, height: float) -> void:
    for z in range(rect.position.y, rect.end.y):
        for x in range(rect.position.x, rect.end.x):
            var tile := Vector2i(x, z)
            if is_in_bounds(tile):
                _astar.set_point_solid(tile, true)
    _obstacle_boxes.append(AABB(
        Vector3(rect.position.x - 0.5, 0.0, rect.position.y - 0.5),
        Vector3(rect.size.x, height, rect.size.y)))


func is_in_bounds(tile: Vector2i) -> bool:
    return bounds.has_point(tile)


func is_blocked(tile: Vector2i) -> bool:
    return is_in_bounds(tile) and _astar.is_point_solid(tile)


func is_walkable(tile: Vector2i) -> bool:
    return is_in_bounds(tile) and not _astar.is_point_solid(tile)


## Shortest walkable route from `from` to `to`. Never returns a route through
## blocked or out-of-bounds tiles. `from == to` is OK with a one-tile route.
func find_route(from: Vector2i, to: Vector2i) -> Route:
    # Check bounds before AStarGrid2D, which logs engine errors when asked
    # about points outside its region.
    if not is_in_bounds(to) or not is_in_bounds(from):
        return Route.new(Status.OUT_OF_BOUNDS)
    if is_blocked(to) or is_blocked(from):
        return Route.new(Status.BLOCKED)
    var tiles: Array[Vector2i] = [from]
    if from == to:
        return Route.new(Status.OK, tiles)
    var path := _astar.get_id_path(from, to)
    if path.is_empty():
        return Route.new(Status.UNREACHABLE)
    tiles.assign(path)
    return Route.new(Status.OK, tiles)


static func tile_to_world(tile: Vector2i) -> Vector3:
    return Vector3(tile.x, 0.0, tile.y)


static func world_to_tile(point: Vector3) -> Vector2i:
    return Vector2i(floori(point.x + 0.5), floori(point.z + 0.5))


## Tile under a ray (e.g. from a screen tap). An obstacle box hit before the
## ground wins, so tapping a roof selects the blocked tile beneath it rather
## than the ground behind. Returns null when the ray never reaches the ground.
func pick(origin: Vector3, direction: Vector3) -> Pick:
    if direction.y >= 0.0:
        return null
    var ground_distance := -origin.y / direction.y
    var best_distance := ground_distance
    var best_point := origin + direction * ground_distance
    var hit_obstacle := false
    var best_box := AABB()
    for box in _obstacle_boxes:
        var hit: Variant = box.intersects_ray(origin, direction)
        if hit == null:
            continue
        var distance := origin.distance_to(hit as Vector3)
        if distance < best_distance:
            best_distance = distance
            best_point = hit as Vector3
            best_box = box
            hit_obstacle = true
    var tile := world_to_tile(best_point)
    if hit_obstacle:
        # A hit exactly on a box face can round to the neighbouring tile;
        # clamp into the obstacle's own tiles.
        var low := world_to_tile(best_box.position + Vector3(0.5, 0.0, 0.5))
        var high := world_to_tile(best_box.end - Vector3(0.5, 0.0, 0.5))
        tile = Vector2i(clampi(tile.x, low.x, high.x), clampi(tile.y, low.y, high.y))
    return Pick.new(tile, best_point, hit_obstacle)
