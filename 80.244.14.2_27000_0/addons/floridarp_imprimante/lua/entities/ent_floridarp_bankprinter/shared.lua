-- oink.industries
-- lua source: addons/floridarp_imprimante/lua/entities/ent_floridarp_bankprinter/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Imprimante bancaire"
ENT.Category = "Florida RP"
ENT.Author = "Florida RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.DisableDuplicator = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
    -- Nom standard DarkRP, nécessaire pour l'achat F4 et la propriété.
    self:NetworkVar("Entity", 0, "owning_ent")
    self:NetworkVar("Int", 0, "StoredCash")
    self:NetworkVar("Int", 1, "Paper")
    self:NetworkVar("Int", 2, "Ink")
    self:NetworkVar("Int", 3, "Battery")
    self:NetworkVar("Int", 4, "Condition")
    self:NetworkVar("Int", 5, "Temperature")
    self:NetworkVar("Int", 6, "Durability")
    self:NetworkVar("Int", 7, "Progress")
    self:NetworkVar("Int", 8, "StateCode")
    self:NetworkVar("Bool", 0, "PowerOn")
    self:NetworkVar("Bool", 1, "Jammed")
    self:NetworkVar("Bool", 2, "Overheated")
    self:NetworkVar("Float", 0, "ServiceUntil")
end

