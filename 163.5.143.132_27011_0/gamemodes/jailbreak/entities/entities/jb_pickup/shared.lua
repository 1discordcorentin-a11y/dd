-- oink.industries
-- lua source: gamemodes/jailbreak/entities/entities/jb_pickup/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Objet au sol"
ENT.Category = "Jailbreak"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE

-- Item placed by the map edit mode that is not a weapon. Kinds: "kevlar".
ENT.Kinds = {
    kevlar = { label = "Kevlar", model = "models/items/battery.mdl", color = "armor" },
}

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "Kind")
end

function ENT:KindInfo()
    return self.Kinds[self:GetKind()] or self.Kinds.kevlar
end

