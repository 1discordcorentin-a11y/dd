-- oink.industries
-- lua source: addons/aeris-main/lua/sam/modules/aeris-sethp.lua
if SAM_LOADED then return end

local HP_PERMISSION = "hp"
local ANIMATOR_RANK = "animateur"

local PLAYER = FindMetaTable("Player")
local hasPermission = PLAYER.HasPermission

function PLAYER:HasPermission(permission, ...)
	if permission == HP_PERMISSION and self:GetUserGroup() == ANIMATOR_RANK then return true end

	return hasPermission(self, permission, ...)
end

