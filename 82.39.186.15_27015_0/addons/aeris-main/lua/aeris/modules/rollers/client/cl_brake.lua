-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/rollers/client/cl_brake.lua
local tConfig = Aeris.Rollers.Config

local SIDES = {-1, 1}
local TRACE_UP = 8
local TRACE_DOWN = 16

local tMarks = setmetatable({}, {__mode = "k"})

local function dropMarks(ply, tData)
	local angBody = Angle(0, ply:GetAngles().y, 0)
	local vRight = angBody:Right()
	local vOrigin = ply:GetPos()
	local flMinDistSqr = tConfig.BrakeMarkMinDist * tConfig.BrakeMarkMinDist
	local vUp = Vector(0, 0, 1)

	for _, iSide in ipairs(SIDES) do
		local vPos = vOrigin + vRight * iSide * tConfig.FallbackSideOffset
		local vLast = tData[iSide]
		if vLast and vLast:DistToSqr(vPos) < flMinDistSqr then continue end

		tData[iSide] = vPos
		local tr = util.TraceLine({start = vPos + vUp * TRACE_UP, endpos = vPos - vUp * TRACE_DOWN, filter = ply})
		if tr.Hit then
			local mat = Material(util.DecalMaterial(tConfig.BrakeDecal))
			util.DecalEx(mat, tr.Entity, tr.HitPos, tr.HitNormal, color_white, tConfig.BrakeMarkSize, tConfig.BrakeMarkSize)
		end

		if tConfig.BrakeSparks then
			local effect = EffectData()
			effect:SetOrigin(vPos)
			effect:SetNormal(vUp)
			util.Effect("ManhackSparks", effect)
		end
	end
end

hook.Add("Think", "Aeris.Rollers:BrakeMarks", function()
	local flNow = CurTime()

	for _, ply in player.Iterator() do
		if ply:IsDormant() or ply:Alive() == false or ply:IsOnGround() == false then continue end

		local tData = tMarks[ply]
		if Aeris.Rollers:IsActive(ply) == false or Aeris.Rollers:IsBraking(ply) == false then
			if tData then
				tMarks[ply] = nil
			end

			continue
		end

		if not tData then
			tData = {next = 0}
			tMarks[ply] = tData
		end

		if tData.next > flNow then continue end
		tData.next = flNow + tConfig.BrakeMarkInterval

		dropMarks(ply, tData)
	end
end)

hook.Add("EntityRemoved", "Aeris.Rollers:BrakeMarks", function(ent)
	tMarks[ent] = nil
end)

