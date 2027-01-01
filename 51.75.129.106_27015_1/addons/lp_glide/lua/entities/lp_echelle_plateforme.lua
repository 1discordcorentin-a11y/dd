-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_echelle_plateforme.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : plancher de la nacelle de l'échelle (EPAN)
    Entité invisible et solide (plancher + garde-corps gauche, droit et arrière ;
    l'avant reste ouvert pour passer sur un toit ou une fenêtre). Créée et
    déplacée par lua/lp_glide/echelle/sv_echelle.lua ; solide seulement quand
    la nacelle est dépliée. Elle ne heurte pas le camion (NoCollide).
---------------------------------------------------------------------------]]
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Plancher de nacelle"
ENT.Author = "Liberty Paris"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.DoNotDuplicate = true
ENT.DisableDuplicator = true
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}

-- Dimensions (repère de l'entité : X avant, Y gauche, Z haut ; origine = centre du plancher)
ENT.Longueur = 56
ENT.Largeur = 56
ENT.HauteurRambarde = 40

local function Boite(mn, mx)
    local pts = {}
    for _, x in ipairs({ mn.x, mx.x }) do
        for _, y in ipairs({ mn.y, mx.y }) do
            for _, z in ipairs({ mn.z, mx.z }) do pts[#pts + 1] = Vector(x, y, z) end
        end
    end
    return pts
end

-- Physique créée des deux côtés : le client en a besoin pour prédire les
-- déplacements du joueur qui marche dessus (sinon il « tombe » puis est recalé).
function ENT:Initialize()
    self:SetModel("models/hunter/plates/plate1x1.mdl")
    self:DrawShadow(false)

    local L, l, h = self.Longueur / 2, self.Largeur / 2, self.HauteurRambarde
    self:PhysicsInitMultiConvex({
        Boite(Vector(-L, -l, -3), Vector(L, l, 0)),          -- plancher
        Boite(Vector(-L, l - 2, 0), Vector(L, l, h)),         -- garde-corps gauche
        Boite(Vector(-L, -l, 0), Vector(L, -l + 2, h)),       -- garde-corps droit
        Boite(Vector(-L, -l, 0), Vector(-L + 2, l, h)),       -- garde-corps arrière (côté échelle)
    })
    self:SetCollisionBounds(Vector(-L, -l, -3), Vector(L, l, h))
    self:SetSolid(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_NONE)
    self:EnableCustomCollisions(true)
    local phys = self:GetPhysicsObject()
    if IsValid(phys) then
        phys:EnableMotion(false)
        phys:SetMaterial("metal")
    end
end

if CLIENT then
    -- Invisible : la nacelle visible est celle du modèle du camion
    function ENT:Draw() end

    -- La physique client ne suit pas seule la position réseau : on la recale
    -- (seulement quand l'entité a bougé).
    function ENT:Think()
        local phys = self:GetPhysicsObject()
        if not IsValid(phys) then return end
        local p, a = self:GetPos(), self:GetAngles()
        if p ~= self.lpDernierePos or a ~= self.lpDerniereAng then
            phys:EnableMotion(false)
            phys:SetPos(p)
            phys:SetAngles(a)
            self.lpDernierePos, self.lpDerniereAng = p, a
        end
    end
end

