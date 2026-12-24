-- oink.industries
-- lua source: addons/ld_menu_idle/lua/ld_menu_idle/shared/sh_state.lua
-- LD Menu Idle · shared AFK state (for overlays)
LD_MenuIdle = LD_MenuIdle or {}

local NW = LD_MenuIdle.NW or "LD.MenuIdle"

--- Read the single replicated menu state (Player -> boolean).
function LD_MenuIdle.IsActive(ply)
	if not IsValid(ply) then return false end
	return ply:GetNW2Bool(NW, false)
end

