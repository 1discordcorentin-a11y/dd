-- oink.industries
-- lua source: addons/[core][gameplay]_simple_weapon_all_scope/lua/autorun/sh_scope_all.lua
---@class SWEP
---@field _ScopePatched_oldVars? { Base: string }

---@param swep SWEP
---@return boolean
local function shouldPatch(swep)
	return swep.Spawnable
		and swep.Base == "simple_base"
		-- TODO: change it somehow to ALT+RMB?
		and swep.AltFire == nil
		-- HACK: it breaks some shit because of DEFINE_BASECLASS (`simple_css_elite`)
		and swep.SetupDataTables == nil
end

---@param swep SWEP
local function patch(swep)
	if not swep._ScopePatched_oldVars then
		if not shouldPatch(swep) then
			return
		end

		swep._ScopePatched_oldVars = {
			Base = swep.Base,
		}
	end

	swep.Base = "simple_base_scoped"
	swep.ScopeZoom = 2
	swep.ScopeSound = "Default.Zoom"

	swep.UseScope = false
end

local function init()
	for _, swep in ipairs(weapons.GetList()) do
		---@cast swep SWEP

		patch(swep)
	end
end

if GAMEMODE then
	init()
else
	hook.Add("Initialize", "SimpleWeaponBase_ScopeAll", init)
end

