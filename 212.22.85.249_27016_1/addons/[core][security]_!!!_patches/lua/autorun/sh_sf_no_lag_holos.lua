-- oink.industries
-- lua source: addons/[core][security]_!!!_patches/lua/autorun/sh_sf_no_lag_holos.lua
local BLACKLIST = {
	["models/dog.mdl"] = true,
}

hook.Add("PlayerSpawnObject", "StarfallNoLagHolos", function(_, model)
	if not BLACKLIST[model] then
		return
	end

	local callee = debug.getinfo(3)

	if not callee then
		return
	end

	if callee.source:EndsWith("starfall/sflib.lua") and callee.name == "CheckModel" then
		return false
	end
end)

