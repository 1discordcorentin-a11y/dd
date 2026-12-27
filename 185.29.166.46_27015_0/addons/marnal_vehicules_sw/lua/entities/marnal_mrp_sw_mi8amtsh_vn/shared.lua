-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_mi8amtsh_vn/shared.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
local colImpact = Color(0,255,0,255)
local colLockRed, colLockWhite, colLockShadow = Color(255,0,0,255), Color(255,255,255,255), Color(0,0,0,80)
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
ENT.VehicleCategory = "Véhicules russes"
ENT.VehicleSubCategory = "Hélicoptères"
ENT.SubCategory = "Hélicoptères"
ENT.Base = "lvs_base_helicopter"

ENT.PrintName = "[LVS] MI-8AMTSh-VN"

ENT.Category = "Véhicules russes"

ENT.Spawnable			= true
ENT.AdminSpawnable		= false
ENT.HudThirdPerson		= true
ENT.HudColor = Color(0,255,0,150)

ENT.ViewOffset = Vector(0, 2.1, 1.25)

ENT.MDL = "models/marnal/vehicules/mrp/f70330bcf798cc83a73880cc.mdl"

ENT.AITEAM = 1

ENT.MaxHealth = 1725
ENT.MaxHealthFuelTank = 300

ENT.MaxVelocity = 2000

ENT.ThrustUp = 1.1
ENT.ThrustDown = 0.8
ENT.ThrustRate = 1.1

ENT.ThrottleRateUp = 0.05
ENT.ThrottleRateDown = 0.05

ENT.TurnRatePitch = 0.75
ENT.TurnRateYaw = 1
ENT.TurnRateRoll = 0.75

ENT.ForceLinearDampingMultiplier = 1.5

ENT.ForceAngleMultiplier = 1
ENT.ForceAngleDampingMultiplier = 1

ENT.EngineSounds = {
	{
		sound = "sw/mi8/rotor_loop_close.wav",
		sound_int = "sw/mi8/int_engine.wav",
		Pitch = 0,
		PitchMin = 0,
		PitchMax = 255,
		PitchMul = 100,
		Volume = 1,
		VolumeMin = 0,
		VolumeMax = 1,
		SoundLevel = 125,
		UseDoppler = true,
	},
	{
		sound = "sw/mi8/rotor_loop_dist.wav",
		sound_int = "sw/mi8/rotor_loop_int.wav",
		Pitch = 0,
		PitchMin = 0,
		PitchMax = 255,
		PitchMul = 100,
		Volume = 1,
		VolumeMin = 0,
		VolumeMax = 1,
		SoundLevel = 125,
		UseDoppler = true,
	},
}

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
	DrawMotionBlur(FrameTime() * 50, 0.5, 0.05)
	DrawBokehDOF( 0.15, 1, 12 )
end

ENT.Pylons = {
	Vector(18,80.9,55),
	Vector(18,-80.9,55),
	Vector(18,105,55),
	Vector(18,-105,55),
	Vector(18,125.3,55),
	Vector(18,-125.3,55),
}
ENT.Loadouts = 7

function ENT:OnSetupDataTables()
	self:AddDT( "Int", "Loadout" , { KeyName = "loadout",	Edit = { type = "Int",	order = 3, min = 1, max = self.Loadouts, category = "Weapons"} } )

	self:AddDT( "Bool", "Lamp" )
	self:AddDT( "Bool", "FLIR" )
	self:AddDT( "Entity", "GunnerSeat" )

	self:AddDT( "Entity", "FuelTank" )
	self:AddDT( "Entity", "ClosestEnt" )
	self:AddDT( "Float", "ClosestDist" )
	self:AddDT( "Bool", "IsLocked" )
	self:AddDT( "Int", "LockTimer" )
	self:AddDT( "Int", "SeekerAngle" )
	self:AddDT( "Int", "SeekerDist" )
	self:SetIsLocked( false )
	self:SetClosestDist(0)
	self:SetClosestEnt(nil)

end

