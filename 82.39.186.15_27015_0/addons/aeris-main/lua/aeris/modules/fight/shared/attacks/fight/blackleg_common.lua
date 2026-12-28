-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/fight/blackleg_common.lua
Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Blackleg = Aeris.Fight.Blackleg or {}

local Blackleg = Aeris.Fight.Blackleg
local FORCED_VIEW_TIME = 3

function Blackleg.ClearStunnedEye(pPlayer)
	if pPlayer.stunnedEye and pPlayer.stunnedEye > 0 then
		pPlayer.stunnedEye = 0
	end
end

function Blackleg.ForceLookAt(pVictim, pAttacker)
	local vDir = pAttacker:GetPos() - pVictim:GetPos()
	vDir:Normalize()
	local aAngle = vDir:Angle()

	pVictim.forcedViewAngle = aAngle
	pVictim.forceViewAngleTime = CurTime() + FORCED_VIEW_TIME
	pVictim:SetEyeAngles(aAngle)
end

function Blackleg.ApplySpinBlowoff(pVictim, pAttacker, nForwardForce, nUpForce, fnOnLand, bOverride)
	Blackleg.ForceLookAt(pVictim, pAttacker)

	pVictim:Animation("m_beaten_spinblowoff_bound_start", {}, function()
		pVictim:Animation("m_beaten_spinblowoff_bound_loop", {
			rateFloat = 1,
			isLooped = true,
		})
	end)

	local vForce = Vector(0, 0, nUpForce or 250) + pAttacker:GetForward() * (nForwardForce or 400)
	pVictim:Velocity(vForce, function()
		pVictim.forcedViewAngle = nil
		pVictim:Animation("m_beaten_aerial_downtofloor_conect_tostand")
		if fnOnLand then
			fnOnLand()
		end
	end, bOverride)
end

function Blackleg.DealDamage(pAttacker, pVictim, nDamage, eInflictor)
	local dmgInfo = DamageInfo()
	dmgInfo:SetAttacker(pAttacker)
	dmgInfo:SetInflictor(IsValid(eInflictor) and eInflictor or pAttacker)
	dmgInfo:SetDamage(nDamage)
	dmgInfo:SetDamageType(DAMAGE_ORANGE)
	pVictim:TakeDamageInfo(dmgInfo)
end

function Blackleg.PlayRandomHitSound(pPlayer)
	pPlayer:EmitSound("aeris/combat/blackleg/hit_" .. math.random(1, 3) .. "_v2.wav", 80, 100)
end

function Blackleg.PlayRandomStunAnim(pPlayer)
	local tAnims = {
		"as_c000_fff_dmg_stunf retarget",
		"as_c000_fff_dmg_stunl retarget",
		"as_c000_fff_dmg_stunr retarget",
	}

	pPlayer:Animation(tAnims[math.random(1, 3)], {
		rateFloat = 1,
	})
end

function Blackleg.HitAnim(pVictim, pAttacker, bNoAnimation)
	if not SERVER or not IsValid(pVictim) or not IsValid(pAttacker) then return end

	local vAttackDir = (pAttacker:GetPos() - pVictim:GetPos()):GetNormalized()
	local vForward = pVictim:EyeAngles():Forward()
	local nDot = vForward:Dot(vAttackDir)
	local vCross = vForward:Cross(vAttackDir)
	local sAnim = "as_c000_fff_dmg_stunr retarget"

	if nDot > 0.5 then
		sAnim = "as_c000_fff_dmg_stunf retarget"
	elseif nDot < -0.5 then
		sAnim = "as_c000_fff_dmg_stunb retarget"
	elseif vCross.z > 0 then
		sAnim = "as_c000_fff_dmg_stunl retarget"
	end

	if not bNoAnimation then
		pVictim:Animation(sAnim)
	end
end

