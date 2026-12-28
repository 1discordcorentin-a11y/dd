-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/insect/infestation.lua
local ATTACK = {}

ATTACK.ID = "infestation"
ATTACK.Name = "Harcèlement"
ATTACK.Description = "Un essaim d'insectes qui explose autour de soi puis ronge les ennemis touchés"
ATTACK.Type = "insect"
ATTACK.Icon = "aeris/attacks/insect/insect4.png"
ATTACK.Cooldown = 14
ATTACK.AttackDuration = 1

ATTACK.Damage = 6
ATTACK.ExplosionDamage = 18
ATTACK.Radius = 320
ATTACK.ChargeDuration = 3
ATTACK.TickDuration = 4.5
ATTACK.TickInterval = 0.5
ATTACK.HeightOffset = 40
ATTACK.ChestBoneIndex = 4
ATTACK.ChargeParticle = "solve_ab_02_prison"
ATTACK.SwarmParticle = "corpinsect"

local CHEST_BONE_CANDIDATES = {
	"ValveBiped.Bip01_Spine2",
	"Spine2",
	"spine_02",
	"ValveBiped.Bip01_Spine4",
	"Spine",
	"spine"
}

PrecacheParticleSystem(ATTACK.ChargeParticle)
PrecacheParticleSystem(ATTACK.SwarmParticle)

local function IsValidTarget(pPlayer, pTarget)
	if not IsValid(pTarget) or not Aeris.Fight.IsTarget(pTarget) or Aeris.Fight.IsFriendly(pPlayer, pTarget) or not pTarget:Alive() then
		return false
	end
	if Aeris.Fight.IsTrainerPlayer and Aeris.Fight.IsTrainerPlayer(pTarget) then
		return false
	end
	if Aeris.Fight.IsValidDamageTarget and not Aeris.Fight.IsValidDamageTarget(pTarget) then
		return false
	end

	return true
end

local function GetChargeTimerName(pPlayer)
	return "Aeris.Fight:Infestation:Charge:" .. pPlayer:EntIndex()
end

local function GetSwarmTimerName(pAttacker, pTarget)
	return "Aeris.Fight:Infestation:Swarm:" .. pAttacker:EntIndex() .. ":" .. pTarget:EntIndex()
end

local function ResolveChestBone(pEnt)
	if not IsValid(pEnt) then return end

	if Aeris.ACC and Aeris.ACC.Config and Aeris.ACC.Config.Bones then
		local tChest = Aeris.ACC.Config.Bones[ATTACK.ChestBoneIndex]
		if tChest and tChest.bone then
			local iBone = pEnt:LookupBone(tChest.bone)
			if iBone then
				return iBone
			end
		end
	end

	if Aeris.Bones and Aeris.Bones.ResolveSpineBone then
		local iBone = Aeris.Bones:ResolveSpineBone(pEnt)
		if iBone then
			return iBone
		end
	end

	for _, sBone in ipairs(CHEST_BONE_CANDIDATES) do
		local iBone = pEnt:LookupBone(sBone)
		if iBone then
			return iBone
		end
	end
end

local function GetChestWorldPos(pEnt, iBone)
	if iBone and Aeris.Bones and Aeris.Bones.GetBoneWorldPos then
		local vPos = Aeris.Bones:GetBoneWorldPos(pEnt, iBone)
		if isvector(vPos) then
			return vPos
		end
	end

	if iBone then
		local vPos = pEnt:GetBonePosition(iBone)
		if isvector(vPos) then
			return vPos
		end
	end

	if Aeris.Bones and Aeris.Bones.GetCenterPos then
		local vCenter = Aeris.Bones:GetCenterPos(pEnt)
		if isvector(vCenter) then
			return vCenter
		end
	end

	return pEnt:WorldSpaceCenter()
end

local function SpawnFollowerParticle(pOwner, pParent, sParticle)
	local entParticle = ents.Create("heal_entity")
	if not IsValid(entParticle) then return end

	local iBone = ResolveChestBone(pParent)
	local vPos = GetChestWorldPos(pParent, iBone)
	local vLocalPos = Aeris.Bones
		and Aeris.Bones.WorldToParentLocal
		and Aeris.Bones:WorldToParentLocal(pParent, vPos)
		or pParent:WorldToLocal(vPos)

	entParticle.AerisAttackType = ATTACK.Type
	entParticle:SetOwner(pOwner)
	entParticle:SetPos(vPos)
	entParticle:SetAngles(angle_zero)
	entParticle:SetParticle(sParticle)
	entParticle:Spawn()
	entParticle:SetParent(pParent)
	entParticle:SetLocalPos(vLocalPos)
	entParticle:SetLocalAngles(angle_zero)

	return entParticle
end

