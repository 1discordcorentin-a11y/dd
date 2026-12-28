-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/arena_badges/client/cl_main.lua
local BADGE_GAP = 4

local tMaterials = {}
local tParsed = {}

local function GetMaterial(sId)
	if not tMaterials[sId] then
		tMaterials[sId] = Material("aeris/badges/" .. sId .. ".png", "smooth mips")
	end

	return tMaterials[sId]
end

local function GetBadges(pPlayer)
	local sRaw = pPlayer:GetNWString(Aeris.ArenaBadges.NW_KEY, "")
	if sRaw == "" then return end

	if not tParsed[sRaw] then
		tParsed[sRaw] = string.Explode(",", sRaw)
	end

	return tParsed[sRaw]
end

function Aeris.ArenaBadges.Draw(pPlayer, x, y, iSize)
	local tBadges = GetBadges(pPlayer)
	if not tBadges then return 0 end

	local iTop = y - iSize / 2
	surface.SetDrawColor(255, 255, 255)

	for i, sId in ipairs(tBadges) do
		surface.SetMaterial(GetMaterial(sId))
		surface.DrawTexturedRect(x + (i - 1) * (iSize + BADGE_GAP), iTop, iSize, iSize)
	end

	return #tBadges * (iSize + BADGE_GAP) - BADGE_GAP
end

