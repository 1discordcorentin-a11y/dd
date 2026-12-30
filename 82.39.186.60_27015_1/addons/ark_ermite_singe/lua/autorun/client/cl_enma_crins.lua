-- oink.industries
-- lua source: addons/ark_ermite_singe/lua/autorun/client/cl_enma_crins.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- ENMA, CRINIERE ET QUEUE VIVANTES (v2, 29/11/2026). Le modele d'Enma publie (article 6) porte deux chaines que
-- ses sequences n'animent pas : la criniere (hair_1-7, du crane au creux des reins) et la queue (tail_1-6). Sans
-- simulation elles restent figees comme du bois pendant les bonds et les coups. Ici : une chaine de Verlet par image
-- (gravite, inertie, rappel doux vers la pose du modele, houle propre de la queue), posee sur les os par le rappel
-- BuildBonePositions. La criniere ne traverse pas le corps (capsule bassin -> tete).
if SERVER then return end

ARK_SINGE = ARK_SINGE or {}
local S = ARK_SINGE

local Clamp, acos, deg, sin = math.Clamp, math.acos, math.deg, math.sin
-- rappel = part de l'ecart a la pose du modele rattrapee par image ; houle = balancement propre (unites, Hz)
-- deux corps d'Enma : le modele publie (os ValveBiped, hair/tail) et l'Enma du jeu (crinière pony01-05 d'environ 2 m,
-- a l'horizontale dans la pose de reference : elle doit tomber, d'ou un rappel tres faible ; queue tail-tail4)
local PROFILS = {
    {
        chaines = {
            { os = { "hair_1", "hair_2", "hair_3", "hair_4", "hair_5", "hair_6", "hair_7" }, gravite = 1.0, rappel = 0.03, amorti = 0.9 },
            { os = { "tail_1", "tail_2", "tail_3", "tail_4", "tail_5", "tail_6" }, gravite = 0.3, rappel = 0.06, amorti = 0.88,
              houle = 7, freq = 0.5 },
        },
        corps = { bas = "ValveBiped.Bip01_Pelvis", haut = "ValveBiped.Bip01_Head1", rayon = 9 },
    },
    {
        chaines = {
            { os = { "pony01", "pony02", "pony03", "pony04", "pony05" }, gravite = 1.0, rappel = 0.006, amorti = 0.92 },
            { os = { "tail", "tail1", "tail2", "tail3", "tail4" }, gravite = 0.35, rappel = 0.05, amorti = 0.88, houle = 9, freq = 0.55 },
        },
        corps = { bas = "pelvis", haut = "head", rayon = 14 },
    },
}
local GRAV = Vector(0, 0, -520)
local tmpV, tmpD, tmpA = Vector(), Vector(), Vector()

