-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/steel/meulage.lua
local ATTACK = {}

ATTACK.ID = "meulage"
ATTACK.Name = "Lancécrou"
ATTACK.Description = "Des lames d'acier projetées qui tranchent les ennemis sur leur trajectoire"
ATTACK.Type = "steel"
ATTACK.Icon = "aeris/attacks/steel/steel1.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1

ATTACK.Damage = 48
ATTACK.Distance = 700
ATTACK.TargetTraceSize = 40
ATTACK.Speed = 1400
ATTACK.LifeTime = 2
ATTACK.LateralOffset = 60
ATTACK.ForwardOffset = 35
ATTACK.InwardTilt = 30
ATTACK.StickDuration = 2.5
ATTACK.TickInterval = 0.2
ATTACK.TickDamage = 2
ATTACK.StickLateralOffset = 25
ATTACK.StickHeightOffset = 40
ATTACK.Entity = "steel_gear"

local function GetAimedTarget(pPlayer)
	return Aeris.Fight.GetAimedPlayer(pPlayer, ATTACK.Distance, ATTACK.TargetTraceSize)
end

local function SpawnGear(pPlayer, pTarget, nSide)
	local eGear = ents.Create(ATTACK.Entity)
	if not IsValid(eGear) then return end

	local vToTarget = pTarget:WorldSpaceCenter() - pPlayer:GetShootPos()
	if vToTarget:IsZero() then
		vToTarget = pPlayer:GetAimVector()
	else
		vToTarget:Normalize()
	end

	local aDir = vToTarget:Angle()
	local vRight = aDir:Right()
	local vStart = pPlayer:GetShootPos()
		+ vToTarget * ATTACK.ForwardOffset
		+ vRight * (ATTACK.LateralOffset * nSide)

	local aAng = Angle(aDir)
	aAng:RotateAroundAxis(aAng:Forward(), 90)
	aAng:RotateAroundAxis(vToTarget, -nSide * ATTACK.InwardTilt)

	eGear.AerisAttackType = ATTACK.Type
	eGear:SetOwner(pPlayer)
	eGear:SetPos(vStart)
	eGear.Damage = ATTACK.Damage
	eGear.Speed = ATTACK.Speed
	eGear.MoveDir = vToTarget
	eGear.SpinSide = nSide
	eGear.BaseAng = Angle(aAng)
	eGear.StickDuration = ATTACK.StickDuration
	eGear.TickInterval = ATTACK.TickInterval
	eGear.TickDamage = ATTACK.TickDamage
	eGear.StickLateralOffset = ATTACK.StickLateralOffset
	eGear.StickHeightOffset = ATTACK.StickHeightOffset
	eGear.InwardTilt = ATTACK.InwardTilt
	eGear:Spawn()
	eGear:Activate()
	eGear:SetAngles(aAng)
	eGear:SetSpinSide(nSide)

	timer.Simple(ATTACK.LifeTime, function()
		if IsValid(eGear) and not eGear._stuck then
			eGear:Remove()
		end
	end)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	local pTarget = GetAimedTarget(pPlayer)
	if not IsValid(pTarget) then return false end

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")
	Aeris.Fight.PlaySound(pPlayer, Aeris.Fight.Sounds.SteelCast, true, 0.7, math.random(105, 115))

	local sndLoop = Aeris.Fight.StartLoopSound(pPlayer, Aeris.Fight.Sounds.SteelLoop, true, 0.65, 100)
	timer.Simple(ATTACK.LifeTime + ATTACK.StickDuration, function()
		if sndLoop then
			Aeris.Fight.StopLoopSound(sndLoop)
		end
	end)

	SpawnGear(pPlayer, pTarget, -1)
	SpawnGear(pPlayer, pTarget, 1)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

Aeris.Fight.RegisterTargetAimPreview("Meulage", ATTACK.ID, ATTACK.Type, 1, GetAimedTarget)

