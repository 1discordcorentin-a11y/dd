-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_zone_papillon.lua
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

-- ZONE PAPILLON : le rendu (client). Logique : autorun/sub_zone_papillon.lua.
--
-- COUT. Aucun papillon n'est une entite, une table ni une particule : ils sont cuits par VOLS (9 a 28 papillons) dans des
-- maillages construits une fois, a raison de quelques-uns par image. Chaque vol existe en BATT positions d'ailes ; en
-- changer fait battre toutes les ailes. Par image, le Lua ne calcule qu'UNE matrice par vol.
-- Le nombre de vols est plafonne pour l'ecran entier (Z.Part) : plus il y a de jardins, moins chacun en montre.
-- Le Grand Papillon n'ajoute rien : ce sont les vols de la nuee qui viennent se ranger dans ses ailes.
-- Herbe et fleurs : la brique du sol fleuri du clan Suiko (cl_fleurs.lua), avec nos textures.

local Z = ARK_ZPAPILLON
local sin, cos, sqrt, floor, min, max, rad, pi = math.sin, math.cos, math.sqrt, math.floor, math.min, math.max, math.rad, math.pi
local TAU = pi * 2

local BATT = 8            -- positions d'ailes d'un vol
local CADENCE = 4.1       -- battements d'ailes par seconde
local AILE = 340          -- longueur d'une aile du Grand Papillon (u) : 17 m d'envergure
local LOTS = 16           -- vols dans une aile
local PAR_AILE = 330      -- papillons dans une aile
Z.VOLS = LOTS * 2 + 1     -- les deux ailes et le corps
Z.BOUFFEES = 12           -- vols libres, en plus
local NAPPES = 3          -- nappes de papillons au ras des fleurs
Z.NAPPES = NAPPES

-- ── Geometrie (Lua pur : les essais hors jeu lisent ces memes sommets) ──────────────────────────────────────────────

local function Graine(s)
    s = s % 2147483647
    if s <= 0 then s = s + 2147483646 end
    return function(a, b)
        s = (s * 16807) % 2147483647
        local k = s / 2147483647
        if a then return a + (b - a) * k end
        return k
    end
end

local function Doux(k) if k <= 0 then return 0 elseif k >= 1 then return 1 end return k * k * (3 - 2 * k) end
--- sort de terre avec un leger elan
local function Elan(k) if k <= 0 then return 0 elseif k >= 1 then return 1 end local q = k - 1 return 1 + 2.2 * q * q * q + 1.2 * q * q end
Z.Doux, Z.Elan = Doux, Elan

