-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_caesar_crater.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Ancien cratère CAESAR"
ENT.Spawnable = false
ENT.DoNotDuplicate = true
if SERVER then
    function ENT:Initialize()
        self:Remove()
    end
end
function ENT:Draw() end

