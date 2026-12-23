class_name GridWalker
extends RefCounted
## Tile-by-tile movement state for one actor on a TileGrid (M1-02).
##
## `tile` is authoritative: it is the tile the actor stands on or is already
## stepping into. Presentation interpolates towards it. Re-targeting plans from
## `tile`, so a step in progress always completes before the new route starts.

var grid: TileGrid
var tile: Vector2i
var _remaining: Array[Vector2i] = []


func _init(on_grid: TileGrid, start: Vector2i) -> void:
    grid = on_grid
    tile = start


## Plans a route from the current tile to `target`. On success the new route
## replaces any previous one (tapping the current tile stops after the step in
## progress). On failure nothing changes.
func request_move(target: Vector2i) -> TileGrid.Route:
    var route := grid.find_route(tile, target)
    if route.status == TileGrid.Status.OK:
        _remaining.assign(route.tiles.slice(1))
    return route


func is_moving() -> bool:
    return not _remaining.is_empty()


## Final tile of the current route, or the current tile when idle.
func destination() -> Vector2i:
    return tile if _remaining.is_empty() else _remaining.back()


func remaining_steps() -> int:
    return _remaining.size()


## Commits the next step and returns the new tile. Call only when moving.
func advance() -> Vector2i:
    assert(is_moving(), "GridWalker.advance() called with no route")
    tile = _remaining.pop_front()
    return tile


## Drops the rest of the route; the current tile is kept.
func stop() -> void:
    _remaining.clear()
