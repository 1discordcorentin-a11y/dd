-- oink.industries
-- lua source: addons/marnal_centaure_lvs/lua/entities/marnal_centaure_fumee/shared.lua
ENT.Type="anim"
ENT.Base="base_anim"
ENT.PrintName="FumigÃ¨ne du Centaure"
ENT.Spawnable=false
ENT.RenderGroup=RENDERGROUP_TRANSLUCENT
ENT.DureeVol=1.30
function ENT:SetupDataTables()
    self:NetworkVar("Vector",0,"Depart")
    self:NetworkVar("Vector",1,"Sommet")
    self:NetworkVar("Vector",2,"Arrivee")
    self:NetworkVar("Float",0,"Horloge")
    self:NetworkVar("Float",1,"DebutNuage")
    self:NetworkVar("Bool",0,"Deployee")
end
function ENT:PositionVol(t)
    local start,guide=self:GetDepart(),self:GetSommet()
    -- The first section is drawn on the mesh's local axis, even as the vehicle turns away.
    local cut=.16
    local exit=LerpVector(cut*2,start,guide)
    if t<=cut then return LerpVector(t/cut,start,exit) end
    local u=(t-cut)/(1-cut)
    return LerpVector(u,LerpVector(u,exit,guide),LerpVector(u,guide,self:GetArrivee()))
end

