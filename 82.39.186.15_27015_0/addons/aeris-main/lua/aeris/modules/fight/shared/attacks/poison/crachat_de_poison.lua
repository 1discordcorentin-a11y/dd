-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/poison/crachat_de_poison.lua
local ATTACK = {}

ATTACK.ID = "crachat_de_poison"
ATTACK.Name = "Crachat de poison"
ATTACK.Description = "Un crachat toxique en cône qui blesse en continu les ennemis devant soi"
ATTACK.Type = "poison"
ATTACK.Icon = "aeris/attacks/feu_follet.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 1

ATTACK.Damage = 8
ATTACK.Range = 450
ATTACK.AngleRange = 30
ATTACK.Duration = 2
ATTACK.TickInterval = 0.5
ATTACK.ThinkInterval = 0.1
ATTACK.Particle = "[12]_crachat de poison"

local function GetParticleAngles(pPlayer)
	local aAng = pPlayer:EyeAngles()
	aAng:RotateAroundAxis(aAng:Right(), -90)

	return aAng
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")

	local sTimer = "Aeris.Fight:CrachatDePoison:" .. pPlayer:SteamID64()
	timer.Remove(sTimer)

	local aAim = GetParticleAngles(pPlayer)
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

	local nEndTime = CurTime() + ATTACK.Duration
	local nNextDamage = CurTime()
	local nConeCos = math.cos(math.rad(ATTACK.AngleRange))

	local function StopSpit()
		timer.Remove(sTimer)

		if IsValid(entParticle) then
			entParticle:Remove()
		end
	end

	local function DealTickDamage()
		local vOrigin = pPlayer:EyePos()
		local vDir = pPlayer:GetAimVector()

		for _, ent in ipairs(ents.FindInCone(vOrigin, vDir, ATTACK.Range, nConeCos)) do
			if not IsValid(ent) or not Aeris.Fight.IsTarget(ent) or Aeris.Fight.IsFriendly(pPlayer, ent) or not ent:Alive() then continue end

			local dmg = DamageInfo()
			dmg:SetDamage(ATTACK.Damage)
			dmg:SetAttacker(pPlayer)
			dmg:SetInflictor(entParticle)
			dmg:SetDamageType(DAMAGE_ORANGE)
			dmg:SetDamagePosition(ent:GetPos())
			ent:TakeDamageInfo(dmg)

			Aeris.Fight.PlaySound(ent, Aeris.Fight.Sounds.PoisonHit, true, math.Rand(0.75, 1), math.random(90, 110))
		end
	end

	local function TickSpit()
		if not IsValid(pPlayer) or not pPlayer:Alive() or not IsValid(entParticle) or CurTime() >= nEndTime then
			StopSpit()

			return
		end

		local aAng = GetParticleAngles(pPlayer)
		entParticle:SetAngles(aAng)
		entParticle:SetAnglesParticle(aAng)

		if CurTime() < nNextDamage then return end

		nNextDamage = CurTime() + ATTACK.TickInterval
		DealTickDamage()
	end

	DealTickDamage()
	nNextDamage = CurTime() + ATTACK.TickInterval
	timer.Create(sTimer, ATTACK.ThinkInterval, 0, TickSpit)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