function ENT:InitWeapons()
	local loadout = self:GetNWInt("Loadout")
	local flares = {}
	flares.Icon = Material("marnal_mrp/vehicles/icons/flares.png")
	flares.Ammo = 128
	flares.Delay = 0.25
	flares.HeatRateUp = 1.5
	flares.HeatRateDown = 0.75
	flares.UseableByAI = false
	flares.Attack = function( ent )
		self:EmitSound("sw/misc/flr_"..math.random(1,3)..".wav")
		local projectile = MarnalWS.Launch(self, ent, {
			kind = "flare",
			pos = self:LocalToWorld(Vector(-52,52,94)),
			ang = self:GetAngles()+Angle(math.Rand(-3,3),90,math.Rand(-3,3)),
			damage = 500,
			radius = 250,
			speed = 2512,
		})
		if IsValid(projectile) == false then return end
		local projectile = MarnalWS.Launch(self, ent, {
			kind = "flare",
			pos = self:LocalToWorld(Vector(-52,-52,94)),
			ang = self:GetAngles()-Angle(math.Rand(-3,3),90,math.Rand(-3,3)),
			damage = 500,
			radius = 250,
			speed = 2512,
		})
		if IsValid(projectile) == false then return end
		ent:TakeAmmo( 2 )	
	end
	flares.HudPaint = function( ent, X, Y, ply )
		if self:GetEngineActive() then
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
		
			local Pings = MarnalWS.RadarPings(self, radar.radius, "ground")
		
			local count = table.Count(Pings)
			if ( count > 0 ) then
				for k,v in ipairs(Pings) do
					radar.ping_colour = colRadarPing
		
					local cx = radar.x+radar.scale/2
					local cy = radar.y+radar.scale/2
					local vdiff = v:GetPos()-self:GetPos()
			
					local ID = self:LookupAttachment( "view" )
					local Attachment = self:GetAttachment( ID )
					local px = (vdiff.x/radar.radius)
					local py = (vdiff.y/radar.radius)
					local z = math.sqrt( px*px + py*py )
					local phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
					px = math.cos(phi)*z
					py = math.sin(phi)*z
					
					draw.RoundedBox( 8, cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 4, 4, radar.ping_colour )
		
					if IsValid(self:GetClosestEnt()) then
						if v == self:GetClosestEnt() then
							local cx = radar.x+radar.scale/2
							local cy = radar.y+radar.scale/2
							local vdiff = v:GetPos()-self:GetPos()

							px = (vdiff.x/radar.radius)
							py = (vdiff.y/radar.radius)
							z = math.sqrt( px*px + py*py )
							phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
							px = math.cos(phi)*z
							py = math.sin(phi)*z		
							if self:GetIsLocked() then
								surface.SetDrawColor( 255, 0, 0, 255 )	
							else
								surface.SetDrawColor( 255, 255, 255, 255 )	
							end
							surface.DrawCircle( cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 5 )
						end
					end
				end
			end
		end
	end
	self:AddWeapon( flares )

	local kord = {}
	kord.Icon = Material("marnal/vehicules/mrp/icons/nsvt")
	kord.Ammo = 1000
	kord.Delay = 0.1
	kord.HeatRateUp = 0.1
	kord.HeatRateDown = 0.1
	kord.Attack = function( ent )
		local bullet = {}
		bullet.Src 	= self:LocalToWorld(Vector(58,75.45,73.85))
		bullet.Dir 	= self:LocalToWorldAngles(Angle(-3,0,0)):Forward()
		bullet.Spread 	= Vector(0.015,0.015,0.015)
		bullet.EnableBallistics = true
		bullet.TracerName = "lvs_tracer_yellow"
		bullet.Force	= 3400
		bullet.HullSize = 15
		bullet.Damage	= 60
		bullet.Velocity = 40000
		bullet.Attacker 	= ent:GetDriver()
		MarnalHeliGun.Fire(ent, bullet, self)
		MarnalWS.Muzzle(self:LocalToWorld(Vector(58,75.45,73.85)),self:LocalToWorldAngles(Angle(-3,0,0)),nil)

		local bullet = {}
		bullet.Src 	= self:LocalToWorld(Vector(58,-75.45,73.85))
		bullet.Dir 	= self:LocalToWorldAngles(Angle(-3,0,0)):Forward()
		bullet.Spread 	= Vector(0.015,0.015,0.015)
		bullet.EnableBallistics = true
		bullet.TracerName = "lvs_tracer_yellow"
		bullet.Force	= 3400
		bullet.HullSize = 15
		bullet.Damage	= 60
		bullet.Velocity = 40000
		bullet.Attacker 	= ent:GetDriver()
		MarnalHeliGun.Fire(ent, bullet, self)
		MarnalWS.Muzzle(self:LocalToWorld(Vector(58,-75.45,73.85)),self:LocalToWorldAngles(Angle(-3,0,0)),nil)

		ent:TakeAmmo( 2 )
	end
	kord.StartAttack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) or not IsValid( base.SNDKord ) then return end
		base.SNDKord:Play()
	end
	kord.FinishAttack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) or not IsValid( base.SNDKord ) then return end
		base.SNDKord:Stop()

		if not IsValid( base.SNDKordStop ) then return end
		base.SNDKordStop:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
	end
	kord.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local tr = util.TraceLine( {
			start = self:LocalToWorld(Vector(58,0,73.85)),
			endpos = self:LocalToWorldAngles(Angle(-3,0,0)):Forward() * 500000,
			filter = base:GetCrosshairFilterEnts()
		} )

		local Crosshair = tr.HitPos:ToScreen() 
		base:PaintCrosshairOuter( Crosshair, colCrosshair )
		base:PaintCrosshairCenter( Crosshair, colCrosshair )
		base:LVSPaintHitMarker( Crosshair )
		
		if self:GetEngineActive() then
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
		
			local Pings = MarnalWS.RadarPings(self, radar.radius, "ground")
		
			local count = table.Count(Pings)
			if ( count > 0 ) then
				for k,v in ipairs(Pings) do
					radar.ping_colour = colRadarPing
		
					local cx = radar.x+radar.scale/2
					local cy = radar.y+radar.scale/2
					local vdiff = v:GetPos()-self:GetPos()
			
					local ID = self:LookupAttachment( "view" )
					local Attachment = self:GetAttachment( ID )
					local px = (vdiff.x/radar.radius)
					local py = (vdiff.y/radar.radius)
					local z = math.sqrt( px*px + py*py )
					local phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
					px = math.cos(phi)*z
					py = math.sin(phi)*z
					
					draw.RoundedBox( 8, cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 4, 4, radar.ping_colour )
		
					if IsValid(self:GetClosestEnt()) then
						if v == self:GetClosestEnt() then
							local cx = radar.x+radar.scale/2
							local cy = radar.y+radar.scale/2
							local vdiff = v:GetPos()-self:GetPos()

							px = (vdiff.x/radar.radius)
							py = (vdiff.y/radar.radius)
							z = math.sqrt( px*px + py*py )
							phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
							px = math.cos(phi)*z
							py = math.sin(phi)*z		
							if self:GetIsLocked() then
								surface.SetDrawColor( 255, 0, 0, 255 )	
							else
								surface.SetDrawColor( 255, 255, 255, 255 )	
							end
							surface.DrawCircle( cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 5 )
						end
					end
				end
			end
		end
	end
	MarnalHeliGun.Configure(kord, self, {camera = "view", position = Vector(58,75.45,73.85)})
	self:AddWeapon( kord )

	if loadout == 1 then
		local s8 = {}
		s8.Icon = Material("lvs/weapons/missile.png")
		s8.Ammo = 120
		s8.Delay = 0.15
		s8.HeatRateUp = 0
		s8.HeatRateDown = 0
		s8.Attack = function( ent )

			local fS = {
				Vector(58,80.9,45),
				Vector(58,105,45),
				Vector(58,125.3,45),
			}
			self.NumSec = self.NumSec and self.NumSec + 1 or 1
			if self.NumSec > 3 then self.NumSec = 1 end
			local Pos = self:LocalToWorld(fS[self.NumSec]+Vector(0,math.Rand(-7,7),math.Rand(-7,7)))
			MarnalWS.Muzzle(self:LocalToWorld(fS[self.NumSec]),self:GetAngles(),self)

			local projectile = MarnalWS.Launch(self, ent, {
				kind = "rocket",
				pos = Pos,
				ang = self:GetAngles()+Angle(-3+math.Rand(-1,1),math.Rand(-1,1),math.Rand(-1,1)),
				damage = 300,
				radius = 90,
				speed = 4396,
			})
			if IsValid(projectile) == false then return end
			if not IsValid( self.SNDRkt ) then return end
			self.SNDRkt:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
	
			local fS2 = {
				Vector(58,-80.9,45),
				Vector(58,-105,45),
				Vector(58,-125.3,45),
			}
			self.NumSec2 = self.NumSec2 and self.NumSec2 + 1 or 1
			if self.NumSec2 > 3 then self.NumSec2 = 1 end
			local Pos2 = self:LocalToWorld(fS2[self.NumSec2]+Vector(0,math.Rand(-7,7),math.Rand(-7,7)))
			MarnalWS.Muzzle(self:LocalToWorld(fS2[self.NumSec2]),self:GetAngles(),self)

			local projectile = MarnalWS.Launch(self, ent, {
				kind = "rocket",
				pos = Pos2,
				ang = self:GetAngles()+Angle(-3+math.Rand(-1,1),math.Rand(-1,1),math.Rand(-1,1)),
				damage = 300,
				radius = 90,
				speed = 4396,
			})
			if IsValid(projectile) == false then return end
			if not IsValid( self.SNDRkt ) then return end
			self.SNDRkt:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
	
			ent:TakeAmmo( 2 )	
		end
		s8.HudPaint = function( ent, X, Y, ply )
			if self:GetEngineActive() then
				local color_red = colImpact
				local TargetPos = MarnalWS.RocketImpact(self, 3750, -3):ToScreen()
				surface.DrawCircle( TargetPos.x, TargetPos.y, 1.5 , color_red )
				surface.SetDrawColor(0,255,0,255)

				surface.DrawLine( TargetPos.x-4, TargetPos.y-4,TargetPos.x-13, TargetPos.y-13 )
				surface.DrawLine( TargetPos.x+3, TargetPos.y-4,TargetPos.x+12, TargetPos.y-13 )
				surface.DrawLine( TargetPos.x+3, TargetPos.y+3,TargetPos.x+12, TargetPos.y+12 )
				surface.DrawLine( TargetPos.x-4, TargetPos.y+3,TargetPos.x-13, TargetPos.y+12 )
			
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
			
				local Pings = MarnalWS.RadarPings(self, radar.radius, "ground")
			
				local count = table.Count(Pings)
				if ( count > 0 ) then
					for k,v in ipairs(Pings) do
						radar.ping_colour = colRadarPing
			
						local cx = radar.x+radar.scale/2
						local cy = radar.y+radar.scale/2
						local vdiff = v:GetPos()-self:GetPos()
				
						local ID = self:LookupAttachment( "view" )
						local Attachment = self:GetAttachment( ID )
						local px = (vdiff.x/radar.radius)
						local py = (vdiff.y/radar.radius)
						local z = math.sqrt( px*px + py*py )
						local phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
						px = math.cos(phi)*z
						py = math.sin(phi)*z
						
						draw.RoundedBox( 8, cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 4, 4, radar.ping_colour )
			
						if IsValid(self:GetClosestEnt()) then
							if v == self:GetClosestEnt() then
								local cx = radar.x+radar.scale/2
								local cy = radar.y+radar.scale/2
								local vdiff = v:GetPos()-self:GetPos()
	
								px = (vdiff.x/radar.radius)
								py = (vdiff.y/radar.radius)
								z = math.sqrt( px*px + py*py )
								phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
								px = math.cos(phi)*z
								py = math.sin(phi)*z		
								if self:GetIsLocked() then
									surface.SetDrawColor( 255, 0, 0, 255 )	
								else
									surface.SetDrawColor( 255, 255, 255, 255 )	
								end
								surface.DrawCircle( cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 5 )
							end
						end
					end
				end
			end
		end
		self:AddWeapon( s8 )
	elseif loadout == 2 then
		local s13 = {}
		s13.Icon = Material("lvs/weapons/missile.png")
		s13.Ammo = 30
		s13.Delay = 0.5
		s13.HeatRateUp = 0
		s13.HeatRateDown = 0
		s13.Attack = function( ent )

			local fS = {
				Vector(83,80.9,49),
				Vector(83,105,49),
				Vector(83,125.3,49),
			}
			self.NumSec = self.NumSec and self.NumSec + 1 or 1
			if self.NumSec > 3 then self.NumSec = 1 end
			local Pos = self:LocalToWorld(fS[self.NumSec]+Vector(0,math.Rand(-4,4),math.Rand(-4,4)))
			MarnalWS.Muzzle(self:LocalToWorld(fS[self.NumSec]),self:GetAngles(),self)

			local projectile = MarnalWS.Launch(self, ent, {
				kind = "rocket",
				pos = Pos,
				ang = self:LocalToWorldAngles(Angle(-3,0,0)),
				damage = 3000,
				radius = 125,
				speed = 3328,
			})
			if IsValid(projectile) == false then return end
			if not IsValid( self.SNDRkt ) then return end
			self.SNDRkt:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
	
			local fS2 = {
				Vector(83,-80.9,49),
				Vector(83,-105,49),
				Vector(83,-125.3,49),
			}
			self.NumSec2 = self.NumSec2 and self.NumSec2 + 1 or 1
			if self.NumSec2 > 3 then self.NumSec2 = 1 end
			local Pos2 = self:LocalToWorld(fS2[self.NumSec2]+Vector(0,math.Rand(-4,4),math.Rand(-4,4)))
			MarnalWS.Muzzle(self:LocalToWorld(fS2[self.NumSec2]),self:GetAngles(),self)

			local projectile = MarnalWS.Launch(self, ent, {
				kind = "rocket",
				pos = Pos2,
				ang = self:LocalToWorldAngles(Angle(-3,0,0)),
				damage = 3000,
				radius = 125,
				speed = 3328,
			})
			if IsValid(projectile) == false then return end
			if not IsValid( self.SNDRkt ) then return end
			self.SNDRkt:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
	
			ent:TakeAmmo( 2 )	
		end
		s13.HudPaint = function( ent, X, Y, ply )
			if self:GetEngineActive() then
				local color_red = colImpact
				local TargetPos = MarnalWS.RocketImpact(self, 3500, -3):ToScreen()
				surface.DrawCircle( TargetPos.x, TargetPos.y, 1.5 , color_red )
				surface.SetDrawColor(0,255,0,255)

				surface.DrawLine( TargetPos.x-4, TargetPos.y-4,TargetPos.x-13, TargetPos.y-13 )
				surface.DrawLine( TargetPos.x+3, TargetPos.y-4,TargetPos.x+12, TargetPos.y-13 )
				surface.DrawLine( TargetPos.x+3, TargetPos.y+3,TargetPos.x+12, TargetPos.y+12 )
				surface.DrawLine( TargetPos.x-4, TargetPos.y+3,TargetPos.x-13, TargetPos.y+12 )
			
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
			
				local Pings = MarnalWS.RadarPings(self, radar.radius, "ground")
			
				local count = table.Count(Pings)
				if ( count > 0 ) then
					for k,v in ipairs(Pings) do
						radar.ping_colour = colRadarPing
			
						local cx = radar.x+radar.scale/2
						local cy = radar.y+radar.scale/2
						local vdiff = v:GetPos()-self:GetPos()
				
						local ID = self:LookupAttachment( "view" )
						local Attachment = self:GetAttachment( ID )
						local px = (vdiff.x/radar.radius)
						local py = (vdiff.y/radar.radius)
						local z = math.sqrt( px*px + py*py )
						local phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
						px = math.cos(phi)*z
						py = math.sin(phi)*z
						
						draw.RoundedBox( 8, cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 4, 4, radar.ping_colour )
			
						if IsValid(self:GetClosestEnt()) then
							if v == self:GetClosestEnt() then
								local cx = radar.x+radar.scale/2
								local cy = radar.y+radar.scale/2
								local vdiff = v:GetPos()-self:GetPos()
	
								px = (vdiff.x/radar.radius)
								py = (vdiff.y/radar.radius)
								z = math.sqrt( px*px + py*py )
								phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
								px = math.cos(phi)*z
								py = math.sin(phi)*z		
								if self:GetIsLocked() then
									surface.SetDrawColor( 255, 0, 0, 255 )	
								else
									surface.SetDrawColor( 255, 255, 255, 255 )	
								end
								surface.DrawCircle( cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 5 )
							end
						end
					end
				end
			end
		end
		self:AddWeapon( s13 )
	elseif loadout == 3 then
		local s8 = {}
		s8.Icon = Material("lvs/weapons/missile.png")
		s8.Ammo = 80
		s8.Delay = 0.15
		s8.HeatRateUp = 0
		s8.HeatRateDown = 0
		s8.Attack = function( ent )

			local fS = {
				Vector(58,105,45),
				Vector(58,125.3,45),
			}
			self.NumSec = self.NumSec and self.NumSec + 1 or 1
			if self.NumSec > 2 then self.NumSec = 1 end
			local Pos = self:LocalToWorld(fS[self.NumSec]+Vector(0,math.Rand(-7,7),math.Rand(-7,7)))
			MarnalWS.Muzzle(self:LocalToWorld(fS[self.NumSec]),self:GetAngles(),self)

			local projectile = MarnalWS.Launch(self, ent, {
				kind = "rocket",
				pos = Pos,
				ang = self:GetAngles()+Angle(-3+math.Rand(-1,1),math.Rand(-1,1),math.Rand(-1,1)),
				damage = 300,
				radius = 90,
				speed = 4396,
			})
			if IsValid(projectile) == false then return end
			if not IsValid( self.SNDRkt ) then return end
			self.SNDRkt:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
	
			local fS2 = {
				Vector(58,-105,45),
				Vector(58,-125.3,45),
			}
			self.NumSec2 = self.NumSec2 and self.NumSec2 + 1 or 1
			if self.NumSec2 > 2 then self.NumSec2 = 1 end
			local Pos2 = self:LocalToWorld(fS2[self.NumSec2]+Vector(0,math.Rand(-7,7),math.Rand(-7,7)))
			MarnalWS.Muzzle(self:LocalToWorld(fS2[self.NumSec2]),self:GetAngles(),self)

			local projectile = MarnalWS.Launch(self, ent, {
				kind = "rocket",
				pos = Pos2,
				ang = self:GetAngles()+Angle(-3+math.Rand(-1,1),math.Rand(-1,1),math.Rand(-1,1)),
				damage = 300,
				radius = 90,
				speed = 4396,
			})
			if IsValid(projectile) == false then return end
			if not IsValid( self.SNDRkt ) then return end
			self.SNDRkt:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
	
			ent:TakeAmmo( 2 )	
		end
		s8.HudPaint = function( ent, X, Y, ply )
			if self:GetEngineActive() then
				local color_red = colImpact
				local TargetPos = MarnalWS.RocketImpact(self, 3750, -3):ToScreen()
				surface.DrawCircle( TargetPos.x, TargetPos.y, 1.5 , color_red )
				surface.SetDrawColor(0,255,0,255)

				surface.DrawLine( TargetPos.x-4, TargetPos.y-4,TargetPos.x-13, TargetPos.y-13 )
				surface.DrawLine( TargetPos.x+3, TargetPos.y-4,TargetPos.x+12, TargetPos.y-13 )
				surface.DrawLine( TargetPos.x+3, TargetPos.y+3,TargetPos.x+12, TargetPos.y+12 )
				surface.DrawLine( TargetPos.x-4, TargetPos.y+3,TargetPos.x-13, TargetPos.y+12 )
			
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
			
				local Pings = MarnalWS.RadarPings(self, radar.radius, "ground")
			
				local count = table.Count(Pings)
				if ( count > 0 ) then
					for k,v in ipairs(Pings) do
						radar.ping_colour = colRadarPing
			
						local cx = radar.x+radar.scale/2
						local cy = radar.y+radar.scale/2
						local vdiff = v:GetPos()-self:GetPos()
				
						local ID = self:LookupAttachment( "view" )
						local Attachment = self:GetAttachment( ID )
						local px = (vdiff.x/radar.radius)
						local py = (vdiff.y/radar.radius)
						local z = math.sqrt( px*px + py*py )
						local phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
						px = math.cos(phi)*z
						py = math.sin(phi)*z
						
						draw.RoundedBox( 8, cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 4, 4, radar.ping_colour )
			
						if IsValid(self:GetClosestEnt()) then
							if v == self:GetClosestEnt() then
								local cx = radar.x+radar.scale/2
								local cy = radar.y+radar.scale/2
								local vdiff = v:GetPos()-self:GetPos()
	
								px = (vdiff.x/radar.radius)
								py = (vdiff.y/radar.radius)
								z = math.sqrt( px*px + py*py )
								phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
								px = math.cos(phi)*z
								py = math.sin(phi)*z		
								if self:GetIsLocked() then
									surface.SetDrawColor( 255, 0, 0, 255 )	
								else
									surface.SetDrawColor( 255, 255, 255, 255 )	
								end
								surface.DrawCircle( cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 5 )
							end
						end
					end
				end
			end
		end
		self:AddWeapon( s8 )

		local upk23 = {}
		upk23.Icon = Material("lvs/weapons/hmg.png")
		upk23.Ammo = 500
		upk23.Delay = 0.01
		upk23.HeatRateUp = 0
		upk23.HeatRateDown = 0
		upk23.Attack = function( ent )
	
			local fS = {
				Vector(71.85,-79.7,51.45),
				Vector(71.1,-82.1,51.45),
			}
			self.NumSec = self.NumSec and self.NumSec + 1 or 1
			if self.NumSec > 2 then self.NumSec = 1 end
			local Pos = self:LocalToWorld(fS[self.NumSec])
			MarnalWS.Muzzle(Pos,self:GetAngles(),nil)
			util.ScreenShake( Pos, 1, 10, 1, 350, true, nil )

			local bullet = {}
			bullet.Src = Pos
			bullet.Dir = self:GetForward()
			bullet.Spread 	= Vector(0.015,0.015,0.015)
			bullet.EnableBallistics = true
			bullet.TracerName = "lvs_tracer_yellow"
			bullet.Force	= 500
			bullet.HullSize 	= 23
			bullet.Damage	= 85
			bullet.SplashDamage = 25
			bullet.SplashDamageRadius = 70
			bullet.Velocity = 31666
			bullet.Attacker 	= ent:GetDriver()
			MarnalHeliGun.Fire(ent, bullet, self)
	
	
			local fS2 = {
				Vector(71.85,79.7,51.45),
				Vector(71.1,82.1,51.45),
			}
			self.NumSec2 = self.NumSec2 and self.NumSec2 + 1 or 1
			if self.NumSec2 > 2 then self.NumSec2 = 1 end
			local Pos2 = self:LocalToWorld(fS2[self.NumSec2])
			MarnalWS.Muzzle(Pos2,self:GetAngles(),nil)
			util.ScreenShake( Pos2, 1, 10, 1, 350, true, nil )

			local bullet = {}
			bullet.Src = Pos2
			bullet.Dir = self:GetForward()
			bullet.Spread 	= Vector(0.015,0.015,0.015)
			bullet.EnableBallistics = true
			bullet.TracerName = "lvs_tracer_yellow"
			bullet.Force	= 500
			bullet.HullSize 	= 23
			bullet.Damage	= 85
			bullet.SplashDamage = 25
			bullet.SplashDamageRadius = 70
			bullet.Velocity = 31666
			bullet.Attacker 	= ent:GetDriver()
			MarnalHeliGun.Fire(ent, bullet, self)
	
			ent:TakeAmmo( 2 )	
		end
		upk23.StartAttack = function( ent )
			local base = ent:GetVehicle()
			if not IsValid( base ) or not IsValid( base.SNDUpk ) then return end
			base.SNDUpk:Play()
		end
		upk23.FinishAttack = function( ent )
			local base = ent:GetVehicle()
			if not IsValid( base ) or not IsValid( base.SNDUpk ) then return end
			base.SNDUpk:Stop()
	
			if not IsValid( base.SNDUpkStop ) then return end
			base.SNDUpkStop:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
		end
		upk23.HudPaint = function( ent, X, Y, ply )
			if self:GetEngineActive() then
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
			
				local Pings = MarnalWS.RadarPings(self, radar.radius, "ground")
			
				local count = table.Count(Pings)
				if ( count > 0 ) then
					for k,v in ipairs(Pings) do
						radar.ping_colour = colRadarPing
			
						local cx = radar.x+radar.scale/2
						local cy = radar.y+radar.scale/2
						local vdiff = v:GetPos()-self:GetPos()
				
						local ID = self:LookupAttachment( "view" )
						local Attachment = self:GetAttachment( ID )
						local px = (vdiff.x/radar.radius)
						local py = (vdiff.y/radar.radius)
						local z = math.sqrt( px*px + py*py )
						local phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
						px = math.cos(phi)*z
						py = math.sin(phi)*z
						
						draw.RoundedBox( 8, cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 4, 4, radar.ping_colour )
			
						if IsValid(self:GetClosestEnt()) then
							if v == self:GetClosestEnt() then
								local cx = radar.x+radar.scale/2
								local cy = radar.y+radar.scale/2
								local vdiff = v:GetPos()-self:GetPos()
	
								px = (vdiff.x/radar.radius)
								py = (vdiff.y/radar.radius)
								z = math.sqrt( px*px + py*py )
								phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
								px = math.cos(phi)*z
								py = math.sin(phi)*z		
								if self:GetIsLocked() then
									surface.SetDrawColor( 255, 0, 0, 255 )	
								else
									surface.SetDrawColor( 255, 255, 255, 255 )	
								end
								surface.DrawCircle( cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 5 )
							end
						end
					end
				end
			end
		end
		MarnalHeliGun.Configure(upk23, self, {camera = "view"})
		self:AddWeapon( upk23 )
	elseif loadout == 4 then
		local s13 = {}
		s13.Icon = Material("lvs/weapons/missile.png")
		s13.Ammo = 20
		s13.Delay = 0.5
		s13.HeatRateUp = 0
		s13.HeatRateDown = 0
		s13.Attack = function( ent )

			local fS = {
				Vector(45,98.55,36.5),
				Vector(45,122.3,36.5),
			}
			self.NumSec = self.NumSec and self.NumSec + 1 or 1
			if self.NumSec > 2 then self.NumSec = 1 end
			local Pos = self:LocalToWorld(fS[self.NumSec]+Vector(0,math.Rand(-4,4),math.Rand(-4,4)))
			MarnalWS.Muzzle(self:LocalToWorld(fS[self.NumSec]),self:GetAngles(),self)

			local projectile = MarnalWS.Launch(self, ent, {
				kind = "rocket",
				pos = Pos,
				ang = self:LocalToWorldAngles(Angle(-3,0,0)),
				damage = 3000,
				radius = 125,
				speed = 3328,
			})
			if IsValid(projectile) == false then return end
			if not IsValid( self.SNDRkt ) then return end
			self.SNDRkt:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
	
			local fS2 = {
				Vector(45,-98.55,36.5),
				Vector(45,-122.3,36.5),
			}
			self.NumSec2 = self.NumSec2 and self.NumSec2 + 1 or 1
			if self.NumSec2 > 2 then self.NumSec2 = 1 end
			local Pos2 = self:LocalToWorld(fS2[self.NumSec2]+Vector(0,math.Rand(-4,4),math.Rand(-4,4)))
			MarnalWS.Muzzle(self:LocalToWorld(fS2[self.NumSec2]),self:GetAngles(),self)

			local projectile = MarnalWS.Launch(self, ent, {
				kind = "rocket",
				pos = Pos2,
				ang = self:LocalToWorldAngles(Angle(-3,0,0)),
				damage = 3000,
				radius = 125,
				speed = 3328,
			})
			if IsValid(projectile) == false then return end
			if not IsValid( self.SNDRkt ) then return end
			self.SNDRkt:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
	
			ent:TakeAmmo( 2 )	
		end
		s13.HudPaint = function( ent, X, Y, ply )
			if self:GetEngineActive() then
				local color_red = colImpact
				local TargetPos = MarnalWS.RocketImpact(self, 3500, -3):ToScreen()
				surface.DrawCircle( TargetPos.x, TargetPos.y, 1.5 , color_red )
				surface.SetDrawColor(0,255,0,255)

				surface.DrawLine( TargetPos.x-4, TargetPos.y-4,TargetPos.x-13, TargetPos.y-13 )
				surface.DrawLine( TargetPos.x+3, TargetPos.y-4,TargetPos.x+12, TargetPos.y-13 )
				surface.DrawLine( TargetPos.x+3, TargetPos.y+3,TargetPos.x+12, TargetPos.y+12 )
				surface.DrawLine( TargetPos.x-4, TargetPos.y+3,TargetPos.x-13, TargetPos.y+12 )
			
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
			
				local Pings = MarnalWS.RadarPings(self, radar.radius, "ground")
			
				local count = table.Count(Pings)
				if ( count > 0 ) then
					for k,v in ipairs(Pings) do
						radar.ping_colour = colRadarPing
			
						local cx = radar.x+radar.scale/2
						local cy = radar.y+radar.scale/2
						local vdiff = v:GetPos()-self:GetPos()
				
						local ID = self:LookupAttachment( "view" )
						local Attachment = self:GetAttachment( ID )
						local px = (vdiff.x/radar.radius)
						local py = (vdiff.y/radar.radius)
						local z = math.sqrt( px*px + py*py )
						local phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
						px = math.cos(phi)*z
						py = math.sin(phi)*z
						
						draw.RoundedBox( 8, cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 4, 4, radar.ping_colour )
			
						if IsValid(self:GetClosestEnt()) then
							if v == self:GetClosestEnt() then
								local cx = radar.x+radar.scale/2
								local cy = radar.y+radar.scale/2
								local vdiff = v:GetPos()-self:GetPos()
	
								px = (vdiff.x/radar.radius)
								py = (vdiff.y/radar.radius)
								z = math.sqrt( px*px + py*py )
								phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
								px = math.cos(phi)*z
								py = math.sin(phi)*z		
								if self:GetIsLocked() then
									surface.SetDrawColor( 255, 0, 0, 255 )	
								else
									surface.SetDrawColor( 255, 255, 255, 255 )	
								end
								surface.DrawCircle( cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 5 )
							end
						end
					end
				end
			end
		end
		self:AddWeapon( s13 )

		local upk23 = {}
		upk23.Icon = Material("lvs/weapons/hmg.png")
		upk23.Ammo = 500
		upk23.Delay = 0.01
		upk23.HeatRateUp = 0
		upk23.HeatRateDown = 0
		upk23.Attack = function( ent )
	
			local fS = {
				Vector(71.85,-79.7,51.45),
				Vector(71.1,-82.1,51.45),
			}
			self.NumSec = self.NumSec and self.NumSec + 1 or 1
			if self.NumSec > 2 then self.NumSec = 1 end
			local Pos = self:LocalToWorld(fS[self.NumSec])
			MarnalWS.Muzzle(Pos,self:GetAngles(),nil)
			util.ScreenShake( Pos, 1, 10, 1, 350, true, nil )

			local bullet = {}
			bullet.Src = Pos
			bullet.Dir = self:GetForward()
			bullet.Spread 	= Vector(0.015,0.015,0.015)
			bullet.EnableBallistics = true
			bullet.TracerName = "lvs_tracer_yellow"
			bullet.Force	= 500
			bullet.HullSize 	= 23
			bullet.Damage	= 85
			bullet.SplashDamage = 25
			bullet.SplashDamageRadius = 70
			bullet.Velocity = 31666
			bullet.Attacker 	= ent:GetDriver()
			MarnalHeliGun.Fire(ent, bullet, self)
	
	
			local fS2 = {
				Vector(71.85,79.7,51.45),
				Vector(71.1,82.1,51.45),
			}
			self.NumSec2 = self.NumSec2 and self.NumSec2 + 1 or 1
			if self.NumSec2 > 2 then self.NumSec2 = 1 end
			local Pos2 = self:LocalToWorld(fS2[self.NumSec2])
			MarnalWS.Muzzle(Pos2,self:GetAngles(),nil)
			util.ScreenShake( Pos2, 1, 10, 1, 350, true, nil )

			local bullet = {}
			bullet.Src = Pos2
			bullet.Dir = self:GetForward()
			bullet.Spread 	= Vector(0.015,0.015,0.015)
			bullet.EnableBallistics = true
			bullet.TracerName = "lvs_tracer_yellow"
			bullet.Force	= 500
			bullet.HullSize 	= 23
			bullet.Damage	= 85
			bullet.SplashDamage = 25
			bullet.SplashDamageRadius = 70
			bullet.Velocity = 31666
			bullet.Attacker 	= ent:GetDriver()
			MarnalHeliGun.Fire(ent, bullet, self)
	
			ent:TakeAmmo( 2 )	
		end
		upk23.StartAttack = function( ent )
			local base = ent:GetVehicle()
			if not IsValid( base ) or not IsValid( base.SNDUpk ) then return end
			base.SNDUpk:Play()
		end
		upk23.FinishAttack = function( ent )
			local base = ent:GetVehicle()
			if not IsValid( base ) or not IsValid( base.SNDUpk ) then return end
			base.SNDUpk:Stop()
	
			if not IsValid( base.SNDUpkStop ) then return end
			base.SNDUpkStop:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
		end
		upk23.HudPaint = function( ent, X, Y, ply )
			if self:GetEngineActive() then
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
			
				local Pings = MarnalWS.RadarPings(self, radar.radius, "ground")
			
				local count = table.Count(Pings)
				if ( count > 0 ) then
					for k,v in ipairs(Pings) do
						radar.ping_colour = colRadarPing
			
						local cx = radar.x+radar.scale/2
						local cy = radar.y+radar.scale/2
						local vdiff = v:GetPos()-self:GetPos()
				
						local ID = self:LookupAttachment( "view" )
						local Attachment = self:GetAttachment( ID )
						local px = (vdiff.x/radar.radius)
						local py = (vdiff.y/radar.radius)
						local z = math.sqrt( px*px + py*py )
						local phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
						px = math.cos(phi)*z
						py = math.sin(phi)*z
						
						draw.RoundedBox( 8, cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 4, 4, radar.ping_colour )
			
						if IsValid(self:GetClosestEnt()) then
							if v == self:GetClosestEnt() then
								local cx = radar.x+radar.scale/2
								local cy = radar.y+radar.scale/2
								local vdiff = v:GetPos()-self:GetPos()
	
								px = (vdiff.x/radar.radius)
								py = (vdiff.y/radar.radius)
								z = math.sqrt( px*px + py*py )
								phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
								px = math.cos(phi)*z
								py = math.sin(phi)*z		
								if self:GetIsLocked() then
									surface.SetDrawColor( 255, 0, 0, 255 )	
								else
									surface.SetDrawColor( 255, 255, 255, 255 )	
								end
								surface.DrawCircle( cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 5 )
							end
						end
					end
				end
			end
		end
		MarnalHeliGun.Configure(upk23, self, {camera = "view"})
		self:AddWeapon( upk23 )
	elseif loadout == 5 then
		local s8 = {}
		s8.Icon = Material("lvs/weapons/missile.png")
		s8.Ammo = 40
		s8.Delay = 0.15
		s8.HeatRateUp = 0
		s8.HeatRateDown = 0
		s8.Attack = function( ent )

			local Pos = self:LocalToWorld(Vector(58,80.9,45)+Vector(0,math.Rand(-7,7),math.Rand(-7,7)))
			MarnalWS.Muzzle(self:LocalToWorld(Vector(58,80.9,45)),self:GetAngles(),self)

			local projectile = MarnalWS.Launch(self, ent, {
				kind = "rocket",
				pos = Pos,
				ang = self:GetAngles()+Angle(-3+math.Rand(-1,1),math.Rand(-1,1),math.Rand(-1,1)),
				damage = 300,
				radius = 90,
				speed = 4396,
			})
			if IsValid(projectile) == false then return end
			if not IsValid( self.SNDRkt ) then return end
			self.SNDRkt:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
	
			local Pos2 = self:LocalToWorld(Vector(58,-80.9,45)+Vector(0,math.Rand(-7,7),math.Rand(-7,7)))
			MarnalWS.Muzzle(self:LocalToWorld(Vector(58,-80.9,45)),self:GetAngles(),self)

			local projectile = MarnalWS.Launch(self, ent, {
				kind = "rocket",
				pos = Pos2,
				ang = self:GetAngles()+Angle(-3+math.Rand(-1,1),math.Rand(-1,1),math.Rand(-1,1)),
				damage = 300,
				radius = 90,
				speed = 4396,
			})
			if IsValid(projectile) == false then return end
			if not IsValid( self.SNDRkt ) then return end
			self.SNDRkt:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
	
			ent:TakeAmmo( 2 )	
		end
		s8.HudPaint = function( ent, X, Y, ply )
			if self:GetEngineActive() then
				local color_red = colImpact
				local TargetPos = MarnalWS.RocketImpact(self, 3750, -3):ToScreen()
				surface.DrawCircle( TargetPos.x, TargetPos.y, 1.5 , color_red )
				surface.SetDrawColor(0,255,0,255)

				surface.DrawLine( TargetPos.x-4, TargetPos.y-4,TargetPos.x-13, TargetPos.y-13 )
				surface.DrawLine( TargetPos.x+3, TargetPos.y-4,TargetPos.x+12, TargetPos.y-13 )
				surface.DrawLine( TargetPos.x+3, TargetPos.y+3,TargetPos.x+12, TargetPos.y+12 )
				surface.DrawLine( TargetPos.x-4, TargetPos.y+3,TargetPos.x-13, TargetPos.y+12 )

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
			
				local Pings = MarnalWS.RadarPings(self, radar.radius, "ground")
			
				local count = table.Count(Pings)
				if ( count > 0 ) then
					for k,v in ipairs(Pings) do
						radar.ping_colour = colRadarPing
			
						local cx = radar.x+radar.scale/2
						local cy = radar.y+radar.scale/2
						local vdiff = v:GetPos()-self:GetPos()
				
						local ID = self:LookupAttachment( "view" )
						local Attachment = self:GetAttachment( ID )
						local px = (vdiff.x/radar.radius)
						local py = (vdiff.y/radar.radius)
						local z = math.sqrt( px*px + py*py )
						local phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
						px = math.cos(phi)*z
						py = math.sin(phi)*z
						
						draw.RoundedBox( 8, cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 4, 4, radar.ping_colour )
			
						if IsValid(self:GetClosestEnt()) then
							if v == self:GetClosestEnt() then
								local cx = radar.x+radar.scale/2
								local cy = radar.y+radar.scale/2
								local vdiff = v:GetPos()-self:GetPos()
	
								px = (vdiff.x/radar.radius)
								py = (vdiff.y/radar.radius)
								z = math.sqrt( px*px + py*py )
								phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
								px = math.cos(phi)*z
								py = math.sin(phi)*z		
								if self:GetIsLocked() then
									surface.SetDrawColor( 255, 0, 0, 255 )	
								else
									surface.SetDrawColor( 255, 255, 255, 255 )	
								end
								surface.DrawCircle( cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 5 )
							end
						end
					end
				end
			end
		end
		self:AddWeapon( s8 )

		local igla = {}
		igla.Icon = Material("lvs/weapons/missile.png")
		igla.Ammo = 8
		igla.Delay = 0.5
		igla.HeatRateUp = 0
		igla.HeatRateDown = 0.2
		igla.Attack = function( ent )
			if self:GetIsLocked() and IsValid(self:GetClosestEnt()) then
				self.PosMissile = Vector(51.2,128.2,52.3)
				self.MirrorPrimary = self.MirrorPrimary
				local Mirror = self.MirrorPrimary and -1 or 1
				local Pos = ent:LocalToWorld( self.PosMissile and Vector(self.PosMissile.x,self.PosMissile.y * Mirror,self.PosMissile.z) or Vector(0,0,0) )
	
				MarnalWS.Muzzle(Pos,self:GetAngles(),self)
				if not IsValid( self.SNDMsl ) then return end
				self.SNDMsl:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
					
				local projectile = MarnalWS.Launch(self, ent, {
					kind = "missile",
					pos = Pos,
					ang = self:GetAngles()-Angle(3,0,0),
					damage = 2500,
					radius = 150,
					speed = 3580,
					target = self:GetClosestEnt(),
				})
				if IsValid(projectile) == false then return end
				self:SetIsLocked(false)
				if self.TrackSND then
					self.TrackSND:Stop()
				end
				if self.LockSND then
					self.LockSND:Stop()
				end
	
				MarnalWS.Muzzle(Pos,self:GetAngles(),self)
				ent:SetHeat(1)
				ent:TakeAmmo( 1 )	
			end
		end
		igla.OnThink = function( ent, active )
			if active then
				self:Seeker()
			end
		end
		igla.HudPaint = function( ent, X, Y, ply )
			local startpos = self:GetPos()+self:GetUp()*50+self:GetForward()*150
	
			local tr = util.TraceLine( {
				start = startpos,
				endpos = startpos + self:GetForward() * 500000,
				filter = self:GetCrosshairFilterEnts()
			} )
			local Crosshair = tr.HitPos:ToScreen() 
	
			if self:GetIsLocked() then
				self.LockCol = colLockRed
			else
				self.LockCol = colLockWhite
			end
		
			local Alpha = self.LockCol.a / 255
			local Shadow = Alpha == 1 and colLockShadow or Color( 0, 0, 0, 80 * Alpha )
		
			surface.DrawCircle( Crosshair.x,Crosshair.y, (self:GetSeekerAngle()*16)-1, Shadow )
			surface.DrawCircle( Crosshair.x, Crosshair.y, self:GetSeekerAngle()*16, self.LockCol )
			surface.DrawCircle( Crosshair.x, Crosshair.y, (self:GetSeekerAngle()*16)+1, Shadow )
	
			self:LVSPaintHitMarker( Crosshair )

			if self:GetEngineActive() then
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
			
				local Pings = MarnalWS.RadarPings(self, radar.radius, "ground")
			
				local count = table.Count(Pings)
				if ( count > 0 ) then
					for k,v in ipairs(Pings) do
						radar.ping_colour = colRadarPing
			
						local cx = radar.x+radar.scale/2
						local cy = radar.y+radar.scale/2
						local vdiff = v:GetPos()-self:GetPos()
				
						local ID = self:LookupAttachment( "view" )
						local Attachment = self:GetAttachment( ID )
						local px = (vdiff.x/radar.radius)
						local py = (vdiff.y/radar.radius)
						local z = math.sqrt( px*px + py*py )
						local phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
						px = math.cos(phi)*z
						py = math.sin(phi)*z
						
						draw.RoundedBox( 8, cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 4, 4, radar.ping_colour )
			
						if IsValid(self:GetClosestEnt()) then
							if v == self:GetClosestEnt() then
								local cx = radar.x+radar.scale/2
								local cy = radar.y+radar.scale/2
								local vdiff = v:GetPos()-self:GetPos()
	
								px = (vdiff.x/radar.radius)
								py = (vdiff.y/radar.radius)
								z = math.sqrt( px*px + py*py )
								phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
								px = math.cos(phi)*z
								py = math.sin(phi)*z		
								if self:GetIsLocked() then
									surface.SetDrawColor( 255, 0, 0, 255 )	
								else
									surface.SetDrawColor( 255, 255, 255, 255 )	
								end
								surface.DrawCircle( cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 5 )
							end
						end
					end
				end
			end
		end
		self:AddWeapon( igla )
	elseif loadout == 6 then
		local s13 = {}
		s13.Icon = Material("lvs/weapons/missile.png")
		s13.Ammo = 10
		s13.Delay = 0.5
		s13.HeatRateUp = 0
		s13.HeatRateDown = 0
		s13.Attack = function( ent )

			local Pos = self:LocalToWorld(Vector(58,80.9,45)+Vector(0,math.Rand(-4,4),math.Rand(-4,4)))
			MarnalWS.Muzzle(self:LocalToWorld(Vector(58,80.9,45)),self:GetAngles(),self)

			local projectile = MarnalWS.Launch(self, ent, {
				kind = "rocket",
				pos = Pos,
				ang = self:LocalToWorldAngles(Angle(-3,0,0)),
				damage = 3000,
				radius = 125,
				speed = 3328,
			})
			if IsValid(projectile) == false then return end
			if not IsValid( self.SNDRkt ) then return end
			self.SNDRkt:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
	
			local Pos2 = self:LocalToWorld(Vector(58,-80.9,45)+Vector(0,math.Rand(-4,4),math.Rand(-4,4)))
			MarnalWS.Muzzle(self:LocalToWorld(Vector(58,-80.9,45)),self:GetAngles(),self)

			local projectile = MarnalWS.Launch(self, ent, {
				kind = "rocket",
				pos = Pos2,
				ang = self:LocalToWorldAngles(Angle(-3,0,0)),
				damage = 3000,
				radius = 125,
				speed = 3328,
			})
			if IsValid(projectile) == false then return end
			if not IsValid( self.SNDRkt ) then return end
			self.SNDRkt:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
	
			ent:TakeAmmo( 2 )	
		end
		s13.HudPaint = function( ent, X, Y, ply )
			if self:GetEngineActive() then
				local color_red = colImpact
				local TargetPos = MarnalWS.RocketImpact(self, 3500, -3):ToScreen()
				surface.DrawCircle( TargetPos.x, TargetPos.y, 1.5 , color_red )
				surface.SetDrawColor(0,255,0,255)

				surface.DrawLine( TargetPos.x-4, TargetPos.y-4,TargetPos.x-13, TargetPos.y-13 )
				surface.DrawLine( TargetPos.x+3, TargetPos.y-4,TargetPos.x+12, TargetPos.y-13 )
				surface.DrawLine( TargetPos.x+3, TargetPos.y+3,TargetPos.x+12, TargetPos.y+12 )
				surface.DrawLine( TargetPos.x-4, TargetPos.y+3,TargetPos.x-13, TargetPos.y+12 )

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
			
				local Pings = MarnalWS.RadarPings(self, radar.radius, "ground")
			
				local count = table.Count(Pings)
				if ( count > 0 ) then
					for k,v in ipairs(Pings) do
						radar.ping_colour = colRadarPing
			
						local cx = radar.x+radar.scale/2
						local cy = radar.y+radar.scale/2
						local vdiff = v:GetPos()-self:GetPos()
				
						local ID = self:LookupAttachment( "view" )
						local Attachment = self:GetAttachment( ID )
						local px = (vdiff.x/radar.radius)
						local py = (vdiff.y/radar.radius)
						local z = math.sqrt( px*px + py*py )
						local phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
						px = math.cos(phi)*z
						py = math.sin(phi)*z
						
						draw.RoundedBox( 8, cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 4, 4, radar.ping_colour )
			
						if IsValid(self:GetClosestEnt()) then
							if v == self:GetClosestEnt() then
								local cx = radar.x+radar.scale/2
								local cy = radar.y+radar.scale/2
								local vdiff = v:GetPos()-self:GetPos()
	
								px = (vdiff.x/radar.radius)
								py = (vdiff.y/radar.radius)
								z = math.sqrt( px*px + py*py )
								phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
								px = math.cos(phi)*z
								py = math.sin(phi)*z		
								if self:GetIsLocked() then
									surface.SetDrawColor( 255, 0, 0, 255 )	
								else
									surface.SetDrawColor( 255, 255, 255, 255 )	
								end
								surface.DrawCircle( cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 5 )
							end
						end
					end
				end
			end
		end
		self:AddWeapon( s13 )

		local igla = {}
		igla.Icon = Material("lvs/weapons/missile.png")
		igla.Ammo = 8
		igla.Delay = 0.5
		igla.HeatRateUp = 0
		igla.HeatRateDown = 0.2
		igla.Attack = function( ent )
			if self:GetIsLocked() and IsValid(self:GetClosestEnt()) then
				self.PosMissile = Vector(51.2,128.2,52.3)
				self.MirrorPrimary = self.MirrorPrimary
				local Mirror = self.MirrorPrimary and -1 or 1
				local Pos = ent:LocalToWorld( self.PosMissile and Vector(self.PosMissile.x,self.PosMissile.y * Mirror,self.PosMissile.z) or Vector(0,0,0) )
	
				MarnalWS.Muzzle(Pos,self:GetAngles(),self)
				if not IsValid( self.SNDMsl ) then return end
				self.SNDMsl:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
					
				local projectile = MarnalWS.Launch(self, ent, {
					kind = "missile",
					pos = Pos,
					ang = self:GetAngles()-Angle(3,0,0),
					damage = 2500,
					radius = 150,
					speed = 3580,
					target = self:GetClosestEnt(),
				})
				if IsValid(projectile) == false then return end
				self:SetIsLocked(false)
				if self.TrackSND then
					self.TrackSND:Stop()
				end
				if self.LockSND then
					self.LockSND:Stop()
				end
	
				MarnalWS.Muzzle(Pos,self:GetAngles(),self)
				ent:SetHeat(1)
				ent:TakeAmmo( 1 )	
			end
		end
		igla.OnThink = function( ent, active )
			if active then
				self:Seeker()
			end
		end
		igla.HudPaint = function( ent, X, Y, ply )
			local startpos = self:GetPos()+self:GetUp()*50+self:GetForward()*150
	
			local tr = util.TraceLine( {
				start = startpos,
				endpos = startpos + self:GetForward() * 500000,
				filter = self:GetCrosshairFilterEnts()
			} )
			local Crosshair = tr.HitPos:ToScreen() 
	
			if self:GetIsLocked() then
				self.LockCol = colLockRed
			else
				self.LockCol = colLockWhite
			end
		
			local Alpha = self.LockCol.a / 255
			local Shadow = Alpha == 1 and colLockShadow or Color( 0, 0, 0, 80 * Alpha )
		
			surface.DrawCircle( Crosshair.x,Crosshair.y, (self:GetSeekerAngle()*16)-1, Shadow )
			surface.DrawCircle( Crosshair.x, Crosshair.y, self:GetSeekerAngle()*16, self.LockCol )
			surface.DrawCircle( Crosshair.x, Crosshair.y, (self:GetSeekerAngle()*16)+1, Shadow )
	
			self:LVSPaintHitMarker( Crosshair )

			if self:GetEngineActive() then			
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
			
				local Pings = MarnalWS.RadarPings(self, radar.radius, "ground")
			
				local count = table.Count(Pings)
				if ( count > 0 ) then
					for k,v in ipairs(Pings) do
						radar.ping_colour = colRadarPing
			
						local cx = radar.x+radar.scale/2
						local cy = radar.y+radar.scale/2
						local vdiff = v:GetPos()-self:GetPos()
				
						local ID = self:LookupAttachment( "view" )
						local Attachment = self:GetAttachment( ID )
						local px = (vdiff.x/radar.radius)
						local py = (vdiff.y/radar.radius)
						local z = math.sqrt( px*px + py*py )
						local phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
						px = math.cos(phi)*z
						py = math.sin(phi)*z
						
						draw.RoundedBox( 8, cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 4, 4, radar.ping_colour )
			
						if IsValid(self:GetClosestEnt()) then
							if v == self:GetClosestEnt() then
								local cx = radar.x+radar.scale/2
								local cy = radar.y+radar.scale/2
								local vdiff = v:GetPos()-self:GetPos()
	
								px = (vdiff.x/radar.radius)
								py = (vdiff.y/radar.radius)
								z = math.sqrt( px*px + py*py )
								phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
								px = math.cos(phi)*z
								py = math.sin(phi)*z		
								if self:GetIsLocked() then
									surface.SetDrawColor( 255, 0, 0, 255 )	
								else
									surface.SetDrawColor( 255, 255, 255, 255 )	
								end
								surface.DrawCircle( cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 5 )
							end
						end
					end
				end
			end
		end
		self:AddWeapon( igla )
	elseif loadout == 7 then
		local upk23 = {}
		upk23.Icon = Material("lvs/weapons/hmg.png")
		upk23.Ammo = 500
		upk23.Delay = 0.01
		upk23.HeatRateUp = 0
		upk23.HeatRateDown = 0
		upk23.Attack = function( ent )
	
			local fS = {
				Vector(71.85,-79.7,51.45),
				Vector(71.1,-82.1,51.45),
			}
			self.NumSec = self.NumSec and self.NumSec + 1 or 1
			if self.NumSec > 2 then self.NumSec = 1 end
			local Pos = self:LocalToWorld(fS[self.NumSec])
			MarnalWS.Muzzle(Pos,self:GetAngles(),nil)
			util.ScreenShake( Pos, 1, 10, 1, 350, true, nil )

			local bullet = {}
			bullet.Src = Pos
			bullet.Dir = self:GetForward()
			bullet.Spread 	= Vector(0.015,0.015,0.015)
			bullet.EnableBallistics = true
			bullet.TracerName = "lvs_tracer_yellow"
			bullet.Force	= 500
			bullet.HullSize 	= 23
			bullet.Damage	= 85
			bullet.SplashDamage = 25
			bullet.SplashDamageRadius = 70
			bullet.Velocity = 31666
			bullet.Attacker 	= ent:GetDriver()
			MarnalHeliGun.Fire(ent, bullet, self)
	
	
			local fS2 = {
				Vector(71.85,79.7,51.45),
				Vector(71.1,82.1,51.45),
			}
			self.NumSec2 = self.NumSec2 and self.NumSec2 + 1 or 1
			if self.NumSec2 > 2 then self.NumSec2 = 1 end
			local Pos2 = self:LocalToWorld(fS2[self.NumSec2])
			MarnalWS.Muzzle(Pos2,self:GetAngles(),nil)
			util.ScreenShake( Pos2, 1, 10, 1, 350, true, nil )

			local bullet = {}
			bullet.Src = Pos2
			bullet.Dir = self:GetForward()
			bullet.Spread 	= Vector(0.015,0.015,0.015)
			bullet.EnableBallistics = true
			bullet.TracerName = "lvs_tracer_yellow"
			bullet.Force	= 500
			bullet.HullSize 	= 23
			bullet.Damage	= 85
			bullet.SplashDamage = 25
			bullet.SplashDamageRadius = 70
			bullet.Velocity = 31666
			bullet.Attacker 	= ent:GetDriver()
			MarnalHeliGun.Fire(ent, bullet, self)
	
			ent:TakeAmmo( 2 )	
		end
		upk23.StartAttack = function( ent )
			local base = ent:GetVehicle()
			if not IsValid( base ) or not IsValid( base.SNDUpk ) then return end
			base.SNDUpk:Play()
		end
		upk23.FinishAttack = function( ent )
			local base = ent:GetVehicle()
			if not IsValid( base ) or not IsValid( base.SNDUpk ) then return end
			base.SNDUpk:Stop()
	
			if not IsValid( base.SNDUpkStop ) then return end
			base.SNDUpkStop:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
		end
		upk23.HudPaint = function( ent, X, Y, ply )
			if self:GetEngineActive() then			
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
			
				local Pings = MarnalWS.RadarPings(self, radar.radius, "ground")
			
				local count = table.Count(Pings)
				if ( count > 0 ) then
					for k,v in ipairs(Pings) do
						radar.ping_colour = colRadarPing
			
						local cx = radar.x+radar.scale/2
						local cy = radar.y+radar.scale/2
						local vdiff = v:GetPos()-self:GetPos()
				
						local ID = self:LookupAttachment( "view" )
						local Attachment = self:GetAttachment( ID )
						local px = (vdiff.x/radar.radius)
						local py = (vdiff.y/radar.radius)
						local z = math.sqrt( px*px + py*py )
						local phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
						px = math.cos(phi)*z
						py = math.sin(phi)*z
						
						draw.RoundedBox( 8, cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 4, 4, radar.ping_colour )
			
						if IsValid(self:GetClosestEnt()) then
							if v == self:GetClosestEnt() then
								local cx = radar.x+radar.scale/2
								local cy = radar.y+radar.scale/2
								local vdiff = v:GetPos()-self:GetPos()
	
								px = (vdiff.x/radar.radius)
								py = (vdiff.y/radar.radius)
								z = math.sqrt( px*px + py*py )
								phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
								px = math.cos(phi)*z
								py = math.sin(phi)*z		
								if self:GetIsLocked() then
									surface.SetDrawColor( 255, 0, 0, 255 )	
								else
									surface.SetDrawColor( 255, 255, 255, 255 )	
								end
								surface.DrawCircle( cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 5 )
							end
						end
					end
				end
			end
		end
		MarnalHeliGun.Configure(upk23, self, {camera = "view"})
		self:AddWeapon( upk23 )

		local igla = {}
		igla.Icon = Material("lvs/weapons/missile.png")
		igla.Ammo = 8
		igla.Delay = 0.5
		igla.HeatRateUp = 0
		igla.HeatRateDown = 0.2
		igla.Attack = function( ent )
			if self:GetIsLocked() and IsValid(self:GetClosestEnt()) then
				self.PosMissile = Vector(51.2,128.2,52.3)
				self.MirrorPrimary = self.MirrorPrimary
				local Mirror = self.MirrorPrimary and -1 or 1
				local Pos = ent:LocalToWorld( self.PosMissile and Vector(self.PosMissile.x,self.PosMissile.y * Mirror,self.PosMissile.z) or Vector(0,0,0) )
	
				MarnalWS.Muzzle(Pos,self:GetAngles(),self)
				if not IsValid( self.SNDMsl ) then return end
				self.SNDMsl:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
					
				local projectile = MarnalWS.Launch(self, ent, {
					kind = "missile",
					pos = Pos,
					ang = self:GetAngles()-Angle(3,0,0),
					damage = 2500,
					radius = 150,
					speed = 3580,
					target = self:GetClosestEnt(),
				})
				if IsValid(projectile) == false then return end
				self:SetIsLocked(false)
				if self.TrackSND then
					self.TrackSND:Stop()
				end
				if self.LockSND then
					self.LockSND:Stop()
				end
	
				MarnalWS.Muzzle(Pos,self:GetAngles(),self)
				ent:SetHeat(1)
				ent:TakeAmmo( 1 )	
			end
		end
		igla.OnThink = function( ent, active )
			if active then
				self:Seeker()
			end
		end
		igla.HudPaint = function( ent, X, Y, ply )
			local startpos = self:GetPos()+self:GetUp()*50+self:GetForward()*150
	
			local tr = util.TraceLine( {
				start = startpos,
				endpos = startpos + self:GetForward() * 500000,
				filter = self:GetCrosshairFilterEnts()
			} )
			local Crosshair = tr.HitPos:ToScreen() 
	
			if self:GetIsLocked() then
				self.LockCol = colLockRed
			else
				self.LockCol = colLockWhite
			end
		
			local Alpha = self.LockCol.a / 255
			local Shadow = Alpha == 1 and colLockShadow or Color( 0, 0, 0, 80 * Alpha )
		
			surface.DrawCircle( Crosshair.x,Crosshair.y, (self:GetSeekerAngle()*16)-1, Shadow )
			surface.DrawCircle( Crosshair.x, Crosshair.y, self:GetSeekerAngle()*16, self.LockCol )
			surface.DrawCircle( Crosshair.x, Crosshair.y, (self:GetSeekerAngle()*16)+1, Shadow )
	
			self:LVSPaintHitMarker( Crosshair )

			if self:GetEngineActive() then			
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
			
				local Pings = MarnalWS.RadarPings(self, radar.radius, "ground")
			
				local count = table.Count(Pings)
				if ( count > 0 ) then
					for k,v in ipairs(Pings) do
						radar.ping_colour = colRadarPing
			
						local cx = radar.x+radar.scale/2
						local cy = radar.y+radar.scale/2
						local vdiff = v:GetPos()-self:GetPos()
				
						local ID = self:LookupAttachment( "view" )
						local Attachment = self:GetAttachment( ID )
						local px = (vdiff.x/radar.radius)
						local py = (vdiff.y/radar.radius)
						local z = math.sqrt( px*px + py*py )
						local phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
						px = math.cos(phi)*z
						py = math.sin(phi)*z
						
						draw.RoundedBox( 8, cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 4, 4, radar.ping_colour )
			
						if IsValid(self:GetClosestEnt()) then
							if v == self:GetClosestEnt() then
								local cx = radar.x+radar.scale/2
								local cy = radar.y+radar.scale/2
								local vdiff = v:GetPos()-self:GetPos()
	
								px = (vdiff.x/radar.radius)
								py = (vdiff.y/radar.radius)
								z = math.sqrt( px*px + py*py )
								phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
								px = math.cos(phi)*z
								py = math.sin(phi)*z		
								if self:GetIsLocked() then
									surface.SetDrawColor( 255, 0, 0, 255 )	
								else
									surface.SetDrawColor( 255, 255, 255, 255 )	
								end
								surface.DrawCircle( cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 5 )
							end
						end
					end
				end
			end
		end
		self:AddWeapon( igla )
	end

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
	flir.OnThink = function( ent, active )
		if not active then return end
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
		Angles:Normalize()

		local Pitch = math.Clamp( math.ApproachAngle( MarnalHeliGun.PoseDegrees(base, "pitch"), -Angles.p, 150*FrameTime() ), -90, 15 )
		local Yaw = math.ApproachAngle( MarnalHeliGun.PoseDegrees(base, "yaw"), Angles.y, 150*FrameTime())

		if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
		MarnalHeliGun.SetPose(base, "yaw", Yaw )
		MarnalHeliGun.SetPose(base, "pitch", Pitch )
	end
	flir.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "view" )
		local Attachment = base:GetAttachment( ID )
		if not Attachment then MarnalWS.StopXRay() return end

		local tr = util.TraceLine( {
			start = Attachment.Pos,
			endpos = Attachment.Pos + Attachment.Ang:Forward() * 500000,
			filter = base:GetCrosshairFilterEnts()
		} )

		local Crosshair = tr.HitPos:ToScreen() 
		base:PaintCrosshairSquare( Crosshair, colCrosshair )
		base:PaintCrosshairCenter( Crosshair, colCrosshair )
		base:LVSPaintHitMarker( Crosshair )

		if not ent:GetDriverSeat():GetThirdPersonMode() then
			if ply:lvsKeyDown("ZOOM") then
				local zoom_mat = MarnalWS.Material( "marnal/vehicules/sights/10dbb092/m_camera" )
				local X = ScrW() * 0.5
				local Y = ScrH() * 0.5
				surface.SetDrawColor( 255, 255, 255, 255 )
				surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
				surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH(), 0 )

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
				surface.SetTextPos( (ScrW()*0.465), (ScrH()/1.85) )
				surface.SetFont("sw_hud")
				surface.DrawText( "Дистанция: "..range )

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

		if self:GetEngineActive() then		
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
		
			local Pings = MarnalWS.RadarPings(self, radar.radius, "ground")
		
			local count = table.Count(Pings)
			if ( count > 0 ) then
				for k,v in ipairs(Pings) do
					radar.ping_colour = colRadarPing
		
					local cx = radar.x+radar.scale/2
					local cy = radar.y+radar.scale/2
					local vdiff = v:GetPos()-self:GetPos()
			
					local ID = self:LookupAttachment( "view" )
					local Attachment = self:GetAttachment( ID )
					local px = (vdiff.x/radar.radius)
					local py = (vdiff.y/radar.radius)
					local z = math.sqrt( px*px + py*py )
					local phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
					px = math.cos(phi)*z
					py = math.sin(phi)*z
					
					draw.RoundedBox( 8, cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 4, 4, radar.ping_colour )
		
					if IsValid(self:GetClosestEnt()) then
						if v == self:GetClosestEnt() then
							local cx = radar.x+radar.scale/2
							local cy = radar.y+radar.scale/2
							local vdiff = v:GetPos()-self:GetPos()

							px = (vdiff.x/radar.radius)
							py = (vdiff.y/radar.radius)
							z = math.sqrt( px*px + py*py )
							phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
							px = math.cos(phi)*z
							py = math.sin(phi)*z		
							if self:GetIsLocked() then
								surface.SetDrawColor( 255, 0, 0, 255 )	
							else
								surface.SetDrawColor( 255, 255, 255, 255 )	
							end
							surface.DrawCircle( cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 5 )
						end
					end
				end
			end
		end
	end
	flir.CalcView = function( ent, ply, pos, angles, fov, pod )
		if not pod:GetThirdPersonMode() then
		   if ply:lvsKeyDown("ZOOM") then
				local zIn = ply:KeyDown( IN_FORWARD ) and 1 or 0
				local zOut = ply:KeyDown( IN_BACK ) and 1 or 0
				self.curZoom = self.curZoom and math.Clamp(self.curZoom + (zOut - zIn) * FrameTime() * 150,10,90) or 0

				local ID = self:LookupAttachment( "view" )
				local Attachment = self:GetAttachment( ID )
				if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
				local view = {}
				view.origin = Attachment.Pos
				view.angles = Attachment.Ang
				view.fov = self.curZoom
				view.drawviewer = true
				return view	
			else
				return self:LVSCalcView( ply, pos, ply:EyeAngles(), newfov, pod )
			end
		else
			return self:LVSCalcView( ply, pos, ply:EyeAngles(), newfov, pod )
		end
	end
	self:AddWeapon( flir, 2 )

	if loadout >= 5 then
		local atgm = {}
		atgm.Icon = Material("lvs/weapons/missile.png")
		atgm.Ammo = 8
		atgm.Delay = 0.25
		atgm.HeatRateUp = 0
		atgm.HeatRateDown = 0
		atgm.UseableByAI = false
		atgm.Attack = function( ent )
			if IsValid(self:GetNWEntity("Missile")) then return end
			local ammo = ent:GetAmmo()
			if not IsValid( self.SNDMsl ) then return end
			self.SNDMsl:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
	
			local fS = {
				Vector(55,112.3,52.8),
				Vector(55,-112.3,52.8),
			}
			self.NumSec = self.NumSec and self.NumSec + 1 or 1
			if self.NumSec > 2 then self.NumSec = 1 end
			local Pos = self:LocalToWorld(fS[self.NumSec])
			MarnalWS.Muzzle(self:LocalToWorld(fS[self.NumSec]),self:GetAngles(),self)
	
			local ID = self:LookupAttachment( "view" )
			local Attachment = self:GetAttachment( ID )
			local Driver = ent:GetDriver()
			local TargetDir = Attachment.Ang:Forward()
			local tr = util.TraceLine( {
				start = Attachment.Pos,
				endpos = (Attachment.Pos + TargetDir  * 999999),
				filter = ent
			} )
	
			local mis = MarnalWS.Launch(self, ent, {
				kind = "missile",
				pos = Pos,
				ang = self:GetAngles(),
				damage = 300,
				radius = 70,
				speed = 3454,
				target = tr.Entity,
				beam = "view",
			})
			if IsValid(mis) == false then return end
			ent:TakeAmmo( 1 )
		end
		atgm.OnThink = function( ent, active )
			if not active then return end
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
			Angles:Normalize()
	
			local Pitch = math.Clamp( math.ApproachAngle( MarnalHeliGun.PoseDegrees(base, "pitch"), -Angles.p, 150*FrameTime() ), -90, 15 )
			local Yaw = math.ApproachAngle( MarnalHeliGun.PoseDegrees(base, "yaw"), Angles.y, 150*FrameTime())
	
			if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
			MarnalHeliGun.SetPose(base, "yaw", Yaw )
			MarnalHeliGun.SetPose(base, "pitch", Pitch )
		end
		atgm.HudPaint = function( ent, X, Y, ply )
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			local ID = base:LookupAttachment( "view" )
			local Attachment = base:GetAttachment( ID )
			if not Attachment then MarnalWS.StopXRay() return end
	
			local tr = util.TraceLine( {
				start = Attachment.Pos,
				endpos = Attachment.Pos + Attachment.Ang:Forward() * 500000,
				filter = base:GetCrosshairFilterEnts()
			} )
	
			local Crosshair = tr.HitPos:ToScreen() 
			base:PaintCrosshairSquare( Crosshair, colCrosshair )
			base:PaintCrosshairCenter( Crosshair, colCrosshair )
			base:LVSPaintHitMarker( Crosshair )
	
			if not ent:GetDriverSeat():GetThirdPersonMode() then
				if ply:lvsKeyDown("ZOOM") then
					local zoom_mat = MarnalWS.Material( "marnal/vehicules/sights/10dbb092/m_camera" )
					local X = ScrW() * 0.5
					local Y = ScrH() * 0.5
					surface.SetDrawColor( 255, 255, 255, 255 )
					surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH(), 0 )
	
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
					surface.SetTextPos( (ScrW()*0.465), (ScrH()/1.85) )
					surface.SetFont("sw_hud")
					surface.DrawText( "Дистанция: "..range )
	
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

			if self:GetEngineActive() then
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
			
				local Pings = MarnalWS.RadarPings(self, radar.radius, "ground")
			
				local count = table.Count(Pings)
				if ( count > 0 ) then
					for k,v in ipairs(Pings) do
						radar.ping_colour = colRadarPing
			
						local cx = radar.x+radar.scale/2
						local cy = radar.y+radar.scale/2
						local vdiff = v:GetPos()-self:GetPos()
				
						local ID = self:LookupAttachment( "view" )
						local Attachment = self:GetAttachment( ID )
						local px = (vdiff.x/radar.radius)
						local py = (vdiff.y/radar.radius)
						local z = math.sqrt( px*px + py*py )
						local phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
						px = math.cos(phi)*z
						py = math.sin(phi)*z
						
						draw.RoundedBox( 8, cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 4, 4, radar.ping_colour )
			
						if IsValid(self:GetClosestEnt()) then
							if v == self:GetClosestEnt() then
								local cx = radar.x+radar.scale/2
								local cy = radar.y+radar.scale/2
								local vdiff = v:GetPos()-self:GetPos()
	
								px = (vdiff.x/radar.radius)
								py = (vdiff.y/radar.radius)
								z = math.sqrt( px*px + py*py )
								phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
								px = math.cos(phi)*z
								py = math.sin(phi)*z		
								if self:GetIsLocked() then
									surface.SetDrawColor( 255, 0, 0, 255 )	
								else
									surface.SetDrawColor( 255, 255, 255, 255 )	
								end
								surface.DrawCircle( cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 5 )
							end
						end
					end
				end
			end
		end
		atgm.CalcView = function( ent, ply, pos, angles, fov, pod )
			if not pod:GetThirdPersonMode() then
			   if ply:lvsKeyDown("ZOOM") then
					local zIn = ply:KeyDown( IN_FORWARD ) and 1 or 0
					local zOut = ply:KeyDown( IN_BACK ) and 1 or 0
					self.curZoom = self.curZoom and math.Clamp(self.curZoom + (zOut - zIn) * FrameTime() * 150,10,90) or 0
	
					local ID = self:LookupAttachment( "view" )
					local Attachment = self:GetAttachment( ID )
					if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
					local view = {}
					view.origin = Attachment.Pos
					view.angles = Attachment.Ang
					view.fov = self.curZoom
					view.drawviewer = true
					return view	
				else
					return self:LVSCalcView( ply, pos, ply:EyeAngles(), newfov, pod )
				end
			else
				return self:LVSCalcView( ply, pos, ply:EyeAngles(), newfov, pod )
			end
		end
		self:AddWeapon( atgm, 2 )
	end

	local lamp = {}
	lamp.Icon = Material("lvs/weapons/light.png")
	lamp.Ammo = -1
	lamp.Delay = 0
	lamp.HeatRateUp = 0
	lamp.HeatRateDown = 0
	lamp.UseableByAI = false
	lamp.StartAttack = function( ent )
		if self:GetLamp() then
			self:SetLamp(false)
			self:EmitSound("sw/misc/switch_off.mp3")
		else
			self:SetLamp(true)
			self:EmitSound("sw/misc/switch_on.mp3")
		end
	end
	lamp.OnThink = function( ent, active )
		if not active then return end
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
		Angles:Normalize()

		local Pitch = math.Clamp( math.ApproachAngle( MarnalHeliGun.PoseDegrees(base, "pitch"), -Angles.p, 150*FrameTime() ), -90, 15 )
		local Yaw = math.ApproachAngle( MarnalHeliGun.PoseDegrees(base, "yaw"), Angles.y, 150*FrameTime())

		if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
		MarnalHeliGun.SetPose(base, "yaw", Yaw )
		MarnalHeliGun.SetPose(base, "pitch", Pitch )
	end
	lamp.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "view" )
		local Attachment = base:GetAttachment( ID )
		if not Attachment then MarnalWS.StopXRay() return end

		local tr = util.TraceLine( {
			start = Attachment.Pos,
			endpos = Attachment.Pos + Attachment.Ang:Forward() * 500000,
			filter = base:GetCrosshairFilterEnts()
		} )

		local Crosshair = tr.HitPos:ToScreen() 
		base:PaintCrosshairSquare( Crosshair, colCrosshair )
		base:PaintCrosshairCenter( Crosshair, colCrosshair )
		base:LVSPaintHitMarker( Crosshair )

		if not ent:GetDriverSeat():GetThirdPersonMode() then
			if ply:lvsKeyDown("ZOOM") then
				local zoom_mat = MarnalWS.Material( "marnal/vehicules/sights/10dbb092/m_camera" )
				local X = ScrW() * 0.5
				local Y = ScrH() * 0.5
				surface.SetDrawColor( 255, 255, 255, 255 )
				surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
				surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH(), 0 )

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
				surface.SetTextPos( (ScrW()*0.465), (ScrH()/1.85) )
				surface.SetFont("sw_hud")
				surface.DrawText( "Дистанция: "..range )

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

		if self:GetEngineActive() then		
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
		
			local Pings = MarnalWS.RadarPings(self, radar.radius, "ground")
		
			local count = table.Count(Pings)
			if ( count > 0 ) then
				for k,v in ipairs(Pings) do
					radar.ping_colour = colRadarPing
		
					local cx = radar.x+radar.scale/2
					local cy = radar.y+radar.scale/2
					local vdiff = v:GetPos()-self:GetPos()
			
					local ID = self:LookupAttachment( "view" )
					local Attachment = self:GetAttachment( ID )
					local px = (vdiff.x/radar.radius)
					local py = (vdiff.y/radar.radius)
					local z = math.sqrt( px*px + py*py )
					local phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
					px = math.cos(phi)*z
					py = math.sin(phi)*z
					
					draw.RoundedBox( 8, cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 4, 4, radar.ping_colour )
		
					if IsValid(self:GetClosestEnt()) then
						if v == self:GetClosestEnt() then
							local cx = radar.x+radar.scale/2
							local cy = radar.y+radar.scale/2
							local vdiff = v:GetPos()-self:GetPos()

							px = (vdiff.x/radar.radius)
							py = (vdiff.y/radar.radius)
							z = math.sqrt( px*px + py*py )
							phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( self:GetForward().x, self:GetForward().y ) ) + 90 )
							px = math.cos(phi)*z
							py = math.sin(phi)*z		
							if self:GetIsLocked() then
								surface.SetDrawColor( 255, 0, 0, 255 )	
							else
								surface.SetDrawColor( 255, 255, 255, 255 )	
							end
							surface.DrawCircle( cx+px*radar.scale/2-4, cy+py*radar.scale/2-4, 5 )
						end
					end
				end
			end
		end
	end
	lamp.CalcView = function( ent, ply, pos, angles, fov, pod )
		if not pod:GetThirdPersonMode() then
		   if ply:lvsKeyDown("ZOOM") then
				local zIn = ply:KeyDown( IN_FORWARD ) and 1 or 0
				local zOut = ply:KeyDown( IN_BACK ) and 1 or 0
				self.curZoom = self.curZoom and math.Clamp(self.curZoom + (zOut - zIn) * FrameTime() * 150,10,90) or 0

				local ID = self:LookupAttachment( "view" )
				local Attachment = self:GetAttachment( ID )
				if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
				local view = {}
				view.origin = Attachment.Pos
				view.angles = Attachment.Ang
				view.fov = self.curZoom
				view.drawviewer = true
				return view	
			else
				return self:LVSCalcView( ply, pos, ply:EyeAngles(), newfov, pod )
			end
		else
			return self:LVSCalcView( ply, pos, ply:EyeAngles(), newfov, pod )
		end
	end
	self:AddWeapon( lamp, 2 )
end

ENT.MarnalThermalScene = function() MarnalWS.StartXRay() end
ENT.MarnalThermalScreen = XRayFX
function ENT:MarnalThermalReset()
	MarnalWS.StopXRay(nil, true)
end

ENT.MarnalHelicopterHUD = true

