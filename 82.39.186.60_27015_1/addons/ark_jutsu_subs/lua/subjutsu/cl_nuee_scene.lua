-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_nuee_scene.lua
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

-- TRANSFORMATION NUEE PAPILLON : la mise en scene (client). Le vol et les papillons des ailes : cl_nuee_papillon.lua.
--
-- Slayn, 25/12/2026 : « pas assez grandiose […] c'est un spell RP […] un vrai petit effet de camera, meme pour celui qui la
-- lance […] du vent, plein de papillons qui partent dans tous les sens […] de l'aura […] qui se transforme petit a petit ».
--   APPEL   (0 a MUE_A)       elle ouvre les bras ; des nuees arrivent de partout, le vent se leve, des fleurs s'ouvrent
--   MUE     (MUE_A a MUE_B)   chaque membre devient papillons en gardant sa forme : douze gaines posees sur ses os
--   ENVOL   (ENVOL)           les gaines eclatent, des nuees filent dans tous les sens, le grand papillon s'ouvre
--   RETOUR  (r0 a r1)         le meme chemin a l'envers, et un dernier souffle
-- Aucune entite, aucune particule : des maillages cuits une fois, une matrice par morceau.

local N = ARK_NUEE
local sin, cos, sqrt, floor, min, max, rad, pi = math.sin, math.cos, math.sqrt, math.floor, math.min, math.max, math.rad, math.pi
local TAU = pi * 2
local MUE_A, MUE_B, ENVOL = N.MUE_A, N.MUE_B, N.ENVOL
local Doux = N.Doux

-- ── Geometrie (Lua pur) ─────────────────────────────────────────────────────────────────────────────────────────────

