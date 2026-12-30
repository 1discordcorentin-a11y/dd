-- oink.industries
-- lua source: addons/ark_natures_v2/lua/entities/ark_katon_s_destruction.lua
-- ark_katon_s_destruction : un lancer du Katon S. Tout le dessin se calcule depuis T0, Depart, Cap et Graine.
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Katon S : Destruction suprême"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
if not ARK_KATON_S then return end                          -- Arkaia : natures V2 en mode 0, kit non charge : entite inerte
local FONDU = 0.35                                         -- arrêt anticipé (lanceur mort ou parti, interrupteur coupé)

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "T0")
    self:NetworkVar("Float", 1, "Arret")
    self:NetworkVar("Int", 0, "Graine")
    self:NetworkVar("Vector", 0, "Depart")
    self:NetworkVar("Angle", 0, "Cap")
    self:NetworkVar("Entity", 0, "Lanceur")
end

function ENT:Initialize()
    self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_NONE)
    self:DrawShadow(false)
    self:SetModel("models/hunter/plates/plate.mdl")
    self:SetRenderMode(RENDERMODE_TRANSCOLOR)
    -- Arkaia : teinte, ciel et secousse (cl_ecran.lua) n'ont leurs crochets que pendant un sort
    if CLIENT and ARK_KATON_S.Eveiller then ARK_KATON_S.Eveiller() end
end

if SERVER then
    function ENT:UpdateTransmitState() return TRANSMIT_ALWAYS end      -- le mur va à 3 000 u : visible même sans voir le lanceur
    function ENT:Arreter()
        if self:GetArret() > 0 then return end
        self:SetArret(CurTime())
        ARK_KATON_S.Eteindre(self)
    end
    function ENT:Think()
        local S, n = ARK_KATON_S, CurTime()
        local a = self:GetArret()
        if a > 0 and n > a + FONDU + 0.15 or n - self:GetT0() > S.DM.T_FIN + 0.2 then self:Remove() return end
        if a <= 0 then
            local p = self:GetLanceur()
            if not IsValid(p) or not p:Alive() or not S.Actif() then self:Arreter() else S.Penser(self, n - self:GetT0()) end
        end
        self:NextThink(n)
        return true
    end
    return
end

local V1, V2 = Vector(6500, 6500, 1200), Vector(6500, 6500, 4500)
-- Arkaia : le sort ne bouge pas : cadre de rendu pose une fois (avant : recalcule a chaque image, deux vecteurs crees)
function ENT:Think()
    if self.ArkBornes then return end
    if self:GetT0() <= 0 then self:SetNextClientThink(CurTime()) return true end
    local d = self:GetDepart()
    self:SetRenderBoundsWS(d - V1, d + V2)
    self.ArkBornes = true
end
-- Arkaia (12/12/2026) : rien dans les passes du reflet et de la refraction de l'eau. Avant, sur une map avec de l'eau, tout
-- le sort etait calcule et dessine trois fois par image (mesure : ~20 000 triangles, 192 sprites, 9 appels de lumiere).
local find = string.find
local function PasseEau()
    local rt = render.GetRenderTarget()
    return rt ~= nil and find(rt:GetName(), "_rt_Water", 1, true) ~= nil
end
function ENT:Draw() end
function ENT:DrawTranslucent()
    local S = ARK_KATON_S
    if S.DANS_CIEL or not S.Dessiner then return end         -- passe du ciel 3D : pas de double géant dans le ciel
    if PasseEau() then return end
    local t, a = CurTime() - self:GetT0(), self:GetArret()
    if t < -0.5 or t > S.DM.T_FIN then return end
    local op = a > 0 and 1 - (CurTime() - a) / FONDU or 1
    if op > 0 then S.Dessiner(self, t, EyePos(), math.min(op, 1)) end
end

