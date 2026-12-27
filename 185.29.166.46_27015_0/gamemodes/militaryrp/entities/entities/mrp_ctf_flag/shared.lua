-- oink.industries
-- lua source: gamemodes/militaryrp/entities/entities/mrp_ctf_flag/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Drapeau de secteur CTF"
ENT.Author = "Paradox MilitaryRP"
ENT.Category = "Paradox MilitaryRP"
ENT.Spawnable = false
ENT.AdminOnly = true

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "ZoneID")
    self:NetworkVar("String", 1, "ZoneName")
    self:NetworkVar("String", 2, "OwnerFaction")
    self:NetworkVar("String", 3, "RaiderFaction")
    self:NetworkVar("Float", 0, "Progress")
    self:NetworkVar("Bool", 0, "Contested")
    self:NetworkVar("Bool", 1, "UseToStart")
    self:NetworkVar("Int", 0, "StashedMoney")
end

