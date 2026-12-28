-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/houses/shared/sh_furniture.lua
local FURN = Aeris.Houses.Furniture

local SCAN_RAYS = 24
local SCAN_LENGTH = 2000
local FULL_TURN = 360
local CORNER_INSET = 4
local CORNER_INSET_RATIO = 0.25
local FLAT_HEIGHT = 8
local VECTOR_SCAN_HEIGHT = Vector(0, 0, 48)
local VECTOR_SCAN_VERTICAL = Vector(0, 0, 1000)
local ENTRY_MINS = Vector(-100, -36, -16)
local ENTRY_MAXS = Vector(28, 36, 96)
local CORNER_SIGNS = {
	{false, false, false},
	{true, false, false},
	{false, true, false},
	{true, true, false},
	{false, false, true},
	{true, false, true},
	{false, true, true},
	{true, true, true}
}

FURN.Rooms = FURN.Rooms or {}

local tTraceData = {mask = MASK_SOLID_BRUSHONLY}

local function TraceWorld(vStart, vEnd)
	tTraceData.start = vStart
	tTraceData.endpos = vEnd

	return util.TraceLine(tTraceData)
end

local function Expand(vLow, vHigh, vPoint)
	vLow.x, vLow.y, vLow.z = math.min(vLow.x, vPoint.x), math.min(vLow.y, vPoint.y), math.min(vLow.z, vPoint.z)
	vHigh.x, vHigh.y, vHigh.z = math.max(vHigh.x, vPoint.x), math.max(vHigh.y, vPoint.y), math.max(vHigh.z, vPoint.z)
end

local function Overlaps(vMinsA, vMaxsA, vMinsB, vMaxsB)
	return vMinsA.x < vMaxsB.x and vMaxsA.x > vMinsB.x
		and vMinsA.y < vMaxsB.y and vMaxsA.y > vMinsB.y
		and vMinsA.z < vMaxsB.z and vMaxsA.z > vMinsB.z
end

local function ScanBounds(vOrigin)
	local vEye = vOrigin + VECTOR_SCAN_HEIGHT
	local vLow = Vector(vEye.x, vEye.y, TraceWorld(vEye, vEye - VECTOR_SCAN_VERTICAL).HitPos.z)
	local vHigh = Vector(vEye.x, vEye.y, TraceWorld(vEye, vEye + VECTOR_SCAN_VERTICAL).HitPos.z)

	for i = 1, SCAN_RAYS do
		local vDir = Angle(0, i * FULL_TURN / SCAN_RAYS, 0):Forward()
		local vHit = TraceWorld(vEye, vEye + vDir * SCAN_LENGTH).HitPos
		vHit.z = vLow.z
		Expand(vLow, vHigh, vHit)
	end

	return vLow, vHigh
end

function FURN.SetRoom(sId, vOrigin, flYaw)
	local vMins, vMaxs = ScanBounds(vOrigin)

	FURN.Rooms[sId] = {
		origin = vOrigin,
		yaw = flYaw,
		angle = Angle(0, flYaw, 0),
		mins = vMins,
		maxs = vMaxs
	}
end

function FURN.IsInRoom(tRoom, vPos, flMargin)
	local vMargin = Vector(flMargin, flMargin, flMargin)

	return vPos:WithinAABox(tRoom.mins - vMargin, tRoom.maxs + vMargin)
end

local function GetCorners(vMins, vMaxs, vPos, aAng)
	local tCorners = {}
	for i, tSign in ipairs(CORNER_SIGNS) do
		local vCorner = Vector(
			tSign[1] and vMaxs.x or vMins.x,
			tSign[2] and vMaxs.y or vMins.y,
			tSign[3] and vMaxs.z or vMins.z
		)
		vCorner:Rotate(aAng)
		tCorners[i] = vPos + vCorner
	end

	return tCorners
end

function FURN.RestOnSurface(vHit, vNormal, vMins, vMaxs, aAng)
	local flDepth = -math.huge
	for _, vCorner in ipairs(GetCorners(vMins, vMaxs, vector_origin, aAng)) do
		flDepth = math.max(flDepth, -vCorner:Dot(vNormal))
	end

	return vHit + vNormal * flDepth
end

local function GetBounds(tPoints)
	local vLow = Vector(math.huge, math.huge, math.huge)
	local vHigh = Vector(-math.huge, -math.huge, -math.huge)
	for _, vPoint in ipairs(tPoints) do
		Expand(vLow, vHigh, vPoint)
	end

	return vLow, vHigh
end

local function BlocksEntry(tRoom, tCorners)
	local tLocal = {}
	for i, vCorner in ipairs(tCorners) do
		tLocal[i] = WorldToLocal(vCorner, angle_zero, tRoom.origin, tRoom.angle)
	end

	local vLow, vHigh = GetBounds(tLocal)

	return Overlaps(vLow, vHigh, ENTRY_MINS, ENTRY_MAXS)
end

local function GetInset(vMins, vMaxs)
	local vSize = vMaxs - vMins

	return Vector(
		math.min(CORNER_INSET, vSize.x * CORNER_INSET_RATIO),
		math.min(CORNER_INSET, vSize.y * CORNER_INSET_RATIO),
		math.min(CORNER_INSET, vSize.z * CORNER_INSET_RATIO)
	)
end

local function IsInWall(vMins, vMaxs, vPos, aAng)
	local vCenter = (vMins + vMaxs) / 2
	vCenter:Rotate(aAng)
	vCenter:Add(vPos)
	if bit.band(util.PointContents(vCenter), CONTENTS_SOLID) ~= 0 then return true end

	local vInset = GetInset(vMins, vMaxs)
	for _, vCorner in ipairs(GetCorners(vMins + vInset, vMaxs - vInset, vPos, aAng)) do
		if TraceWorld(vCenter, vCorner).Hit then return true end
	end

	return false
end

local function OverlapsPlayer(vLow, vHigh)
	for _, ply in player.Iterator() do
		if not ply:Alive() then continue end

		local vPos = ply:GetPos()
		if Overlaps(vLow, vHigh, vPos + ply:OBBMins(), vPos + ply:OBBMaxs()) then return true end
	end

	return false
end

function FURN.CheckPlacement(tRoom, vMins, vMaxs, vPos, aAng, flTolerance)
	local vLow, vHigh = GetBounds(GetCorners(vMins, vMaxs, vPos, aAng))
	local vTolerance = Vector(flTolerance, flTolerance, flTolerance)
	local vRoomMins, vRoomMaxs = tRoom.mins - vTolerance, tRoom.maxs + vTolerance

	if not vLow:WithinAABox(vRoomMins, vRoomMaxs) or not vHigh:WithinAABox(vRoomMins, vRoomMaxs) then
		return false, "Hors de la pièce"
	end

	if BlocksEntry(tRoom, GetCorners(vMins, vMaxs, vPos, aAng)) then return false, "Bloque l'entrée" end
	if IsInWall(vMins, vMaxs, vPos, aAng) then return false, "Traverse un mur" end
	if vHigh.z - vLow.z > FLAT_HEIGHT and OverlapsPlayer(vLow, vHigh) then return false, "Un joueur gêne" end

	return true
end

