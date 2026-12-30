-- oink.industries
-- lua source: addons/[core][admin]_pam/lua/pam/player_extensions_sh.lua
---@class (partial) Player
local PLAYER = FindMetaTable("Player")

function PLAYER:IsAdmin()
	local group = (SERVER and PAM.groups or PAM.syncedGroups)[self:GetUserGroup()]

	if not group then
		return false
	end

	return group.powerLevel >= PAM.adminPowerLevel
end

function PLAYER:IsSuperAdmin()
	local group = (SERVER and PAM.groups or PAM.syncedGroups)[self:GetUserGroup()]

	if not group then
		return false
	end

	return group.powerLevel >= PAM.superAdminPowerLevel
end

