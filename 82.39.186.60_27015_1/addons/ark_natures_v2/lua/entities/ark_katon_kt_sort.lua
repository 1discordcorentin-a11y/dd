-- oink.industries
-- lua source: addons/ark_natures_v2/lua/entities/ark_katon_kt_sort.lua
-- ark_katon_kt_sort (25/11/2026, copie de ark_futon_yu_sort) : entite generique d'un sort Futon (ark_katon_kt). Le comportement est dans ARK_KATON_KT.SORTS[sort] :
--   Preparer(e, p) (serveur, avant Spawn), Penser(e, t) (serveur, chaque tick), Dessiner(e, t, cam) (client), duree.
-- Tout le rendu est deterministe a partir de T0 / Depart / Cap / Graine / Cibles ; la fin des projectiles vient des evenements serveur.
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Katon : sort"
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

function ENT:Initialize()
    self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_NONE)
    self:DrawShadow(false)
    self:SetModel("models/hunter/plates/plate.mdl")
    self:SetRenderMode(RENDERMODE_TRANSCOLOR)
    self.Fins = {}
end

local function Def(self)
    local S = ARK_KATON_KT
    return S and S.SORTS and S.SORTS[self:GetSort()]
end

if SERVER then
    function ENT:Think()
        local D = Def(self)
        local t = CurTime() - self:GetT0()
        if not D or t > (D.duree or 3) + 0.2 then self:Remove() return end
        if D.Penser then D.Penser(self, t) end
        self:NextThink(CurTime())
        return true
    end
    return
end

-- 08/12 (FPS) : bornes de rendu posees seulement quand le depart, la position ou l'angle change (au 1er Think, puis jamais pour
-- un sort pose). Avant : a chaque image, 4 Vector et une boite de 13 000 x 13 000 u que le moteur re-range dans les feuilles de
-- la map. Meme boite qu'avant.
function ENT:Think()
    local d, p, a = self:GetDepart(), self:GetPos(), self:GetAngles()
    if d ~= self.ArkBornesD or p ~= self.ArkBornesP or a ~= self.ArkBornesA then
        self.ArkBornesD, self.ArkBornesP, self.ArkBornesA = d, p, a
        self:SetRenderBoundsWS(d - Vector(6500, 6500, 1200), d + Vector(6500, 6500, 4500))
    end
    self:SetNextClientThink(CurTime())
    return true
end

function ENT:Draw() end

-- 06/12 (FPS) : les PCF du kit (cl_feu_storm.lua) sont crees sans entite et arretes PAR LE DESSIN, a des seuils de temps. Ceux de
-- la liste emettent SANS FIN (emit_continuously sans duree, dans le systeme ou un enfant) : si l'entite n'est pas dessinee au bon
-- moment (hors PVS, dormante, boite de rendu hors champ), ils emettaient et se dessinaient jusqu'a la fin de la session (ex. feu au
-- sol de l'Endan : 5 foyers d'environ 190 particules). Au retrait de l'entite, ceux qui tournent encore sont arretes comme le fait le
-- dessin (StopEmission(false, false) : les particules en vol finissent leur vie). Cas normal : deja arretes, rien ne change.
local SANS_FIN = {
    arkaia_ktst_gkk_meche = true, arkaia_ktst_gkk_meche2 = true, arkaia_ktst_gkk_front = true, arkaia_ktst_gkk_balle = true,
    arkaia_ktst_bal_boule = true, arkaia_ktzo_ns_katon_rang_s_final = true, arkaia_ktzo_ns_katonrang_s_effect_final = true,
    arkaia_ktzl_ns_katon_rang_s_final = true, arkaia_ktzl_ns_katonrang_s_effect_final = true,     -- variante lointaine (cl_feu_storm)
}
local ETATS = { "KTST", "KTSC", "KTSB", "KTSA", "KTZK" }      -- tables d'etat des rendus Storm (PCF dedans, a toute profondeur)
local PRIMITIF = { number = true, boolean = true, string = true, ["function"] = true, thread = true }
local function ArreterSansFin(t, vus)
    for _, v in pairs(t) do
        local tv = type(v)
        if tv == "table" then
            if not vus[v] then vus[v] = true ArreterSansFin(v, vus) end
        elseif not PRIMITIF[tv] and IsValid(v) and v.GetEffectName and SANS_FIN[v:GetEffectName()] then
            v:StopEmission(false, false)
        end
    end
end

function ENT:OnRemove(fullUpdate)
    local S = ARK_KATON_KT
    if S and S.DENT then S.DENT[self] = nil end
    if S and S.PP then S.PP[self] = nil end
    local etats = {}
    for _, k in ipairs(ETATS) do
        if self[k] then etats[k] = self[k] end
    end
    if not next(etats) then return end
    if not fullUpdate then return ArreterSansFin(etats, {}) end
    -- mise a jour complete : l'entite revient d'ordinaire tout de suite, avec ses tables ; on n'arrete que ce qui n'est pas revenu
    local ent = self
    timer.Simple(0, function()
        local vus = {}
        for k, E in pairs(etats) do
            if not (IsValid(ent) and ent[k] == E) and not vus[E] then vus[E] = true ArreterSansFin(E, vus) end
        end
    end)
end

-- Arkaia (natures V2) : les entites se chargent dans tous les modes ; ces crochets par image ne viennent qu'avec le kit (modes 1 et 2).
if ARK_KATON_KT then
    hook.Add("PreDrawSkyBox", "ArkKatonKT_Ciel", function() ArkCielKT = true end)
    hook.Add("PostDrawSkyBox", "ArkKatonKT_Ciel", function() ArkCielKT = false end)
end
function ENT:DrawTranslucent()
    if ArkCielKT then return end                      -- passe du ciel 3D : pas de double geant dans le ciel
    local D = Def(self)
    if not D or not D.Dessiner then return end
    local t = CurTime() - self:GetT0()
    if t < -0.5 or t > (D.duree or 3) then return end
    D.Dessiner(self, t, EyePos())
end

