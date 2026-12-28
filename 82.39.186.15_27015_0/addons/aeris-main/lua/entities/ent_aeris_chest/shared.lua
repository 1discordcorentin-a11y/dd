-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_chest/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Coffre"
ENT.Author = "atsuko"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.Category = "Aeris - Chest"

local RARITY_BODYGROUP = 1

function ENT:SetRarity(iRarity)
    self:SetBodygroup(RARITY_BODYGROUP, iRarity - 1)
end

function ENT:GetRarity()
    return self:GetBodygroup(RARITY_BODYGROUP) + 1
end

