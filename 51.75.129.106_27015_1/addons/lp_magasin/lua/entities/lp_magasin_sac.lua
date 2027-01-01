-- oink.industries
-- lua source: addons/lp_magasin/lua/entities/lp_magasin_sac.lua
--[[-------------------------------------------------------------------------
    lp_magasin_sac : sac d'argent d'un braquage (lp_magasin). E : le ramasser (argent liquide) ;
    un policier en service le rend au magasin. Non ramassé : retourne dans la caisse après SacDuree s.
---------------------------------------------------------------------------]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Sac d'argent"
ENT.Spawnable = false

function ENT:Initialize()
    if CLIENT then return end
    local B = LPMagasin and LPMagasin.Config.Braquage
    local m = B and B.SacModele or "models/props_junk/garbage_bag001a.mdl"
    if not util.IsValidModel(m) then m = B and B.SacSecours or "models/props_junk/garbage_bag001a.mdl" end
    self:SetModel(m)
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:SetSolid(SOLID_VPHYSICS)
    self:SetUseType(SIMPLE_USE)
    local phys = self:GetPhysicsObject()
    if IsValid(phys) then phys:Wake() end
    timer.Simple(B and B.SacDuree or 600, function()
        if IsValid(self) and LPMagasin.SacExpire then LPMagasin.SacExpire(self) end
    end)
end

if SERVER then
    function ENT:Use(ply)
        if LPMagasin and LPMagasin.RamasserSac then LPMagasin.RamasserSac(ply, self) end
    end
    function ENT:OnTakeDamage() return 0 end
else
    function ENT:Draw()
        self:DrawModel()
        if LPMagasin and LPMagasin.DessinerSac then LPMagasin.DessinerSac(self) end
    end
end

