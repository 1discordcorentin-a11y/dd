-- oink.industries
-- lua source: addons/marnal_base_tfa/lua/effects/tfa_shell/init.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
EFFECT.Velocity = {120, 160}
EFFECT.VelocityRand = {-15, 40}
EFFECT.VelocityAngle = Vector(1,1,10)
EFFECT.VelocityRandAngle = Vector(10,10,5)

local modelReplaceLookup = {
	["models/hdweapons/rifleshell.mdl"] = "models/tfa/rifleshell.mdl",
	["models/hdweapons/rifleshell_hd.mdl"] = "models/tfa/rifleshell.mdl",
	["models/weapons/rifleshell_hd.mdl"] = "models/tfa/rifleshell.mdl",
	["models/hdweapons/shell.mdl"] = "models/tfa/pistolshell.mdl",
	["models/hdweapons/shell_hd.mdl"] = "models/tfa/pistolshell.mdl",
	["models/weapons/shell_hd.mdl"] = "models/tfa/pistolshell.mdl",
	["models/hdweapons/shotgun_shell.mdl"] = "models/tfa/shotgunshell.mdl",
	["models/hdweapons/shotgun_shell_hd.mdl"] = "models/tfa/shotgunshell.mdl",
	["models/weapons/shotgun_shell_hd.mdl"] = "models/tfa/shotgunshell.mdl",
}

EFFECT.ShellPresets = {
	["sniper"] = {"models/tfa/rifleshell.mdl", math.pow(0.487 / 1.236636, 1 / 3), 90}, --1.236636 is shell diameter, then divide base diameter into that for 7.62x54mm
	["rifle"] = {"models/tfa/rifleshell.mdl", math.pow(0.4709 / 1.236636, 1 / 3), 90}, --1.236636 is shell diameter, then divide base diameter into that for standard nato rifle
	["pistol"] = {"models/tfa/pistolshell.mdl", math.pow(0.391 / 0.955581, 1 / 3), 90}, --0.955581 is shell diameter, then divide base diameter into that for 9mm luger
	["smg"] = {"models/tfa/pistolshell.mdl", math.pow(.476 / 0.955581, 1 / 3), 90}, --.45 acp
	["shotgun"] = {"models/tfa/shotgunshell.mdl", 1, 90}
}

EFFECT.SoundFiles = {Sound(")player/pl_shell1.wav"), Sound(")player/pl_shell2.wav"), Sound(")player/pl_shell3.wav")}
EFFECT.SoundFilesSG = {Sound(")weapons/fx/tink/shotgun_shell1.wav"), Sound(")weapons/fx/tink/shotgun_shell2.wav"), Sound(")weapons/fx/tink/shotgun_shell3.wav")}
EFFECT.SoundLevel = {45, 55}
EFFECT.SoundPitch = {80, 120}
EFFECT.SoundVolume = {0.85, 0.95}
EFFECT.LifeTime = 15
EFFECT.FadeTime = 0.5
EFFECT.SmokeTime = {3, 3}
EFFECT.SmokeParticle = "tfa_ins2_weapon_shell_smoke"
local cv_eject
local cv_life
local upVec = Vector(0,0,1)

local LOOK_INTERVAL = 0.2 -- seconds between two looks at the light and at the movement of a casing
local CurTime = CurTime
local lightProbe, smokeLight, shared = Vector(), Vector(), Vector()

function EFFECT:ComputeSmokeLighting()
	if not IsValid(self.PCFSmoke) then return end -- the game may end it early
	local x, y, z = self:GetPos():Unpack()
	lightProbe:SetUnpacked(x, y, z + 2)
	local r, g, b = render.ComputeLighting(lightProbe, upVec):Unpack()
	local clamp = TFA.Particles.SmokeLightingClamp
	local fraction = math.Clamp((r + g + b) / 3, 0, clamp) / clamp
	local minX, minY, minZ = TFA.Particles.SmokeLightingMin:Unpack()
	local maxX, maxY, maxZ = TFA.Particles.SmokeLightingMax:Unpack()
	smokeLight:SetUnpacked(minX + (maxX - minX) * fraction, minY + (maxY - minY) * fraction, minZ + (maxZ - minZ) * fraction)
	self.PCFSmoke:SetControlPoint(1, smokeLight)
	self.NextSmokeLighting = CurTime() + LOOK_INTERVAL
