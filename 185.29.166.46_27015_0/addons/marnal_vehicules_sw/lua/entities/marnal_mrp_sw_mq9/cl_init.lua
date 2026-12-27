-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_mq9/cl_init.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
include("shared.lua")

function ENT:OnSpawn()
	self:RegisterTrail( Vector(0,-354,80), 0, 20, 2, 1000, 600 )
	self:RegisterTrail( Vector(0,354,80), 0, 20, 2, 1000, 600 )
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

ENT.Hud = true
ENT.HudThirdPerson = false
ENT.HudGradient = Material("gui/center_gradient")
ENT.HudColor = Color(255,255,255)

-- draw.DrawText only reads the colour: one scratch instead of ~76 Color() per frame (pitch ladder).
local hudTextColor = Color(255,255,255,255)
function ENT:PaintHeliFlightInfo( X, Y, ply, Pos2D )
	local Roll = self:GetAngles().r

	surface.SetDrawColor(0,0,0,40)
	surface.SetMaterial( MarnalPackChemins.Material(self.HudGradient) )
	surface.DrawTexturedRect( Pos2D.x - 270, Pos2D.y - 10, 140, 20 )
	surface.DrawTexturedRect( Pos2D.x + 130, Pos2D.y - 10, 140, 20 )

	local X = math.cos( math.rad( Roll ) )
	local Y = math.sin( math.rad( Roll ) )

	surface.SetDrawColor( self.HudColor.r, self.HudColor.g, self.HudColor.b, 255 )
	surface.DrawLine( Pos2D.x + X * 50, Pos2D.y + Y * 50, Pos2D.x + X * 125, Pos2D.y + Y * 125 ) 
	surface.DrawLine( Pos2D.x - X * 50, Pos2D.y - Y * 50, Pos2D.x - X * 125, Pos2D.y - Y * 125 ) 

	surface.DrawLine( Pos2D.x + 125, Pos2D.y, Pos2D.x + 130, Pos2D.y + 5 ) 
	surface.DrawLine( Pos2D.x + 125, Pos2D.y, Pos2D.x + 130, Pos2D.y - 5 ) 
	surface.DrawLine( Pos2D.x - 125, Pos2D.y, Pos2D.x - 130, Pos2D.y + 5 ) 
	surface.DrawLine( Pos2D.x - 125, Pos2D.y, Pos2D.x - 130, Pos2D.y - 5 ) 
	
	surface.SetDrawColor( 0, 0, 0, 80 )
	surface.DrawLine( Pos2D.x + X * 50 + 1, Pos2D.y + Y * 50 + 1, Pos2D.x + X * 125 + 1, Pos2D.y + Y * 125 + 1 ) 
	surface.DrawLine( Pos2D.x - X * 50 + 1, Pos2D.y - Y * 50 + 1, Pos2D.x - X * 125 + 1, Pos2D.y - Y * 125 + 1 ) 
	
	surface.DrawLine( Pos2D.x + 126, Pos2D.y + 1, Pos2D.x + 131, Pos2D.y + 6 ) 
	surface.DrawLine( Pos2D.x + 126, Pos2D.y + 1, Pos2D.x + 131, Pos2D.y - 4 ) 
	surface.DrawLine( Pos2D.x - 126, Pos2D.y + 1, Pos2D.x - 129, Pos2D.y + 6 ) 
	surface.DrawLine( Pos2D.x - 126, Pos2D.y + 1, Pos2D.x - 129, Pos2D.y - 4 )

	local X = math.cos( math.rad( Roll + 45 ) )
	local Y = math.sin( math.rad( Roll + 45 ) )
	surface.DrawLine( Pos2D.x + X * 30 - 1, Pos2D.y + Y * 30 + 1, Pos2D.x + X * 60 - 1, Pos2D.y + Y * 60 + 1 ) 
	local X = math.cos( math.rad( Roll + 135 ) )
	local Y = math.sin( math.rad( Roll + 135 ) )
	surface.DrawLine( Pos2D.x + X * 30 + 1, Pos2D.y + Y * 30 + 1, Pos2D.x + X * 60 + 1, Pos2D.y + Y * 60 + 1 ) 

	surface.SetDrawColor( self.HudColor.r, self.HudColor.g, self.HudColor.b, 255 )
	local X = math.cos( math.rad( Roll + 45 ) )
	local Y = math.sin( math.rad( Roll + 45 ) )
	surface.DrawLine( Pos2D.x + X * 30, Pos2D.y + Y * 30, Pos2D.x + X * 60, Pos2D.y + Y * 60 ) 
	local X = math.cos( math.rad( Roll + 135 ) )
	local Y = math.sin( math.rad( Roll + 135 ) )
	surface.DrawLine( Pos2D.x + X * 30, Pos2D.y + Y * 30, Pos2D.x + X * 60, Pos2D.y + Y * 60 )

	local Pitch = -self:GetAngles().p

	surface.DrawLine( Pos2D.x - 220, Pos2D.y, Pos2D.x - 180, Pos2D.y )
	surface.DrawLine( Pos2D.x + 220, Pos2D.y, Pos2D.x + 180, Pos2D.y )
	surface.SetDrawColor( 0, 0, 0, 80 )
	surface.DrawLine( Pos2D.x - 220, Pos2D.y + 1, Pos2D.x - 180, Pos2D.y + 1 )
	surface.DrawLine( Pos2D.x + 220, Pos2D.y + 1, Pos2D.x + 180, Pos2D.y + 1 )

	hudTextColor.r, hudTextColor.g, hudTextColor.b, hudTextColor.a = self.HudColor.r, self.HudColor.g, self.HudColor.b, 255
	draw.DrawText( math.Round( Pitch, 2 ), "LVS_FONT_PANEL", Pos2D.x - 175, Pos2D.y - 7, hudTextColor, TEXT_ALIGN_LEFT )
	draw.DrawText( math.Round( Pitch, 2 ), "LVS_FONT_PANEL", Pos2D.x + 175, Pos2D.y - 7, hudTextColor, TEXT_ALIGN_RIGHT )

	for i = -180, 180 do
		local Y = -i * 10 + Pitch * 10

		local absN = math.abs( i ) 

		local IsTen = absN == math.Round( absN / 10, 0 ) * 10

		local SizeX = IsTen and 20 or 10

		local Alpha = 255 - (math.min( math.abs( Y ) / 200,1) ^ 2) * 255

		if Alpha <= 0 then continue end

		surface.SetDrawColor( self.HudColor.r, self.HudColor.g, self.HudColor.b, Alpha * 0.75 )
		surface.DrawLine(Pos2D.x - 200 - SizeX, Pos2D.y + Y, Pos2D.x - 200, Pos2D.y + Y ) 
		surface.DrawLine(Pos2D.x + 200 + SizeX, Pos2D.y + Y, Pos2D.x + 200, Pos2D.y + Y ) 
		surface.SetDrawColor( 0, 0, 0, Alpha * 0.25 )
		surface.DrawLine(Pos2D.x - 200 - SizeX, Pos2D.y + Y + 1, Pos2D.x - 200, Pos2D.y + Y + 1 ) 
		surface.DrawLine(Pos2D.x + 200 + SizeX, Pos2D.y + Y + 1, Pos2D.x + 200, Pos2D.y + Y + 1) 

		if not IsTen then continue end

		hudTextColor.r, hudTextColor.g, hudTextColor.b, hudTextColor.a = self.HudColor.r, self.HudColor.g, self.HudColor.b, Alpha * 0.5
		draw.DrawText( i, "LVS_FONT_HUD", Pos2D.x - 225, Pos2D.y + Y - 10, hudTextColor, TEXT_ALIGN_RIGHT )
		draw.DrawText( i, "LVS_FONT_HUD", Pos2D.x + 225, Pos2D.y + Y - 10, hudTextColor, TEXT_ALIGN_LEFT )
	end
