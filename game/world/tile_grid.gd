class_name TileGrid
extends RefCounted
## Authoritative walkable grid on the XZ plane (M1-02).
##
## Tiles are Vector2i(x, z). Tile size is 1 m and tile centres sit on whole
## metres, so tile (x, z) covers world [x - 0.5, x + 0.5) x [z - 0.5, z + 0.5).
## Blocked tiles are explicit tile rectangles; nothing is inferred from
## meshes. Tap picking may use the obstacles' visible triangles, supplied by
## the scene, so a tap selects what the player sees. Pure logic: no nodes,
## safe to use headlessly.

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
## Ray-pick shapes: world-space triangles of an obstacle's visible meshes,
## their bounds, and the footprint the hit is attributed to.
var _pick_faces: Array[PackedVector3Array] = []
var _pick_bounds: Array[AABB] = []
var _pick_footprints: Array[Rect2i] = []


func _init(grid_bounds: Rect2i) -> void:
    bounds = grid_bounds
    _astar.region = grid_bounds
    _astar.cell_size = Vector2.ONE
    # Diagonal steps only when both side tiles are free: no corner cutting.
    _astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
    _astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
    _astar.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
    _astar.update()


## Marks every in-bounds tile of `rect` as blocked.
func add_obstacle(rect: Rect2i) -> void:
    for z in range(rect.position.y, rect.end.y):
        for x in range(rect.position.x, rect.end.x):
            var tile := Vector2i(x, z)
            if is_in_bounds(tile):
                _astar.set_point_solid(tile, true)


## Registers world-space triangles (3 vertices each) that a tap ray can hit;
## a hit selects a tile inside `footprint`. Affects picking only, never
## which tiles are blocked.
func add_pick_shape(footprint: Rect2i, faces: PackedVector3Array) -> void:
    if faces.size() < 3:
        return
    var box := AABB(faces[0], Vector3.ZERO)
    for vertex in faces:
        box = box.expand(vertex)
    _pick_faces.append(faces)
    _pick_bounds.append(box.grow(0.001))
    _pick_footprints.append(footprint)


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


## Tile under a ray (e.g. from a screen tap). A pick shape hit before the
## ground wins, so tapping a roof selects the house rather than the ground
## behind it, while ground seen past an obstacle stays tappable. Returns null
## when the ray never reaches the ground.
func pick(origin: Vector3, direction: Vector3) -> Pick:
    if direction.y >= 0.0:
        return null
    var ground_distance := -origin.y / direction.y
    var best_distance := ground_distance
    var best_point := origin + direction * ground_distance
    var best_shape := -1
    for i in _pick_faces.size():
        if not _ray_may_hit(_pick_bounds[i], origin, direction):
            continue
        var faces := _pick_faces[i]
        for f in range(0, faces.size() - 2, 3):
            var hit: Variant = Geometry3D.ray_intersects_triangle(origin, direction, faces[f], faces[f + 1], faces[f + 2])
            if hit == null:
                continue
            var distance := origin.distance_to(hit as Vector3)
            if distance < best_distance:
                best_distance = distance
                best_point = hit as Vector3
                best_shape = i
    var tile := world_to_tile(best_point)
    if best_shape >= 0:
        # Attribute the hit to the obstacle's own tiles even if its surface
        # pokes past the footprint edge.
        var rect := _pick_footprints[best_shape]
        tile = Vector2i(clampi(tile.x, rect.position.x, rect.end.x - 1), clampi(tile.y, rect.position.y, rect.end.y - 1))
    return Pick.new(tile, best_point, best_shape >= 0)


static func _ray_may_hit(box: AABB, origin: Vector3, direction: Vector3) -> bool:
    return box.has_point(origin) or box.intersects_ray(origin, direction) != null
