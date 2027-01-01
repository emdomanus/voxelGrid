--!strict
--!optimize 2
-- A consumer names what its ids are once, on the constructor: the solver infers no type that only a result holds.
local VoxelGridShared = require("../../../../../src/shared")

type VoxelGridComponent<Id> = VoxelGridShared.VoxelGridComponent<Id>
type Watcher = { read name: string, seconds: number }

local newWatcherGrid: (cellSize: number) -> VoxelGridComponent<Watcher> =
	VoxelGridShared.components.voxelGridComponent.new
local grid = newWatcherGrid(127)
local watcher: Watcher = { name = "first", seconds = 1 }
grid:setPosition(watcher, Vector3.new(1, 2, 3))
for candidate in grid:queryCandidates(Vector3.zero, 50) do
	local _name: string = candidate.name
end
grid:remove(watcher)
