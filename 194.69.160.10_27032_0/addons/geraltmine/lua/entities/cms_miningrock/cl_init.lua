-- oink.industries
-- lua source: addons/geraltmine/lua/entities/cms_miningrock/cl_init.lua
include("shared.lua")
-- Dessine le gisement sans nom flottant.
function ENT:Draw()
    self:DrawModel()
end

function ENT:Think()
	local getfromtable = MININGSYSTEM.Ores[self:GetNWString("RockType")] 
	if !getfromtable then return end 
	if LocalPlayer():GetPos():Distance(self:GetPos()) > 512 then return end
		if getfromtable.Radioactive == true then 
			local rgba = self:GetColor();
			local dlight = DynamicLight( self:EntIndex() )
			if ( dlight ) then
				dlight.Pos = self:GetPos() 
				dlight.r = getfromtable.Color.r
				dlight.g = getfromtable.Color.g
				dlight.b = getfromtable.Color.b
				dlight.Brightness = getfromtable.Brightness
				dlight.Size =  (math.sin( CurTime() ) * 300) + getfromtable.Size
				dlight.Decay = 0
				dlight.DieTime = CurTime() + 0.05
			end
		end 
end
