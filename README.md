# voxelGrid

Finds what is near a position without looking at everything. Space is cut into cubes, the cells, and each id
is kept in the cell its position is in. A query looks only at the cells its radius may reach.

The package runs on the server and on clients alike. It reads nothing from the engine and creates no Instance.

## Use

`src/shared.luau` is the one entry. In a compass project the package is a pin in `luauPackages`, and its entry is
required by the package's name and its own:

```luau
local VoxelGridShared = require("@voxelGrid/shared")

type VoxelGridComponent<Id> = VoxelGridShared.VoxelGridComponent<Id>

-- Ids are players here. The annotation says so, since Luau infers no type that only a result holds.
local newPlayerGrid: (cellSize: number) -> VoxelGridComponent<Player> =
    VoxelGridShared.components.voxelGridComponent.new
local grid = newPlayerGrid(127) -- cells 127 studs wide
grid:setPosition(player, position) -- adds the id, or moves it
grid:remove(player) -- does nothing for an id the grid does not hold

for candidate in grid:queryCandidates(position, 50) do
    -- Compare the exact distance here.
end
```

- `queryCandidates(position, radius)` gives every id within the radius, and others beside them: all ids of the cells
  the radius may reach. The grid keeps no positions, so the caller compares the exact distance.
- The table a query gives is new, and the caller's own.
- An id is any value that can be a table's key. It has one position at a time.
- Two cells a multiple of 1,024 cells apart on an axis count as one. Their ids are candidates of each other's queries,
  and none is missed.
- A query looks at `(2 * ceil(radius / cellSize) + 1) ^ 3` cells, so cells about as wide as the usual radius cost
  27 of them.

## Checks

```powershell
compass project setup --projectRoot .
compass checks run --projectRoot . --kind code
```
