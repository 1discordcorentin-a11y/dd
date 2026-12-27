-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_bearcat/cl_init.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
local MARNAL_MATERIAL_1 = Material( "marnal_mrp/vehicles/icons/fuel.png" )

include("shared.lua")
DEFINE_BASECLASS( "lvs_base_wheeldrive" )
LVS:AddHudEditor( "Fuel", ScrW() - 680, ScrH() - 85,  220, 75, 220, 75, "Fuel", 
	function( self, vehicle, X, Y, W, H, ScrX, ScrY, ply )
		if not vehicle.LVSHudPaintFuelText then return end

		vehicle:LVSHudPaintFuelText( X, Y, W, H, ScrX, ScrY, ply )
	end
)
function ENT:LVSHudPaintFuelText( X, Y, W, H, ScrX, ScrY, ply )
	local Fuel = self:GetFuelTank():GetFuel()
	local Col = Fuel <= 1 and color_white or Color(0,0,0,255)
	local hX = X + W - H * 0.5
	local hY = Y + H * 0.25 + H * 0.25

	surface.SetMaterial( MarnalPackChemins.Material(MARNAL_MATERIAL_1) )
	surface.SetDrawColor( 0, 0, 0, 200 )
	surface.DrawTexturedRectRotated( hX + 4, hY + 1, H * 0.4, H * 0.4, 0 )
	surface.SetDrawColor( color_white )
	surface.DrawTexturedRectRotated( hX + 2, hY - 1, H * 0.4, H * 0.4, 0 )

	self:LVSDrawCircle( hX, hY, H * 0.35, Fuel )
	draw.DrawText( math.Round(self:GetFuelTank():GetFuel() * 100,1).."%", "LVS_FONT_HUD_LARGE", X + 57, Y + 20, color_white, TEXT_ALIGN_LEFT )
end
function ENT:OnSpawn()
	self:CreateBonePoseParameter( "door_fl", 2, Angle(0,0,0), Angle(0,-90,0), Vector(0,0,0), Vector(0,0,0) )
	self:CreateBonePoseParameter( "door_fr", 1, Angle(0,0,0), Angle(0,90,0), Vector(0,0,0), Vector(0,0,0) )

	self:CreateBonePoseParameter( "door_cl", 4, Angle(0,0,0), Angle(0,-90,0), Vector(0,0,0), Vector(0,0,0) )
	self:CreateBonePoseParameter( "door_cr", 3, Angle(0,0,0), Angle(0,90,0), Vector(0,0,0), Vector(0,0,0) )

	self:CreateBonePoseParameter( "hatch", 7, Angle(0,0,0), Angle(0,0,180), Vector(0,0,0), Vector(0,0,0) )
end
function ENT:Think()
	if not self:IsInitialized() then return end

	BaseClass.Think( self )

	self:TireSoundThink()

	if isfunction( self.UpdatePoseParameters ) then
		self:CalcPoseParameters()
	else
		self:SetPoseParameter( "steer", -self:GetSteer() /  self:GetMaxSteerAngle() )
		self:InvalidateBoneCache()
	end
	self:SetBodygroup(1,0)
 end

