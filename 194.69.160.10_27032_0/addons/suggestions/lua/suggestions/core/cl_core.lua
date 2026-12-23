-- oink.industries
-- lua source: addons/suggestions/lua/suggestions/core/cl_core.lua
--[[-------------------------------------------

    Suggestions - give your players a voice!

    Licensed to 76561198111699194
	Version: 1.0.2

	By: SaturdaysHeroes & Djuk

	UI: LockDown LDUI (.cursor/DESIGN.md)

--]]-------------------------------------------
Suggestions = Suggestions or {}
Suggestions.Client = Suggestions.Client or {}

local UI = _G.LDUI
if not UI then
	ErrorNoHalt("[Suggestions] LDUI manquant - activez l'addon ld_ui.\n")
end

Suggestions.Client.Materials = {
	["UpVote"] = Material("suggestions/upvote.png", "smooth"),
	["DownVote"] = Material("suggestions/downvote.png", "smooth"),
}

-- Preallocated paint colors (no Color() in Paint)
Suggestions.Client.PC = {
	okSoft = Color(63, 158, 110, 40),
	errSoft = Color(194, 59, 59, 40),
	redSoft = Color(194, 59, 59, 40),
	mutedSoft = Color(172, 168, 162, 28),
	voteOk = Color(63, 158, 110, 220),
	voteErr = Color(194, 59, 59, 220),
	voteIdle = Color(172, 168, 162, 140),
}

function Suggestions.Client.StateAccent(strState)
	local C = UI and UI.C
	if not C then return color_white, "staff" end
	if strState == "Accepted" then return C.ok, "ok" end
	if strState == "Denied" then return C.err, "red" end
	return C.muted, "staff"
end

function Suggestions.Client.IsStaff()
	local ranks = Suggestions.Config.StaffRanks
	return ranks and ranks[LocalPlayer():GetUserGroup()] or false
end

