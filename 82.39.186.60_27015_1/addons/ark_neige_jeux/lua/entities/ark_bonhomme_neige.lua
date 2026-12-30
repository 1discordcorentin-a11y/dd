-- oink.industries
-- lua source: addons/ark_neige_jeux/lua/entities/ark_bonhomme_neige.lua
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

--
--  UN BONHOMME DE NEIGE CONSTRUIT PAR LES JOUEURS (voir sh_neige_jeux.lua).
--
--  NI SOLIDE, NI PHYSIQUE : SOLID_NONE, MOVETYPE_NONE. On le traverse, il ne
--  bloque aucune rue, aucune porte, aucun projectile de combat. Ce qu'on vise
--  avec E et ce que touche une boule de neige se calcule sur ses sphères
--  (sh_neige_jeux.lua : N.BonhommeVise, sv : le vol des boules).
--
--  UN SEUL MODÈLE, UN SEUL DESSIN. `arkaia_bonhomme_neige.mdl` (article 9) porte
--  toutes les pièces en bodygroups : boules (1/2/3), visage, nez, boutons, bras,
--  chapeau (haut-de-forme / bonnet), écharpe ; et 24 familles de peau (6 couleurs
--  de boutons x 4 d'écharpe). Le serveur pose bodygroups et peau, le moteur les
--  réseaute et dessine. Banc du 26/11 : dessiné pièce par pièce (18 appels de
--  ~12 µs), 12 bonshommes complets coûtaient 2,3 ms par image ; en un modèle,
--  c'est un appel par bonhomme. Le générateur du modèle :
--  D:\arkaia_neige_jeux\outils\gen_bonhomme_composite.py.

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Bonhomme de neige"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

local MODELE = "models/slayn/arkaia/arkaia_bonhomme_neige/arkaia_bonhomme_neige.mdl"

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "Etape")
    self:NetworkVar("Int", 1, "Deco")
    self:NetworkVar("Int", 2, "Graine")
    self:NetworkVar("Float", 0, "Fin")
    self:NetworkVar("Entity", 0, "Proprio")
end

local function Registre() return ARK_NEIGE and ARK_NEIGE.Registre end

function ENT:Initialize()
    self:SetModel(MODELE)
    if SERVER then
        self:SetSolid(SOLID_NONE)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
        self:DrawShadow(false)
        self:Appliquer()
    else
        self:SetRenderBounds(Vector(-34, -34, -2), Vector(34, 34, 98))
    end
    local R = Registre()
    if R then R[self] = true end
end

--- `complet` : retiré par une mise à jour complète du client (il revient aussitôt) :
--- pas de nuage, ce n'est pas un bonhomme qui tombe.
function ENT:OnRemove(complet)
    local R = Registre()
    if R then R[self] = nil end
    if CLIENT and not complet and ARK_NEIGE and ARK_NEIGE.Pouf and self.ArkVu then
        ARK_NEIGE.Pouf(self:GetPos() + Vector(0, 0, 30), 1.6)
    end
end

if SERVER then
    function ENT:UpdateTransmitState() return TRANSMIT_PVS end

    --- Bodygroups et peau d'après l'étape, les accessoires et la graine. À rappeler
    --- après chaque changement (sv_neige_jeux.lua le fait).
    local GROUPES = { "visage", "nez", "boutons", "bras", "chapeau", "echarpe" }   -- = N.DECOS, dans l'ordre
    function ENT:Appliquer()
        local g, deco = self:GetGraine(), self:GetDeco()
        local id = self:FindBodygroupByName("boules")
        if id >= 0 then self:SetBodygroup(id, math.Clamp(self:GetEtape(), 1, 3) - 1) end
        local troisBoules = self:GetEtape() >= 3
        for i, nom in ipairs(GROUPES) do
            local b = self:FindBodygroupByName(nom)
            if b >= 0 then
                local mis = troisBoules and bit.band(deco, bit.lshift(1, i - 1)) ~= 0
                local v = mis and 1 or 0
                if mis and nom == "chapeau" then v = (g % 2 == 0) and 1 or 2 end
                self:SetBodygroup(b, v)
            end
        end
        self:SetSkin((g % 6) * 4 + (math.floor(g / 7) % 4))
    end
    return
