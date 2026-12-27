-- oink.industries
-- lua source: @paradox/gamemode/librairies/prop_behavior/sh_owner.lua
local ENTITY = FindMetaTable("Entity")

if ENTITY.CPPIGetOwner or ENTITY.CPPISetOwner then return end

Paradox:RegisterNetworkedVar("CPPIOwner", function(owner)
net.WriteBool(IsValid(owner))

if IsValid(owner) then net.WriteEntity(owner) end
end, function() if net.ReadBool() then return net.ReadEntity() end end, true)

function ENTITY:CPPIGetOwner()
local owner = self:Paradox_GetVar("CPPIOwner")

if IsValid(owner) then return owner, owner:UniqueID() end
end

if SERVER then
function ENTITY:CPPISetOwner(owner)
if IsValid(owner) and not owner:IsPlayer() then return false end
self:Paradox_SetVar2("CPPIOwner", IsValid(owner) and owner or nil)

return true
end
end

