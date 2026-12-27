-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_mrp_lvs_wheeldrive_bmpt72/cl_init.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
include("shared.lua")
include("sh_tracks.lua")
include("sh_turret.lua")
include("cl_optics.lua")
include("cl_tankview.lua")

local switch = Material("lvs/weapons/change_ammo.png")
local AP = Material("lvs/weapons/bullet_ap.png")
local HE = Material("lvs/weapons/tank_cannon.png")
function ENT:DrawWeaponIcon( PodID, ID, x, y, width, height, IsSelected, IconColor )
	local Icon = self:GetUseHighExplosive() and HE or AP

	surface.SetMaterial( MarnalPackChemins.Material(Icon) )
	surface.DrawTexturedRect( x, y, width, height )

	local ply = LocalPlayer()

	if not IsValid( ply ) or self:GetSelectedWeapon() ~= 1 then return end

	surface.SetMaterial( MarnalPackChemins.Material(switch) )
	surface.DrawTexturedRect( x + width + 5, y + 7, 24, 24 )

	local buttonCode = ply:lvsGetControls()[ "CAR_SWAP_AMMO" ]

	if not buttonCode then return end

	local KeyName = input.GetKeyName( buttonCode )

	if not KeyName then return end

	draw.DrawText( KeyName, "DermaDefault", x + width + 17, y + height * 0.5 + 7, Color(0,0,0,IconColor.a), TEXT_ALIGN_CENTER )
end

function ENT:OnEngineActiveChanged( Active )
	if Active then
		self:EmitSound( "lvs/vehicles/bmpt/start.wav", 75, 100,  LVS.EngineVolume )
	else
		self:EmitSound( "lvs/vehicles/bmpt/stop.wav", 75, 100,  LVS.EngineVolume )
	end
end


function ENT:DrawWeaponIcon(PodID,ID,x,y,width,height,selected,color)
 local w=self.WEAPONS[PodID] and self.WEAPONS[PodID][ID]
 if not w then return end
 local icon=w.MarnalRole=="cannon" and Material(MarnalPackChemins.Material(self:GetUseHighExplosive() and "lvs/weapons/tank_cannon.png" or "lvs/weapons/bullet_ap.png")) or w.Icon
 if type(icon)=="IMaterial" then surface.SetMaterial(MarnalPackChemins.Material(icon)) surface.SetDrawColor(color) surface.DrawTexturedRect(x,y,width,height) end
 if w.MarnalRole=="cannon" then
  local key=LocalPlayer():lvsGetControls()["CAR_SWAP_AMMO"]
  if key then draw.SimpleText(string.upper(input.GetKeyName(key) or ""),"DermaDefault",x+width+12,y+height/2,color,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER) end
 end
end

