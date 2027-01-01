--!strict
--!optimize 2
-- The grid through the package's entry. A consumer relies on one thing: no id within the radius is missing.
local Roblox = require("@lune/roblox")
local VoxelGridShared = require("../../../../../src/shared")

type VoxelGridComponent<Id> = VoxelGridShared.VoxelGridComponent<Id>

local Vector3 = Roblox.Vector3
local newNumberGrid: (cellSize: number) -> VoxelGridComponent<number> =
	VoxelGridShared.components.voxelGridComponent.new
local newNameGrid: (cellSize: number) -> VoxelGridComponent<string> =
	VoxelGridShared.components.voxelGridComponent.new

local function case(name: string, body: () -> ())
	body()
	print("PASS " .. name)
end

local function listIds(candidates: { [string]: true }): string
	local ids: { string } = {}
	for id in candidates do
		table.insert(ids, id)
	end
	table.sort(ids)
	return table.concat(ids, " ")
end

local function assertIds(candidates: { [string]: true }, expected: string)
	assert(listIds(candidates) == expected, `expected "{expected}", got "{listIds(candidates)}"`)
end

-- Why: a player who is missing from a query is not streamed what is beside them. Below zero, on a cell's edge
-- and where a cell's key begins again at zero are the places where a wrong rounding would show.
case(
	"a query holds every id within the radius, and none from past the cells the radius reaches",
	function()
		math.randomseed(7)
		for _, cellSize in { 7, 127 } do
			for _, middle in { 0, 512 * cellSize, 1024 * cellSize, -100000 } do
				local grid = newNumberGrid(cellSize)
				local positions = {}
				local function pickPosition(): any
					local function pick(): number
						return middle + math.random(-12, 12) * cellSize / 4
					end
					return Vector3.new(pick(), pick(), pick())
				end
				for id = 1, 300 do
					grid:setPosition(id, pickPosition())
					positions[id] = pickPosition()
					grid:setPosition(id, positions[id])
				end
				for _, radius in { 0, 1, cellSize / 2, cellSize, 2.25 * cellSize } do
					local position = pickPosition()
					local candidates = grid:queryCandidates(position, radius)
					local furthest = (math.ceil(radius / cellSize) + 1) * cellSize
					for id, idPosition in positions do
						local offset = idPosition - position
						if offset.Magnitude <= radius then
							assert(
								candidates[id],
								`cells of {cellSize} at {middle}: {offset} is missing within {radius}`
							)
						elseif
							math.max(math.abs(offset.X), math.abs(offset.Y), math.abs(offset.Z))
							> furthest
						then
							assert(
								not candidates[id],
								`cells of {cellSize} at {middle}: {offset} is given for {radius}`
							)
						end
					end
				end
			end
		end
	end
)

case("an id is only where it was put last, and nowhere once it was removed", function()
	local grid = newNameGrid(10)
	local here, there = Vector3.new(1, 2, 3), Vector3.new(-95, 2, 3)
	grid:setPosition("first", here)
	grid:setPosition("second", here)
	assertIds(grid:queryCandidates(here, 0), "first second")
	grid:setPosition("first", there)
	assertIds(grid:queryCandidates(here, 0), "second")
	assertIds(grid:queryCandidates(there, 0), "first")
	grid:remove("first")
	grid:remove("first")
	grid:remove("never put")
	assertIds(grid:queryCandidates(there, 0), "")
	grid:setPosition("first", here)
	assertIds(grid:queryCandidates(here, 0), "first second")
end)

case("what a query gives is the caller's own", function()
	local grid = newNameGrid(10)
	grid:setPosition("first", Vector3.zero)
	table.clear(grid:queryCandidates(Vector3.zero, 0))
	assertIds(grid:queryCandidates(Vector3.zero, 0), "first")
end)

-- Why: a size of zero would put every id into a cell without a number, and a query would never find it.
case("a cell size that is not more than zero raises", function()
	for _, cellSize in { 0, -1, 0 / 0 } do
		assert(not pcall(newNameGrid, cellSize), `a cell size of {cellSize}`)
	end
end)
