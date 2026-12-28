-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/ice_trail/shared/sh_cells.lua
local CONFIG = Aeris.IceTrail.Config
local CELL_SIZE = CONFIG.CellSize
local JITTER = CONFIG.CellJitter
local KEY_OFFSET = 2048
local KEY_STRIDE = 4096
local LEVEL_TOLERANCE = 6
local HASH_X, HASH_Y, HASH_SCALE = 12.9898, 78.233, 43758.5453
local SEED_Y, SEED_RAGGED = 57, 131

local floor, sin, abs = math.floor, math.sin, math.abs

Aeris.IceTrail.Cells = Aeris.IceTrail.Cells or {}
Aeris.IceTrail.Owners = Aeris.IceTrail.Owners or {}

local cells = Aeris.IceTrail.Cells
local owners = Aeris.IceTrail.Owners

local function hash(cx, cy, seed)
	local value = sin((cx + seed) * HASH_X + cy * HASH_Y) * HASH_SCALE

	return value - floor(value)
end
Aeris.IceTrail.Hash = hash

local function getKey(cx, cy)
	return (cx + KEY_OFFSET) * KEY_STRIDE + cy + KEY_OFFSET
end
Aeris.IceTrail.GetKey = getKey

local function getSite(cx, cy)
	local x = (cx + 0.5 + (hash(cx, cy, 0) - 0.5) * JITTER) * CELL_SIZE
	local y = (cy + 0.5 + (hash(cx, cy, SEED_Y) - 0.5) * JITTER) * CELL_SIZE

	return x, y
end
Aeris.IceTrail.GetSite = getSite

local function forEachSite(x, y, radius, callback)
	local reach = radius + CELL_SIZE
	for cx = floor((x - reach) / CELL_SIZE), floor((x + reach) / CELL_SIZE) do
		for cy = floor((y - reach) / CELL_SIZE), floor((y + reach) / CELL_SIZE) do
			local siteX, siteY = getSite(cx, cy)
			local dx, dy = siteX - x, siteY - y
			local limit = radius - hash(cx, cy, SEED_RAGGED) * CONFIG.FreezeRagged
			callback(getKey(cx, cy), dx * dx + dy * dy, limit * limit, cx, cy, siteX, siteY)
		end
	end
end

function Aeris.IceTrail:Freeze(owner, x, y, z)
	local now = CurTime()
	owners[owner] = true
	forEachSite(x, y, CONFIG.FreezeRadius, function(key, distSqr, limitSqr, cx, cy, siteX, siteY)
		if distSqr > limitSqr then return end

		local cell = cells[key]
		if not cell or abs(cell.z - z) > LEVEL_TOLERANCE then
			if cell then self:RemoveCell(key) end

			cell = {key = key, cx = cx, cy = cy, x = siteX, y = siteY, z = z}
			cells[key] = cell
		end

		cell.owner = owner
		cell.melt = now + CONFIG.Life
		if CLIENT then self:OnCellFrozen(cell, distSqr) end
	end)
end

function Aeris.IceTrail:Break(x, y, z)
	local now = CurTime()
	local radiusSqr = CONFIG.BreakRadius * CONFIG.BreakRadius
	forEachSite(x, y, CONFIG.BreakRadius, function(key, distSqr)
		local cell = cells[key]
		if distSqr > radiusSqr or not cell or abs(cell.z - z) > LEVEL_TOLERANCE then return end

		cell.melt = now - CONFIG.MeltTime
		if CLIENT then self:OnCellBroken(cell) end
	end)
	if CLIENT then self:PlayBreak(x, y, z) end
end

function Aeris.IceTrail:RemoveCell(key)
	if CLIENT then self:OnCellRemoved(cells[key]) end

	cells[key] = nil
end

function Aeris.IceTrail:GetCellSurface(pos)
	local now = CurTime() - CONFIG.MeltTime * CONFIG.SolidMelt
	local nearestSqr = CONFIG.StandRadius * CONFIG.StandRadius
	local surface
	local baseX, baseY = floor(pos.x / CELL_SIZE), floor(pos.y / CELL_SIZE)
	for cx = baseX - 1, baseX + 1 do
		for cy = baseY - 1, baseY + 1 do
			local cell = cells[getKey(cx, cy)]
			if not cell or cell.melt < now or abs(cell.z - pos.z) > CONFIG.StepDepth * 2 then continue end

			local dx, dy = cell.x - pos.x, cell.y - pos.y
			local distSqr = dx * dx + dy * dy
			if distSqr < nearestSqr then nearestSqr, surface = distSqr, cell.z end
		end
	end

	return surface
end

function Aeris.IceTrail:PurgeOwner(owner)
	owners[owner] = nil

	local now = CurTime()
	for _, cell in pairs(cells) do
		if cell.owner ~= owner then continue end

		cell.melt = math.min(cell.melt, now + hash(cell.cx, cell.cy, 0) * CONFIG.PurgeSpread)
		if CLIENT then self:OnCellPurged(cell) end
	end
end

