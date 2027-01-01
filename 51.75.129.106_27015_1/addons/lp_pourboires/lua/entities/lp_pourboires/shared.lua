-- oink.industries
-- lua source: addons/lp_pourboires/lua/entities/lp_pourboires/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Pot à pourboires"
ENT.Spawnable = false
ENT.PlayerUse = true
ENT.DisableDuplicator = true
ENT.Portee = 100
ENT.Plafond = 10000

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "owning_ent")
end

