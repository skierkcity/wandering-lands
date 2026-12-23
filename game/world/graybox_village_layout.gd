class_name GrayboxVillageLayout
extends RefCounted
## Walkable grid for the M1-01 graybox village (M1-02).
##
## Blocked tiles are listed explicitly per obstacle, keyed by the obstacle's
## node name under "Obstacles" in graybox_village.tscn. They are not derived
## from meshes; tests/navigation_tests.gd checks that they cover every visible
## obstacle and block nothing else. Rect2i is (x, z, width, depth) in tiles.

## Ground is 24 m x 24 m centred on the origin; the outer half metre stays
## unwalkable so the hero never stands on the edge.
const BOUNDS := Rect2i(-11, -11, 23, 23)
const PLAYER_START := Vector2i(0, 3)

## name: blocked tiles
const FOOTPRINTS := {
    "HouseWest": Rect2i(-8, -7, 5, 5),
    "HouseEast": Rect2i(4, -7, 5, 5),
    "HouseSouthWest": Rect2i(-9, 4, 5, 5),
    # Radius 0.8 at (2, -1) reaches into all nine surrounding tiles.
    "Well": Rect2i(1, -2, 3, 3),
    "Fence": Rect2i(4, 2, 6, 1),
    "CrateA": Rect2i(-4, -4, 2, 2),
    "CrateB": Rect2i(-4, -5, 2, 2),
    # Trees block the 3 x 3 tiles under the crown, not just the trunk.
    "TreeNorthWest": Rect2i(-11, -11, 3, 3),
    "TreeNorthEast": Rect2i(9, -11, 3, 3),
    "TreeWest": Rect2i(-11, 0, 3, 3),
    "TreeEast": Rect2i(8, 5, 3, 3),
    "TreeSouthEast": Rect2i(9, 9, 3, 3),
    "TreeSouth": Rect2i(3, 8, 3, 3),
}


static func build_grid() -> TileGrid:
    var grid := TileGrid.new(BOUNDS)
    for obstacle_name: String in FOOTPRINTS:
        grid.add_obstacle(FOOTPRINTS[obstacle_name] as Rect2i)
    return grid
