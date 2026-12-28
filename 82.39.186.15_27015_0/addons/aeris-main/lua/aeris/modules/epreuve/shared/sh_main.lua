-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/epreuve/shared/sh_main.lua
local tConfig = Aeris.Epreuve.Config

local BLOCKED_BUTTONS = bit.bor(IN_JUMP, IN_SPEED)
local ZONE_CACHE_TIME = 0.2

local function findZone(ply)
	local sZone = AerisArenes.ZoneAt(ply:GetPos())
	if not sZone or tConfig.NonTrialZones[sZone] then return end

	local tRoom = AerisArenes.ROOMS[sZone]
	if tRoom and tRoom.build then return end

	return sZone
end

local function zoneOf(ply)
	if not IsValid(ply) or not AerisArenes or not AerisArenes.ZoneAt then return end

	local flNow = CurTime()
	if flNow >= (ply.AerisEpreuveZoneUntil or 0) then
		ply.AerisEpreuveZone = findZone(ply)
		ply.AerisEpreuveZoneUntil = flNow + ZONE_CACHE_TIME
	end

	return ply.AerisEpreuveZone
end

function Aeris.Epreuve.GetZone(ply)
	return zoneOf(ply)
end

function Aeris.Epreuve.IsInTrial(ply)
	return zoneOf(ply) ~= nil
end

hook.Add("StartCommand", "aeris/epreuve/no-jump-sprint", function(ply, cmd)
	local sZone = zoneOf(ply)
	if not sZone or not tConfig.NoJumpSprintZones[sZone] then return end

	cmd:RemoveKey(BLOCKED_BUTTONS)
end)

