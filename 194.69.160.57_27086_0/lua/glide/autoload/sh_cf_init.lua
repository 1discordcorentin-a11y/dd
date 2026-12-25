-- oink.industries
-- lua source: lua/glide/autoload/sh_cf_init.lua
AddCSLuaFile()

Glide.AddInputAction("land_controls", "use_nitrous", KEY_LALT)
Glide.AddInputAction("land_controls", "switch_siren", KEY_SEMICOLON)

local ALLOWED_CLASSES = {
	'base_glide_car',
	'base_glide_bike',
	'base_glide_tank',
	'base_glide_motorcycle',
}

local SUBCLASSES_CLASSES = {
	'base_glide_motorcycle',
	'base_glide_tank',
}

local function createCV(name, default, min, max, flags, description)
	if CLIENT then
		return CreateClientConVar(name, default, game.SinglePlayer(), false, description, min or 0, max or 1)
	else
		return CreateConVar(name, default, flags or { FCVAR_REPLICATED }, description, min or 0, max or 1) 
	end
end

local TOGGLE_NITROUS = CreateConVar("glide_cf_nitrous_toggle", 1,  { FCVAR_REPLICATED }, "Toggle nitrous on/off.", 0, 1)
local NITROUS_POWER = CreateConVar("glide_cf_nitrous_power", 2,  {FCVAR_REPLICATED }, "The power multiplier for nitrous.", 1, 10)
local NITROUS_DEPLETION_RATE = CreateConVar("glide_cf_nitrous_depletion_rate", 0.5,  { FCVAR_REPLICATED }, "The rate at which nitrous depletes when in use.", 0.01, 1)
local NITROUS_REGEN_RATE = CreateConVar("glide_cf_nitrous_regen_rate", 0.1,  { FCVAR_REPLICATED }, "The rate at which nitrous regenerates when not in use.", 0.01, 1)
local NITROUS_REGEN_DELAY = CreateConVar("glide_cf_nitrous_regen_delay", 2,  { FCVAR_REPLICATED }, "The delay before nitrous starts regenerating after use.", 0.1, 10)
local NITROUS_BURST = CreateConVar("glide_cf_nitrous_burst", 0,  { FCVAR_REPLICATED }, "Enable nitrous burst mode.", 0, 1)
local NITROUS_SETTING_OVERRIDE = CreateConVar("glide_cf_nitrous_setting_override", 0,  { FCVAR_REPLICATED }, "When enabled, Server nitrous settings will apply to all cars and cannot be changed until disabled.", 0, 1)

local CUSTOM_BACKFIRE = CreateClientConVar("glide_cf_custom_backfire", 1, true, false, "Enable custom backfire script and logic. Only works for vehicles that supports backfires.")
local DAMAGE_SIREN = CreateClientConVar("glide_cf_damage_siren", 1, true, false, "Change siren pitch for damaged vehicles.")
local SIRENS_DONT_SYNC = CreateClientConVar("glide_cf_sirens_dont_sync", 1, true, false, "Disable sirens from syncing between vehicles.")
local TOGGLE_HEALTH_BAR = CreateClientConVar("glide_cf_toggle_health_bar", 1, true, false, "Enable health bar.")
local CRITICAL_DAMAGE_NOTIFICATION = CreateClientConVar("glide_cf_critical_damage_notification", 1, true, false, "Enable critical damage notification.")
local CRITICAL_DAMAGE_MUTE = CreateClientConVar("glide_cf_critical_damage_mute", 0, true, false, "Mute critical damage sound.")
local TAILLIGHT_EFFECTS = CreateClientConVar("glide_cf_nitrous_taillight_effects", 0, true, false, "Enable taillight effects when nitrous is in use.")

local PITCH_MULTIPLIER = 0.2 -- multiplier for pitch when nitrous in use :^)
local NITROUS_COLOR = Color(35, 204, 255)
local BACKFIRE_COLOR = Color(255, 190, 100)
local BACKFIRE_MIN_RPM_FRACTION = 0.45
local DEFAULT_EXHAUST_ANG = Angle()

local clmp = math.Clamp

local STARTSOUND = "glide_nitrous/nitrous_burst.wav"
local LOOPINGSOUND = "glide_nitrous/nitrous_active.wav"
local ENDSOUND = "glide_nitrous/nitrous_activation_whine.wav"
local EMPTYSOUND = "glide_nitrous/nitrous_empty.wav"

local READYBURSTSOUND = "glide_nitrous/nitrous_burst/ready/ready.wav"

