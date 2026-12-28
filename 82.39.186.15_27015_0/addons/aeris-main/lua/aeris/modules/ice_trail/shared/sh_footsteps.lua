-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/ice_trail/shared/sh_footsteps.lua
local getGroundSurface = Aeris.Footsteps.GetGroundSurface

function Aeris.Footsteps.GetGroundSurface(ply, pos)
	if ply.AerisOnIce then return "ice" end

	return getGroundSurface(ply, pos)
end

hook.Add("EntityEmitSound", "aeris/ice-trail/mute-wading", function(data)
	if data.Entity.AerisOnIce and string.find(data.SoundName, "wade", 1, true) then return false end
end)