local function Preparer(m, defs)
    local L = {}
    for _, d in ipairs(defs) do
        local ids = {}
        for _, n in ipairs(d.os) do
            local i = m:LookupBone(n)
            if not i then ids = nil break end
            ids[#ids + 1] = i
        end
        if ids and #ids >= 2 then
            L[#L + 1] = { ids = ids, g = d.gravite, r = d.rappel, am = d.amorti, houle = d.houle, freq = d.freq,
                phase = math.Rand(0, 6.28), P = {}, Po = {}, A = {}, Mx = {}, pret = false }
        end
    end
    return L
end

-- le premier profil dont les os existent sur ce modele
local function PreparerModele(m)
    for _, pr in ipairs(PROFILS) do
        local L = Preparer(m, pr.chaines)
        if #L > 0 then
            L.bas, L.haut, L.rayon = m:LookupBone(pr.corps.bas), m:LookupBone(pr.corps.haut), pr.corps.rayon
            return L
        end
    end
end

-- repousse p hors de la capsule [a, b] de rayon r
local function HorsCapsule(p, a, b, r)
    tmpD:Set(b) tmpD:Sub(a)
    local l2 = tmpD:LengthSqr()
    local t = 0
    if l2 > 0.01 then
        tmpV:Set(p) tmpV:Sub(a)
        t = Clamp(tmpV:Dot(tmpD) / l2, 0, 1)
    end
    tmpD:Mul(t) tmpD:Add(a)          -- point le plus proche sur l'axe
    tmpV:Set(p) tmpV:Sub(tmpD)
    local d = tmpV:Length()
    if d < r and d > 0.001 then
        tmpV:Mul(r / d) tmpD:Add(tmpV) p:Set(tmpD)
    end
end

-- un pas de simulation et la pose des os (un pas par image ; les appels suivants de la meme image reposent seulement)
local function Simuler(m)
    local L = m.ArkChaines
    if not L then return end
    local fn = FrameNumber()
    local pas = m.ArkChainesImage ~= fn
    m.ArkChainesImage = fn
    local dt = Clamp(FrameTime(), 0.001, 0.05)
    local echelle = m:GetModelScale() or 1
    local cb, ch
    if L.bas and L.haut then
        local mb, mh = m:GetBoneMatrix(L.bas), m:GetBoneMatrix(L.haut)
        if mb and mh then cb, ch = mb:GetTranslation(), mh:GetTranslation() end
    end
    local now = CurTime()
    for _, C in ipairs(L) do
        local ids, P, Po, A = C.ids, C.P, C.Po, C.A
        local n = #ids
        -- pose du modele (la racine reste animee) + un bout prolonge
        local ok = true
        for k = 1, n do
            local mt = m:GetBoneMatrix(ids[k])
            if not mt then ok = false break end
            C.Mx[k] = mt
            A[k] = mt:GetTranslation()
            -- 17/12 : matrice d'os invalide = rien pose a cette image, chaine reprise a zero a la suivante
            if not (A[k]:LengthSqr() < 1e12) then ok, C.pret = false, false break end
        end
        if not ok then continue end
        A[n + 1] = A[n] + (A[n] - A[n - 1])
        -- cible du rappel : la pose du modele, qui balance de cote pour la queue (plus fort vers le bout)
        local T = A
        if C.houle then
            T = C.T or {}
            C.T = T
            local cote = m:GetRight()
            for k = 1, n + 1 do
                T[k] = A[k] + cote * (sin(now * C.freq * 6.283 + C.phase - k * 0.7) * C.houle * (k - 1) / n * echelle)
            end
        end
        -- (re)depart : chaine posee sur le modele (apparition, teleportation)
        -- (bout de chaine : « not (d < borne) » attrape aussi une valeur invalide, qui resterait sinon pour toujours)
        if not C.pret or (P[1] and P[1]:DistToSqr(A[1]) > 300 * 300) or not (P[n + 1]:DistToSqr(A[n + 1]) < 1e8) then
            for k = 1, n + 1 do P[k] = Vector(A[k]) Po[k] = Vector(A[k]) end
            C.pret = true
        end
        if pas then
            P[1]:Set(A[1])
            for k = 2, n + 1 do
                local p, po = P[k], Po[k]
                tmpV:Set(p) tmpV:Sub(po) tmpV:Mul(C.am)
                po:Set(p)
                p:Add(tmpV)
                tmpA:Set(GRAV) tmpA:Mul(C.g * dt * dt * echelle)
                p:Add(tmpA)
                -- rappel doux vers la pose (plus fort pres de la racine)
                tmpD:Set(T[k]) tmpD:Sub(p) tmpD:Mul(C.r * (1.6 - (k - 2) / n))
                p:Add(tmpD)
            end
            for _ = 1, 2 do
                for k = 2, n + 1 do
                    local lg = A[k]:Distance(A[k - 1])
                    tmpD:Set(P[k]) tmpD:Sub(P[k - 1])
                    local l = tmpD:Length()
                    if l > 0.001 then tmpD:Mul(lg / l) end
                    P[k]:Set(P[k - 1]) P[k]:Add(tmpD)
                    if cb and k > 2 then HorsCapsule(P[k], cb, ch, (L.rayon or 9) * echelle) end
                end
            end
        end
        -- les os : chacun pivote (rotation monde, echelle gardee) pour viser le point simule suivant
        for k = 1, n do
            local mt = C.Mx[k]
            local da = (A[k + 1] - A[k]):GetNormalized()
            local ds = (P[k + 1] - P[k]):GetNormalized()
            local c = Clamp(da:Dot(ds), -1, 1)
            local nm = mt
            if c < 0.99999 then
                local axe = da:Cross(ds)
                if axe:LengthSqr() > 1e-8 then
                    axe:Normalize()
                    local R = Angle(0, 0, 0)
                    R:RotateAroundAxis(axe, deg(acos(c)))
                    local rm = Matrix()
                    rm:SetAngles(R)
                    nm = rm * mt
                end
            end
            nm:SetTranslation(P[k])
            m:SetBoneMatrix(ids[k], nm)
        end
    end
end
S.SimulerChaines = Simuler

--- active la criniere et la queue vivantes sur un modele d'Enma (ClientsideModel ou entite), une seule fois
function S.ChainesEnma(m)
    if not IsValid(m) or m.ArkChaines then return end
    m.ArkChaines = PreparerModele(m)
    if not m.ArkChaines then return end
    m:AddCallback("BuildBonePositions", function(ent) Simuler(ent) end)
end

