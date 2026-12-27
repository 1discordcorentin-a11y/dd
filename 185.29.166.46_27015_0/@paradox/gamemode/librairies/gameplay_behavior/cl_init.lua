-- oink.industries
-- lua source: @paradox/gamemode/librairies/gameplay_behavior/cl_init.lua
function GM:NetworkEntityCreated() end
function GM:DrawPhysgunBeam() end

Paradox.IsMouseFree = false





local tr = { collisiongroup = COLLISION_GROUP_WORLD }
function util.IsInWorld( pos )
tr.start = pos
tr.endpos = pos
return util.TraceLine( tr ).HitWorld
end
