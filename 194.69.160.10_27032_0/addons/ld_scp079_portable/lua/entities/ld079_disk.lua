-- oink.industries
-- lua source: addons/ld_scp079_portable/lua/entities/ld079_disk.lua
if SERVER then AddCSLuaFile() end
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Lecteur de disquette"
ENT.Spawnable = false
ENT.DoNotDuplicate = true
ENT.DisableDuplicator = true
-- Le lecteur reste sur le sol choisi par la trace de dépôt.
function ENT:Initialize()
    if CLIENT then return end
    self:SetModel(LD079.model)
    self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_BBOX)
    self:SetCollisionBounds(Vector(-5,-5,-3),Vector(5,6,9))
    self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
end
function ENT:PhysgunPickup() return false end
function ENT:CanTool() return false end
if CLIENT then
    function ENT:Draw()
        self:DrawModel()
        LD079.screen(self:GetPos(),self:GetAngles(),self)
    end
end

