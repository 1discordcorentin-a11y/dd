-- oink.industries
-- lua source: addons/lbdh_capture/lua/lbdh_capture/sh_formes.lua
--[[ LBDH Capture - formes des zones (partagé).

     Une zone est l'union de ses morceaux, moins ses trous. Morceau ou trou :
       { t = "boite",  x, y, a, b, r, z0, z1 }   rectangle de centre (x, y),
                                                  demi-côtés a × b, tourné de r degrés
       { t = "cercle", x, y, r, z0, z1 }         cylindre de rayon r
       { t = "poly",   p = { x1, y1, x2, y2, ... }, z0, z1 }   3 à 24 angles
     z0 / z1 : plancher et plafond, en unités monde.

     Un joueur compte dans la zone si sa boîte (32 × 32 × 72) touche un
     morceau sans avoir les pieds dans un trou : même règle que les boîtes
     déclencheuses de mg_ctf, qu'on remplace. ]]

LBDH_Capture = LBDH_Capture or {}
local C = LBDH_Capture

local F = C.Formes or {}
C.Formes = F

F.MAX_MORCEAUX = 8
F.MAX_TROUS = 8
F.MAX_ANGLES = 24
F.MARGE_JOUEUR = 16     -- demi-largeur de la boîte d'un joueur
F.HAUTEUR_JOUEUR = 72

local BORNE = 32768
local cos, sin, rad, abs, min, max, sqrt, floor = math.cos, math.sin, math.rad, math.abs, math.min, math.max, math.sqrt, math.floor

local function Nombre(v) return isnumber(v) and v == v and v > -BORNE and v < BORNE end

--[[----------------------------------------------------------------------------
    Géométrie
------------------------------------------------------------------------------]]

-- Coins d'un rectangle tourné, dans l'ordre.
function F.Coins(f)
    local c, s = cos(rad(f.r or 0)), sin(rad(f.r or 0))
    local out = {}
    for _, k in ipairs({ { 1, 1 }, { -1, 1 }, { -1, -1 }, { 1, -1 } }) do
        local lx, ly = k[1] * f.a, k[2] * f.b
        out[#out + 1] = f.x + lx * c - ly * s
        out[#out + 1] = f.y + lx * s + ly * c
    end
    return out
end

-- Contour plat { x1, y1, x2, y2, ... } ; n = nombre de segments d'un cercle.
function F.Contour(f, n)
    if f.t == "boite" then return F.Coins(f) end
    if f.t == "poly" then return f.p end
    local out = {}
    n = n or 48
    for i = 0, n - 1 do
        local a = i / n * 2 * math.pi
        out[#out + 1] = f.x + f.r * cos(a)
        out[#out + 1] = f.y + f.r * sin(a)
    end
    return out
end

function F.Bornes(f)
    if f.t == "cercle" then return f.x - f.r, f.y - f.r, f.x + f.r, f.y + f.r end
    local p = F.Contour(f)
    local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
    for i = 1, #p, 2 do
        x0, x1 = min(x0, p[i]), max(x1, p[i])
        y0, y1 = min(y0, p[i + 1]), max(y1, p[i + 1])
    end
    return x0, y0, x1, y1
end

local function Dist2Segment(px, py, ax, ay, bx, by)
    local dx, dy = bx - ax, by - ay
    local l2 = dx * dx + dy * dy
    local t = l2 > 0 and math.Clamp(((px - ax) * dx + (py - ay) * dy) / l2, 0, 1) or 0
    local qx, qy = ax + t * dx - px, ay + t * dy - py
    return qx * qx + qy * qy
end

local function DansPoly(p, x, y)
    local dans, n = false, #p / 2
    local j = n
    for i = 1, n do
        local xi, yi, xj, yj = p[i * 2 - 1], p[i * 2], p[j * 2 - 1], p[j * 2]
        if (yi > y) ~= (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi) + xi then dans = not dans end
        j = i
    end
    return dans
end

-- Le point (x, y) est-il dans la forme, à `m` unités près ?
function F.Dedans2D(f, x, y, m)
    m = m or 0
    if f.t == "cercle" then
        local dx, dy, r = x - f.x, y - f.y, f.r + m
        return dx * dx + dy * dy <= r * r
    elseif f.t == "boite" then
        local c, s = cos(rad(f.r or 0)), sin(rad(f.r or 0))
        local dx, dy = x - f.x, y - f.y
        return abs(dx * c + dy * s) <= f.a + m and abs(-dx * s + dy * c) <= f.b + m
    elseif f.t == "poly" then
        local p = f.p
        if DansPoly(p, x, y) then return true end
        if m <= 0 then return false end
        local m2, n = m * m, #p / 2
        local j = n
        for i = 1, n do
            if Dist2Segment(x, y, p[j * 2 - 1], p[j * 2], p[i * 2 - 1], p[i * 2]) <= m2 then return true end
            j = i
        end
    end
    return false
end

-- Forme touchée par une boîte de hauteur h posée en (x, y, z) (pieds).
function F.Touche(f, x, y, z, m, h)
    if z + (h or 0) < f.z0 or z > f.z1 then return false end
    return F.Dedans2D(f, x, y, m)
end

--[[ Zone complète : { formes = {...}, trous = {...}, bornes = { x0, y0, z0, x1, y1, z1 } }.
     Les bornes servent au rejet rapide ; F.Preparer les calcule. ]]
function F.Preparer(zone)
    local x0, y0, z0, x1, y1, z1 = math.huge, math.huge, math.huge, -math.huge, -math.huge, -math.huge
    for _, f in ipairs(zone.formes or {}) do
        local a, b, c, d = F.Bornes(f)
        x0, y0, x1, y1 = min(x0, a), min(y0, b), max(x1, c), max(y1, d)
        z0, z1 = min(z0, f.z0), max(z1, f.z1)
    end
    zone.bornes = x0 <= x1 and { x0, y0, z0, x1, y1, z1 } or nil
    return zone.bornes
end

function F.ZoneTouche(zone, x, y, z, m, h)
    local b = zone.bornes
    if not b then return false end
    m, h = m or 0, h or 0
    if x < b[1] - m or x > b[4] + m or y < b[2] - m or y > b[5] + m or z + h < b[3] or z > b[6] then return false end
    local dedans = false
    for _, f in ipairs(zone.formes) do
        if F.Touche(f, x, y, z, m, h) then dedans = true break end
    end
    if not dedans then return false end
    for _, t in ipairs(zone.trous or {}) do
        if F.Touche(t, x, y, z, 0, 0) then return false end
    end
    return true
end

-- Un joueur (position des pieds) dans la zone.
function F.JoueurDans(zone, pos)
    return F.ZoneTouche(zone, pos.x, pos.y, pos.z, F.MARGE_JOUEUR, F.HAUTEUR_JOUEUR)
end

-- Centre des bornes au sol (repli d'une étiquette, d'une copie).
function F.Centre(zone)
    local b = zone.bornes or F.Preparer(zone)
    if not b then return nil end
    return (b[1] + b[4]) / 2, (b[2] + b[5]) / 2, b[3]
end

--[[----------------------------------------------------------------------------
    Copie, déplacement, résumé
------------------------------------------------------------------------------]]

function F.Copier(f)
    local o = {}
    for k, v in pairs(f) do o[k] = v end
    if f.p then o.p = {} for i, v in ipairs(f.p) do o.p[i] = v end end
    return o
end

function F.Deplacer(f, dx, dy, dz)
    local o = F.Copier(f)
    if o.p then
        for i = 1, #o.p, 2 do o.p[i], o.p[i + 1] = o.p[i] + dx, o.p[i + 1] + dy end
    else
        o.x, o.y = o.x + dx, o.y + dy
    end
    o.z0, o.z1 = o.z0 + dz, o.z1 + dz
    return o
end

local NOMS = { boite = "Rectangle", cercle = "Cercle", poly = "Polygone" }
F.NOMS = NOMS

function F.Resume(zone)
    local formes = zone.formes or {}
    if #formes == 0 then return "Aucune zone" end
    local u = (C.Config and C.Config.HUD and C.Config.HUD.UnitesParMetre) or 52.49
    local function M(v) return math.Round(v / u) end
    local f = formes[1]
    local txt
    if #formes > 1 then
        txt = #formes .. " morceaux"
    elseif f.t == "boite" then
        txt = ((f.r or 0) % 90 ~= 0 and "Rectangle tourné" or "Rectangle") .. " · " .. M(f.a * 2) .. " × " .. M(f.b * 2) .. " m"
    elseif f.t == "cercle" then
        txt = "Cercle · " .. M(f.r) .. " m de rayon"
    else
        txt = "Polygone · " .. (#f.p / 2) .. " angles"
    end
    local b = zone.bornes or F.Preparer(zone)
    if b then txt = txt .. " · " .. M(b[6] - b[3]) .. " m de haut" end
    local n = #(zone.trous or {})
    if n > 0 then txt = txt .. " · " .. n .. (n > 1 and " trous" or " trou") end
    return txt
end

--[[----------------------------------------------------------------------------
    Validation (tout ce qui vient d'un client passe par là)
------------------------------------------------------------------------------]]

function F.Valider(f)
    if not istable(f) then return nil end
    if not (Nombre(f.z0) and Nombre(f.z1)) then return nil end
    local z0, z1 = min(f.z0, f.z1), max(f.z0, f.z1)
    if z1 - z0 < 16 or z1 - z0 > 16384 then return nil end
    if f.t == "boite" then
        if not (Nombre(f.x) and Nombre(f.y) and Nombre(f.a) and Nombre(f.b)) then return nil end
        if f.a < 8 or f.b < 8 or f.a > 16384 or f.b > 16384 then return nil end
        local r = Nombre(f.r) and f.r % 360 or 0
        return { t = "boite", x = f.x, y = f.y, a = f.a, b = f.b, r = r, z0 = z0, z1 = z1 }
    elseif f.t == "cercle" then
        if not (Nombre(f.x) and Nombre(f.y) and Nombre(f.r)) or f.r < 8 or f.r > 16384 then return nil end
        return { t = "cercle", x = f.x, y = f.y, r = f.r, z0 = z0, z1 = z1 }
    elseif f.t == "poly" then
        local p = f.p
        if not istable(p) or #p % 2 ~= 0 or #p < 6 or #p > F.MAX_ANGLES * 2 then return nil end
        local q = {}
        for i = 1, #p do
            if not Nombre(p[i]) then return nil end
            q[i] = p[i]
        end
        -- Aire minimale : un polygone plat ne contient personne.
        local aire, n = 0, #q / 2
        local j = n
        for i = 1, n do
            aire = aire + (q[j * 2 - 1] * q[i * 2] - q[i * 2 - 1] * q[j * 2])
            j = i
        end
        if abs(aire) / 2 < 256 then return nil end
        return { t = "poly", p = q, z0 = z0, z1 = z1 }
    end
    return nil
end

function F.ValiderListe(liste, maxi)
    local out = {}
    if not istable(liste) then return out end
    for _, f in ipairs(liste) do
        local v = F.Valider(f)
        if v then out[#out + 1] = v end
        if #out >= maxi then break end
    end
    return out
end

-- Boîte de mg_ctf (deux coins quelconques) en morceau « boite ».
function F.DepuisBoite(a, b)
    local x0, x1 = min(a.x, b.x), max(a.x, b.x)
    local y0, y1 = min(a.y, b.y), max(a.y, b.y)
    return { t = "boite", x = (x0 + x1) / 2, y = (y0 + y1) / 2, a = max(8, (x1 - x0) / 2), b = max(8, (y1 - y0) / 2), r = 0,
             z0 = min(a.z, b.z), z1 = max(a.z, b.z) }
end

--[[----------------------------------------------------------------------------
    Réseau : entiers arrondis à l'unité, angle au dixième de degré
------------------------------------------------------------------------------]]

local TYPES = { boite = 1, cercle = 2, poly = 3 }
local TYPES_INV = { "boite", "cercle", "poly" }

local function EcrireCoord(v) net.WriteInt(math.Clamp(math.Round(v), -BORNE + 1, BORNE - 1), 17) end
local function LireCoord() return net.ReadInt(17) end

function F.Ecrire(liste)
    liste = liste or {}
    net.WriteUInt(math.min(#liste, 15), 4)
    for i = 1, math.min(#liste, 15) do
        local f = liste[i]
        net.WriteUInt(TYPES[f.t] or 1, 2)
        EcrireCoord(f.z0) EcrireCoord(f.z1)
        if f.t == "poly" then
            local n = math.min(#f.p / 2, F.MAX_ANGLES)
            net.WriteUInt(n, 5)
            for k = 1, n * 2 do EcrireCoord(f.p[k]) end
        else
            EcrireCoord(f.x) EcrireCoord(f.y)
            if f.t == "cercle" then
                net.WriteUInt(math.Clamp(math.Round(f.r), 0, 65535), 16)
            else
                net.WriteUInt(math.Clamp(math.Round(f.a), 0, 65535), 16)
                net.WriteUInt(math.Clamp(math.Round(f.b), 0, 65535), 16)
                net.WriteUInt(math.Round((f.r or 0) % 360 * 10) % 3600, 12)
            end
        end
    end
end

function F.Lire()
    local out = {}
    for _ = 1, net.ReadUInt(4) do
        local t = TYPES_INV[net.ReadUInt(2)] or "boite"
        local f = { t = t, z0 = LireCoord(), z1 = LireCoord() }
        if t == "poly" then
            f.p = {}
            for k = 1, net.ReadUInt(5) * 2 do f.p[k] = LireCoord() end
        else
            f.x, f.y = LireCoord(), LireCoord()
            if t == "cercle" then
                f.r = net.ReadUInt(16)
            else
                f.a, f.b = net.ReadUInt(16), net.ReadUInt(16)
                f.r = net.ReadUInt(12) / 10
            end
        end
        out[#out + 1] = f
    end
    return out
end

