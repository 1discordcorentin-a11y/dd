-- oink.industries
-- lua source: addons/ld_weapon_select/lua/autorun/ld_weapon_select_init.lua
-- LD Weapon Select · epure weapon selector (replaces CHudWeaponSelection)
LD_WepSelect = LD_WepSelect or {}

local root = "ld_weapon_select"

if SERVER then
	AddCSLuaFile(root .. "/client/cl_wepselect.lua")
end

if CLIENT then
	include(root .. "/client/cl_wepselect.lua")
end

