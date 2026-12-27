-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_flarakpz1/shared.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
local colCrosshair = Color(255,255,255,255)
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
ENT.VehicleCategory = "Véhicules allemands"
ENT.VehicleSubCategory = "Véhicules"
ENT.SubCategory = "Véhicules"
ENT.Base = "lvs_tank_wheeldrive"

ENT.PrintName = "[LVS] FlaRakPz 1"

ENT.Category = "Véhicules allemands"

ENT.Spawnable			= true
ENT.AdminSpawnable		= false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

--damage system
ENT.DSArmorIgnoreForce = 500
ENT.ProjectileVelocityATGM = 99999

ENT.MDL = "models/marnal/vehicules/mrp/2b2ec831355166c554ef9b67.mdl"

ENT.AITEAM = 2

ENT.MaxHealth = 1500

ENT.SteerSpeed = 10
ENT.SteerReturnSpeed = 10

ENT.PhysicsWeightScale = 2
ENT.PhysicsDampingSpeed = 1000
ENT.PhysicsInertia = Vector(6000,6000,1500)

ENT.MaxVelocity = 750
ENT.MaxVelocityReverse = 750

ENT.EngineCurve = 0.2
ENT.EngineTorque = 300

ENT.TransMinGearHoldTime = 0.1
ENT.TransShiftSpeed = 0

ENT.TransGears = 4
ENT.TransGearsReverse = 4
ENT.MouseSteerAngle = 40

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
	self:AddDT( "Entity", "GunnerSeat" )
	self:AddDT( "Entity", "CommanderSeat" )
	self:AddDT( "Bool", "TurretDestroyed" )
	self:AddDT( "Bool", "FLIR" )
	self:AddDT( "Bool", "LastMis")
	self:AddDT( "Bool", "Radar")
	self:AddDT( "Bool", "RadarWorking")
	self:AddDT( "Int", "RadarRPM")
	self:AddDT( "Entity", "ClosestEnt" )
	self:AddDT( "Float", "ClosestDist" )
	self:AddDT( "Bool", "IsLocked" )
	self:AddDT( "Int", "LockTimer" )
	self:AddDT( "Int", "SeekerAngle" )
	self:AddDT( "Int", "SeekerDist" )
end

