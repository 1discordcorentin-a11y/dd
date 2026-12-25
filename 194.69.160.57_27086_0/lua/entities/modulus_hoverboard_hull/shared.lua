-- oink.industries
-- lua source: lua/entities/modulus_hoverboard_hull/shared.lua

ENT.Base = "base_anim"
ENT.Type = "anim"
ENT.Spawnable = false

function ENT:CanTool( pl, trace, mode )

	return false

end

function ENT:CanProperty( pl, mode )

	return false

end

