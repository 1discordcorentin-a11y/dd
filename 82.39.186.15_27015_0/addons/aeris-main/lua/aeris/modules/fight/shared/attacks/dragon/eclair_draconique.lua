-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/dragon/eclair_draconique.lua
local ATTACK = {}

ATTACK.ID = "eclair_draconique"
ATTACK.Name = "Draco-Énergie"
ATTACK.Description = "Une chaîne d'éclairs draconiques qui frappe devant soi"
ATTACK.Type = "dragon"
ATTACK.Icon = "aeris/attacks/dragon/dragon4.png"
ATTACK.Cooldown = 8
ATTACK.AttackDuration = 1

ATTACK.Damage = 17
ATTACK.Distance = 800
ATTACK.Spacing = 90
ATTACK.StartOffset = 80
ATTACK.HitRadius = 75
ATTACK.StrikeDelay = 0.06
ATTACK.SlowMultiplier = 0.6
ATTACK.SlowDuration = 1.5
ATTACK.Particle = "[5]_red_thunder"

PrecacheParticleSystem(ATTACK.Particle)

local function SnapToGround(vPos, tFilter)
	local tTrace = util.TraceLine({
		start = vPos + Vector(0, 0, 96),
		endpos = vPos - Vector(0, 0, 768),
		filter = tFilter,
		mask = MASK_SOLID_BRUSHONLY
	})

	if tTrace.Hit then
		return tTrace.HitPos
	end

	return vPos
end

local function GetLineDistance(pPlayer, vForward)
	local vOrigin = pPlayer:GetPos() + Vector(0, 0, 40)
	local tWall = util.TraceLine({
		start = vOrigin,
		endpos = vOrigin + vForward * ATTACK.Distance,
		filter = pPlayer,
		mask = MASK_SOLID
	})

	if tWall.Hit then
		return math.max(tWall.Fraction * ATTACK.Distance - 20, ATTACK.StartOffset)
	end

	return ATTACK.Distance
end

local function StrikeAt(pPlayer, vPos, tHit)
	if not IsValid(pPlayer) then return end

	ParticleEffect(ATTACK.Particle, vPos + Vector(0, 0, 4), angle_zero)
	Aeris.Fight.PlaySound(vPos, Aeris.Fight.Sounds.ElectricImpact, true, math.Rand(0.75, 1), math.random(90, 110))

	for _, ent in ipairs(ents.FindInSphere(vPos, ATTACK.HitRadius)) do
		if not IsValid(ent) or not Aeris.Fight.IsTarget(ent) or Aeris.Fight.IsFriendly(pPlayer, ent) or not ent:Alive() then continue end
		if tHit[ent] then continue end
		if Aeris.Fight.IsValidDamageTarget and not Aeris.Fight.IsValidDamageTarget(ent) then continue end

		tHit[ent] = true

		ent:AddEFlags(EFL_NO_DAMAGE_FORCES)

		local dmg = DamageInfo()
		dmg:SetDamage(ATTACK.Damage)
		dmg:SetAttacker(pPlayer)
		dmg:SetInflictor(pPlayer)
		dmg:SetDamageType(DAMAGE_ORANGE)
		dmg:SetDamagePosition(ent:GetPos())
		ent:TakeDamageInfo(dmg)
		ent:AddSpeed(ATTACK.SlowMultiplier, ATTACK.SlowDuration)
	end
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")

	local aAng = Angle(0, pPlayer:EyeAngles().y, 0)
	local vForward = aAng:Forward()
	local vOrigin = pPlayer:GetPos()
	local nMaxDist = GetLineDistance(pPlayer, vForward)
	local eLocked = Aeris.Fight.GetHomingTarget(pPlayer, ATTACK.Distance)
	local tHit = {}
	local nStrike = 0

	for nDist = ATTACK.StartOffset, nMaxDist, ATTACK.Spacing do
		nStrike = nStrike + 1
		local nDelay = (nStrike - 1) * ATTACK.StrikeDelay
		local vFlat = vOrigin + vForward * nDist

		timer.Simple(nDelay, function()
			if not IsValid(pPlayer) or not pPlayer:Alive() then return end

			if not Aeris.Fight.CanHitLocked(pPlayer, eLocked) then
				StrikeAt(pPlayer, SnapToGround(vFlat, pPlayer), tHit)

				return
			end

			local vPath = eLocked:GetPos() - vOrigin
			vPath.z = 0
			local bReached = nDist + ATTACK.Spacing > vPath:Length() or nDist + ATTACK.Spacing > nMaxDist
			if bReached and not tHit[eLocked] then
				StrikeAt(pPlayer, eLocked:GetPos(), tHit)
			else
				StrikeAt(pPlayer, SnapToGround(vOrigin + vPath:GetNormalized() * nDist, pPlayer), tHit)
			end
		end)
	end
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

