-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_mi28/shared.lua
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
if SERVER then AddCSLuaFile("marnal_ws/sh_air_sol_optic.lua") end
local AirSolOptic = include("marnal_ws/sh_air_sol_optic.lua")

ENT.VehicleCategory = "Véhicules russes"
ENT.VehicleSubCategory = "Hélicoptères"
ENT.SubCategory = "Hélicoptères"
ENT.Base = "lvs_base_helicopter"

ENT.PrintName = "[LVS] MI-28NM"

ENT.Category = "Véhicules russes"

ENT.HudColor = Color(0,255,0,150)
ENT.HudThirdPerson = true

ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/marnal/vehicules/mrp/99623b8c5cf645aebd0699fc.mdl"

ENT.AITEAM = 1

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

--Pylons
ENT.Pylons = {
	Vector(82,71.9,68.35),
	Vector(82,-67,68.35),
	Vector(82,100.5,69.25),
	Vector(82,-95.4,69.25),
}
-- Hardpoint positions stay in the Mi-28 model's frame.
local projectileDirectory = "models/marnal/vehicules/mrp/mi28_projectiles/"
local b8 = {
	model = "models/marnal/vehicules/mrp/82d1630dd4ce730a8609caef.mdl",
	visual = projectileDirectory.."rocket_s8.mdl",
	visualOffset = Vector(12.5,0,0),
	muzzle = Vector(39,0,-10),
}
local khrizantema = {
	model = "models/marnal/vehicules/mrp/mi28_launchers/9m123_four_tube.mdl",
	firstTubeBodygroup = 1,
	visual = projectileDirectory.."khrizantema_9m123.mdl",
	visualOffset = Vector(24.5,0,0),
	tubes = { Vector(46,6.775,.645), Vector(46,-6.775,.645),
		Vector(46.1,6.775,-12.935), Vector(46.1,-6.775,-12.935) },
}
local khrizantemaTwin = {
	model = "models/marnal/vehicules/mrp/mi28_launchers/9m123_two_tube.mdl",
	visual = khrizantema.visual,
	visualOffset = khrizantema.visualOffset,
	firstTubeBodygroup = 1,
	tubes = { khrizantema.tubes[1], khrizantema.tubes[2] },
}
local iglaLauncher = {
	model = "models/marnal/vehicules/mrp/mi28_launchers/9m39_two_tube.mdl",
	firstTubeBodygroup = 1,
	visual = projectileDirectory.."igla_9m39.mdl",
	visualOffset = Vector(16.5,0,0),
	tubes = { Vector(32,4.94,-6.265), Vector(32,-4.29,-6.265) },
}

local iglaSingle = {
	model = "models/marnal/vehicules/mrp/mi28_launchers/9m39_one_tube.mdl",
	visual = iglaLauncher.visual,
	visualOffset = iglaLauncher.visualOffset,
	firstTubeBodygroup = 1,
	tubes = { iglaLauncher.tubes[1] },
}

ENT.WeaponLoadouts = {
	[1] = { inner = b8, outer = b8, rocketStations = {1, 3} },
	[2] = { inner = khrizantemaTwin, outer = b8, rocketStations = {3}, antiTank = {1, 2} },
	[3] = { inner = b8, outer = iglaLauncher, rocketStations = {1}, airToAir = {3, 4} },
	[4] = { inner = iglaLauncher, outer = iglaLauncher, airToAir = {1, 2, 3, 4} },
	[5] = { inner = khrizantema, outer = khrizantema, antiTank = {1, 2, 3, 4} },
	[6] = { inner = khrizantema, outer = iglaLauncher, antiTank = {1, 2}, airToAir = {3, 4} },
}
ENT.Loadouts = #ENT.WeaponLoadouts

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
	if self.FixedLoadout then return self.FixedLoadout end
	if self.WeaponLoadouts[index] then return index end
	return 1
end

local function rackAt(loadout, pylon)
	return pylon <= 2 and loadout.inner or loadout.outer
end

-- Pièces visibles d'un armement, dans le repère de l'appareil et à son angle : la même liste sert à l'appareil
-- (init.lua) et à l'aperçu du concessionnaire. slot : rang dans self.Pods.
function ENT:LoadoutParts(index)
	local loadout = self.WeaponLoadouts[self:ResolveLoadout(index)]
	local parts = {}
	for pylon, pos in ipairs(self.Pylons) do
		parts[pylon] = {slot = pylon, model = MarnalPackChemins.Model(rackAt(loadout, pylon).model), pos = pos}
	end
	return parts
