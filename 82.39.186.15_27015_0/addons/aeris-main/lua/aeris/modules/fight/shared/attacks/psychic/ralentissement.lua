-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/psychic/ralentissement.lua
local ATTACK = {}

ATTACK.ID = "ralentissement"
ATTACK.Name = "Psyko"
ATTACK.Description = "Une vague psychique qui ralentit et désoriente les ennemis devant soi"
ATTACK.Type = "psychic"
ATTACK.Icon = "aeris/attacks/psychic/psychic2.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Distance = 400
ATTACK.AngleRange = 50
ATTACK.SlowMultiplier = 0.45
ATTACK.SlowDuration = 3
ATTACK.SpinDuration = 3
ATTACK.SpinSpeed = 460 * 2
ATTACK.SpinPitchSpeed = 380
ATTACK.Particle = "[10]_foxy_slow"
ATTACK.ParticleDuration = 1.5
ATTACK.ThinkInterval = 0.1
ATTACK.ZoneModel = "models/hunter/misc/cone2x2.mdl"
ATTACK.ZoneModelUnit = 40
ATTACK.ZonePitchOffset = -90
ATTACK.ZoneSizeMultiplier = 0.6
ATTACK.ZoneForwardFrac = -6

local function GetTimerName(pPlayer)
	return "Aeris.Fight:Ralentissement:" .. pPlayer:EntIndex()
end

local function GetZoneScale()
	local nHalfAngle = math.rad(ATTACK.AngleRange * 0.5)
	local nWidth = 2 * ATTACK.Distance * math.tan(nHalfAngle)
	local nUnit = ATTACK.ZoneModelUnit

	return Vector(
		nWidth / nUnit,
		nWidth / nUnit,
		ATTACK.Distance / nUnit
	) * ATTACK.ZoneSizeMultiplier
end

local function IsPlayerInZoneProp(entZone, pTarget, vScale)
	local vLocal = entZone:WorldToLocal(pTarget:WorldSpaceCenter())
	local vMins = entZone:OBBMins()
	local vMaxs = entZone:OBBMaxs()

	vMins = Vector(vMins.x * vScale.x, vMins.y * vScale.y, vMins.z * vScale.z)
	vMaxs = Vector(vMaxs.x * vScale.x, vMaxs.y * vScale.y, vMaxs.z * vScale.z)

	return vLocal.x >= vMins.x and vLocal.x <= vMaxs.x
		and vLocal.y >= vMins.y and vLocal.y <= vMaxs.y
		and vLocal.z >= vMins.z and vLocal.z <= vMaxs.z
end

local function SpawnZoneProp(entParticle, vScale)
	local entZone = ents.Create("prop_dynamic")
	if not IsValid(entZone) then return end

	entZone:SetModel(ATTACK.ZoneModel)
	entZone:SetPos(entParticle:GetPos())
	entZone:SetAngles(entParticle:GetAngles())
	entZone:Spawn()
	entZone:Activate()
	entZone:SetSolid(SOLID_NONE)
	entZone:SetMoveType(MOVETYPE_NONE)
	entZone:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
	entZone:DrawShadow(false)
	entZone:SetOwner(entParticle:GetOwner())
	entZone:SetNoDraw(true)
	entZone:SetNW2Bool("AerisRalentissementZone", true)
	entZone:SetNW2Vector("AerisZoneScale", vScale)
	entZone.AerisZoneScale = vScale

	entZone:SetParent(entParticle)
	entZone:SetLocalAngles(Angle(ATTACK.ZonePitchOffset, 0, 0))
	entZone:SetLocalPos(Vector(-100 * ATTACK.ZoneForwardFrac, 0, 0))

	return entZone
end

local function UpdateParticle(pPlayer, entParticle)
	local aAim = pPlayer:EyeAngles()

	entParticle:SetPos(pPlayer:EyePos())
	entParticle:SetAngles(aAim)
	entParticle:SetAnglesParticle(aAim)
end

local function ClearSpinTargets(tSpinning)
	for pTarget in pairs(tSpinning) do
		if IsValid(pTarget) then
			Aeris.Fight.Status.ClearSpinView(pTarget)
		end

		tSpinning[pTarget] = nil
	end
end

local function StopEffect(pPlayer)
	local sTimer = GetTimerName(pPlayer)
	timer.Remove(sTimer)

	local tState = IsValid(pPlayer) and pPlayer.AerisRalentissement
	if not tState then return end

	if tState.spinning then
		ClearSpinTargets(tState.spinning)
	end

	if IsValid(tState.zone) then
		tState.zone:SetParent(nil)
		tState.zone:Remove()
	end

	if tState.sndLoop then
		Aeris.Fight.StopLoopSound(tState.sndLoop)
	end

	if IsValid(tState.particle) then
		tState.particle:Remove()
	end

	pPlayer.AerisRalentissement = nil
end

