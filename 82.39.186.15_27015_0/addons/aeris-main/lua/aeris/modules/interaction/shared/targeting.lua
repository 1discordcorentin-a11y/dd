-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/interaction/shared/targeting.lua
local CFG = Aeris.Interaction.Config

local WALL_MASK = MASK_SOLID_BRUSHONLY

local function getBodyBounds(eEntity)
	local vMins, vMaxs = eEntity:OBBMins(), eEntity:OBBMaxs()
	if not Aeris.Fight.IsPokemonPlayer(eEntity) then return vMins, vMaxs end

	local vModelMins, vModelMaxs = eEntity:GetModelBounds()
	for iAxis = 1, 2 do
		local flRadius = math.min(-vModelMins[iAxis], vModelMaxs[iAxis], CFG.MaxBodyRadius)
		vMins[iAxis] = math.min(vMins[iAxis], -flRadius)
		vMaxs[iAxis] = math.max(vMaxs[iAxis], flRadius)
	end
	vMaxs.z = math.max(vMaxs.z, math.min(vModelMaxs.z, CFG.MaxBodyHeight))

	return vMins, vMaxs
end

function Aeris.Interaction.GetBodyPoint(eEntity, vFrom)
	local vMins, vMaxs = getBodyBounds(eEntity)
	local vOrigin, aYaw = eEntity:GetPos(), Angle(0, eEntity:EyeAngles().y, 0)
	local vLocal = WorldToLocal(vFrom, angle_zero, vOrigin, aYaw)
	for iAxis = 1, 3 do
		vLocal[iAxis] = math.Clamp(vLocal[iAxis], vMins[iAxis], vMaxs[iAxis])
	end

	return (LocalToWorld(vLocal, angle_zero, vOrigin, aYaw))
end

function Aeris.Interaction.GetDistance(ply, eTarget)
	local vTarget = Aeris.Interaction.GetBodyPoint(eTarget, ply:WorldSpaceCenter())

	return Aeris.Interaction.GetBodyPoint(ply, vTarget):Distance(vTarget)
end

function Aeris.Interaction.IsVisible(ply, eTarget)
	local tTrace = {start = ply:EyePos(), filter = {ply, eTarget}, mask = WALL_MASK}
	for _, vEnd in ipairs({eTarget:EyePos(), eTarget:WorldSpaceCenter()}) do
		tTrace.endpos = vEnd
		if not util.TraceLine(tTrace).Hit then return true end
	end

	return false
end

function Aeris.Interaction.IsTargetable(eTarget)
	if not IsValid(eTarget) or not eTarget:IsPlayer() or eTarget:GetNoDraw() then return false end
	if Aeris.Balloon.IsAboard(eTarget) then return false end

	return eTarget:Alive() and not Aeris.Fight.IsStaffOnDuty(eTarget) and not Aeris.PokemonCatch:IsPokemonInBall(eTarget)
end

function Aeris.Interaction.IsInReach(ply, eTarget, flMargin)
	return Aeris.Interaction.GetDistance(ply, eTarget) <= CFG.MaxDistance + (flMargin or 0)
end

