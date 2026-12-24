-- oink.industries
-- lua source: addons/ld_afk/lua/ld_afk/shared/sh_api.lua
-- LD AFK · shared API (other addons call these)
LD_AFK = LD_AFK or {}

local NW = LD_AFK.NW or "LD.AFK"
local PLAYER = FindMetaTable("Player")

local function registerSamPermission()
	if not sam or not sam.permissions or not sam.permissions.add then return end
	if sam.permissions.exists and sam.permissions.exists("ld_afk_immune") then return end
	sam.permissions.add("ld_afk_immune", "LockDown", "superadmin")
end

hook.Add("SAM.LoadedRanks", "LD.AFK.SamPerm", registerSamPermission)
hook.Add("InitPostEntity", "LD.AFK.SamPerm", registerSamPermission)
registerSamPermission()

--- Whether the player is exempt from automatic AFK (SAM rights list).
-- @param ply Player
-- @return boolean
function LD_AFK.IsExempt(ply)
	if not IsValid(ply) then return false end
	local list = LD_AFK.ExemptPermissions
	if not list or #list == 0 then return false end
	if not ply.HasPermission then return false end

	for i = 1, #list do
		local perm = list[i]
		if isstring(perm) and perm ~= "" and ply:HasPermission(perm) then
			return true
		end
	end
	return false
end

--- Whether the player is currently marked AFK.
-- AFK when movement OR look has been idle longer than Timeout (both required to stay active).
-- @param ply Player
-- @return boolean
function LD_AFK.IsAFK(ply)
	if not IsValid(ply) then return false end
	if ply.LD_AFK_Active == true then return true end
	return ply:GetNW2Bool(NW, false)
end

--- Seconds of idle progress toward AFK (stricter of move/look).
-- @param ply Player
-- @return number
function LD_AFK.GetIdleTime(ply)
	if not IsValid(ply) then return 0 end
	local now = CurTime()
	local lastMove = ply.LD_AFK_LastMove
	local lastLook = ply.LD_AFK_LastLook
	if not lastMove or not lastLook then
		local last = ply.LD_AFK_Last or ply:GetNW2Float(NW .. ".Last", 0)
		if last <= 0 then return 0 end
		return math.max(0, now - last)
	end
	return math.max(0, now - lastMove, now - lastLook)
end

--- CurTime of the weaker (older) activity signal; 0 if unknown.
-- @param ply Player
-- @return number
function LD_AFK.GetLastActivity(ply)
	if not IsValid(ply) then return 0 end
	local lastMove = ply.LD_AFK_LastMove
	local lastLook = ply.LD_AFK_LastLook
	if lastMove and lastLook then
		return math.min(lastMove, lastLook)
	end
	return ply.LD_AFK_Last or ply:GetNW2Float(NW .. ".Last", 0)
end

function PLAYER:IsAFK()
	return LD_AFK.IsAFK(self)
end

function PLAYER:IsAFKExempt()
	return LD_AFK.IsExempt(self)
end

function PLAYER:GetAFKIdleTime()
	return LD_AFK.GetIdleTime(self)
end