function ENT:InitWeapons()
	local smoke = {}
	smoke.Icon = Material("marnal/vehicules/mrp/icons/smoke_launcher")
	smoke.Ammo = 8
	smoke.Delay = 0.5
	smoke.HeatRateUp = 0
	smoke.HeatRateDown = 1
	smoke.Attack = function( ent )
		ent:TakeAmmo( 1 )

		ent._MuzzleID = ent._MuzzleID and ent._MuzzleID + 1 or 1

		if ent._MuzzleID > 2 then
			ent._MuzzleID = 1
		end

		local ID = self:LookupAttachment( "smoke_"..ent._MuzzleID )

		local Muzzle = self:GetAttachment( ID )

		if not Muzzle then return end

		local Pos = Muzzle.Pos
		local Dir =  Muzzle.Ang:Forward()

		if not IsValid( self.SNDSmoke1 ) then return end
		self.SNDSmoke1:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )

		local grenade = ents.Create( "lvs_item_smoke" )
		if not IsValid( grenade ) then return end
		grenade:SetPos( Pos )
		grenade:SetAngles( Muzzle.Ang )
		grenade:Spawn()
		grenade:Activate()
		grenade:GetPhysicsObject():SetVelocity( Dir * 750 ) 
		grenade:GetPhysicsObject():AddVelocity(self:GetVelocity())
		grenade:SetCollisionGroup(20)

		if IsValid( grenade.TrailEntity ) then
			grenade.TrailEntity:Remove()
		end
		MarnalWS.Delay(self, 1.35,function()
			if IsValid(grenade) then
				grenade:Enable()
				grenade:SetNoDraw(true)
				grenade:SetMoveType( MOVETYPE_NONE )
			end
		end)

		ent:TakeAmmo( 1 )

		ent._MuzzleID = ent._MuzzleID and ent._MuzzleID + 1 or 1

		if ent._MuzzleID > 2 then
			ent._MuzzleID = 1
		end

		local ID = self:LookupAttachment( "smoke_"..ent._MuzzleID )

		local Muzzle = self:GetAttachment( ID )

		if not Muzzle then return end

		local Pos = Muzzle.Pos
		local Dir =  Muzzle.Ang:Forward()

		if not IsValid( self.SNDSmoke2 ) then return end
		self.SNDSmoke2:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )

		local grenade = ents.Create( "lvs_item_smoke" )
		if not IsValid( grenade ) then return end
		grenade:SetPos( Pos )
		grenade:SetAngles( Muzzle.Ang )
		grenade:Spawn()
		grenade:Activate()
		grenade:GetPhysicsObject():SetVelocity( Dir * 750 ) 
		grenade:GetPhysicsObject():AddVelocity(self:GetVelocity())
		grenade:SetCollisionGroup(20)

		if IsValid( grenade.TrailEntity ) then
			grenade.TrailEntity:Remove()
		end
		MarnalWS.Delay(self, 1.35,function()
			if IsValid(grenade) then
				grenade:Enable()
				grenade:SetNoDraw(true)
				grenade:SetMoveType( MOVETYPE_NONE )
			end
		end)
	end
	self:AddWeapon( smoke )

	local flir = {}
	flir.Icon = Material("marnal_mrp/vehicles/icons/flir.png")
	flir.Ammo = -1
	flir.Delay = 0
	flir.HeatRateUp = 0
	flir.HeatRateDown = 1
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
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle_1" )
		local Attachment = base:GetAttachment( ID )
		if not Attachment then MarnalWS.StopXRay() return end

		local tr = util.TraceLine( {
			start = Attachment.Pos,
			endpos = Attachment.Pos + Attachment.Ang:Forward() * 500000,
			filter = base:GetCrosshairFilterEnts()
		} )

		local Crosshair = tr.HitPos:ToScreen() 
		base:PaintCrosshairOuter( Crosshair, colCrosshair )
		base:LVSPaintHitMarker( Crosshair )

		if not ent:GetDriverSeat():GetThirdPersonMode() then
			if ply:lvsKeyDown("ZOOM") then
				if IsValid(ent:GetDriverSeat():GetDriver()) then
					if not ent:GetDriverSeat():GetThirdPersonMode() then	
						if self:GetFLIR() and self:GetEngineActive() and not self:GetTurretDestroyed() then		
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

		if self:GetRadarWorking() then
			if self:GetIsLocked() then
				self.LockCol = colLockRed
			else
				self.LockCol = colLockWhite
			end								
			local Alpha = self.LockCol.a / 255
			local Shadow = Alpha == 1 and colLockShadow or Color( 0, 0, 0, 80 * Alpha )
			if IsValid(self:GetClosestEnt()) then
				local TarPos = self:GetClosestEnt():GetPos():ToScreen()
				surface.DrawCircle( TarPos.x, TarPos.y, (self:GetSeekerAngle()*2)-1, Shadow )
				surface.DrawCircle( TarPos.x, TarPos.y, self:GetSeekerAngle()*2, self.LockCol )
				surface.DrawCircle( TarPos.x, TarPos.y, (self:GetSeekerAngle()*2)+1, Shadow )
			else
				surface.DrawCircle( Crosshair.x, Crosshair.y, (self:GetSeekerAngle()*2)-1, Shadow )
				surface.DrawCircle( Crosshair.x, Crosshair.y, self:GetSeekerAngle()*2, self.LockCol )
				surface.DrawCircle( Crosshair.x, Crosshair.y, (self:GetSeekerAngle()*2)+1, Shadow )
			end
										
			surface.DrawCircle( Crosshair.x,Crosshair.y, (self:GetSeekerAngle()*16)-1, Shadow )
			surface.DrawCircle( Crosshair.x, Crosshair.y, self:GetSeekerAngle()*16, self.LockCol )
			surface.DrawCircle( Crosshair.x, Crosshair.y, (self:GetSeekerAngle()*16)+1, Shadow )

			local radar = {}
			radar.scale = ScrH()/4 -- 4 is scale
			radar.OffsetX = 16
			radar.OffsetY = ScrH()/3
			radar.x = ScrW()-radar.scale-radar.OffsetX
			radar.y = ScrH()-radar.scale-radar.OffsetY
			radar.radius = 30000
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
					if IsValid(self:GetClosestEnt()) then
						if v == self:GetClosestEnt() then
							local cx = radar.x+radar.scale/2
							local cy = radar.y+radar.scale/2
							local vdiff = v:GetPos()-self:GetPos()
							local ID = self:LookupAttachment( "view" )
							local Attachment = self:GetAttachment( ID )
							if not Attachment then MarnalWS.StopXRay() return end
							px = (vdiff.x/radar.radius)
							py = (vdiff.y/radar.radius)
							z = math.sqrt( px*px + py*py )
							phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( Attachment.Ang:Forward().x, Attachment.Ang:Forward().y ) ) + 90 )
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
	flir.OnSelect = function( ent )
		local base = ent:GetVehicle()

		if not IsValid( base ) then return end

		base:TurretUpdateBallistics( base.ProjectileVelocityATGM, "muzzle_1" )
	end
	self:AddWeapon( flir, 2 )

	local radar = {}
	radar.Icon = Material("marnal_mrp/vehicles/icons/radar.png")
	radar.Ammo = -1
	radar.Delay = 0
	radar.HeatRateUp = 0
	radar.HeatRateDown = 1
	radar.UseableByAI = false
	radar.StartAttack = function( ent )
		if self:GetRadar() then
			self:EmitSound("sw/misc/switch_off.mp3")
			self:SetRadar(false)
			self:SetRadarWorking(false)
		else
			self:EmitSound("sw/misc/switch_on.mp3")
			self:SetRadar(true)
			MarnalWS.Delay(self, 1,function()
				if self:GetRadar() then
					self:SetRadarWorking(true)
				end
			end)
		end
	end
	radar.OnThink = function( ent, active )
		if self:GetRadarWorking() then
			self:SetRadarRPM(30)
			self.RadarSND = CreateSound(self, "sw/p12/mobile_radar.wav")
			self.RadarSND:PlayEx( 1, 100 )
			self.RadarSND:ChangeVolume( 1, 1 )			
		else
			if self.RadarSND then
				self.RadarSND:Stop()
				self.RadarSND = nil
			end
			self:SetRadarRPM(0)
		end

		if not active then return end
		self:SetIsLocked(false)
		self:SetClosestEnt(nil)
		if self.TrackSND then
			self.TrackSND:Stop()
		end
		if self.LockSND then
			self.LockSND:Stop()
		end
	end
	radar.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle_1" )
		local Attachment = base:GetAttachment( ID )
		if not Attachment then MarnalWS.StopXRay() return end

		local tr = util.TraceLine( {
			start = Attachment.Pos,
			endpos = Attachment.Pos + Attachment.Ang:Forward() * 500000,
			filter = base:GetCrosshairFilterEnts()
		} )

		local Crosshair = tr.HitPos:ToScreen() 
		base:PaintCrosshairOuter( Crosshair, colCrosshair )
		base:LVSPaintHitMarker( Crosshair )

		if not ent:GetDriverSeat():GetThirdPersonMode() then
			if ply:lvsKeyDown("ZOOM") then
				if IsValid(ent:GetDriverSeat():GetDriver()) then
					if not ent:GetDriverSeat():GetThirdPersonMode() then	
						if self:GetFLIR() and self:GetEngineActive() and not self:GetTurretDestroyed() then		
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

		if self:GetRadarWorking() then
			if self:GetIsLocked() then
				self.LockCol = colLockRed
			else
				self.LockCol = colLockWhite
			end								
			local Alpha = self.LockCol.a / 255
			local Shadow = Alpha == 1 and colLockShadow or Color( 0, 0, 0, 80 * Alpha )
			if IsValid(self:GetClosestEnt()) then
				local TarPos = self:GetClosestEnt():GetPos():ToScreen()
				surface.DrawCircle( TarPos.x, TarPos.y, (self:GetSeekerAngle()*2)-1, Shadow )
				surface.DrawCircle( TarPos.x, TarPos.y, self:GetSeekerAngle()*2, self.LockCol )
				surface.DrawCircle( TarPos.x, TarPos.y, (self:GetSeekerAngle()*2)+1, Shadow )
			else
				surface.DrawCircle( Crosshair.x, Crosshair.y, (self:GetSeekerAngle()*2)-1, Shadow )
				surface.DrawCircle( Crosshair.x, Crosshair.y, self:GetSeekerAngle()*2, self.LockCol )
				surface.DrawCircle( Crosshair.x, Crosshair.y, (self:GetSeekerAngle()*2)+1, Shadow )
			end
										
			surface.DrawCircle( Crosshair.x,Crosshair.y, (self:GetSeekerAngle()*16)-1, Shadow )
			surface.DrawCircle( Crosshair.x, Crosshair.y, self:GetSeekerAngle()*16, self.LockCol )
			surface.DrawCircle( Crosshair.x, Crosshair.y, (self:GetSeekerAngle()*16)+1, Shadow )

			local radar = {}
			radar.scale = ScrH()/4 -- 4 is scale
			radar.OffsetX = 16
			radar.OffsetY = ScrH()/3
			radar.x = ScrW()-radar.scale-radar.OffsetX
			radar.y = ScrH()-radar.scale-radar.OffsetY
			radar.radius = 30000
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
					if IsValid(self:GetClosestEnt()) then
						if v == self:GetClosestEnt() then
							local cx = radar.x+radar.scale/2
							local cy = radar.y+radar.scale/2
							local vdiff = v:GetPos()-self:GetPos()
							local ID = self:LookupAttachment( "view" )
							local Attachment = self:GetAttachment( ID )
							if not Attachment then MarnalWS.StopXRay() return end
							px = (vdiff.x/radar.radius)
							py = (vdiff.y/radar.radius)
							z = math.sqrt( px*px + py*py )
							phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( Attachment.Ang:Forward().x, Attachment.Ang:Forward().y ) ) + 90 )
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
	self:AddWeapon( radar, 2 )

	local missile = {}
	missile.Icon = Material("lvs/weapons/missile.png")
	missile.Ammo = 8
	missile.Delay = 1
	missile.HeatRateUp = 0
	missile.HeatRateDown = 0.12
	missile.Attack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) or IsValid( self:GetNWEntity("Missile") ) then return end

		local target = self:GetClosestEnt()
		if not MarnalAA or not MarnalAA.VehicleReady(self, target) then return end
		local nextTube = not base._swapMissile
		local id = base:LookupAttachment(nextTube and "muzzle_1" or "muzzle_2")
		local Muzzle = base:GetAttachment(id)
		if not Muzzle then return end
		local projectile = MarnalWS.Launch(self, ent, {
			kind = "missile", antiair = "mistral", pos = Muzzle.Pos,
			ang = Muzzle.Ang, speed = 3580, target = target,
		})
		if not IsValid(projectile) then return end
		base._swapMissile = nextTube
		if not nextTube then self:SetLastMis(true) end
		self:SetNWEntity("Missile", projectile)
		self:SetIsLocked(false)
		self:SetClosestEnt(NULL)
		self.FindTime = CurTime()
		if self.TrackSND then self.TrackSND:Stop() end
		if self.LockSND then self.LockSND:Stop() end
		if IsValid(self.SNDMis) then self.SNDMis:PlayOnce(100, 1) end
		MarnalWS.Muzzle(Muzzle.Pos,Muzzle.Ang,self)
		ent:TakeAmmo()
	end
	missile.OnOverheat = function( ent )
		local ID = self:LookupAttachment( "tube_1" )
		local Muzzle = self:GetAttachment( ID )
		
		if not Muzzle then return end
				
		local Shell = ents.Create( "lvs_item_shell" )

		if not IsValid( Shell ) then return end
		Shell.MDL = "models/marnal/vehicules/mrp/04bebd5da7e69493f830e333.mdl"
		Shell:SetPos( Muzzle.Pos )
		Shell:SetAngles( Muzzle.Ang )
		Shell:SetModelScale(1)
		Shell:Spawn()
		Shell:Activate()
		Shell:SetOwner( self )
		local PhysObj = Shell:GetPhysicsObject()
		if not IsValid( PhysObj ) then return end
		PhysObj:SetVelocityInstantaneous( Shell:GetRight() * 150 )

		local ID = self:LookupAttachment( "tube_2" )
		local Muzzle = self:GetAttachment( ID )
		
		if not Muzzle then return end
				
		local Shell = ents.Create( "lvs_item_shell" )

		if not IsValid( Shell ) then return end
		Shell.MDL = "models/marnal/vehicules/mrp/04bebd5da7e69493f830e333.mdl"
		Shell:SetPos( Muzzle.Pos )
		Shell:SetAngles( Muzzle.Ang )
		Shell:SetModelScale(1)
		Shell:Spawn()
		Shell:Activate()
		Shell:SetOwner( self )
		local PhysObj = Shell:GetPhysicsObject()
		if not IsValid( PhysObj ) then return end
		PhysObj:SetVelocityInstantaneous( Shell:GetRight() * -150 )

		local base = ent:GetVehicle()
		self:SetBodygroup(1,1)
		self:SetBodygroup(2,1)
		self:SetPoseParameter("yaw",0)
		self:SetPoseParameter("pitch",0)
		base:SetTurretYaw(0)
		base:SetTurretPitch(0)
		base:SetTurretEnabled( false )
		base.SNDRld:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
		base:ResetSequence("reload")
		MarnalWS.Delay(self, 4,function()
			if IsValid(self) then
				self:SetBodygroup(1,0)
				self:SetBodygroup(2,0)
				base.SNDRldEnd:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
			end
		end)
		MarnalWS.Delay(self, 6,function()
			if IsValid(self) then
				self:SetLastMis(false)
				ent:SetHeat(0)
				ent:SetOverheated(false)				
				base:SetTurretEnabled( true )
			end
		end)
	end
	missile.OnThink = function( ent )
		if IsValid(ent) then
			if self:GetLastMis() then
				if IsValid(self:GetNWEntity("Missile")) then return end
				ent:SetHeat( 1 )
				ent:SetOverheated( true )
			end
		end
		if self:GetRadarWorking() then
			self:Seeker()
		end
	end
	missile.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle_1" )
		local Attachment = base:GetAttachment( ID )
		if not Attachment then MarnalWS.StopXRay() return end

		local tr = util.TraceLine( {
			start = Attachment.Pos,
			endpos = Attachment.Pos + Attachment.Ang:Forward() * 500000,
			filter = base:GetCrosshairFilterEnts()
		} )

		local Crosshair = tr.HitPos:ToScreen() 
		base:PaintCrosshairOuter( Crosshair, colCrosshair )
		base:LVSPaintHitMarker( Crosshair )

		if not ent:GetDriverSeat():GetThirdPersonMode() then
			if ply:lvsKeyDown("ZOOM") then
				if IsValid(ent:GetDriverSeat():GetDriver()) then
					if not ent:GetDriverSeat():GetThirdPersonMode() then	
						if self:GetFLIR() and self:GetEngineActive() and not self:GetTurretDestroyed() then		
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

		if self:GetRadarWorking() then
			if self:GetIsLocked() then
				self.LockCol = colLockRed
			else
				self.LockCol = colLockWhite
			end								
			local Alpha = self.LockCol.a / 255
			local Shadow = Alpha == 1 and colLockShadow or Color( 0, 0, 0, 80 * Alpha )
			if IsValid(self:GetClosestEnt()) then
				local TarPos = self:GetClosestEnt():GetPos():ToScreen()
				surface.DrawCircle( TarPos.x, TarPos.y, (self:GetSeekerAngle()*2)-1, Shadow )
				surface.DrawCircle( TarPos.x, TarPos.y, self:GetSeekerAngle()*2, self.LockCol )
				surface.DrawCircle( TarPos.x, TarPos.y, (self:GetSeekerAngle()*2)+1, Shadow )
			else
				surface.DrawCircle( Crosshair.x, Crosshair.y, (self:GetSeekerAngle()*2)-1, Shadow )
				surface.DrawCircle( Crosshair.x, Crosshair.y, self:GetSeekerAngle()*2, self.LockCol )
				surface.DrawCircle( Crosshair.x, Crosshair.y, (self:GetSeekerAngle()*2)+1, Shadow )
			end
										
			surface.DrawCircle( Crosshair.x,Crosshair.y, (self:GetSeekerAngle()*16)-1, Shadow )
			surface.DrawCircle( Crosshair.x, Crosshair.y, self:GetSeekerAngle()*16, self.LockCol )
			surface.DrawCircle( Crosshair.x, Crosshair.y, (self:GetSeekerAngle()*16)+1, Shadow )

			local radar = {}
			radar.scale = ScrH()/4 -- 4 is scale
			radar.OffsetX = 16
			radar.OffsetY = ScrH()/3
			radar.x = ScrW()-radar.scale-radar.OffsetX
			radar.y = ScrH()-radar.scale-radar.OffsetY
			radar.radius = 30000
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
					if IsValid(self:GetClosestEnt()) then
						if v == self:GetClosestEnt() then
							local cx = radar.x+radar.scale/2
							local cy = radar.y+radar.scale/2
							local vdiff = v:GetPos()-self:GetPos()
							local ID = self:LookupAttachment( "view" )
							local Attachment = self:GetAttachment( ID )
							if not Attachment then MarnalWS.StopXRay() return end
							px = (vdiff.x/radar.radius)
							py = (vdiff.y/radar.radius)
							z = math.sqrt( px*px + py*py )
							phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( Attachment.Ang:Forward().x, Attachment.Ang:Forward().y ) ) + 90 )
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
	self:AddWeapon( missile, 2 )

	local weapon = {}
	weapon.Icon = Material("lvs/weapons/tank_noturret.png")
	weapon.Ammo = -1
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle_1" )
		local Attachment = base:GetAttachment( ID )
		if not Attachment then MarnalWS.StopXRay() return end

		local tr = util.TraceLine( {
			start = Attachment.Pos,
			endpos = Attachment.Pos + Attachment.Ang:Forward() * 500000,
			filter = base:GetCrosshairFilterEnts()
		} )

		local Crosshair = tr.HitPos:ToScreen() 
		base:PaintCrosshairOuter( Crosshair, colCrosshair )
		base:LVSPaintHitMarker( Crosshair )

		if not ent:GetDriverSeat():GetThirdPersonMode() then
			if ply:lvsKeyDown("ZOOM") then
				if IsValid(ent:GetDriverSeat():GetDriver()) then
					if not ent:GetDriverSeat():GetThirdPersonMode() then	
						if self:GetFLIR() and self:GetEngineActive() and not self:GetTurretDestroyed() then		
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

		if self:GetRadarWorking() then
			if self:GetIsLocked() then
				self.LockCol = colLockRed
			else
				self.LockCol = colLockWhite
			end								
			local Alpha = self.LockCol.a / 255
			local Shadow = Alpha == 1 and colLockShadow or Color( 0, 0, 0, 80 * Alpha )
			if IsValid(self:GetClosestEnt()) then
				local TarPos = self:GetClosestEnt():GetPos():ToScreen()
				surface.DrawCircle( TarPos.x, TarPos.y, (self:GetSeekerAngle()*2)-1, Shadow )
				surface.DrawCircle( TarPos.x, TarPos.y, self:GetSeekerAngle()*2, self.LockCol )
				surface.DrawCircle( TarPos.x, TarPos.y, (self:GetSeekerAngle()*2)+1, Shadow )
			else
				surface.DrawCircle( Crosshair.x, Crosshair.y, (self:GetSeekerAngle()*2)-1, Shadow )
				surface.DrawCircle( Crosshair.x, Crosshair.y, self:GetSeekerAngle()*2, self.LockCol )
				surface.DrawCircle( Crosshair.x, Crosshair.y, (self:GetSeekerAngle()*2)+1, Shadow )
			end
										
			surface.DrawCircle( Crosshair.x,Crosshair.y, (self:GetSeekerAngle()*16)-1, Shadow )
			surface.DrawCircle( Crosshair.x, Crosshair.y, self:GetSeekerAngle()*16, self.LockCol )
			surface.DrawCircle( Crosshair.x, Crosshair.y, (self:GetSeekerAngle()*16)+1, Shadow )

			local radar = {}
			radar.scale = ScrH()/4 -- 4 is scale
			radar.OffsetX = 16
			radar.OffsetY = ScrH()/3
			radar.x = ScrW()-radar.scale-radar.OffsetX
			radar.y = ScrH()-radar.scale-radar.OffsetY
			radar.radius = 30000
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
					if IsValid(self:GetClosestEnt()) then
						if v == self:GetClosestEnt() then
							local cx = radar.x+radar.scale/2
							local cy = radar.y+radar.scale/2
							local vdiff = v:GetPos()-self:GetPos()
							local ID = self:LookupAttachment( "view" )
							local Attachment = self:GetAttachment( ID )
							if not Attachment then MarnalWS.StopXRay() return end
							px = (vdiff.x/radar.radius)
							py = (vdiff.y/radar.radius)
							z = math.sqrt( px*px + py*py )
							phi = math.deg( math.rad( math.atan2( px, py ) ) - math.rad( math.atan2( Attachment.Ang:Forward().x, Attachment.Ang:Forward().y ) ) + 90 )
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
	weapon.OnSelect = function( ent, old, new  )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		if base.SetTurretEnabled then
			base:SetTurretEnabled( false )
		end
		base:TurretUpdateBallistics( base.ProjectileVelocityATGM, "muzzle_1" )
	end
	weapon.OnDeselect = function( ent, old, new  )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		if base.SetTurretEnabled then
			base:SetTurretEnabled( true )
		end
	end
	self:AddWeapon( weapon, 2 )
