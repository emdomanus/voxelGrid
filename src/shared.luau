--!strict
--!optimize 2
-- The package's one entry, for the server and for clients alike. Requiring it creates nothing.
local VoxelGridComponent = require("./components/voxelGrid/shared/voxelGridComponent")
local VoxelGridComponentTypes =
	require("./types/components/voxelGrid/shared/voxelGridComponent/public")

export type VoxelGridComponent<Id> = VoxelGridComponentTypes.VoxelGridComponent<Id>

type VoxelGridComponentModule = VoxelGridComponent.VoxelGridComponentModule
type VoxelGridModule = {
	read components: {
		read voxelGridComponent: VoxelGridComponentModule,
	},
}

local module: VoxelGridModule = table.freeze({
	components = table.freeze({ voxelGridComponent = VoxelGridComponent }),
})
return module
