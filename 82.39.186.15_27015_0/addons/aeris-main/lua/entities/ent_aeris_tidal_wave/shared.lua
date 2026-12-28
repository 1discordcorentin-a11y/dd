-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_tidal_wave/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Raz-de-marée"
ENT.Spawnable = false

ENT.HalfWidth = 215
ENT.Height = 165
ENT.Speed = 430
ENT.GatherTime = 0.25
ENT.AccelTime = 0.6
ENT.BrakeLength = 190
ENT.MinBrakeTime = 0.6
ENT.PathStep = 45
ENT.FrothLevels = 8

local PROBE_HEIGHT, PROBE_DEPTH = 70, 180
local SURFACE_DEPTH, WATER_REACH = 600, 600
local PROBE_SIZE = Vector(12, 12, 12)
local SOLID_MASK = MASK_NPCWORLDSTATIC
local GROUND_MASK = bit.bor(MASK_NPCWORLDSTATIC, CONTENTS_WATER)

function ENT:SetupDataTables()
	self:NetworkVar("Vector", 0, "StartPos")
	self:NetworkVar("Float", 0, "StartTime")
	self:NetworkVar("Float", 1, "Length")
	self:NetworkVar("Float", 2, "FacingYaw")
end

function ENT:FindSurface(vPos)
	if bit.band(util.PointContents(vPos), CONTENTS_WATER) ~= 0 then
		local tWater = util.TraceLine({
			start = vPos + Vector(0, 0, WATER_REACH), endpos = vPos, mask = CONTENTS_WATER,
		})
		if tWater.Hit and tWater.StartSolid == false then return tWater.HitPos end
	end

	local tGround = util.TraceLine({
		start = vPos + Vector(0, 0, PROBE_HEIGHT), endpos = vPos - Vector(0, 0, SURFACE_DEPTH), mask = GROUND_MASK,
	})

	return tGround.Hit and tGround.StartSolid == false and tGround.HitPos or nil
end

function ENT:FindNextPoint(vFrom, vForward)
	local vUp = Vector(0, 0, PROBE_HEIGHT)
	local vNext = vFrom + vForward * self.PathStep
	local tWall = util.TraceHull({
		start = vFrom + vUp, endpos = vNext + vUp, mins = -PROBE_SIZE, maxs = PROBE_SIZE, mask = SOLID_MASK,
	})
	if tWall.Hit then return end

	local tGround = util.TraceLine({start = vNext + vUp, endpos = vNext - Vector(0, 0, PROBE_DEPTH), mask = GROUND_MASK})

	return tGround.Hit and tGround.HitPos or nil
end

function ENT:BuildPath(vStart, vForward, nLength)
	local tPath = {vStart}
	for _ = 1, math.ceil(nLength / self.PathStep) do
		local vNext = self:FindNextPoint(tPath[#tPath], vForward)
		if not vNext then break end

		tPath[#tPath + 1] = vNext
	end

	return tPath
end

function ENT:GetBrake(nLength)
	local nBrake = math.min(self.BrakeLength, nLength * 0.5)
	local nCruise, nAccel = nLength - nBrake, self.Speed * self.AccelTime * 0.5
	local nStart = nCruise < nAccel and math.sqrt(2 * self.AccelTime * nCruise / self.Speed)
		or nCruise / self.Speed + self.AccelTime * 0.5

	return self.GatherTime + nStart, math.max(3 * nBrake / self.Speed, self.MinBrakeTime), nBrake
end

function ENT:GetTravel(nAge, nLength)
	local nStart, nTime, nBrake = self:GetBrake(nLength)
	if nAge >= nStart then
		local nPart = math.min((nAge - nStart) / nTime, 1)

		return nLength - nBrake * (1 - nPart) ^ 3, nPart
	end

	local nMoving = math.max(nAge - self.GatherTime, 0)
	if nMoving < self.AccelTime then return self.Speed * nMoving ^ 2 / (2 * self.AccelTime), 0 end

	return self.Speed * (nMoving - self.AccelTime * 0.5), 0
end

function ENT:GetPathPoint(tPath, nTravel)
	local nIndex = nTravel / self.PathStep
	local iIndex = math.Clamp(math.floor(nIndex) + 1, 1, #tPath)

	return LerpVector(nIndex % 1, tPath[iIndex], tPath[iIndex + 1] or tPath[iIndex])
end

