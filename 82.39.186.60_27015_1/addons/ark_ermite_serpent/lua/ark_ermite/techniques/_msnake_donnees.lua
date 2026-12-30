-- oink.industries
-- lua source: addons/ark_ermite_serpent/lua/ark_ermite/techniques/_msnake_donnees.lua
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

local E = ARK_ERMITE
if SERVER then return end
local data
local RESIDU_MAX, RESIDU_K = 12, 0.3
local function Redresser(t, os_)
    local J = {}
    for j, n in ipairs(os_) do if string.find(n, "^R_joint") then J[#J + 1] = j end end
    local U = Vector()
    for _, j in ipairs(J) do U:Add(t[j][2]:Up()) end
    U:Normalize()
    local cible = Vector(0, -1, 0)
    local axe = U:Cross(cible)
    local sn = axe:Length()
    local deg = math.deg(math.atan2(sn, U:Dot(cible)))
    local function Tourner(v)
        if sn < 1e-6 then return Vector(v) end
        local a = Vector(v)

        local k = axe / sn
        local c, s = math.cos(math.rad(deg)), math.sin(math.rad(deg))
        return a * c + k:Cross(a) * s + k * (k:Dot(a) * (1 - c))
    end
    local out = {}
    for j, b in ipairs(t) do
        local ang = Angle(b[2])
        if sn > 1e-6 and j > 1 then ang:RotateAroundAxis(axe / sn, deg) end
        out[j] = { Tourner(b[1]), ang, b[3] }
    end

    local pts = { { 0, 0, 0 } }
    for _, j in ipairs(J) do local p = out[j][1] pts[#pts + 1] = { -p.y, p.x, p.z } end
    table.sort(pts, function(a, b) return a[1] < b[1] end)
    local function C(y)
        if y <= pts[1][1] then return pts[1][2], pts[1][3] end
        for i = 2, #pts do
            if y <= pts[i][1] then
                local a, b = pts[i - 1], pts[i]
                local k = (y - a[1]) / math.max(b[1] - a[1], 1e-3)
                return a[2] + (b[2] - a[2]) * k, a[3] + (b[3] - a[3]) * k
            end
        end
        return pts[#pts][2], pts[#pts][3]
    end
    local function Amortir(r)
        local a = math.abs(r)
        if a <= RESIDU_MAX then return r end
        return (r > 0 and 1 or -1) * (RESIDU_MAX + (a - RESIDU_MAX) * RESIDU_K)
    end
    for j = 2, #out do
        local p = out[j][1]
        local cx, cz = C(-p.y)
        out[j][1] = Vector(Amortir(p.x - cx), p.y, Amortir(p.z - cz))
    end
    return out
end
local function Donnees()
    if data then return data end
    local d = E.MULTIPLESNAKE and E.MULTIPLESNAKE.serpents
    if not d then return nil end
    data = { os = d.os, ips = d.ips, vitesse = d.vitesse, img = {}, droit = {} }
    for i, ligne in ipairs(d.images) do
        if ligne == "" then data.img[i] = false data.droit[i] = false
        else
            local t = {}
            for bloc in string.gmatch(ligne, "[^;]+") do
                local n = {}
                for v in string.gmatch(bloc, "%S+") do n[#n + 1] = tonumber(v) end
                t[#t + 1] = { Vector(n[1], n[2], n[3]), Angle(n[4], n[5], n[6]), n[7] }
            end
            data.img[i] = t
            data.droit[i] = Redresser(t, d.os)
        end
    end
    data.tetes = {}
    for j, n in ipairs(data.os) do if string.find(n, "^R_bone") then data.tetes[#data.tetes + 1] = j end end

    data.pointe = {}
    for i, t in ipairs(data.droit) do
        local m = 0
        if t then for _, b in ipairs(t) do if -b[1].y > m then m = -b[1].y end end end
        data.pointe[i] = m
    end
    return data
end
E._MSnake = E._MSnake or {}
E._MSnake.Donnees = E._MSnake.Donnees or Donnees

