-- oink.industries
-- lua source: addons/kvn_event/lua/entities/pill_attachment.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.AutomaticFrameAdvance = true





function ENT:Initialize()
    if SERVER then
        self:AddEffects(bit.bor(EF_BONEMERGE, EF_BONEMERGE_FASTCULL))
    end
end

function ENT:Think()
    self:NextThink(CurTime())

    return true
end

