-- oink.industries
-- lua source: addons/lp_inventaire/lua/entities/lp_coffre_banque/shared.lua
--[[-------------------------------------------------------------------------
    lp_coffre_banque : casiers des coffres de la banque (lp_inventaire 1.6.0)
    Posé par le staff (lp_coffre_poser), replacé au démarrage et après un nettoyage de la carte.
    E : ouvre le coffre personnel du personnage (sv_coffre.lua). Figé, non déplaçable par les joueurs.
    1.6.1 : malle de CS:S (models/props/cs_militia/footlocker01_closed.mdl) ; contenu CS:S nécessaire.
---------------------------------------------------------------------------]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Coffres de la banque"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:Initialize()
    if SERVER then
        local cfg = LPInv and LPInv.Config and LPInv.Config.Coffre
        self:SetModel(cfg and cfg.Modele or "models/props/cs_militia/footlocker01_closed.mdl")
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:EnableMotion(false) end
        -- si l'origine du modèle n'est pas à sa base, on le pose quand même sur le sol visé
        local mn = self:OBBMins()
        self:SetPos(self:GetPos() - Vector(0, 0, mn.z))
    end
end

if SERVER then
    function ENT:Use(ply)
        if IsValid(ply) and ply:IsPlayer() and LPInv and LPInv.OuvrirCoffre then LPInv.OuvrirCoffre(ply, self) end
    end
    return
end

function ENT:Draw()
    self:DrawModel()
    if EyePos():DistToSqr(self:GetPos()) > 220 ^ 2 or not LPInv.DessinerEtiquette then return end
    local cfg = LPInv.Config.Coffre
    LPInv.DessinerEtiquette(self, cfg.Nom or "Coffres de la banque", "E : ouvrir ton coffre")
end

