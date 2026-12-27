-- oink.industries
-- lua source: addons/floridarp_laboratoire/lua/entities/ent_floridarp_labo_station/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Module de laboratoire Florida RP"
ENT.Category = "Florida RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.DisableDuplicator = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
    self:NetworkVar("Int",0,"Kind")
    self:NetworkVar("Bool",0,"Busy")
    self:NetworkVar("Float",0,"StartedAt")
    self:NetworkVar("Float",1,"EndsAt")
    self:NetworkVar("String",0,"OperatorName")
end

