-- oink.industries
-- lua source: addons/ark_clan_suiko/lua/ark_suiko/cl_pousse.lua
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

-- CLAN SUIKO, BRIQUE COMMUNE : LA PLANTE QUI POUSSE (client).
--
-- Une plante = des rameaux, chacun accroche a son parent. Un rameau s'allonge d'abord, puis il grossit ; ses enfants
-- naissent quand il atteint leur point d'attache. Rien n'apparait d'un coup et rien ne gonfle comme un ballon : le tronc
-- monte du trou ouvert par cl_sol.lua, les branches partent du tronc, les brindilles des branches.
--
-- COUT : un rameau est un maillage partage, pose par une matrice ; pousser ne recalcule AUCUN sommet. Une fois la plante
-- en place, elle est cuite en un seul maillage (POUSSE.PAR_IMAGE rameaux par image) : un dessin au lieu de soixante.
-- De loin, les brindilles ne sont pas dessinees pendant la pousse.
-- La geometrie et les matrices sont du Lua pur : la planche hors jeu dessine ces memes sommets.

ARK_SUIKO = ARK_SUIKO or {}
local S = ARK_SUIKO
local POUSSE = S.POUSSE or {}
S.POUSSE = POUSSE
local SOL, LOD = S.SOL, S.LOD

local sqrt, min, max, cos, sin = math.sqrt, math.min, math.max, math.cos, math.sin

