-- oink.industries
-- lua source: addons/advanced-medic-mod/lua/entities/bloodbag_medicmod/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Bloodbag"
ENT.Category = "Medic Mod"
ENT.Author = "Venatuss"
ENT.Spawnable = true

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "Blood")
end

