-- oink.industries
-- lua source: gamemodes/jailbreak/entities/entities/craft_table/cl_init.lua
include( "shared.lua" )

-- 3D2D panel above the table (charter colors), drawn by gamemode/hud/cl_overhead.lua
function ENT:Draw()
	self:DrawModel()
	if JailBreak and JailBreak.DrawCraftTable3D2D then
		JailBreak:DrawCraftTable3D2D(self)
	end
end

-- The craft window is in gamemode/craft/ (HTML).

