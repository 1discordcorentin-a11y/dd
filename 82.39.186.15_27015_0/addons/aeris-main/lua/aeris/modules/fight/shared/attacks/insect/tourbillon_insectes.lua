-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/insect/tourbillon_insectes.lua
local ATTACK = {}

ATTACK.ID = "tourbillon_insectes"
ATTACK.Name = "Bourdon"
ATTACK.Description = "Un faisceau d'insectes qui tranche les ennemis devant soi"
ATTACK.Type = "insect"
ATTACK.Icon = "aeris/attacks/insect/insect2.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 0.4

ATTACK.Damage = 16
ATTACK.Speed = 1100
ATTACK.Duration = 1.2
ATTACK.HitRadius = 80
ATTACK.CollisionRadius = 20
ATTACK.Particle = "wind_vortex_insect"

local COLLISION_MINS = Vector(-ATTACK.CollisionRadius, -ATTACK.CollisionRadius, -ATTACK.CollisionRadius)
local COLLISION_MAXS = Vector(ATTACK.CollisionRadius, ATTACK.CollisionRadius, ATTACK.CollisionRadius)

PrecacheParticleSystem(ATTACK.Particle)

local function DestroyBeam(entBeam, sTimer, sndLoop)
	timer.Remove(sTimer)
	if sndLoop then
		Aeris.Fight.StopLoopSound(sndLoop)
	end
	if IsValid(entBeam) then
		entBeam:Remove()
	end
end

local function SpawnBeam(pPlayer)
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	local aAim = pPlayer:EyeAngles()
	local vDir = aAim:Forward()
	local vStart = pPlayer:GetShootPos() + vDir * 30

	local entBeam = ents.Create("heal_entity")
	if not IsValid(entBeam) then return end

	entBeam.AerisAttackType = ATTACK.Type
	entBeam:SetOwner(pPlayer)
	entBeam:SetPos(vStart)
	entBeam:SetAngles(aAim)
	entBeam:SetAnglesParticle(aAim)
	entBeam:SetParticle(ATTACK.Particle)
	entBeam:Spawn()

	local sndLoop = Aeris.Fight.StartLoopSound(entBeam, Aeris.Fight.Sounds.InsectWhirl, true, 0.75, 100)

	local nStartTime = CurTime()
	local nEndTime = nStartTime + ATTACK.Duration
	local sTimer = "Aeris.Fight:TourbillonInsectes:" .. entBeam:EntIndex()
	local tHit = {}
	local vPrev = vStart

	timer.Create(sTimer, 0.05, 0, function()
		if not IsValid(entBeam) or CurTime() >= nEndTime then
			DestroyBeam(entBeam, sTimer, sndLoop)

			return
		end

		local nElapsed = CurTime() - nStartTime
		local vPos = vStart + vDir * (ATTACK.Speed * nElapsed)

		if Aeris.Fight.ShouldStopSpellSegment and Aeris.Fight.ShouldStopSpellSegment(vPrev, vPos, pPlayer) then
			DestroyBeam(entBeam, sTimer, sndLoop)

			return
		end

		local tTrace = util.TraceHull({
			start = vPrev,
			endpos = vPos,
			mins = COLLISION_MINS,
			maxs = COLLISION_MAXS,
			filter = function(ent)
				if ent == pPlayer or ent == entBeam then return false end
				if IsValid(ent) and Aeris.Fight.IsTarget(ent) then return false end

				return true
			end,
			mask = MASK_SOLID
		})

		if tTrace.Hit then
			DestroyBeam(entBeam, sTimer, sndLoop)

			return
		end

		vPrev = vPos
		entBeam:SetPos(vPos)
		entBeam:SetAngles(aAim)
		entBeam:SetAnglesParticle(aAim)

		for _, ent in ipairs(ents.FindInSphere(vPos, ATTACK.HitRadius)) do
			if not IsValid(ent) or not Aeris.Fight.IsTarget(ent) or Aeris.Fight.IsFriendly(pPlayer, ent) or not ent:Alive() then continue end
			if tHit[ent] then continue end

			tHit[ent] = true

			local dmg = DamageInfo()
			dmg:SetDamage(ATTACK.Damage)
			dmg:SetAttacker(pPlayer)
			dmg:SetInflictor(entBeam)
			dmg:SetDamageType(DAMAGE_ORANGE)
			dmg:SetDamagePosition(ent:GetPos())
			ent:TakeDamageInfo(dmg)
			Aeris.Fight.PlaySound(ent, Aeris.Fight.Sounds.InsectWhirl, true, math.Rand(0.75, 1), math.random(90, 110))
		end
	end)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")
	SpawnBeam(pPlayer)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

