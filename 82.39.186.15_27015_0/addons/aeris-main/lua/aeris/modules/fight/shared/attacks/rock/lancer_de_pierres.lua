-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/rock/lancer_de_pierres.lua
local ATTACK = {}

ATTACK.ID = "lancer_de_pierres"
ATTACK.Name = "Jet-Pierres"
ATTACK.Description = "Une salve de pierres projetées qui frappent les ennemis devant soi"
ATTACK.Type = "rock"
ATTACK.Icon = "aeris/attacks/rock/rock1.png"
ATTACK.Cooldown = 3
ATTACK.AttackDuration = 1

ATTACK.Damage = 9
ATTACK.RockCount = 6
ATTACK.HomingCount = 3
ATTACK.Speed = 800
ATTACK.LifeTime = 4
ATTACK.SpreadYaw = 18 / 2
ATTACK.SpreadPitch = 8 / 2
ATTACK.UpForce = 180
ATTACK.GravityScale = 0.8
ATTACK.Scale = 0.8
ATTACK.BounceFactor = 0.55
ATTACK.HitParticle = "martialhit_glow"
ATTACK.Entity = "rock_projectile"
ATTACK.Model = "models/aeris/combat/rocher/rocher.mdl"

PrecacheParticleSystem(ATTACK.HitParticle)

local function SpawnRock(pPlayer, aDir, bCanHome)
	local vDir = aDir:Forward()
	local vStart = pPlayer:GetShootPos() + vDir * 50 + pPlayer:GetRight() * math.Rand(-10, 10)

	local ent = ents.Create(ATTACK.Entity)
	if not IsValid(ent) then return end

	local vLaunch = vDir * ATTACK.Speed + Vector(0, 0, ATTACK.UpForce)

	ent.AerisAttackType = ATTACK.Type
	ent.RockModel = ATTACK.Model
	ent.Damage = ATTACK.Damage
	ent.Speed = ATTACK.Speed
	ent.LifeTime = ATTACK.LifeTime
	ent.Scale = ATTACK.Scale
	ent.BounceFactor = ATTACK.BounceFactor
	ent.GravityScale = ATTACK.GravityScale
	ent.HitParticle = ATTACK.HitParticle
	ent.LaunchVelocity = vLaunch
	ent.CanHome = bCanHome

	ent:SetOwner(pPlayer)
	ent:SetPos(vStart)
	ent:SetAngles(Angle(math.Rand(0, 360), math.Rand(0, 360), math.Rand(0, 360)))
	ent:Spawn()
	ent:Activate()

	if ent.ApplyLaunch then
		ent:ApplyLaunch()
	else
		local phys = ent:GetPhysicsObject()
		if IsValid(phys) then
			phys:EnableMotion(true)
			phys:Wake()
			phys:SetVelocityInstantaneous(vLaunch)
			phys:AddAngleVelocity(Vector(
				math.Rand(-600, 600),
				math.Rand(-600, 600),
				math.Rand(-600, 600)
			))
		end
	end
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")

	pPlayer:EmitSound("physics/concrete/concrete_break2.wav", 75, 110, 0.7)

	local aAim = pPlayer:EyeAngles()
	local nCount = ATTACK.RockCount
	local nYawStep = (nCount > 1) and (ATTACK.SpreadYaw * 2 / (nCount - 1)) or 0

	for i = 1, nCount do
		local nYawOffset = -ATTACK.SpreadYaw + (i - 1) * nYawStep
		local aDir = Angle(
			aAim.p + math.Rand(-ATTACK.SpreadPitch, ATTACK.SpreadPitch),
			aAim.y + nYawOffset + math.Rand(-2, 2),
			0
		)

		SpawnRock(pPlayer, aDir, i <= ATTACK.HomingCount)
	end
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

