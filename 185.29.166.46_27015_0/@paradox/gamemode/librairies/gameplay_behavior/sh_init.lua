-- oink.industries
-- lua source: @paradox/gamemode/librairies/gameplay_behavior/sh_init.lua
function GM:EntityEmitSound(ent, sound)
return true
end

function GM:PlayerSwitchFlashlight(ply, newstate)

return true
end

function constraint.GetAllConstrainedEntities(ent)
return {ent}
end
