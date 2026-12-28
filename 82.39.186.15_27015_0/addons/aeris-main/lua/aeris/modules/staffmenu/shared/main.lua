-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/staffmenu/shared/main.lua
local StaffMenu = Aeris.StaffMenu
local CFG = StaffMenu.Config

function StaffMenu:CanRun(ply, command)
	return not command.permission or ply:HasPermission(command.permission)
end

local function IsStaffPermission(ply, permission)
	return ply:HasPermission(permission) and not sam.ranks.has_permission(CFG.BaseRank, permission)
end

function StaffMenu:CanOpen(ply)
	for _, permission in ipairs(CFG.ManagePermissions) do
		if IsStaffPermission(ply, permission) then return true end
	end

	for _, command in ipairs(sam.command.get_commands()) do
		if command.permission and IsStaffPermission(ply, command.permission) then return true end
	end

	return false
end

