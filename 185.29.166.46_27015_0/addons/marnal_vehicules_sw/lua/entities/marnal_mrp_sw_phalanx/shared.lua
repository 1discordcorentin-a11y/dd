-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_phalanx/shared.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
local colRadarGreen, colRadarPing = Color(0,255,0,255), Color(255,255,0,255)
-- The radar disc only depends on the screen layout: build its 65 vertices once, not every frame.
local radarPoly, radarPolyX, radarPolyY, radarPolyScale, radarTexture = {}
local function RadarCircle(radar)
	if radarPolyX ~= radar.x or radarPolyY ~= radar.y or radarPolyScale ~= radar.scale then
		radarPolyX, radarPolyY, radarPolyScale = radar.x, radar.y, radar.scale
		for i=1,65 do
			radarPoly[i] = {
				x = radar.x+radar.scale/2 + math.cos(math.rad((360/64)*i)) * radar.scale/2 * 1,
				y = radar.y+radar.scale/2 + math.sin(math.rad((360/64)*i)) * radar.scale/2 * 1,
				u = 0,
				v = 0,
			}
		end
	end
	radarTexture = radarTexture or surface.GetTextureID("vgui/white")
	return radarPoly
end
local colCrosshair = Color(255,255,255,255)
local trtab = {}
ENT.VehicleCategory = "Véhicules américains"
ENT.VehicleSubCategory = "Véhicules"
ENT.SubCategory = "Véhicules"
ENT.Base = "lvs_base_wheeldrive_trailer"

ENT.PrintName = "[LVS] Phalanx CIWS"

ENT.Category = "Véhicules américains"

ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/marnal/vehicules/mrp/592bd91fddc904f2210569e9.mdl"
ENT.AITEAM = 2

ENT.MaxHealth = 500
ENT.PhysicsWeightScale = 1
ENT.PhysicsMass = 5420

local ColorTab = 
{
	[ "$pp_colour_addr" ] 		= -.3,
	[ "$pp_colour_addg" ] 		= -.4,
	[ "$pp_colour_addb" ] 		= -.4,
	[ "$pp_colour_brightness" ] 	= .1,
	[ "$pp_colour_contrast" ] 	= 1,
	[ "$pp_colour_colour" ] 	= 0,
	[ "$pp_colour_mulr" ] 		= 0,
	[ "$pp_colour_mulg" ] 		= 0,
	[ "$pp_colour_mulb" ] 		= 0,
}	
local colBlack = Color( 0, 0, 0, 255 )
local pairs = pairs
local string = string
local render = render
local function XRayFX() 
	DrawColorModify( ColorTab ) 
	DrawBloom(0,1,1,1,0,0,0,0,0 )
	DrawSobel( 0.25 )
	DrawMotionBlur(FrameTime() * 30, 0.5, 0.05)
	DrawBokehDOF( 0.75, 1, 5 )
end

function ENT:OnSetupDataTables()
	self:AddDT( "Bool", "FLIR" )

end