end

local function missileSlot(stations, capacity, ammo)
	if ammo <= 0 or ammo > capacity then return end
	local fired = capacity - ammo
	local pylon = stations[1 + fired % #stations]
	return pylon, 1 + math.floor(fired / #stations)
end

if SERVER then
	for _, rack in ipairs({b8, khrizantema, iglaLauncher}) do
		local stem = string.StripExtension(rack.visual)
		for _, extension in ipairs({".mdl", ".vvd", ".dx90.vtx"}) do
			resource.AddFile(MarnalPackChemins.File(stem..extension))
		end
	end
	for _, rack in ipairs({khrizantema, khrizantemaTwin, iglaLauncher, iglaSingle}) do
		local stem = string.StripExtension(rack.model)
		for _, extension in ipairs({".mdl", ".vvd", ".dx90.vtx"}) do
			resource.AddFile(MarnalPackChemins.File(stem..extension))
		end
	end
	for _, material in ipairs({"m_9m123_launcher", "m_9m39_attach", "m_9m39_pylon", "m_9m39_tube"}) do
		local path = "materials/marnal/vehicules/weapons/00c213cb/"..material
		resource.AddFile(MarnalPackChemins.File(path..".vmt"))
		resource.AddFile(MarnalPackChemins.File(path..".vtf"))
	end
	for _, material in ipairs({"alloy", "band", "dark_tip", "graphite", "olive", "pale_olive"}) do
		resource.AddFile(MarnalPackChemins.File("materials/"..projectileDirectory..material..".vmt"))
	end
end

local function launchWithVisual(vehicle, weapon, config, rack)
	local projectile = MarnalWS.Launch(vehicle, weapon, config)
	if not IsValid(projectile) or not util.IsValidModel(MarnalPackChemins.Model(rack.visual)) then return projectile end

	-- The visible mesh follows the existing LVS projectile and its original collision model.
	local visual = ents.Create("prop_dynamic")
	if not IsValid(visual) then return projectile end
	visual:SetModel(MarnalPackChemins.Model(rack.visual))
	visual:SetPos(config.pos)
	visual:SetAngles(projectile:GetAngles())
	visual:Spawn()
	if not IsValid(visual) then return projectile end
	visual:Activate()
	visual:SetSolid(SOLID_NONE)
	visual:SetParent(projectile)
	visual:SetLocalPos(rack.visualOffset)
	visual:SetLocalAngles(angle_zero)
	projectile:DeleteOnRemove(visual)
	projectile:SetColor(Color(255,255,255,0))
	return projectile
end

local function markTubeEmpty(vehicle, rack, pylon, tube)
	local pod = vehicle.Pods and vehicle.Pods[pylon]
	if IsValid(pod) then
		pod:SetBodygroup(rack.firstTubeBodygroup + tube - 1, 1)
	end
end

ENT.EngineSounds = {
	{
		sound = "sw/mi28/mi28_rotor_loop_dist.wav",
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
		sound = "sw/mi28/mi28_rotor_loop_dist.wav",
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

function ENT:OnSetupDataTables()
	if self.FixedLoadout then
		self:AddDT("Int", "Loadout")
	else
		self:AddDT("Int", "Loadout", {
			KeyName = "loadout",
			Edit = { type = "Combo", values = loadoutChoices, order = 3, category = "Weapons" },
		})
	end

	self:AddDT( "Entity", "FuelTank" )
	self:AddDT( "Bool", "FLIR" )
	self:AddDT( "Entity", "GunnerSeat" )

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
	local loadout = self.WeaponLoadouts[self:ResolveLoadout(self:GetNWInt("Loadout"))]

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
			local pos = self:LocalToWorld(Vector(76,120 * side,95))
			if IsValid(self:CreateFlare(pos, lateral * side, 700)) then fired = fired + 1 end
		end
		if fired == 0 then return end

		self:SetMissileNoTarget(1)
		self:EmitSound("sw/misc/flr_"..math.random(1,3)..".wav")
		ent:TakeAmmo(fired)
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

	if loadout.rocketStations then
		local rockets = {}
		rockets.Icon = Material("lvs/weapons/missile.png")
		rockets.Ammo = 20 * #loadout.rocketStations * 2
		rockets.Delay = 0.35
		rockets.HeatRateUp = 0.32
		rockets.HeatRateDown = 0.24
		rockets.Attack = function(ent)
			local ammo = ent:GetAmmo()
			if ammo <= 0 or ammo > rockets.Ammo then return true end
			local fired = rockets.Ammo - ammo
			local side = fired % 2
			local stations = loadout.rocketStations
			local pylon = stations[1 + math.floor(fired / 2) % #stations]
			local muzzle = self.Pylons[pylon + side] + b8.muzzle
			local pos = self:LocalToWorld(muzzle + Vector(0,math.Rand(-7,7),math.Rand(-7,7)))
			local ang = self:GetAngles()
			local projectile = launchWithVisual(self, ent, {
				kind = "rocket",
				pos = pos,
				ang = ang + Angle(math.Rand(-1,1),math.Rand(-1,1),math.Rand(-1,1)),
				damage = 300,
				radius = 70,
				speed = 4088,
			}, b8)
			if not IsValid(projectile) then return true end

			MarnalWS.Muzzle(self:LocalToWorld(muzzle), ang, self)
			local sound = side == 0 and self.SNDRktL or self.SNDRktR
			if IsValid(sound) then
				sound:PlayOnce(100 + math.cos(CurTime() + self:EntIndex() * 1337) * 5 + math.Rand(-1,1), 1)
			end
			ent:TakeAmmo(1)
		end
		rockets.HudPaint = function( ent, X, Y, ply )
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

				local Pings = MarnalWS.RadarPings(self, radar.radius, "lvs")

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

				local color_red = colImpact
				local TargetPos = MarnalWS.RocketImpact(self, 4088):ToScreen()
				surface.DrawCircle( TargetPos.x, TargetPos.y, 1.5 , color_red )
				surface.SetDrawColor(0,255,0,255)

				surface.DrawLine( TargetPos.x-4, TargetPos.y-4,TargetPos.x-13, TargetPos.y-13 )
				surface.DrawLine( TargetPos.x+3, TargetPos.y-4,TargetPos.x+12, TargetPos.y-13 )
				surface.DrawLine( TargetPos.x+3, TargetPos.y+3,TargetPos.x+12, TargetPos.y+12 )
				surface.DrawLine( TargetPos.x-4, TargetPos.y+3,TargetPos.x-13, TargetPos.y+12 )
			end
		end
		self:AddWeapon(rockets)
	end

	if loadout.airToAir then
		local igla = {}
		igla.Icon = Material("lvs/weapons/missile.png")
		local stations = loadout.airToAir
		local rack = rackAt(loadout, stations[1])
		igla.Ammo = #stations * #rack.tubes
		igla.Delay = self.MissileFireInterval
		igla.HeatRateUp = 0
		igla.HeatRateDown = 0.5
		igla.Attack = function(ent)
			if CurTime() < (self.NextGuidedMissile or 0) then return end
			local target = self:GetClosestEnt()
			if not self:GetIsLocked() or not IsValid(target) then return end

			local pylon, tube = missileSlot(stations, igla.Ammo, ent:GetAmmo())
			if not pylon then return end
			local pos = self:LocalToWorld(self.Pylons[pylon] + rack.tubes[tube])
			local ang = self:GetAngles()
			local projectile = launchWithVisual(self, ent, {
				kind = "missile",
				pos = pos,
				ang = ang,
				damage = 2500,
				antiair = "igla",
				radius = 150,
				speed = 5840,
				target = target,
			}, rack)
			if not IsValid(projectile) then return end

			self.NextGuidedMissile = CurTime() + self.MissileFireInterval
			self:SetIsLocked(false)
			if self.TrackSND then self.TrackSND:Stop() end
			if self.LockSND then self.LockSND:Stop() end
			self:EmitSound("sw/rocket/tank_rocket_shot_"..math.random(1,3)..".wav")
			MarnalWS.Muzzle(pos, ang, self)
			markTubeEmpty(self, rack, pylon, tube)
			ent:SetHeat(1)
			ent:TakeAmmo(1)
		end
		igla.OnThink = function(ent, active)
			if active then self:Seeker() end
		end
		igla.OnSelect = function()
			self:SetSeekerDist(20000)
			self:SetSeekerAngle(15)
			self:SetLockTimer(1)
		end
		igla.HudPaint = function( ent, X, Y, ply )
			local startpos = self:GetPos()+self:GetUp()*50+self:GetForward()*150

			local tr = util.TraceLine( {
				start = startpos,
				endpos = startpos + self:GetAimVector():Angle():Forward() * 500000,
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

				local Pings = MarnalWS.RadarPings(self, radar.radius, "lvs")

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
			self:LVSPaintHitMarker( Crosshair )
		end
		self:AddWeapon(igla)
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

		local Pitch = math.Clamp( math.ApproachAngle( MarnalHeliGun.PoseDegrees(base, "pitch"), Angles.p, 120*FrameTime() ), -10, 40 )
		local Yaw = math.Clamp( math.ApproachAngle( MarnalHeliGun.PoseDegrees(base, "yaw"), -Angles.y, 120*FrameTime() ), -60, 60 )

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
				local zoom_mat = MarnalWS.Material( "marnal/vehicules/mi28/33f5f553/m_camera" )
				local X = ScrW() * 0.5
				local Y = ScrH() * 0.5
				surface.SetDrawColor( 255, 255, 255, 255 )
				surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
				surface.DrawTexturedRectRotated( X, Y, ScrW()*1.1, ScrH(), 0 )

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
				surface.SetTextColor( 2, 92, 35, 255 )
				surface.SetTextPos( (ScrW()*0.45), (ScrH()/4.025) )
				surface.SetFont("MI28_SPD")
				surface.DrawText( "дист: "..range )

				local kmh = math.Round(self:GetVelocity():Length() * 0.09144,0)
				surface.SetTextColor( 2, 92, 35, 255 )
				surface.SetTextPos( (ScrW()*0.3425), (ScrH()/4.025) )
				surface.SetFont("MI28_SPD")
				surface.DrawText( kmh )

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
				return view	
			else
				return self:LVSCalcView( ply, pos, ply:EyeAngles(), newfov, pod )
			end
		else
			return self:LVSCalcView( ply, pos, ply:EyeAngles(), newfov, pod )
		end
	end
	self:AddWeapon( flir, 2 )

	local cannon = {}
	cannon.Icon = Material("lvs/weapons/hmg.png")
	cannon.Ammo = 450
	cannon.Delay = 0.08
	cannon.HeatRateUp = 0.15
	cannon.HeatRateDown = 0.15
	cannon.Attack = function( ent )
		local ID = self:LookupAttachment( "muzzle" )
		local Attachment = self:GetAttachment( ID )

		if not Attachment then return end

		local bullet = {}
		bullet.Src 	= Attachment.Pos
		bullet.Dir 	= Attachment.Ang:Forward()
		bullet.Spread 	= Vector(0.02,0.02,0.02)
		bullet.EnableBallistics = true
		bullet.TracerName = "lvs_tracer_yellow"
		bullet.Force	= 2600
		bullet.HullSize 	= 3
		bullet.Damage	= 75
		bullet.SplashDamage = 65
		bullet.SplashDamageRadius = 100
		bullet.Velocity = 20500
		bullet.Attacker 	= ent:GetDriver()
		MarnalHeliGun.Fire(ent, bullet, self)

		MarnalWS.Muzzle(Attachment.Pos,Attachment.Ang,nil)
		util.ScreenShake( Attachment.Pos, 0.5, 3, 0.5, 150, true, nil )

		ent:TakeAmmo( 1 )
	end
	cannon.StartAttack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) or not IsValid( base.SNDBelt ) then return end
		base.SNDBelt:Play()
		if not IsValid( base ) or not IsValid( base.SNDTurret ) then return end
		base.SNDTurret:Play()
	end
	cannon.FinishAttack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) or not IsValid( base.SNDBelt ) then return end
		base.SNDBelt:Stop()
		if not IsValid( base ) or not IsValid( base.SNDTurret ) then return end
		base.SNDTurret:Stop()

		if not IsValid( base.SNDTurretStop ) then return end
		base.SNDTurretStop:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
	end
	cannon.OnThink = function( ent, active )
		if not active then return end
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
		Angles:Normalize()

		local Pitch = math.Clamp( math.ApproachAngle( MarnalHeliGun.PoseDegrees(base, "pitch"), Angles.p, 120*FrameTime() ), -10, 40 )
		local Yaw = math.Clamp( math.ApproachAngle( MarnalHeliGun.PoseDegrees(base, "yaw"), -Angles.y, 120*FrameTime() ), -60, 60 )

		if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
		MarnalHeliGun.SetPose(base, "yaw", Yaw )
		MarnalHeliGun.SetPose(base, "pitch", Pitch )
	end
	cannon.HudPaint = function( ent, X, Y, ply )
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
				local zoom_mat = MarnalWS.Material( "marnal/vehicules/mi28/33f5f553/m_camera" )
				local X = ScrW() * 0.5
				local Y = ScrH() * 0.5
				surface.SetDrawColor( 255, 255, 255, 255 )
				surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
				surface.DrawTexturedRectRotated( X, Y, ScrW()*1.1, ScrH(), 0 )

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
				surface.SetTextColor( 2, 92, 35, 255 )
				surface.SetTextPos( (ScrW()*0.45), (ScrH()/4.025) )
				surface.SetFont("MI28_SPD")
				surface.DrawText( "дист: "..range )

				local kmh = math.Round(self:GetVelocity():Length() * 0.09144,0)
				surface.SetTextColor( 2, 92, 35, 255 )
				surface.SetTextPos( (ScrW()*0.3425), (ScrH()/4.025) )
				surface.SetFont("MI28_SPD")
				surface.DrawText( kmh )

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
	cannon.CalcView = function( ent, ply, pos, angles, fov, pod )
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
				return view	
			else
				return self:LVSCalcView( ply, pos, ply:EyeAngles(), newfov, pod )
			end
		else
			return self:LVSCalcView( ply, pos, ply:EyeAngles(), newfov, pod )
		end
	end
	MarnalHeliGun.Configure(cannon, self, {attachment = "muzzle", camera = "view"})
	self:AddWeapon( cannon, 2 )

	if loadout.antiTank then
		local atgm = {}
		local optic = AirSolOptic.New(self, "camera", Vector(295.53,2.64,60.93), 6.27)
		atgm.Icon = Material("lvs/weapons/missile.png")
		local stations = loadout.antiTank
		local rack = rackAt(loadout, stations[1])
		atgm.Ammo = #stations * #rack.tubes
		atgm.Delay = self.MissileFireInterval
		atgm.HeatRateUp = 0
		atgm.HeatRateDown = 0
		atgm.Attack = function(ent)
			if CurTime() < (self.NextGuidedMissile or 0) then return end
			if ent:GetAI() or IsValid(self:GetNWEntity("Missile")) then return end

			local pylon, tube = missileSlot(stations, atgm.Ammo, ent:GetAmmo())
			if not pylon then return end
			local pos = self:LocalToWorld(self.Pylons[pylon] + rack.tubes[tube])
			local ang = self:GetAngles()
			optic:Update(ent)
			local missile = launchWithVisual(self, ent, {
				kind = "missile",
				pos = pos,
				ang = ang,
				damage = 300,
				radius = 70,
				speed = 2983,
			}, rack)
			if not IsValid(missile) then return end
			optic:Guide(missile)

			self.NextGuidedMissile = CurTime() + self.MissileFireInterval
			self:SetNWEntity("Missile", missile)
			constraint.NoCollide(self, missile, 0, 0)
			MarnalWS.Muzzle(pos, ang, self)
			if IsValid(self.SNDMsl) then
				self.SNDMsl:PlayOnce(100 + math.cos(CurTime() + self:EntIndex() * 1337) * 5 + math.Rand(-1,1), 1)
			end
			markTubeEmpty(self, rack, pylon, tube)
			ent:TakeAmmo(1)
		end
		atgm.OnThink = function(ent, active)
			if active then optic:Update(ent) end
		end
		atgm.HudPaint = function( ent, X, Y, ply )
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
					local zoom_mat = MarnalWS.Material( "marnal/vehicules/mi28/33f5f553/m_camera" )
					local X = ScrW() * 0.5
					local Y = ScrH() * 0.5
					surface.SetDrawColor( 255, 255, 255, 255 )
					surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
					surface.DrawTexturedRectRotated( X, Y, ScrW()*1.1, ScrH(), 0 )

					local range = (math.ceil(100*(tr.StartPos:Distance(tr.HitPos)*0.024))/100)
					if tr.HitSky then
						range = "-"
					else
						range = range.."m"
					end
					surface.SetTextColor( 2, 92, 35, 255 )
					surface.SetTextPos( (ScrW()*0.45), (ScrH()/4.025) )
					surface.SetFont("MI28_SPD")
					surface.DrawText( "дист: "..range )

					local kmh = math.Round(self:GetVelocity():Length() * 0.09144,0)
					surface.SetTextColor( 2, 92, 35, 255 )
					surface.SetTextPos( (ScrW()*0.3425), (ScrH()/4.025) )
					surface.SetFont("MI28_SPD")
					surface.DrawText( kmh )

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
			
				local Pings = MarnalWS.RadarPings(self, radar.radius, "lvs")
			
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
		atgm.CalcView = function(ent, ply, pos, angles, fov, pod)
			return optic:CalcView(ent, ply, pos, angles, fov, pod)
		end
		self:AddWeapon( atgm, 2 )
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