local function DealTickDamage(pPlayer, pTarget, entInflictor)
	if not IsValidTarget(pPlayer, pTarget) then return false end

	pTarget:AddEFlags(EFL_NO_DAMAGE_FORCES)

	local vDmgPos = IsValid(entInflictor) and entInflictor:GetPos() or GetChestWorldPos(pTarget, ResolveChestBone(pTarget))

	local dmg = DamageInfo()
	dmg:SetDamage(ATTACK.Damage)
	dmg:SetAttacker(pPlayer)
	dmg:SetInflictor(IsValid(entInflictor) and entInflictor or pPlayer)
	dmg:SetDamageType(DAMAGE_ORANGE)
	dmg:SetDamagePosition(vDmgPos)
	pTarget:TakeDamageInfo(dmg)

	Aeris.Fight.PlaySound(pTarget, Aeris.Fight.Sounds.InfestationTick, true, math.Rand(0.55, 0.75), math.random(95, 110))

	return true
end

local function ApplySwarm(pPlayer, pTarget)
	if not IsValidTarget(pPlayer, pTarget) then return end

	local sTimer = GetSwarmTimerName(pPlayer, pTarget)
	timer.Remove(sTimer)

	local entSwarm = SpawnFollowerParticle(pPlayer, pTarget, ATTACK.SwarmParticle)
	if not IsValid(entSwarm) then return end

	local sndLoop = Aeris.Fight.StartLoopSound(entSwarm, Aeris.Fight.Sounds.InfestationSwarmLoop, true, 0.65, 100)
	local nEndTime = CurTime() + ATTACK.TickDuration

	local function StopSwarm()
		timer.Remove(sTimer)
		if sndLoop then
			Aeris.Fight.StopLoopSound(sndLoop)
		end
		if IsValid(entSwarm) then
			entSwarm:Remove()
		end
	end

	local function TickSwarm()
		if not IsValid(pPlayer)
			or not pPlayer:Alive()
			or not IsValid(entSwarm)
			or CurTime() >= nEndTime
			or not DealTickDamage(pPlayer, pTarget, entSwarm)
		then
			StopSwarm()

			return
		end
	end

	TickSwarm()
	timer.Create(sTimer, ATTACK.TickInterval, 0, TickSwarm)
end

local function DealExplosionDamage(pPlayer, pTarget, entInflictor)
	if not IsValidTarget(pPlayer, pTarget) then return false end

	pTarget:AddEFlags(EFL_NO_DAMAGE_FORCES)

	local vDmgPos = IsValid(entInflictor) and entInflictor:GetPos() or GetChestWorldPos(pTarget, ResolveChestBone(pTarget))

	local dmg = DamageInfo()
	dmg:SetDamage(ATTACK.ExplosionDamage)
	dmg:SetAttacker(pPlayer)
	dmg:SetInflictor(IsValid(entInflictor) and entInflictor or pPlayer)
	dmg:SetDamageType(DAMAGE_ORANGE)
	dmg:SetDamagePosition(vDmgPos)
	pTarget:TakeDamageInfo(dmg)

	return true
end

local function ExplodeCharge(pPlayer, entCharge, sndLoop)
	if sndLoop then
		Aeris.Fight.StopLoopSound(sndLoop)
	end

	if not IsValid(pPlayer) or not pPlayer:Alive() then
		if IsValid(entCharge) then
			entCharge:Remove()
		end

		return
	end

	local vPos = pPlayer:GetPos()
	Aeris.Fight.PlaySound(vPos, Aeris.Fight.Sounds.InfestationExplode, true, 1, math.random(94, 106))

	if IsValid(entCharge) then
		SafeRemoveEntityDelayed(entCharge, 0.75)
	end

	for _, ent in ipairs(ents.FindInSphere(vPos, ATTACK.Radius)) do
		if not IsValidTarget(pPlayer, ent) then continue end

		DealExplosionDamage(pPlayer, ent, entCharge)
		ApplySwarm(pPlayer, ent)
	end
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	local sChargeTimer = GetChargeTimerName(pPlayer)
	timer.Remove(sChargeTimer)

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")
	Aeris.Fight.PlaySound(pPlayer, Aeris.Fight.Sounds.InfestationCast, true, 0.95, math.random(96, 104))

	local entCharge = SpawnFollowerParticle(pPlayer, pPlayer, ATTACK.ChargeParticle)
	if not IsValid(entCharge) then return end

	local sndLoop = Aeris.Fight.StartLoopSound(entCharge, Aeris.Fight.Sounds.InfestationChargeLoop, true, 0.7, 100)

	timer.Create(sChargeTimer, ATTACK.ChargeDuration, 1, function()
		ExplodeCharge(pPlayer, entCharge, sndLoop)
	end)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