end

function ENT:LVSHudPaint( X, Y, ply )
	if not self:LVSPreHudPaint( X, Y, ply ) then return end

	if ply ~= self:GetDriver() then return end

	local HitPlane = self:GetEyeTrace( true ).HitPos:ToScreen()
	local HitPilot = self:GetEyeTrace().HitPos:ToScreen()

	local pod = ply:GetVehicle()

	if self.Hud then
		if not pod:GetThirdPersonMode() then
			self:PaintHeliFlightInfo( X, Y, ply, HitPlane )
		end
	end

	if self.HudThirdPerson then
		if pod:GetThirdPersonMode() then
			self:PaintHeliFlightInfo( X, Y, ply, HitPlane )
		end
	end

	self:PaintCrosshairCenter( HitPlane )
	self:PaintCrosshairOuter( HitPilot )

	if ply:lvsMouseAim() and not ply:lvsKeyDown( "FREELOOK" ) then
		self:LVSHudPaintMouseAim( HitPlane, HitPilot )
	end

	self:LVSPaintHitMarker( HitPilot )
end

function ENT:RemoveWeapon( PodID )
	if not PodID or PodID <= 1 then
		PodID = 1
	end
	
	if not self.WEAPONS[ PodID ] then
		self.WEAPONS[ PodID ] = {}
	end

	self.WEAPONS[ PodID ] = {}