end

-- ════════════════════════════════════════════════════════════════════════════
--  CLIENT
-- ════════════════════════════════════════════════════════════════════════════

local N = ARK_NEIGE

--- Un modèle client partagé par forme (les boules lancées et tenues, cl_neige_jeux.lua).
local modeles, bornes = {}, {}
function N.Modele(chemin)
    local cs = modeles[chemin]
    if cs == nil then
        cs = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
        if IsValid(cs) then
            cs:SetNoDraw(true)
            cs:DrawShadow(false)
            local mi, ma = cs:GetModelBounds()
            bornes[chemin] = { mi, ma }
        else
            cs = false
        end
        modeles[chemin] = cs
    end
    return cs or nil
end
function N.Bornes(chemin)
    local b = bornes[chemin]
    if b then return b[1], b[2] end
end

-- la neige des boules : une texture de neige déjà publiée (article 10)
-- ($color2 éclaircit : sans lui, la neige en boule paraissait gris-bleu à l'ombre, banc du 26/11)
N.MAT_NEIGE = CreateMaterial("ark_neige_boule_v2", "VertexLitGeneric", {
    ["$basetexture"] = "slayn/arkaia/arkaia_detail_7_3/snow_full001",
    ["$bumpmap"] = "slayn/arkaia/arkaia_detail_7_3/snow_full001_normal",
    ["$color2"] = "[1.3 1.3 1.32]",
    ["$model"] = "1",
})

local mFonte = Matrix()
local vFonte = Vector()

-- REPLI : le modèle vit dans l'article 9. Tant qu'un joueur ne l'a pas (article pas encore à jour chez lui),
-- on dessine les boules avec la sphère de base de GMod plutôt qu'un « ERROR » rouge au milieu de la rue.
local modeleOk
local SPHERE = "models/hunter/misc/sphere1x1.mdl"
local mRepli, vRepli = Matrix(), Vector()
local function Repli(ent)
    local cs = N.Modele(SPHERE)
    local _, ma = N.Bornes(SPHERE)
    if not cs or not ma then return end
    for i = 1, math.Clamp(ent:GetEtape(), 1, 3) do
        local b = N.BOULES[i]
        local e = b.r / math.max(1, ma.z)
        cs:SetPos(ent:LocalToWorld(Vector(0, 0, b.z)))
        cs:SetAngles(ent:GetAngles())
        vRepli:SetUnpacked(e, e, e)
        mRepli:Identity()
        mRepli:Scale(vRepli)
        cs:EnableMatrix("RenderMultiply", mRepli)
        cs:InvalidateBoneCache()
        cs:SetupBones()
        render.MaterialOverride(N.MAT_NEIGE)
        cs:DrawModel()
        render.MaterialOverride(nil)
    end
end

function ENT:Draw()
    if EyePos():DistToSqr(self:GetPos()) > N.CFG.dessin * N.CFG.dessin then return end
    self.ArkVu = true
    if modeleOk == nil then modeleOk = file.Exists(MODELE, "GAME") end
    if not modeleOk then Repli(self) return end
    -- la fonte : les dernières secondes, le bonhomme s'affaisse vers le sol
    local fin = self:GetFin()
    local f = 1
    if fin > 0 then
        local reste = fin - CurTime()
        if reste < N.CFG.fondre then f = math.Clamp(reste / N.CFG.fondre, 0.15, 1) end
    end
    if f < 1 then
        vFonte:SetUnpacked(f, f, f)
        mFonte:Identity()
        mFonte:Scale(vFonte)
        self:EnableMatrix("RenderMultiply", mFonte)
        self.ArkFond = true
    elseif self.ArkFond then
        self:DisableMatrix("RenderMultiply")
        self.ArkFond = nil
    end
    self:DrawModel()
end

