-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/sound.lua
Aeris.Fight = Aeris.Fight or {}

local DEFAULT_LEVEL = 75
local DEFAULT_VOLUME = 1
local DEFAULT_PITCH = 100

local NET_PLAY = "Aeris.Fight:PlaySound"
local NET_LOOP_START = "Aeris.Fight:StartLoopSound"
local NET_LOOP_STOP = "Aeris.Fight:StopLoopSound"

Aeris.Fight.Sounds = {
	AileExplosion = "aeris/attacks/ghost/aile_explosion.wav",
	AspirantLoop = "aeris/attacks/air/aspirant_loop.wav",
	AuraPolaire = "aeris/attacks/ice/aura_polaire.wav",
	BlindageCast = "aeris/attacks/steel/blindage_cast.wav",
	BubbleLaunch = "aeris/attacks/water/bubble_launch.wav",
	CastWhoosh = "aeris/attacks/neutral/cast_whoosh.wav",
	DarkAmbientLoop = "aeris/attacks/dark/dark_ambient_loop.wav",
	DarkCast = "aeris/attacks/dark/dark_cast.wav",
	DarkLaser = "aeris/attacks/dark/dark_laser.wav",
	DarkLaserImpact = "aeris/attacks/dark/dark_laser_impact.wav",
	DarkStrike = "aeris/attacks/dark/dark_strike.wav",
	DarkVortexLoop = "aeris/attacks/dark/dark_vortex_loop.wav",
	DarkZoneHit = "aeris/attacks/dark/dark_zone_hit.wav",
	EggThrow = "aeris/attacks/neutral/egg_throw.wav",
	ElectricImpact = "aeris/attacks/electrik/electric_impact.wav",
	ElectricLoop = "aeris/attacks/electrik/electric_loop.wav",
	FairyBeam = "aeris/attacks/fairy/fairy_beam.wav",
	FairyBeamLoop = "aeris/attacks/fairy/fairy_beam_loop.wav",
	FairyKiss = "aeris/attacks/fairy/fairy_kiss.wav",
	FireBreathLoop = "aeris/attacks/fire/fire_breath_loop.wav",
	FireCast = "aeris/attacks/fire/fire_cast.wav",
	FireCrash = "aeris/attacks/fire/fire_crash.wav",
	FireHit = "aeris/attacks/fire/fire_hit.wav",
	GhostAmbient = "aeris/attacks/ghost/ghost_ambient.wav",
	GhostCast = "aeris/attacks/ghost/ghost_cast_a.wav",
	GhostCastA = "aeris/attacks/ghost/ghost_cast_a.wav",
	GhostCastB = "aeris/attacks/ghost/ghost_cast_b.wav",
	GhostCastC = "aeris/attacks/ghost/ghost_cast_c.wav",
	GhostImpact = "aeris/attacks/ghost/ghost_impact_a.wav",
	GhostImpactA = "aeris/attacks/ghost/ghost_impact_a.wav",
	GhostImpactB = "aeris/attacks/ghost/ghost_impact_b.wav",
	GroundSlam = "aeris/attacks/ground/ground_slam.wav",
	IceCast = "aeris/attacks/ice/ice_cast.wav",
	IceHit = "aeris/attacks/ice/ice_hit.wav",
	InsectSting = "aeris/attacks/insect/insect_sting_a.wav",
	InsectStingA = "aeris/attacks/insect/insect_sting_a.wav",
	InsectStingB = "aeris/attacks/insect/insect_sting_b.wav",
	InsectSwarmA = "aeris/attacks/insect/insect_swarm_a.wav",
	InsectSwarmB = "aeris/attacks/insect/insect_swarm_b.wav",
	InsectSwarmLoop = "aeris/attacks/insect/insect_swarm_a.wav",
	InsectWhirl = "aeris/attacks/insect/insect_whirl.wav",
	InfestationCast = "aeris/attacks/insect/infestation_cast.wav",
	InfestationChargeLoop = "aeris/attacks/insect/infestation_charge_loop.wav",
	InfestationExplode = "aeris/attacks/insect/infestation_explode.wav",
	InfestationSwarmLoop = "aeris/attacks/insect/infestation_swarm_loop.wav",
	InfestationTick = "aeris/attacks/insect/infestation_tick.wav",
	MagnetBomb = "aeris/attacks/steel/magnet_bomb.wav",
	MeleeHit = "aeris/attacks/fight/melee_hit.wav",
	MineExplosion = "aeris/attacks/fire/mine_explosion.wav",
	MinePlace = "aeris/attacks/fire/mine_place.wav",
	NueeAttackStart = "aeris/attacks/insect/nuee_attack_start.wav",
	NueeDartSent = "aeris/attacks/insect/nuee_dard_sent.wav",
	PlantCastA = "aeris/attacks/plant/plant_cast_a.wav",
	PlantCastB = "aeris/attacks/plant/plant_cast_b.wav",
	PlantCastC = "aeris/attacks/plant/plant_cast_c.wav",
	PlantGrow = "aeris/attacks/plant/plant_cast_b.wav",
	PlantHit = "aeris/attacks/plant/plant_hit_a.wav",
	PlantHitA = "aeris/attacks/plant/plant_hit_a.wav",
	PlantHitB = "aeris/attacks/plant/plant_hit_b.wav",
	PlantHitC = "aeris/attacks/plant/plant_hit_c.wav",
	PlantZoneLoop = "aeris/attacks/plant/plant_zone_loop.wav",
	PoisonBreathLoop = "aeris/attacks/poison/poison_breath_loop.wav",
	PoisonCast = "aeris/attacks/poison/poison_cast.wav",
	PoisonHit = "aeris/attacks/poison/poison_hit.wav",
	PoisonRainLoop = "aeris/attacks/poison/poison_rain_loop.wav",
	PoisonZoneLoop = "aeris/attacks/poison/poison_zone_loop.wav",
	PrisonEnd = "aeris/attacks/water/prison_deau_end.wav",
	PrisonLaunch = "aeris/attacks/water/prison_deau_launch.wav",
	PrisonReceive = "aeris/attacks/water/prison_deau_receive.wav",
	ProjectileHit = "aeris/attacks/neutral/projectile_hit.wav",
	PsychicBurst = "aeris/attacks/psychic/psychic_burst_a.wav",
	PsychicBurstA = "aeris/attacks/psychic/psychic_burst_a.wav",
	PsychicBurstB = "aeris/attacks/psychic/psychic_burst_b.wav",
	PsychicCast = "aeris/attacks/psychic/psychic_cast_a.wav",
	PsychicCastA = "aeris/attacks/psychic/psychic_cast_a.wav",
	PsychicCastB = "aeris/attacks/psychic/psychic_cast_b.wav",
	PsychicCastC = "aeris/attacks/psychic/psychic_cast_c.wav",
	PsychicLoop = "aeris/attacks/psychic/psychic_loop_a.wav",
	PsychicLoopA = "aeris/attacks/psychic/psychic_loop_a.wav",
	PsychicLoopB = "aeris/attacks/psychic/psychic_loop_b.wav",
	RockImpact = "aeris/attacks/rock/rock_impact.wav",
	RockWall = "aeris/attacks/rock/rock_wall.wav",
	RumbleLoop = "aeris/attacks/ground/rumble_loop.wav",
	SecretionHit = "aeris/attacks/insect/secretion_hit.wav",
	SecretionStart = "aeris/attacks/insect/secretion_start.wav",
	SleepCast = "aeris/attacks/psychic/sleep_cast.wav",
	SnowballCast = "aeris/attacks/ice/snowball_cast.wav",
	SteelCast = "aeris/attacks/steel/steel_cast.wav",
	SteelHit = "aeris/attacks/steel/steel_hit.wav",
	SteelLoop = "aeris/attacks/steel/steel_loop.wav",
	TornadoCast = "aeris/attacks/air/tornado_cast.wav",
	TornadoLoop = "aeris/attacks/air/tornado_loop.wav",
	TrapTrigger = "aeris/attacks/ground/trap_trigger.wav",
	WaterBreathLoop = "aeris/attacks/water/water_breath_loop.wav",
	WaterHit = "aeris/attacks/water/water_hit.wav",
	WindAmbient = "aeris/attacks/air/wind_ambient.wav",
	WindCast = "aeris/attacks/air/wind_cast.wav",
	WindLoop = "aeris/attacks/air/wind_loop.wav",
	ZoneCast = "aeris/attacks/neutral/zone_cast.wav",
}