end

function EFFECT:Init(data)
	self.IsTFAShell = true

	if not cv_eject then
		cv_eject = GetConVar("cl_tfa_fx_ejectionsmoke")
	end

	if not cv_life then
		cv_life = GetConVar("cl_tfa_fx_ejectionlife")
	end

	if cv_life then
		self.LifeTime = cv_life:GetFloat()
	end

	self.StartTime = CurTime()

	if cv_eject:GetBool() then
		self.SmokeDeath = self.StartTime + math.Rand(self.SmokeTime[1], self.SmokeTime[2])
	else
		self.SmokeDeath = -1
	end

	self.WeaponEnt = data:GetEntity()
	if not IsValid(self.WeaponEnt) then return end
	self.WeaponEntOG = self.WeaponEnt
	if self.WeaponEntOG.LuaShellEffect and self.WeaponEntOG.LuaShellEffect == "" then return end
	self.Attachment = data:GetAttachment()
	local owent = self.WeaponEnt:GetOwner()

	if self.LifeTime <= 0 or not IsValid(owent) then
		self.StartTime = -1000
		self.SmokeDeath = -1000

		return
	end

	if owent:IsPlayer() and owent == GetViewEntity() and not owent:ShouldDrawLocalPlayer() then
		self.WeaponEnt = self.WeaponEnt.OwnerViewModel
		if not IsValid(self.WeaponEnt) then return end
	end

	local model, scale = self:FindModel(self.WeaponEntOG)
	model = self.WeaponEntOG:GetStatL("ShellModel") or self.WeaponEntOG:GetStatL("LuaShellModel") or model
	model = modelReplaceLookup[model] or model
	scale = self.WeaponEntOG:GetStatL("ShellScale") or self.WeaponEntOG:GetStatL("LuaShellScale") or scale

	if model:lower():find("shotgun") then
		self.Shotgun = true
	end

	self:SetModel(MarnalPackChemins.Model(model))
	self:SetModelScale(scale, 0)
	self:SetPos(data:GetOrigin())
	local owang = owent:EyeAngles()
	self:SetAngles(owang)
	self:SetRenderMode(RENDERMODE_TRANSALPHA)
	self:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
	local mins, maxs = self:OBBMins(), self:OBBMaxs()
	self:SetCollisionBounds(mins, maxs)
	self:PhysicsInitBox(mins, maxs)
	-- thrown out of the weapon, a little along the aim, with the speed of the shooter
	local dx, dy, dz = data:GetNormal():Unpack()
	local fx, fy, fz = owang:Forward():Unpack()
	local ox, oy, oz = owent:GetVelocity():Unpack()
	local out, along = math.Rand(self.Velocity[1], self.Velocity[2]), math.Rand(self.VelocityRand[1], self.VelocityRand[2])
	local vx, vy, vz = dx * out + fx * along + ox, dy * out + fy * along + oy, dz * out + fz * along + oz

	local physObj = self:GetPhysicsObject()

	if physObj:IsValid() then
		physObj:SetDamping(0.1, 1)
		physObj:SetMass(5)
		physObj:SetMaterial("gmod_silent")
		shared:SetUnpacked(vx, vy, vz)
		physObj:SetVelocity(shared)
		-- it turns with its speed towards the left of the weapon, plus a random part
		local rx, ry, rz = self.WeaponEnt:GetRight():Unpack()
		local left = -(vx * rx + vy * ry + vz * rz)
		local half = math.sqrt(vx * vx + vy * vy + vz * vz) * 0.5
		local ax, ay, az = self.VelocityAngle:Unpack()
		local bx, by, bz = self.VelocityRandAngle:Unpack()
		shared:SetUnpacked(left * ax + math.Rand(-1, 1) * half * bx, left * ay + math.Rand(-1, 1) * half * by, left * az + math.Rand(-1, 1) * half * bz)
		physObj:AddAngleVelocity(shared)
	end

	local ss = self.WeaponEntOG:GetStatL("ShellSound") or self.WeaponEntOG:GetStatL("LuaShellSound")

	if ss then
		self.ImpactSound = ss
	else
		self.ImpactSound = self.Shotgun and self.SoundFilesSG[math.random(1, #self.SoundFiles)] or self.SoundFiles[math.random(1, #self.SoundFiles)]
	end

	self.Dies = self.StartTime + self.LifeTime
	self.NextLook = self.StartTime + LOOK_INTERVAL
	self.setup = true
end

function EFFECT:FindModel(wep)
	if not IsValid(wep) then return unpack(self.ShellPresets["rifle"]) end
	local ammotype = (wep.Primary.Ammo or wep:GetPrimaryAmmoType()):lower()
	local guntype = (wep.Type or wep:GetHoldType()):lower()

	if guntype:find("sniper") or ammotype:find("sniper") or guntype:find("dmr") then
		return unpack(self.ShellPresets["sniper"])
	elseif guntype:find("rifle") or ammotype:find("rifle") then
		return unpack(self.ShellPresets["rifle"])
	elseif ammotype:find("pist") or guntype:find("pist") then
		return unpack(self.ShellPresets["pistol"])
	elseif ammotype:find("smg") or guntype:find("smg") then
		return unpack(self.ShellPresets["smg"])
	elseif ammotype:find("buckshot") or ammotype:find("shotgun") or guntype:find("shot") then
		return unpack(self.ShellPresets["shotgun"])
	end

	return unpack(self.ShellPresets["rifle"])
end

function EFFECT:BounceSound()
	sound.Play(self.ImpactSound, self:GetPos(), math.Rand(self.SoundLevel[1], self.SoundLevel[2]), math.Rand(self.SoundPitch[1], self.SoundPitch[2]), math.Rand(self.SoundVolume[1], self.SoundVolume[2]))
end

function EFFECT:PhysicsCollide(data)
	if self:WaterLevel() > 0 then return end

	if TFA.GetEJSmokeEnabled() and not self.PCFSmoke and CurTime() < self.SmokeDeath then
		self.PCFSmoke = CreateParticleSystem(self, self.SmokeParticle, self:GetAttachment(1) ~= nil and PATTACH_POINT_FOLLOW or PATTACH_ABSORIGIN_FOLLOW, 1)
		if IsValid(self.PCFSmoke) then
			self:ComputeSmokeLighting()
			self.PCFSmoke:StartEmission()
		else
			self.PCFSmoke = nil
		end
	end

	if data.Speed > 60 then
		self:BounceSound()
		local impulse = (data.OurOldVelocity - 2 * data.OurOldVelocity:Dot(data.HitNormal) * data.HitNormal) * 0.33
		local phys = self:GetPhysicsObject()

		if phys:IsValid() then
			phys:ApplyForceCenter(impulse)
		end
	end
end

function EFFECT:Think()
	local self2 = self:GetTable()
	local now = CurTime()
	if not self2.setup or now > self2.Dies then return false end

	if self2.PCFSmoke then
		if now > self2.SmokeDeath then
			if IsValid(self2.PCFSmoke) then self2.PCFSmoke:StopEmission() end
			self2.PCFSmoke = nil
		elseif now >= self2.NextSmokeLighting and not self2.Still then -- the light does not change where it came to rest
			self:ComputeSmokeLighting()
		end
	end

	if self2.WaterSplashed or self2.Still then return true end

	if now >= self2.NextLook then
		self2.NextLook = now + LOOK_INTERVAL
		local phys = self:GetPhysicsObject()
		self2.Still = phys:IsValid() and phys:IsAsleep() -- a casing at rest will not reach the water any more
	end

	if self:WaterLevel() > 0 then
		self2.WaterSplashed = true
		local ef = EffectData()
		ef:SetOrigin(self:GetPos())
		ef:SetScale(1)
		util.Effect("watersplash", ef)
	end

	return true
end

local shellColor = Color(255, 255, 255, 255)

function EFFECT:Render()
	local self2 = self:GetTable()
	if not self2.setup then return end
	local left = (self2.Dies - CurTime()) / self2.FadeTime

	if left < 1 then
		shellColor.a = math.max(left, 0) * 255
		self:SetColor(shellColor)
	end

	self:SetupBones()
	self:DrawModel()
end

hook.Add("EntityEmitSound", "TFA_BlockShellScrapeSound", function(sndData)
	if IsValid(sndData.Entity) and sndData.Entity.IsTFAShell and sndData.SoundName:find("scrape") then
		return false
	end
end)