--- Ajoute un papillon a `t` (12 sommets de 8 nombres : x, y, z, u, v, r, g, b).
--- p = { x, y, z, cap, tangage, roulis, taille d'une aile, case de la planche, phase, ampleur, clarte }
local function Papillon(t, p, batt)
    local ph = (batt / BATT + p[9]) * TAU
    local th = rad(16) + p[10] * sin(ph)                      -- angle des ailes au-dessus de l'horizontale
    local ca, sa, ct, st, cr, sr = cos(p[4]), sin(p[4]), cos(p[5]), sin(p[5]), cos(p[6]), sin(p[6])
    -- avant, cote, dessus
    local fx, fy, fz = ca * ct, sa * ct, st
    local cx, cy, cz = -sa * cr + ca * st * sr, ca * cr + sa * st * sr, -ct * sr
    local hx, hy, hz = fy * cz - fz * cy, fz * cx - fx * cz, fx * cy - fy * cx
    local T, c = p[7], p[8]
    -- le corps monte quand les ailes s'abaissent
    local b = -T * 0.16 * sin(ph)
    local ox, oy, oz = p[1] + hx * b, p[2] + hy * b, p[3] + hz * b
    local u0, v0 = (c % 2) * 0.5, floor(c / 2) * 0.5
    local ua, ub, va, vb = u0 + 0.002, u0 + 0.496, v0 + 0.004, v0 + 0.496
    local ce, se, d = cos(th) * T, sin(th) * T, T * 0.5
    local l = p[11]
    for cote = -1, 1, 2 do
        local wx, wy, wz = cx * ce * cote + hx * se, cy * ce * cote + hy * se, cz * ce * cote + hz * se
        -- l'aile levee prend plus de lumiere que l'aile baissee
        local q = min(255, 255 * l * (0.86 + 0.14 * sin(th) * 1.4))
        local x1, y1, z1 = ox + fx * d, oy + fy * d, oz + fz * d
        local x4, y4, z4 = ox - fx * d, oy - fy * d, oz - fz * d
        local x2, y2, z2 = x1 + wx, y1 + wy, z1 + wz
        local x3, y3, z3 = x4 + wx, y4 + wy, z4 + wz
        local n = #t
        t[n + 1], t[n + 2], t[n + 3], t[n + 4], t[n + 5], t[n + 6], t[n + 7], t[n + 8] = x1, y1, z1, ua, va, q, q, q
        t[n + 9], t[n + 10], t[n + 11], t[n + 12], t[n + 13], t[n + 14], t[n + 15], t[n + 16] = x2, y2, z2, ub, va, q, q, q
        t[n + 17], t[n + 18], t[n + 19], t[n + 20], t[n + 21], t[n + 22], t[n + 23], t[n + 24] = x3, y3, z3, ub, vb, q, q, q
        t[n + 25], t[n + 26], t[n + 27], t[n + 28], t[n + 29], t[n + 30], t[n + 31], t[n + 32] = x1, y1, z1, ua, va, q, q, q
        t[n + 33], t[n + 34], t[n + 35], t[n + 36], t[n + 37], t[n + 38], t[n + 39], t[n + 40] = x3, y3, z3, ub, vb, q, q, q
        t[n + 41], t[n + 42], t[n + 43], t[n + 44], t[n + 45], t[n + 46], t[n + 47], t[n + 48] = x4, y4, z4, ua, vb, q, q, q
    end
end

-- briques communes avec la nuee (cl_nuee_papillon.lua)
Z.Graine, Z.Papillon, Z.BATT, Z.LOTS = Graine, Papillon, BATT, LOTS

-- contour de l'aile (celui de notre texture) : x du corps vers la pointe, y vers la queue
local HAUT = { .035, .47, .12, .33, .34, .13, .62, .035, .86, .04, .955, .10, .93, .22, .865, .33, .80, .43, .68, .50, .45, .535, .18, .535, .04, .52 }
local BAS = { .035, .49, .20, .47, .45, .49, .62, .55, .70, .64, .69, .74, .62, .80, .575, .86, .56, .95, .515, .975, .485, .90, .42, .855, .30, .80, .17, .68, .07, .57 }

--- (x, y) dans le contour ? et distance au bord
local function Bord(c, x, y)
    local dans, d2, n = false, 9, #c
    local xa, ya = c[n - 1], c[n]
    for i = 1, n, 2 do
        local xb, yb = c[i], c[i + 1]
        if (yb > y) ~= (ya > y) and x < (xa - xb) * (y - yb) / (ya - yb) + xb then dans = not dans end
        local ex, ey = xb - xa, yb - ya
        local k = min(1, max(0, ((x - xa) * ex + (y - ya) * ey) / (ex * ex + ey * ey)))
        local qx, qy = xa + ex * k - x, ya + ey * k - y
        d2 = min(d2, qx * qx + qy * qy)
        xa, ya = xb, yb
    end
    return dans, sqrt(d2)
end

--- Les papillons d'une aile du Grand Papillon, ranges en LOTS vols : { a, b (centre dans l'aile, u), angle, pap = {...} }.
--- Dans l'aile : a du corps vers la pointe, b vers la tete.
function Z.Aile()
    local rnd, pts = Graine(1226), {}
    -- tirage espace : de huit candidats, on garde le plus loin des papillons deja poses
    while #pts < PAR_AILE do
        local mx, my, md, mb = nil, nil, -1, nil
        for _ = 1, 8 do
            local x, y = rnd(0.03, 0.96), rnd(0.03, 0.98)
            local h, dh = Bord(HAUT, x, y)
            local b, db = Bord(BAS, x, y)
            if h or b then
                local d = 9
                for i = max(1, #pts - 400), #pts do
                    local q = pts[i]
                    local ex, ey = q[1] - x, q[2] - y
                    d = min(d, ex * ex + ey * ey)
                end
                if d > md then mx, my, md, mb = x, y, d, (h and b) and max(dh, db) or h and dh or db end
            end
        end
        if mx then pts[#pts + 1] = { mx, my, mb } end
    end
    -- LOTS groupes voisins
    local g = {}
    for i = 1, LOTS do local q = pts[floor((i - 0.5) * PAR_AILE / LOTS) + 1] g[i] = { q[1], q[2] } end
    for _ = 1, 8 do
        local s = {}
        for i = 1, LOTS do s[i] = { 0, 0, 0 } end
        for _, q in ipairs(pts) do
            local k, d = 1, 9
            for i = 1, LOTS do
                local ex, ey = g[i][1] - q[1], g[i][2] - q[2]
                if ex * ex + ey * ey < d then k, d = i, ex * ex + ey * ey end
            end
            q.lot = k
            s[k][1], s[k][2], s[k][3] = s[k][1] + q[1], s[k][2] + q[2], s[k][3] + 1
        end
        for i = 1, LOTS do if s[i][3] > 0 then g[i][1], g[i][2] = s[i][1] / s[i][3], s[i][2] / s[i][3] end end
    end
    local lots = {}
    for i = 1, LOTS do
        local a, b = g[i][1] * AILE, (0.5 - g[i][2]) * AILE
        lots[i] = { a = a, b = b, angle = math.atan2(b, a), pap = {} }
    end
    for _, q in ipairs(pts) do
        local L = lots[q.lot]
        local a, b = q[1] * AILE - L.a, (0.5 - q[2]) * AILE - L.b
        local c, s = cos(-L.angle), sin(-L.angle)
        local ray = sqrt((q[1] * q[1]) + (q[2] - 0.49) * (q[2] - 0.49))
        -- coeur rose, milieu violet, pointes lavande, lisere prune
        local case
        if q[3] < 0.030 then case = 3
        elseif ray < 0.26 then case = 2
        elseif ray > 0.62 then case = rnd() < 0.75 and 1 or 0
        else case = rnd() < 0.8 and 0 or 1 end
        L.pap[#L.pap + 1] = { a * c - b * s, a * s + b * c, rnd(-9, 9), rnd(-0.6, 0.6), rnd(-0.18, 0.18), rnd(-0.18, 0.18),
            rnd(15, 20), case, rnd(), rad(rnd(20, 36)), rnd(0.92, 1) }
    end
    return lots
end

--- Le corps du Grand Papillon : un fuseau de papillons prune, tete vers +x.
function Z.Corps()
    local rnd, l = Graine(77), {}
    for i = 1, 28 do
        local k = (i - 0.5) / 28
        local r = 13 * sin(min(1, k * 1.15 + 0.08) * pi) + 2
        local a = i * 2.39996
        l[i] = { (k - 0.45) * 190, cos(a) * r, sin(a) * r, rnd(-0.3, 0.3), 0, rnd(-0.5, 0.5), rnd(13, 17), 3, rnd(), rad(rnd(20, 36)), rnd(0.85, 1) }
    end
    return l
end

--- Une bouffee : papillons libres dans un ruban allonge, tous a peu pres vers +x.
function Z.Bouffee(graine)
    local rnd, l = Graine(graine * 911 + 5), {}
    for i = 1, 24 do
        local c = rnd()
        l[i] = { rnd(-120, 120), rnd(-62, 62), rnd(-52, 52), rnd(-0.8, 0.8), rnd(-0.3, 0.45), rnd(-0.6, 0.6), rnd(7, 12.5),
            c < 0.5 and 0 or c < 0.75 and 1 or c < 0.93 and 2 or 3, rnd(), rad(rnd(38, 62)), rnd(0.88, 1) }
    end
    return l
end

--- Les papillons qui accompagnent un corps : ils tournent autour de lui. `venin` : prune, plus bas, plus serres.
function Z.Ronde(venin)
    local rnd, l = Graine(venin and 303 or 404), {}
    for i = 1, 9 do
        local a = i / 9 * TAU + rnd(-0.25, 0.25)
        local r = venin and rnd(20, 32) or rnd(26, 42)
        l[i] = { cos(a) * r, sin(a) * r, venin and rnd(12, 62) or rnd(20, 84), a + pi / 2 + rnd(-0.3, 0.3), rnd(-0.1, 0.4), rnd(-0.4, 0.4),
            rnd(5, 7.5), venin and 3 or (i % 3 == 0 and 2 or i % 3 == 1 and 0 or 1), rnd(), rad(rnd(40, 62)), rnd(0.9, 1) }
    end
    return l
end

--- Les papillons du sol : 45 par nappe, qui volettent d'une fleur a l'autre sur tout le jardin.
function Z.Nappe(graine, rayon)
    local rnd, l = Graine(graine * 577 + 31), {}
    for i = 1, 45 do
        local a, r, c = rnd(0, TAU), sqrt(rnd(0.03, 0.92)) * rayon, rnd()
        l[i] = { cos(a) * r, sin(a) * r, rnd(16, 105), rnd(0, TAU), rnd(-0.2, 0.5), rnd(-0.5, 0.5), rnd(6, 10.5),
            c < 0.4 and 0 or c < 0.7 and 1 or 2, rnd(), rad(rnd(38, 62)), rnd(0.92, 1) }
    end
    return l
end

--- Petales de cerisier en suspension : une colonne de hauteur H qui defile vers le bas sans raccord visible.
local PETALES_H = 420
function Z.Petales(rayon)
    local rnd, t = Graine(2612), {}
    for _ = 1, 90 do
        local a, r = rnd(0, TAU), sqrt(rnd()) * rayon
        local x, y, z = cos(a) * r, sin(a) * r, rnd(0, PETALES_H)
        local th, ph, s = rnd(0, TAU), rnd(-0.9, 0.9), rnd(2.2, 3.8)
        local ax, ay, az = cos(th) * cos(ph) * s, sin(th) * cos(ph) * s, sin(ph) * s
        local bx, by, bz = -sin(th) * s * 0.6, cos(th) * s * 0.6, rnd(-0.4, 0.4) * s
        -- un losange pris dans le plein de l'aile rose : aucune texture de plus
        local q = 255 * rnd(0.9, 1)
        local function P(sx, sy, u, v)
            local n = #t
            t[n + 1], t[n + 2], t[n + 3], t[n + 4], t[n + 5] = x + ax * sx + bx * sy, y + ay * sx + by * sy, z + az * sx + bz * sy, u, v
            t[n + 6], t[n + 7], t[n + 8] = q, q, q
        end
        P(1, 0, .33, .62) P(0, 1, .30, .64) P(-1, 0, .27, .62)
        P(1, 0, .33, .62) P(-1, 0, .27, .62) P(0, -1, .30, .60)
    end
    return t
end

--- Une ronce : un tube a quatre faces qui suit `ligne` (points { x, y, z }), avec ses epines et ses feuilles.
--- Couleur calculee, aucune texture.
local BOIS = { { 74, 58, 48 }, { 86, 60, 58 }, { 66, 72, 46 } }
local EPINE, FEUILLE = { 176, 132, 140 }, { 74, 112, 50 }
local function Tige(t, ligne, r0, r1, rnd, feuilles)
    local n, avant = #ligne, nil
    local bois = BOIS[floor(rnd(1, 3.999))]
    local function V(x, y, z, l, c)
        local k = #t
        t[k + 1], t[k + 2], t[k + 3], t[k + 4], t[k + 5] = x, y, z, 0, 0
        t[k + 6], t[k + 7], t[k + 8] = min(255, c[1] * l), min(255, c[2] * l), min(255, c[3] * l)
    end
    for i = 1, n do
        local p, q, o = ligne[max(1, i - 1)], ligne[min(n, i + 1)], ligne[i]
        local dx, dy, dz = q[1] - p[1], q[2] - p[2], q[3] - p[3]
        local l = sqrt(dx * dx + dy * dy + dz * dz) + 1e-6
        dx, dy, dz = dx / l, dy / l, dz / l
        -- deux axes en travers de la tige
        local ux, uy, uz = -dy, dx, 0
        local m = sqrt(ux * ux + uy * uy)
        if m < 0.05 then ux, uy, uz = 1, 0, 0 else ux, uy = ux / m, uy / m end
        local vx, vy, vz = dy * uz - dz * uy, dz * ux - dx * uz, dx * uy - dy * ux
        -- noueuse : l'epaisseur varie d'un point a l'autre
        local r = (r0 + (r1 - r0) * (i - 1) / (n - 1)) * rnd(0.82, 1.2)
        local tour = {}
        for j = 0, 3 do
            local a = j / 4 * TAU + i * 0.35
            local ex, ey, ez = ux * cos(a) + vx * sin(a), uy * cos(a) + vy * sin(a), uz * cos(a) + vz * sin(a)
            tour[j] = { o[1] + ex * r, o[2] + ey * r, o[3] + ez * r, 0.66 + 0.5 * ez + 0.14 * ey }
        end
        if avant then
            for j = 0, 3 do
                local a, b, c, d = avant[j], avant[(j + 1) % 4], tour[(j + 1) % 4], tour[j]
                V(a[1], a[2], a[3], a[4], bois) V(b[1], b[2], b[3], b[4], bois) V(c[1], c[2], c[3], c[4], bois)
                V(a[1], a[2], a[3], a[4], bois) V(c[1], c[2], c[3], c[4], bois) V(d[1], d[2], d[3], d[4], bois)
            end
        end
        avant = tour
        if i > 1 and i < n then
            local a = rnd(0, TAU)
            for e = 1, 2 do
                a = a + rnd(1.8, 3.6)
                local h, w, g = r + rnd(3.2, 5.6) * (r0 / 2.4) ^ 0.5, r * 0.55, rnd(-1.5, 1.5)
                local ex, ey, ez = ux * cos(a) + vx * sin(a), uy * cos(a) + vy * sin(a), uz * cos(a) + vz * sin(a)
                V(o[1] + dx * w, o[2] + dy * w, o[3] + dz * w, 0.7, bois)
                V(o[1] + ex * h + dx * g, o[2] + ey * h + dy * g, o[3] + ez * h + dz * g, 1.1, EPINE)
                V(o[1] - dx * w, o[2] - dy * w, o[3] - dz * w, 0.7, bois)
            end
            if feuilles and rnd() < 0.55 then
                -- une feuille : un losange pointu, plus clair au bout
                local b, L = rnd(0, TAU), rnd(5, 9)
                local ex, ey, ez = cos(b) * 0.85, sin(b) * 0.85, 0.5
                local sx, sy = -sin(b) * L * 0.32, cos(b) * L * 0.32
                local mx, my, mz = o[1] + ex * L * 0.5, o[2] + ey * L * 0.5, o[3] + ez * L * 0.5
                local fx, fy, fz = o[1] + ex * L, o[2] + ey * L, o[3] + ez * L * 0.7
                V(o[1], o[2], o[3], 0.75, FEUILLE) V(mx + sx, my + sy, mz, 1, FEUILLE) V(fx, fy, fz, 1.3, FEUILLE)
                V(o[1], o[2], o[3], 0.75, FEUILLE) V(fx, fy, fz, 1.3, FEUILLE) V(mx - sx, my - sy, mz, 0.9, FEUILLE)
            end
        end
    end
end

local ARCS = 9            -- troncons de ronces sur la bordure
--- Un troncon de bordure, dans son repere : x le long du cercle, y vers l'exterieur, z en haut.
function Z.Ronces(graine, rayon)
    local rnd, t = Graine(graine * 331 + 17), {}
    local long = TAU * rayon / ARCS * 1.12
    for k = 1, 6 do
        local ligne, n = {}, 17
        local ph, h, dec, y0 = rnd(0, TAU), k <= 2 and rnd(34, 48) or rnd(12, 28), rnd(-0.14, 0.14) * long, rnd(-20, 20)
        local tours, L = rnd(1.3, 2.6), long * rnd(0.7, 1)
        for i = 0, n do
            local s = i / n
            local x = (s - 0.5) * L + dec + rnd(-4, 4)
            -- (le troncon suit la courbe du cercle)
            local y = -(x * x) / (2 * rayon) + y0 + 17 * sin(s * TAU * tours + ph) + rnd(-3, 3)
            ligne[i + 1] = { x, y, h * max(-0.15, sin(s * TAU * tours * 0.8 + ph * 1.7)) * (0.5 + 0.5 * sin(s * pi)) + 3 + rnd(-1.5, 1.5) }
        end
        Tige(t, ligne, k <= 2 and rnd(2.6, 3.3) or rnd(1.5, 2.2), rnd(0.6, 1.0), rnd, true)
    end
    return t
end

--- Les ronces qui agrippent les jambes d'un ennemi : quatre tiges sortent du sol et grimpent, chacune a sa facon.
function Z.Entrave()
    local rnd, t = Graine(515), {}
    for k = 1, 4 do
        local ligne, a0, sens, tour, haut = {}, k * TAU / 4 + rnd(-0.4, 0.4), k % 2 == 0 and -1 or 1, rnd(0.55, 1.05), rnd(24, 44)
        for i = 0, 15 do
            local s = i / 15
            local a = a0 + sens * TAU * tour * s ^ 1.4
            local r = 34 * (1 - s) ^ 1.8 + 11.5 - 1.5 * s + rnd(-1.3, 1.3)
            ligne[i + 1] = { cos(a) * r, sin(a) * r, -3 + 7 * sin(min(1, s * 3) * pi) * (1 - s) + haut * s ^ 1.7 + rnd(-0.8, 0.8) }
        end
        Tige(t, ligne, 1.7, 0.45, rnd, true)
    end
    return t
end

-- ── Le vol : ou est chaque vol a l'heure t (Lua pur, rien n'est garde d'une image a l'autre) ─────────────────────────

--- Le ruban : position de la bouffee `i` sur `n`, relative au centre du jardin.
local function Ruban(i, u, R)
    local r = i % 3
    local sens = r == 1 and -1 or 1
    local v = u - floor(i / 3) * 0.24 + r * 2.0944
    local ray = R * (0.52 + 0.30 * sin(v * 0.61 + r * 2.1))
    local a = v * sens + r * 2.0944
    return cos(a) * ray, sin(a) * ray, 130 + r * 82 + 48 * sin(v * 0.83 + r * 1.3)
end

local GRAND_T, GRAND_FORME, GRAND_BAT, GRAND_ROMPT = 0.1, 1.5, 1.2, 1.3
--- Heures du Grand Papillon, depuis le debut du jardin : il se forme, il est entier, il se defait, c'est fini.
function Z.HeuresGrand()
    local a = Z.T_ANNONCE + Z.T_MONTEE + GRAND_T
    local b = a + GRAND_FORME
    local c = b + GRAND_BAT * 2.5
    return a, b, c, c + GRAND_ROMPT
end
local G_A, G_B, G_C, G_D

--- Place du vol `i` (1 a VOLS : ailes puis corps ; au-dela : bouffees libres) a `t` secondes du debut.
--- Z.P recoit : position (1-3), avant (4-6), dessus (7-9), echelle (10), miroir (11).
--- e = { R, alt (hauteur du Grand Papillon, nil : pas la place), cy, sy (cap), fin (duree totale avant la retombee) }
Z.P = {}
local P = Z.P
function Z.Placer(e, lots, i, t)
    if not G_A then G_A, G_B, G_C, G_D = Z.HeuresGrand() end
    local R, n = e.R, Z.VOLS + Z.BOUFFEES
    -- chacun son tour : le premier sort des mains a l'annonce, le dernier pendant la montee
    local ne = (t - 0.10 - (i * 7 % n) / n * 1.7) / 1.5
    if ne <= 0 then P[10] = 0 return end
    local sort = Doux(ne)
    local u = t * 0.62
    local x, y, z = Ruban(i, u, R)
    local x2, y2, z2 = Ruban(i, u + 0.03, R)
    local fx, fy, fz = x2 - x, y2 - y, z2 - z
    local l = sqrt(fx * fx + fy * fy + fz * fz) + 1e-6
    fx, fy, fz = fx / l, fy / l, fz / l
    local rl = 0.5 * sin(t * 1.1 + i * 1.9)
    local hx, hy, hz = -fy * rl, fx * rl, 1
    -- la montee : la nuee s'ouvre en spirale depuis les mains
    x, y, z = x * sort, y * sort, 48 + (z - 48) * sort
    local ech = 0.25 + 0.75 * sort
    local miroir = 1
    if e.alt and i <= Z.VOLS and t > G_A and t < G_D then
        local dec = (i * 5 % Z.VOLS) / Z.VOLS * 0.45
        local g = Doux((t - G_A - dec) / (GRAND_FORME - 0.45)) * (1 - Doux((t - G_C - dec) / (GRAND_ROMPT - 0.45)))
        if g > 0 then
            -- le grand corps : dresse a 62 degres : il se lit de face comme de dos, dans l'axe du regard de la lanceuse
            local cy, sy = e.cy, e.sy
            local bx, by, bz = cy * 0.469, sy * 0.469, 0.883
            local nx, ny, nz = -cy * 0.883, -sy * 0.883, 0.469
            local wx, wy = sy, -cy
            local bat = cos((t - G_B) / GRAND_BAT * TAU)
            local k = e.taille or 1
            local ox, oy, oz = 0, 0, e.alt - 26 * bat * k
            local gx, gy, gz, ax, ay, az, dx, dy, dz
            if i == Z.VOLS then
                gx, gy, gz, ax, ay, az, dx, dy, dz = ox, oy, oz, bx, by, bz, nx, ny, nz
            else
                local cote = i <= LOTS and 1 or -1
                local L = lots[cote == 1 and i or i - LOTS]
                local phi = rad(6) + rad(29) * bat
                local c, s = cos(phi), sin(phi)
                local vx, vy, vz = wx * cote * c + nx * s, wy * cote * c + ny * s, nz * s
                dx, dy, dz = nx * c - wx * cote * s, ny * c - wy * cote * s, nz * c
                gx, gy, gz = ox + (vx * L.a + bx * L.b) * k, oy + (vy * L.a + by * L.b) * k, oz + (vz * L.a + bz * L.b) * k
                local ca, sa = cos(L.angle), sin(L.angle)
                ax, ay, az = vx * ca + bx * sa, vy * ca + by * sa, vz * ca + bz * sa
                miroir = -cote
            end
            x, y, z = x + (gx - x) * g, y + (gy - y) * g, z + (gz - z) * g
            fx, fy, fz = fx + (ax - fx) * g, fy + (ay - fy) * g, fz + (az - fz) * g
            hx, hy, hz = hx + (dx - hx) * g, hy + (dy - hy) * g, hz + (dz - hz) * g
            ech = ech + (k - ech) * g
        end
    end
    -- la retombee : la nuee repart vers le ciel, vol apres vol
    local f = (t - e.fin - (i * 11 % n) / n * 0.8) / 1.7
    if f > 0 then
        if f >= 1 then P[10] = 0 return end
        z = z + 420 * f * f
        ech = ech * (1 - f * f)
    end
    P[1], P[2], P[3], P[4], P[5], P[6], P[7], P[8], P[9], P[10], P[11] = x, y, z, fx, fy, fz, hx, hy, hz, ech, miroir
end

--- Part de la nuee pour le jardin de rang `rang` (1 = le plus proche), a la distance de niveau `niv` (3 pres, 2, 1, 0) :
--- rend un vol sur combien (1 = tous) et le nombre de bouffees libres. `petit` : mode ULTRA.
function Z.Part(rang, niv, petit)
    if niv <= 0 then return 0, 0 end
    local pas = niv == 3 and 1 or niv == 2 and 2 or 4
    if petit then pas = pas * 2 end
    if rang == 2 then pas = pas * 2 elseif rang > 2 then pas = pas * 4 end
    return pas, (niv == 3 and rang == 1 and not petit) and Z.BOUFFEES or 0
end

if not CLIENT then return end

-- ── Client ─────────────────────────────────────────────────────────────────────────────────────────────────────────
local DOSSIER = "slayn/arkaia/arkaia_zone_papillon/"
local MAT_PAP, MAT_TAPIS, MAT_TOUFFES = Material(DOSSIER .. "papillons"), Material(DOSSIER .. "tapis"), Material(DOSSIER .. "touffes")
local CERISIER = DOSSIER .. "cerisier"
local MAT_RONCE = CreateMaterial("ark_zone_papillon_ronce1", "UnlitGeneric", { ["$basetexture"] = "color/white", ["$vertexcolor"] = "1", ["$nocull"] = "1" })
local ARBRE = "models/slayn/arkaia/arkaia_sakura_big/arkaia_sakura_big.mdl"
local ARBRE_BAS, ARBRE_HAUT = 1017, 2389   -- le pied du modele est 1017 u sous son origine (lu dans le modele)

local VC = Vector()
local function Mailler(t)
    if #t == 0 then return false end
    local im = Mesh()
    mesh.Begin(im, MATERIAL_TRIANGLES, #t / 24)
    for i = 1, #t, 8 do
        VC:SetUnpacked(t[i], t[i + 1], t[i + 2])
        mesh.Position(VC)
        mesh.TexCoord(0, t[i + 3], t[i + 4])
        mesh.Color(t[i + 5], t[i + 6], t[i + 7], 255)
        mesh.AdvanceVertex()
    end
    mesh.End()
    return im
end

Z.Mailler = Mailler

-- ── Les maillages, construits au premier jardin, PAR_IMAGE a la fois ────────────────────────────────────────────────
local PAR_IMAGE = 4
local lots                      -- les vols d'une aile
local vols, bouffees, ronde, rondeVenin = {}, {}, {}, {}
local ronces, nappes, entrave, petales = {}, {}, nil, nil
local file, faits
local RONCES_R = 480            -- rayon pour lequel les ronces et les petales sont construits (mis a l'echelle ensuite)

local function Vol(pap, b)
    local t = {}
    for i = 1, #pap do Papillon(t, pap[i], b) end
    return Mailler(t)
end

local function Preparer()
    if file then return end
    file, faits = {}, 0
    local function Dire(f) file[#file + 1] = f end
    Dire(function() lots = Z.Aile() end)
    for a = 1, 2 do
        local pap = Z.Bouffee(a)
        bouffees[a] = {}
        for b = 1, BATT do Dire(function() bouffees[a][b] = Vol(pap, b) end) end
    end
    for a = 1, NAPPES do
        local pap = Z.Nappe(a, RONCES_R)
        nappes[a] = {}
        for b = 1, BATT do Dire(function() nappes[a][b] = Vol(pap, b) end) end
    end
    for i = 1, LOTS do
        vols[i] = {}
        for b = 1, BATT do Dire(function() vols[i][b] = Vol(lots[i].pap, b) end) end
    end
    local corps, ami, venin = Z.Corps(), Z.Ronde(false), Z.Ronde(true)
    vols[LOTS + 1] = {}
    for b = 1, BATT do
        Dire(function() vols[LOTS + 1][b] = Vol(corps, b) end)
        Dire(function() ronde[b] = Vol(ami, b) end)
        Dire(function() rondeVenin[b] = Vol(venin, b) end)
    end
    for i = 1, 3 do Dire(function() ronces[i] = Mailler(Z.Ronces(i, RONCES_R)) end) end
    Dire(function() entrave = Mailler(Z.Entrave()) end)
    Dire(function() petales = Mailler(Z.Petales(RONCES_R)) end)
end

local function Construire()
    if not file then return end
    for _ = 1, PAR_IMAGE do
        faits = faits + 1
        local f = file[faits]
        if not f then file = false return end
        f()
    end
end

-- ── Un jardin ───────────────────────────────────────────────────────────────────────────────────────────────────────
Z.zones = Z.zones or {}
local zones = Z.zones
local HAUTZ = Vector(0, 0, 1)

local A, B = Vector(), Vector()
local RES = {}
local TR = { start = A, endpos = B, mask = MASK_SOLID_BRUSHONLY, output = RES }

function Z.Ouvrir(ent)
    zones[#zones + 1] = { ent = ent }
    Preparer()
end

local function SonA(o, nom, niveau, ton, vol) sound.Play(nom, o, niveau, ton, vol) end
local CORNIX, SOLS = "slayn/arkaia/arkaia_cornix/", "arkaia/details_20261030/"
-- de vrais enregistrements deja chez les joueurs (articles 5 et 8), aucun ne boucle : { heure, nom, niveau, ton, volume }
local function Partition(fin)
    local a, b, c = Z.HeuresGrand()
    return {
        { 0.05, CORNIX .. "cornix_ailes_1.wav", 74, 138, 0.45 },
        { 0.55, CORNIX .. "cornix_ailes_2.wav", 74, 145, 0.40 },
        { 0.70, SOLS .. "feuilles_douces.wav", 80, 100, 1 },
        { 1.10, SOLS .. "brise_feuillage.wav", 82, 100, 1 },
        { a, CORNIX .. "cornix_gerbe.wav", 80, 122, 0.55 },
        { b - 0.25, "slayn/arkaia/arkaia_ambient_levels_canals/windchime2.wav", 78, 88, 0.35 },
        { b + 0.35, CORNIX .. "cornix_rasemottes.wav", 82, 74, 0.8 },
        { b + 1.55, CORNIX .. "cornix_rasemottes.wav", 82, 70, 0.8 },
        { c + 0.1, CORNIX .. "cornix_ailes_3.wav", 78, 132, 0.5 },
        { c + 1.6, "arkaia/neutre_20261030/oiseau_1.wav", 72, 100, 0.6 },
        { c + 5.0, SOLS .. "feuilles_douces.wav", 74, 96, 0.7 },
        { c + 6.4, "arkaia/neutre_20261030/oiseau_4.wav", 72, 100, 0.5 },
        { fin, CORNIX .. "cornix_dispersion.wav", 78, 124, 0.5, true },
        { fin + 0.2, SOLS .. "feuilles_douces.wav", 76, 92, 0.8, true },
    }
end

--- Les cerisiers : ou il y a la place (sol, pas de plafond), sur la couronne du jardin. Jamais dans le dos de la
--- lanceuse : sa camera est la.
local function PlanterArbres(e)
    e.arbres = {}
    local rnd = Graine(floor(e.t0 * 100) + 7)
    for i = 1, 5 do
        local a = e.cap + (i - 3) * 1.02 + rnd(-0.12, 0.12)
        local r, h = e.R * rnd(0.80, 0.94), rnd(195, 262) * min(1, e.R / 480)
        local x, y = e.x + cos(a) * r, e.y + sin(a) * r
        A:SetUnpacked(x, y, e.z + 110)
        B:SetUnpacked(x, y, e.z - 170)
        util.TraceLine(TR)
        if RES.Hit and not RES.StartSolid and RES.HitNormal.z > 0.6 then
            local z = RES.HitPos.z
            A:SetUnpacked(x, y, z + 20)
            B:SetUnpacked(x, y, z + h)
            util.TraceLine(TR)
            if not RES.Hit then
                -- pas d'arbre derriere un mur
                A:SetUnpacked(e.x, e.y, e.z + 90)
                B:SetUnpacked(x, y, z + 90)
                util.TraceLine(TR)
                if not RES.Hit then
                    e.arbres[#e.arbres + 1] = { x = x, y = y, z = z - 4, ech = h / ARBRE_HAUT, yaw = rnd(0, 360), t = Z.T_ANNONCE + 0.15 + i * 0.17 }
                end
            end
        end
    end
end

local function Modele(b)
    local m = ClientsideModel(ARBRE, RENDERGROUP_OPAQUE)
    if not IsValid(m) then return false end
    m:DrawShadow(false)
    m:SetAngles(Angle(0, b.yaw, 0))
    for k, nom in ipairs(m:GetMaterials() or {}) do
        if string.find(nom, "kiri_sakura02", 1, true) then m:SetSubMaterial(k - 1, CERISIER) end
    end
    return m
end

--- Fait pousser (ou rentrer) l'arbre `b` ; ne touche plus au modele une fois en place.
local function Pousser(e, b, t)
    local k = Elan((t - b.t) / 1.15)
    local f = t - e.duree - 0.2
    if f > 0 then k = k * (1 - Doux(f / 1.7)) end
    if k <= 0.02 then
        if IsValid(b.m) then b.m:Remove() end
        b.m = nil
        return
    end
    if b.m == nil then b.m = Modele(b) end
    if not b.m or b.k == k or not IsValid(b.m) then return end
    b.k = k
    local s = b.ech * k
    A:SetUnpacked(b.x, b.y, b.z + ARBRE_BAS * s)
    b.m:SetModelScale(s, 0)
    b.m:SetPos(A)
end

local function Eclore(e)
    local ent = e.ent
    local t0 = ent:GetDebut()
    if t0 <= 0 then return false end
    local o = ent:GetPos()
    e.o, e.x, e.y, e.z = Vector(o), o.x, o.y, o.z - 2
    e.t0, e.R = t0, ent:GetRayon()
    e.cap = rad(ent:GetAngles().y)
    e.cy, e.sy = cos(e.cap), sin(e.cap)
    e.graine = ent:EntIndex()
    e.corps, e.nCorps = {}, 0
    e.taille = min(1, e.R / 480)
    e.heureFin = ent:GetFin()
    e.duree = e.heureFin - t0
    e.fin = e.duree
    -- la place du Grand Papillon : 12 m au-dessus du jardin, moins sous un plafond, aucun sous un toit bas
    A:SetUnpacked(e.x, e.y, e.z + 40)
    B:SetUnpacked(e.x, e.y, e.z + 740)
    util.TraceLine(TR)
    local libre = (RES.Hit and not RES.HitSky) and RES.HitPos.z - e.z or 740
    if libre >= 460 then e.alt = min(485, libre - 215) end
    -- la partition : un joueur qui arrive en cours de route n'entend pas ce qui est passe
    e.sons = Partition(e.duree)
    local t = CurTime() - t0
    for _, s in ipairs(e.sons) do if s[1] < t - 0.4 then s.joue = true end end
    local FL = ARK_SUIKO and ARK_SUIKO.FLEURS
    if FL and not MAT_TAPIS:IsError() then
        e.sol = FL.Semer({ pos = Vector(e.x, e.y, e.z), rayon = e.R, vitesse = e.R / 2.2, fin = e.heureFin + Z.T_RETOMBEE,
            tapis = MAT_TAPIS, touffes = MAT_TOUFFES, dense = 1.9 })
        FL.Fleurir(e.sol, t0 + 0.25)
    end
    PlanterArbres(e)
    e.pret = true
    return true
end

local function Fermer(i)
    local e = table.remove(zones, i)
    if e.em then e.em:Finish() e.em = nil end
    if e.arbres then for _, b in ipairs(e.arbres) do if IsValid(b.m) then b.m:Remove() end end end
    local FL = ARK_SUIKO and ARK_SUIKO.FLEURS
    if e.sol and not e.sol.parti and FL then FL.Finir(e.sol, min(e.sol.fin, CurTime())) end
end

local function Lumiere(e, now)
    if (e.lumT or 0) > now then return end
    e.lumT = now + 0.4
    A:SetUnpacked(e.x, e.y, e.z + 90)
    local l = render.ComputeLighting(A, HAUTZ)
    local k = (l.x + l.y + l.z) / 3
    e.lum = min(1, 0.42 + k * 1.25)          -- les papillons gardent un peu de leur lumiere la nuit
    e.lumR = min(1.15, 0.24 + k * 1.7)
end

local FLAMME, FUMEE = "particles/flamelet", "particle/particle_smokegrenade"
local MONTE = Vector(0, 0, 70)
local VENT = Vector(0, 0, 0)
local function Flammeche(e, x, y, z, taille)
    A:SetUnpacked(x, y, z)
    local p = e.em:Add(FLAMME .. math.random(1, 5), A)
    if not p then return end
    VENT:SetUnpacked(math.Rand(-14, 14), math.Rand(-14, 14), math.Rand(55, 105))
    p:SetVelocity(VENT) p:SetDieTime(math.Rand(0.55, 0.9)) p:SetStartAlpha(245) p:SetEndAlpha(0)
    p:SetStartSize(taille) p:SetEndSize(taille * 0.3) p:SetRoll(math.Rand(-0.5, 0.5)) p:SetColor(255, 168, 92)
end

--- Le feu : il prend en un point de la bordure et fait le tour des ronces en 1,4 s, puis gagne l'herbe et les cerisiers.
--- Au plus 65 flammes et 35 fumees vivantes pour le jardin le plus proche, trois fois moins pour les autres.
local function Bruler(e, now, premier)
    if not e.feu0 then
        e.feu0, e.feuA, e.feu = now, e.cap + math.Rand(-0.9, 0.9), 0
        if now < e.heureFin then
            sound.Play("ambient/fire/ignite.wav", e.o, 84, 88, 0.8)
        end
    end
    if now < e.feu or now > e.heureFin + 0.5 or e.niv < 2 then return end
    e.feu = now + 0.05
    e.em = e.em or ParticleEmitter(e.o)
    if not e.em then return end
    local dt = now - e.feu0
    local front = min(1, 0.06 + dt / 1.4) * pi
    for i = 1, (premier and not e.petit) and 4 or 1 do
        local a = e.feuA + math.Rand(-front, front)
        local d, h, taille = e.R * math.Rand(0.90, 0.98), math.Rand(4, 34), math.Rand(24, 40)
        if i == 3 and dt > 0.5 then
            -- l'herbe, de la bordure vers le centre
            d, h, taille = e.R * math.Rand(max(0.15, 1 - (dt - 0.5) * 0.4), 0.9), 8, math.Rand(18, 30)
        elseif i == 4 and dt > 0.8 and e.arbres[1] then
            local b = e.arbres[math.random(#e.arbres)]
            local c, l = b.ech * ARBRE_HAUT, math.Rand(0, TAU)
            local w = c * math.Rand(0.05, 0.38)
            Flammeche(e, b.x + cos(l) * w, b.y + sin(l) * w, b.z + c * math.Rand(0.45, 0.85), math.Rand(26, 42))
            d = nil
        end
        if d then Flammeche(e, e.x + cos(a) * d, e.y + sin(a) * d, e.z + h, taille) end
    end
    local a, d = e.feuA + math.Rand(-front, front), e.R * math.Rand(0.5, 0.96)
    A:SetUnpacked(e.x + cos(a) * d, e.y + sin(a) * d, e.z + 40)
    local p = e.em:Add(FUMEE, A)
    if p then
        p:SetVelocity(MONTE) p:SetDieTime(1.7) p:SetStartAlpha(85) p:SetEndAlpha(0) p:SetStartSize(18) p:SetEndSize(74)
        p:SetRoll(math.Rand(0, 6)) p:SetColor(58, 52, 50)
    end
end

--- Les fleurs des cerisiers roussissent (une couleur par modele), et l'herbe avec elles quand ce jardin est le seul a
--- l'ecran (la matiere du tapis est commune a tous les jardins).
local ROUSSI, SOLT, solRoussi = Color(255, 255, 255), Vector(1, 1, 1), 0
local function Roussir(e, now)
    local k = Doux((now - e.feu0 - 0.4) / 1.8)
    if (e.roussi or 0) ~= k then
        e.roussi = k
        ROUSSI.r, ROUSSI.g, ROUSSI.b = 255 - 130 * k, 255 - 175 * k, 255 - 190 * k
        for _, b in ipairs(e.arbres) do if IsValid(b.m) then b.m:SetColor(ROUSSI) end end
    end
    return #zones == 1 and k or 0
end
local function RoussirSol(k)
    if k == solRoussi then return end
    solRoussi = k
    SOLT:SetUnpacked(1 - 0.35 * k, 1 - 0.58 * k, 1 - 0.62 * k)
    MAT_TAPIS:SetVector("$color", SOLT)
    MAT_TOUFFES:SetVector("$color", SOLT)
end

hook.Add("Think", "ArkZonePapillon", function()
    if not zones[1] then return end
    Construire()
    local LOD = ARK_SUIKO and ARK_SUIKO.LOD
    if not LOD then return end
    local now, oeil, roux = CurTime(), EyePos(), 0
    for i = #zones, 1, -1 do
        local e = zones[i]
        local ent = e.ent
        if not IsValid(ent) then
            Fermer(i)
        elseif e.pret or Eclore(e) then
            local t = now - e.t0
            local fin = ent:GetFin()
            if fin ~= e.heureFin then
                -- fane ou brule : tout rentre plus tot
                e.heureFin, e.duree, e.fin = fin, fin - e.t0, fin - e.t0
                if e.sol and not e.sol.parti then ARK_SUIKO.FLEURS.Finir(e.sol, fin + Z.T_RETOMBEE) end
                for _, s in ipairs(e.sons) do if s[6] then s[1] = e.duree + (s[3] == 76 and 0.2 or 0) end end
            end
            e.niv = LOD.Niveau(oeil, e.o, e.R)
            e.petit = LOD.Petit()
            e.d2 = oeil:DistToSqr(e.o)
            for _, s in ipairs(e.sons) do
                if not s.joue and t >= s[1] then
                    s.joue = true
                    if t < s[1] + 0.5 and (s[6] or t < e.duree) then SonA(e.o, s[2], s[3], s[4], s[5]) end
                end
            end
            for _, b in ipairs(e.arbres) do Pousser(e, b, e.niv >= 1 and t or -1) end
            if ent:GetBrule() then
                Bruler(e, now, i == 1)
                roux = Roussir(e, now)
            end
            if t > e.duree + Z.T_RETOMBEE + 0.3 and e.em then e.em:Finish() e.em = nil end
        end
    end
    RoussirSol(roux)
    -- le plus proche d'abord : c'est lui qui a la nuee entiere
    for i = 2, #zones do
        local e, j = zones[i], i - 1
        while j >= 1 and (zones[j].d2 or 0) > (e.d2 or 0) do zones[j + 1] = zones[j] j = j - 1 end
        zones[j + 1] = e
    end
end)

-- ── Dessin ──────────────────────────────────────────────────────────────────────────────────────────────────────────
local M = Matrix()
local TEINTE = Vector(1, 1, 1)

--- pose la matrice : origine, avant, dessus (redresses), echelle, miroir du cote
local function Poser(x, y, z, fx, fy, fz, hx, hy, hz, s, miroir)
    local l = sqrt(fx * fx + fy * fy + fz * fz) + 1e-9
    fx, fy, fz = fx / l, fy / l, fz / l
    local cx, cy, cz = hy * fz - hz * fy, hz * fx - hx * fz, hx * fy - hy * fx
    l = sqrt(cx * cx + cy * cy + cz * cz)
    if l < 1e-4 then cx, cy, cz, l = -fy, fx, 0, max(1e-4, sqrt(fx * fx + fy * fy)) end
    cx, cy, cz = cx / l, cy / l, cz / l
    hx, hy, hz = fy * cz - fz * cy, fz * cx - fx * cz, fx * cy - fy * cx
    local m = s * miroir
    M:SetUnpacked(fx * s, cx * m, hx * s, x, fy * s, cy * m, hy * s, y, fz * s, cz * m, hz * s, z, 0, 0, 0, 1)
end
Z.Poser = Poser

local function Dessiner(im)
    cam.PushModelMatrix(M)
    im:Draw()
    cam.PopModelMatrix()
end

local function Teinter(mat, l, r, g, b)
    TEINTE:SetUnpacked(l * (r or 1), l * (g or 1), l * (b or 1))
    mat:SetVector("$color", TEINTE)
end

local function Nuee(e, rang, t)
    if not lots then return end
    local pas, libres = Z.Part(rang, e.niv, e.petit)
    if pas == 0 then return end
    -- le Grand Papillon se voit entier, d'aussi loin qu'on le voit : c'est l'image de la technique
    if e.alt and t > G_A - 1 and t < G_D and e.niv >= 1 then pas = 1 end
    local n = Z.VOLS
    for i = 1, n + libres do
        if i > n or i % pas == 0 or i == n then
            Z.Placer(e, lots, i, t)
            if P[10] > 0.02 then
                local b = floor(((t * CADENCE + i * 0.37) % 1) * BATT) + 1
                local v = i > n and bouffees[i % 2 + 1] or i == n and vols[LOTS + 1] or vols[(i - 1) % LOTS + 1]
                local im = v[b]
                if im then
                    Poser(e.x + P[1], e.y + P[2], e.z + P[3], P[4], P[5], P[6], P[7], P[8], P[9], P[10], P[11])
                    Dessiner(im)
                end
            end
        end
    end
end

--- Les papillons du sol : trois nappes qui glissent doucement sur le jardin.
local function AuSol(e, rang, t)
    local s = Doux((t - 1.2) / 1.6)
    local f = t - e.duree
    if f > 0 then s = s * (1 - Doux(f / 1.4)) end
    if s <= 0.02 then return end
    local n = (rang == 1 and e.niv == 3 and not e.petit) and NAPPES or 1
    for i = 1, n do
        local im = nappes[i][floor(((t * CADENCE * 0.8 + i * 0.29) % 1) * BATT) + 1]
        if im then
            local a = i * 2.1 + (i % 2 == 0 and -1 or 1) * t * 0.11
            Poser(e.x + 22 * sin(t * 0.5 + i), e.y + 22 * cos(t * 0.43 + i * 2), e.z + 7 * sin(t * 1.1 + i * 1.7) + 260 * max(0, f) ^ 2,
                cos(a), sin(a), 0, 0, 0, 1, e.R / RONCES_R * s, 1)
            Dessiner(im)
        end
    end
end

local function Bordure(e, t)
    local h = Elan((t - 1.5) / 1.1)
    local f = t - e.duree
    if f > 0 then h = h * (1 - Doux(f / 1.6)) end
    if h <= 0.02 then return end
    local FL, p = ARK_SUIKO.FLEURS, e.sol
    if not p or not FL.Sol then return end
    local s = e.R / RONCES_R
    for i = 1, ARCS do
        local im = ronces[i % 3 + 1]
        if im then
            local a = e.cap + i / ARCS * TAU
            local ca, sa = cos(a), sin(a)
            -- (un peu en dedans du bord : la grille du relief s'arrete au rayon)
            local r, q = e.R - 34, 70
            local x, y = ca * r, sa * r
            local z = FL.Sol(p, x, y)
            local z1, z2 = FL.Sol(p, x - sa * q, y + ca * q), FL.Sol(p, x + sa * q, y - ca * q)
            if z then
                local pente = (z1 and z2) and (z1 - z2) / (2 * q) or 0
                M:SetUnpacked(-sa * s, ca * s, 0, e.x + x, ca * s, sa * s, 0, e.y + y, pente * s, 0, s * h, e.z + z - 14 * (1 - h), 0, 0, 0, 1)
                Dessiner(im)
            end
        end
    end
end

local LOIN2 = 2200 * 2200
hook.Add("PostDrawOpaqueRenderables", "ArkZonePapillon", function(profondeur, ciel, ciel3d)
    if not zones[1] or profondeur or ciel3d or (ciel and render.GetRenderTarget()) then return end
    if MAT_PAP:IsError() then return end
    local LOD = ARK_SUIKO and ARK_SUIKO.LOD
    if not LOD then return end
    if not G_A then G_A, G_B, G_C, G_D = Z.HeuresGrand() end
    local now, reel, oeil, avant = CurTime(), RealTime(), EyePos(), EyeVector()
    local rang = 0
    for z = 1, #zones do
        local e = zones[z]
        if e.pret and e.niv and e.niv > 0 and LOD.EnVue(oeil, avant, e.o, e.R + 420) then
            rang = rang + 1
            Lumiere(e, reel)
            local t = now - e.t0
            local brule = IsValid(e.ent) and e.ent:GetBrule()
            if e.niv >= 2 then
                if brule then Teinter(MAT_RONCE, e.lumR, 0.5, 0.3, 0.24) else Teinter(MAT_RONCE, e.lumR) end
                render.SetMaterial(MAT_RONCE)
                Bordure(e, t)
                if entrave then
                    for k = 1, e.nCorps do
                        local c = e.corps[k]
                        if not c.ami and IsValid(c.ent) and not c.ent:IsDormant() and not (ARK_CorpsCache and ARK_CorpsCache(c.ent)) then
                            local p = c.ent:GetPos()
                            if oeil:DistToSqr(p) < LOIN2 then
                                local h = Elan((now - c.t) / 0.45) * (1 - Doux((t - e.duree) / 0.5))
                                Poser(p.x, p.y, p.z, cos(c.cap), sin(c.cap), 0, 0, 0, 1, max(0.01, h), 1)
                                if h > 0.02 then Dessiner(entrave) end
                            end
                        end
                    end
                end
            end
            if brule then Teinter(MAT_PAP, e.lum, 1, 0.82, 0.72) else Teinter(MAT_PAP, e.lum) end
            render.SetMaterial(MAT_PAP)
            Nuee(e, rang, t)
            if e.niv >= 2 then AuSol(e, rang, t) end
            if e.niv >= 2 and t > 1.4 and petales then
                local s = e.R / RONCES_R * min(1, (t - 1.4) / 1.2)
                if t > e.duree then s = s * (1 - Doux((t - e.duree - 0.8) / 1.8)) end
                if s > 0.02 then
                    local bas = -((t * 46) % PETALES_H)
                    local a = 0.25 * sin(t * 0.35)
                    for k = 0, 1 do
                        M:SetUnpacked(cos(a) * s, -sin(a) * s, 0, e.x + 14 * sin(t * 0.7), sin(a) * s, cos(a) * s, 0, e.y + 14 * cos(t * 0.6),
                            0, 0, 1, e.z + bas + k * PETALES_H, 0, 0, 0, 1)
                        Dessiner(petales)
                    end
                end
            end
            if t < e.duree and e.niv >= 2 then
                local b = floor(((t * CADENCE) % 1) * BATT) + 1
                for k = 1, e.nCorps do
                    local c = e.corps[k]
                    local im = c.ami and ronde[b] or rondeVenin[b]
                    if im and IsValid(c.ent) and not c.ent:IsDormant() and not (ARK_CorpsCache and ARK_CorpsCache(c.ent))
                        and (c.ent ~= LocalPlayer() or c.ent:ShouldDrawLocalPlayer()) then
                        local p = c.ent:GetPos()
                        if oeil:DistToSqr(p) < LOIN2 then
                            local a = c.cap + (now - c.t) * (c.ami and 1.5 or -2.3)
                            Poser(p.x, p.y, p.z + 5 * sin(now * 1.7 + c.cap), cos(a), sin(a), 0, 0, 0, 1, Doux((now - c.t) / 0.6), c.ami and 1 or -1)
                            Dessiner(im)
                        end
                    end
                end
            end
        end
    end
end)

-- les corps que la nuee accompagne (liste du serveur ; un corps deja suivi garde sa ronde)
net.Receive(Z.NET, function()
    local id, n = net.ReadUInt(13), net.ReadUInt(6)
    local e
    for i = 1, #zones do
        if IsValid(zones[i].ent) and zones[i].ent:EntIndex() == id then e = zones[i] break end
    end
    local ancien, corps = {}, {}
    if e and e.corps then for k = 1, e.nCorps do ancien[e.corps[k].cle] = e.corps[k] end end
    for _ = 1, min(n, Z.MAX_LISTE) do
        local cle = net.ReadUInt(14)
        local c = ancien[cle] or { cle = cle, ami = cle % 2 == 1, t = CurTime(), cap = cle * 1.7 }
        c.ent = Entity(floor(cle / 2))
        corps[#corps + 1] = c
    end
    if e and e.corps then e.corps, e.nCorps = corps, #corps end
end)

hook.Add("PostCleanupMap", "ArkZonePapillon", function() for i = #zones, 1, -1 do Fermer(i) end end)