if SERVER then
	util.AddNetworkString(NET_PLAY)
	util.AddNetworkString(NET_LOOP_START)
	util.AddNetworkString(NET_LOOP_STOP)
end

local nNextLoopId = 0
local tServerLoops = {}
local tClientLoops = {}

local function ResolvePos(entOrPos)
	if isvector(entOrPos) then
		return entOrPos
	end

	if IsValid(entOrPos) then
		return entOrPos:GetPos()
	end
end

local function ResolveRecipients(entOrPos, tRecipients)
	if IsValid(tRecipients) then
		return {tRecipients}
	end

	if istable(tRecipients) then
		return tRecipients
	end

	if IsValid(entOrPos) and entOrPos:IsPlayer() then
		return {entOrPos}
	end
end

local function ClampPitch(nPitch)
	return math.Clamp(math.floor(nPitch or DEFAULT_PITCH), 0, 255)
end

local function PlayLocal(sSound, nVolume, nPitch)
	local pLocal = LocalPlayer()
	if not IsValid(pLocal) then return end

	pLocal:EmitSound(sSound, DEFAULT_LEVEL, ClampPitch(nPitch), nVolume or DEFAULT_VOLUME)
end


function Aeris.Fight.PlaySound(entOrPos, sSound, bServer, nVolume, nPitch, tRecipients)
	if not sSound or sSound == "" then return end

	nVolume = nVolume or DEFAULT_VOLUME
	nPitch = ClampPitch(nPitch)
	util.PrecacheSound(sSound)

	if bServer then
		if CLIENT then return end

		local vPos = ResolvePos(entOrPos)
		if not vPos then return end

		sound.Play(sSound, vPos, DEFAULT_LEVEL, nPitch, nVolume)

		return
	end

	if SERVER then
		local tPlayers = ResolveRecipients(entOrPos, tRecipients)
		if not tPlayers then return end

		net.Start(NET_PLAY)
			net.WriteString(sSound)
			net.WriteFloat(nVolume)
			net.WriteUInt(nPitch, 8)
		net.Send(tPlayers)

		return
	end

	PlayLocal(sSound, nVolume, nPitch)