local function ApplyZoneEffect(pPlayer, entZone, vScale, tSpinning, tSlowed)
	if not IsValid(entZone) then return end

	local nRadius = entZone:BoundingRadius() * math.max(vScale.x, vScale.y, vScale.z)
	local tInZone = {}

	for _, ent in ipairs(ents.FindInSphere(entZone:GetPos(), nRadius)) do
		if not IsValid(ent) or not Aeris.Fight.IsTarget(ent) or Aeris.Fight.IsFriendly(pPlayer, ent) or not ent:Alive() then continue end
		if Aeris.Fight.IsImmuneToPsychicEffects(ent) then continue end
		if not IsPlayerInZoneProp(entZone, ent, vScale) then continue end

		tInZone[ent] = true

		if not tSlowed[ent] then
			ent:AddSpeed(ATTACK.SlowMultiplier, ATTACK.SlowDuration)
			tSlowed[ent] = true
		end

		if not tSpinning[ent] then
			Aeris.Fight.Status.ApplySpinView(ent, ATTACK.SpinDuration, ATTACK.SpinSpeed, ATTACK.SpinPitchSpeed)
			tSpinning[ent] = true
		end
	end

	for pTarget in pairs(tSpinning) do
		if tInZone[pTarget] and IsValid(pTarget) and pTarget:Alive() then continue end

		if IsValid(pTarget) then
			Aeris.Fight.Status.ClearSpinView(pTarget)
		end

		tSpinning[pTarget] = nil
	end
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	StopEffect(pPlayer)
	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")
	Aeris.Fight.PlaySound(pPlayer, Aeris.Fight.Sounds.PsychicCastC, true, 0.95, math.random(96, 104))

	local aAim = pPlayer:EyeAngles()
	local entParticle = ents.Create("heal_entity")
	if not IsValid(entParticle) then return end

	entParticle.AerisAttackType = ATTACK.Type
	entParticle:SetOwner(pPlayer)
	entParticle:SetPos(pPlayer:EyePos())
	entParticle:SetAngles(aAim)
	entParticle:SetParent(pPlayer)
	entParticle:SetAnglesParticle(aAim)
	entParticle:SetParticle(ATTACK.Particle)
	entParticle:Spawn()

	local vScale = GetZoneScale()
	local entZone = SpawnZoneProp(entParticle, vScale)
	if not IsValid(entZone) then
		entParticle:Remove()
		return
	end

	UpdateParticle(pPlayer, entParticle)

	local sndLoop = Aeris.Fight.StartLoopSound(entParticle, Aeris.Fight.Sounds.PsychicLoopA, true, 0.7, 100)

	local sTimer = GetTimerName(pPlayer)
	local nEndTime = CurTime() + ATTACK.ParticleDuration
	local tSpinning = {}
	local tSlowed = {}

	pPlayer.AerisRalentissement = {
		particle = entParticle,
		zone = entZone,
		zoneScale = vScale,
		endTime = nEndTime,
		timer = sTimer,
		spinning = tSpinning,
		slowed = tSlowed,
		sndLoop = sndLoop,
	}

	ApplyZoneEffect(pPlayer, entZone, vScale, tSpinning, tSlowed)

	timer.Create(sTimer, ATTACK.ThinkInterval, 0, function()
		local tState = IsValid(pPlayer) and pPlayer.AerisRalentissement
		if not tState then
			timer.Remove(sTimer)
			return
		end

		if not IsValid(pPlayer) or not pPlayer:Alive() or CurTime() >= tState.endTime then
			StopEffect(pPlayer)
			return
		end

		if not IsValid(tState.particle) or not IsValid(tState.zone) then
			StopEffect(pPlayer)
			return
		end

		UpdateParticle(pPlayer, tState.particle)
		ApplyZoneEffect(pPlayer, tState.zone, tState.zoneScale, tState.spinning, tState.slowed)
	end)
end

if SERVER then
	hook.Add("Aeris.Fight:ClearEffects", "Aeris.Fight:Ralentissement", function(pPlayer)
		if pPlayer.AerisRalentissement then
			StopEffect(pPlayer)
		end
	end)

	hook.Add("PlayerDisconnected", "Aeris.Fight:Ralentissement", StopEffect)
end

if CLIENT then
	local function ApplyZoneScale(entZone)
		if not IsValid(entZone) or not entZone:GetNW2Bool("AerisRalentissementZone") then return end

		local vScale = entZone:GetNW2Vector("AerisZoneScale")
		local matScale = Matrix()
		matScale:Scale(vScale)
		entZone:EnableMatrix("RenderMultiply", matScale)
	end

	hook.Add("NetworkEntityCreated", "Aeris.Fight:Ralentissement", function(entZone)
		if entZone:GetClass() ~= "prop_dynamic" then return end

		timer.Simple(0, function()
			ApplyZoneScale(entZone)
		end)
	end)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

