-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_doton/cl_hiden_dome.lua
-- ark_doton/cl_hiden_dome.lua (29/11/2026) : HIDEN DOTON « Prison de terre » V3 : 2 DEMI-SPHERES LISSES qui se referment = ARENE ; RENDU
-- (client). Prototype local, rien n'est pousse ni publie. Forme et temps : sh_hiden_dome.lua ; paroi solide et deroulement serveur :
-- entite ark_doton_dome.
-- Toshi sur la V2 (moities en boule bosselee + rochers sur les joints) : « j aime pas le dome », « il es super moche », « faut qu il soie
-- lisse ». V3 : chaque moitie est une COQUE LISSE en quart de sphere (rayon 700 dehors, 650 dedans), surface continue, bords nets ; la
-- texture de roche du kit Doton valide (rocher de reference du rang B) posee en tuiles sur la surface lisse, eclairage doux calcule par sommet
-- (pierre polie et compacte, sans bosse, sans bloc). Fermees, les 2 coques laissent une fine ligne de joint au milieu. Pendant le
-- grondement, des fissures sombres et fines s'ouvrent sur la surface (texture de terre fendue des retouches). L'explosion fait eclater la
-- coque : pics de terre de partout (centre + sol tout autour), onde, champignon, pluie de debris, cratere herisse (RT.* des retouches).
-- Effets : arkaia_doton_hiden_dome (creation, cp1 = duree du dome ferme), arkaia_doton_hiden_dome_lanceur (position du lanceur, juste
-- avant), arkaia_doton_hiden_dome_explo (EXPLOSION, envoyee par l'entite au serveur). V2 bosselee : _travail_v\hiden_dome_cotes_20261129.
-- V5 (29/11, Toshi sur la V4 « fait direct le dome qui sort pas des mur chelou ») : les 2 coques lisses de la V3 MONTENT du sol en translation
-- (ecartees de D.ECART), puis se rapprochent et claquent (D.Sortie) ; DessinerMur (V4) reste dans le fichier mais n'est plus utilise.
-- V6 (29/11, Toshi sur la V5 « il tourne en degre pour ce fermee ») : chaque coque sort du sol OUVERTE (couchee vers l'exterieur autour de
-- sa charniere, face creuse vers le ciel), puis tourne de 90 degres et claque (D.Ouverture) ; V5 : _travail_v\hiden_dome_cotes_20261129.
-- V7 (29/11, Toshi sur la V6 « faut qu il sorte deja fermee et sur la terre », choix « moities en tournant ») : charniere au CENTRE (axe du
-- joint au sol) ; chaque moitie part entierement sous terre et sort en tournant de 90 degres (D.Rotation), en glissant sur la sphere du dome :
-- jamais couchee sur le sol, jamais dans le volume interieur. V6 (charniere au bord) : _travail_v\hiden_dome_cotes_20261129.
if SERVER then return end

ARK_DOTON = ARK_DOTON or {}
local E = ARK_DOTON
local H = E.HIDEN
local D = H and H.DOME
E.FX_LUA = E.FX_LUA or {}
if not D or not H.Outils then return end
local O = H.Outils

local cos, sin, rad, max, min, pi, sqrt = math.cos, math.sin, math.rad, math.max, math.min, math.pi, math.sqrt
local Z = Vector(0, 0, 1)
local DOMES = {}
D.DOMES = DOMES
local TE = { 138, 114, 90 }              -- brun de la poussiere (S V4 / B)
local TE4 = { 132, 108, 84 }             -- poussiere de l'explosion du S V4
local MAT_LISSE = Material("slayn/arkaia/arkaia_doton/rt/dome_lisse")
local MAT_FISS = Material("slayn/arkaia/arkaia_doton/rt/rt_fissures")
local NPHI, NTH = 48, 16                 -- finesse de la coque (lisse)
local TUILE = 340                        -- une tuile de texture de pierre tous les 340 u a l'ancienne taille (texture : outils\gen_tex_dome_lisse.py)
local JOINT = 4                          -- demi-largeur de la ligne de joint (u) a l'ancienne taille
-- taille (ark_doton_hiden_rayon) : relue a chaque dome ; tuile et joint suivent l'echelle
local function Taille()
    D.Appliquer()
    TUILE = 340 * D.K ^ 0.5
    JOINT = 4 * D.K ^ 0.5
end
local LUMIERE = Vector(-0.35, 0.45, -0.82):GetNormalized()     -- sens des rayons (du haut, un peu de cote)

local function MondeP(m, x, y, zz) return m.s + m.X * x + m.Y * y + Z * zz end

-- skybox : rien n'est dessine pendant les passes du ciel (V2 : boule grise geante dans le ciel)
local CIEL = false
hook.Add("PreDrawOpaqueRenderables", "ArkDotonHidenDomeCiel", function(prof, ciel, ciel3d) CIEL = (ciel3d or (ciel and render.GetRenderTarget())) and true or false end)
hook.Add("PreDrawTranslucentRenderables", "ArkDotonHidenDomeCiel", function(prof, ciel, ciel3d) CIEL = (ciel or ciel3d) and true or false end)
hook.Add("PreDrawSkyBox", "ArkDotonHidenDomeCiel", function() CIEL = true end)
hook.Add("PostDrawSkyBox", "ArkDotonHidenDomeCiel", function() CIEL = false end)
-- meme defaut pour tous les rochers des retouches (debris, pics geants de l'explosion : fantomes gris dans le ciel) : dessin saute pendant
-- les passes du ciel (aucun changement dans la vue normale)
if E.RT and E.RT.DessinerRoche and not E.RT._DessinerRocheSansCiel then
    local dessin = E.RT.DessinerRoche
    E.RT._DessinerRocheSansCiel = dessin
    E.RT.DessinerRoche = function(c, f) if CIEL then return end return dessin(c, f) end
end

-- ── coque lisse (quart de sphere epais) : maillage construit une fois, dans le repere de la moitie FERMEE ─────────────────────────────
local function Teinte(l)
    local v = math.Clamp(l, 0, 1) * 255
    return Color(math.min(v * 1.02, 255), math.min(v, 255), math.min(v * 0.97, 255))
end

-- 05/12 (optimisation, Slayn : « plus aucune technique ne doit lag ») : la coque est ecrite directement dans l'IMesh
-- (mesh.Begin(im, ...)), les points de grille dans des tableaux de nombres recycles. Avant : BuildFromTriangles sur ~9 700 tables de
-- sommets (2 Vector chacune) + ~3 400 tables et Color intermediaires PAR MOITIE, ~70 000 objets a l'apparition du dome : le
-- ramasse-miettes finissait son cycle dans la meme image (138 a 168 ms au banc, a chaque lancer). Memes sommets, meme ordre, memes
-- valeurs (materiau UnlitGeneric $vertexcolor : position, couleur, UV ; normales gardees).
local GPX, GPY, GPZ, GNX, GNY, GNZ, GPU, GPV, GPL = {}, {}, {}, {}, {}, {}, {}, {}, {}
local VC, VN = Vector(), Vector()
local function ConstruireCoque(m, s)
    local R, Ri = D.R, D.R - D.EP
    -- lumiere dans le repere local (x = m.X, y = m.Y, z = haut) : vers la lumiere
    local lx, ly, lz = -LUMIERE:Dot(m.X), -LUMIERE:Dot(m.Y), -LUMIERE.z
    local phi0 = (s > 0) and 0 or pi
    local W = NTH + 1
    local NG = (NPHI + 1) * W                     -- points par grille : exterieure 1..NG, interieure NG + 1..2 NG
    for g = 0, 1 do
        local r, dedans = (g == 0) and R or Ri, g == 1
        for i = 0, NPHI do
            for j = 0, NTH do
                local ph = phi0 + i / NPHI * pi
                local th = j / NTH * (pi / 2)
                local nx, ny, nz = cos(th) * cos(ph), cos(th) * sin(ph), sin(th)
                local l
                if dedans then l = 0.3 + 0.2 * max(0, -(nx * lx + ny * ly + nz * lz)) + 0.06 * (1 - nz)
                else l = 0.6 + 0.46 * max(0, nx * lx + ny * ly + nz * lz) + 0.06 * nz end
                local k = g * NG + i * W + j + 1
                GPX[k], GPY[k], GPZ[k] = nx * r, ny * r, nz * r
                GNX[k], GNY[k], GNZ[k] = dedans and -nx or nx, dedans and -ny or ny, dedans and -nz or nz
                GPU[k], GPV[k], GPL[k] = ph * R / TUILE, th * R / TUILE, l
            end
        end
    end
    local sj = s * JOINT
    local function V(k, nx, ny, nz, u, v, l)      -- Teinte(l) en clair (meme calcul)
        local c = math.Clamp(l, 0, 1) * 255
        VC:SetUnpacked(GPX[k], GPY[k] + sj, GPZ[k])
        VN:SetUnpacked(nx, ny, nz)
        mesh.Position(VC)
        mesh.Normal(VN)
        mesh.Color(math.min(c * 1.02, 255), math.min(c, 255), math.min(c * 0.97, 255), 255)
        mesh.TexCoord(0, u, v)
        mesh.AdvanceVertex()
    end
    local function P(k) V(k, GNX[k], GNY[k], GNZ[k], GPU[k], GPV[k], GPL[k]) end
    local im = Mesh()
    mesh.Begin(im, MATERIAL_TRIANGLES, NPHI * NTH * 4 + (2 * NTH + NPHI) * 2)
    for i = 0, NPHI - 1 do
        for j = 0, NTH - 1 do
            local a = i * W + j + 1                 -- (i, j) ; + W : (i + 1, j) ; + 1 : (i, j + 1)
            -- exterieur : (i, j) (i + 1, j) (i + 1, j + 1) (i, j + 1), en 2 triangles a b c / a c d
            P(a) P(a + W) P(a + W + 1) P(a) P(a + W + 1) P(a + 1)
            -- interieur : (i, j) (i, j + 1) (i + 1, j + 1) (i + 1, j)
            local b = NG + a
            P(b) P(b + 1) P(b + W + 1) P(b) P(b + W + 1) P(b + W)
        end
    end
    -- bords nets : tranche du joint (2 demi-cercles du plan y = 0) et tranche du pied (au sol), un peu plus sombres
    for _, ie in ipairs({ 0, NPHI }) do
        for j = 0, NTH - 1 do
            local a, b, c, d = ie * W + j + 1, ie * W + j + 2, NG + ie * W + j + 2, NG + ie * W + j + 1
            for _, k in ipairs({ a, b, c, a, c, d }) do V(k, 0, -s, 0, GPX[k] / TUILE, GPZ[k] / TUILE, 0.42) end
        end
    end
    for i = 0, NPHI - 1 do
        local a, b, c, d = i * W + 1, (i + 1) * W + 1, NG + (i + 1) * W + 1, NG + i * W + 1
        for _, k in ipairs({ a, b, c, a, c, d }) do V(k, 0, 0, -1, GPX[k] / TUILE, GPY[k] / TUILE, 0.38) end
    end
    mesh.End()
    return { s = s, im = im, mat = Matrix() }
end

-- V4 : pendant la sortie du sol et la fermeture, la moitie est un MUR qui sort de terre puis se recourbe (D.PointMur), redessine a chaque
-- image (maillage dynamique) ; une fois fermee, le maillage fixe ci-dessus (quart de sphere lisse)
local function DessinerMur(m, h, lift, c, ecart)
    local s = h.s
    local R, EP = D.R, D.EP
    local L = R * pi / 2
    local lx, ly, lz = -LUMIERE:Dot(m.X), -LUMIERE:Dot(m.Y), -LUMIERE.z
    local phi0 = (s > 0) and 0 or pi
    local NI, NJ = 40, 14
    local P = {}
    local function S(i, j, dedans)
        local ph = i / NI * pi
        local u = j / NJ * L
        local x, y, z, nx, ny, nz = D.PointMur(s, lift, c, ecart, ph, u, dedans and -EP or 0)
        local l
        if dedans then l = 0.3 + 0.2 * max(0, -(nx * lx + ny * ly + nz * lz)) + 0.06 * (1 - nz)
        else l = 0.6 + 0.46 * max(0, nx * lx + ny * ly + nz * lz) + 0.06 * nz end
        return MondeP(m, x, y + s * JOINT, z), (phi0 + ph) * R / TUILE, u / TUILE, Teinte(l)
    end
    local nq = NI * NJ * 2 + NJ * 2 + NI * 2
    mesh.Begin(MATERIAL_QUADS, nq)
    local function V(p, u, v, col)
        mesh.Position(p) mesh.TexCoord(0, u, v) mesh.Color(col.r, col.g, col.b, 255) mesh.AdvanceVertex()
    end
    local function Q(a, b, c_, d) V(a[1], a[2], a[3], a[4]) V(b[1], b[2], b[3], b[4]) V(c_[1], c_[2], c_[3], c_[4]) V(d[1], d[2], d[3], d[4]) end
    local function T4(i, j, dd) return { S(i, j, dd) } end
    for i = 0, NI - 1 do
        for j = 0, NJ - 1 do
            Q(T4(i, j), T4(i + 1, j), T4(i + 1, j + 1), T4(i, j + 1))
            Q(T4(i, j, true), T4(i, j + 1, true), T4(i + 1, j + 1, true), T4(i + 1, j, true))
        end
    end
    local cJ = Teinte(0.42)
    for _, ie in ipairs({ 0, NI }) do              -- tranches des bouts (net)
        for j = 0, NJ - 1 do
            local a, b, c2, d = T4(ie, j), T4(ie, j + 1), T4(ie, j + 1, true), T4(ie, j, true)
            a[4], b[4], c2[4], d[4] = cJ, cJ, cJ, cJ
            Q(a, b, c2, d)
        end
    end
    for _, je in ipairs({ 0, NJ }) do              -- tranche du pied et tranche du haut
        for i = 0, NI - 1 do
            local a, b, c2, d = T4(i, je), T4(i + 1, je), T4(i + 1, je, true), T4(i, je, true)
            a[4], b[4], c2[4], d[4] = cJ, cJ, cJ, cJ
            Q(a, b, c2, d)
        end
    end
    mesh.End()
end

-- matrice monde de la moitie (rotation autour de son bord bas exterieur, soulevement) : meme transformation que D.Point
local function MatriceCoque(m, h, alpha, lift, ecart, centre)
    local s = h.s
    local b = rad(-s * alpha)
    local cb, sb = cos(b), sin(b)
    local hy = centre and 0 or s * D.R              -- V7 : charniere au centre (axe x au sol), sinon au bord bas exterieur
    local X, Y = m.X, m.Y
    local c1 = X                                   -- colonne x
    local c2 = Y * cb + Z * sb                     -- colonne y : Rx (0,1,0) = (0, cb, sb)
    local c3 = Y * (-sb) + Z * cb                  -- colonne z : Rx (0,0,1) = (0, -sb, cb)
    local ty, tz = hy - hy * cb, -hy * sb + lift
    local t = m.s + Y * (ty + s * (ecart or 0)) + Z * tz
    h.mat:SetUnpacked(c1.x, c2.x, c3.x, t.x, c1.y, c2.y, c3.y, t.y, c1.z, c2.z, c3.z, t.z, 0, 0, 0, 1)
end

-- fissures fines qui s'ouvrent pendant le grondement : petits morceaux de sphere (texture de terre fendue) poses sur la coque
local function NouvellesFissures(m)
    m.fiss = {}
    local te = D.T.ferme + m.duree
    local K = D.K or 1
    local nf = math.floor(12 * K ^ 0.8 + 0.5)
    for k = 1, nf do
        local s = (k % 2 == 0) and 1 or -1
        local ph = ((s > 0) and 0 or pi) + math.Rand(0.15, pi - 0.15)
        local th = math.Rand(0.12, 1.15)
        local t0 = D.T.ferme + 0.6 + (k - 1) / nf * (m.duree - 1.2) * math.Rand(0.8, 1.0)
        m.fiss[k] = { s = s, ph = ph, th = th, t0 = t0, t1 = te, taille = math.Rand(260, 420) * K, rot = math.Rand(0, 6.28) }
    end
end

-- Arkaia 04/12 (optimisation) : la grille (N + 1)^2 de chaque fissure est calculee une fois par image (25 points au lieu de 64
-- sommets), sans table ni Vector par sommet (avant : 2 tables et 7 Vector par sommet, ~11 000 objets par image). Memes sommets,
-- dans le meme ordre : meme image.
local NF = 4
local GX, GY, GZ = {}, {}, {}
local VF = Vector()
local function DessinerFissures(m, t, etats)
    if not m.fiss then return end
    local R = D.R + 1.5
    local ms, mX, mY = m.s, m.X, m.Y
    local sx, sy, sz, Xx, Xy, Xz, Yx, Yy, Yz = ms.x, ms.y, ms.z, mX.x, mX.y, mX.z, mY.x, mY.y, mY.z
    render.SetMaterial(MAT_FISS)
    for _, f in ipairs(m.fiss) do
        local k = (t - f.t0) / max(f.t1 - f.t0, 0.1)
        if k > 0 then
            local w = (f.taille * (0.25 + 0.75 * min(k * 1.6, 1))) / R * 0.5
            local e = etats[f.s]
            local cx, cy, cz = cos(f.th) * cos(f.ph), cos(f.th) * sin(f.ph), sin(f.th)
            local ex, ey = -sin(f.ph), cos(f.ph)                                            -- tangente le long du parallele
            local fx, fy, fz = -sin(f.th) * cos(f.ph), -sin(f.th) * sin(f.ph), cos(f.th)    -- tangente vers le sommet
            local cr, sr = cos(f.rot), sin(f.rot)
            local al = 255 * min(k * 4, 1)
            local N = NF
            for i = 0, N do
                for j = 0, N do
                    local a, b = (i / N * 2 - 1) * w, (j / N * 2 - 1) * w
                    local aa, bb = a * cr - b * sr, a * sr + b * cr
                    local px, py, pz = cx + ex * aa + fx * bb, cy + ey * aa + fy * bb, cz + fz * bb
                    local l = sqrt(px * px + py * py + pz * pz)
                    px, py, pz = px / l * R, py / l * R + f.s * JOINT, pz / l * R
                    local x, y, zz = D.Point(f.s, e.alpha, e.lift, px, py, pz)
                    local g = i * (N + 1) + j + 1
                    GX[g], GY[g], GZ[g] = sx + Xx * x + Yx * y, sy + Xy * x + Yy * y, sz + Xz * x + Yz * y + zz   -- MondeP (Z = haut)
                end
            end
            mesh.Begin(MATERIAL_QUADS, N * N)
            for i = 0, N - 1 do
                for j = 0, N - 1 do
                    for c = 1, 4 do
                        local ci = (c == 2 or c == 3) and i + 1 or i
                        local cj = (c >= 3) and j + 1 or j
                        local g = ci * (N + 1) + cj + 1
                        VF:SetUnpacked(GX[g], GY[g], GZ[g])
                        mesh.Position(VF)
                        mesh.TexCoord(0, ci / N, cj / N)
                        mesh.Color(255, 255, 255, al)
                        mesh.AdvanceVertex()
                    end
                end
            end
            mesh.End()
        end
    end
end

-- ── effets (programmes a la creation : sortie, choc, grondement) ────────────────────────────────────────────────────────────────────
local function Effets(m)
    local RT = E.RT
    if not RT then return end
    local T, R = D.T, D.R
    local K = D.K or 1                            -- echelle (rayon / 700) : nombres, tailles et distances des effets
    local K5, K6, K7, K8 = K ^ 0.5, K ^ 0.6, K ^ 0.7, K ^ 0.8
    local s = m.s
    local function A(t, fn) if t <= 0 then fn() else timer.Simple(t, function() if not m.eclate then fn() end end) end end
    local function P(x, y) return MondeP(m, x, y, 0) end
    -- 0 -> monte : le sol tremble et se fend sous toute la zone, cailloux qui sautillent
    RT.Fissures({ pos = s, taille = 900 * K, vie = 14 })
    RT.Secouer(5, T.monte + 0.1, 17)
    for i = 1, math.floor(24 * K7) do
        local an, r = math.Rand(0, 6.283), math.Rand(60, R + 80)
        local pc = s + Vector(cos(an) * r, sin(an) * r, 4)
        if i % 2 == 0 then local a2 = math.Rand(0, 6.283) pc = s + Vector(cos(a2), sin(a2), 0) * (R + math.Rand(-60, 60) * K) + Vector(0, 0, 4) end   -- V7 : sur le cercle ou les moities vont sortir
        A(math.Rand(0, T.monte - 0.1), function()
            RT.Debris({ pos = pc, n = 2, v = 30, haut = 190, emin = 0.1, emax = 0.24, vie = 0.9, r0 = 6, g = 1300 })
        end)
    end
    for i = 1, math.floor(6 * K7) do
        local an = math.Rand(0, 6.283)
        RT.Poussiere({ pos = s + Vector(cos(an), sin(an), 0) * math.Rand(100, R), n = 2, rayon = 40 * K5, taille = 120 * K5, bas = 0.55, vie = 1.1, monte = 12,
                       etale = 30, teinte = TE, retard = math.Rand(0, T.monte - 0.15) })
    end
    -- V7 : les 2 moities sortent de SOUS LA TERRE en tournant autour de la charniere centrale (D.Rotation, D.PointC) : la coque glisse sur la
    -- sphere du dome, la partie visible est un fuseau colle au sol qui perce la terre le long du cercle de base (rayon R). La terre se fend,
    -- se souleve et retombe le long de ce cercle ; des mottes tombent du bord qui monte ; rien n'est pose sur le sol, rien en l'air.
    local nr = math.floor(12 * K8 + 0.5)
    for k2 = 0, nr - 1 do
        local an = (k2 + 0.5) / nr * 2 * pi
        RT.Fissures({ pos = s + Vector(cos(an), sin(an), 0) * R, taille = 520 * K6, vie = 14, retard = math.Rand(0.05, 0.45) })
    end
    A(T.monte, function()
        RT.Fissures({ pos = s, taille = 1700 * K, vie = 14 })
        RT.Secouer(12, 0.5, 22)
        RT.Secouer(7, T.ferme - T.monte, 15, 0.1)
    end)
    -- le bord qui monte (tranche du joint), dans le repere de la moitie fermee : elevation th (0..pi)
    local function Bord(sg, th) return R * cos(th), sg * JOINT, R * sin(th) end
    local tt, k = T.monte + 0.2, 0
    while tt < T.ferme - 0.03 do
        k = k + 1
        local beta = D.Rotation(tt)
        local ouv = max(0, 90 - beta)                 -- degres sortis de terre
        if ouv > 1 then
            local f = min(ouv / 30, 1)
            for _, sg in ipairs({ 1, -1 }) do
                -- percee le long du cercle de base, la ou le fuseau sort (surtout au milieu du fuseau, ph ~ 90 degres)
                for j = 1, math.floor(2 * K7 + 0.5) do
                    local ph = pi / 2 + math.Rand(-1, 1) * (0.35 + 1.0 * f)
                    local nx, ny = cos(ph), sg * sin(ph)
                    local pb = P(nx * (R + 30 * K), ny * (R + 30 * K))
                    local db = m.X * nx + m.Y * ny + Z * 0.9
                    local premier = j == 1
                    A(tt, function()
                        if premier then
                            RT.Debris({ pos = pb + Vector(0, 0, 12), n = 2, v = 190 * K5, vmin = 0.4, haut = 260 * K5, emin = 0.2 * K5, emax = 0.5 * K5, vie = 2.4, r0 = 30 * K5, dir = db, cone = 1.0, g = 1400 })
                        end
                        RT.Poussiere({ pos = pb, n = 1, rayon = 35 * K5, taille = 220 * K6, bas = 0.55, vie = 1.3, monte = 25, etale = 90 * K6, frein = 1.6, teinte = TE })
                    end)
                end
                -- mottes qui tombent du bord qui monte (au-dessus du sol), un peu vers l'exterieur
                for jb = 1, math.floor(K5 + 0.5) do
                    local x, y, z = Bord(sg, math.Rand(0.12, pi - 0.12))
                    local wx, wy, wz = D.PointC(sg, beta, x, y, z)
                    if wz > 50 and math.random() < 0.85 then
                        local pc = P(wx, wy) + Vector(0, 0, wz + 6)
                        local de = m.Y * sg + Z * 0.3
                        A(tt, function()
                            RT.Debris({ pos = pc, n = 1, v = 70 * K5, vmin = 0.3, haut = 30, emin = 0.15 * K5, emax = 0.4 * K5, vie = 2.4, r0 = 10, dir = de, cone = 0.7, g = 1250 })
                        end)
                    end
                end
            end
        end
        tt = tt + 0.08
    end
    -- (29/11 : plus de poussiere dans la fente au claquement : elle restait enfermee dans le dome et cachait les joueurs)
    -- choc : les 2 coques claquent ; poussiere chassee le long du joint (dehors) et au pied, petite onde au sol, eclats
    local te = T.ferme + m.duree
    A(T.ferme, function()
        RT.Secouer(28, 0.45, 25)
        RT.Secouer(10, 1.2, 15, 0.08)
        local nj = math.floor(9 * K8 + 0.5)
        for i = 0, nj - 1 do
            local th = (i + 0.5) / nj * pi
            local x, zz = R * cos(th), R * sin(th)
            RT.Poussiere({ pos = P(x * 1.12, 0), hauteur = zz * 1.12, n = 2, rayon = 50 * K5, taille = 230 * K6, bas = 0, vie = 1.4, monte = 20, etale = 160 * K6, frein = 1.8, teinte = TE })
        end
        RT.Poussiere({ pos = s, n = math.floor(18 * K8), rayon = R + 40 * K, anneau = true, taille = 200 * K6, bas = 0.55, vie = 1.2, monte = 8, etale = 380 * K6, frein = 1.8, teinte = TE })
        RT.OndeS4(s, { r0 = R * 1.02, r1 = R * 2.1, T = 0.6 * K ^ 0.3, w = 70 * K7, h = 120 * K7, ts = 170 * K6, nm = math.floor(48 * K8), kick = 0, f = 0.5 })
        RT.Debris({ pos = P(0, 0) + Vector(0, 0, R + 30), n = math.floor(10 * K7), v = 180 * K5, vmin = 0.4, haut = 200 * K5, emin = 0.1 * K5, emax = 0.25 * K5, vie = 2.4, r0 = 120 * K, g = 1300 })
    end)
    -- grondement : poussiere qui s'echappe par le joint et le pied (dehors, de plus en plus), eclats, sol qui se fend, secousses
    local t, i = T.ferme + 0.3, 0
    while t < te - 0.05 do
        i = i + 1
        local k = (t - T.ferme) / max(te - T.ferme, 0.1)
        local nb = math.floor(((k < 0.35) and 1 or ((k < 0.7) and 2 or 4)) * K7 + 0.5)
        for j = 1, nb do
            local th = math.Rand(0.15, pi - 0.15)
            local surJoint = math.random() < 0.65
            local x, y, zz
            if surJoint then x, y, zz = R * cos(th), 0, R * sin(th)
            else x, y, zz = R * cos(th), (math.random() < 0.5 and 1 or -1) * R * sin(th), 20 end
            A(t + math.Rand(0, 0.08), function()
                RT.Poussiere({ pos = P(x * 1.12, y * 1.12), hauteur = max(zz * 1.12, 40), n = 1, rayon = 1, taille = (110 + 120 * k) * K6, bas = surJoint and 0 or 0.55,
                               vie = 1.0, monte = 30, etale = (40 + 50 * k) * K6, frein = 2.0, teinte = TE })
            end)
        end
        if i % 3 == 0 then
            local th = math.Rand(0.4, pi - 0.4)
            A(t, function() RT.Debris({ pos = P(R * 1.05 * cos(th), 0) + Vector(0, 0, R * 1.05 * sin(th)), n = 3, v = 80 * K5, vmin = 0.3, haut = 80, emin = 0.08 * K5, emax = 0.2 * K5, vie = 1.6, r0 = 20 * K5, g = 1300 }) end)
        end
        if i % 2 == 0 then A(t, function() RT.Secouer(3 + 11 * k, 0.22, 24) end) end
        t = t + 0.32 - 0.2 * k
    end
    -- 29/11 (15 s) : crescendo dans la derniere seconde et demie (jets de poussiere par le joint et le pied, eclats, secousse qui monte)
    A(te - 1.5, function()
        RT.Secouer(10, 1.5, 24)
        for i = 1, math.floor(8 * K7) do
            local th = math.Rand(0.2, pi - 0.2)
            local surJoint = i % 2 == 0
            local x, y, zz
            if surJoint then x, y, zz = R * cos(th), 0, R * sin(th)
            else x, y, zz = R * cos(th), (math.random() < 0.5 and 1 or -1) * R * sin(th), 30 end
            RT.Poussiere({ pos = P(x * 1.1, y * 1.1), hauteur = max(zz * 1.1, 40), n = 2, rayon = 40 * K5, taille = 260 * K6, bas = surJoint and 0 or 0.55,
                           vie = 1.4, monte = 60, etale = 140 * K6, frein = 1.6, teinte = TE, retard = math.Rand(0, 1.2) })
        end
        RT.Debris({ pos = P(0, 0) + Vector(0, 0, R + 20), n = math.floor(8 * K7), v = 160 * K5, vmin = 0.4, haut = 220 * K5, emin = 0.12 * K5, emax = 0.3 * K5, vie = 2.0, r0 = R * 0.5, g = 1300 })
    end)
    for n = 1, 3 do
        local tf = T.ferme + m.duree * n / 4
        A(tf, function() RT.Fissures({ pos = s, taille = (1700 + 500 * n) * K, vie = (te - tf) + 7 }) end)
    end
end

-- ── EXPLOSION DOTON : la coque lisse eclate, pics de terre de partout (centre + sol tout autour), onde, champignon, pluie de debris,
-- cratere herisse et sol fendu qui restent ─────────────────────────────────────────────────────────────────────────────────────────
local function Exploser(m)
    if m.eclate then return end
    m.eclate = true
    local RT = E.RT
    local R = m.R or D.R
    local K = R / 700                             -- echelle (rayon / 700) : pics plus grands et plus nombreux, onde, champignon
    local K5, K6, K7, K8, K9 = K ^ 0.5, K ^ 0.6, K ^ 0.7, K ^ 0.8, K ^ 0.9
    local s = m.s
    if not RT then return end
    RT.Secouer(60, 0.4, 26)
    RT.Secouer(28, 3.2, 16, 0.05)
    RT.Secouer(14, 2.2, 11, 1.3)
    -- eclats de la coque : morceaux de roche projetes depuis toute la surface du dome
    for i = 1, math.floor(56 * K7) do
        local th, ph = math.Rand(0, 2 * pi), math.Rand(0.05, 1.45)
        local dir = Vector(cos(th), sin(th), 0)
        RT.Debris({ pos = s + dir * (R * cos(ph)) + Z * (R * sin(ph)), n = 1, v = math.Rand(500, 1100) * K5, vmin = 0.7, haut = math.Rand(500, 1200) * K5,
                    emin = 2.0 * K5, emax = 4.2 * K5, vie = 5.2, r0 = 1, dir = dir, cone = 0.25, g = 1500 })
    end
    -- pics : depuis le centre (geants), puis du sol tout autour portes par l'onde ; aucun pic dans une colonne de 330 u autour du lanceur
    local function Sauf(e)
        if not (e and e.P and m.lanceur) then return e end
        for _, d in ipairs(e.P) do
            if IsValid(d.c) then
                local a, b = d.base, d.base + d.dir * d.len
                local ab = b - a
                for _, hz in ipairs({ 60, 260, 460 }) do
                    local L0 = m.lanceur + Vector(0, 0, hz)
                    local k = math.Clamp((L0 - a):Dot(ab) / math.max(ab:LengthSqr(), 1), 0, 1)
                    if (a + ab * k - L0):Length() < 330 * K6 then d.c:Remove() break end      -- 29/11 grand dome : zone libre ~520 u (pics plus gros)
                end
            end
        end
        return e
    end
    -- taille 1 500 (K ~ 2,1) : ~290 pics (164 a 700), plus longs et plus epais ; les 2 couronnes du bord sont ramenees a 2,9 R et 3,6 R
    -- (au lieu de 3,4 R et 4,6 R : a 1 500 elles partiraient a 7 000 u)
    Sauf(RT.Couronne(s, { n = math.floor(34 * K6), rmin = 60 * K, rmax = 320 * K, lmin = 800 * K8, lmax = 1500 * K8, emin = 140 * K8, emax = 240 * K8,
                          elmin = 30 * K6, elmax = 84 * K6, mont = 0.09, fin = 5.6 }))
    Sauf(RT.Couronne(s, { n = math.floor(42 * K9), rmin = R * 1.0, rmax = R * 1.8, lmin = 550 * K8, lmax = 1000 * K8, emin = 95 * K7, emax = 165 * K7,
                          elmin = 30 * K6, elmax = 70 * K6, mont = 0.1, v = 2600 * K5, fin = 5.3 }))
    Sauf(RT.Couronne(s, { n = math.floor(52 * K8), rmin = R * 1.8, rmax = R * 2.9, lmin = 320 * K7, lmax = 650 * K7, emin = 60 * K6, emax = 110 * K6,
                          elmin = 25 * K5, elmax = 68 * K5, mont = 0.12, v = 2600 * K5, fin = 5.0 }))
    Sauf(RT.Couronne(s, { n = math.floor(36 * K6), rmin = R * 2.9, rmax = R * 3.6, lmin = 180 * K6, lmax = 380 * K6, emin = 40 * K5, emax = 70 * K5,
                          elmin = 25 * K5, elmax = 62 * K5, mont = 0.12, v = 2600 * K5, fin = 4.6 }))
    RT.OndeS4(s, { r0 = R * 0.9, r1 = 3400 * K8, T = 1.15 * K ^ 0.3, w = 260 * K7, h = 520 * K7, ts = 520 * K6, nm = math.floor(84 * K7), kick = 4 })
    RT.OndeS4(s, { r0 = R * 0.7, r1 = 2500 * K8, T = 1.4 * K ^ 0.3, w = 160 * K7, h = 320 * K7, ts = 360 * K6, nm = math.floor(60 * K7), kick = 0, f = 0.6, retard = 0.3 })
    RT.Debris({ pos = s + Vector(0, 0, 100), n = math.floor(60 * K6), v = 1500 * K5, vmin = 0.3, haut = 2600 * K5, emin = 0.4 * K5, emax = 0.9 * K5, vie = 4.6, r0 = R * 0.4, g = 1400 })
    RT.Debris({ pos = s + Vector(0, 0, 40), n = math.floor(10 * K6), v = 140 * K5, vmin = 0.3, haut = 300 * K5, emin = 2.6 * K5, emax = 4.2 * K5, vie = 6.0, r0 = R * 0.35, g = 1500 })
    RT.Fissures({ pos = s, taille = R * 2.6, vie = 10 })
    RT.Fissures({ pos = s, taille = R * 5.0, vie = 10 })
    RT.Fissures({ pos = s, taille = R * 7.5, vie = 10 })
    RT.Colonne({ pos = s, n = 10, base = 420 * K8, pas = 300 * K8, taille = 1050 * K7, vie = 4.0, vz = 1250 * K6, monte = 150, frein = 1.4, teinte = TE4, retard = 0.05 })
    RT.Poussiere({ pos = s, n = 16, rayon = 320 * K, anneau = true, hauteur = 3000 * K8, taille = 1200 * K7, bas = 0, vie = 3.8, monte = 50, etale = 900 * K7, frein = 1.2, teinte = TE4, retard = 0.4 })
    RT.Poussiere({ pos = s, n = math.floor(22 * K8), rayon = R * 1.1, anneau = true, taille = 520 * K6, bas = 0.55, vie = 3.4, monte = 45, etale = 1300 * K7, frein = 1.0, teinte = TE4, retard = 0.08 })
end

-- ── dome ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────
local function Retirer(m)
    for _, h in ipairs(m.moities or {}) do if h.im then h.im:Destroy() h.im = nil end end
    m.moities = {}
end

local function NouveauDome(pos, yaw, duree, t0)
    local s = O.Sol(pos)
    local a = Angle(0, yaw, 0)
    -- 18/12 : t0 = heure de pose (serveur) quand l'image est refaite pour un joueur arrive apres la pose (ark_doton_dome)
    local tard = t0 and CurTime() - t0 >= D.T.ferme
    local m = { t0 = t0 or CurTime(), s = s, yaw = yaw, X = a:Forward(), Y = -a:Right(), id = math.random(1, 1e6),
                duree = (duree and duree >= 1) and duree or D.Duree() }
    Taille()
    m.R = D.R
    m.moities = { ConstruireCoque(m, 1), ConstruireCoque(m, -1) }
    NouvellesFissures(m)
    if not tard then Effets(m) end      -- arrive apres la pose : pas de sortie du sol rejouee
    -- explosion de secours si le message du serveur ne vient pas (hors PVS au mauvais moment)
    timer.Simple(math.max(0, m.t0 + D.T.ferme + m.duree + 0.6 - CurTime()), function() if not m.eclate and m.moities then Exploser(m) end end)
    DOMES[#DOMES + 1] = m
    H.Derniere = m
    return m
end

hook.Add("PostDrawOpaqueRenderables", "ArkDotonHidenDome", function(prof, ciel, ciel3d)
    if prof or ciel3d or (ciel and render.GetRenderTarget()) or #DOMES == 0 then return end
    local now = CurTime()
    for i = #DOMES, 1, -1 do
        local m = DOMES[i]
        local t = now - m.t0
        if t > D.T.ferme + m.duree + 6 then
            Retirer(m)
            table.remove(DOMES, i)
        elseif not m.eclate and t >= D.T.monte - 0.05 then
            local ok, err = pcall(function()
                local te = D.T.ferme + m.duree
                local etats = {}
                render.SetMaterial(MAT_LISSE)
                if t < D.T.ferme then
                    -- V7 : les 2 moities sortent de sous la terre en tournant autour de la charniere centrale, jusqu'au claquement
                    local beta = D.Rotation(t)
                    for _, h in ipairs(m.moities) do
                        MatriceCoque(m, h, beta, 0, 0, true)
                        render.SetMaterial(MAT_LISSE)
                        cam.PushModelMatrix(h.mat)
                        h.im:Draw()
                        cam.PopModelMatrix()
                    end
                else
                    for _, h in ipairs(m.moities) do
                        local _, alpha = D.Moitie(t, h.s, te)
                        etats[h.s] = { lift = 0, alpha = alpha }
                        MatriceCoque(m, h, alpha, 0)
                        render.SetMaterial(MAT_LISSE)
                        cam.PushModelMatrix(h.mat)
                        h.im:Draw()
                        cam.PopModelMatrix()
                    end
                    DessinerFissures(m, t, etats)
                end
                if E.RT and E.RT.OmbreMur then
                    E.RT.OmbreMur("hiden_dome_" .. m.id, m.s, m.X, D.R * 2.2, D.R * 2.2, 0.7 * D.Lisse(D.T.ouvert, D.T.ferme, t))
                end
            end)
            if not ok then
                ErrorNoHalt("[ArkDoton Hiden dome] " .. tostring(err) .. "\n")
                Retirer(m)
                table.remove(DOMES, i)
            end
        end
    end
end)

hook.Add("PostCleanupMap", "ArkDotonHidenDome", function()
    for i = #DOMES, 1, -1 do Retirer(DOMES[i]) DOMES[i] = nil end
end)

local function Proche(pos)
    local best, bd
    for _, m in ipairs(DOMES) do
        local d = (m.s - pos):Length2D()
        if not m.eclate and d < 200 and (not bd or d < bd) then best, bd = m, d end
    end
    return best
end

function D.Creer(pos, yaw, duree, t0) return NouveauDome(pos, yaw or 0, duree, t0) end
E.FX_LUA["arkaia_doton_hiden_dome"] = function(pos, ang, cp1) NouveauDome(pos, ang and ang.y or 0, cp1) end
E.FX_LUA["arkaia_doton_hiden_dome_lanceur"] = function(pos)
    local best, bd
    for _, m in ipairs(DOMES) do
        local d = (m.s - pos):Length2D()
        if not m.eclate and (not bd or d < bd) then best, bd = m, d end
    end
    if best then best.lanceur = Vector(pos) end
end
E.FX_LUA["arkaia_doton_hiden_dome_explo"] = function(pos)
    local m = Proche(pos)
    if m then Exploser(m) end
end

