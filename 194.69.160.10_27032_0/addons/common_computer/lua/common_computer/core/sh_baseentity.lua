-- oink.industries
-- lua source: addons/common_computer/lua/common_computer/core/sh_baseentity.lua
--[[
    This is the minimal function required to a "computer" entity.
    (Used by the SWEP and the default computers)
]]

local ENT = {}
ComComp.BaseEntStruct = ENT

if CLIENT then
    function ENT:SetDrawScreen(v)
        self.draw_screen = v
    end
    
    function ENT:GetDrawScreen()
        return self.draw_screen
    end
    
    function ENT:SetComputerInstance(is)
        ComComp.GetCompInstances()[self:EntIndex()] = is
    end
    
    function ENT:GetComputerInstance()
        return ComComp.GetCompInstances()[self:EntIndex()]
    end
end

local getPos = FindMetaTable("Entity").GetPos

-- Verifie la distance entre ce poste et ent (Entity), retourne un booleen.
function ENT:IsInRange(ent)
    return IsValid(ent) and getPos(self):DistToSqr(getPos(ent)) <= 150^2
end

function ENT:GetCamPos()
    return vector_origin, angle_zero
end
