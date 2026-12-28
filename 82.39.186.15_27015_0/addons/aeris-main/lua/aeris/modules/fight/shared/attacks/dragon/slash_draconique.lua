-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/dragon/slash_draconique.lua
local ATTACK = {}

ATTACK.ID = "slash_draconique"
ATTACK.Name = "Draco-Griffe"
ATTACK.Description = "Une lame draconique projetée qui tranche les ennemis sur sa trajectoire"
ATTACK.Type = "dragon"
ATTACK.Icon = "aeris/attacks/dragon/dragon3.png"
ATTACK.Cooldown = 6
ATTACK.AttackDuration = 0.4

ATTACK.Damage = 30
ATTACK.Speed = 1000
ATTACK.Duration = 1.5
ATTACK.HitRadius = 70
ATTACK.CollisionRadius = 20
ATTACK.Particle = "[9]_dragon_slash"
ATTACK.ParticleAngleOffset = Angle(0, -90, 0)

local COLLISION_MINS = Vector(-ATTACK.CollisionRadius, -ATTACK.CollisionRadius, -ATTACK.CollisionRadius)
local COLLISION_MAXS = Vector(ATTACK.CollisionRadius, ATTACK.CollisionRadius, ATTACK.CollisionRadius)

PrecacheParticleSystem(ATTACK.Particle)

local function DestroySlash(entSlash, sTimer)
	timer.Remove(sTimer)
	if IsValid(entSlash) then
		entSlash:Remove()
	end
end

local function GetParticleAngles(aAim)
	return aAim + ATTACK.ParticleAngleOffset
end

local function SpawnSlash(pPlayer)
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	local aAim = pPlayer:EyeAngles()
	local aParticleAng = GetParticleAngles(aAim)
	local vDir = aAim:Forward()
	local vStart = pPlayer:GetShootPos() + vDir * 30

	local entSlash = ents.Create("heal_entity")
	if not IsValid(entSlash) then return end

	entSlash.AerisAttackType = ATTACK.Type
	entSlash:SetOwner(pPlayer)
	entSlash:SetPos(vStart)
	entSlash:SetAngles(aParticleAng)
	entSlash:SetAnglesParticle(aParticleAng)
	entSlash:SetParticle(ATTACK.Particle)
	entSlash:Spawn()

	local nStartTime = CurTime()
	local nEndTime = nStartTime + ATTACK.Duration
	local sTimer = "Aeris.Fight:SlashDraconique:" .. entSlash:EntIndex()
	local tHit = {}
	local vPrev = vStart

	timer.Create(sTimer, 0.05, 0, function()
		if not IsValid(entSlash) or CurTime() >= nEndTime then
			DestroySlash(entSlash, sTimer)

			return
		end

		local nElapsed = CurTime() - nStartTime
		local vPos = vStart + vDir * (ATTACK.Speed * nElapsed)

		if Aeris.Fight.ShouldStopSpellSegment and Aeris.Fight.ShouldStopSpellSegment(vPrev, vPos, pPlayer) then
			DestroySlash(entSlash, sTimer)

			return
		end

		local tTrace = util.TraceHull({
			start = vPrev,
			endpos = vPos,
			mins = COLLISION_MINS,
			maxs = COLLISION_MAXS,
			filter = function(ent)
				if ent == pPlayer or ent == entSlash then return false end
				if IsValid(ent) and Aeris.Fight.IsTarget(ent) then return false end

				return true
			end,
			mask = MASK_SOLID
		})

		if tTrace.Hit then
			DestroySlash(entSlash, sTimer)

			return
		end

		vPrev = vPos
		entSlash:SetPos(vPos)
		entSlash:SetAngles(aParticleAng)
		entSlash:SetAnglesParticle(aParticleAng)

		for _, ent in ipairs(ents.FindInSphere(vPos, ATTACK.HitRadius)) do
			if not IsValid(ent) or not Aeris.Fight.IsTarget(ent) or Aeris.Fight.IsFriendly(pPlayer, ent) or not ent:Alive() then continue end
			if tHit[ent] then continue end
			if Aeris.Fight.IsValidDamageTarget and not Aeris.Fight.IsValidDamageTarget(ent) then continue end

			tHit[ent] = true

			ent:AddEFlags(EFL_NO_DAMAGE_FORCES)

			local dmg = DamageInfo()
			dmg:SetDamage(ATTACK.Damage)
			dmg:SetAttacker(pPlayer)
			dmg:SetInflictor(entSlash)
			dmg:SetDamageType(DAMAGE_ORANGE)
			dmg:SetDamagePosition(ent:GetPos())
			ent:TakeDamageInfo(dmg)
		end
	end)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")
	pPlayer:EmitSound("aeris/combat/divers/sfx_energybladethrow.wav", 75, 100, 0.7)
	SpawnSlash(pPlayer)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

