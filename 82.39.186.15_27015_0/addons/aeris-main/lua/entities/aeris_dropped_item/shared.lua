-- oink.industries
-- lua source: addons/aeris-main/lua/entities/aeris_dropped_item/shared.lua
ENT.Type = "anim"
ENT.MoneyClass = "money" -- classname spécial : Pokédollars
ENT.Base = "base_gmodentity"

ENT.PrintName = "Dropped Item"
ENT.Author = "atsuko"
ENT.Category = "[Aeris] inventory"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "ItemClassname")
    self:NetworkVar("Int", 0, "ItemCount")
end

function ENT:GetWorldLook()
    local tItem = Aeris.Items[self:GetItemClassname()]

    return tItem and tItem.world
end


