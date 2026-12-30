-- oink.industries
-- lua source: addons/ark_natures_v2/lua/entities/ark_suitonb_gerbe.lua
-- Suiton B « Requins en orbite » : explosion d'eau = la gerbe simulee de la Bombe requin de Kisame, SANS la bulle.
-- Source : 1efelm_stn1_wtr04_00..16 (un maillage par image), reunis dans un seul modele a 17 bodygroups. Aucun maillage construit en Lua.
-- Donnees du jeu : serveur prive seulement.

AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Gerbe d'eau (Suiton B)"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

-- Arkaia (natures V2, 12/12/2026) : sans le kit (mode 0 du socle), l'entite reste inerte.
if not ARK_SUITONB then return end

local S = ARK_SUITONB
local X = S.GERBE

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "T0")
    self:NetworkVar("Float", 1, "Haut")         -- u au-dessus du sol (-1 = pas de sol)
    self:NetworkVar("Float", 2, "Echelle")      -- moins de 0,6 = petite gerbe d'apparition
    self:NetworkVar("Vector", 0, "Dir")
    self:NetworkVar("Int", 0, "Graine")
end

function ENT:UpdateTransmitState() return TRANSMIT_PVS end

if SERVER then
    function ENT:Initialize()
        self:SetModel("models/hunter/blocks/cube025x025x025.mdl")      -- jamais dessine
        self:DrawShadow(false)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_NONE)
    end

    -- o : { pos, dir, graine, echelle, son }
    function S.Gerbe(o)
        local e = ents.Create("ark_suitonb_gerbe")
        if not IsValid(e) then return end
        local pos, d = o.pos, Vector(o.dir)
        if d:LengthSqr() < 1e-4 then d = Vector(1, 0, 0) end
        d:Normalize()
        e:SetPos(pos)
        e:SetT0(CurTime())
        e:SetDir(d)
        e:SetGraine(o.graine)
        e:SetEchelle(o.echelle or 1)
        local tr = util.TraceLine({ start = pos + Vector(0, 0, 10), endpos = pos - Vector(0, 0, X.sol_max + 10), mask = MASK_SOLID_BRUSHONLY })
        e:SetHaut(tr.Hit and math.max(0, pos.z - tr.HitPos.z) or -1)
        e:Spawn()
        e:Activate()
        if o.son ~= false then (S.Son or sound.Play)(S.SONS .. "s_waterhit.wav", pos, 85, 100, 1) end      -- Arkaia : S.Son (portee du rang)
        SafeRemoveEntityDelayed(e, X.vie + 0.1)
        return e
    end
    return
end

-- ============================================================= client
local M_FLAQUE, M_ANNEAU = Material(S.MAT .. "flaque"), Material(S.MAT .. "anneau")
local function Lisse(a, b, x) x = math.Clamp((x - a) / (b - a), 0, 1) return x * x * (3 - 2 * x) end

-- Lumiere « depuis la camera » : $lightwarptexture devient la rampe de bord. L'exposition HDR de la map est compensee pour garder la
-- meme couleur d'eau partout. Memes tables a chaque appel.
local LUM = { { type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(1, 1, 1), dir = Vector(1, 0, 0) } }
local function Expo()
    local v = render.GetToneMappingScaleLinear()
    return math.Clamp(1.22 / math.max(v and v.x or 1, 0.01), 0.3, 1.25)
end
function S.Lumiere(pos, cam)
    local k = Expo()
    LUM[1].color:SetUnpacked(k, k, k)
    local d = LUM[1].dir
    d:Set(pos)
    d:Sub(cam)
    d:Normalize()
    render.SuppressEngineLighting(true)
    render.ResetModelLighting(0, 0, 0)
    render.SetLocalModelLights(LUM)
end
function S.LumiereFin()
    render.SetLocalModelLights()
    render.SuppressEngineLighting(false)
end

local CSM
local function Modele()
    if not IsValid(CSM) then
        CSM = ClientsideModel(S.MDL_GERBE, RENDERGROUP_OTHER)
        if IsValid(CSM) then CSM:SetNoDraw(true) end
    end
    return CSM
end