end

function ENT:OnFrame()
	if self:GetSubMaterial(0) ~= "marnal/vehicules/ws/liveries/reaper_fr" then self:SetSubMaterial(0, "marnal/vehicules/ws/liveries/reaper_fr") end
	local loadout = self:GetNWInt("Loadout")
	if loadout >= 1 then
		if not (self.OldLoadout == loadout) then
			self:RemoveWeapon(1)
			self:SetNWInt("Loadout",self:GetLoadout())
			self:InitWeapons()
		end
	end
	local FT = RealFrameTime()

	self:AnimControlSurfaces( FT )
	self:AnimRotor( FT )
end

function ENT:AnimRotor( frametime )
	local RPM = self:GetThrottle() * 2500
	self.RPM = self.RPM and (self.RPM + RPM * RealFrameTime() * 2) or 0
	self:ManipulateBoneAngles(1,Angle(self.RPM,0,0))
end
function ENT:AnimControlSurfaces( frametime )
	local FT = frametime * 10

	local Steer = self:GetSteer()

	local Pitch = -Steer.y * 30
	local Yaw = -Steer.z * 20
	local Roll = math.Clamp(-Steer.x * 60,-30,30)

	self.smPitch = self.smPitch and self.smPitch + (Pitch - self.smPitch) * FT or 0
	self.smYaw = self.smYaw and self.smYaw + (Yaw - self.smYaw) * FT or 0
	self.smRoll = self.smRoll and self.smRoll + (Roll - self.smRoll) * FT or 0
	self.smGear = self.smGear and self.smGear + (self:GetLandingGear() - self.smGear) * frametime * 8 or 0

	self:ManipulateBoneAngles( 2, Angle( 0,self.smYaw,0 ) )
	self:ManipulateBoneAngles( 3, Angle( self.smPitch,0,0 ) )
	self:ManipulateBoneAngles( 4, Angle( -self.smPitch,0,0 ) )
	self:ManipulateBoneAngles( 5, Angle(0,0,30*self.smGear) )
	self:ManipulateBoneAngles( 6, Angle(0,0,30*self.smGear) )
	self:ManipulateBoneAngles( 7, Angle( 0,0,self.smRoll) )
	self:ManipulateBoneAngles( 8, Angle( 0,0,-self.smRoll) )
end

function ENT:PreDraw(flags)
	self:SetSubMaterial(0, "marnal/vehicules/ws/liveries/reaper_fr")
	return true
end

