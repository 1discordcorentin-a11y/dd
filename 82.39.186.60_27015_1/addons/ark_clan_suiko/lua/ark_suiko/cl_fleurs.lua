-- oink.industries
-- lua source: addons/ark_clan_suiko/lua/ark_suiko/cl_fleurs.lua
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

-- CLAN SUIKO, BRIQUE COMMUNE : LE SOL FLEURI (client).
--
-- Un parterre = un disque de fleurs qui epouse le terrain. Il se prepare en silence (FL.Semer) puis fleurit anneau par
-- anneau, du centre vers le bord, derriere un front qui court (FL.Fleurir) : les touffes sortent de terre, rien n'apparait
-- d'un coup. Il survit a la technique (le territoire du clan), puis rentre sous terre par le bord.
--   le RELIEF  : une grille de hauteurs tous les 96 u, tracee une fois (TRACES par image), du centre vers le bord, chaque
--                point partant de la hauteur de son voisin : les pentes sont suivies, les toits et les murs refuses ;
--   le TAPIS   : des nappes de fleurs de ~280 u, pliees sur la grille, la lumiere de la map dans la couleur des sommets ;
--   les TOUFFES : herbes et fleurs dressees, en cartes croisees.
-- Sur la neige et la glace, les fleurs claires se perdraient : tout passe au violet profond (moitie « neige » des textures).
-- COUT : un maillage par anneau et par couche, construits un par image ; au-dela de 40 m du bord, le tapis seul ; au-dela
-- de 90 m ou hors champ, rien. Petit PC (LOD.Petit) : le tapis seul.
-- La geometrie (FL.Grille, FL.Plan) est du Lua pur, partagee par tous les parterres de meme rayon.

ARK_SUIKO = ARK_SUIKO or {}
local S = ARK_SUIKO
local FL = S.FLEURS or {}
S.FLEURS = FL

local floor, ceil, sqrt, min, max, abs = math.floor, math.ceil, math.sqrt, math.min, math.max, math.abs
local cos, sin = math.cos, math.sin

FL.PAS, FL.ANNEAU = 96, 128
local PAS, ANNEAU = FL.PAS, FL.ANNEAU

-- ── Geometrie (Lua pur) ────────────────────────────────────────────────────────────────────────────────────────────
local function Cle(i, j) return (i + 64) * 128 + j + 64 end
FL.Cle = Cle

