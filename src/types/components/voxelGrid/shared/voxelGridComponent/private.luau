--!strict
--!optimize 2
local VoxelGridComponentTypes = require("./public")

type VoxelGridComponent<Id> = VoxelGridComponentTypes.VoxelGridComponent<Id>

export type VoxelGridComponentImpl<Id> = VoxelGridComponent<Id> & {
	_cellSize: number,
	-- Only the cells that hold an id.
	_idsByCellKey: { [number]: { [Id]: true } },
	_cellKeyById: { [Id]: number },
}

return table.freeze({})