end


function Aeris.Fight.StartLoopSound(ent, sSound, bServer, nVolume, nPitch, tRecipients)
	if not sSound or sSound == "" then return end
	if not IsValid(ent) then return end

	nVolume = nVolume or DEFAULT_VOLUME
	nPitch = ClampPitch(nPitch)
	util.PrecacheSound(sSound)

	if bServer then
		if CLIENT then return end

		
		
		local patch = CreateSound(ent, sSound)
		if not patch then return end

		patch:SetSoundLevel(DEFAULT_LEVEL)
		patch:PlayEx(nVolume, nPitch)

		nNextLoopId = nNextLoopId + 1
		local nId = nNextLoopId
		local sTimer = "Aeris.Fight:SndLoop:" .. nId
		local nDur = SoundDuration(sSound)
		if not nDur or nDur <= 0.05 then
			nDur = 1
		end

		timer.Create(sTimer, math.max(nDur * 0.95, 0.05), 0, function()
			if not IsValid(ent) then
				timer.Remove(sTimer)
				patch:Stop()

				return
			end

			patch:Stop()
			patch:PlayEx(nVolume, nPitch)
		end)

		return {kind = "patch_loop", patch = patch, timer = sTimer}
	end

	nNextLoopId = nNextLoopId + 1
	local nId = nNextLoopId

	if SERVER then
		local tPlayers = ResolveRecipients(ent, tRecipients)
		if not tPlayers then return end

		tServerLoops[nId] = true

		net.Start(NET_LOOP_START)
			net.WriteUInt(nId, 16)
			net.WriteString(sSound)
			net.WriteFloat(nVolume)
			net.WriteUInt(nPitch, 8)
		net.Send(tPlayers)

		return nId
	end

	local patch = CreateSound(ent, sSound)
	if not patch then return end

	patch:SetSoundLevel(DEFAULT_LEVEL)
	patch:PlayEx(nVolume, nPitch)
	tClientLoops[nId] = patch

	local sTimer = "Aeris.Fight:SndLoopClient:" .. nId
	local nDur = SoundDuration(sSound)
	if not nDur or nDur <= 0.05 then
		nDur = 1
	end

	timer.Create(sTimer, math.max(nDur * 0.95, 0.05), 0, function()
		local p = tClientLoops[nId]
		if not p or not IsValid(ent) then
			timer.Remove(sTimer)

			return
		end

		p:Stop()
		p:PlayEx(nVolume, nPitch)
	end)
	tClientLoops[nId] = {patch = patch, timer = sTimer}

	return nId
