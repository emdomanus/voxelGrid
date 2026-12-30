--!strict
--!optimize 2
-- Finds the ids near a position without looking at all of them. Space is cut into cubes, the cells, and each id
-- is kept in the cell its position is in. An id is any value that can be a table's key.
export type VoxelGridComponent<Id> = {
	-- Puts the id at the position, also when the grid does not hold it yet.
	read setPosition: (self: VoxelGridComponent<Id>, id: Id, position: Vector3) -> (),
	-- Does nothing for an id the grid does not hold.
	read remove: (self: VoxelGridComponent<Id>, id: Id) -> (),
	-- Every id within the radius of the position, and others beside them: whatever is in a cell the radius may
	-- reach. The caller compares the exact distance. The table is new, and the caller's own.
	read queryCandidates: (
		self: VoxelGridComponent<Id>,
		position: Vector3,
		radius: number
	) -> { [Id]: true },
}

return table.freeze({})
