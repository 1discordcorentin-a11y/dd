-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/air/bond.lua
local ATTACK = {}

ATTACK.ID = "bond"
ATTACK.Name = "Bond"
ATTACK.Description = "Un saut propulsé qui blesse les ennemis autour au décollage"
ATTACK.Type = "air"
ATTACK.Icon = "aeris/attacks/air/air2.png"
ATTACK.Cooldown = 6
ATTACK.AttackDuration = 1

ATTACK.Damage = 25
ATTACK.Radius = 200
ATTACK.JumpForce = 1000
ATTACK.Particle = "dust_conquer_ring_little"

local function GetGroundPos(pPlayer)
	local vOrigin = pPlayer:GetPos()
	local tTrace = util.TraceLine({
		start = vOrigin + Vector(0, 0, 50),
		endpos = vOrigin - Vector(0, 0, 500),
		filter = pPlayer,
		mask = MASK_SOLID_BRUSHONLY,
	})

	if tTrace.Hit then
		return tTrace.HitPos
	end

	return vOrigin
end

local function DealTakeoffDamage(pPlayer)
	for _, ent in ipairs(ents.FindInSphere(pPlayer:GetPos(), ATTACK.Radius)) do
		if Aeris.Fight.IsFriendly(pPlayer, ent) or not Aeris.Fight.IsValidDamageTarget(ent) then continue end

		local dmg = DamageInfo()
		dmg:SetDamage(ATTACK.Damage)
		dmg:SetAttacker(pPlayer)
		dmg:SetInflictor(pPlayer)
		dmg:SetDamageType(DAMAGE_ORANGE)
		dmg:SetDamagePosition(ent:GetPos())
		ent:TakeDamageInfo(dmg)
	end
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")

	local vGroundPos = GetGroundPos(pPlayer)
	ParticleEffect(ATTACK.Particle, vGroundPos, Angle(0, 0, 0), pPlayer)

	DealTakeoffDamage(pPlayer)
	pPlayer:SetVelocity(Vector(0, 0, ATTACK.JumpForce))
	Aeris.Fight.PlaySound(pPlayer, Aeris.Fight.Sounds.CastWhoosh, true, 0.95, math.random(100, 115))

	local sndLoop = Aeris.Fight.StartLoopSound(pPlayer, Aeris.Fight.Sounds.WindAmbient, true, 0.7, 100)
	timer.Simple(1.5, function()
		if sndLoop then
			Aeris.Fight.StopLoopSound(sndLoop)
		end
	end)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

