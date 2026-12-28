-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/interaction/client/targeting.lua
local WIDE_CONE = 0.25
local NARROW_CONE = 0.9
local SEARCH_DISTANCE = 400
local ANGLE_WEIGHT = 60
local STICKY_BONUS = 15

local pCurrent

local function isAttackKey(ply)
	local sKey = input.LookupBinding("+menu_context")
	if not sKey or not Aeris.Fight.IsPokemonPlayer(ply) then return false end

	local iKey = input.GetKeyCode(sKey)
	for _, sBind in ipairs(Aeris.Fight.Config.BindSlots) do
		if Aeris.Bind:GetBindCode(sBind) == iKey then return true end
		if Aeris.Bind:GetBindCode(Aeris.Bind:GetSecondaryConVar(sBind)) == iKey then return true end
	end

	return false
end

local function isAllowed(eTarget)
	return eTarget ~= LocalPlayer() and Aeris.Interaction.IsTargetable(eTarget)
end

local function getScore(ply, eTarget, flCone)
	local flDistance = Aeris.Interaction.GetDistance(ply, eTarget)
	if flDistance > Aeris.Interaction.Config.MaxDistance then return end

	local vDirection = Aeris.Interaction.GetBodyPoint(eTarget, ply:WorldSpaceCenter()) - ply:GetPos()
	vDirection.z = 0
	local flFacing = 1
	if vDirection:Length2DSqr() > 1 then
		flFacing = vDirection:GetNormalized():Dot(Angle(0, ply:EyeAngles().y, 0):Forward())
	end
	if flFacing < flCone then return end

	return flDistance + (1 - flFacing) * ANGLE_WEIGHT - (eTarget == pCurrent and STICKY_BONUS or 0)
end

local function findNearest(ply)
	local flCone = isAttackKey(ply) and NARROW_CONE or WIDE_CONE
	local vOrigin = ply:GetPos()
	local pBest, flBest
	for _, pTarget in player.Iterator() do
		if pTarget:IsDormant() or pTarget:GetPos():DistToSqr(vOrigin) > SEARCH_DISTANCE ^ 2 then continue end
		if not isAllowed(pTarget) or pTarget:GetNW2Bool("Aeris:Carried") then continue end

		local flScore = getScore(ply, pTarget, flCone)
		if flScore and (not flBest or flScore < flBest) and Aeris.Interaction.IsVisible(ply, pTarget) then
			pBest, flBest = pTarget, flScore
		end
	end

	return pBest
end

function Aeris.Interaction.IsBusy(ply)
	if not ply:Alive() or ply:InPVP() or Aeris.Epreuve.IsInTrial(ply) then return true end
	if ply:InVehicle() and not Aeris.Seats.IsSeated(ply) then return true end
	if ply:GetNW2Bool("Aeris:Carried") or ply:GetNW2Bool("Aeris:Carrying") then return true end
	if Aeris.PokemonCatch:IsPokemonInBall(ply) then return true end

	return Aeris.Montures:GetPokemon(ply) ~= nil or Aeris.Montures:GetRider(ply) ~= nil
end

function Aeris.Interaction.GetTargetPlayer()
	local ply = LocalPlayer()
	if ply:InPVP() and isAttackKey(ply) then return end

	local eAimed = ply:GetEyeTrace().Entity
	if isAllowed(eAimed) and Aeris.Interaction.IsInReach(ply, eAimed) then
		pCurrent = eAimed
	else
		pCurrent = not Aeris.Interaction.IsBusy(ply) and findNearest(ply) or nil
	end

	return pCurrent
end

