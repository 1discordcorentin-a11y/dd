-- oink.industries
-- lua source: addons/lp_scelles/lua/entities/lp_scelles_coffre.lua
--[[-------------------------------------------------------------------------
    lp_scelles_coffre : coffre des scellés de la police (lp_scelles)
    Posé par le staff (lp_scelles_poser), replacé au démarrage et après un nettoyage de la carte.
    E : agent en service → fenêtre des scellés (dépôt) ; Police judiciaire → dépôt, retrait, destruction.
    Figé, non déplaçable par les joueurs.
---------------------------------------------------------------------------]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Coffre des scellés"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:Initialize()
    if SERVER then
        self:SetModel(LPScelles and LPScelles.Modele and LPScelles.Modele() or "models/props_wasteland/controlroom_storagecloset001a.mdl")
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:EnableMotion(false) end
        -- origine du modèle pas à sa base : on le pose quand même sur le sol visé
        local mn = self:OBBMins()
        self:SetPos(self:GetPos() - Vector(0, 0, mn.z))
    end
end

if SERVER then
    function ENT:Use(ply)
        if IsValid(ply) and ply:IsPlayer() and LPScelles and LPScelles.Ouvrir then LPScelles.Ouvrir(ply, self) end
    end
    return
end

function ENT:Draw()
    self:DrawModel()
    if EyePos():DistToSqr(self:GetPos()) > 220 ^ 2 or not (LPInv and LPInv.DessinerEtiquette) or not LPScelles then return end
    local ply = LocalPlayer()
    local sous = "Réservé à la police"
    if LPScelles.PeutRetirer(ply) then sous = "E : ouvrir les scellés"
    elseif LPScelles.PeutDeposer(ply) then sous = "E : déposer une saisie" end
    LPInv.DessinerEtiquette(self, LPScelles.Config.Nom or "Scellés", sous)
end

