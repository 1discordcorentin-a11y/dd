-- oink.industries
-- lua source: @paradox/gamemode/librairies/prop_behavior/sh_init.lua
local ENTITY = FindMetaTable("Entity")
local doors = { func_door = true, func_door_rotating = true, prop_door_rotating = true }

function ENTITY:isDoor()
return doors[self:GetClass()] == true
end

hook.Add("AllowPlayerPickup", "_DontPickupDoors", function(ply, ent)
if ent:isDoor() then return false end
end)

