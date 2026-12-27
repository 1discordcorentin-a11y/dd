-- oink.industries
-- lua source: gamemodes/jailbreak/entities/entities/jb_vending/cl_init.lua
include("shared.lua")

-- 3D2D panel above the machine, drawn by gamemode/hud/cl_overhead.lua
function ENT:Draw()
	self:DrawModel()
	if JailBreak and JailBreak.DrawVending3D2D then
		JailBreak:DrawVending3D2D(self)
	end
end

-- The buy window is in gamemode/shop/ (HTML).

