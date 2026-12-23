-- oink.industries
-- lua source: addons/ld_lasers/lua/entities/gmod_laser/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Laser"
ENT.Author = "MadJawa"
ENT.Category = "LD"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.AdminSpawnable = true
ENT.WireDebugName = "Laser"

-- Conserve les accesseurs réseau employés par le laser historique.
function ENT:GetBeamDirection()
    return self:GetForward()
end

function ENT:SetBeamWidth(width)
    self:SetNWInt("Width", math.Clamp(width, 1, 100))
end

function ENT:GetBeamWidth()
    return self:GetNWInt("Width", 4)
end

function ENT:SetBeamLength(length)
    self:SetNWInt("Length", math.Clamp(math.abs(length), 1, 2000))
end

function ENT:GetBeamLength()
    return self:GetNWInt("Length", 2000)
end

function ENT:SetDamageAmmount(damage)
    self:SetNWInt("Damage", math.Clamp(math.Round(damage), 0, 4000))
end

function ENT:GetDamageAmmount()
    return self:GetNWInt("Damage", 4000)
end

function ENT:SetBeamMaterial(material)
    self:SetNWString("Material", material)
end

function ENT:GetBeamMaterial()
    return self:GetNWString("Material", "cable/redlaser")
end

function ENT:SetDissolveType(dissolveType)
    self:SetNWString("DissolveType", dissolveType)
end

function ENT:GetDissolveType()
    local dissolveType = self:GetNWString("DissolveType", "energy")
    if dissolveType == "energy" then return 0 end
    if dissolveType == "heavyelec" then return 1 end
    if dissolveType == "lightelec" then return 2 end
    return 3
end

function ENT:SetPushProps(enabled)
    self:SetNWBool("PushProps", tobool(enabled))
end

function ENT:GetPushProps()
    return self:GetNWBool("PushProps", true)
end

function ENT:SetEndingEffect(enabled)
    self:SetNWBool("EndingEffect", tobool(enabled))
end

function ENT:GetEndingEffect()
    return self:GetNWBool("EndingEffect", true)
end

function ENT:GetOn()
    return self:GetNWBool("On", false)
end

