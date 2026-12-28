-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/zafx/shared/sh_target.lua
local AIM_HULL = 40
local GROUND_TRACE = 500

Aeris.ZaFx.GroundLift = 40

function Aeris.ZaFx.GetGround(vPos, pPlayer)
	local tTrace = util.TraceLine({
		start = vPos + Vector(0, 0, Aeris.ZaFx.GroundLift),
		endpos = vPos - Vector(0, 0, GROUND_TRACE),
		filter = pPlayer,
		mask = MASK_SOLID_BRUSHONLY
	})

	return tTrace.Hit and tTrace.HitPos or vPos
end

function Aeris.ZaFx.GetAimPoint(pPlayer, nRange)
	local vEye = pPlayer:GetShootPos()

	return util.TraceLine({start = vEye, endpos = vEye + pPlayer:GetAimVector() * nRange, filter = pPlayer}).HitPos
end

function Aeris.ZaFx.GetTargetPoint(pPlayer, nRange)
	local eTarget = Aeris.Fight.GetAimedPlayer(pPlayer, nRange, AIM_HULL)

	return eTarget and eTarget:WorldSpaceCenter() or Aeris.ZaFx.GetAimPoint(pPlayer, nRange)
end

function Aeris.ZaFx.GetZonePoint(eTarget, tAttack)
	if not tAttack.Ground then return eTarget:WorldSpaceCenter() end

	return Aeris.ZaFx.GetGround(eTarget:GetPos(), eTarget)
end

