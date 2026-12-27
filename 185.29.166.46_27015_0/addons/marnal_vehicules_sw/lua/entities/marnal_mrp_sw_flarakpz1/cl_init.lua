-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_flarakpz1/cl_init.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
include("shared.lua")
include("sh_tracks.lua")
include("sh_turret.lua")
include("cl_optics.lua")
include("cl_tankview.lua")
include("cl_attached_playermodels.lua")
function ENT:OnSpawn()
	self:CreateBonePoseParameter( "hatch_driver", 36, Angle(0,0,0), Angle(90,0,0), Vector(0,0,0), Vector(0,0,0) )
	self:CreateBonePoseParameter( "hatch_commander", 37, Angle(0,0,0), Angle(-90,0,0), Vector(0,0,0), Vector(0,0,0) )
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

function ENT:OnEngineActiveChanged( Active )
	if Active then
		self:EmitSound( "lvs/vehicles/sherman/engine_start.wav", 75, 100,  LVS.EngineVolume )
	end
end

function ENT:OnFrame()
	self:AnimFins()
end

function ENT:AnimFins()
	local FT = RealFrameTime()
	local RadVal = self:GetRadar() and 0 or 1
	self.AnimRadar = self.AnimRadar and self.AnimRadar + math.Clamp(RadVal - self.AnimRadar,-FT,FT) or 0
	self:ManipulateBoneAngles( 53, Angle( 0,0,self.AnimRadar*90) ) 
	self:ManipulateBoneAngles( 54, Angle( 0,self.AnimRadar*180,0) ) 

	if self:GetRadarWorking() and self:GetHP() > 0 then
		self.RadRPM = self.RadRPM and (self.RadRPM + self:GetRadarRPM() *  FT*5 ) or 0
		self:ManipulateBoneAngles( 54, Angle(0,-self.RadRPM,0) )
	end
end

