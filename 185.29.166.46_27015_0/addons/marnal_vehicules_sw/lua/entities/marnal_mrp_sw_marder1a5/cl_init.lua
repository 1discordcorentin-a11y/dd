-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_marder1a5/cl_init.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
include("shared.lua")
include("sh_tracks.lua")
include("sh_turret.lua")
include("cl_optics.lua")
include("cl_tankview.lua")
include("cl_attached_playermodels.lua")
function ENT:OnSpawn()
	self:CreateBonePoseParameter( "hatch_driver", 46, Angle(0,0,0), Angle(-120,0,0), Vector(0,0,0), Vector(0,0,0) )
	self:CreateBonePoseParameter( "hatch_commander", 45, Angle(0,0,0), Angle(0,120,0), Vector(0,0,0), Vector(0,0,0) )
	self:CreateBonePoseParameter( "hatch_pass_r", 47, Angle(0,0,0), Angle(-120,0,0), Vector(0,0,0), Vector(0,0,0) )
	self:CreateBonePoseParameter( "hatch_pass_l", 48, Angle(0,0,0), Angle(120,0,0), Vector(0,0,0), Vector(0,0,0) )
	self:CreateBonePoseParameter( "hatch_pass_c", 49, Angle(0,0,0), Angle(-120,0,0), Vector(0,0,0), Vector(0,0,0) )
end
function ENT:UpdatePoseParameters( steer, speed_kmh, engine_rpm, throttle, brake, handbrake, clutch, gear, temperature, fuel, oil, ammeter )
	self:SetPoseParameter( "steer", steer*45 )
end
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

	surface.SetMaterial( MarnalPackChemins.Material(MarnalWS.Material( "marnal_mrp/vehicles/icons/fuel.png" )) )
	surface.SetDrawColor( 0, 0, 0, 200 )
	surface.DrawTexturedRectRotated( hX + 4, hY + 1, H * 0.4, H * 0.4, 0 )
	surface.SetDrawColor( color_white )
	surface.DrawTexturedRectRotated( hX + 2, hY - 1, H * 0.4, H * 0.4, 0 )

	self:LVSDrawCircle( hX, hY, H * 0.35, Fuel )
	draw.DrawText( math.Round(self:GetFuelTank():GetFuel() * 100,1).."%", "LVS_FONT_HUD_LARGE", X + 57, Y + 20, color_white, TEXT_ALIGN_LEFT )
end
local AP = Material("marnal/vehicules/mrp/icons/30mm_ap")
function ENT:DrawWeaponIcon( PodID, ID, x, y, width, height, IsSelected, IconColor )
	if ID == 3 then
		surface.SetMaterial( MarnalPackChemins.Material(AP) )
		surface.DrawTexturedRect( x, y, width, height )
	end
end
function ENT:OnEngineActiveChanged( Active )
	if Active then
		self:EmitSound( "lvs/vehicles/sherman/engine_start.wav", 75, 100,  LVS.EngineVolume )
	end
end

function ENT:OnFrame()
	MarnalLiveries.Apply(self)
	self:AnimFins()
end
function ENT:AnimFins()
	local FT = RealFrameTime()
	local RampVal = self:GetRamp() and 1 or 0
	self.AnimRamp = self.AnimRamp and self.AnimRamp + math.Clamp(RampVal - self.AnimRamp,-FT,FT) or 0
	self:ManipulateBoneAngles( 50, Angle( 0,0,-self.AnimRamp*90) ) 
end

function ENT:PostDraw()
	MarnalLiveries.DrawEmblems(self)
end
function ENT:PostDrawTranslucent()
	MarnalLiveries.DrawEmblems(self)
end

local marnalPreDraw = ENT.PreDraw
local marnalPreDrawTranslucent = ENT.PreDrawTranslucent
function ENT:PreDraw(flags)
	MarnalLiveries.Apply(self)
	return marnalPreDraw(self, flags)
end
function ENT:PreDrawTranslucent(flags)
	MarnalLiveries.Apply(self)
	return marnalPreDrawTranslucent(self, flags)
end

