-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/psychic/lien_psychique.lua
local ATTACK = {}

ATTACK.ID = "lien_psychique"
ATTACK.Name = "Extrasenseur"
ATTACK.Description = "Un lien mental qui blesse et ralentit fortement l'ennemi ciblé"
ATTACK.Type = "psychic"
ATTACK.Icon = "aeris/attacks/psychic/psychic4.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 54
ATTACK.Distance = 600
ATTACK.TargetTraceSize = 40
ATTACK.HitDelay = 1.5
ATTACK.SlowMultiplier = 0.5
ATTACK.SlowDuration = 3
ATTACK.LinkDuration = 1.5
ATTACK.ExploDuration = 1.5
ATTACK.LinkParticle = "[5]_link_psychic"
ATTACK.ExploParticle = "[8]_explo_psychic"

PrecacheParticleSystem(ATTACK.LinkParticle)
PrecacheParticleSystem(ATTACK.ExploParticle)

local function GetAimedTarget(pPlayer)
	return Aeris.Fight.GetAimedPlayer(pPlayer, ATTACK.Distance, ATTACK.TargetTraceSize)
end

local function GetHitTimerName(pAttacker, pTarget)
	return "Aeris.Fight:LienPsychique:Hit:" .. pAttacker:EntIndex() .. ":" .. pTarget:EntIndex()
end

local function SpawnLinkParticle(pPlayer, pTarget)
	local entLink = ents.Create("heal_entity")
	if not IsValid(entLink) then return end

	entLink.AerisAttackType = ATTACK.Type
	entLink:SetOwner(pPlayer)
	entLink:SetPos(pTarget:GetPos())
	entLink:SetAngles(angle_zero)
	entLink:SetParent(pTarget)
	entLink:SetLocalPos(vector_origin)
	entLink:SetParticle(ATTACK.LinkParticle)
	entLink:Spawn()

	SafeRemoveEntityDelayed(entLink, ATTACK.LinkDuration)

	return entLink
end

local function ApplyHit(pPlayer, pTarget, sndLoop)
	if sndLoop then
		Aeris.Fight.StopLoopSound(sndLoop)
	end

	if not IsValid(pPlayer) or not IsValid(pTarget) or not pTarget:Alive() then return end
	if Aeris.Fight.IsValidDamageTarget and not Aeris.Fight.IsValidDamageTarget(pTarget) then return end
	if Aeris.Fight.IsImmuneToPsychicEffects(pTarget) then return end

	local entExplo = ents.Create("heal_entity")
	if IsValid(entExplo) then
		entExplo.AerisAttackType = ATTACK.Type
		entExplo:SetOwner(pPlayer)
		entExplo:SetPos(pTarget:GetPos())
		entExplo:SetAngles(angle_zero)
		entExplo:SetParent(pTarget)
		entExplo:SetLocalPos(vector_origin)
		entExplo:SetParticle(ATTACK.ExploParticle)
		entExplo:Spawn()

		SafeRemoveEntityDelayed(entExplo, ATTACK.ExploDuration)
	end

	local dmg = DamageInfo()
	dmg:SetDamage(ATTACK.Damage)
	dmg:SetAttacker(pPlayer)
	dmg:SetInflictor(IsValid(entExplo) and entExplo or pPlayer)
	dmg:SetDamageType(DAMAGE_ORANGE)
	dmg:SetDamagePosition(pTarget:GetPos())
	pTarget:TakeDamageInfo(dmg)
	Aeris.Fight.PlaySound(pTarget, Aeris.Fight.Sounds.PsychicBurstA, true, math.Rand(0.75, 1), math.random(90, 110))

	pTarget:AddSpeed(ATTACK.SlowMultiplier, ATTACK.SlowDuration)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	local pTarget = GetAimedTarget(pPlayer)
	if not IsValid(pTarget) then return false end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")
	Aeris.Fight.PlaySound(pPlayer, Aeris.Fight.Sounds.PsychicCastA, true, 0.95, math.random(96, 104))
	SpawnLinkParticle(pPlayer, pTarget)
	local sndLoop = Aeris.Fight.StartLoopSound(pTarget, Aeris.Fight.Sounds.PsychicLoopA, true, 0.7, 100)

	local sTimer = GetHitTimerName(pPlayer, pTarget)
	timer.Remove(sTimer)
	timer.Create(sTimer, ATTACK.HitDelay, 1, function()
		if not IsValid(pPlayer) or not pPlayer:Alive() then
			if sndLoop then
				Aeris.Fight.StopLoopSound(sndLoop)
			end

			return
		end
		if not IsValid(pTarget) or not pTarget:Alive() then
			if sndLoop then
				Aeris.Fight.StopLoopSound(sndLoop)
			end

			return
		end

		ApplyHit(pPlayer, pTarget, sndLoop)
	end)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

Aeris.Fight.RegisterTargetAimPreview("LienPsychique", ATTACK.ID, ATTACK.Type, 1, GetAimedTarget)

