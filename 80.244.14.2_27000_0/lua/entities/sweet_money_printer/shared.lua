-- oink.industries
-- lua source: lua/entities/sweet_money_printer/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Sweet Money Printer"
ENT.Author = "SweetTea"
ENT.Spawnable = false


function ENT:initVars()
    self.model = "models/props_c17/consolebox01a.mdl"
    self.damage = 100
    self.DisplayName = "Money Printer"
    self.SeizeReward = GAMEMODE.Config.printerreward
end

function ENT:SetupDataTables()
    self:NetworkVar("Int",0,"total")
    self:NetworkVar("Int",1,"lvl")
    self:NetworkVar("Int",2,"xp")
    self:NetworkVar("Int",3,"amount")
    self:NetworkVar("Int",4,"energy")
    self:NetworkVar("Int",5,"upgp")
    self:NetworkVar("Entity", 0, "owning_ent")
end


SWRP_MP_XP_TABLE = {}
for i = 1, 10 do
    SWRP_MP_XP_TABLE[i] = 120 * i + 25*i
end

SWRP_MP_UPGRADE_TABLE = {
    {id = "f", max=4, def=1}, //Fast
    {id = "m", max=4, def=1}, //More
    {id = "d", max=5, def=1}, //Des
}


