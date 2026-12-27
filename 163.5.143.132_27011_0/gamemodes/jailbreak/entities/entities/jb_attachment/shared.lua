-- oink.industries
-- lua source: gamemodes/jailbreak/entities/entities/jb_attachment/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Attachment"
ENT.Category = "Jailbreak"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "AttName") -- ArcCW attachment short name
end

-- Name shown above the item and in the pickup message
function ENT:AttLabel()
    local att = ArcCW and ArcCW.AttachmentTable and ArcCW.AttachmentTable[self:GetAttName()]
    if not att then return self:GetAttName() end
    return att.AbbrevName or att.PrintName or self:GetAttName()
end