--THESE SOUNDS MUST BE A TABLE
local STARTBURSTSOUND = {
	"glide_nitrous/nitrous_burst/start1.wav",
	"glide_nitrous/nitrous_burst/start2.wav",
	"glide_nitrous/nitrous_burst/start3.wav",
	"glide_nitrous/nitrous_burst/start4.wav",
	"glide_nitrous/nitrous_burst/start5.wav",
	"glide_nitrous/nitrous_burst/start6.wav",
	"glide_nitrous/nitrous_burst/start7.wav",
	"glide_nitrous/nitrous_burst/start8.wav"
}
local STARTBURSTANNOTATIONSOUND = {
	"glide_nitrous/nitrous_burst/annotation/startannotation1a.wav",
	"glide_nitrous/nitrous_burst/annotation/startannotation2a.wav",
	"glide_nitrous/nitrous_burst/annotation/startannotation3a.wav",
	"glide_nitrous/nitrous_burst/annotation/startannotation4a.wav",
	"glide_nitrous/nitrous_burst/annotation/startannotation5a.wav",
	"glide_nitrous/nitrous_burst/annotation/startannotation6a.wav",
	"glide_nitrous/nitrous_burst/annotation/startannotation7a.wav",
	"glide_nitrous/nitrous_burst/annotation/startannotation8a.wav",
	"glide_nitrous/nitrous_burst/annotation/startannotation9a.wav",
	"glide_nitrous/nitrous_burst/annotation/startannotation10a.wav"
}

local CRITICALDAMAGESOUND = "glide_healthbar/criticaldamage.wav"

if SERVER then
	util.AddNetworkString("glide_cf_update_convar")
	util.AddNetworkString("cfnitrouscolor")
	util.AddNetworkString("cfbackfire")

	function updateConvar(convarName, convarValue)
		local convar = GetConVar(convarName)
		if not convar then return end

		convar:SetString(convarValue)
	end

	net.Receive("glide_cf_update_convar", function(len, ply)
		if not ply:IsSuperAdmin() then return end

		local convarName = net.ReadString()
		local convarValue = net.ReadString()

		local isGlideCFCvar = string.match(string.sub(convarName, 1, 9), "glide_cf_")
		if not isGlideCFCvar then return end

		updateConvar(convarName, convarValue)
	end)
end

local function returnIsBurst(self)
	local result
	if NITROUS_SETTING_OVERRIDE:GetBool() then
		result = NITROUS_BURST:GetBool()
	else
		if self.NitrousBurst ~= nil then
			result = self.NitrousBurst
		else
			result = NITROUS_BURST:GetBool()
		end
	end

	return result
end

local function getNitrousAmount(self)
	local remainingAmount = self:GetNWFloat('NitrousAmount')
	local isInUse = self:GetNWBool('NitrousInUse')

	local dt = FrameTime()

	-- a vehicle could've overridden the static values :^)
	local depRate = (NITROUS_SETTING_OVERRIDE:GetBool() and NITROUS_DEPLETION_RATE:GetFloat()) or (self.NitrousDepletionRate or NITROUS_DEPLETION_RATE:GetFloat())
	local regRate = (NITROUS_SETTING_OVERRIDE:GetBool() and NITROUS_REGEN_RATE:GetFloat()) or (self.NitrousRegenRate or NITROUS_REGEN_RATE:GetFloat())
	local regDelay = (NITROUS_SETTING_OVERRIDE:GetBool() and NITROUS_REGEN_DELAY:GetFloat()) or (self.NitrousRegenDelay or NITROUS_REGEN_DELAY:GetFloat())

	return clmp(remainingAmount + ((isInUse and -((depRate / 2) * dt)) or ((CurTime() - self._nitrousLastUse > regDelay and ((regRate / 2) * dt)) or 0)), 0, 1)
end

local function canUseNitrous(self, used)
	local isBurst = returnIsBurst(self)
	
	local inUse = self:GetNWBool('NitrousInUse')
	local nitrousAmount = self:GetNWFloat('NitrousAmount')
	
	if isBurst and nitrousAmount < 1 then return false end
	if not inUse and nitrousAmount <= 0 then return false end
	
	return true
end

