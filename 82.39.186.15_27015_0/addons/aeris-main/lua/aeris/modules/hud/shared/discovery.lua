-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hud/shared/discovery.lua
Aeris.HUD.Discovery = Aeris.HUD.Discovery or {}

local Discovery = Aeris.HUD.Discovery
local BITS_PER_DIGIT = 4

Discovery.GRID = 64
Discovery.CELLS = Discovery.GRID * Discovery.GRID
Discovery.REVEAL_RADIUS = 1400
Discovery.LOWEST_Z = -8800

function Discovery.New()
	local tCells = {}
	for iFloor = 1, #Aeris.HUD.Config.MapFloors do tCells[iFloor] = {} end

	return tCells
end

function Discovery.CellAt(vPos)
	if vPos.z < Discovery.LOWEST_Z then return end

	for iFloor, tFloor in ipairs(Aeris.HUD.Config.MapFloors) do
		if vPos.z < tFloor.zMin or vPos.z >= tFloor.zMax then continue end

		local iColumn = math.floor((vPos.x - tFloor.mins.x) / (tFloor.maxs.x - tFloor.mins.x) * Discovery.GRID)
		local iRow = math.floor((tFloor.maxs.y - vPos.y) / (tFloor.maxs.y - tFloor.mins.y) * Discovery.GRID)
		if iColumn < 0 or iRow < 0 or iColumn >= Discovery.GRID or iRow >= Discovery.GRID then return end

		return iFloor, iRow * Discovery.GRID + iColumn
	end
end

function Discovery.Reveal(tCells, iFloor, iCell)
	local tFloor = Aeris.HUD.Config.MapFloors[iFloor]
	local iReach = math.ceil(Discovery.REVEAL_RADIUS / ((tFloor.maxs.x - tFloor.mins.x) / Discovery.GRID))
	local iColumn, iRow = iCell % Discovery.GRID, math.floor(iCell / Discovery.GRID)
	local iLast = Discovery.GRID - 1
	local bChanged = false

	for y = math.max(iRow - iReach, 0), math.min(iRow + iReach, iLast) do
		for x = math.max(iColumn - iReach, 0), math.min(iColumn + iReach, iLast) do
			local iIndex = y * Discovery.GRID + x
			local bInside = (x - iColumn) ^ 2 + (y - iRow) ^ 2 <= iReach ^ 2
			if bInside and not tCells[iFloor][iIndex] then
				tCells[iFloor][iIndex] = true
				bChanged = true
			end
		end
	end

	return bChanged
end

function Discovery.Encode(tCells)
	local tDigits = {}

	for _, tFloorCells in ipairs(tCells) do
		for iStart = 0, Discovery.CELLS - 1, BITS_PER_DIGIT do
			local iDigit = 0
			for iBit = 0, BITS_PER_DIGIT - 1 do
				if tFloorCells[iStart + iBit] then iDigit = iDigit + 2 ^ iBit end
			end
			tDigits[#tDigits + 1] = string.format("%x", iDigit)
		end
	end

	return table.concat(tDigits)
end

function Discovery.Decode(sCells)
	local tCells = Discovery.New()
	local iDigitsPerFloor = Discovery.CELLS / BITS_PER_DIGIT

	for iFloor, tFloorCells in ipairs(tCells) do
		for i = 0, iDigitsPerFloor - 1 do
			local iPosition = (iFloor - 1) * iDigitsPerFloor + i + 1
			local iDigit = tonumber(string.sub(sCells, iPosition, iPosition), 16) or 0
			for iBit = 0, BITS_PER_DIGIT - 1 do
				if bit.band(iDigit, 2 ^ iBit) ~= 0 then tFloorCells[i * BITS_PER_DIGIT + iBit] = true end
			end
		end
	end

	return tCells
end

