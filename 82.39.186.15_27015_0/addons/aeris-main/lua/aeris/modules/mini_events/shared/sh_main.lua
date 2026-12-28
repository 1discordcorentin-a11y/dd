-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/mini_events/shared/sh_main.lua
local CFG = Aeris.MiniEvents.Config

function Aeris.MiniEvents:GetPvPLabel(tKind)
	return tKind.pvp and "PvP" or "Sans PvP"
end

function Aeris.MiniEvents:GetPlace(tSpot)
	local sBiome = Aeris.Weather.Config.BiomeNames[tSpot.biome]

	return sBiome .. " (étage " .. AerisArenes.FloorAt(tSpot.pos) .. ")"
end

function Aeris.MiniEvents:IsInZone(tKind, vCenter, vPos)
	local vDelta = vPos - vCenter
	if math.abs(vDelta.z) > tKind.ZoneHeight then return false end

	return vDelta:Length2DSqr() <= tKind.ZoneRadius ^ 2
end

function Aeris.MiniEvents:GetKind(sId)
	return CFG.Kinds[sId]
end