function ENT:InitWeapons()
	local flir = {}
	flir.Icon = Material("lvs/weapons/light.png")
	flir.Ammo = -1
	flir.Delay = 0
	flir.HeatRateUp = 0
	flir.HeatRateDown = 0
	flir.UseableByAI = false
	flir.StartAttack = function( ent )
		if self:GetFLIR() then
			self:SetFLIR(false)
			self:EmitSound("sw/misc/switch_off.mp3")
			self:EmitSound("sw/misc/nv_off.wav")
		else
			self:SetFLIR(true)
			self:EmitSound("sw/misc/switch_on.mp3")
			self:EmitSound("sw/misc/nv_on.wav")			
		end
	end
	flir.HudPaint = function( ent, X, Y, ply )
		local ID = ent:LookupAttachment( "muzzle" )
		local Attachment = ent:GetAttachment( ID )

		if Attachment then
			local tr = util.TraceLine( {
				start = Attachment.Pos,
				endpos = Attachment.Pos + Attachment.Ang:Forward() * 500000,
				filter = ent:GetCrosshairFilterEnts()
			} )

			local Crosshair = tr.HitPos:ToScreen() 

			ent:PaintCrosshairOuter( Crosshair, colCrosshair )
			ent:PaintCrosshairCenter( Crosshair, colCrosshair )

			ent:LVSPaintHitMarker( Crosshair )

			if not ent:GetDriverSeat():GetThirdPersonMode() then
				if ply:lvsKeyDown("ZOOM") then
					local zoom_mat = MarnalWS.Material( "marnal/vehicules/sights/10dbb092/m_22" )
					local X = ScrW() * 0.5
					local Y = ScrH() * 0.5
					if self:GetFLIR() then
						local noise_mat = MarnalWS.Material( "marnal/vehicules/ws/shared/m_noise" )
						surface.SetDrawColor( 255, 255, 255, 255 )
						surface.SetMaterial( MarnalPackChemins.Material(noise_mat) ) 
						surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
					end
					surface.SetDrawColor( 255, 255, 255, 255 )
					surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )

					trtab.start = Attachment.Pos
					trtab.endpos = (Attachment.Pos + Attachment.Ang:Forward() * 900000)
					trtab.filter = self
					local tr = util.TraceLine(trtab)
					local range = (math.ceil(100*(tr.StartPos:Distance(tr.HitPos)*0.024))/100)
					if tr.HitSky then
						range = "-"
					else
						range = range.."m"
					end
					surface.SetTextColor( 255, 255, 255, 255 )
					surface.SetTextPos( (ScrW()*0.475), (ScrH()/1.75) )
					surface.SetFont("sw_digital")
					surface.DrawText( "RANGE: "..range )

					if IsValid(ent:GetDriverSeat():GetDriver()) then
						if not ent:GetDriverSeat():GetThirdPersonMode() then	
							if self:GetFLIR() then	
								MarnalWS.StartXRay(self, XRayFX)
							else
								MarnalWS.StopXRay()
							end
						else
							MarnalWS.StopXRay()
						end
					end
				else
					MarnalWS.StopXRay()
				end
			else
				MarnalWS.StopXRay()
			end

			self:LVSPaintHitMarker( Crosshair )
		end

		local radar = {}
		radar.scale = ScrH()/4 -- 4 is scale
		radar.OffsetX = 16
		radar.OffsetY = ScrH()/3
		radar.x = ScrW()-radar.scale-radar.OffsetX
		radar.y = ScrH()-radar.scale-radar.OffsetY
		radar.radius = 35000
		radar.ping_colour = colRadarGreen
	
		self.NextPing = self.NextPing or 0
		local curtime = CurTime()
		local vertices = RadarCircle(radar)
		surface.SetTexture(radarTexture)
		surface.SetDrawColor(0,100,0,255)
		surface.DrawPoly(vertices)
		draw.RoundedBox( 0, radar.x+radar.scale/2, radar.y, 1, radar.scale, colRadarGreen )
		draw.RoundedBox( 0, radar.x, radar.y+radar.scale/2, radar.scale, 1, colRadarGreen )
	
		local Pings = MarnalWS.RadarPings(self, radar.radius, "air")
	
		local count = table.Count(Pings)
		if ( count > 0 ) then
			for k,v in ipairs(Pings) do
				radar.ping_colour = colRadarPing
	
				local cx = radar.x+radar.scale/2
				local cy = radar.y+radar.scale/2
				local vdiff = v:GetPos()-self:GetPos()
		
				local ID = self:LookupAttachment( "view" )
				local Attachment = self:GetAttachment( ID )
				if not Attachment then MarnalWS.StopXRay() return end
				local px = (vdiff.x/radar.radius)
				local py = (vdiff.y/radar.radius)
				local z = math.sqrt( px*px + py*py )
				local phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( Attachment.Ang:Forward().x, Attachment.Ang:Forward().y ) ) + 90 )
				px = math.cos(phi)*z
				py = math.sin(phi)*z
				
				draw.RoundedBox( 8, cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 4, 4, radar.ping_colour )
			end
		end
	end
	flir.OnThink = function( ent, active)
		if not active then return end
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
		Angles:Normalize()

		local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("cannon_pitch"), -Angles.p, 110*FrameTime() ), -28, 85 )
		local Yaw = math.ApproachAngle( base:GetPoseParameter("cannon_yaw"), Angles.y, 110*FrameTime() )

		if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
		base:SetPoseParameter("cannon_yaw", Yaw )
		base:SetPoseParameter("cannon_pitch", Pitch )
	end
	self:AddWeapon( flir )

	local weapon = {}
	weapon.Icon = Material("lvs/weapons/mg.png")
	weapon.Ammo = 1470
	weapon.Delay = 0.02
	weapon.HeatRateUp = 0.35
	weapon.HeatRateDown = 0.35
	weapon.Attack = function( ent )
		local ID = self:LookupAttachment( "muzzle" )
		local Attachment = self:GetAttachment( ID )

		local bullet = {}
		bullet.Src 	= Attachment.Pos
		bullet.Dir 	= Attachment.Ang:Forward()
		bullet.Spread 	= Vector(0.028,0.028,0.028)
		bullet.EnableBallistics = true
		bullet.TracerName = "lvs_tracer_yellow"
		bullet.Force	= 5100
		bullet.HullSize 	= 15
		bullet.Damage	= 85
		bullet.SplashDamage = 25
		bullet.SplashDamageRadius = 70
		bullet.Velocity = 20720
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		self:GetPhysicsObject():ApplyForceCenter(Attachment.Ang:Forward()*-25000)

		MarnalWS.Muzzle(Attachment.Pos,Attachment.Ang,nil)
		util.ScreenShake( Attachment.Pos, 0.15, 1.5, 1, 350, true, nil )
		
		ent:ResetSequence("fire")

		ent:TakeAmmo( 1 )
	end
	weapon.OnThink = function( ent, active)
		if not active then return end
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
		Angles:Normalize()

		local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("cannon_pitch"), -Angles.p, 110*FrameTime() ), -28, 85 )
		local Yaw = math.ApproachAngle( base:GetPoseParameter("cannon_yaw"), Angles.y, 110*FrameTime() )

		if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
		base:SetPoseParameter("cannon_yaw", Yaw )
		base:SetPoseParameter("cannon_pitch", Pitch )
	end
	weapon.StartAttack = function( ent )
		if not IsValid( ent.SNDTurret ) then return end
		ent.SNDTurret:Play()
	end
	weapon.FinishAttack = function( ent )
		if not IsValid( ent.SNDTurret ) then return end
		ent.SNDTurret:Stop()

		if not IsValid( ent.SNDTurretStop ) then return end
		ent.SNDTurretStop:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local ID = ent:LookupAttachment( "muzzle" )
		local Attachment = ent:GetAttachment( ID )

		if Attachment then
			local tr = util.TraceLine( {
				start = Attachment.Pos,
				endpos = Attachment.Pos + Attachment.Ang:Forward() * 500000,
				filter = ent:GetCrosshairFilterEnts()
			} )

			local Crosshair = tr.HitPos:ToScreen() 

			ent:PaintCrosshairOuter( Crosshair, colCrosshair )
			ent:PaintCrosshairCenter( Crosshair, colCrosshair )

			ent:LVSPaintHitMarker( Crosshair )

			if not ent:GetDriverSeat():GetThirdPersonMode() then
				if ply:lvsKeyDown("ZOOM") then
					local zoom_mat = MarnalWS.Material( "marnal/vehicules/sights/10dbb092/m_22" )
					local X = ScrW() * 0.5
					local Y = ScrH() * 0.5
					if self:GetFLIR() then
						local noise_mat = MarnalWS.Material( "marnal/vehicules/ws/shared/m_noise" )
						surface.SetDrawColor( 255, 255, 255, 255 )
						surface.SetMaterial( MarnalPackChemins.Material(noise_mat) ) 
						surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
					end
					surface.SetDrawColor( 255, 255, 255, 255 )
					surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )

					trtab.start = Attachment.Pos
					trtab.endpos = (Attachment.Pos + Attachment.Ang:Forward() * 900000)
					trtab.filter = self
					local tr = util.TraceLine(trtab)
					local range = (math.ceil(100*(tr.StartPos:Distance(tr.HitPos)*0.024))/100)
					if tr.HitSky then
						range = "-"
					else
						range = range.."m"
					end
					surface.SetTextColor( 255, 255, 255, 255 )
					surface.SetTextPos( (ScrW()*0.475), (ScrH()/1.75) )
					surface.SetFont("sw_digital")
					surface.DrawText( "RANGE: "..range )

					if IsValid(ent:GetDriverSeat():GetDriver()) then
						if not ent:GetDriverSeat():GetThirdPersonMode() then	
							if self:GetFLIR() then	
								MarnalWS.StartXRay(self, XRayFX)
							else
								MarnalWS.StopXRay()
							end
						else
							MarnalWS.StopXRay()
						end
					end
				else
					MarnalWS.StopXRay()
				end
			else
				MarnalWS.StopXRay()
			end

			self:LVSPaintHitMarker( Crosshair )
		end

		local radar = {}
		radar.scale = ScrH()/4 -- 4 is scale
		radar.OffsetX = 16
		radar.OffsetY = ScrH()/3
		radar.x = ScrW()-radar.scale-radar.OffsetX
		radar.y = ScrH()-radar.scale-radar.OffsetY
		radar.radius = 35000
		radar.ping_colour = colRadarGreen
	
		self.NextPing = self.NextPing or 0
		local curtime = CurTime()
		local vertices = RadarCircle(radar)
		surface.SetTexture(radarTexture)
		surface.SetDrawColor(0,100,0,255)
		surface.DrawPoly(vertices)
		draw.RoundedBox( 0, radar.x+radar.scale/2, radar.y, 1, radar.scale, colRadarGreen )
		draw.RoundedBox( 0, radar.x, radar.y+radar.scale/2, radar.scale, 1, colRadarGreen )
	
		local Pings = MarnalWS.RadarPings(self, radar.radius, "air")
	
		local count = table.Count(Pings)
		if ( count > 0 ) then
			for k,v in ipairs(Pings) do
				radar.ping_colour = colRadarPing
	
				local cx = radar.x+radar.scale/2
				local cy = radar.y+radar.scale/2
				local vdiff = v:GetPos()-self:GetPos()
		
				local ID = self:LookupAttachment( "view" )
				local Attachment = self:GetAttachment( ID )
				if not Attachment then MarnalWS.StopXRay() return end
				local px = (vdiff.x/radar.radius)
				local py = (vdiff.y/radar.radius)
				local z = math.sqrt( px*px + py*py )
				local phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( Attachment.Ang:Forward().x, Attachment.Ang:Forward().y ) ) + 90 )
				px = math.cos(phi)*z
				py = math.sin(phi)*z
				
				draw.RoundedBox( 8, cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 4, 4, radar.ping_colour )
			end
		end
	end
	self:AddWeapon( weapon )

	local weapon = {}
	weapon.Icon = Material("lvs/weapons/tank_noturret.png")
	weapon.Ammo = -1
	weapon.Delay = 0
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.HudPaint = function( ent, X, Y, ply )
		local ID = ent:LookupAttachment( "muzzle" )
		local Attachment = ent:GetAttachment( ID )

		if Attachment then
			local tr = util.TraceLine( {
				start = Attachment.Pos,
				endpos = Attachment.Pos + Attachment.Ang:Forward() * 500000,
				filter = ent:GetCrosshairFilterEnts()
			} )

			local Crosshair = tr.HitPos:ToScreen() 

			ent:PaintCrosshairOuter( Crosshair, colCrosshair )
			ent:PaintCrosshairCenter( Crosshair, colCrosshair )

			ent:LVSPaintHitMarker( Crosshair )

			if not ent:GetDriverSeat():GetThirdPersonMode() then
				if ply:lvsKeyDown("ZOOM") then
					local zoom_mat = MarnalWS.Material( "marnal/vehicules/sights/10dbb092/m_22" )
					local X = ScrW() * 0.5
					local Y = ScrH() * 0.5
					if self:GetFLIR() then
						local noise_mat = MarnalWS.Material( "marnal/vehicules/ws/shared/m_noise" )
						surface.SetDrawColor( 255, 255, 255, 255 )
						surface.SetMaterial( MarnalPackChemins.Material(noise_mat) ) 
						surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
					end
					surface.SetDrawColor( 255, 255, 255, 255 )
					surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )

					trtab.start = Attachment.Pos
					trtab.endpos = (Attachment.Pos + Attachment.Ang:Forward() * 900000)
					trtab.filter = self
					local tr = util.TraceLine(trtab)
					local range = (math.ceil(100*(tr.StartPos:Distance(tr.HitPos)*0.024))/100)
					if tr.HitSky then
						range = "-"
					else
						range = range.."m"
					end
					surface.SetTextColor( 255, 255, 255, 255 )
					surface.SetTextPos( (ScrW()*0.475), (ScrH()/1.75) )
					surface.SetFont("sw_digital")
					surface.DrawText( "RANGE: "..range )

					if IsValid(ent:GetDriverSeat():GetDriver()) then
						if not ent:GetDriverSeat():GetThirdPersonMode() then	
							if self:GetFLIR() then	
								MarnalWS.StartXRay(self, XRayFX)
							else
								MarnalWS.StopXRay()
							end
						else
							MarnalWS.StopXRay()
						end
					end
				else
					MarnalWS.StopXRay()
				end
			else
				MarnalWS.StopXRay()
			end

			self:LVSPaintHitMarker( Crosshair )
		end

		local radar = {}
		radar.scale = ScrH()/4 -- 4 is scale
		radar.OffsetX = 16
		radar.OffsetY = ScrH()/3
		radar.x = ScrW()-radar.scale-radar.OffsetX
		radar.y = ScrH()-radar.scale-radar.OffsetY
		radar.radius = 35000
		radar.ping_colour = colRadarGreen
	
		self.NextPing = self.NextPing or 0
		local curtime = CurTime()
		local vertices = RadarCircle(radar)
		surface.SetTexture(radarTexture)
		surface.SetDrawColor(0,100,0,255)
		surface.DrawPoly(vertices)
		draw.RoundedBox( 0, radar.x+radar.scale/2, radar.y, 1, radar.scale, colRadarGreen )
		draw.RoundedBox( 0, radar.x, radar.y+radar.scale/2, radar.scale, 1, colRadarGreen )
	
		local Pings = MarnalWS.RadarPings(self, radar.radius, "air")
	
		local count = table.Count(Pings)
		if ( count > 0 ) then
			for k,v in ipairs(Pings) do
				radar.ping_colour = colRadarPing
	
				local cx = radar.x+radar.scale/2
				local cy = radar.y+radar.scale/2
				local vdiff = v:GetPos()-self:GetPos()
		
				local ID = self:LookupAttachment( "view" )
				local Attachment = self:GetAttachment( ID )
				if not Attachment then MarnalWS.StopXRay() return end
				local px = (vdiff.x/radar.radius)
				local py = (vdiff.y/radar.radius)
				local z = math.sqrt( px*px + py*py )
				local phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( Attachment.Ang:Forward().x, Attachment.Ang:Forward().y ) ) + 90 )
				px = math.cos(phi)*z
				py = math.sin(phi)*z
				
				draw.RoundedBox( 8, cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 4, 4, radar.ping_colour )
			end
		end
	end
	self:AddWeapon( weapon )
end

function ENT:OnRemoved()
	MarnalWS.StopXRay(self)
end