end

function Aeris.Fight.StopLoopSound(xHandle, tRecipients)
	if not xHandle then return end

	if istable(xHandle) then
		if xHandle.kind == "patch_loop" then
			if xHandle.timer then
				timer.Remove(xHandle.timer)
			end
			if xHandle.patch then
				xHandle.patch:Stop()
			end
		elseif xHandle.kind == "looping" and IsValid(xHandle.ent) and xHandle.id then
			xHandle.ent:StopLoopingSound(xHandle.id)
		elseif xHandle.Stop then
			xHandle:Stop()
		end

		return
	end

	if not isnumber(xHandle) then
		xHandle:Stop()

		return
	end

	if SERVER then
		if not tServerLoops[xHandle] then return end

		tServerLoops[xHandle] = nil

		net.Start(NET_LOOP_STOP)
			net.WriteUInt(xHandle, 16)
		if tRecipients then
			net.Send(ResolveRecipients(nil, tRecipients))
		else
			net.Broadcast()
		end

		return
	end

	local xClient = tClientLoops[xHandle]
	if not xClient then return end

	if istable(xClient) then
		if xClient.timer then
			timer.Remove(xClient.timer)
		end
		if xClient.patch then
			xClient.patch:Stop()
		end
	else
		xClient:Stop()
	end

	tClientLoops[xHandle] = nil
end

if CLIENT then
	net.Receive(NET_PLAY, function()
		PlayLocal(net.ReadString(), net.ReadFloat(), net.ReadUInt(8))
	end)

	net.Receive(NET_LOOP_START, function()
		local nId = net.ReadUInt(16)
		local sSound = net.ReadString()
		local nVolume = net.ReadFloat()
		local nPitch = net.ReadUInt(8)
		local pLocal = LocalPlayer()
		if not IsValid(pLocal) then return end

		local xPrev = tClientLoops[nId]
		if istable(xPrev) then
			if xPrev.timer then
				timer.Remove(xPrev.timer)
			end
			if xPrev.patch then
				xPrev.patch:Stop()
			end
		elseif xPrev then
			xPrev:Stop()
		end

		local patch = CreateSound(pLocal, sSound)
		if not patch then return end

		patch:SetSoundLevel(DEFAULT_LEVEL)
		patch:PlayEx(nVolume, nPitch)

		local sTimer = "Aeris.Fight:SndLoopClient:" .. nId
		local nDur = SoundDuration(sSound)
		if not nDur or nDur <= 0.05 then
			nDur = 1
		end

		timer.Create(sTimer, math.max(nDur * 0.95, 0.05), 0, function()
			local xLoop = tClientLoops[nId]
			if not istable(xLoop) or not xLoop.patch then
				timer.Remove(sTimer)

				return
			end

			xLoop.patch:Stop()
			xLoop.patch:PlayEx(nVolume, nPitch)
		end)

		tClientLoops[nId] = {patch = patch, timer = sTimer}
	end)

	net.Receive(NET_LOOP_STOP, function()
		local nId = net.ReadUInt(16)
		local xLoop = tClientLoops[nId]
		if not xLoop then return end

		if istable(xLoop) then
			if xLoop.timer then
				timer.Remove(xLoop.timer)
			end
			if xLoop.patch then
				xLoop.patch:Stop()
			end
		else
			xLoop:Stop()
		end

		tClientLoops[nId] = nil
	end)
end

