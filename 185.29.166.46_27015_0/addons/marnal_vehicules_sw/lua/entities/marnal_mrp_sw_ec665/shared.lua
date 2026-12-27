-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_ec665/shared.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
local colImpact = Color(0,255,0,255)
local colLockRed, colLockWhite, colLockShadow = Color(255,0,0,255), Color(255,255,255,255), Color(0,0,0,80)
local colCrosshair = Color(255,255,255,255)
local trtab = {}
if SERVER then AddCSLuaFile("marnal_ws/sh_air_sol_optic.lua") end
local AirSolOptic = include("marnal_ws/sh_air_sol_optic.lua")

ENT.VehicleCategory = "Véhicules français"
ENT.VehicleSubCategory = "Hélicoptères"
ENT.SubCategory = "Hélicoptères"
ENT.Base = "lvs_base_helicopter"

ENT.PrintName = "[LVS] EC-665 HAD"

ENT.Category = "Véhicules français"

ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.HudColor = Color(0,255,0,150)
ENT.HudThirdPerson = true

ENT.MDL = "models/marnal/vehicules/mrp/2b843f3c404e6d3ae132f0d8.mdl"

ENT.AITEAM = 2

ENT.MaxHealth = 1600
ENT.MaxHealthFuelTank = 300

ENT.MaxVelocity = 1500

ENT.ThrustUp = 1
ENT.ThrustDown = 0.8
ENT.ThrustRate = 1

ENT.ThrottleRateUp = 0.05
ENT.ThrottleRateDown = 0.05

ENT.TurnRatePitch = 0.85
ENT.TurnRateYaw = 1.1
ENT.TurnRateRoll = 0.85

ENT.ForceLinearDampingMultiplier = 1.5

ENT.ForceAngleMultiplier = 1
ENT.ForceAngleDampingMultiplier = 1