end
ENT.Lights = {
	{
		Trigger = "main",
		Sprites = {
			{ pos = Vector(133.3,40,55.5), colorA = 150 },
			{ pos = Vector(133.3,-40,55.5), colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(133.3,40,55.5), colorA = 150 },
			{ pos = Vector(133.3,-40,55.5), colorA = 150 },
		},
	},
	{
		Trigger = "high",
		Sprites = {
			{ pos = Vector(133.3,40,55.5), colorA = 150 },
			{ pos = Vector(133.3,-40,55.5), colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(133.3,40,55.5), colorA = 150 },
			{ pos = Vector(133.3,-40,55.5), colorA = 150 },
		},
	},
	{
		Trigger = "brake",
		Sprites = {
			{ pos = Vector(-141.5,45,72.3), colorG = 0, colorB = 0, colorA = 150 },
			{ pos = Vector(-141.5,-45,72.3), colorG = 0, colorB = 0, colorA = 150 },
		}
	},
	{
		Trigger = "turnright",
		Sprites = {
			{ pos = Vector(-141.5,-50,72.3), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(116.3,-56.5,57.8), colorG = 150, colorB = 0, colorA = 150 },
		},
	},
	{
		Trigger = "turnleft",
		Sprites = {
			{ pos = Vector(-141.5,50,72.3), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(116.3,56.5,57.8), colorG = 150, colorB = 0, colorA = 150 },
		},
	},
}
ENT.EngineSounds = {
	{
		sound = "lvs/vehicles/halftrack/eng_idle_loop.wav",
		Volume = 0.5,
		Pitch = 85,
		PitchMul = 25,
		SoundLevel = 75,
		SoundType = LVS.SOUNDTYPE_IDLE_ONLY,
	},
	{
		sound = "lvs/vehicles/halftrack/eng_loop.wav",
		Volume = 1,
		Pitch = 25,
		PitchMul = 100,
		SoundLevel = 75,
		SoundType = LVS.SOUNDTYPE_REV_UP,
		UseDoppler = true,
	},
	{
		sound = "lvs/vehicles/halftrack/eng_revdown_loop.wav",
		Volume = 1,
		Pitch = 25,
		PitchMul = 100,
		SoundLevel = 75,
		SoundType = LVS.SOUNDTYPE_REV_DOWN,
		UseDoppler = true,
	},
}

function ENT:OnRemoved()
	MarnalWS.StopXRay(self)

	if self.TrackSND then
		self.TrackSND:Stop()
	end
	if self.LockSND then
		self.LockSND:Stop()
	end
end