function CFtoggleNitrous(self, bool, force)
	if self.NitrousEnabled == false then return end

	local inUse = self:GetNWBool("NitrousInUse")
	if bool == inUse then return end

	local emptysound = self.NitrousEmptySound or EMPTYSOUND

	local allowedToUse = force or canUseNitrous(self, bool)
	if not allowedToUse then return false end

	self._nitrousLastUse = CurTime()
	self:SetNWBool("NitrousInUse", bool)

	local minTorque, maxTorque = self:GetMinRPMTorque(), self:GetMaxRPMTorque()
	local forwardTractionMax = self:GetForwardTractionMax()
	local sideTractionMin, sideTractionMax = self:GetSideTractionMin(), self:GetSideTractionMax()

	local pwr = (NITROUS_SETTING_OVERRIDE:GetBool() and NITROUS_POWER:GetInt()) or (self.NitrousPower or NITROUS_POWER:GetInt())

	if bool then
		self.ogMinRPMTorque = minTorque
		self.ogMaxRPMTorque = maxTorque
		self.ogForwardTractionMax = forwardTractionMax
	end

	self:SetMinRPMTorque((bool and minTorque * pwr) or (self.ogMinRPMTorque or minTorque / pwr))
	self:SetMaxRPMTorque((bool and maxTorque * pwr) or (self.ogMaxRPMTorque or maxTorque / pwr))

	self:SetForwardTractionMax((bool and forwardTractionMax * pwr) or (self.ogForwardTractionMax or forwardTractionMax / pwr))

	-- self:SetSideTractionMin((bool and sideTractionMin * pwr) or sideTractionMin / pwr)
	-- self:SetSideTractionMax((bool and sideTractionMax * pwr) or sideTractionMax / pwr)

	-- UV spikestrips support,
	-- We only update wheel params IF they're not bursted, otherwise it will reset the traction before they're reinflated :^)

	local canUpdateWheels = true 

	for _, v in pairs(self.wheels) do
		if v.bursted then canUpdateWheels = false break end
	end

	if canUpdateWheels then self:UpdateWheelParameters() end

	return true
end

