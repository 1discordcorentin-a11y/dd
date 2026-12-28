-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/dark/boule_d_ombre.lua
local ATTACK = {}

ATTACK.ID = "boule_d_ombre"
ATTACK.Name = "Vibrobscur"
ATTACK.Description = "Un projectile d'ombre qui blesse la cible touchée et obscurcit sa vue"
ATTACK.Type = "dark"
ATTACK.Icon = "aeris/attacks/dark/dark1.png"
ATTACK.Cooldown = 6
ATTACK.AttackDuration = 1

ATTACK.Damage = 30
ATTACK.Speed = 900
ATTACK.Lifetime = 2.5
ATTACK.HitRadius = 50
ATTACK.CollisionRadius = 18
ATTACK.DebuffDuration = 2
ATTACK.Particle = "[1]_rock_parent"
ATTACK.HitParticle = "martialhit_starshadow"

local COLLISION_MINS = Vector(-ATTACK.CollisionRadius, -ATTACK.CollisionRadius, -ATTACK.CollisionRadius)
local COLLISION_MAXS = Vector(ATTACK.CollisionRadius, ATTACK.CollisionRadius, ATTACK.CollisionRadius)

PrecacheParticleSystem(ATTACK.Particle)
PrecacheParticleSystem(ATTACK.HitParticle)

local function DestroyOrb(entOrb, sTimer, vPos, bHit)
	timer.Remove(sTimer)
	if not IsValid(entOrb) then return end

	if bHit then
		ParticleEffect(ATTACK.HitParticle, vPos, angle_zero)
	end

	entOrb:Remove()
end

local function SpawnOrb(pPlayer)
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	local aDir = pPlayer:EyeAngles()
	local vDir = aDir:Forward()
	local vStart = pPlayer:GetShootPos() + vDir * 30

	local entOrb = ents.Create("heal_entity")
	if not IsValid(entOrb) then return end

	entOrb.AerisAttackType = ATTACK.Type
	entOrb:SetOwner(pPlayer)
	entOrb:SetPos(vStart)
	entOrb:SetAngles(aDir)
	entOrb:SetParticle(ATTACK.Particle)
	entOrb:Spawn()

	local nStartTime = CurTime()
	local nEndTime = nStartTime + ATTACK.Lifetime
	local sTimer = "Aeris.Fight:BouleDOmbre:" .. entOrb:EntIndex()
	local tHit = {}
	local vPrev = vStart

	timer.Create(sTimer, 0.05, 0, function()
		if not IsValid(entOrb) or CurTime() >= nEndTime then
			DestroyOrb(entOrb, sTimer, IsValid(entOrb) and entOrb:GetPos() or vPrev, false)

			return
		end

		local nElapsed = CurTime() - nStartTime
		local vPos = vStart + vDir * (ATTACK.Speed * nElapsed)

		if Aeris.Fight.ShouldStopSpellSegment and Aeris.Fight.ShouldStopSpellSegment(vPrev, vPos, pPlayer) then
			Aeris.Fight.PlaySound(vPrev, Aeris.Fight.Sounds.ProjectileHit, true, math.Rand(0.75, 1), math.random(90, 110))
			DestroyOrb(entOrb, sTimer, vPrev, true)

			return
		end

		local tTrace = util.TraceHull({
			start = vPrev,
			endpos = vPos,
			mins = COLLISION_MINS,
			maxs = COLLISION_MAXS,
			filter = function(ent)
				if ent == pPlayer or ent == entOrb then return false end
				if IsValid(ent) and Aeris.Fight.IsTarget(ent) then return false end

				return true
			end,
			mask = MASK_SOLID
		})

		if tTrace.Hit then
			Aeris.Fight.PlaySound(tTrace.HitPos, Aeris.Fight.Sounds.ProjectileHit, true, math.Rand(0.75, 1), math.random(90, 110))
			DestroyOrb(entOrb, sTimer, tTrace.HitPos, true)

			return
		end

		vPrev = vPos
		entOrb:SetPos(vPos)
		entOrb:SetAngles(aDir)

		for _, ent in ipairs(ents.FindInSphere(vPos, ATTACK.HitRadius)) do
			if not IsValid(ent) or not Aeris.Fight.IsTarget(ent) or Aeris.Fight.IsFriendly(pPlayer, ent) or not ent:Alive() then continue end
			if tHit[ent] then continue end

			tHit[ent] = true

			local dmg = DamageInfo()
			dmg:SetDamage(ATTACK.Damage)
			dmg:SetAttacker(pPlayer)
			dmg:SetInflictor(entOrb)
			dmg:SetDamageType(DAMAGE_ORANGE)
			dmg:SetDamagePosition(ent:GetPos())
			ent:TakeDamageInfo(dmg)

			ent:AddDarkZoneEffect(ATTACK.DebuffDuration)
			Aeris.Fight.PlaySound(ent, Aeris.Fight.Sounds.DarkStrike, true, math.Rand(0.75, 1), math.random(90, 110))
			DestroyOrb(entOrb, sTimer, vPos, true)

			return
		end
	end)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")
	Aeris.Fight.PlaySound(pPlayer, Aeris.Fight.Sounds.DarkCast, true, 0.95, math.random(96, 104))
	SpawnOrb(pPlayer)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

