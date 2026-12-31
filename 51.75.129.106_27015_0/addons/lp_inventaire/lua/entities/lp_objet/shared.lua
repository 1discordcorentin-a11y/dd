-- oink.industries
-- lua source: addons/lp_inventaire/lua/entities/lp_objet/shared.lua
--[[-------------------------------------------------------------------------
    lp_objet : objet d'inventaire posé au sol (lp_inventaire). E : ramasser.
    Aucun Think. Le contenu (ENT.LPItem) n'existe que côté serveur ; le client ne voit que le nom.
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Objet"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE

if SERVER then
    function ENT:Initialize()
        if not self:PhysicsInit(SOLID_VPHYSICS) then
            self:PhysicsInitBox(Vector(-6, -6, -2), Vector(6, 6, 4))
        end
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)
        self:SetCollisionGroup(COLLISION_GROUP_WEAPON)    -- ne bloque pas les joueurs
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:Wake() end
    end

    function ENT:Use(activator)
        if LPInv and LPInv.Ramasser then LPInv.Ramasser(activator, self) end
    end
else
    local DIST = 160 * 160
    function ENT:Draw()
        local g = self:GetNW2Int("LPInv.Gilet", 0)
        if g > 0 and LPInv and LPInv.DessinerGiletSol then LPInv.DessinerGiletSol(self, g) else self:DrawModel() end
        if EyePos():DistToSqr(self:GetPos()) > DIST then return end
        local nom = self:GetNW2String("LPInv.Nom", "")
        if nom == "" or not LPInv or not LPInv.DessinerEtiquette then return end
        LPInv.DessinerEtiquette(self, nom, "E : ramasser")
    end
end

