-- oink.industries
-- lua source: @paradox/gamemode/librairies/prop_manager/sh_init.lua
local ENTITY = FindMetaTable("Entity")

Paradox.DetourDoorOkLOL = Paradox.DetourDoorOkLOL or ENTITY.Remove
function ENTITY:Remove()
if self:isDoor() then return end
Paradox.DetourDoorOkLOL(self)
end

concommand.Remove("gm_save")
