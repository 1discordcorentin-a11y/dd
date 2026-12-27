-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_crab/cl_init.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
include("shared.lua")
DEFINE_BASECLASS( "lvs_base_wheeldrive" )
LVS:AddHudEditor( "Fuel", ScrW() - 680, ScrH() - 85,  220, 75, 220, 75, "Fuel", 
	function( self, vehicle, X, Y, W, H, ScrX, ScrY, ply )
		if not vehicle.LVSHudPaintFuelText then return end

		vehicle:LVSHudPaintFuelText( X, Y, W, H, ScrX, ScrY, ply )
	end
)
local switch = Material("lvs/weapons/change_ammo.png")
local AP = Material("marnal/vehicules/mrp/icons/30mm_ap")
local HE = Material("marnal/vehicules/mrp/icons/30mm_he")
function ENT:DrawWeaponIcon( PodID, ID, x, y, width, height, IsSelected, IconColor )
	if ID == 3 then
		if self:GetUseHighExplosive() then
			surface.SetMaterial( MarnalPackChemins.Material(HE) )
			surface.DrawTexturedRect( x, y, width, height )
		
			local ply = LocalPlayer()
		
			if not IsValid( ply ) then return end

			surface.SetMaterial( MarnalPackChemins.Material(switch) )
			surface.DrawTexturedRect( x + width + 5, y + 7, 24, 24 )
		
			local buttonCode = ply:lvsGetControls()[ "CAR_SWAP_AMMO" ]
		
			if not buttonCode then return end
		
			local KeyName = input.GetKeyName( buttonCode )
		
			if not KeyName then return end
		
			draw.DrawText( KeyName, "DermaDefault", x + width + 17, y + height * 0.5 + 7, Color(0,0,0,IconColor.a), TEXT_ALIGN_CENTER )
		else
			surface.SetMaterial( MarnalPackChemins.Material(AP) )
			surface.DrawTexturedRect( x, y, width, height )
		
			local ply = LocalPlayer()
		
			if not IsValid( ply ) then return end

			surface.SetMaterial( MarnalPackChemins.Material(switch) )
			surface.DrawTexturedRect( x + width + 5, y + 7, 24, 24 )

			local buttonCode = ply:lvsGetControls()[ "CAR_SWAP_AMMO" ]
		
			if not buttonCode then return end
		
			local KeyName = input.GetKeyName( buttonCode )
		
			if not KeyName then return end
		
			draw.DrawText( KeyName, "DermaDefault", x + width + 17, y + height * 0.5 + 7, Color(0,0,0,IconColor.a), TEXT_ALIGN_CENTER )
		end
	end
end
function ENT:LVSHudPaintFuelText( X, Y, W, H, ScrX, ScrY, ply )
	local Fuel = self:GetFuelTank():GetFuel()
	local Col = Fuel <= 1 and color_white or Color(0,0,0,255)
	local hX = X + W - H * 0.5
	local hY = Y + H * 0.25 + H * 0.25

	surface.SetMaterial( MarnalPackChemins.Material(MarnalWS.Material( "marnal_mrp/vehicles/icons/fuel.png" )) )
	surface.SetDrawColor( 0, 0, 0, 200 )
	surface.DrawTexturedRectRotated( hX + 4, hY + 1, H * 0.4, H * 0.4, 0 )
	surface.SetDrawColor( color_white )
	surface.DrawTexturedRectRotated( hX + 2, hY - 1, H * 0.4, H * 0.4, 0 )

	self:LVSDrawCircle( hX, hY, H * 0.35, Fuel )
	draw.DrawText( math.Round(self:GetFuelTank():GetFuel() * 100,1).."%", "LVS_FONT_HUD_LARGE", X + 57, Y + 20, color_white, TEXT_ALIGN_LEFT )
end
function ENT:Think()
	if not self:IsInitialized() then return end

	BaseClass.Think( self )

	self:TireSoundThink()

	if isfunction( self.UpdatePoseParameters ) then
		self:CalcPoseParameters()
	else
		self:SetPoseParameter( "steer", -self:GetSteer()*45 /  self:GetMaxSteerAngle() )
		self:InvalidateBoneCache()
	end
end

