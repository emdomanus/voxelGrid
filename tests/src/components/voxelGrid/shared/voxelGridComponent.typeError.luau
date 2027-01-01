--!strict
--!optimize 2
-- Every method is checked against what the grid's ids are.
local VoxelGridShared = require("../../../../../src/shared")

type VoxelGridComponent<Id> = VoxelGridShared.VoxelGridComponent<Id>

local newNumberGrid: (cellSize: number) -> VoxelGridComponent<number> =
	VoxelGridShared.components.voxelGridComponent.new
local grid = newNumberGrid(127)
grid:setPosition("first", Vector3.zero) -- expect-error: Expected this to be 'number', but got 'string'
grid:setPosition(1) -- expect-error: Argument count mismatch
grid:remove("first") -- expect-error: Expected this to be 'number', but got 'string'
local _candidates: { [string]: true } = grid:queryCandidates(Vector3.zero, 1) -- expect-error: Expected this to be
