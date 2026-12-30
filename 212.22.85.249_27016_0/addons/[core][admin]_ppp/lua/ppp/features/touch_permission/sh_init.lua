-- oink.industries
-- lua source: addons/[core][admin]_ppp/lua/ppp/features/touch_permission/sh_init.lua
--[[
    Purpose: allow players to toggle touch permission for their entities

    Author: chuwurny
]]

---@alias PPP.TouchPermission "alter"|"modify"|"interact"|"none"

PPP.TOUCH_PERMISSION_MIN_INT = 0
PPP.TOUCH_PERMISSION_MAX_INT = 3

---@type { [PPP.TouchPermission]: integer }
PPP.touchPermissionToInt = {
	["alter"] = 3,
	["modify"] = 2,
	["interact"] = 1,
	["none"] = 0,
}

---@type { [integer]: PPP.TouchPermission }
PPP.intToTouchPermission = table.Flip(PPP.touchPermissionToInt)

PPP.touchPermissionBits = 3

PPP.defaultTouchPermission = "alter"

CLib.IncludeWildcard("vgui/*.lua", { defaultIncluder = CLib.IncludeClient })

