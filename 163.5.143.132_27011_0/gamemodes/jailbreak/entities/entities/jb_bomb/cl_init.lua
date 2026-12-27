-- oink.industries
-- lua source: gamemodes/jailbreak/entities/entities/jb_bomb/cl_init.lua
include("shared.lua")

local GLOW = Material("sprites/light_glow02_add")

-- Model + a blinking red light
function ENT:Draw()
	self:DrawModel()
	if math.floor(CurTime() * 4) % 2 == 0 then
		render.SetMaterial(GLOW)
		render.DrawSprite(self:WorldSpaceCenter() + self:GetUp() * 2, 12, 12, Color(255, 60, 60))
	end
end

