--!strict
--!optimize 2
--!native
local VoxelGridComponentPrivateTypes =
	require("../../../types/components/voxelGrid/shared/voxelGridComponent/private")
local VoxelGridComponentTypes =
	require("../../../types/components/voxelGrid/shared/voxelGridComponent/public")

type VoxelGridComponent<Id> = VoxelGridComponentTypes.VoxelGridComponent<Id>
type VoxelGridComponentImpl<Id> = VoxelGridComponentPrivateTypes.VoxelGridComponentImpl<Id>
export type VoxelGridComponentModule = {
	-- The cells are cellSize studs wide. Raises unless that is more than zero.
	read new: <Id>(cellSize: number) -> VoxelGridComponent<Id>,
}

-- A cell's key is one whole number that holds the last 10 bits of each of its three coordinates. So two cells
-- that are a multiple of 1,024 cells apart on an axis share a key. Their ids are candidates of each other's
-- queries, and none is missed.
local COORDINATE_BITS = 10
local COORDINATE_MASK = 2 ^ COORDINATE_BITS - 1

local function getCellKey(cellX: number, cellY: number, cellZ: number): number
	return bit32.bor(
		bit32.lshift(bit32.band(cellX, COORDINATE_MASK), 2 * COORDINATE_BITS),
		bit32.lshift(bit32.band(cellY, COORDINATE_MASK), COORDINATE_BITS),
		bit32.band(cellZ, COORDINATE_MASK)
	)
end

local function removeFromCell<Id>(self: VoxelGridComponentImpl<Id>, id: Id, cellKey: number)
	local ids = self._idsByCellKey[cellKey]
	ids[id] = nil
	if next(ids) == nil then
		self._idsByCellKey[cellKey] = nil
	end
end

local VoxelGridComponentImpl = {}
VoxelGridComponentImpl.__index = VoxelGridComponentImpl

function VoxelGridComponentImpl.new<Id>(cellSize: number): VoxelGridComponent<Id>
	assert(cellSize > 0, "voxelGrid's cell size must be more than zero")
	local self: VoxelGridComponentImpl<Id> = (
		setmetatable({
			_cellSize = cellSize,
			_idsByCellKey = {},
			_cellKeyById = {},
		}, VoxelGridComponentImpl) :: unknown
	) :: VoxelGridComponentImpl<Id>
	return self
end

function VoxelGridComponentImpl.setPosition<Id>(
	self: VoxelGridComponentImpl<Id>,
	id: Id,
	position: Vector3
)
	local cellSize = self._cellSize
	local cellKey = getCellKey(
		math.floor(position.X / cellSize),
		math.floor(position.Y / cellSize),
		math.floor(position.Z / cellSize)
	)
	local previousCellKey = self._cellKeyById[id]
	if previousCellKey == cellKey then
		return
	end
	if previousCellKey ~= nil then
		removeFromCell(self, id, previousCellKey)
	end
	local ids = self._idsByCellKey[cellKey]
	if ids == nil then
		ids = {}
		self._idsByCellKey[cellKey] = ids
	end
	ids[id] = true
	self._cellKeyById[id] = cellKey
end

function VoxelGridComponentImpl.remove<Id>(self: VoxelGridComponentImpl<Id>, id: Id)
	local cellKey = self._cellKeyById[id]
	if cellKey ~= nil then
		removeFromCell(self, id, cellKey)
		self._cellKeyById[id] = nil
	end
end

function VoxelGridComponentImpl.queryCandidates<Id>(
	self: VoxelGridComponentImpl<Id>,
	position: Vector3,
	radius: number
): { [Id]: true }
	local cellSize = self._cellSize
	local reach = math.ceil(radius / cellSize)
	local cellX = math.floor(position.X / cellSize)
	local cellY = math.floor(position.Y / cellSize)
	local cellZ = math.floor(position.Z / cellSize)
	local idsByCellKey = self._idsByCellKey
	local candidates: { [Id]: true } = {}
	for x = cellX - reach, cellX + reach do
		for y = cellY - reach, cellY + reach do
			for z = cellZ - reach, cellZ + reach do
				local ids = idsByCellKey[getCellKey(x, y, z)]
				if ids ~= nil then
					for id in ids do
						candidates[id] = true
					end
				end
			end
		end
	end
	return candidates
end

table.freeze(VoxelGridComponentImpl)

local module: VoxelGridComponentModule = table.freeze({ new = VoxelGridComponentImpl.new })
return module
