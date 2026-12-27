-- oink.industries
-- lua source: gamemodes/jailbreak/entities/entities/jb_poster/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Affiche du règlement"
ENT.Category = "Jailbreak"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "PosterSize") -- key of JailBreak.RulesPoster.Sizes
end

