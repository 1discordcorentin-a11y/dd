-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/plant/zone_d_herbe.lua
local ATTACK = {}

ATTACK.ID = "zone_d_herbe"
ATTACK.Name = "Champ Herbu"
ATTACK.Description = "Un champ d'herbes qui soigne son lanceur et renforce ses attaques Plante tant qu'il reste dedans"
ATTACK.Type = "plant"
ATTACK.Icon = "aeris/attacks/grass/grass3.png"
ATTACK.Cooldown = 12
ATTACK.AttackDuration = 1

ATTACK.Radius = 250
ATTACK.Duration = 8
ATTACK.TickInterval = 0.8
ATTACK.HealPercent = 0.02
ATTACK.PlantPowerMultiplier = 1.5
ATTACK.Particle = "[4]_grass_around"

local function GetGroundPos(pPlayer)
	local vOrigin = pPlayer:GetPos()
	local tTrace = util.TraceLine({
		start = vOrigin + Vector(0, 0, 50),
		endpos = vOrigin - Vector(0, 0, 500),
		filter = pPlayer,
		mask = MASK_SOLID_BRUSHONLY
	})

	if tTrace.Hit then
		return tTrace.HitPos
	end

	return vOrigin
end

local function ClearPlantBoost(pPlayer)
	if not IsValid(pPlayer) then return end

	local tBoosts = pPlayer.AerisTypePowerBoosts
	if not tBoosts then return end

	tBoosts["plant"] = nil

	if not next(tBoosts) then
		pPlayer.AerisTypePowerBoosts = nil
	end
end

local function ApplyPlantBoost(pPlayer)
	if not IsValid(pPlayer) then return end

	pPlayer.AerisTypePowerBoosts = pPlayer.AerisTypePowerBoosts or {}
	pPlayer.AerisTypePowerBoosts["plant"] = ATTACK.PlantPowerMultiplier
end

local function HealPercent(pPlayer, nPercent)
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	local nMax = pPlayer:GetMaxHealth()
	if nMax <= 0 then return end

	local nHeal = math.max(1, math.floor(nMax * nPercent + 0.5))
	pPlayer:SetHealth(math.min(nMax, pPlayer:Health() + nHeal))
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")

	local vPos = GetGroundPos(pPlayer)
	local nRadiusSqr = ATTACK.Radius * ATTACK.Radius

	if IsValid(pPlayer.AerisZoneDHerbeEnt) then
		ClearPlantBoost(pPlayer)
		pPlayer.AerisZoneDHerbeEnt:Remove()
	end

	local sPrevTimer = pPlayer.AerisZoneDHerbeTimer
	if sPrevTimer then
		timer.Remove(sPrevTimer)
		pPlayer.AerisZoneDHerbeTimer = nil
	end

	local entParticle = ents.Create("heal_entity")
	if not IsValid(entParticle) then return end

	entParticle.AerisAttackType = ATTACK.Type
	entParticle:SetOwner(pPlayer)
	entParticle:SetPos(vPos)
	entParticle:SetAngles(Angle(0, 0, 0))
	entParticle:SetParticle(ATTACK.Particle)
	entParticle:Spawn()

	local sndLoop = Aeris.Fight.StartLoopSound(entParticle, Aeris.Fight.Sounds.PlantZoneLoop, true, 0.7, 100)

	pPlayer.AerisZoneDHerbeEnt = entParticle

	local sTimer = "Aeris.Fight:ZoneDHerbe:" .. pPlayer:SteamID64()
	pPlayer.AerisZoneDHerbeTimer = sTimer
	local nEndTime = CurTime() + ATTACK.Duration

	local function StopZone()
		timer.Remove(sTimer)
		Aeris.Fight.StopLoopSound(sndLoop)

		if IsValid(pPlayer) then
			ClearPlantBoost(pPlayer)
			if pPlayer.AerisZoneDHerbeTimer == sTimer then
				pPlayer.AerisZoneDHerbeTimer = nil
			end
			if pPlayer.AerisZoneDHerbeEnt == entParticle then
				pPlayer.AerisZoneDHerbeEnt = nil
			end
		end

		if IsValid(entParticle) then
			entParticle:Remove()
		end
	end

	local function TickZone()
		if not IsValid(pPlayer) or not pPlayer:Alive() or not IsValid(entParticle) or CurTime() >= nEndTime then
			StopZone()

			return
		end

		local bInZone = pPlayer:GetPos():DistToSqr(vPos) <= nRadiusSqr
		if not bInZone then
			ClearPlantBoost(pPlayer)

			return
		end

		ApplyPlantBoost(pPlayer)
		HealPercent(pPlayer, ATTACK.HealPercent)
	end

	if Aeris.Fight.Debug then
		pPlayer.AerisFightDebugShapes = {{
			type = "sphere",
			pos = vPos,
			radius = ATTACK.Radius,
			duration = ATTACK.Duration,
			color = Aeris.Fight.Debug.GetTypeColor(ATTACK.Type)
		}}
	end

	TickZone()
	timer.Create(sTimer, ATTACK.TickInterval, 0, TickZone)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

