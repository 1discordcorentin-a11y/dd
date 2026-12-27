-- oink.industries
-- lua source: gamemodes/militaryrp/entities/entities/mrp_heli_line/cl_init.lua
include("shared.lua")

-- Dessinée par modules/heliborne/cl_lines.lua : l'entité n'a pas de modèle.
function ENT:Draw() end

function ENT:Initialize()
	ParadoxMRP.Heliborne.All[self] = true
end

function ENT:OnRemove()
	ParadoxMRP.Heliborne.ForgetLine(self)
end

