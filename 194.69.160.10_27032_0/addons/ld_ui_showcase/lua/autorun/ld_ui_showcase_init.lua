-- oink.industries
-- lua source: addons/ld_ui_showcase/lua/autorun/ld_ui_showcase_init.lua
-- LD UI Showcase · démo ldui · dépend de addons/ld_ui (LDUI) · .cursor/DESIGN.md
LD_UIShowcase = LD_UIShowcase or {}

local root = "ld_ui_showcase"

if SERVER then
	AddCSLuaFile(root .. "/shared/sh_config.lua")
	AddCSLuaFile(root .. "/client/cl_menu.lua")
end

include(root .. "/shared/sh_config.lua")

if CLIENT then
	-- Kit partagé (chargé par ld_ui). Pont compat pour le code démo.
	if not LDUI then
		ErrorNoHalt("[ld_ui_showcase] LDUI manquant — activez l'addon ld_ui.\n")
		return
	end

	setmetatable(LD_UIShowcase, { __index = LDUI })
	LD_UIShowcase.C = LDUI.C
	LD_UIShowcase.Mat = LDUI.Mat
	LD_UIShowcase.S = LDUI.S
	LD_UIShowcase.FontPacks = LDUI.FontPacks

	include(root .. "/client/cl_menu.lua")
end