-- ── Geometrie (Lua pur) ────────────────────────────────────────────────────────────────────────────────────────────
--- Un rameau dans son repere : base a l'origine, il file vers +z sur la longueur L, avec une courbure douce.
--- o = { L, r0, r1, cotes, anneaux, courbe, noeuds, rnd }. Rend des triangles { x, y, z, u, v, lumiere } et la ligne
--- centrale (pour accrocher les enfants).
function POUSSE.Rameau(o)
    local rnd, nc, na = o.rnd, o.cotes, o.anneaux
    local ph, ax = rnd(0, 6.283), rnd(0, 6.283)
    local ligne, cercle = {}, {}
    for i = 0, na do
        local k = i / na
        local e = o.courbe * o.L * (k * k - 0.55 * k * k * k)
        local zig = o.noeuds * o.L * sin(k * 9 + ph) * k * (1 - k)
        local x, y, z = cos(ax) * e - sin(ax) * zig, sin(ax) * e + cos(ax) * zig, o.L * k
        local r = o.r0 + (o.r1 - o.r0) * k ^ 0.8
        -- le pied s'evase (empattement), le bout se ferme en pointe
        r = r * (1 + (o.pied or 0) * (1 - k) ^ 6)
        ligne[i] = { x, y, z, r }
        cercle[i] = {}
        for j = 0, nc - 1 do
            local a = j / nc * 6.28319
            local b = 1 + 0.10 * sin(3 * a + ph + k * 3) + 0.05 * sin(5 * a - k * 7)
            cercle[i][j] = { x + cos(a) * r * b, y + sin(a) * r * b, z, a, 0.62 + 0.30 * cos(a - 0.6) + 0.08 * sin(5 * a + k * 11) }
        end
    end
    local t = {}
    local tour = max(1, math.floor(o.r0 * 6.28 / 40 + 0.5)) -- repetitions de l'ecorce autour du rameau
    local function P(i, j)
        local c = cercle[i][j % nc]
        t[#t + 1] = { c[1], c[2], c[3], j / nc * tour, c[3] / 60, c[5] }
    end
    for i = 0, na - 1 do
        for j = 0, nc - 1 do
            P(i, j) P(i + 1, j) P(i + 1, j + 1)
            P(i, j) P(i + 1, j + 1) P(i, j + 1)
        end
    end
    return t, ligne
end

--- repere (3 colonnes) dont z suit la direction (x, y, z)
local function Repere(x, y, z)
    local l = sqrt(x * x + y * y + z * z)
    x, y, z = x / l, y / l, z / l
    local ux, uy, uz
    if z > 0.95 or z < -0.95 then ux, uy, uz = 1, 0, 0 else ux, uy, uz = 0, 0, 1 end
    local ax, ay, az = uy * z - uz * y, uz * x - ux * z, ux * y - uy * x
    l = sqrt(ax * ax + ay * ay + az * az)
    ax, ay, az = ax / l, ay / l, az / l
    local bx, by, bz = y * az - z * ay, z * ax - x * az, x * ay - y * ax
    return { ax, bx, x, ay, by, y, az, bz, z }
end

--- Un arbre : tronc, branches maitresses, branches, brindilles. Les longueurs sont en unites du jeu.
--- d = { graine, haut, rayon, niveaux = { { n, k (longueur / parent), ecart (radians), courbe }, ... } }
--- Rend la liste des rameaux ; chaque parent precede ses enfants. naissance et duree sont des fractions de la pousse.
function POUSSE.Arbre(d)
    local rnd = SOL.Graine(d.graine)
    local out = {}
    local function Ajouter(parent, niv, L, r0, px, py, pz, dx, dy, dz, naissance, duree, kAttache)
        local def = d.niveaux[niv + 1] -- ce que ce rameau porte ; nil = brindille
        local tris, ligne = POUSSE.Rameau({ L = L, r0 = r0, r1 = r0 * (def and 0.42 or 0.12), cotes = max(5, 12 - 3 * niv), anneaux = max(4, 12 - 3 * niv),
            courbe = niv == 0 and 0.06 or (def and def.courbe or 0.25), noeuds = 0.10, pied = niv == 0 and 0.9 or 0.25, rnd = rnd })
        local r = { parent = parent, niv = niv, L = L, r0 = r0, p = { px, py, pz }, rot = Repere(dx, dy, dz), tris = tris, ligne = ligne,
            naissance = naissance, duree = duree, k = kAttache }
        out[#out + 1] = r
        local moi = #out
        if not def then return end
        local na = #ligne
        for i = 1, def.n do
            local fleche = i == 1 -- le premier prolonge son parent : aucun bout coupe net
            local k = fleche and 1 or niv == 0 and rnd(0.70, 0.96) or rnd(0.35, 0.92)
            local c = ligne[math.floor(k * na + 0.5)]
            local a = (i + rnd(-0.25, 0.25)) / def.n * 6.28319 + niv
            local e = fleche and rnd(0.05, 0.22) or def.ecart * rnd(0.75, 1.25)
            -- direction dans le repere du parent, puis dans celui de la plante
            local lx, ly, lz = cos(a) * sin(e), sin(a) * sin(e), cos(e)
            local m = r.rot
            local wx, wy, wz = m[1] * lx + m[2] * ly + m[3] * lz, m[4] * lx + m[5] * ly + m[6] * lz, m[7] * lx + m[8] * ly + m[9] * lz
            wz = wz + (def.monte or 0)
            -- l'enfant nait quand le parent, en s'allongeant, atteint son point d'attache
            Ajouter(moi, niv + 1, L * def.k * rnd(0.8, 1.15), c[4] * (fleche and 0.98 or rnd(0.62, 0.80)), c[1], c[2], c[3], wx, wy, wz,
                naissance + duree * (fleche and 0.28 or k * 0.62), duree * 0.78, k)
        end
    end
    Ajouter(nil, 0, d.haut, d.rayon, 0, 0, 0, 0, 0, 1, 0, 0.5, 0)
    -- tout tient dans 0..1
    local fin = 0
    for _, r in ipairs(out) do fin = max(fin, r.naissance + r.duree) end
    for _, r in ipairs(out) do r.naissance, r.duree = r.naissance / fin, r.duree / fin end
    return out
end

-- ── Pousse ─────────────────────────────────────────────────────────────────────────────────────────────────────────
--- longueur et grosseur (0 a 1) d'un rameau pour une pousse g : il file d'abord, il grossit ensuite
function POUSSE.Taille(r, g)
    local k = (g - r.naissance) / r.duree
    if k <= 0 then return 0, 0 elseif k >= 1 then return 1, 1 end
    local long = 1 - (1 - min(1, k / 0.72)) ^ 2.4
    local depart = r.niv == 0 and 0.55 or 0.30
    return long, min(1, long * 2.2) * (depart + (1 - depart) * SOL.Doux((k - 0.15) / 0.85))
end

--- Matrices de tous les rameaux pour une pousse g, rangees dans `w` (12 nombres par rameau, aucune table creee).
--- La base d'un enfant suit son parent en train de grandir ; son orientation, elle, ne se deforme pas.
function POUSSE.Matrices(rameaux, g, w)
    for i = 1, #rameaux do
        local r = rameaux[i]
        local b = (i - 1) * 12
        local l, e = POUSSE.Taille(r, g)
        local p, m = r.p, r.rot
        local x, y, z = p[1], p[2], p[3]
        if r.parent then
            local q = (r.parent - 1) * 12
            x, y, z = w[q + 1] * p[1] + w[q + 2] * p[2] + w[q + 3] * p[3] + w[q + 4], w[q + 5] * p[1] + w[q + 6] * p[2] + w[q + 7] * p[3] + w[q + 8],
                w[q + 9] * p[1] + w[q + 10] * p[2] + w[q + 11] * p[3] + w[q + 12]
        end
        w[b + 1], w[b + 2], w[b + 3], w[b + 4] = m[1] * e, m[2] * e, m[3] * l, x
        w[b + 5], w[b + 6], w[b + 7], w[b + 8] = m[4] * e, m[5] * e, m[6] * l, y
        w[b + 9], w[b + 10], w[b + 11], w[b + 12] = m[7] * e, m[8] * e, m[9] * l, z
    end
    return w
end

if not CLIENT then return end

-- ── Formes partagees et plantes en place ───────────────────────────────────────────────────────────────────────────
POUSSE.FORMES = {}          -- nom -> definition d'arbre ; chaque technique y range la sienne
POUSSE.PAR_IMAGE = 4        -- rameaux construits ou cuits par image
POUSSE.MAX = 6
local MAT_BOIS = CreateMaterial("ark_suiko_bois1", "UnlitGeneric",
    { ["$basetexture"] = "models/props_foliage/tree_deciduous_01a_trunk", ["$vertexcolor"] = "1", ["$nocull"] = "1" })
local VC = Vector()

local function Sommets(tris, m, b, teinte)
    for i = 1, #tris do
        local v = tris[i]
        local x, y, z = v[1], v[2], v[3]
        if m then
            x, y, z = m[b + 1] * x + m[b + 2] * y + m[b + 3] * z + m[b + 4], m[b + 5] * x + m[b + 6] * y + m[b + 7] * z + m[b + 8],
                m[b + 9] * x + m[b + 10] * y + m[b + 11] * z + m[b + 12]
        end
        local l = 255 * v[6]
        VC:SetUnpacked(x, y, z)
        mesh.Position(VC)
        mesh.TexCoord(0, v[4], v[5])
        mesh.Color(l * teinte[1], l * teinte[2], l * teinte[3], 255)
        mesh.AdvanceVertex()
    end
end

--- Construit un morceau d'une forme ; rend true quand elle est prete (a passer a FX.Prechauffer).
function POUSSE.Preparer(nom)
    local f = POUSSE.FORMES[nom]
    if f.prete then return true end
    f.teinte = f.teinte or { 1, 1, 1 }
    if not f.rameaux then
        f.rameaux, f.fait = POUSSE.Arbre(f), 0
        return false
    end
    if f.fait < #f.rameaux then
        for _ = 1, POUSSE.PAR_IMAGE do
            local r = f.rameaux[f.fait + 1]
            if not r then break end
            r.im = Mesh()
            mesh.Begin(r.im, MATERIAL_TRIANGLES, #r.tris / 3)
            Sommets(r.tris, nil, 0, f.teinte)
            mesh.End()
            f.fait = f.fait + 1
        end
        return false
    end
    -- la plante entiere, par paquets : chaque paquet tient dans un maillage du moteur (moins de 65 535 sommets)
    f.cuits = f.cuits or {}
    f.pose = f.pose or POUSSE.Matrices(f.rameaux, 1, {})
    local de = (f.cuit or 0) + 1
    local a = min(#f.rameaux, de + POUSSE.PAR_IMAGE * 4 - 1)
    local n = 0
    for k = de, a do n = n + #f.rameaux[k].tris end
    local im = Mesh()
    mesh.Begin(im, MATERIAL_TRIANGLES, n / 3)
    for k = de, a do Sommets(f.rameaux[k].tris, f.pose, (k - 1) * 12, f.teinte) end
    mesh.End()
    f.cuits[#f.cuits + 1] = im
    f.cuit = a
    f.prete = a >= #f.rameaux
    return f.prete
end

local plantes = {}
POUSSE.plantes = plantes

--- Fait pousser une forme. o = { forme, pos, cap (degres), ech, debut (retard, s), pousse (s), tenue (s), fane (s), rayon }
function POUSSE.Planter(o)
    while not POUSSE.Preparer(o.forme) do end
    if #plantes >= POUSSE.MAX then table.remove(plantes, 1) end
    local f = POUSSE.FORMES[o.forme]
    local p = { f = f, o = Vector(o.pos), ech = o.ech or 1, t0 = CurTime() + (o.debut or 0), pousse = o.pousse, tenue = o.tenue, fane = o.fane,
        R = o.rayon or f.haut * 1.6, lum = Vector(0.5, 0.5, 0.5), w = {}, base = Matrix() }
    p.mi = Vector(o.pos)
    p.mi.z = p.mi.z + f.haut * 0.7 * p.ech
    local a, e = math.rad(o.cap or 0), p.ech
    p.base:SetUnpacked(cos(a) * e, -sin(a) * e, 0, p.o.x, sin(a) * e, cos(a) * e, 0, p.o.y, 0, 0, e, p.o.z, 0, 0, 0, 1)
    -- (matrices de travail creees une fois, a la plantation : rien ne s'alloue pendant la pousse)
    for i = 1, #f.rameaux * 12 do p.w[i] = 0 end
    plantes[#plantes + 1] = p
    return p
end

--- pousse de la plante a l'instant now : 0 rien, 1 en place ; nil = finie. Elle fane en rentrant dans le sol, plus vite.
function POUSSE.Etat(p, now)
    local t = now - p.t0
    if t <= 0 then return 0 end
    if t < p.pousse then return t / p.pousse end
    t = t - p.pousse
    if t < p.tenue then return 1 end
    t = t - p.tenue
    if t < p.fane then return 1 - SOL.Doux(t / p.fane) end
    return nil
end

function POUSSE.Faner(p)
    local t = CurTime() - p.t0
    if t < p.pousse then p.tenue = 0 elseif t < p.pousse + p.tenue then p.tenue = t - p.pousse end
end

local HAUT = Vector(0, 0, 1)
hook.Add("Think", "ArkSuiko_Pousse", function()
    if not plantes[1] then return end
    local now, oeil = CurTime(), EyePos()
    for i = #plantes, 1, -1 do
        local p = plantes[i]
        local g = POUSSE.Etat(p, now)
        if not g then
            table.remove(plantes, i)
        else
            p.g = g
            p.niv = LOD.Niveau(oeil, p.o, p.R * p.ech)
            if not p.eclaire then
                p.eclaire = true
                p.lum:Set(render.ComputeLighting(p.mi, HAUT))
            end
            if g > 0 and g < 1 and p.niv > 0 then POUSSE.Matrices(p.f.rameaux, g, p.w) end
        end
    end
end)

local M = Matrix()
hook.Add("PostDrawOpaqueRenderables", "ArkSuiko_Pousse", function(profondeur, ciel, ciel3d)
    if not plantes[1] or profondeur or ciel3d or (ciel and render.GetRenderTarget()) then return end
    local oeil, avant = EyePos(), EyeVector()
    for i = 1, #plantes do
        local p = plantes[i]
        if (p.g or 0) > 0 and p.niv > 0 and LOD.EnVue(oeil, avant, p.mi, p.R * p.ech) then
            MAT_BOIS:SetVector("$color", p.lum)
            render.SetMaterial(MAT_BOIS)
            cam.PushModelMatrix(p.base)
            if p.g >= 1 then
                for k = 1, #p.f.cuits do p.f.cuits[k]:Draw() end
            else
                local w, rameaux = p.w, p.f.rameaux
                local fin = p.niv == 3 and 9 or 2 -- de loin : tronc et branches maitresses
                for k = 1, #rameaux do
                    local b = (k - 1) * 12
                    -- (grosseur nulle = pas encore ne)
                    if rameaux[k].niv <= fin and p.g > rameaux[k].naissance then
                        M:SetUnpacked(w[b + 1], w[b + 2], w[b + 3], w[b + 4], w[b + 5], w[b + 6], w[b + 7], w[b + 8], w[b + 9], w[b + 10], w[b + 11], w[b + 12], 0, 0, 0, 1)
                        cam.PushModelMatrix(M, true)
                        rameaux[k].im:Draw()
                        cam.PopModelMatrix()
                    end
                end
            end
            cam.PopModelMatrix()
        end
    end
end)

hook.Add("PostCleanupMap", "ArkSuiko_Pousse", function() for i = #plantes, 1, -1 do plantes[i] = nil end end)