if CLIENT then
	cffunctions = true

	net.Receive("cfbackfire", function()
		local ent = net.ReadEntity()
		local minRPMFraction = net.ReadFloat()
		local r = net.ReadInt(9)
		local g = net.ReadInt(9)
		local b = net.ReadInt(9)

		if IsValid(ent) then
			ent.BackfireMinRPMFraction = minRPMFraction
			ent.BackfireColor = Color(r, g, b)
		end
	end)

	net.Receive("cfnitrouscolor", function()
		local ent = net.ReadEntity()
		local r = net.ReadInt(9)
		local g = net.ReadInt(9)
		local b = net.ReadInt(9)
		local NitrousBurst = net.ReadBool()
		local NitrousEnabled = net.ReadBool()

		if IsValid(ent) then
			ent.NitrousColor = Color(r, g, b)
			ent.NitrousBurst = NitrousBurst
			ent:SetNWBool('NitrousEnabled', NitrousEnabled)
		end
	end)

	local size, x, y
	local nitrousAmount, hp = 0.1, 0.1

	local userInformed = false
	local userDepletionInformed = false
	local userCriticalDamageInformed = true
	local userBurstNitrousReadyInformed = true	
	
	local function CFDamageSiren(ent)

		if not DAMAGE_SIREN:GetBool() then return end

		ent.damagedsirenpitch = math.random(50, 95)
		ent.damagedhornpitch = math.random(50, 95)

		if ent.sirendamagedtimer then return end

		ent.sirendamagedtimer = true
		local delay = math.random(1, 10)

		timer.Create("CFDamageSiren" .. ent:EntIndex(), delay, 0, function()
			if not IsValid(ent) then
				timer.Remove("CFDamageSiren" .. ent:EntIndex())
			end

			ent.damagedsirenpitch = math.random(50, 95)
			ent.damagedhornpitch = math.random(50, 95)

			local delay = math.random(1, 10)
			timer.Adjust("CFDamageSiren" .. ent:EntIndex(), delay)
		end)
	end

	local function CFFixSiren(ent)
		ent.sirendamagedtimer = nil
		ent.damagedsirenpitch = nil
		ent.damagedhornpitch = nil

		if timer.Exists("CFDamageSiren" .. ent:EntIndex()) then
			timer.Remove("CFDamageSiren" .. ent:EntIndex())
		end

		if ent.sounds and ent.sounds.siren then
			ent.sounds.siren:ChangePitch(100)
		end

		if ent.sounds and ent.sounds.horn then
			ent.sounds.horn:ChangePitch(100)
		end
	end

	local function init(ent)
		if not ent.IsGlideVehicle then return end
		if not table.HasValue(ALLOWED_CLASSES, ent.BaseClass.ClassName) then return end
		-- PrintTable(ent.stream)

		local oldSoundChange = ent.OnUpdateSounds
		local oldExhaustPop = ent.DoExhaustPop
		local oldParticleThink = ent.OnUpdateMisc
		local oldInputHandler = ent.OnSeatInput
		local glideBaseClass = ent.BaseClass
		local oldHUDDraw = ent.DrawVehicleHUD

		local startsound = ent.NitrousStartSound or STARTSOUND
		local loopingsound = ent.NitrousLoopingSound or LOOPINGSOUND
		local endsound = ent.NitrousEndSound or ENDSOUND

		local startburstsound = ent.NitrousStartBurstSound and ent.NitrousStartBurstSound[math.random(1, #ent.NitrousStartBurstSound)] or STARTBURSTSOUND[math.random(1, #STARTBURSTSOUND)]
		local startburstannotationsound = ent.NitrousStartBurstAnnotationSound and ent.NitrousStartBurstAnnotationSound[math.random(1, #ent.NitrousStartBurstAnnotationSound)] or STARTBURSTANNOTATIONSOUND[math.random(1, #STARTBURSTANNOTATIONSOUND)]

		local snd = ent:CreateLoopingSound("nitrousActive", loopingsound, 70, ent)
		snd:PlayEx(0, 100)

		local vehiclePitch = 0
		local vehiclePitchTween = 0

		--Until Styled makes the siren not sync with each other, this shall remain
		if SIRENS_DONT_SYNC:GetBool() then
			local difference = math.random()
			ent.SirenCycle = ent.SirenCycle * (0.95 + math.random() * 0.1)
		end

		local lerpedAmounts = {
			nitrousAmount = 0.1,
			hp = 0.1,
		}

		ent._usesSubclass = table.HasValue(SUBCLASSES_CLASSES, glideBaseClass.ClassName)

		local function onNitrous(self, bool)
			local pitchmultiplier = self.NitrousPitchMultiplier or PITCH_MULTIPLIER

			if self.stream and bool ~= (self._pitchChanged or false) then
				-- print(self.stream._changed)
				self._pitchChanged = bool
				vehiclePitch = (bool and vehiclePitch + pitchmultiplier) or vehiclePitch - pitchmultiplier
			end

			if not bool and not ent._lastUseNitrous then return end

			if not ent.sounds.nitrousActive then
				ent:CreateLoopingSound("nitrousActive", loopingsound, 70, ent)
				ent.sounds.nitrousActive:PlayEx(0, 100)
			end

			ent.sounds.nitrousActive:ChangeVolume((bool and 1 or 0))

			local burst = returnIsBurst(ent)

			if ent._lastUseNitrous ~= bool and bool then
				if burst then
					ent:EmitSound(startburstsound, 75, 100, 1)
					ent:EmitSound(startburstannotationsound, 75, 100, 1)
				else
					ent:EmitSound(startsound, 75, 100, 1)
				end
			end

			if ent._lastUseNitrous and not bool then
				ent:EmitSound(endsound, 75, 100, 1)
			end

			if TAILLIGHT_EFFECTS:GetBool() then
				if ent.LightSprites then
					for _, light in ipairs(ent.LightSprites) do
						if light.type == "taillight" and light.offset then
							local pos = ent:LocalToWorld(light.offset)
							local emitter = ParticleEmitter(pos)
							if not emitter then continue end

							local p = emitter:Add("effects/laser_tracer", pos)
							if p then
								-- p:SetVelocity(light.dir and light.dir * -50 or Vector(0, 0, 0))
								p:SetVelocity(Vector(0, 0, 0))
								p:SetLifeTime(0)
								p:SetDieTime(0.2)
								p:SetStartAlpha(255)
								p:SetEndAlpha(0)
								p:SetStartSize(5)
								p:SetEndSize(5)
								if light.color then
									p:SetColor(light.color.r, light.color.g, light.color.b)
								else
									p:SetColor(255, 0, 0)
								end
								p:SetRoll(math.Rand(0, 360))
							end

							emitter:Finish()
						end
					end
				end 
			end

			ent._lastUseNitrous = bool
			for _, v in ipairs(self.ExhaustOffsets) do
				emit = true

				if v.ifBodygroupId then
					emit = self:GetBodygroup(v.ifBodygroupId) == (v.ifSubModelId or 0)
				end

				if emit then

					local eff = EffectData()

					local pos = self:LocalToWorld(v.pos)
					local dir = -self:LocalToWorldAngles(v.ang or v.angle or DEFAULT_EXHAUST_ANG):Forward()

					local color = self.NitrousColor or NITROUS_COLOR

					--I'm crying rn
					--LOL -aux
					eff:SetRadius(color.r)
					eff:SetHitBox(color.g)
					eff:SetMaterialIndex(color.b)

					eff:SetOrigin(pos)
					eff:SetStart(pos + dir * 10)
					eff:SetScale(0.8)
					eff:SetFlags(0)
					eff:SetColor(1)
					eff:SetEntity(self)

					util.Effect((bool and "glide_nitrous") or "glide_tracer", eff)
				end
			end
		end

		local DrawLight = Glide.DrawLight
		local DrawLightSprite = Glide.DrawLightSprite

		function ent:DoExhaustPop()
			if not CUSTOM_BACKFIRE:GetBool() then
				return oldExhaustPop(self)
			end

			if self:GetEngineHealth() < 0.3 then
				Glide.PlaySoundSet("Glide.Damaged.ExhaustPop", self)

			elseif self.ExhaustPopSound == "" then
				return
			end

			Glide.PlaySoundSet(self.ExhaustPopSound, self)

			local eff = EffectData()
			eff:SetEntity(self)

			local validOffsets = {}
			for _, v in ipairs(self.ExhaustOffsets) do
				local ok = true

				if v.ifBodygroupId then
					ok = self:GetBodygroup(v.ifBodygroupId) == (v.ifSubModelId or 0)
				end

				if ok then
					table.insert(validOffsets, v)
				end
			end

			if #validOffsets == 0 then
				return
			end

			local guaranteedIndex = math.random(#validOffsets)

			for i, v in ipairs(validOffsets) do
				local emit = (i == guaranteedIndex) or (math.random() < 0.5)

				if emit then
					local eff = EffectData()

					local pos = self:LocalToWorld(v.pos)
					local dir = -self:LocalToWorldAngles(v.ang or v.angle or DEFAULT_EXHAUST_ANG):Forward()

					local color = self.BackfireColor or BACKFIRE_COLOR

					eff:SetRadius(color.r)
					eff:SetHitBox(color.g)
					eff:SetMaterialIndex(color.b)

					eff:SetOrigin(pos)
					eff:SetStart(pos + dir * 10)
					eff:SetScale(0.8)
					eff:SetFlags(0)
					eff:SetColor(1)
					eff:SetEntity(self)

					util.Effect("glide_nitrous", eff)
					DrawLight(pos + dir * 50, color, 80)
				end
			end
		end

		function ent:OnUpdateSounds()
			oldSoundChange(self)

			if DAMAGE_SIREN:GetBool() then
				if ent.damagedsirenpitch then
					if ent.sounds and ent.sounds.siren and ent.sounds.siren:GetPitch() ~= ent.damagedsirenpitch then
						ent.sounds.siren:ChangePitch(ent.damagedsirenpitch)
					end
				end

				if ent.damagedhornpitch then
					if ent.sounds and ent.sounds.horn and ent.sounds.horn:GetPitch() ~= ent.damagedhornpitch then
						ent.sounds.horn:ChangePitch(ent.damagedhornpitch)
					end
				end
			end

			if CUSTOM_BACKFIRE:GetBool() then
				local stream = self.stream
				if not stream then return end

				local inputs = stream.inputs
				local throttle = inputs.throttle or 0
				local rpm = inputs.rpmFraction or 0
				local curTime = CurTime()
				local minRPM = self.BackfireMinRPMFraction or BACKFIRE_MIN_RPM_FRACTION

				local isOverrun = throttle < 0.1 and rpm > minRPM

				if isOverrun and curTime > (self.nextBackfireCheck or 0) then
					self.nextBackfireCheck = curTime + math.Rand(0.1, 1)

					if math.Rand(0, 1) < (rpm * 0.75) then
						self:DoExhaustPop()
						self.nextBackfireCheck = curTime + math.Rand(0.1, 1)
					end
				end
			end
		end

		function ent:OnUpdateMisc()
			local dt = FrameTime()
			local nitrousInUse = self:GetNWBool("NitrousInUse")

			if game.SinglePlayer() and gui.IsGameUIVisible() then return end

			onNitrous(self, nitrousInUse)
			oldParticleThink(self)

			if Glide.currentVehicle == self then
				if not userInformed then
					userInformed = true
					local notitext, notikeytext

					local nitrousNoti = "glide.nitrous.noti"

					notitext = nitrousNoti

					local key = Glide.Config:GetInputActionButton("use_nitrous", "land_controls")

					local nitrouskeyName = (key and input.GetKeyName(key)) or "NOT SET"
					local nitrouskeyString = "[ <color=61,183,255>" .. nitrouskeyName .. "</color> ] - " .. language.GetPhrase("glide.input.use_nitrous")

					if notitext == nitrousNoti then
						notikeytext = nitrouskeyString
					end

					if nitrouskeyName then
						Glide.Notify({
							text = language.GetPhrase(notitext) .. "\n\n" .. notikeytext,
							icon = "glide_nitrous/NOS_ICON.png",
							lifetime = 7.5,
							immediate = true
						})
					end
				end

				if self:GetNWFloat('NitrousAmount') <= 0 and not userDepletionInformed then
					userDepletionInformed = true
					Glide.Notify({
						text = language.GetPhrase("glide.nitrous.noti.empty"),
						icon = "glide_nitrous/NOS_ICON.png",
						lifetime = 10,
						immediate = true
					})
				end   

				local criticaldamagesound = self.CriticalDamageSound or CRITICALDAMAGESOUND
				local readyburstsound = self.NitrousReadyBurstSound or READYBURSTSOUND

				if self:GetEngineHealth() < .25 then
					if not userCriticalDamageInformed and CRITICAL_DAMAGE_NOTIFICATION:GetBool() then
						userCriticalDamageInformed = true

						if not CRITICAL_DAMAGE_MUTE:GetBool() then
							surface.PlaySound(criticaldamagesound)
						end

						if UV_UI and UV_UI.general.events.CenterNotification then -- if Unit Vehicles UI
							UV_UI.general.events.CenterNotification({
								text = "#glide.noti.criticaldamage",
								color = Color(255, 0, 0),
								immediate = true,
								critical = true,
							})
						else
							Glide.Notify({
								text = "<color=255,0,0>" .. language.GetPhrase("glide.noti.criticaldamage") .. "</color>",
								icon = "glide_nitrous/GENERIC_ALERT.png",
								lifetime = 5,
								immediate = true
							})
						end
					end
				else
					if userCriticalDamageInformed then
						userCriticalDamageInformed = nil
					end
				end

				local burst = returnIsBurst(ent)

				if burst then
					if self:GetNWFloat('NitrousAmount') < 1 then
						userBurstNitrousReadyInformed = false
					else
						if not userBurstNitrousReadyInformed then
							userBurstNitrousReadyInformed = true 
							surface.PlaySound(readyburstsound)
						end
					end
				end
			end

			if not self.stream then 
				vehiclePitch = 0
				vehiclePitchTween = 0
			else
				if vehiclePitch == 0 and self.stream.pitch > 0 then
					vehiclePitch = self.stream.pitch
					vehiclePitchTween = self.stream.pitch
				end

				local pitchmultiplier = self.NitrousPitchMultiplier or PITCH_MULTIPLIER

				if vehiclePitch > 0 then
					vehiclePitchTween = Glide.ExpDecay(vehiclePitchTween, vehiclePitch, pitchmultiplier, FrameTime())
					self.stream.pitch = vehiclePitchTween
				end
			end

			local engineHealth = self:GetEngineHealth()

			if engineHealth < .25 then
				if not ent.sirendamaged then
					ent.sirendamaged = true
					CFDamageSiren(ent)
				end
			else
				if ent.sirendamaged then
					ent.sirendamaged = nil
					CFFixSiren(ent)
				end
			end

			if type(self.SirenTable) == "table" and #self.SirenTable > 0 then
				local sirenInt = self:GetNWInt('Siren') or 1
				local sound = self.SirenTable[sirenInt]
				local isHonking = self:GetIsHonking()
				local isSirenEnabled = self:GetSirenState() == 2

				local hornSound = self.SirenLoopAltSound

				if isHonking then
					-- CSoundPatch only allows the same sound to be played once,
					-- to combat this, we will update the lastSirenEnableTime var while the siren and the horn are the same file
					-- reason we do this is because Glide uses this var as a cooldown after which the siren sound is created
					-- This way there will be a delay before the siren sound is created after using the horn (0.25 seconds, fetched from Glide source)
					if isSirenEnabled and sound == hornSound then
						self.lastSirenEnableTime = CurTime()
					end

					if ent.sounds.siren then
						ent.sounds.siren:Stop()
						ent.sounds.siren = nil
					end
				end

				if ent._lastSirenInt ~= sirenInt then
					ent._lastSirenInt = sirenInt
					ent.SirenLoopSound = sound

					if ent.sounds.siren then
						ent.sounds.siren:Stop()
						ent.sounds.siren = nil
					end
				end
			end
		end

		function ent:DrawVehicleHUD(screenW, screenH)
			oldHUDDraw(self, screenW, screenH)

			local playerListWidth = (self._usesSubclass and glideBaseClass.BaseClass.BaseClass.DrawVehicleHUD(self, screenW, screenH)) or (glideBaseClass.BaseClass.DrawVehicleHUD(self, screenW, screenH) or 1)
			if not Glide.Config.showHUD then return end

			local GlideNitrousNoti, GlideNitrousEmptyNoti

			size = math.floor(screenH * 0.3)
			x = screenW - size - playerListWidth - math.floor(screenH * 0.01)
			y = screenH - size - math.floor(screenH * 0.03)

			local dt = FrameTime()
			local r = size * 0.5

			local engineHealth = self:GetEngineHealth()

			local function GetHealthColor()
				local red = 0
				local green = 0
				local blue = 0

				if lerpedAmounts.hp > 0.5 then
					local t = (lerpedAmounts.hp - 0.5) / 0.5
					red = 255 * (1 - t)
					green = 255
					blue = 0
				else
					local t = lerpedAmounts.hp / 0.5
					red = 255
					green = 255 * t
					blue = 0
				end

				local alphablink = lerpedAmounts.hp < .25 and 255 * (math.floor(RealTime()*4)==math.Round(RealTime()*4) and 1 or 0) or lerpedAmounts.hp < .5 and 255 * math.abs(math.sin(RealTime() * (10 - (lerpedAmounts.hp * 2)))) or 255

				return math.floor(red), math.floor(green), math.floor(blue), alphablink
			end

			local nitrouscolor = burst and self:GetNWFloat('NitrousAmount') < 1 and Color(255, 255, 255) or Color(35, 204, 255)

			-- Nitrous
			if TOGGLE_NITROUS:GetBool() and self:GetNWBool('NitrousEnabled') then
				Glide.DrawOutlinedCircle(r, x + r, y + r, size * 0.04, Color(30, 30, 30, 220), 0, 270)
				lerpedAmounts.nitrousAmount = Glide.ExpDecay(lerpedAmounts.nitrousAmount, math.Clamp(self:GetNWFloat('NitrousAmount') , 0, 1), 20, dt)
				Glide.DrawOutlinedCircle(r * 0.985, x + r, y + r, size * 0.025, nitrouscolor, 0, 361 - (90 * lerpedAmounts.nitrousAmount)) 
			end

			-- Health
			if TOGGLE_HEALTH_BAR:GetBool() then
				Glide.DrawOutlinedCircle(r, x + r, y + r, size * 0.04, Color(30, 30, 30, 220), -180, 90)
				lerpedAmounts.hp = Glide.ExpDecay(lerpedAmounts.hp, math.Clamp(engineHealth , 0, 1), 20, dt)
				Glide.DrawOutlinedCircle(r * 0.985, x + r, y + r, size * 0.025, Color(GetHealthColor()), -271 + (90 * lerpedAmounts.hp), 90)
			end
		end
		return true
	end

	-- OnEntityCreated does not properly work in multiplayer, so we are resorting to a timer that loops through Glide entities.
	timer.Create("GlideNitrous", 1, 0, function()
		for _, ent in ents.Iterator() do
			if ent.IsGlideVehicle and not ent._clientInitialized then
				local initalized = init(ent)
				ent._clientInitialized = initalized
			end
		end
	end)

	list.Set("GlideConfigExtensions", "#glide.settings.circularfunc", function(config, panel)

		-- `config` is a alias to `Glide.Config`.
		-- It has some functions that you can use to
		-- populate the panel with your own settings.

		config.CreateHeader(panel, "#glide.settings.circularfunc.client")

		-- config.CreateButton(panel, "A button", function()
		--     chat.AddText("Button pressed!")
		-- end)

		config.CreateToggle(panel, "#glide.settings.cf.custombackfire", CUSTOM_BACKFIRE:GetBool(), function(value)
			RunConsoleCommand("glide_cf_custom_backfire", value and "1" or "0")
		end)

		config.CreateToggle(panel, "#glide.settings.cf.damagesiren", DAMAGE_SIREN:GetBool(), function(value)
			RunConsoleCommand("glide_cf_damage_siren", value and "1" or "0")
		end)

		config.CreateToggle(panel, "#glide.settings.cf.sirensdontsync", SIRENS_DONT_SYNC:GetBool(), function(value)
			RunConsoleCommand("glide_cf_sirens_dont_sync", value and "1" or "0")
		end)

		config.CreateToggle(panel, "#glide.settings.cf.criticalnoti", CRITICAL_DAMAGE_NOTIFICATION:GetBool(), function(value)
			RunConsoleCommand("glide_cf_critical_damage_notification", value and "1" or "0")
		end)

		config.CreateToggle(panel, "#glide.settings.cf.criticalnoti.mute", CRITICAL_DAMAGE_MUTE:GetBool(), function(value)
			RunConsoleCommand("glide_cf_critical_damage_mute", value and "1" or "0")
		end)

		config.CreateToggle(panel, "#glide.settings.cf.nitroreareffect", TAILLIGHT_EFFECTS:GetBool(), function(value)
			RunConsoleCommand("glide_cf_nitrous_taillight_effects", value and "1" or "0")
		end)

		config.CreateToggle(panel, "#glide.settings.cf.healthbar", TOGGLE_HEALTH_BAR:GetBool(), function(value)
			RunConsoleCommand("glide_cf_toggle_health_bar", value and "1" or "0")
		end)

		if LocalPlayer():IsSuperAdmin() then

			config.CreateHeader(panel, "#glide.settings.circularfunc.server")

			config.CreateToggle(panel, "#glide.settings.cf.togglenitro", TOGGLE_NITROUS:GetBool(), function(value)
				net.Start("glide_cf_update_convar")
				net.WriteString("glide_cf_nitrous_toggle")
				net.WriteString(value and "1" or "0")
				net.SendToServer()
			end)

			config.CreateToggle(panel, "#glide.settings.cf.nitrousoverride", NITROUS_SETTING_OVERRIDE:GetBool(), function(value)
				net.Start("glide_cf_update_convar")
				net.WriteString("glide_cf_nitrous_setting_override")
				net.WriteString(value and "1" or "0")
				net.SendToServer()
			end)

			config.CreateSlider(panel,"#tool.cfnitrouseditor.settings.power", NITROUS_POWER:GetFloat(), 1, 10, 2, function(value)
				net.Start("glide_cf_update_convar")
				net.WriteString("glide_cf_nitrous_power")
				net.WriteString(value)
				net.SendToServer()
			end)
			config.CreateSlider(panel,"#tool.cfnitrouseditor.settings.depletionrate", NITROUS_DEPLETION_RATE:GetFloat(), 0.01, 1, 2, function(value)
				net.Start("glide_cf_update_convar")
				net.WriteString("glide_cf_nitrous_depletion_rate")
				net.WriteString(value)
				net.SendToServer()
			end)
			config.CreateSlider(panel,"#tool.cfnitrouseditor.settings.regenrate", NITROUS_REGEN_RATE:GetFloat(), 0.01, 1, 2, function(value)
				net.Start("glide_cf_update_convar")
				net.WriteString("glide_cf_nitrous_regen_rate")
				net.WriteString(value)
				net.SendToServer()
			end)
			config.CreateSlider(panel,"#tool.cfnitrouseditor.settings.regendelay", NITROUS_REGEN_DELAY:GetFloat(), 0.1, 10, 1, function(value)
				net.Start("glide_cf_update_convar")
				net.WriteString("glide_cf_nitrous_regen_delay")
				net.WriteString(value)
				net.SendToServer()
			end)
			config.CreateToggle(panel, "#tool.cfnitrouseditor.settings.burst", NITROUS_BURST:GetBool(), function(value)
				net.Start("glide_cf_update_convar")
				net.WriteString("glide_cf_nitrous_burst")
				net.WriteString(value and "1" or "0")
				net.SendToServer()
			end)
		end
	end)
end

if SERVER then
	cffunctions = true

	local funcs = {
		['use_nitrous'] = function(self, pressed)
			if not TOGGLE_NITROUS:GetBool() then return end
			local result = CFtoggleNitrous(self, pressed)
			if pressed and result == false then
				self:EmitSound(self.NitrousEmptySound or EMPTYSOUND)
			end
		end,
		['switch_siren'] = function(self, pressed, randomsiren)
			if not pressed then return end
			if self:GetSirenState() ~= 2 then return end
			if not self.SirenTable then return end

			local current = self:GetNWInt('Siren')
			local new = randomsiren and math.random(1, #self.SirenTable) or (current + 1)

			if new > #self.SirenTable then new = 1 end

			self:SetNWInt('Siren', new)
		end,
	}

	function CFRefillNitrous(ent)
		if ent:GetNWFloat('NitrousAmount') then
			ent:SetNWFloat('NitrousAmount', 1)
		end
	end

	function CFswitchSiren(self, randomsiren)
		funcs['switch_siren'](
		self, 
		true, 
		randomsiren 
	)
end

hook.Add("PlayerSpawnedVehicle", "GlideNitrous", function(ply, ent)
	timer.Simple(0, function()
		if not ent.IsGlideVehicle then return end
		if not table.HasValue(ALLOWED_CLASSES, ent.BaseClass.ClassName) then return end

		local oldInputHandler = ent.OnSeatInput
		local onPostThink = ent.OnPostThink

		ent._nitrousLastUse = CurTime()
		ent:SetNWFloat('NitrousAmount', 1)
		ent:SetNWBool('NitrousEnabled', (ent.NitrousEnabled == nil and true or ent.NitrousEnabled))

		local physObj = ent:GetPhysicsObject()

		if type(ent.SirenTable) == "table" and #ent.SirenTable > 0 then
			ent:SetNWInt('Siren', 1)
		end

		function ent:OnPostThink(dt, selfTbl)
			onPostThink(self, dt, selfTbl)
			--if not TOGGLE_NITROUS:GetBool() or not physObj:IsMotionEnabled() then CFtoggleNitrous(self, false) return end

			local engineOn = self:IsEngineOn()
			local braking = self:IsBraking()

			if TOGGLE_NITROUS:GetBool() then
				local newAmount = getNitrousAmount(self)
				if newAmount ~= self:GetNWFloat('NitrousAmount') and engineOn then self:SetNWFloat('NitrousAmount', newAmount) end
				if newAmount <= 0 or braking or not engineOn then CFtoggleNitrous(self, false, true) end
			else
				CFtoggleNitrous(self, false)
			end

			local driver = self:GetDriver()
			if driver ~= Entity(1) then return end
		end

		function ent:OnSeatInput(seatIndex, action, pressed)
			if funcs[action] then
				funcs[action](self, pressed)
			else
				oldInputHandler(self, seatIndex, action, pressed)
			end
		end
	end)
end)
end
