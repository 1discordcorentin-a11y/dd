-- oink.industries
-- lua source: addons/ark_natures_v2/lua/entities/ark_futon_yu_sort.lua
-- ark_futon_yu_sort (24/11/2026) : entite generique d'un sort Futon (ark_futon_yu). Le comportement est dans ARK_FUTON_YU.SORTS[sort] :
--   Preparer(e, p) (serveur, avant Spawn), Penser(e, t) (serveur, chaque tick), Dessiner(e, t, cam) (client), duree.
-- Tout le rendu est deterministe a partir de T0 / Depart / Cap / Graine / Cibles ; la fin des projectiles vient des evenements serveur.
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Futon p6 : sort"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "Sort")
    self:NetworkVar("Float", 0, "T0")
    self:NetworkVar("Int", 0, "Graine")
    self:NetworkVar("Vector", 0, "Depart")
    self:NetworkVar("Vector", 1, "C1")
    self:NetworkVar("Vector", 2, "C2")
    self:NetworkVar("Vector", 3, "C3")
    self:NetworkVar("Vector", 4, "C4")
    self:NetworkVar("Angle", 0, "Cap")
    self:NetworkVar("Entity", 0, "Lanceur")
end

-- Arkaia : crochets du ciel accroches au premier sort (jamais au chargement : en mode 0, aucun crochet de dessin).
local function AccrocherCiel()
    if not CLIENT or ARK_FUTON_YU_CIEL_ACCROCHE then return end
    ARK_FUTON_YU_CIEL_ACCROCHE = true
    hook.Add("PreDrawSkyBox", "ArkFutonYU_Ciel", function() ArkCielYU = true end)
    hook.Add("PostDrawSkyBox", "ArkFutonYU_Ciel", function() ArkCielYU = false end)
end

function ENT:Initialize()
    AccrocherCiel()
    self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_NONE)
    self:DrawShadow(false)
    self:SetModel("models/hunter/plates/plate.mdl")
    self:SetRenderMode(RENDERMODE_TRANSCOLOR)
    self.Fins = {}
end

local function Def(self)
    local S = ARK_FUTON_YU
    return S and S.SORTS and S.SORTS[self:GetSort()]
end

if SERVER then
    function ENT:Think()
        local D = Def(self)
        local t = CurTime() - self:GetT0()
        if not D or t > (D.duree or 3) + 0.2 then self:Remove() return end
        -- 09/12 (Toshi : « quand on avance en meme temps, la tech spawn derriere ») : tant que le geste du sort part du lanceur
        -- (D.suivre secondes), le depart suit ses pieds ; ensuite il reste fige comme avant.
        if D.suivre and t < D.suivre then
            local lan = self:GetLanceur()
            if IsValid(lan) and lan:Alive() then
                local p = lan:GetPos()
                if p:DistToSqr(self:GetDepart()) > 1 then self:SetDepart(p) self:SetPos(p) end
            end
        end
        if D.Penser then D.Penser(self, t) end
        self:NextThink(CurTime())
        return true
    end
    -- Arkaia (natures V2) : quand le sort s'arrete (fin, nettoyage de la map), ses prises ARK_CC tombent.
    function ENT:OnRemove()
        local S = ARK_FUTON_YU
        if S and S.LacherTout then S.LacherTout(self) end
    end
    return
end

-- 05/12 (optimisation) : memes bornes qu'avant (Depart -6500/-6500/-1200 a +6500/+6500/+4500), mais sans creer 4 Vector par image.
-- Bornes NON reduites : les sorts a, s et x assombrissent l'ecran depuis Dessiner (S.PPA, cam.Start2D, Assombrir) ; qui voit cet
-- assombrissement depend donc de quand l'entite est dessinee, et des bornes plus petites changeraient l'image de certains joueurs.
-- 08/12 (optimisation) : bornes reposees seulement quand Depart change (chaque pose reinscrit l'entite dans les feuilles de la map),
-- et a chaque image pendant la premiere seconde (arrivee des donnees reseau). Meme boite qu'avant.
local BMIN, BMAX = Vector(), Vector()
local BORNES = setmetatable({}, { __mode = "k" })
function ENT:Think()
    local d = self:GetDepart()
    local x, y, z = d.x, d.y, d.z
    local now = CurTime()
    local b = BORNES[self]
    if not b then b = { fin = now + 1 } BORNES[self] = b end
    if now < b.fin or x ~= b.x or y ~= b.y or z ~= b.z then
        b.x, b.y, b.z = x, y, z
        BMIN:SetUnpacked(x - 6500, y - 6500, z - 1200)
        BMAX:SetUnpacked(x + 6500, y + 6500, z + 4500)
        self:SetRenderBoundsWS(BMIN, BMAX)
    end
    self:SetNextClientThink(now)
    return true
end

function ENT:Draw() end

function ENT:OnRemove()
    local S = ARK_FUTON_YU
    if S and S.DENT then S.DENT[self] = nil end
    if S and S.PP then S.PP[self] = nil end
    BORNES[self] = nil
end

function ENT:DrawTranslucent()
    if ArkCielYU then return end                      -- passe du ciel 3D : pas de double geant dans le ciel
    local D = Def(self)
    if not D or not D.Dessiner then return end
    local t = CurTime() - self:GetT0()
    if t < -0.5 or t > (D.duree or 3) then return end
    -- 05/12 (optimisation, passe 2) : vue posee pour le rejet hors champ du kit (S.VueMaj), retiree a la sortie meme en cas d'erreur
    local S = ARK_FUTON_YU
    if not (S and S.VueMaj) then D.Dessiner(self, t, EyePos()) return end
    S.VueMaj()
    local ok, err = pcall(D.Dessiner, self, t, EyePos())
    S.VueFin()
    if not ok then error(err, 0) end
end

