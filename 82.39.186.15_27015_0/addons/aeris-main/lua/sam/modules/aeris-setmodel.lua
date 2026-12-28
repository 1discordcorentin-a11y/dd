-- oink.industries
-- lua source: addons/aeris-main/lua/sam/modules/aeris-setmodel.lua
if SAM_LOADED then return end

local PERMISSION = "setmodel"
local ANIMATOR_RANK = "animateur"
local MODERATOR_RANK = "moderateur"
local ADMIN_RANK = "admin"

local PLAYER = FindMetaTable("Player")
local hasPermission = PLAYER.HasPermission

function PLAYER:HasPermission(permission, ...)
	if permission == PERMISSION and self:GetUserGroup() == ANIMATOR_RANK then return true end

	return hasPermission(self, permission, ...)
end

local function canTarget(admin, target)
	if sam.isconsole(admin) or admin:GetUserGroup() ~= ANIMATOR_RANK then return admin:CanTarget(target) end

	local rank = target:GetUserGroup()
	if admin == target or rank == MODERATOR_RANK then return true end
	if rank == ADMIN_RANK or target:IsSuperAdmin() then return false end

	return admin:CanTarget(target)
end

hook.Add("SAM.CommandAdded", "aeris/setmodel/animator-targets", function(name, command)
	if name ~= PERMISSION then return end

	command.args[1].can_target = canTarget
end)