local grilles, plans = {}, {}
--- les points de la grille, du centre vers le bord : { i, j, cle, cle du voisin cote centre }
function FL.Grille(rayon)
    local n = min(60, ceil(rayon / PAS) + 1)
    if grilles[n] then return grilles[n] end
    local g = {}
    for i = -n, n do
        for j = -n, n do
            local d2 = i * i + j * j
            if d2 <= (n + 0.5) * (n + 0.5) then
                local ai, aj = abs(i), abs(j)
                local pi = (ai * 2 >= aj and i ~= 0) and i - (i > 0 and 1 or -1) or i
                local pj = (aj * 2 >= ai and j ~= 0) and j - (j > 0 and 1 or -1) or j
                g[#g + 1] = { i, j, Cle(i, j), Cle(pi, pj), d2 }
            end
        end
    end
    table.sort(g, function(a, b) if a[5] ~= b[5] then return a[5] < b[5] end return a[3] < b[3] end)
    grilles[n] = g
    return g
end

--- Ou vont les nappes et les touffes, par anneau : nappe { x, y, cos, sin, demi-taille, clarte, decalage } ;
--- touffe { x, y, dx, dy, hauteur, u0, u1, clarte }. `trou` : rien sous le pied de la plante.
function FL.Plan(rayon, trou, dense)
    dense = dense or 1
    local nom = floor(rayon) .. "_" .. floor(trou) .. "_" .. dense
    if plans[nom] then return plans[nom] end
    local rnd = S.SOL.Graine(floor(rayon) * 3 + 4111)
    local p = { n = max(1, ceil(rayon / ANNEAU)), nappes = {}, touffes = {} }
    for k = 1, p.n do p.nappes[k], p.touffes[k] = {}, {} end
    local function Ranger(t, x, y, o)
        local k = min(p.n, floor(sqrt(x * x + y * y) / ANNEAU) + 1)
        t[k][#t[k] + 1] = o
    end
    local aire = rayon * rayon - trou * trou
    local n = max(6, floor(aire * 3.1416 / 24500))
    for i = 1, n do
        local r = sqrt(trou * trou + aire * (i - 0.5) / n) + rnd(-20, 20)
        local a, b, t = i * 2.39996 + rnd(-0.2, 0.2), rnd(0, 6.2832), rnd(118, 164)
        -- le bord du parterre se defait : nappes plus petites
        if r > rayon - 130 then t = t * 0.72 r = r - 40 end
        local x, y = r * cos(a), r * sin(a)
        Ranger(p.nappes, x, y, { x, y, cos(b) * t, sin(b) * t, t, rnd(0.86, 1), (i % 8) * 0.22 })
    end
    n = max(8, floor(aire * 3.1416 / 7200 * dense))
    for i = 1, n do
        local r = sqrt(trou * trou + aire * (i - 0.5) / n) + rnd(-18, 18)
        local a, b = i * 2.39996 + 1.3 + rnd(-0.4, 0.4), rnd(0, 6.2832)
        local h = rnd(24, 40)
        -- la bande de texture porte deux touffes, deux fois plus larges que hautes
        local u, l = rnd() < 0.5 and 0 or 0.5, 0.5
        if rnd() < 0.5 then u, l = u + l, -l end
        local x, y = r * cos(a), r * sin(a)
        Ranger(p.touffes, x, y, { x, y, cos(b) * h, sin(b) * h, h, u, u + l, rnd(0.82, 1) })
    end
    plans[nom] = p
    return p
end

if not CLIENT then return end

-- ── Client ─────────────────────────────────────────────────────────────────────────────────────────────────────────
local SOL, LOD = S.SOL, S.LOD
local MAT_TAPIS = Material("slayn/arkaia/arkaia_suiko_jardin/jardin_tapis")
local MAT_TOUFFES = Material("slayn/arkaia/arkaia_suiko_jardin/jardin_touffes")
FL.MAX = 6           -- au-dela, le plus ancien rentre
FL.SORTIE = 2.6      -- duree de la rentree sous terre
local TRACES = 18    -- points de grille par image, tous parterres confondus
local parterres = {}
FL.parterres = parterres

--- Prepare un parterre. o = { pos, rayon, trou, vitesse (u/s du front), fin (heure ou il aura disparu) }, et au choix
--- tapis, touffes (materiaux, decoupes comme les notres) et dense (touffes x dense)
function FL.Semer(o)
    if #parterres >= FL.MAX then FL.Retirer(1) end
    local p = {
        o = Vector(o.pos), R = o.rayon, vitesse = o.vitesse or 1200, fin = o.fin, plan = FL.Plan(o.rayon, o.trou or 0, o.dense),
        grille = FL.Grille(o.rayon), fait = 0, z = {}, ok = {}, l = {}, tapis = {}, touffes = {}, pas = 0, niv = 0,
        matTapis = o.tapis or MAT_TAPIS, matTouffes = o.touffes or MAT_TOUFFES,
    }
    parterres[#parterres + 1] = p
    return p
end

--- le front part du centre a l'heure t0
function FL.Fleurir(p, t0) p.t0 = t0 end

--- il aura disparu a l'heure `fin` (avance ou retarde la rentree)
function FL.Finir(p, fin) p.fin = fin end

local function Detruire(p)
    for k = 1, p.plan.n do
        if p.tapis[k] then p.tapis[k]:Destroy() end
        if p.touffes[k] then p.touffes[k]:Destroy() end
    end
    p.parti = true
end

function FL.Retirer(i)
    local p = table.remove(parterres, i)
    if p then Detruire(p) end
end

-- ── Relief ─────────────────────────────────────────────────────────────────────────────────────────────────────────
local A, B, NORMALE = Vector(), Vector(), Vector(0, 0, 1)
local TRES = {}
local TR = { start = A, endpos = B, mask = MASK_SOLID_BRUSHONLY, output = TRES }

local function Relever(p)
    p.fait = p.fait + 1
    local c = p.grille[p.fait]
    local o, cle, par = p.o, c[3], c[4]
    local x, y = o.x + c[1] * PAS, o.y + c[2] * PAS
    local zp = p.z[par] or 0 -- hauteur du voisin, relative au centre
    local doute = p.ok[par] == false
    if cle ~= par and not doute then
        -- un mur entre les deux ?
        A:SetUnpacked(o.x + floor(par / 128) * PAS - 64 * PAS, o.y + (par % 128 - 64) * PAS, o.z + zp + 70)
        B:SetUnpacked(x, y, o.z + zp + 70)
        util.TraceLine(TR)
        doute = TRES.Hit
    end
    A:SetUnpacked(x, y, o.z + zp + 70)
    B:SetUnpacked(x, y, o.z + zp - 170)
    util.TraceLine(TR)
    if not TRES.Hit or TRES.StartSolid or TRES.HitNormal.z < 0.6 then
        p.z[cle], p.ok[cle], p.l[cle] = zp, false, 1
        return
    end
    local z = TRES.HitPos.z
    if cle == par then
        -- le centre dit la matiere : neige et glace veulent les fleurs sombres
        local nom = string.lower(util.GetSurfacePropName(TRES.SurfaceProps or 0) or "")
        p.neige = nom:find("snow", 1, true) ~= nil or nom:find("ice", 1, true) ~= nil
    end
    p.z[cle] = z - o.z
    if doute then
        -- derriere un mur : des fleurs seulement a ciel ouvert, jamais dans une maison
        A:SetUnpacked(x, y, z + 40)
        B:SetUnpacked(x, y, z + 6000)
        util.TraceLine(TR)
        if TRES.StartSolid or (TRES.Hit and not TRES.HitSky) then
            p.ok[cle], p.l[cle] = false, 1
            return
        end
    end
    p.ok[cle] = true
    A:SetUnpacked(x, y, z + 10)
    local l = render.ComputeLighting(A, NORMALE)
    p.l[cle] = min(1, 0.26 + (l.x + l.y + l.z) * 0.62)
end

--- hauteur et lumiere du sol en (x, y), relatives au centre ; nil : pas de sol fleurissable ici
local function Sol(p, x, y)
    local gx, gy = x / PAS, y / PAS
    local i, j = floor(gx), floor(gy)
    local a, b, c, d = Cle(i, j), Cle(i + 1, j), Cle(i, j + 1), Cle(i + 1, j + 1)
    local ok = p.ok
    if not (ok[a] and ok[b] and ok[c] and ok[d]) then return nil end
    gx, gy = gx - i, gy - j
    local z, l = p.z, p.l
    local w1, w2, w3, w4 = (1 - gx) * (1 - gy), gx * (1 - gy), (1 - gx) * gy, gx * gy
    return z[a] * w1 + z[b] * w2 + z[c] * w3 + z[d] * w4, l[a] * w1 + l[b] * w2 + l[c] * w3 + l[d] * w4
end
FL.Sol = Sol

-- ── Maillages : sommets poses a plat dans une table reutilisee (x, y, z, u, v, clarte) ───────────────────────────────
local T, nT = {}, 0
local function Sommet(x, y, z, u, v, l)
    T[nT + 1], T[nT + 2], T[nT + 3], T[nT + 4], T[nT + 5], T[nT + 6] = x, y, z, u, v, l
    nT = nT + 6
end

local VC = Vector()
local function Mailler()
    if nT == 0 then return false end
    local im = Mesh()
    mesh.Begin(im, MATERIAL_TRIANGLES, nT / 18)
    for i = 1, nT, 6 do
        VC:SetUnpacked(T[i], T[i + 1], T[i + 2])
        local l = T[i + 5] * 255
        mesh.Position(VC)
        mesh.TexCoord(0, T[i + 3], T[i + 4])
        mesh.Color(l, l, l, 255)
        mesh.AdvanceVertex()
    end
    mesh.End()
    return im
end

local GX, GY, GZ, GL = {}, {}, {}, {}
local N = 3 -- une nappe = 3 x 3 carreaux plies sur le relief
local function Nappes(p, k)
    nT = 0
    local u0 = p.neige and 0.5 or 0
    for _, q in ipairs(p.plan.nappes[k]) do
        for a = 0, N do
            for b = 0, N do
                local s, t = a / N * 2 - 1, b / N * 2 - 1
                local x, y = q[1] + q[3] * s - q[4] * t, q[2] + q[4] * s + q[3] * t
                local z, l = Sol(p, x, y)
                local i = a * (N + 1) + b
                GX[i], GY[i], GZ[i], GL[i] = x, y, z and z + 2 + q[7] or false, z and l * q[6] or 0
            end
        end
        for a = 0, N - 1 do
            for b = 0, N - 1 do
                local i = a * (N + 1) + b
                local i1, i2, i3 = i + N + 1, i + N + 2, i + 1
                if GZ[i] and GZ[i1] and GZ[i2] and GZ[i3] then
                    local ua, ub, va, vb = u0 + a / N * 0.5, u0 + (a + 1) / N * 0.5, b / N, (b + 1) / N
                    Sommet(GX[i], GY[i], GZ[i], ua, va, GL[i])
                    Sommet(GX[i1], GY[i1], GZ[i1], ub, va, GL[i1])
                    Sommet(GX[i2], GY[i2], GZ[i2], ub, vb, GL[i2])
                    Sommet(GX[i], GY[i], GZ[i], ua, va, GL[i])
                    Sommet(GX[i2], GY[i2], GZ[i2], ub, vb, GL[i2])
                    Sommet(GX[i3], GY[i3], GZ[i3], ua, vb, GL[i3])
                end
            end
        end
    end
    return Mailler()
end

local function Touffes(p, k)
    nT = 0
    local v0 = p.neige and 0.5 or 0
    local v1, v2 = v0 + 0.004, v0 + 0.496
    for _, q in ipairs(p.plan.touffes[k]) do
        local dx, dy, h, u1, u2 = q[3], q[4], q[5], q[6], q[7]
        for c = 1, 2 do
            local x1, y1, x2, y2 = q[1] - dx, q[2] - dy, q[1] + dx, q[2] + dy
            local z1, l1 = Sol(p, x1, y1)
            local z2, l2 = Sol(p, x2, y2)
            if z1 and z2 then
                l1, l2 = l1 * q[8], l2 * q[8]
                Sommet(x1, y1, z1 + h, u1, v1, l1)
                Sommet(x2, y2, z2 + h, u2, v1, l2)
                Sommet(x2, y2, z2 - 1, u2, v2, l2 * 0.6)
                Sommet(x1, y1, z1 + h, u1, v1, l1)
                Sommet(x2, y2, z2 - 1, u2, v2, l2 * 0.6)
                Sommet(x1, y1, z1 - 1, u1, v2, l1 * 0.6)
            end
            dx, dy = -dy, dx
        end
    end
    return Mailler()
end

-- ── Vie ────────────────────────────────────────────────────────────────────────────────────────────────────────────
hook.Add("Think", "ArkSuiko_Fleurs", function()
    if not parterres[1] then return end
    local now, oeil, reste = CurTime(), EyePos(), TRACES
    local bati, petit = false, LOD.Petit()
    for i = #parterres, 1, -1 do
        local p = parterres[i]
        if now >= p.fin then
            FL.Retirer(i)
        else
            p.niv, p.petit = LOD.Niveau(oeil, p.o, p.R), petit
            local n = #p.grille
            -- (trop loin pour le voir : on ne releve rien ; il se prepare si le joueur s'approche)
            while p.niv >= 2 and reste > 0 and p.fait < n do
                reste = reste - 1
                Relever(p)
            end
            -- un maillage par image, du centre vers le bord : le tapis d'un anneau, puis ses touffes
            if p.niv >= 2 and p.fait >= n and not bati and p.pas < p.plan.n * 2 then
                bati = true
                local k = floor(p.pas / 2) + 1
                if p.pas % 2 == 0 then p.tapis[k] = Nappes(p, k) else p.touffes[k] = Touffes(p, k) end
                p.pas = p.pas + 1
            end
        end
    end
end)

--- part sortie de terre de l'anneau k (0 a 1, un peu plus pendant l'elan)
function FL.Pousse(p, now, k)
    if not p.t0 then return 0 end
    local d = (k - 0.5) * ANNEAU
    local h = SOL.Elan((now - p.t0 - d / p.vitesse) / 0.55)
    local f = now - (p.fin - FL.SORTIE) - (1 - min(1, d / p.R)) * FL.SORTIE * 0.5
    if f > 0 then h = h * (1 - SOL.Doux(f / (FL.SORTIE * 0.5))) end
    return h
end

local M = Matrix()
local function Couche(p, now, couche, revetement, creux)
    local pose
    for k = 1, p.plan.n do
        local im = p[couche][k]
        if im then
            local h = FL.Pousse(p, now, k)
            if h > 0.02 then
                if not pose then render.SetMaterial(revetement) pose = true end
                M:SetUnpacked(1, 0, 0, p.o.x, 0, 1, 0, p.o.y, 0, 0, 1, p.o.z - creux * (1 - h), 0, 0, 0, 1)
                cam.PushModelMatrix(M)
                im:Draw()
                cam.PopModelMatrix()
            end
        end
    end
end

hook.Add("PostDrawOpaqueRenderables", "ArkSuiko_Fleurs", function(profondeur, ciel, ciel3d)
    if not parterres[1] or profondeur or ciel3d or (ciel and render.GetRenderTarget()) then return end
    local now, oeil, avant = CurTime(), EyePos(), EyeVector()
    for i = 1, #parterres do
        local p = parterres[i]
        if p.t0 and now > p.t0 and p.niv >= 2 and LOD.EnVue(oeil, avant, p.o, p.R * 1.1) then
            Couche(p, now, "tapis", p.matTapis, 7)
            if p.niv == 3 and not p.petit then Couche(p, now, "touffes", p.matTouffes, 44) end
        end
    end
end)

hook.Add("PostCleanupMap", "ArkSuiko_Fleurs", function() for i = #parterres, 1, -1 do FL.Retirer(i) end end)

