-- oink.industries
-- lua source: addons/ark_flag_capture/lua/entities/ent_ark_coffre_guerre/cl_init.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

include("shared.lua")

-- Un faisceau vert monte du coffre posé au sol : on le voit de loin. Porté,
-- il ne dépasse plus que de la tête du porteur.
local LASER = Material("trails/laser")
local VERT = Color(90, 230, 130)
local RB_MIN, RB_MAX = Vector(-48, -48, -16), Vector(48, 48, 760)
local A, B = Vector(0, 0, 0), Vector(0, 0, 0)
local PORTEE2 = 400 * 400

-- SUR LE DOS : le coffre est collé au haut du dos de son porteur, à l'os
-- ValveBiped.Bip01_Spine2, et suit donc le corps (accroupi, saut, animations).
-- Il est centré entre les omoplates, tourné selon le corps, la serrure vers
-- l'arrière. Rien n'est alloué par image : la matrice de l'os se lit champ par
-- champ, la position et l'angle de rendu sont réutilisés.
local OS_DOS = "ValveBiped.Bip01_Spine2"
local RPOS, RANG = Vector(0, 0, 0), Angle(0, 0, 0)

-- AU SOL : le coffre flotte doucement au-dessus du sol, se balance un peu, et
-- brille de la lueur dorée des objets légendaires, avec un halo qui respire
-- posé au sol. La lueur ne vit qu'à portée (gérée à 4 Hz dans Think) et
-- s'éteint dès qu'il est porté ou retiré. Rien n'est alloué par image : la
-- position au sol et le cap sont relevés dans Think.
local LUEUR = "arkaia_ui_legendary_2"
local LUEUR_PORTEE2, LUEUR_LIBERE2 = 1500 * 1500, 1800 * 1800
local FLOT_HAUT, FLOT_AMPL = 8, 3
local HALO = CreateMaterial("ArkFlagOps_HaloSol", "UnlitGeneric", {
    ["$basetexture"] = "sprites/light_glow02", ["$additive"] = 1,
    ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1,
})
local OR_HALO = Color(255, 205, 80, 150)
local HAUT = Vector(0, 0, 1)
local H = Vector(0, 0, 0)

local function Reglage()
    local d = ARK_FLAG_CONFIG and ARK_FLAG_CONFIG.CoffreDos or {}
    return d.echelle or 0.45, d.recul or 7, d.hauteur or -4, d.lacet or 180
end

function ENT:Initialize()
    self:SetRenderBounds(RB_MIN, RB_MAX)
end

function ENT:AllumerLueur()
    if self._ArkLueurKO then return end
    -- au milieu du coffre (hauteur de flottement comprise)
    local mn, mx = self:GetModelBounds()
    self._ArkLueurDec = self._ArkLueurDec or Vector(0, 0, 0)
    self._ArkLueurDec.z = (mn.z + mx.z) / 2 + FLOT_HAUT
    local fx = CreateParticleSystem(self, LUEUR, PATTACH_ABSORIGIN_FOLLOW, 0, self._ArkLueurDec)
    if not fx then self._ArkLueurKO = true return end
    self._ArkLueur = fx
end

function ENT:EteindreLueur()
    -- détachée AVANT l'arrêt : une poignée morte ne doit pas rester en place
    local fx = self._ArkLueur
    self._ArkLueur = nil
    if fx and (not fx.IsValid or fx:IsValid()) then
        if fx.StopEmissionAndDestroyImmediately then
            fx:StopEmissionAndDestroyImmediately()
        elseif fx.StopEmission then
            fx:StopEmission()
        end
    end
end

function ENT:Think()
    self:SetNextClientThink(CurTime() + 0.25)
    local porte = IsValid(self:GetPorteur())
    local pos = self:GetPos()
    self._ArkSol = self._ArkSol or Vector(0, 0, 0)
    self._ArkSol:Set(pos)
    self._ArkLacet = self:GetAngles().y
    self._ArkPose = not porte
    local lp = LocalPlayer()
    local d2 = IsValid(lp) and lp:EyePos():DistToSqr(pos) or math.huge
    self._ArkProche = d2 <= PORTEE2
    if porte or d2 > LUEUR_LIBERE2 then
        if self._ArkLueur then self:EteindreLueur() end
    elseif d2 <= LUEUR_PORTEE2 and not self._ArkLueur then
        self:AllumerLueur()
    end
    return true
end

function ENT:OnRemove()
    self:EteindreLueur()
end