-- Modeles charges a l'arrivee du joueur si l'interrupteur est a 1 (ou des qu'il y passe) : rien a charger au premier lancer
hook.Add("InitPostEntity", "ArkSuitonB_Pret", function()
    timer.Create("ArkSuitonB_Pret", 2, 0, function()
        if not S.Actif() then return end
        timer.Remove("ArkSuitonB_Pret")
        Modele()
        S.ModeleRequin()
        -- Arkaia : la sonde de la reaction ne sert qu'aux proxys (ark_nv2_anims_proxy 1) ; sinon le recul est joue sur le
        -- vrai modele par le serveur, aucun modele client a garder en memoire
        local M = ARK_MUDRAS_NV2
        if not (M and M.ProxyActifs and not M.ProxyActifs()) then S.PreparerReaction() end
    end)
end)

-- rayon (u) de chaque image : la taille glisse vers l'image suivante (mouvement continu)
local RAY = { 35, 39, 68, 76, 84, 95, 100, 101, 119, 131, 149, 157, 168, 168, 168, 168, 168 }
local N_IMG = 17

-- tirage fixe par graine : meme gerbe chez tous les joueurs
local function Alea(graine)
    local s = (graine * 7919 + 104729) % 2147483647
    if s <= 0 then s = s + 2147483646 end
    return function(a, b)
        s = (s * 16807) % 2147483647
        return a + (b - a) * (s - 1) / 2147483646
    end
end

function ENT:Initialize() self:SetRenderBounds(Vector(-380, -380, -120), Vector(380, 380, 380)) end
function ENT:Draw() end

function ENT:Preparer()
    if self.Prep then return self.Prep end
    local A = Alea(self:GetGraine())
    local haut = self:GetHaut()
    local P = { petite = self:GetEchelle() < 0.6, L = {} }
    local L = P.L
    if P.petite then
        L[1] = { t0 = 0, a = Angle(-82, A(0, 360), A(0, 360)), s = 0.34, o = Vector(0, 0, 2) }
    else
        -- paires dos a dos comme dans le jeu ; la 1re suit l'elan du requin
        local cap = math.deg(math.atan2(self:GetDir().y, self:GetDir().x))
        for k, t0 in ipairs(X.paires) do
            local y = cap + (k - 1) * 52 + A(-14, 14)
            L[#L + 1] = { t0 = t0, a = Angle(-(k == 3 and A(58, 78) or A(12, 42)), y, A(0, 360)), s = A(1.15, 1.4), o = Vector(0, 0, A(-8, 8)) }
            L[#L + 1] = { t0 = t0 + 0.012, a = Angle(-(k == 2 and A(58, 78) or A(12, 42)), y + 180 + A(-20, 20), A(0, 360)), s = A(1.15, 1.4), o = Vector(0, 0, A(-8, 8)) }
        end
        -- bouillon : images les plus denses, jouees lentement, du sol a la tete de la cible
        local bas = -math.min(math.max(haut, 0), 36)
        for k, h in ipairs(X.bouillon) do
            local a = k * 2.4 + A(-0.3, 0.3)
            L[#L + 1] = { t0 = 0.015 + 0.046 * (k - 1), i0 = 2, ips = 15, tg = 0.12, a = Angle(-A(25, 75), math.deg(a), A(0, 360)),
                          s = A(0.85, 1.05), o = Vector(9 * math.cos(a), 9 * math.sin(a), bas + h) }
        end
        -- eclaboussures la ou la masse retombe
        if haut >= 0 then
            for k = 1, 7 do
                local a, r = k * 0.9 + A(-0.3, 0.3), A(26, 92)
                L[#L + 1] = { t0 = 0.5 + 0.045 * k, a = Angle(-A(74, 90), A(0, 360), A(0, 360)), s = A(0.26, 0.42),
                              o = Vector(r * math.cos(a), r * math.sin(a), bas + 1), tg = 0.1, g = 700 }
            end
        end
    end
    if haut >= 0 then
        local p = self:GetPos()
        local tr = util.TraceLine({ start = p + Vector(0, 0, 10), endpos = p - Vector(0, 0, X.sol_max + 20), mask = MASK_SOLID_BRUSHONLY })
        if tr.Hit then P.n, P.sol, P.sol2 = tr.HitNormal, tr.HitPos + tr.HitNormal * 0.7, tr.HitPos + tr.HitNormal * 1.1 end
        P.rot = A(0, 360)
    end
    self.Prep = P
    return P
end

local COL = Color(255, 255, 255, 255)
local VP = Vector()
function ENT:DrawTranslucent()
    local t = CurTime() - self:GetT0()
    if t < 0 or t > X.vie then return end
    local P = self:Preparer()
    local pos = self:GetPos()
    -- 1. sol : flaque a bord net et anneau d'onde
    if P.sol and not P.petite then
        local r = X.flaque * (0.3 + 0.7 * (1 - (1 - math.min(1, t / 0.22)) ^ 3)) * (1 - 0.35 * Lisse(0.75, 1.45, t))
        local c = math.min(255, 255 * Expo() ^ 0.4545)
        COL.r, COL.g, COL.b = c, c, c
        COL.a = 255 * Lisse(0, 0.04, t) * (1 - Lisse(0.8, 1.45, t))
        render.SetMaterial(M_FLAQUE)
        render.DrawQuadEasy(P.sol, P.n, 2 * r, 2 * r, COL, P.rot)
        local u = (t - 0.03) / 0.5
        if u > 0 and u < 1 then
            r = 30 + (X.anneau - 30) * (1 - (1 - u) ^ 2)
            COL.a = 255 * (1 - Lisse(0.62, 0.95, u))
            render.SetMaterial(M_ANNEAU)
            render.DrawQuadEasy(P.sol2, P.n, 2 * r, 2 * r, COL, P.rot + 40)
        end
    end
    -- 2. la gerbe
    local csm = Modele()
    if t >= 1.35 or not IsValid(csm) then return end
    S.Lumiere(pos, EyePos())
    for i = 1, #P.L do
        local g = P.L[i]
        local dt = t - g.t0
        if dt >= 0 then
            local ips = g.ips or X.ips
            local f = dt * ips + (g.i0 or 0)
            if f > 6 then f = 6 + (f - 6) * X.ips2 / ips end
            local tau = math.max(0, dt - (g.tg or 0.15))
            local chute = 0.5 * (g.g or X.gravite) * tau * tau
            -- dessinee jusqu'a ce que TOUT soit passe sous le sol (rien ne disparait en l'air)
            if f < N_IMG and chute < 215 * g.s + 60 then
                local k = math.floor(f)
                local suite = RAY[k + 2]
                VP:Set(pos)
                VP:Add(g.o)
                VP.z = VP.z - chute
                csm:SetPos(VP)
                csm:SetAngles(g.a)
                csm:SetModelScale(g.s * (suite and (1 + (f - k) * math.Clamp(suite / RAY[k + 1] - 1, -0.05, 0.5)) or 1), 0)
                csm:SetBodygroup(0, k)
                csm:SetupBones()
                csm:DrawModel()
            end
        end
    end
    S.LumiereFin()
end