ENT.EngineSounds = {
	{
		sound = "sw/nh90/engine.wav",
		sound_int = "lvs/vehicles/helicopter/loop_interior.wav",
		Pitch = 0,
		PitchMin = 0,
		PitchMax = 255,
		PitchMul = 100,
		Volume = 1,
		VolumeMin = 0,
		VolumeMax = 1,
		SoundLevel = 105,
		UseDoppler = true,
	},
	{
		sound = "",
		sound_int = "sw/mi8/rotor_loop_int.wav",
		Pitch = 0,
		PitchMin = 0,
		PitchMax = 255,
		PitchMul = 100,
		Volume = 1,
		VolumeMin = 0,
		VolumeMax = 1,
		SoundLevel = 105,
		UseDoppler = true,
	},
	{
		sound = "sw/vehicles/rotor_far.wav",
		sound_int = "",
		Pitch = 0,
		PitchMin = 0,
		PitchMax = 255,
		PitchMul = 100,
		Volume = 1,
		VolumeMin = 0,
		VolumeMax = 1,
		SoundLevel = 150,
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
	DrawSobel( 0.25 )
	DrawMotionBlur(FrameTime() * 30, 0.5, 0.05)
	DrawBokehDOF( 0.75, 1, 5 )
end

--Pylons
ENT.Pylons = {
	Vector(85,55.3,60),
	Vector(85,-55.3,60),
	Vector(85,78.5,55.6),
	Vector(85,-78.5,55.6),
}
local sneb22 = "models/marnal/vehicules/mrp/00cea16fbe30e6ec2951fd62.mdl"
local mistralRack = "models/marnal/vehicules/mrp/1bd320a01539802241b0bfa6.mdl"
local mistralSingle = "models/marnal/vehicules/mrp/ec665_launchers/mistral_single.mdl"
local hellfireRack = "models/marnal/vehicules/mrp/bc721b578f509a9247e3dbbd.mdl"

ENT.WeaponLoadouts = {
	[1] = { inner = sneb22, outer = sneb22, rocketStations = {1, 3} },
	[2] = { inner = hellfireRack, outer = sneb22, rocketStations = {3}, antiTank = {1, 2}, hellfireTopOnly = true },
	[3] = { inner = sneb22, outer = mistralRack, rocketStations = {1}, airToAir = {3, 4} },
	[4] = { inner = mistralRack, outer = mistralRack, airToAir = {1, 2, 3, 4} },
	[5] = { inner = hellfireRack, outer = hellfireRack, antiTank = {1, 2, 3, 4} },
	[6] = { inner = hellfireRack, outer = mistralRack, antiTank = {1, 2}, airToAir = {3, 4} },
}
ENT.Loadouts = #ENT.WeaponLoadouts

if SERVER then
	local stem = string.StripExtension(mistralSingle)
	for _, extension in ipairs({".mdl", ".vvd", ".dx90.vtx"}) do
		resource.AddFile(MarnalPackChemins.File(stem..extension))
	end
end

local loadoutChoices = {
	["1 - Roquettes"] = 1,
	["2 - Roquettes + Air-sol"] = 2,
	["3 - Roquettes + AA"] = 3,
	["4 - AA"] = 4,
	["5 - Air-sol"] = 5,
	["6 - AA + Air-sol"] = 6,
}
ENT.MissileFireInterval = 2

function ENT:ResolveLoadout(index)
	return self.WeaponLoadouts[index] and index or 1
end

local hellfireModel = "models/marnal/vehicules/mrp/442de08ef5636a8a2204a541.mdl"
local hellfireRails = {
	Vector(-30,-6.75,-14), Vector(-30,6.75,-14),
	Vector(-30,-5.65,-27), Vector(-30,5.65,-27),
}

-- Pièces visibles d'un armement, dans le repère de l'appareil et à son angle : la même liste sert à l'appareil
-- (init.lua) et à l'aperçu du concessionnaire. slot : rang dans self.Missiles si missile, sinon dans self.Pods.
function ENT:LoadoutParts(index)
	local preset = self.WeaponLoadouts[self:ResolveLoadout(index)]
	local parts = {}
	for pylon, pos in ipairs(self.Pylons) do
		local model
		if pylon <= 2 then model = preset.inner else model = preset.outer end
		if model then
			parts[#parts + 1] = {
				slot = pylon,
				model = MarnalPackChemins.Model(model),
				pos = pos,
				bodygroups = preset.hellfireTopOnly and {[1] = 1} or nil,
			}
		end
	end

	local stations = preset.antiTank
	if not stations then return parts end
	local rails = preset.hellfireTopOnly and 2 or #hellfireRails
	for rail = 1, rails do
		for order, pylon in ipairs(stations) do
			parts[#parts + 1] = {
				missile = true,
				slot = 1 + rails * #stations - ((rail - 1) * #stations + order),
				model = MarnalPackChemins.Model(hellfireModel),
				pos = self.Pylons[pylon] + hellfireRails[rail],
			}
		end
	end
	return parts
end

function ENT:OnSetupDataTables()
	self:AddDT("Int", "Loadout", {
		KeyName = "loadout",
		Edit = { type = "Combo", values = loadoutChoices, order = 3, category = "Weapons" },
	})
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
	local preset = self.WeaponLoadouts[self:ResolveLoadout(self:GetNWInt("Loadout"))]

	local flares = {}
	flares.Icon = Material("marnal_mrp/vehicles/icons/flares.png")
	flares.Ammo = 64
	flares.Delay = 0.25
	flares.HeatRateUp = 1.5
	flares.HeatRateDown = 0.75
	flares.UseableByAI = false
	flares.Attack = function(ent)
		local lateral = self:LocalToWorld(Vector(0,1,0)) - self:GetPos()
		local fired = 0
		for _, side in ipairs({1, -1}) do
			if ent:GetAmmo() <= fired then break end
			local pos = self:LocalToWorld(Vector(14,57 * side,50))
			if IsValid(self:CreateFlare(pos, lateral * side, 700)) then fired = fired + 1 end
		end
		if fired == 0 then return end

		self:SetMissileNoTarget(1)
		self:EmitSound("sw/misc/flr_"..math.random(1,3)..".wav")
		ent:TakeAmmo(fired)
	end
	self:AddWeapon( flares )

	if preset.rocketStations then
		local sneb = {}
		sneb.Icon = Material("lvs/weapons/missile.png")
		sneb.Ammo = 20 * #preset.rocketStations * 2
		sneb.Delay = 0.35
		sneb.HeatRateUp = 0.32
		sneb.HeatRateDown = 0.24
		local muzzleOffset = Vector(36,0,-6)
		sneb.Attack = function(ent)
			local ammo = ent:GetAmmo()
			if ammo <= 0 or ammo > sneb.Ammo then return true end
			local fired = sneb.Ammo - ammo
			local side = fired % 2
			local stations = preset.rocketStations
			local pylon = stations[1 + math.floor(fired / 2) % #stations]
			local muzzle = self.Pylons[pylon + side] + muzzleOffset
			local pos = self:LocalToWorld(muzzle + Vector(0,math.Rand(-7,7),math.Rand(-7,7)))
			local ang = self:GetAngles()
			local projectile = MarnalWS.Launch(self, ent, {
				kind = "rocket",
				pos = pos,
				ang = ang + Angle(math.Rand(-1,1),math.Rand(-1,1),math.Rand(-1,1)),
				damage = 300,
				radius = 70,
				speed = 4088,
			})
			if not IsValid(projectile) then return true end

			MarnalWS.Muzzle(self:LocalToWorld(muzzle), ang, self)
			local sound = side == 0 and self.SNDRktR or self.SNDRktL
			if IsValid(sound) then
				sound:PlayOnce(100 + math.cos(CurTime() + self:EntIndex() * 1337) * 5 + math.Rand(-1,1), 1)
			end
			ent:TakeAmmo(1)
		end
		sneb.HudPaint = function( ent, X, Y, ply )
			if self:GetEngineActive() then
				local color_red = colImpact
				local TargetPos = MarnalWS.RocketImpact(self, 4000):ToScreen()
				surface.DrawCircle( TargetPos.x, TargetPos.y, 1.5 , color_red )
				surface.SetDrawColor(0,255,0,255)

				surface.DrawLine( TargetPos.x-4, TargetPos.y-4,TargetPos.x-13, TargetPos.y-13 )
				surface.DrawLine( TargetPos.x+3, TargetPos.y-4,TargetPos.x+12, TargetPos.y-13 )
				surface.DrawLine( TargetPos.x+3, TargetPos.y+3,TargetPos.x+12, TargetPos.y+12 )
				surface.DrawLine( TargetPos.x-4, TargetPos.y+3,TargetPos.x-13, TargetPos.y+12 )
			end
		end
		self:AddWeapon(sneb)
	end

	if preset.airToAir then
		local mistral = {}
		mistral.Icon = Material("lvs/weapons/missile.png")
		local stations = preset.airToAir
		mistral.Ammo = #stations * (preset.outer == mistralRack and 2 or 1)
		mistral.Delay = self.MissileFireInterval
		mistral.HeatRateUp = 0
		mistral.HeatRateDown = 0.5
		mistral.Attack = function(ent)
			if CurTime() < (self.NextGuidedMissile or 0) then return end
			local target = self:GetClosestEnt()
			local ammo = ent:GetAmmo()
			if not self:GetIsLocked() or not IsValid(target) or ammo <= 0 or ammo > mistral.Ammo then return end

			local fired = mistral.Ammo - ammo
			local station = stations[1 + fired % #stations]
			local pylon = self.Pylons[station]
			local tube = fired < #stations and 5.235 or -5.245
			local pos = self:LocalToWorld(pylon + Vector(44.5,tube,-5))
			local ang = self:GetAngles()
			local projectile = MarnalWS.Launch(self, ent, {
				kind = "missile",
				pos = pos,
				ang = ang,
				damage = 2500,
				antiair = "mistral",
				radius = 150,
				speed = 5840,
				target = target,
			})
			if not IsValid(projectile) then return end

			self.NextGuidedMissile = CurTime() + self.MissileFireInterval
			self:SetIsLocked(false)
			if self.TrackSND then self.TrackSND:Stop() end
			if self.LockSND then self.LockSND:Stop() end
			if IsValid(self.SNDMsl) then
				self.SNDMsl:PlayOnce(100 + math.cos(CurTime() + self:EntIndex() * 1337) * 5 + math.Rand(-1,1), 1)
			end
			MarnalWS.Muzzle(pos, ang, self)
			ent:SetHeat(1)
			ent:TakeAmmo(1)
		end
		mistral.OnThink = function( ent, active )
			if active then
				self:Seeker()
			end
		end
		mistral.OnSelect = function( ent )
			self:SetSeekerDist(20000)
			self:SetSeekerAngle(15)
			self:SetLockTimer(1)
		end
		mistral.HudPaint = function( ent, X, Y, ply )
			local startpos = self:LocalToWorld(Vector(125,0,55.6))
	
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
		end
		self:AddWeapon( mistral )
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

		local Pitch = math.Clamp( math.ApproachAngle( MarnalHeliGun.PoseDegrees(base, "pitch"), -Angles.p, 120*FrameTime() ), -50, 15 )
		local Yaw = math.Clamp( math.ApproachAngle( MarnalHeliGun.PoseDegrees(base, "yaw"), Angles.y, 120*FrameTime() ), -115, 115 )

		if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
		MarnalHeliGun.SetPose(base, "yaw", Yaw )
		MarnalHeliGun.SetPose(base, "pitch", Pitch )
	end
	flir.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle" )
		local Attachment = base:GetAttachment( ID )
		if not Attachment then MarnalWS.StopXRay() return end
		local ID2 = base:LookupAttachment( "view" )
		local Attachment2 = base:GetAttachment( ID2 )
		if not Attachment2 then MarnalWS.StopXRay() return end

		local tr = util.TraceLine( {
			start = Attachment.Pos,
			endpos = Attachment.Pos + Attachment.Ang:Forward() * 500000,
			filter = base:GetCrosshairFilterEnts()
		} )

		local tr2 = util.TraceLine( {
			start = Attachment2.Pos,
			endpos = Attachment2.Pos + Attachment2.Ang:Forward() * 500000,
			filter = base:GetCrosshairFilterEnts()
		} )

		local Crosshair = tr.HitPos:ToScreen() 
		local Crosshair2 = tr2.HitPos:ToScreen() 
		base:PaintCrosshairOuter( Crosshair, colCrosshair )
		base:PaintCrosshairCenter( Crosshair, colCrosshair )
		base:LVSPaintHitMarker( Crosshair )

		if not ent:GetDriverSeat():GetThirdPersonMode() then
			if ply:lvsKeyDown("ZOOM") then
				local zoom_mat = MarnalWS.Material( "marnal/vehicules/sights/10dbb092/m_camera" )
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
				surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH(), 0 )
				base:PaintCrosshairSquare( Crosshair2, colCrosshair )
				base:PaintCrosshairCenter( Crosshair2, colCrosshair )

				trtab.start = Attachment2.Pos
				trtab.endpos = (Attachment2.Pos + Attachment2.Ang:Forward() * 900000)
				trtab.filter = self
				local tr = util.TraceLine(trtab)
				local range = (math.ceil(100*(tr.StartPos:Distance(tr.HitPos)*0.024))/100)
				if tr.HitSky then
					range = "-"
				else
					range = range.."m"
				end
				surface.SetTextColor( 255, 255, 255, 255 )
				surface.SetTextPos( (ScrW()*0.475), (ScrH()/1.85) )
				surface.SetFont("sw_digital")
				surface.DrawText( "Range: "..range )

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

	local giat = {}
	giat.Icon = Material("lvs/weapons/hmg.png")
	giat.Ammo = 450
	giat.Delay = 0.08
	giat.HeatRateUp = 0.15
	giat.HeatRateDown = 0.15
	giat.Attack = function( ent )
		local ID = self:LookupAttachment( "muzzle" )
		local Attachment = self:GetAttachment( ID )

		if not Attachment then return end

		local bullet = {}
		bullet.Src 	= Attachment.Pos
		bullet.Dir 	= Attachment.Ang:Forward()
		bullet.Spread 	= Vector(0.02,0.02,0.02)
		bullet.TracerName = "lvs_tracer_yellow"
		bullet.Force = 2600
		bullet.HullSize = 3
		bullet.EnableBallistics = true
		bullet.Damage = 75
		bullet.SplashDamage = 65
		bullet.SplashDamageRadius = 100
		bullet.Velocity = 20500
		bullet.Attacker 	= ent:GetDriver()
		MarnalHeliGun.Fire(ent, bullet, self)
		
		MarnalWS.Muzzle(Attachment.Pos,Attachment.Ang,nil)
		util.ScreenShake( Attachment.Pos, 0.5, 3, 0.5, 150, true, nil )

		ent:TakeAmmo( 1 )
	end
	giat.StartAttack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) or not IsValid( base.SNDTurret ) then return end
		base.SNDTurret:Play()
	end
	giat.FinishAttack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) or not IsValid( base.SNDTurret ) then return end
		base.SNDTurret:Stop()
	end
	giat.OnThink = function( ent, active )
		if not active then return end
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
		Angles:Normalize()

		local Pitch = math.Clamp( math.ApproachAngle( MarnalHeliGun.PoseDegrees(base, "pitch"), -Angles.p, 120*FrameTime() ), -30, 20)
		local Yaw = math.Clamp( math.ApproachAngle( MarnalHeliGun.PoseDegrees(base, "yaw"), Angles.y, 120*FrameTime() ), -125, 125 )

		if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
		MarnalHeliGun.SetPose(base, "yaw", Yaw )
		MarnalHeliGun.SetPose(base, "pitch", Pitch )
	end
	giat.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle" )
		local Attachment = base:GetAttachment( ID )
		if not Attachment then MarnalWS.StopXRay() return end
		local ID2 = base:LookupAttachment( "view" )
		local Attachment2 = base:GetAttachment( ID2 )
		if not Attachment2 then MarnalWS.StopXRay() return end

		local tr = util.TraceLine( {
			start = Attachment.Pos,
			endpos = Attachment.Pos + Attachment.Ang:Forward() * 500000,
			filter = base:GetCrosshairFilterEnts()
		} )

		local tr2 = util.TraceLine( {
			start = Attachment2.Pos,
			endpos = Attachment2.Pos + Attachment2.Ang:Forward() * 500000,
			filter = base:GetCrosshairFilterEnts()
		} )

		local Crosshair = tr.HitPos:ToScreen() 
		local Crosshair2 = tr2.HitPos:ToScreen() 
		base:PaintCrosshairOuter( Crosshair, colCrosshair )
		base:PaintCrosshairCenter( Crosshair, colCrosshair )
		base:LVSPaintHitMarker( Crosshair )

		if not ent:GetDriverSeat():GetThirdPersonMode() then
			if ply:lvsKeyDown("ZOOM") then
				local zoom_mat = MarnalWS.Material( "marnal/vehicules/sights/10dbb092/m_camera" )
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
				surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH(), 0 )
				base:PaintCrosshairSquare( Crosshair2, colCrosshair )
				base:PaintCrosshairCenter( Crosshair2, colCrosshair )

				trtab.start = Attachment2.Pos
				trtab.endpos = (Attachment2.Pos + Attachment2.Ang:Forward() * 900000)
				trtab.filter = self
				local tr = util.TraceLine(trtab)
				local range = (math.ceil(100*(tr.StartPos:Distance(tr.HitPos)*0.024))/100)
				if tr.HitSky then
					range = "-"
				else
					range = range.."m"
				end
				surface.SetTextColor( 255, 255, 255, 255 )
				surface.SetTextPos( (ScrW()*0.475), (ScrH()/1.85) )
				surface.SetFont("sw_digital")
				surface.DrawText( "Range: "..range )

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
	end
	giat.CalcView = function( ent, ply, pos, angles, fov, pod )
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
	MarnalHeliGun.Configure(giat, self, {attachment = "muzzle", camera = "view"})
	self:AddWeapon( giat, 2 )

	if preset.antiTank then
		local agm114 = {}
		local optic = AirSolOptic.New(self, "cam_pitch", Vector(122.5,0,130.29), 13.39)
		agm114.Icon = Material("lvs/weapons/missile.png")
		agm114.Ammo = #preset.antiTank * (preset.hellfireTopOnly and 2 or 4)
		agm114.Delay = self.MissileFireInterval
		agm114.HeatRateUp = 0
		agm114.HeatRateDown = 0
		agm114.Attack = function(ent)
			if CurTime() < (self.NextGuidedMissile or 0) then return end
			if ent:GetAI() or IsValid(self:GetNWEntity("Missile")) then return end

			local ammo = ent:GetAmmo()
			if ammo <= 0 or ammo > agm114.Ammo then return end
			local old = self.Missiles and self.Missiles[ammo]
			if not IsValid(old) then return end
			optic:Update(ent)
			local pos, ang = old:GetPos(), old:GetAngles()
			local missile = MarnalWS.Launch(self, ent, {
				kind = "missile",
				pos = pos,
				ang = ang,
				damage = 300,
				radius = 70,
				speed = 2983,
			})
			if not IsValid(missile) then return end
			optic:Guide(missile)

			self.NextGuidedMissile = CurTime() + self.MissileFireInterval
			self:SetNWEntity("Missile", missile)
			constraint.NoCollide(self, missile, 0, 0)
			MarnalWS.Muzzle(pos, ang, self)
			if IsValid(self.SNDMsl) then
				self.SNDMsl:PlayOnce(100 + math.cos(CurTime() + self:EntIndex() * 1337) * 5 + math.Rand(-1,1), 1)
			end
			old:Remove()
			self.Missiles[ammo] = nil
			ent:TakeAmmo(1)
		end
		agm114.OnThink = function(ent, active)
			if active then optic:Update(ent) end
		end
		agm114.HudPaint = function( ent, X, Y, ply )
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			optic:Update(ent)
			local tr = optic:Trace()
			local Crosshair = tr.HitPos:ToScreen()
			local Crosshair2 = Crosshair
			base:PaintCrosshairOuter( Crosshair, colCrosshair )
			base:PaintCrosshairCenter( Crosshair, colCrosshair )
			base:LVSPaintHitMarker( Crosshair )
	
			if not ent:GetDriverSeat():GetThirdPersonMode() then
				if ply:lvsKeyDown("ZOOM") then
					local zoom_mat = MarnalWS.Material( "marnal/vehicules/sights/10dbb092/m_camera" )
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
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH(), 0 )
					base:PaintCrosshairSquare( Crosshair2, colCrosshair )
					base:PaintCrosshairCenter( Crosshair2, colCrosshair )

					local range = (math.ceil(100*(tr.StartPos:Distance(tr.HitPos)*0.024))/100)
					if tr.HitSky then
						range = "-"
					else
						range = range.."m"
					end
					surface.SetTextColor( 255, 255, 255, 255 )
					surface.SetTextPos( (ScrW()*0.475), (ScrH()/1.85) )
					surface.SetFont("sw_digital")
					surface.DrawText( "Range: "..range )
	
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
		end
		agm114.CalcView = function(ent, ply, pos, angles, fov, pod)
			return optic:CalcView(ent, ply, pos, angles, fov, pod)
		end
		self:AddWeapon( agm114, 2 )
	end
end

function ENT:OnRemoved()
	MarnalWS.StopXRay(self)
end

ENT.MarnalThermalScene = function() MarnalWS.StartXRay() end
ENT.MarnalThermalScreen = XRayFX
function ENT:MarnalThermalReset()
	MarnalWS.StopXRay(nil, true)
end

ENT.MarnalHelicopterHUD = true