--- Les gaines : { os de depart, os d'arrivee, longueur, rayon, papillons }. Sans arrivee : vers le haut.
N.GAINES = {
    { "Pelvis", "Spine2", 15, 7.6, 34 }, { "Spine2", "Head1", 15, 7.4, 30 }, { "Head1", nil, 9, 6.6, 20 },
    { "L_UpperArm", "L_Forearm", 12, 3.9, 13 }, { "R_UpperArm", "R_Forearm", 12, 3.9, 13 },
    { "L_Forearm", "L_Hand", 12, 3.2, 12 }, { "R_Forearm", "R_Hand", 12, 3.2, 12 },
    { "L_Thigh", "L_Calf", 18, 6.0, 23 }, { "R_Thigh", "R_Calf", 18, 6.0, 23 },
    { "L_Calf", "L_Foot", 17, 4.6, 19 }, { "R_Calf", "R_Foot", 17, 4.6, 19 },
}

--- Des papillons poses sur un membre : le long de +x, dos tourne vers l'exterieur.
function N.Gaine(Z, g)
    local d = N.GAINES[g]
    local rnd, l = Z.Graine(g * 401 + 7), {}
    for i = 1, d[5] do
        local a = i * 2.39996 + rnd(-0.2, 0.2)
        local r = d[4] + rnd(-0.6, 1.6)
        l[i] = { (i - 0.5) / d[5] * d[3] + rnd(-1, 1), sin(a) * r, cos(a) * r, rnd(-1.1, 1.1), rnd(-0.25, 0.35), a, rnd(3.0, 4.5),
            i % 6 == 0 and 2 or i % 6 < 3 and 0 or 1, rnd(), rad(rnd(30, 52)), rnd(0.88, 1) }
    end
    return l
end

--- Une petite nuee libre, etiree dans le sens de la marche.
function N.Essaim(Z, graine)
    local rnd, l = Z.Graine(graine * 617 + 3), {}
    for i = 1, 15 do
        l[i] = { rnd(-46, 46), rnd(-20, 20), rnd(-17, 17), rnd(-0.6, 0.6), rnd(-0.25, 0.45), rnd(-0.6, 0.6), rnd(4.6, 8.2),
            i % 7 == 0 and 2 or i % 7 < 4 and 0 or 1, rnd(), rad(rnd(38, 62)), rnd(0.9, 1) }
    end
    return l
end

--- Un filet de vent : un arc effile, rayon 1, qui monte de `pas` sur son tour. Sommets x, y, z, alpha.
function N.Filet(tour, pas, large)
    local t, n = {}, 28
    local function S(k, c)
        local q = k / n
        local a = q * tour
        local plein = sin(q * pi) ^ 1.3
        local n2 = #t
        t[n2 + 1], t[n2 + 2], t[n2 + 3], t[n2 + 4] = cos(a), sin(a), q * pas + c * large * plein, c == 0 and plein or 0
    end
    for k = 0, n - 1 do
        for c = -1, 0 do
            S(k, c) S(k + 1, c) S(k + 1, c + 1)
            S(k, c) S(k + 1, c + 1) S(k, c + 1)
        end
    end
    return t
end

-- ── Les nuees libres : place de la nuee `j` ─────────────────────────────────────────────────────────────────────────
-- N.S recoit : position (1-3), avant (4-6), echelle (7, 0 : ne pas dessiner). Relatif au pied de la scene.
N.S = {}
local S = N.S
N.ARRIVEES, N.DEPARTS = 12, 18

--- Elles viennent de loin en spirale et se posent sur elle. `t` : secondes depuis le debut ; `duree` : la derniere est la.
function N.Arrivee(j, t, duree)
    S[7] = 0
    local nait = (j * 5 % N.ARRIVEES) / N.ARRIVEES * duree * 0.45
    local u = (t - nait) / (duree * 0.55)
    if u <= 0 or u >= 1 then return end
    local loin = (1 - u) ^ 1.35
    local ray = 16 + (380 + 25 * (j % 5)) * loin
    local a = j * 2.39996 + 2.5 * u + 0.9 * u * u
    local da = 2.5 + 1.8 * u
    local dr = -(380 + 25 * (j % 5)) * 1.35 * (1 - u) ^ 0.35
    local z0 = 30 + (j * 37 % 100) / 100 * 210
    local z = z0 + (48 - z0) * Doux(u) + 20 * sin(u * 7 + j) * loin
    S[1], S[2], S[3] = cos(a) * ray, sin(a) * ray, z
    S[4], S[5], S[6] = cos(a) * dr - sin(a) * ray * da, sin(a) * dr + cos(a) * ray * da, (48 - z0) * 0.8
    S[7] = Doux(u * 5) * (1 - 0.75 * Doux((u - 0.72) / 0.28))
end

--- Elles filent dans tous les sens, en courbe, et se perdent au loin. `ampleur` : 1 a l'envol, moins au retour.
N.T_DEPART = 2.3
function N.Depart(j, t, ampleur)
    S[7] = 0
    local u = (t - (j % 4) * 0.05) / N.T_DEPART
    if u <= 0 or u >= 1 then return end
    local a = j * 2.39996 + (j % 2 == 0 and 1 or -1) * (0.25 + 1.0 * u)
    local da = (j % 2 == 0 and 1 or -1) * 1.0
    local pente = 0.12 + (j * 29 % 100) / 100 * 0.85
    local d = (1 - (1 - u) ^ 2.1) * (640 + 40 * (j % 6)) * ampleur
    local dd = 2.1 * (1 - u) ^ 1.1 * (640 + 40 * (j % 6)) * ampleur + 40
    local c, s = cos(pente), sin(pente)
    S[1], S[2], S[3] = cos(a) * (14 + d * c), sin(a) * (14 + d * c), 48 + d * s * 0.8 + 16 * sin(u * 9 + j) * u
    S[4], S[5], S[6] = cos(a) * dd * c - sin(a) * da * d * c, sin(a) * dd * c + cos(a) * da * d * c, dd * s * 0.8
    S[7] = (0.45 + 0.75 * Doux(u * 4)) * (1 - Doux((u - 0.55) / 0.45))
end

-- ── La camera de celle qui lance ────────────────────────────────────────────────────────────────────────────────────

--- Ou se place la camera : angle autour d'elle (0 : face a son visage), recul, hauteur, hauteur regardee.
--- q = 0 a 1 dans la scene ; `retour` : la scene du retour.
function N.Plan(q, retour)
    if retour then
        local d = Doux(q)
        return rad(105 - 75 * d), 250 - 105 * d, 86 - 40 * d, 58 - 4 * d
    end
    local d = Doux(q / 0.80)
    local e = Doux((q - 0.70) / 0.30)                       -- l'envol : elle recule et leve les yeux
    return rad(52 - 92 * d), 128 + 46 * d + 190 * e, 50 - 26 * d + 6 * e, 54 + 6 * d + 52 * e
end

--- Petales de cerisier : une vraie forme (base etroite, bout echancre, bords releves), pas un losange. 8 nombres par sommet,
--- pris dans le plein de l'aile rose de la planche, comme ceux de la Zone Papillon.
local FORME = { { -1, 0, 0 }, { -0.1, 0.52, 0.22 }, { 0.8, 0.40, 0.34 }, { 0.58, 0, 0.12 }, { 0.8, -0.40, 0.34 }, { -0.1, -0.52, 0.22 } }
function N.Petales(rayon, nombre)
    local g, t = 7919, {}
    local function rnd(a, b) g = (g * 16807) % 2147483647 return a + (b - a) * (g / 2147483647) end
    for _ = 1, nombre do
        local a, r = rnd(0, TAU), sqrt(rnd(0, 1)) * rayon
        local x, y, z = cos(a) * r, sin(a) * r, rnd(0, 420)
        local th, ph, ro, s = rnd(0, TAU), rnd(-1.1, 1.1), rnd(-1.2, 1.2), rnd(1.3, 2.3)
        local ax, ay, az = cos(th) * cos(ph), sin(th) * cos(ph), sin(ph)
        local sx, sy = -sin(th), cos(th)
        local ux, uy, uz = ay * 0 - az * sy, az * sx - ax * 0, ax * sy - ay * sx
        local bx, by, bz = sx * cos(ro) + ux * sin(ro), sy * cos(ro) + uy * sin(ro), uz * sin(ro)
        local nx, ny, nz = ay * bz - az * by, az * bx - ax * bz, ax * by - ay * bx
        local function P(i)
            local f, n = FORME[i], #t
            local q = 255 * (0.84 + 0.08 * (f[1] + 1))
            t[n + 1], t[n + 2], t[n + 3] = x + (ax * f[1] + bx * f[2] + nx * f[3]) * s, y + (ay * f[1] + by * f[2] + ny * f[3]) * s, z + (az * f[1] + bz * f[2] + nz * f[3]) * s
            t[n + 4], t[n + 5], t[n + 6], t[n + 7], t[n + 8] = 0.30 + 0.03 * f[1], 0.62 + 0.03 * f[2], q, q, q
        end
        for i = 2, 5 do P(1) P(i) P(i + 1) end
    end
    return t
end

if not CLIENT then return end

-- ── Client ──────────────────────────────────────────────────────────────────────────────────────────────────────────
local MAT = Material("slayn/arkaia/arkaia_zone_papillon/papillons")
local VENT = CreateMaterial("ark_nuee_vent1", "UnlitGeneric", { ["$basetexture"] = "color/white", ["$vertexcolor"] = "1",
    ["$vertexalpha"] = "1", ["$translucent"] = "1", ["$nocull"] = "1" })
local CADENCE = 5.2
local gaines, essaims, filets, petales = {}, {}, {}, nil
local souffles = {}             -- nuees parties : elles vivent leur vie, meme quand elle a repris forme
local VC, A, B, FOYER = Vector(), Vector(), Vector(), Vector()
local TEINTE = Vector(1, 1, 1)
local RES = {}
local TR = { start = A, endpos = B, mask = MASK_SOLID_BRUSHONLY, output = RES }

local function MaillerVent(t)
    local im = Mesh()
    mesh.Begin(im, MATERIAL_TRIANGLES, #t / 12)
    for i = 1, #t, 4 do
        VC:SetUnpacked(t[i], t[i + 1], t[i + 2])
        mesh.Position(VC)
        mesh.TexCoord(0, 0.5, 0.5)
        mesh.Color(236, 226, 246, 150 * t[i + 3])
        mesh.AdvanceVertex()
    end
    mesh.End()
    return im
end

--- Ajoute nos maillages a la file de fabrication de cl_nuee_papillon.lua (quelques-uns par image).
function N.PreparerScene(Z, Dire, Vol)
    for g = 1, #N.GAINES do
        local pap = N.Gaine(Z, g)
        gaines[g] = {}
        for b = 1, Z.BATT do Dire(function() gaines[g][b] = Vol(pap, b) end) end
    end
    for g = 1, 3 do
        local pap = N.Essaim(Z, g)
        essaims[g] = {}
        for b = 1, Z.BATT do Dire(function() essaims[g][b] = Vol(pap, b) end) end
    end
    Dire(function() filets[1] = MaillerVent(N.Filet(rad(235), 34, 2.6)) end)
    Dire(function() filets[2] = MaillerVent(N.Filet(rad(150), 12, 1.8)) end)
    Dire(function() petales = Z.Mailler(N.Petales(210, 90)) end)
end

local function Sol(o)
    A:SetUnpacked(o.x, o.y, o.z + 30)
    B:SetUnpacked(o.x, o.y, o.z - 260)
    util.TraceLine(TR)
    return RES.Hit and RES.HitPos.z or o.z
end

--- Des fleurs s'ouvrent autour d'elle, puis se fanent (briques du clan Suiko, tapis de la Zone Papillon).
local function Fleurir(o, rayon, debut, duree)
    local FL = ARK_SUIKO and ARK_SUIKO.FLEURS
    if not FL then return end
    local tapis = Material("slayn/arkaia/arkaia_zone_papillon/tapis")
    if tapis:IsError() then return end
    local p = FL.Semer({ pos = Vector(o.x, o.y, Sol(o)), rayon = rayon, vitesse = rayon / 1.5, fin = debut + duree,
        tapis = tapis, touffes = Material("slayn/arkaia/arkaia_zone_papillon/touffes"), dense = 1.6 })
    if p then FL.Fleurir(p, debut) end
end

local function Souffler(o, now, ampleur, graine)
    if #souffles >= 6 then table.remove(souffles, 1) end
    souffles[#souffles + 1] = { x = o.x, y = o.y, z = o.z, sol = Sol(o), t0 = now, ampleur = ampleur, graine = graine }
end

local CORNIX, SOLS = "slayn/arkaia/arkaia_cornix/", "arkaia/details_20261030/"
local CARILLON = "slayn/arkaia/arkaia_ambient_levels_canals/windchime2.wav"
-- de vrais enregistrements deja chez les joueurs : { seconde, nom, niveau, ton, volume }
N.SONS_DEPART = {
    { 0.05, SOLS .. "feuilles_douces.wav", 72, 100, 0.8 },
    { 0.25, CORNIX .. "cornix_ailes_1.wav", 74, 138, 0.45 },
    { 0.70, SOLS .. "brise_feuillage.wav", 76, 100, 0.9 },
    { 1.00, CARILLON, 72, 88, 0.30 },
    { 1.35, CORNIX .. "cornix_ailes_2.wav", 74, 146, 0.45 },
    { 2.05, CORNIX .. "cornix_ailes_3.wav", 74, 134, 0.50 },
    { ENVOL - 0.05, CORNIX .. "cornix_gerbe.wav", 80, 118, 0.70 },
    { ENVOL + 0.15, CORNIX .. "cornix_rasemottes.wav", 80, 78, 0.70 },
}
local SONS_RETOUR = {
    { 0.00, CORNIX .. "cornix_ailes_1.wav", 74, 128, 0.50 },
    { 0.10, SOLS .. "brise_feuillage.wav", 76, 104, 0.8 },
    { 0.90, CORNIX .. "cornix_ailes_3.wav", 74, 140, 0.45 },
    { 1.70, CARILLON, 72, 94, 0.28 },
    { 2.05, CORNIX .. "cornix_dispersion.wav", 76, 126, 0.55 },
}

--- Une fois par image et par nuee, depuis Maj : les temps forts, une seule fois chacun.
function N.Temps(ply, e, now)
    local t, o = now - e.t0, ply:GetPos()
    if e.r0 == 0 then
        if not e.fleuri and t < 1.5 then
            e.fleuri = true
            Fleurir(o, 175, now + 0.15, 8)
        end
        if not e.eclate and t >= ENVOL and t < ENVOL + 0.6 then
            e.eclate = true
            Souffler(o, now, 1, e.graine)
            if ARK_FX and ARK_FX.JouerLocal then
                if ply == LocalPlayer() then ARK_FX.JouerLocal("nuee_envol")
                elseif EyePos():DistToSqr(o) < 420 * 420 then ARK_FX.JouerLocal("nuee_envol", 0.35) end
            end
        end
        return
    end
    if e.vite then
        if not e.eclate2 then e.eclate2 = true Souffler(o, now, 0.45, e.graine) end
        return
    end
    local r = now - e.r0
    e.sonR = e.sonR or 1
    local s = SONS_RETOUR[e.sonR]
    if s and r >= s[1] then
        e.sonR = e.sonR + 1
        if r - s[1] < 0.5 then ply:EmitSound(s[2], s[3], s[4], s[5], CHAN_AUTO) end
    end
    if not e.fleuri2 and r > 0.7 then e.fleuri2 = true Fleurir(o, 150, now, 6) end
    if not e.eclate2 and r > N.T_RETOUR - 0.55 then e.eclate2 = true Souffler(o, now, 0.62, e.graine + 3) end
end

-- ── dessin ──────────────────────────────────────────────────────────────────────────────────────────────────────────
local function Battement(l, now, i) return l and l[floor(((now * CADENCE + i * 0.37) % 1) * 8) + 1] end

local function Os(ply, nom)
    local id = ply:LookupBone("ValveBiped.Bip01_" .. nom)
    local m = id and ply:GetBoneMatrix(id)
    if m then return m:GetTranslation() end
end

--- Le corps fait de papillons. Une gaine nait quand la coupe passe sur elle, tient la forme du membre, puis se defait.
local function Corps(ply, e, o, now)
    local t, r = now - e.t0, e.r0 > 0 and (now - e.r0) / max(0.05, e.r1 - e.r0) or 0
    local lache                                             -- 0 : sur le corps ; 1 : partie
    if e.r0 > 0 then
        if e.vite or r > 0.99 then return end
        lache = 1 - Doux((r - 0.16) / 0.26)
    else
        if t < MUE_A or t > ENVOL + 0.75 then return end
        lache = Doux((t - ENVOL + 0.05) / 0.75)
    end
    if lache >= 0.99 then return end
    if e.coupe >= 0.99 then ply:SetupBones() end            -- le corps n'est plus dessine : ses os ne sont plus poses
    local souffle = 1 + 0.05 * sin(now * 5.2)
    for g = 1, #N.GAINES do
        local d = N.GAINES[g]
        local a = Os(ply, d[1])
        local b = a and d[2] and Os(ply, d[2])
        if a and (b or not d[2]) then
            local x, y, z = 0, 0, d[3]
            if b then x, y, z = b.x - a.x, b.y - a.y, b.z - a.z end
            local mx, my, mz = a.x + x * 0.5, a.y + y * 0.5, a.z + z * 0.5
            -- distance signee du milieu au plan de coupe : negative quand il l'a depasse
            local s = mx * e.nx + my * e.ny + mz * e.nz - e.nd
            local k = Doux((9 - s) / 13)
            local im = k > 0.02 and Battement(gaines[g], now, g)
            if im then
                local ech = k * souffle
                if lache > 0 then
                    local cx, cy = mx - o.x, my - o.y
                    local l = sqrt(cx * cx + cy * cy) + 0.5
                    local tour = lache * 2.2
                    local dx, dy = cx / l * cos(tour) - cy / l * sin(tour), cx / l * sin(tour) + cy / l * cos(tour)
                    a.x, a.y, a.z = a.x + dx * 74 * lache, a.y + dy * 74 * lache, a.z + (26 + g * 5) * lache
                    ech = ech * (1 + 0.5 * lache) * (1 - Doux((lache - 0.45) / 0.55))
                end
                if ech > 0.03 then
                    N.Poser(a.x, a.y, a.z, x, y, z, cos(e.cap), sin(e.cap), 0.2, ech, 1)
                    N.Montrer(im)
                end
            end
        end
    end
end

local function PoserLibre(ox, oy, oz, im, plus)
    N.Poser(ox + S[1], oy + S[2], oz + S[3], S[4], S[5], S[6], 0, 0, 1, S[7] * (plus or 1), 1)
    N.Montrer(im)
end

local function Colonne(im, x, y, z, a, s, h)
    local c, d = cos(a) * s, sin(a) * s
    N.M:SetUnpacked(c, -d, 0, x, d, c, 0, y, 0, 0, h, z, 0, 0, 0, 1)
    N.Montrer(im)
end

--- La scene d'une nuee : appelee par le dessin de cl_nuee_papillon.lua, matiere des papillons deja posee.
function N.DessinerScene(ply, e, o, now, niv, petit)
    local t, r = now - e.t0, e.r0 > 0 and now - e.r0 or -1
    if niv >= 2 then Corps(ply, e, o, now) end
    local pas = (petit or niv < 3) and 2 or 1
    -- les arrivees : a l'appel, et au retour
    if not e.vite and ((r < 0 and t < MUE_B) or (r >= 0 and r < 1.5)) then
        for j = 1, N.ARRIVEES, pas do
            if r >= 0 then N.Arrivee(j + 4, r, 1.5) else N.Arrivee(j, t, MUE_B) end
            local im = S[7] > 0.03 and Battement(essaims[j % 3 + 1], now, j)
            if im then PoserLibre(o.x, o.y, o.z, im) end
        end
    end
    -- en vol, trois petites nuees l'accompagnent
    if r < 0 and t > ENVOL + 0.6 then
        local k = Doux((t - ENVOL - 0.6) / 1.2)
        for j = 1, 3, pas do
            local im = Battement(essaims[j], now, j)
            if im then
                local a = e.cap + j * TAU / 3 + t * (0.9 + 0.12 * j)
                local ray = 118 + 16 * sin(t * 0.8 + j * 2)
                N.Poser(o.x + cos(a) * ray - cos(e.cap) * 46 * e.allure, o.y + sin(a) * ray - sin(e.cap) * 46 * e.allure,
                    o.z + 52 + 30 * sin(t * 1.1 + j * 2.1), cos(e.cap) * e.allure - sin(a) * (1 - e.allure * 0.6),
                    sin(e.cap) * e.allure + cos(a) * (1 - e.allure * 0.6), 0.1, 0, 0, 1, 0.72 * k, 1)
                N.Montrer(im)
            end
        end
    end
    -- petales de cerisier pris dans le vent : ils tournent et montent autour d'elle
    if niv >= 3 and petales and not e.vite then
        local k = r >= 0 and Doux(r / 0.5) * (1 - Doux((r - 1.9) / 0.6)) or Doux(t / 0.8) * (1 - Doux((t - ENVOL) / 0.35))
        if k > 0.02 then
            Colonne(petales, o.x, o.y, o.z - 16, (r >= 0 and r or t) * 2.6, 1.9 - 1.15 * k, 0.55 * k)
        end
    end
end

--- Le vent : des arcs effiles qui montent en tournant. A dessiner apres tout le reste (translucide).
function N.DessinerVent(e, o, now, niv)
    if niv < 2 or e.vite then return end
    local t, r = now - e.t0, e.r0 > 0 and now - e.r0 or -1
    local q = r >= 0 and r or t
    local fin = r >= 0 and N.T_RETOUR - 0.4 or ENVOL + 0.2
    local k = Doux((q - 0.25) / 0.8) * (1 - Doux((q - fin) / 0.4))
    if k <= 0.02 then return end
    VENT:SetFloat("$alpha", k * min(1, e.lum + 0.1))
    render.SetMaterial(VENT)
    for i = 1, niv >= 3 and 6 or 3 do
        local im = filets[i % 2 + 1]
        if im then
            local v = (q * (0.34 + 0.03 * (i % 3)) + i * 0.41) % 1        -- chacun monte, puis recommence en bas
            local ray = 40 + 9 * (i % 3) + 42 * v
            local h = sin(v * pi)
            Colonne(im, o.x, o.y, o.z + 4 + 165 * v, q * 4.4 + i * 1.9, ray, h)
        end
    end
end

--- Les nuees parties et le souffle au sol. Vivent sans leur joueur.
function N.DessinerSouffles(now, oeil, avant, LOD, vent)
    for k = #souffles, 1, -1 do
        local s = souffles[k]
        local t = now - s.t0
        if t > 4 or t < -1 then
            table.remove(souffles, k)
        else
            FOYER:SetUnpacked(s.x, s.y, s.z)
            local niv = LOD.Niveau(oeil, FOYER, 200)
            if niv > 0 and LOD.EnVue(oeil, avant, FOYER, 700) then
                if vent then
                    -- le souffle : trois anneaux rases qui s'ouvrent
                    local q = t / 0.95
                    if q < 1 and niv >= 2 then
                        VENT:SetFloat("$alpha", (1 - q) ^ 1.4 * 0.85)
                        render.SetMaterial(VENT)
                        local ray = 30 + 400 * s.ampleur * (1 - (1 - q) ^ 2.4)
                        for i = 1, 3 do
                            local im = filets[i % 2 + 1]
                            if im then Colonne(im, s.x, s.y, s.sol + 7 + i * 5, i * 2.1 + t * 1.6, ray * (1 - 0.13 * i), 1.5) end
                        end
                    end
                else
                    local n = max(8, floor(N.DEPARTS * min(1, s.ampleur + 0.25)))
                    for j = 1, n, niv >= 3 and 1 or 2 do
                        N.Depart(j + s.graine, t, s.ampleur)
                        local im = S[7] > 0.03 and Battement(essaims[j % 3 + 1], now, j)
                        if im then PoserLibre(s.x, s.y, s.z, im) end
                    end
                    -- les petales s'ecartent, puis retombent et s'enfoncent dans l'herbe
                    if niv >= 3 and petales then
                        local q = t / 4
                        Colonne(petales, s.x, s.y, s.sol + 40 - 285 * q ^ 1.25, 2.6 * (1 - (1 - min(1, q * 1.6)) ^ 2) + s.graine,
                            0.75 + 1.5 * s.ampleur * (1 - (1 - q) ^ 3), 0.55)
                    end
                end
            end
        end
    end
end

function N.Souffles() return #souffles end

-- ── la camera ───────────────────────────────────────────────────────────────────────────────────────────────────────
-- Elle part de la vue du jeu, tourne autour d'elle pendant la scene et y revient sans coupure. La souris garde la visee :
-- la nuee part la ou elle regarde. Un coup recu rend la vue tout de suite.
local BOITE = { start = A, endpos = B, mins = Vector(-5, -5, -5), maxs = Vector(5, 5, 5), mask = MASK_SOLID, output = RES,
    filter = function(ent) return not ent:IsPlayer() end }

--- c = { t0, r0, r1, vite, cap, k, ox, oy, oz } ; change `vue` (origin, angles, fov) sur place. Rend faux : scene finie.
function N.Cadrer(c, vue, o, now, dt)
    local t, r = now - c.t0, c.r0 > 0 and now - c.r0 or -1
    local but, q = 0, 0
    if r >= 0 then
        q = min(1, r / (N.T_RETOUR - 0.2))
        if not c.vite and r < N.T_RETOUR - 0.25 then but = 1 end
    else
        q = min(1, t / N.T_DISSOLUTION)
        if t < N.T_DISSOLUTION - 0.45 then but = 1 end
    end
    c.k = math.Approach(c.k, but, dt * (c.vite and 3.2 or but == 1 and 1.15 or 1.0))
    if c.k <= 0 then return r < 0 or r < 1 end
    local k = Doux(c.k)
    -- le foyer suit ses pieds en douceur
    local f = 1 - math.exp(-dt * 7)
    if not c.ox then c.ox, c.oy, c.oz = o.x, o.y, o.z end
    c.ox, c.oy, c.oz = c.ox + (o.x - c.ox) * f, c.oy + (o.y - c.oy) * f, c.oz + (o.z - c.oz) * f
    local a, recul, haut, regard = N.Plan(q, r >= 0)
    a = a + c.cap
    -- melange en angle et en recul autour d'elle, jamais en ligne droite : la vue ne traverse pas son corps
    local bx, by, bz = vue.origin.x - c.ox, vue.origin.y - c.oy, vue.origin.z - c.oz
    local ab, rb = math.atan2(by, bx), sqrt(bx * bx + by * by)
    if rb < 24 then ab = c.cap + pi end                      -- premiere personne : la vue sort par l'arriere
    local ecart = (a - ab + pi) % TAU - pi
    if c.sens == nil then c.sens = ecart < 0 and -1 or 1 end
    if ecart * c.sens < -2.2 then ecart = ecart + TAU * c.sens end
    local af, rf, hf = ab + ecart * k, rb + (recul - rb) * k, bz + (haut - bz) * k
    A:SetUnpacked(c.ox, c.oy, c.oz + 52)
    B:SetUnpacked(c.ox + cos(af) * rf, c.oy + sin(af) * rf, c.oz + hf)
    util.TraceHull(BOITE)
    local p = RES.StartSolid and vue.origin or RES.HitPos
    FOYER:SetUnpacked(c.ox - p.x, c.oy - p.y, c.oz + regard - p.z)
    vue.angles = LerpAngle(Doux(c.k * 2.6), vue.angles, FOYER:Angle())
    vue.origin = Vector(p)
    vue.fov = (vue.fov or 75) + (62 - (vue.fov or 75)) * k * 0.7
    vue.drawviewer = true
    return true
end

--- En vol, la premiere personne serait au milieu des papillons : la vue recule derriere la nuee, et rejoint les yeux au retour.
local recul = 0
local function Reculer(ply, e, vue)
    local vol = e and e.r0 == 0 and CurTime() - e.t0 > MUE_B
    if not vol and recul <= 0 then return end
    local o = ply:GetPos()
    local dx, dy = vue.origin.x - o.x, vue.origin.y - o.y
    if dx * dx + dy * dy > 40 * 40 then recul = 0 return end   -- troisieme personne : rien a faire
    recul = math.Approach(recul, vol and 1 or 0, FrameTime() * ((vol or not e) and 2.5 or 0.55))
    if recul <= 0 then return end
    local av, k = vue.angles:Forward(), Doux(recul)
    A:Set(vue.origin)
    B:SetUnpacked(A.x - av.x * 250 * k, A.y - av.y * 250 * k, A.z - av.z * 250 * k + 26 * k)
    util.TraceHull(BOITE)
    if RES.StartSolid then return end
    vue.origin = Vector(RES.HitPos)
    vue.drawviewer = true
end

local cadre
ARK_CAM_SCENE = ARK_CAM_SCENE or {}
ARK_CAM_SCENE.nuee_papillon = function(ply, vue)
    local e = N.etats[ply]
    Reculer(ply, e, vue)
    if e and (not cadre or cadre.t0 ~= e.t0) and CurTime() - e.t0 < N.T_DISSOLUTION and e.r0 == 0 then
        cadre = { t0 = e.t0, r0 = 0, r1 = 0, cap = rad(ply:EyeAngles().y), k = 0 }
    end
    local c = cadre
    if not c then return end
    if e and e.t0 == c.t0 then
        if e.r0 > 0 and c.r0 == 0 then
            c.r0, c.r1, c.vite, c.sens, c.ox = e.r0, e.r1, e.vite, nil, nil
            c.cap = rad(ply:EyeAngles().y)
        elseif e.r0 > 0 and e.r1 < c.r1 - 0.05 then          -- retour abrege par un coup : la vue est rendue
            c.r1, c.vite = e.r1, true
        end
    elseif c.r0 == 0 or not ply:Alive() then
        cadre = nil                                         -- coupee net : la vue du jeu revient
        return
    elseif CurTime() < c.r1 - 0.05 then                     -- retour coupe avant la fin (interrompue, portee)
        c.vite = true
    end
    if not N.Cadrer(c, vue, ply:GetPos(), CurTime(), FrameTime()) then cadre = nil end
end