--- Pose la position et l'angle de rendu du coffre sur le dos de `p`.
function ENT:PlacerSurLeDos(p)
    -- l'os se cherche une fois par modèle de joueur
    local mdl = p:GetModel()
    if self._ArkOsModele ~= mdl then
        self._ArkOsModele, self._ArkOs = mdl, p:LookupBone(OS_DOS)
    end
    -- le centre du coffre dans son propre modèle, mesuré une fois
    if not self._ArkCentreX then
        local mn, mx = self:GetModelBounds()
        self._ArkCentreX, self._ArkCentreZ = (mn.x + mx.x) / 2, (mn.z + mx.z) / 2
        self._ArkDemiProf = (mx.x - mn.x) / 2
    end
    local m = self._ArkOs and p:GetBoneMatrix(self._ArkOs)
    local bx, by, bz
    if m then
        bx, by, bz = m:GetField(1, 4), m:GetField(2, 4), m:GetField(3, 4)
    else
        local pp = p:GetPos()
        bx, by, bz = pp.x, pp.y, pp.z + 50
    end
    local s, recul, haut, lacet = Reglage()
    local yaw = p:GetRenderAngles().y
    local r = math.rad(yaw)
    -- le centre du coffre, derrière l'os
    local d = recul + self._ArkDemiProf * s
    local cx, cy, cz = bx - math.cos(r) * d, by - math.sin(r) * d, bz + haut
    -- l'origine du modèle, tourné de `lacet` : on retire le décalage de son centre
    local ra = math.rad(yaw + lacet)
    RPOS.x = cx - math.cos(ra) * self._ArkCentreX * s
    RPOS.y = cy - math.sin(ra) * self._ArkCentreX * s
    RPOS.z = cz - self._ArkCentreZ * s
    RANG.p, RANG.y, RANG.r = 0, yaw + lacet, 0
    self:SetRenderOrigin(RPOS)
    self:SetRenderAngles(RANG)
    self._ArkHautDos = cz + self._ArkCentreZ * s
end

function ENT:Draw()
    local p = self:GetPorteur()
    if IsValid(p) then
        self:PlacerSurLeDos(p)
        self:SetupBones()
        self:DrawModel()
        self:SetRenderOrigin(nil)
        self:SetRenderAngles(nil)
        return
    end
    local sol = self._ArkPose and self._ArkSol
    if sol then
        -- il flotte : monte et descend, se balance de quelques degrés
        local t = RealTime() * 1.7 + self:EntIndex()
        RPOS:Set(sol)
        RPOS.z = sol.z + FLOT_HAUT + math.sin(t) * FLOT_AMPL
        RANG.p = math.sin(t * 0.7) * 2.5
        RANG.y = self._ArkLacet + math.sin(t * 0.5) * 7
        RANG.r = math.cos(t * 0.6) * 2.5
        self:SetRenderOrigin(RPOS)
        self:SetRenderAngles(RANG)
        self:SetupBones()
        self:DrawModel()
        self:SetRenderOrigin(nil)
        self:SetRenderAngles(nil)
    else
        self:DrawModel()
    end
    if not self._ArkProche then return end
    if ARK_FLAGOPS and ARK_FLAGOPS.Panneau then
        self._ArkHaut = self._ArkHaut or (self:OBBMaxs().z + FLOT_HAUT + FLOT_AMPL + 14)
        ARK_FLAGOPS.Panneau(self, self._ArkHaut, "COFFRE DE GUERRE", "E — le porter au trésorier")
    end
end

function ENT:DrawTranslucent()
    local porte = IsValid(self:GetPorteur())
    if porte and self._ArkHautDos then
        -- porté : un court faisceau au-dessus du coffre, sur le dos
        A:Set(RPOS)
        A.z = self._ArkHautDos + 4
        B:Set(A)
        B.z = A.z + 110
    else
        A:Set(self._ArkSol or self:GetPos())
        B:Set(A)
        B.z = B.z + 720
        -- le halo doré qui respire, posé au sol sous le coffre
        local t = RealTime() * 2.2 + self:EntIndex()
        local souffle = 0.8 + math.sin(t) * 0.2
        OR_HALO.a = 150 * souffle
        H:Set(A)
        H.z = H.z + 1.5
        render.SetMaterial(HALO)
        render.DrawQuadEasy(H, HAUT, 120 * souffle, 120 * souffle, OR_HALO, (RealTime() * 12) % 360)
    end
    render.SetMaterial(LASER)
    render.DrawBeam(A, B, porte and 10 or 24, 0, 1, VERT)
end

