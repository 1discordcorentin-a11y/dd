-- oink.industries
-- lua source: addons/ark_bukijutsu/lua/entities/ark_bukijutsu_sort.lua
-- ark_bukijutsu_sort (30/11/2026, copie de ark_katon_kt_sort) : entite generique d'un sort de Bukijutsu. Comportement dans
-- ARK_BUKIJUTSU.SORTS[sort] : Preparer(e, p) (serveur, avant Spawn), Penser(e, t) (serveur, chaque tick), Dessiner(e, t, cam)
-- (client), Retirer(e) (client), duree. Rendu deterministe a partir de T0 / Graine / TL (instant du tir) / C3 (point de tir) /
-- C4 (direction) ; la fin de chaque projectile vient du serveur (message ArkBukijutsu_Kunai).
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Bukijutsu : sort"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "Sort")
    self:NetworkVar("Float", 0, "T0")
    self:NetworkVar("Float", 1, "TL")
    self:NetworkVar("Int", 0, "Graine")
    self:NetworkVar("Vector", 0, "Depart")
    self:NetworkVar("Vector", 1, "C1")
    self:NetworkVar("Vector", 2, "C2")
    self:NetworkVar("Vector", 3, "C3")
    self:NetworkVar("Vector", 4, "C4")
    self:NetworkVar("Angle", 0, "Cap")
    self:NetworkVar("Entity", 0, "Lanceur")
end

-- 10/12 : les hooks du ciel 3D n'existent que pendant un sort (avant : permanents)
local actifs = {}
local function Suivre(e)
    if actifs[e] then return end
    if next(actifs) == nil then
        hook.Add("PreDrawSkyBox", "ArkBukijutsu_Ciel", function() ArkCielBK = true end)
        hook.Add("PostDrawSkyBox", "ArkBukijutsu_Ciel", function() ArkCielBK = false end)
    end
    actifs[e] = true
    local S = ARK_BUKIJUTSU and ARK_BUKIJUTSU.SORTS and ARK_BUKIJUTSU.SORTS.s
    local x = e:GetSort()
    if S and S.Suivre and (x == "s" or x == "") then S.Suivre(e) end          -- rang S : dessine par son propre hook
end
local function Oublier(e)
    actifs[e] = nil
    if next(actifs) == nil then
        hook.Remove("PreDrawSkyBox", "ArkBukijutsu_Ciel")
        hook.Remove("PostDrawSkyBox", "ArkBukijutsu_Ciel")
        ArkCielBK = false
    end
end

function ENT:Initialize()
    self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_NONE)
    self:DrawShadow(false)
    self:SetModel("models/hunter/plates/plate.mdl")
    self:SetRenderMode(RENDERMODE_TRANSCOLOR)
    self.Fins = {}
    if CLIENT then Suivre(self) end
end

local function Def(self)
    local B = ARK_BUKIJUTSU
    return B and B.SORTS and B.SORTS[self:GetSort()]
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
    function ENT:UpdateTransmitState() return TRANSMIT_ALWAYS end
    return
end

function ENT:Think()                                                         -- limites de dessin : une fois par seconde (elles ne bougent pas)
    Suivre(self)
    local d = self:GetDepart()
    self:SetRenderBoundsWS(d - Vector(3000, 3000, 800), d + Vector(3000, 3000, 1200))
    self:SetNextClientThink(CurTime() + 1)
    return true
end

function ENT:Draw() end

local function Retirer(e, T, s)                                              -- T : champs de l'entite (elle-meme, ou sa table si elle n'existe plus)
    Oublier(e)
    local D = ARK_BUKIJUTSU and ARK_BUKIJUTSU.SORTS and ARK_BUKIJUTSU.SORTS[s]
    if D and D.Retirer then D.Retirer(T) end
end
-- mise a jour complete du client : le moteur appelle OnRemove(true) puis rend la meme entite : on ne range que si elle n'est pas revenue
function ENT:OnRemove(complete)
    local s = self:GetSort()
    if not complete then Retirer(self, self, s) return end
    local T = self:GetTable()
    timer.Simple(0, function() if not IsValid(self) then Retirer(self, T, s) end end)
end

function ENT:DrawTranslucent()
    if ArkCielBK then return end
    local D = Def(self)
    if not D or not D.Dessiner then return end
    local t = CurTime() - self:GetT0()
    if t < -0.5 or t > (D.duree or 3) then return end
    D.Dessiner(self, t, EyePos())
end

