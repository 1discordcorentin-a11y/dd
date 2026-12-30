-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_katon_kt/cl_feu_ref.lua
-- cl_feu_ref.lua (27/11/2026) : BRIQUE DE FEU COMMUNE du Katon (client). Toshi : « genre sa comme feux » (reference Roblox VFX Basics :
-- Simple Fire) puis « faut en faire plusieur forme etc sa s adapte le feux avec la tech » et « travaille le bien ».
-- MATIERE unique (celle de la reference) : masse DENSE et pleine de bouffees rondes peintes (feuref_bouffee, gen_tex_feuref.py), dessinee en
-- COUCHES empilees sur toute la masse a la fois (comme un champ de chaleur) : lisere rouge (la plus large) > orange sature > jaune peint >
-- coeur creme ADDITIF (les recouvrements saturent vers le blanc). Chaque bouffee a une CHALEUR h (1 = neuve, 0 = morte) : en refroidissant
-- elle perd d'abord son coeur puis son jaune -> les bouts qui s'echappent finissent orange puis rouges (volutes qui se detachent, comme la
-- reference), jamais de fumee grise. + petites braises, lueur douce (additif). Rien n'est simule : tout est fonction du temps (sans etat).
-- FORMES (elles ajoutent des bouffees a un groupe ; un groupe = une masse, dessinee d'un coup) :
--   FR.Boule(G, o)     boule qui roule sur elle-meme (+ trainee si o.Pos(tb) donne la position passee)
--   FR.Jet(G, o)       flux continu d'un point a un autre (chemin o.P(s)), plein, qui s'etale a l'arrivee
--   FR.Colonne(G, o)   colonne qui monte          FR.Mur(G, o) mur / nappe dressee le long d'un segment
--   FR.Vague(G, o)     vague qui deferle           FR.Personne(G, o) feu pose sur une personne (l'enveloppe)
--   FR.Flaque(G, o)    flaque de feu au sol        FR.Braises(G, o) / FR.Lueur(G, x, y, z, taille, k)
-- API : local FR = ARK_KATON_KT.FEUREF ; local G = FR.Groupe() ; FR.Colonne(G, {...}) ... ; FR.Dessiner(G) (dans un rendu translucide).
local S = ARK_KATON_KT
local FR = S.FEUREF or {}
S.FEUREF = FR
local sqrt, sin, cos, floor, ceil, min, max, abs, exp, pi = math.sqrt, math.sin, math.cos, math.floor, math.ceil, math.min, math.max, math.abs, math.exp, math.pi
local TAU = 2 * pi
local DOS = "slayn/arkaia/arkaia_katon/feuref/"
local DOS2 = "slayn/arkaia/arkaia_katon/fst/"
local M_B, M_BA, M_L = Material(DOS .. "feuref_bouffee"), Material(DOS .. "feuref_bouffee_add"), Material(DOS .. "feuref_lueur")
local M_D, M_DA = Material(DOS .. "feuref_doux"), Material(DOS .. "feuref_doux_add")
local M_M = Material(DOS .. "feuref_marbre")
local M_C = Material(DOS .. "feuref_chaleur")
-- 27/11 CHAMP DE CHALEUR (relecture : « tas de bulles », « contour sur chaque boule ») : toutes les bouffees d'une masse sont additionnees
-- en CHALEUR (bouffees tres douces, chaleur peinte = marbrures), puis UNE rampe de couleur pour toute la masse : une seule silhouette
-- lisse, frange rouge fine > orange > jaune > coeur creme la ou la chaleur sature. Couleurs en lineaire (le jeu melange en lineaire) :
-- R = 10 x H, V = 1,4 x (H - 0,04), B = 1,2 x (H - 0,9) ; couverture 1 - (1 - 4 (H - 0,05))^10 (frange franche, jamais rose ni grise) : un peu de chaleur ne grise jamais le fond.
FR.MODE = FR.MODE or "flipbook"
FR.RAMPE = FR.RAMPE or { tr = 0.0, tc = 0.05, gc = 5, tg = 0.1, tb = 0.93, cov = 10,
    n = { { 255, 255, 255 }, { 255, 128, 51 }, { 255, 0, 0 }, { 255, 0, 0 }, { 255, 0, 0 }, { 255, 0, 0 }, { 255, 0, 0 }, { 255, 0, 0 }, { 255, 0, 0 }, { 255, 0, 0 } } }
FR.POIDS = FR.POIDS or { 0.02, 0.3 }         -- chaleur d'une bouffee : base + x chaleur propre
FR.MARBRE = FR.MARBRE or 0.26            -- force des marbrures (chaleur retiree)
local V1 = Vector()
local function H(i, k) local x = sin(i * 12.9898 + (k or 0) * 78.233 + 3.1) * 43758.5453 return x - floor(x) end
FR.H = H
local UP = { 0, 0, 1 }
local function Lis(a, b, x) local t = (x - a) / (b - a) if t < 0 then t = 0 elseif t > 1 then t = 1 end return t * t * (3 - 2 * t) end

-- couches : seuil de chaleur, echelle, couleur (sRGB, multiplie la texture peinte), opacite, additif
FR.COUCHES = FR.COUCHES or {
    { h = 0.00, e = 1.22, c = { 255, 104, 18 }, a = 0.12, doux = true },  -- halo orange doux autour de la masse (deborde, visible sur le ciel)
    { h = 0.00, e = 1.05, c = { 222, 56, 18 }, a = 0.8, doux = true },  -- frange rouge-orange DOUCE (pas de trait)
    { h = 0.08, e = 0.93, c = { 255, 124, 6 }, a = 1.0 },             -- orange sature (bord de la masse)
    { h = 0.22, e = 1.00, c = { 255, 255, 255 }, a = 1.0, doux = true },  -- jaune peint, bord fondu : les recouvrements remplissent (pas de plis)
    { h = 0.62, e = 0.58, c = { 255, 255, 255 }, a = 0.4, marbre = true, une_sur = 2 },  -- marbrures orange fonce qui tournent dans le coeur
    { h = 0.55, e = 0.64, c = { 255, 214, 110 }, a = 0.9, add = true, doux = true },   -- coeur qui sature (additif : jaune -> jaune presque blanc)
}
FR.LUEUR = FR.LUEUR or { 255, 120, 28 }

function FR.Groupe(dc, k) return { b = {}, br = {}, lu = {}, dc = dc or 0, k = k or 1 } end      -- k : intensite de la masse (emissif)
-- bouffee : position, rayon exterieur, rotation, variante (0-3), chaleur, alpha, [sol = posee a plat au sol]
FR.ECH = FR.ECH or 1.55            -- rayon du quad / rayon de la bouffee visible (la bouffee peinte occupe ~70 % de sa case)
local function B(G, x, y, z, r, rot, var, h, a, sol, et, dir)
    r = r * (sol and 1 or FR.ECH)
    if r < 0.3 or h <= 0 or a <= 0.01 then return end
    local L = G.b
    a = a * (h < 0.45 and (h / 0.45) ^ 2.5 or 1)          -- les bouts froids s'eteignent (jamais de trainee grise)
    L[#L + 1] = { x, y, z, r * (dir and 1.3 or 1), rot, var % 4, h > 1 and 1 or h, a > 1 and 1 or a, sol, [17] = et, [18] = dir }
end
FR.Bouffee = B
-- naissances regulieres (sans etat) : bouffees nees a tb = i / debit dans [t0, t1], vivantes a l'instant t (age < vie)
local function Naissances(t, debit, vie, t0, t1, fn)
    if FR.MODE == "stylise" and FR.STY then debit = debit * (FR.STY.dens or 1) end      -- feu stylise : moins de langues, plus grandes
    if FR.MODE == "stylise2" and FR.STY2 and not FR.NAIS_BRUT then debit = debit * (FR.STY2.dens or 1) end
    if FR.MODE == "flipbook" and FR.STY3 and not FR.NAIS_BRUT then debit = debit * (FR.STY3.dens or 1) end
    local i0 = max(ceil((t - vie) * debit), ceil(t0 * debit))
    local i1 = min(floor(t * debit), floor(t1 * debit))
    for i = i0, i1 do fn(i, t - i / debit, i / debit) end
end
FR.Naissances = Naissances

-- ================================================================== dessin
local CX, CY, CZ = 0, 0, 0
local function Base(px, py, pz)
    local fx, fy, fz = px - CX, py - CY, pz - CZ
    local l = 1 / (sqrt(fx * fx + fy * fy + fz * fz) + 1e-6)
    fx, fy, fz = fx * l, fy * l, fz * l
    local rx, ry = fy, -fx
    l = 1 / (sqrt(rx * rx + ry * ry) + 1e-6)
    rx, ry = rx * l, ry * l
    return rx, ry, 0, ry * fz, -rx * fz, rx * fy - ry * fx, fx, fy, fz
end
local UV = { { 0, 0 }, { 0.5, 0 }, { 0, 0.5 }, { 0.5, 0.5 } }
local function Quads(L, n, cr, cg, cb, ca)
    for q = 1, n do
        local s = L[q]
        local x, y, z, w, ro = s[1], s[2], s[3], s[4], s[5]
        local rx, ry, rz, ux, uy, uz
        if s[9] then
            rx, ry, rz, ux, uy, uz = 1, 0, 0, 0, 1, 0                     -- a plat sur le sol
        else
            rx, ry, rz, ux, uy, uz = s[10], s[11], s[12], s[13], s[14], s[15]
        end
        local c, sn = cos(ro), sin(ro)
        local et = s[17] or 1
        local wa, wb = w / sqrt(et), w * et
        local ax, ay, az = (rx * c + ux * sn) * wa, (ry * c + uy * sn) * wa, (rz * c + uz * sn) * wa
        local bx, by, bz = (ux * c - rx * sn) * wb, (uy * c - ry * sn) * wb, (uz * c - rz * sn) * wb
        local uv = UV[s[6] + 1]
        local u0, v0 = uv[1] + 0.002, uv[2] + 0.002
        local u1, v1 = uv[1] + 0.498, uv[2] + 0.498
        local fi = s[22]
        if fi then
            local cu, cv = (fi % 4) * 0.25, floor(fi / 4) * 0.25
            u0, v0, u1, v1 = cu + 0.002, cv + 0.002, cu + 0.248, cv + 0.248
        end
        if s[21] then u0, u1 = u1, u0 end
        local al = ca * (s[16] or 1)
        V1:SetUnpacked(x - ax + bx, y - ay + by, z - az + bz) mesh.Position(V1) mesh.TexCoord(0, u0, v0) mesh.Color(cr, cg, cb, al) mesh.AdvanceVertex()
        V1:SetUnpacked(x + ax + bx, y + ay + by, z + az + bz) mesh.Position(V1) mesh.TexCoord(0, u1, v0) mesh.Color(cr, cg, cb, al) mesh.AdvanceVertex()
        V1:SetUnpacked(x + ax - bx, y + ay - by, z + az - bz) mesh.Position(V1) mesh.TexCoord(0, u1, v1) mesh.Color(cr, cg, cb, al) mesh.AdvanceVertex()
        V1:SetUnpacked(x - ax - bx, y - ay - by, z - az - bz) mesh.Position(V1) mesh.TexCoord(0, u0, v1) mesh.Color(cr, cg, cb, al) mesh.AdvanceVertex()
    end
end
local TMP = {}
local function Champ(L, n)
    -- chaleur additive de toutes les bouffees (une seule masse), puis rampe (FR.ChampJeu en jeu, jumeau ARK_MOCK_FEU hors jeu)
    local P1, P2 = FR.POIDS[1], FR.POIDS[2]
    local function Chaleur()
        render.SetMaterial(M_C)
        local i0 = 0
        while i0 < n do
            local nb = min(4000, n - i0)
            mesh.Begin(MATERIAL_QUADS, nb)
            for j = i0 + 1, i0 + nb do
                local s = L[j]
                local w = (P1 + P2 * s[7]) * s[8]
                local o = TMP[1] or {}
                TMP[1] = o
                for q = 1, 15 do o[q] = s[q] end
                o[16], o[17] = 1, s[17]
                local c = 255 * (w > 1 and 1 or w)
                Quads(TMP, 1, c, c, c, 255)
            end
            mesh.End()
            i0 = i0 + nb
        end
        -- MARBRURES : la chaleur est creusee (soustraction) par des taches qui tournent dans les bouffees chaudes : remous orange dans
        -- le jaune, meme la ou la masse sature
        local m = 0
        for j = 1, n do if L[j][7] > 0.6 and j % 5 == 0 then m = m + 1 end end
        if m > 0 and FR.MARBRE > 0 then
            render.SetMaterial(M_M)
            render.OverrideBlend(true, BLEND_ONE, BLEND_ONE, BLENDFUNC_REVERSE_SUBTRACT)
            mesh.Begin(MATERIAL_QUADS, m)
            for j = 1, n do
                local s = L[j]
                if s[7] > 0.6 and j % 5 == 0 then
                    local o = TMP[1] or {}
                    TMP[1] = o
                    for q = 1, 15 do o[q] = s[q] end
                    o[4] = s[4] * 1.15
                    o[5] = -s[5] * 1.7 + 1.3
                    o[16], o[17] = 1, nil
                    local c = 255 * FR.MARBRE * s[8]
                    Quads(TMP, 1, c, c, c, 255)
                end
            end
            mesh.End()
            render.OverrideBlend(false)
        end
    end
    if ARK_MOCK_FEU then ARK_MOCK_FEU(Chaleur, FR.RAMPE) elseif FR.ChampJeu then FR.ChampJeu(Chaleur, FR.RAMPE) end
end
-- ================================================================== mode « hdr » (27/11, relectures : « vectoriel / plat », « pas de lueur »,
-- « pas de coeur qui sature ») : la chaleur des bouffees est dessinee comme EMISSIF additif dans le CHAMP HDR de cl_fireball.lua (meme
-- chaine que la boule Fire Ball validee : tonemapper d'Unreal + halo a 3 niveaux, dessine dans l'image du jeu : compatible anticrenelage).
-- Teinte (vert / rouge = FR.VERT) choisie sur la table du tonemapper : rouge (E ~0,03) > orange (0,1-0,2) > JAUNE sature (0,4-0,8) > creme
-- (1,6-3). Porteur FB invisible (garde la chaine active) ; dessin par cl_fbx_d.lua (X.Dessous). Hors jeu : FR.ChampFB surcharge.
FR.E = FR.E or 0.14                -- emissif max d'une bouffee (les recouvrements montent vers le creme)
FR.VERT = FR.VERT or 0.15
FR.COUV = FR.COUV or 0.16                -- couverture : suit l'emissif (la frange sombre reste transparente)
local M_CA = Material(DOS .. "feuref_chaleur")
local M_LG = Material(DOS .. "feuref_langue")     -- chaleur en forme de FLAMME (pointes dechirees), orientee par la bouffee (s[18])
local PORTEUR
function FR.Porteur()
    local FB = S.FBX
    if not FB or not FB.Projectile then return end
    if not PORTEUR or not PORTEUR.vivant then PORTEUR = FB.Projectile({ pos = Vector(0, 0, -30000), dir = Vector(0, 0, 1), ech = 0.01, graine = 3 }) end
    PORTEUR.t = -1e9
    for _, Lp in ipairs({ PORTEUR.ruban, PORTEUR.fb, PORTEUR.fb1, PORTEUR.et }) do if Lp then for q = #Lp, 1, -1 do Lp[q] = nil end end end
    FR.VU = CurTime()
end
if hook and hook.Add then
    hook.Add("Think", "ArkKatonFeuRef_Porteur", function()
        if PORTEUR and CurTime() - (FR.VU or 0) > 0.25 and S.FBX then S.FBX.Fin(PORTEUR) PORTEUR = nil end
    end)
end
local function EncL(v) if v <= 0 then return 0 end if v >= 1 then return 255 end return 255 * v ^ (1 / 2.2) end
local M_FC, M_CR = Material(DOS2 .. "fst_chaleur"), Material(DOS2 .. "fst_croissant")
FR.STY2 = FR.STY2 or { E = 0.4, dens = 0.32, taille = 2.0, cro = 1 }
local function ChampHDR(L, n, kg)
    local FB = S.FBX
    local K, KG = FB and FB.K or 3, FB and FB.KG or 0.5
    local E, VE, CO = FR.E * (kg or 1), FR.VERT, FR.COUV
    local P1, P2 = FR.POIDS[1], FR.POIDS[2]
    local function Dessin()
        local X = S.FBXD
        local Enc = X and X.Enc or EncL
        if FR.MODE == "stylise2" then
            -- langues a bords durs (emissif additif : les recouvrements saturent au creme a la base)
            local E2 = FR.STY2.E * (kg or 1)
            render.SetMaterial(M_FC)
            mesh.Begin(MATERIAL_QUADS, n)
            for j = 1, n do
                local s = L[j]
                local er = s[20] and 0.6 * s[8] or E2 * (0.22 + 0.78 * s[7] ^ 1.2) * s[8]
                local o = TMP[1] or {}
                TMP[1] = o
                for q = 1, 15 do o[q] = s[q] end
                o[16], o[17], o[21] = 1, s[17], s[21]
                Quads(TMP, 1, Enc(er / K), Enc(er * VE / KG), 255 * min(1, 0.9 * s[8]), 255)
            end
            mesh.End()
            -- grandes DECOUPES EN CROISSANT a l'interieur de la masse (emissif bas, melange « over ») : trous orange-rouge sombre
            local m = 0
            for j = 1, n do if L[j][7] > 0.45 and j % 4 == 1 and not L[j][20] then m = m + 1 end end
            if m > 0 then
                render.SetMaterial(M_CR)
                mesh.Begin(MATERIAL_QUADS, m)
                local ec = 0.045
                for j = 1, n do
                    local s = L[j]
                    if s[7] > 0.45 and j % 4 == 1 and not s[20] then
                        local o = TMP[1] or {}
                        TMP[1] = o
                        for q = 1, 15 do o[q] = s[q] end
                        o[4] = s[4] * 0.55
                        o[3] = s[3] + s[4] * 0.12
                        o[16], o[17], o[21] = 1, nil, s[21]
                        Quads(TMP, 1, Enc(ec / K), Enc(ec * VE / KG), 255, 255 * min(1, FR.STY2.cro * s[8]))
                    end
                end
                mesh.End()
            end
            return
        end
        for passe = 1, 2 do
            local m = 0
            for j = 1, n do if (L[j][18] ~= nil) == (passe == 2) then m = m + 1 end end
            if m > 0 then
                render.SetMaterial(passe == 2 and M_LG or M_CA)
                mesh.Begin(MATERIAL_QUADS, m)
                for j = 1, n do
                    local s = L[j]
                    if (s[18] ~= nil) == (passe == 2) then
                        local w = (P1 + P2 * s[7]) / (P1 + P2) * s[8]
                        local er = s[20] and 0.55 * s[8] or E * w            -- braise : point jaune-orange lumineux
                        local o = TMP[1] or {}
                        TMP[1] = o
                        for q = 1, 15 do o[q] = s[q] end
                        o[16], o[17] = 1, s[17]
                        Quads(TMP, 1, Enc(er / K), Enc(er * VE / KG), 255 * min(1, CO * w), 255)
                    end
                end
                mesh.End()
            end
        end
        -- MARBRURES : taches orange (emissif plus bas, melange « over ») qui tournent dans le coeur des bouffees chaudes
        local m = 0
        for j = 1, n do if L[j][7] > 0.7 and j % 3 == 0 and not L[j][9] and not L[j][18] then m = m + 1 end end
        if m > 0 and FR.MARBRE > 0 then
            render.SetMaterial(M_M)
            mesh.Begin(MATERIAL_QUADS, m)
            local eo = 0.13 * E / 0.14
            for j = 1, n do
                local s = L[j]
                if s[7] > 0.7 and j % 3 == 0 and not s[9] and not s[18] then
                    local o = TMP[1] or {}
                    TMP[1] = o
                    for q = 1, 15 do o[q] = s[q] end
                    o[4] = s[4] * 0.7
                    o[5] = -s[5] * 1.7 + 1.3
                    o[16], o[17] = 1, nil
                    Quads(TMP, 1, Enc(eo / K), Enc(eo * VE / KG), 255 * CO, 255 * min(1, FR.MARBRE * 2.2) * s[8])
                end
            end
            mesh.End()
        end
    end
    if FR.ChampFB then FR.ChampFB(Dessin) return end
    local X = S.FBXD
    if not X or not FB then return end
    X.Brancher()
    FR.Porteur()
    X.Dessous(Dessin)
end
-- ================================================================== mode STYLISE (27/11, 2e reference de Toshi : Roblox Stylized Fire, le
-- feu ORANGE) : chaque bouffee est une LANGUE de flamme peinte a BORDS DURS (fst_langue : bas blanc-creme > jaune > orange, lisere
-- orange-rouge, decoupes en croissant), pointe vers le haut (ou a l'oppose du mouvement), qui se tord (balancement, image qui change 10 fois
-- par seconde, miroir) ; teinte qui refroidit vers l'orange avec l'age ; coeur additif ; lueur douce ; FUMEE NOIRE stylisee (fst_fumee,
-- silhouettes decoupees) qui monte au-dessus ; braises ; lueur chaude posee au sol. Dessin direct dans la scene (sans champ).
local M_SL, M_SLA, M_SF = Material(DOS2 .. "fst_langue"), Material(DOS2 .. "fst_langue_add"), Material(DOS2 .. "fst_fumee")
FR.STY = FR.STY or { taille = 1.7, coeur = 0.7, lueur = 0.42, froid = { 255, 120, 40 }, dens = 0.4 }
local function Fumees(F)
    if #F == 0 then return end
    for _, s in ipairs(F) do
        local dx, dy, dz = s[1] - CX, s[2] - CY, s[3] - CZ
        s.d2 = dx * dx + dy * dy + dz * dz
        local rx, ry, rz, ux, uy, uz = Base(s[1], s[2], s[3])
        s[10], s[11], s[12], s[13], s[14], s[15] = rx, ry, rz, ux, uy, uz
        s[16] = s[8]
    end
    table.sort(F, function(a, b) return a.d2 > b.d2 end)
    render.SetMaterial(FR.FUMEE_MAT or M_SF)
    mesh.Begin(MATERIAL_QUADS, #F)
    Quads(F, #F, 255, 255, 255, 255)
    mesh.End()
end
local function Stylise(G, L, n)
    local now = CurTime()
    local ST = FR.STY
    for _, s in ipairs(L) do
        local rx, ry, rz, ux, uy, uz = Base(s[1], s[2], s[3])
        s[10], s[11], s[12], s[13], s[14], s[15] = rx, ry, rz, ux, uy, uz
        local D = s[18] or UP
        local hs = s[1] * 0.031 + s[2] * 0.047 + s[3] * 0.013
        s[5] = math.atan2(-(D[1] * rx + D[2] * ry + D[3] * rz), D[1] * ux + D[2] * uy + D[3] * uz) + 0.42 * sin(now * 6.5 + hs * 7) + 0.25 * sin(hs * 13)
        local fr = floor(now * 10 + hs * 3)
        s[6] = (s[6] + fr) % 4
        s[21] = (fr + floor(hs)) % 2 == 1                                  -- miroir une image sur deux : la langue se tord
        s[4] = s[4] * ST.taille * (0.35 + 0.65 * s[8])                -- feu stylise : les bouts froids RETRECISSENT (jamais translucides)
        s[8] = min(1, s[8] * 2.5)
        local dx, dy, dz = s[1] - CX, s[2] - CY, s[3] - CZ
        s.d2 = dx * dx + dy * dy + dz * dz
        local dc = (G.dc or 0) * s[4]
        if dc > 0 and not s[9] then
            local l = sqrt(s.d2) + 1e-6
            s[1], s[2], s[3] = s[1] - dx / l * dc, s[2] - dy / l * dc, s[3] - dz / l * dc
        end
    end
    table.sort(L, function(a, b) return a.d2 > b.d2 end)
    -- lueur douce derriere (bloom), sur 1 langue chaude sur 3
    local LU = G.lu
    for j = 1, n, 3 do
        local s = L[j]
        if s[7] > 0.3 then LU[#LU + 1] = { s[1], s[2], s[3], s[4] * 3.6, ST.lueur * s[7] * s[8] } end
    end
    -- langues (translucides, bords durs), teinte qui refroidit vers l'orange
    render.SetMaterial(M_SL)
    mesh.Begin(MATERIAL_QUADS, n)
    for j = 1, n do
        local s = L[j]
        local h = s[7] ^ 0.8
        local c = ST.froid
        local cr, cg, cb = c[1] + (255 - c[1]) * h, c[2] + (255 - c[2]) * h, c[3] + (255 - c[3]) * h
        local o = TMP[1] or {}
        TMP[1] = o
        for q = 1, 15 do o[q] = s[q] end
        o[16], o[17], o[21] = s[8], s[17], s[21]
        Quads(TMP, 1, cr, cg, cb, 255)
    end
    mesh.End()
    -- coeur lumineux (additif, meme forme) sur les langues chaudes
    local m = 0
    for j = 1, n do if L[j][7] > 0.6 then m = m + 1 end end
    if m > 0 then
        render.SetMaterial(M_SLA)
        mesh.Begin(MATERIAL_QUADS, m)
        for j = 1, n do
            local s = L[j]
            if s[7] > 0.6 then
                local k = ST.coeur * (s[7] - 0.6) / 0.4 * s[8]
                local o = TMP[1] or {}
                TMP[1] = o
                for q = 1, 15 do o[q] = s[q] end
                o[16], o[17], o[21] = 1, s[17], s[21]
                Quads(TMP, 1, 255 * k, 226 * k, 170 * k, 255)
            end
        end
        mesh.End()
    end
end
-- FUMEE noire stylisee qui monte : o = { x, y, z, R (zone de naissance), Hb (montee), taille, t, g, debit, k, t0, t1, Lx, Ly }
function FR.Fumee(G, o)
    local t, g = o.t, o.g or 1
    local vie = o.vie or 1.2
    G.fu = G.fu or {}
    FR.NAIS_BRUT = true
    Naissances(t, o.debit or 4, vie, o.t0 or -1e9, o.t1 or 1e9, function(i, age, tb)
        local q = age / vie
        local a1 = H(i, g) * TAU
        local d = (o.R or 15) * sqrt(H(i, g + 1))
        local x = o.x + cos(a1) * d * (o.Lx and o.Lx / (o.R or 15) or 1) + 10 * sin(age * 2 + i)
        local y = o.y + sin(a1) * d * (o.Ly and o.Ly / (o.R or 15) or 1)
        local r = (o.taille or 14) * 1.8 * (0.6 + 0.9 * q) * (0.8 + 0.4 * H(i, g + 2))
        local al = min(1, age / 0.06) * (o.pf and (1 - q) ^ o.pf or (1 - q ^ 6)) * (o.k or 1)
        if al > 0.02 then
            local F = G.fu
            F[#F + 1] = { x, y, o.z + (o.Hb or 60) * q ^ 0.8, r, H(i, g + 3) * TAU + age * 0.8 * (H(i, g + 4) - 0.5), (i % 4), 1, al }
        end
    end)
    FR.NAIS_BRUT = nil
end
function FR.LueurSol(G, x, y, z, w, k) if k > 0.005 then G.lu[#G.lu + 1] = { x, y, z + 1, w, min(k, 1), true } end end
-- ================================================================== mode « flipbook » (27/11, coordinateur : « pas assez comme la ref »)
-- : la matiere = un FLIPBOOK de 16 images d'UNE flamme peinte d'apres la flamme orange de la reference (outils/gen_tex_ref2.py :
-- palette echantillonnee, masse en bouclier, coupes rondes, yeux sombres, base creme, lisere) ; chaque bouffee joue ce flipbook comme
-- une particule de la reference ; lueur orange additive autour, eclat additif, fumee sombre en grandes silhouettes, braises.
local DOS3 = "slayn/arkaia/arkaia_katon/fr2/"
local M_F3, M_F3A, M_F3F = Material(DOS3 .. "fr2_flamme"), Material(DOS3 .. "fr2_flamme_add"), Material(DOS3 .. "fr2_fumee")
FR.STY3 = FR.STY3 or { taille = 2.4, dens = 0.2, lueur = 1.1, eclat = 0.55, ips = 12 }
local function Flipbook(G, L, n)
    local now = CurTime()
    local ST = FR.STY3
    for j, s in ipairs(L) do
        local rx, ry, rz, ux, uy, uz = Base(s[1], s[2], s[3])
        s[10], s[11], s[12], s[13], s[14], s[15] = rx, ry, rz, ux, uy, uz
        local D = s[18] or UP
        local hs = s[1] * 0.031 + s[2] * 0.047 + s[3] * 0.013
        s[5] = math.atan2(-(D[1] * rx + D[2] * ry + D[3] * rz), D[1] * ux + D[2] * uy + D[3] * uz) + 0.1 * sin(now * 3 + hs * 7)
        s[22] = (floor(now * ST.ips) + (s[6] or 0) * 5 + floor(hs * 3)) % 16
        s[21] = (s[6] or 0) % 2 == 1
        s[4] = s[4] * ST.taille * (G.tf or 1) * (0.45 + 0.55 * s[8])
        s[8] = min(1, s[8] * 2.2)
        local dx, dy, dz = s[1] - CX, s[2] - CY, s[3] - CZ
        s.d2 = dx * dx + dy * dy + dz * dz
        local dc = (G.dc or 0) * s[4]
        if dc > 0 and not s[9] then
            local l = sqrt(s.d2) + 1e-6
            s[1], s[2], s[3] = s[1] - dx / l * dc, s[2] - dy / l * dc, s[3] - dz / l * dc
        end
    end
    table.sort(L, function(a, b) return a.d2 > b.d2 end)
    local LU = G.lu
    for j = 1, n do
        local s = L[j]
        if s[7] > 0.25 then LU[#LU + 1] = { s[1], s[2], s[3] - s[4] * 0.1, s[4] * 1.9, ST.lueur * s[7] * s[8] * (G.k or 1) } end
    end
    render.SetMaterial(M_F3)
    mesh.Begin(MATERIAL_QUADS, n)
    for j = 1, n do
        local s = L[j]
        local h = s[7]
        local cr, cg, cb = 255, 205 + 50 * h, 175 + 80 * h                -- en vieillissant la flamme tire un peu vers l'orange
        local o = TMP[1] or {}
        TMP[1] = o
        for q = 1, 15 do o[q] = s[q] end
        o[16], o[17], o[21], o[22] = s[8], s[17], s[21], s[22]
        Quads(TMP, 1, cr, cg, cb, 255)
    end
    mesh.End()
    local m = 0
    for j = 1, n do if L[j][7] > 0.5 then m = m + 1 end end
    if m > 0 then
        render.SetMaterial(M_F3A)
        mesh.Begin(MATERIAL_QUADS, m)
        for j = 1, n do
            local s = L[j]
            if s[7] > 0.5 then
                local k = ST.eclat * (s[7] - 0.5) / 0.5 * s[8] * (G.k or 1)
                local o = TMP[1] or {}
                TMP[1] = o
                for q = 1, 15 do o[q] = s[q] end
                o[16], o[17], o[21], o[22] = 1, s[17], s[21], s[22]
                Quads(TMP, 1, 255 * k, 214 * k, 150 * k, 255)
            end
        end
        mesh.End()
    end
end
-- UNE flamme (comme la reference) : peu de grandes particules qui montent doucement ; o = { x, y, z, R, t, g, k, debit }
function FR.Flamme(G, o)
    local R, t, g, k = o.R, o.t, o.g or 1, o.k or 1
    local vie = o.vie or 0.9
    FR.NAIS_BRUT = true
    Naissances(t, o.debit or 3, vie, o.t0 or -1e9, o.t1 or 1e9, function(i, age, tb)
        local q = age / vie
        local r = R * (0.75 + 0.3 * sin(pi * min(1, q * 1.2))) * (0.9 + 0.2 * H(i, g)) * k
        B(G, o.x + R * 0.18 * (H(i, g + 1) - 0.5), o.y + R * 0.18 * (H(i, g + 2) - 0.5), o.z + R * 0.75 + R * 0.6 * q, r, 0, i, 1.02 - 0.7 * q, 1)
    end)
    FR.NAIS_BRUT = nil
    FR.Fumee(G, { x = o.x, y = o.y, z = o.z + R * 3.0, R = R * 0.4, Hb = R * 2.6, taille = R * 1.0, t = t, g = g + 40, debit = 3, k = k })
    FR.Braises(G, { x = o.x, y = o.y, z = o.z + R * 1.6, R = R * 2.2, Hb = R * 4.5, t = t, g = g + 41, debit = 14, k = k })
    FR.LueurSol(G, o.x, o.y, o.z, R * 6, 0.45 * k)
end
-- ================================================================== RUBANS DE FEU (27/11, 3e reference de Toshi « genre futon » / « c pour
-- le Katon » : TikTok « Fire tornado ») : traits de feu fins et nombreux (coups de pinceau qui tournent), dessines comme les brins du Futon
-- (bandes maillees qui suivent une trajectoire) mais en EMISSIF dans le champ HDR de cl_fireball.lua (bloom, coeur jaune-blanc qui sature,
-- orange vif, bords rouges) ; quelques traits SOMBRES rouge-noir entre eux (melange « over ») ; anneau de traits au sol ; lueur, braises.
-- Texture rub_feu (outils/gen_tex_rub.py : ligne de coeur, fibres, bords dechires). Formes : FR.Tornade, FR.Faisceau, FR.VagueRubans.
local DOS4 = "slayn/arkaia/arkaia_katon/rub/"
local M_RB, M_RBA = Material(DOS4 .. "rub_feu"), Material(DOS4 .. "rub_feu_add")
local M_FUM2 = Material(DOS4 .. "rub_fumee")
local M_RC = Material(DOS4 .. "rub_cendre")          -- 27/11 C : rubans de cendre (scene, sans champ)
-- 27/11 apercu 7 (Toshi : « rematte le katon de roblox il es pas exactement pareille ») : matiere « COUP DE PINCEAU » (rub_pinceau :
-- stries jaune-blanc / orange / rouge dans le sens du trait, franges, alpha strie, flou de mouvement) ; FR.RUB.mat = "pinceau" pour
-- l'activer (defaut : rubans lisses de la V4/V5) ; reglages propres FR.PINCEAU (plus rouge, plus transparent, traits sombres fins).
local M_RBP, M_RBPA = Material(DOS4 .. "rub_pinceau"), Material(DOS4 .. "rub_pinceau_add")
FR.PINCEAU = FR.PINCEAU or { E = 0.78, VE = 0.045, cr = 0.012, crv = 0.004, cov = 0.06, fin = 0.35, bout = 0.22 }      -- essai 3 (5/10)
-- V4 (27/11, Toshi : « c pixelisee » / « c trop noir ») : texture 2048 BGRA douce ; plus de traits noirs : les traits « sombres » sont
-- ROUGE CRAMOISI LUMINEUX (emissif cr, tres peu de vert crv) ; E / VE plus hauts (jaune dore, coeur blanc-jaune) ; couverture cov plus
-- basse (les bords faibles deviennent transparents au lieu de brunir le fond) ; largeur mini pxw (x distance) : pas d'escalier ni de
-- scintillement sur les traits fins (la largeur manquante passe en transparence).
FR.RUB = { E = 0.95, VE = 0.09, cr = 0.15, crv = 0.014, rep = 140, cov = 0.22, pxw = 0.0008, cendre = { 134, 104, 88 },
    cendres = { cendre = { 128, 118, 110 }, cendre_c = { 158, 148, 138 }, cendre_f = { 100, 92, 86 }, cendre_s = { 80, 70, 64 }, cendre_r = { 112, 50, 40 } } }    -- 27/11 C : tons de cendre GRIS chaud (s = brulee)
-- un ruban : pts = { { x, y, z, demi-largeur, alpha }, ... }, e = emissif, sombre = trait rouge-noir, uo = decalage de texture
-- V4 : chaque ruban est LISSE (Catmull-Rom, 1 a 4 sous-pas par segment selon sa taille a l'ecran) : les quads restent presque des parallelogrammes, sinon
-- l'interpolation affine des 2 triangles casse les lignes du ruban en ESCALIER (vu au zoom 100 % sur l'explosion V4a)
local function Lisser(P, SUB)
    local n = #P
    if n < 3 or SUB <= 1 then return P end
    local Q = {}
    for i = 1, n - 1 do
        local p0, p1, p2, p3 = P[max(i - 1, 1)], P[i], P[i + 1], P[min(i + 2, n)]
        local a1, a2 = p1[5] or 1, p2[5] or 1
        for k = 0, SUB - 1 do
            local t = k / SUB
            local t2, t3 = t * t, t * t * t
            local a, b, c, d = -0.5 * t3 + t2 - 0.5 * t, 1.5 * t3 - 2.5 * t2 + 1, -1.5 * t3 + 2 * t2 + 0.5 * t, 0.5 * t3 - 0.5 * t2
            Q[#Q + 1] = { a * p0[1] + b * p1[1] + c * p2[1] + d * p3[1], a * p0[2] + b * p1[2] + c * p2[2] + d * p3[2],
                a * p0[3] + b * p1[3] + c * p2[3] + d * p3[3], max(0.05, a * p0[4] + b * p1[4] + c * p2[4] + d * p3[4]), a1 + (a2 - a1) * t }
        end
    end
    Q[#Q + 1] = P[n]
    return Q
end
function FR.Ruban(G, pts, e, sombre, uo)
    if #pts < 2 or (e or 0) <= 0.003 then return end
    G.rb = G.rb or {}
    -- sous-pas selon la taille a l'ecran (camera de l'image d'avant) : 1 pour un ruban fin et loin, jusqu'a 5 pour un ruban large et proche
    local m = pts[floor(#pts / 2) + 1]
    local wm = 0
    for i = 1, #pts do if pts[i][4] > wm then wm = pts[i][4] end end
    local d = sqrt((m[1] - CX) ^ 2 + (m[2] - CY) ^ 2 + (m[3] - CZ) ^ 2) + 1
    local px = wm / (d * 0.0013)                               -- demi-largeur approx. en pixels (1080p)
    if type(sombre) == "string" then                          -- cendre (degrade doux) : moins de decoupe, c'est la plus nombreuse
        G.rb[#G.rb + 1] = { Lisser(pts, min(3, max(1, ceil(px / 16)))), e, sombre, uo or 0, px > 30 and 2 or 1 }
        return
    end
    G.rb[#G.rb + 1] = { Lisser(pts, min(4, max(1, ceil(px / 12)))), e, sombre, uo or 0, px > 40 and 3 or px > 15 and 2 or 1 }
end
local SX, SY, SZ, SL, SA = {}, {}, {}, {}, {}
-- type d'un ruban : 1 = feu (additif, champ HDR), 2 = rouge cramoisi (« over », champ), 3 = CENDRE (gris-brun chaud, dans la scene)
local function TY(r) local s = r[3] if type(s) == "string" then return 3 end return s and 2 or 1 end
local function RubansQuads(RB, ty, Enc, K, KG)
    local RU = FR.RUB
    local pxw = RU.pxw or 0
    local nq = 0
    for _, r in ipairs(RB) do if TY(r) == ty then nq = nq + (#r[1] - 1) * (r[5] or 1) end end
    if nq == 0 then return end
    local PC = RU.mat == "pinceau" and FR.PINCEAU
    if PC then render.SetMaterial(ty == 2 and M_RBP or ty == 3 and M_RC or M_RBPA)
    else render.SetMaterial(ty == 2 and M_RB or ty == 3 and M_RC or M_RBA) end
    local E0, VE0, CR0, CRV0, COV0 = PC and PC.E or RU.E, PC and PC.VE or RU.VE, PC and PC.cr or RU.cr, PC and PC.crv or RU.crv, PC and PC.cov or RU.cov
    local BOUT, FIN = PC and PC.bout or 0.08, (PC and ty == 2) and PC.fin or 1
    local CH = 5000                                     -- mesh par paquets : 6 indices par quad, 32768 au plus (7000 a fige le jeu)
    local cur, fait = min(nq, CH), 0
    mesh.Begin(MATERIAL_QUADS, cur)
    for _, r in ipairs(RB) do
        if TY(r) == ty then
            local P, e, uo = r[1], r[2], r[4]
            local n = #P
            local s = 0
            for i = 1, n do
                local p, q0, q1 = P[i], P[max(i - 1, 1)], P[min(i + 1, n)]
                local tx, ty, tz = q1[1] - q0[1], q1[2] - q0[2], q1[3] - q0[3]
                local vx, vy, vz = CX - p[1], CY - p[2], CZ - p[3]
                local qx, qy, qz = ty * vz - tz * vy, tz * vx - tx * vz, tx * vy - ty * vx
                local l = sqrt(qx * qx + qy * qy + qz * qz) + 1e-6
                local hw, wm = p[4] * FIN, pxw * sqrt(vx * vx + vy * vy + vz * vz)
                local f = (i - 1) / (n - 1)
                SA[i] = (p[5] or 1) * Lis(0, BOUT, f) * (1 - Lis(1 - BOUT, 1, f))      -- bouts fondus (plus de coupe nette)
                if hw < wm then SA[i] = SA[i] * hw / wm hw = wm end
                SX[i], SY[i], SZ[i] = qx / l * hw, qy / l * hw, qz / l * hw
                if i > 1 then local o = P[i - 1] s = s + sqrt((p[1] - o[1]) ^ 2 + (p[2] - o[2]) ^ 2 + (p[3] - o[3]) ^ 2) end
                SL[i] = s / RU.rep + uo
            end
            -- V4d : le ruban est coupe en NL BANDES en travers (r[5]) : un ruban courbe donne des quads en trapeze, et l'interpolation
            -- affine des 2 triangles strie le degrade (fines stries en peigne vues au zoom V4c) ; l'erreur baisse comme 1 / NL^2
            local NL = r[5] or 1
            for i = 1, n - 1 do
                for kk = 0, NL - 1 do
                    if fait == cur then mesh.End() nq = nq - cur cur, fait = min(nq, CH), 0 mesh.Begin(MATERIAL_QUADS, cur) end
                    fait = fait + 1
                    local sa, sb = -1 + 2 * kk / NL, -1 + 2 * (kk + 1) / NL
                    for c = 0, 3 do
                        local j = (c == 0 or c == 3) and i or i + 1
                        local sg = (c == 0 or c == 1) and sa or sb
                        local p = P[j]
                        V1:SetUnpacked(p[1] + SX[j] * sg, p[2] + SY[j] * sg, p[3] + SZ[j] * sg)
                        mesh.Position(V1)
                        mesh.TexCoord(0, SL[j], 0.5 + 0.48 * sg)
                        local al = SA[j]
                        if ty == 3 then                             -- cendre : gris-brun chaud semi-transparent
                            local cc = RU.cendres and RU.cendres[r[3]] or RU.cendre
                            mesh.Color(cc[1], cc[2], cc[3], 255 * min(1, al * e))
                        elseif ty == 2 then                         -- rouge cramoisi lumineux (plus jamais noir)
                            local es = CR0 * min(1.3, 0.55 + 0.45 * e)
                            mesh.Color(Enc(es / K), Enc(es * CRV0 / KG), 255, 255 * min(1, al * min(1, 1.6 * e)))
                        else
                            local er = E0 * e * al
                            mesh.Color(Enc(er / K), Enc(er * VE0 / KG), 255 * min(1, COV0 * e * al), 255)
                        end
                        mesh.AdvanceVertex()
                    end
                end
            end
        end
    end
    mesh.End()
end
local function DessinerRubans(G)
    local RB = G.rb
    if not RB or #RB == 0 then return end
    local FB = S.FBX
    local K, KG = FB and FB.K or 3, FB and FB.KG or 0.5
    local function Dessin()
        local X = S.FBXD
        local Enc = X and X.Enc or EncL
        RubansQuads(RB, 1, Enc, K, KG)
        RubansQuads(RB, 2, Enc, K, KG)
    end
    if FR.ChampFB then FR.ChampFB(Dessin) return end
    local X = S.FBXD
    if not X or not FB then return end
    X.Brancher()
    FR.Porteur()
    X.Dessous(Dessin)
end
local function Fade(q) return Lis(0, 0.1, q) * (1 - Lis(0.7, 1, q)) end
-- TORNADE de rubans : o = { x, y, z, R0 (rayon en bas), R1 (rayon en haut), H, t, g, n, k, om (rad/s), W (largeur), sombre (part), sol }
function FR.Tornade(G, o)
    local t, g, k = o.t, o.g or 1, o.k or 1
    if k <= 0.01 then return end
    local n, om, Hh = o.n or 36, o.om or 5, o.H
    for j = 1, n do
        local P = 0.45 + 0.4 * H(j, g)
        local cyc = t / P + H(j, g + 1)
        local q = cyc % 1
        local id = j * 31 + floor(cyc)
        local h0, dh = H(id, g + 2) * 0.82, (0.12 + 0.3 * H(id, g + 3)) * (o.pente or 1)
        local span = (2.0 + 2.6 * H(id, g + 4)) * (o.long or 1)
        local th0 = H(id, g + 5) * TAU + om * t
        local rf = 0.72 + 0.5 * H(id, g + 6)
        local wb = (o.W or o.R1 * 0.16) * (0.55 + 0.9 * H(id, g + 7))
        local sombre = H(id, g + 8) < (o.sombre or 0.15)
        local uh, ut = min(1, q * 1.7), max(0, q * 1.7 - 0.75)
        if uh - ut > 0.03 then
            local pts = {}
            for i = 0, 12 do
                local u = ut + (uh - ut) * i / 12
                local zz = Hh * min(1, h0 + dh * u)
                local r = (o.R0 + (o.R1 - o.R0) * zz / Hh) * rf
                local th = th0 + span * u
                local w = wb * sin(pi * i / 12) ^ 0.7
                pts[#pts + 1] = { o.x + cos(th) * r, o.y + sin(th) * r, o.z + zz, w + 0.2, 1 }
            end
            local e = (1.3 - 0.7 * (rf - 0.72) / 0.5) * (0.7 + 0.6 * H(id, g + 9)) * k * Fade(q)
            FR.Ruban(G, pts, e, sombre, H(id, g + 10))
        end
    end
    if o.sol ~= false then                                         -- anneau de traits au sol
        for j = 1, 8 do
            local P = 0.6 + 0.3 * H(j, g + 20)
            local cyc = t / P + H(j, g + 21)
            local q = cyc % 1
            local id = j * 17 + floor(cyc)
            local r = o.R0 * (1.4 + 1.2 * H(id, g + 22))
            local th0, span = H(id, g + 23) * TAU + om * 0.7 * t, 1.8 + 2 * H(id, g + 24)
            local uh, ut = min(1, q * 1.7), max(0, q * 1.7 - 0.75)
            if uh - ut > 0.03 then
                local pts = {}
                for i = 0, 12 do
                    local u = ut + (uh - ut) * i / 12
                    local th = th0 + span * u
                    pts[#pts + 1] = { o.x + cos(th) * r, o.y + sin(th) * r, o.z + 3 + 5 * H(id, g + 25), (o.R0 * 0.12) * sin(pi * i / 12) ^ 0.7 + 0.2, 1 }
                end
                FR.Ruban(G, pts, 0.75 * k * Fade(q), H(id, g + 26) < 0.2, H(id, g + 27))
            end
        end
    end
    FR.Lueur(G, o.x, o.y, o.z + Hh * 0.5, (o.R1 + Hh) * 1.7, (o.lueur or 0.6) * k)
    FR.Lueur(G, o.x, o.y, o.z + Hh * 0.15, o.R1 * 2.2, 0.5 * (o.lueur or 0.6) * k)
    FR.LueurSol(G, o.x, o.y, o.z, o.R1 * 5, 0.6 * k)
end
-- FAISCEAU de rubans qui file le long d'un chemin en tournoyant : o = { P(s) -> x, y, z, Lg, t (age), v (u/s), te (emission), r, n, g, k }
function FR.Faisceau(G, o)
    local t, g, k, n = o.t, o.g or 1, o.k or 1, o.n or 16
    local Lg = max(o.Lg, 1)
    for j = 1, n do
        local tb = (o.te or 0.3) * (j - 1) / n
        local age = t - tb
        if age > 0 then
            local sh = age * o.v / Lg
            local len = 0.16 + 0.16 * H(j, g)
            local st = sh - len
            if st < 1 then
                local pts = {}
                local th0, om = H(j, g + 1) * TAU, 9 + 5 * H(j, g + 2)
                local rr = (o.r or 10) * (0.5 + 0.8 * H(j, g + 3))
                for i = 0, 12 do
                    local sv = st + len * i / 12
                    local sc = min(max(sv, 0), 1)
                    local x, y, z = o.P(sc)
                    local x2, y2, z2 = o.P(min(1, sc + 0.01))
                    local ax, ay, az = x2 - x, y2 - y, z2 - z
                    local l = sqrt(ax * ax + ay * ay + az * az) + 1e-6
                    local bx, by, bz, cx, cy, cz = FR.Perp(ax / l, ay / l, az / l)
                    local th = th0 + om * t - (o.spire or 7) * sv
                    local r = rr * (0.6 + 0.8 * sc)
                    local w = (o.W or 4) * (0.6 + 0.8 * H(j, g + 4)) * sin(pi * i / 12) ^ 0.7 * (sv >= 0 and sv <= 1 and 1 or 0)
                    pts[#pts + 1] = { x + (bx * cos(th) + cx * sin(th)) * r, y + (by * cos(th) + cy * sin(th)) * r, z + (bz * cos(th) + cz * sin(th)) * r, w + 0.1, 1 }
                end
                local ty = (o.cendre and H(j, g + 9) < o.cendre) and "cendre" or H(j, g + 6) < (o.sombre or 0.15)
                if ty == "cendre" and o.teintes then local h = H(j, g + 11) ty = h < 0.3 and "cendre_c" or h > 0.72 and "cendre_f" or "cendre" end
                FR.Ruban(G, pts, (0.9 + 0.5 * H(j, g + 5)) * k * (1 - Lis(0.85, 1, st)) * (type(ty) == "string" and (o.ka or 0.8) or 1), ty, H(j, g + 7))
            end
        end
    end
end
-- VAGUE de rubans qui s'enroule et deferle : o = { ax, ay, bx, by (crete), z (sol), dx, dy (avance), Hv, av, t, g, n, k }
function FR.VagueRubans(G, o)
    local t, g, k, n = o.t, o.g or 1, o.k or 1, o.n or 60
    local sx, sy = o.bx - o.ax, o.by - o.ay
    local av, Hv = o.av or 0, o.Hv
    for j = 1, n do
        local P = 0.5 + 0.35 * H(j, g)
        local cyc = t / P + H(j, g + 1)
        local q = cyc % 1
        local id = j * 29 + floor(cyc)
        local u0 = H(id, g + 2)
        local x0, y0 = o.ax + sx * u0 + o.dx * av * t, o.ay + sy * u0 + o.dy * av * t
        local Rc = Hv * (0.3 + 0.22 * H(id, g + 3))
        local Hc = Hv * 0.55
        local crete = H(id, g + 10) < 0.45
        local fa = crete and 1.9 + 0.4 * H(id, g + 4) or pi + 0.5 + 0.4 * H(id, g + 4)     -- face : de l'arriere bas vers la crete
        local fb = crete and -0.6 - 0.5 * H(id, g + 5) or 1.0 + 0.5 * H(id, g + 5)          -- levre : de la crete, retombe devant
        local uh, ut = min(1, q * 1.7), max(0, q * 1.7 - 0.7)
        if uh - ut > 0.03 then
            local pts = {}
            local wb = Hv * 0.05 * (0.6 + 0.9 * H(id, g + 6))
            for i = 0, 12 do
                local u = ut + (uh - ut) * i / 12
                local fi = fa + (fb - fa) * u
                local lat = 18 * sin(u * 5 + j)
                pts[#pts + 1] = { x0 + o.dx * Rc * cos(fi) - o.dy * lat, y0 + o.dy * Rc * cos(fi) + o.dx * lat, o.z + Hc + Rc * sin(fi), wb * sin(pi * i / 12) ^ 0.7 + 0.2, 1 }
            end
            FR.Ruban(G, pts, (0.8 + 0.6 * H(id, g + 7)) * k * Fade(q), H(id, g + 8) < 0.18, H(id, g + 9))
        end
    end
    FR.LueurSol(G, (o.ax + o.bx) * 0.5 + o.dx * av * t, (o.ay + o.by) * 0.5 + o.dy * av * t, o.z, Hv * 3, 0.5 * k)
end
-- EXPLOSION de rubans (27/11 V3, Toshi : « fait une explosion quand sa touche pas de tornade » ; V4c, Toshi : « le katon ameliore
-- l explosion ») : 1. BOULE DE FEU qui gonfle d'abord (arcs de rubans enroules sur une sphere + coeur blanc-jaune qui sature + grande
-- lueur) ; 2. 0,1 s apres, GERBE EN ETOILE de rubans orange / rouge cramoisi qui jaillit de la boule et se recourbe ; 3. ONDE au sol :
-- 2 anneaux de rubans, le 2e plus tard et plus large ; 4. braises nombreuses ; 5. tres peu de fumee (petite, gris-brun chaud, « c trop
-- noir ») ; ~1 s. o = { x, y, z, R (rayon max), t (age), g, n, k, W, sol (z du sol) }
-- VOLUTE (27/11, C rubans, Toshi : « de pas gardee des forme droite de faire comme la ref roblox ») : rubans en SPIRALE (rayon qui
-- grandit le long de l'arc, leger pas d'helice) qui tourbillonnent autour d'un axe. o = { x, y, z, R, t, g, n, k, ax, ay, az (axe),
-- om (rad/s), W, cendre (part de rubans de cendre), sombre (part de cramoisi), e (emissif du feu), ka (opacite de la cendre) }
function FR.Volute(G, o)
    local t, g, k, n = o.t, o.g or 1, o.k or 1, o.n or 3
    if k <= 0.01 then return end
    local ax, ay, az = o.ax or 0, o.ay or 0, o.az or 1
    local bx, by, bz, cx, cy, cz = FR.Perp(ax, ay, az)
    for j = 1, n do
        local a0 = H(j, g) * TAU + (o.om or 3) * t * (0.8 + 0.4 * H(j, g + 1))
        local span = 2.4 + 1.6 * H(j, g + 2)
        local r0, r1 = o.R * (0.35 + 0.2 * H(j, g + 3)), o.R * (0.85 + 0.3 * H(j, g + 4))
        local dz = o.R * 0.5 * (H(j, g + 5) - 0.5)
        local w = (o.W or o.R * 0.18) * (0.6 + 0.8 * H(j, g + 6))
        local pts = {}
        for i = 0, 12 do
            local u = i / 12
            local an = a0 + span * u
            local r = r0 + (r1 - r0) * u
            local c, sn = cos(an), sin(an)
            local h = dz + o.R * 0.35 * (u - 0.5)
            pts[#pts + 1] = { o.x + (bx * c + cx * sn) * r + ax * h, o.y + (by * c + cy * sn) * r + ay * h, o.z + (bz * c + cz * sn) * r + az * h, w * sin(pi * u) ^ 0.7 + 0.2, 1 }
        end
        local ty = H(j, g + 7) < (o.cendre or 0) and "cendre" or (H(j, g + 8) < (o.sombre or 0.2))
        if ty == "cendre" and o.teintes then local h = H(j, g + 11) ty = h < 0.3 and "cendre_c" or h > 0.72 and "cendre_f" or "cendre" end
        if ty == "cendre" or type(ty) == "string" then if o.brule and H(j, g + 12) < o.brule then ty = H(j, g + 13) < 0.5 and "cendre_s" or "cendre_f" end end
        FR.Ruban(G, pts, (type(ty) == "string" and (o.ka or 0.8) or (o.e or 1)) * k * (0.8 + 0.4 * H(j, g + 9)), ty, H(j, g + 10))
    end
end
-- MASSE DE FLAMMES (27/11, C « Nuee ardente » d'Asuma, Toshi : « de la fumee et apres une explosion derriere ») : boule de feu PLEINE
-- qui gonfle et ROULE (larges arcs de rubans sur des grands cercles proches de l'axe de roulement, tous dans le meme sens : pas
-- d'enchevetrement) ; couche interieure tres chaude (coeur blanc-jaune qui sature), couche exterieure orange, quelques bords cramoisis ;
-- monte un peu puis s'eteint. o = { x, y, z, R (rayon max), t (age), vie, g, k, ax, ay, az (axe de roulement), om, n }
function FR.Masse(G, o)
    local t, g, k = o.t, o.g or 1, o.k or 1
    local vie = o.vie or 1.0
    if t < 0 or t > vie then return end
    local q = t / vie
    local rb = o.R * (0.2 + 0.8 * (1 - exp(-t * 7))) * (1 - 0.2 * Lis(0.6, 1, q))
    local kk = k * Lis(0, 0.06, t) * (1 - Lis(0.42, 1, q))
    if kk <= 0.01 then return end
    local ax, ay, az = o.ax or 0, o.ay or 0, o.az or 1
    local bx, by, bz, cx, cy, cz = FR.Perp(ax, ay, az)
    local x, y, z = o.x, o.y, o.z + o.R * 0.3 * q
    for j = 1, o.n or 18 do
        local tilt, az2 = (H(j, g) - 0.5) * 2.0, H(j, g + 1) * TAU
        local px, py, pz = bx * cos(az2) + cx * sin(az2), by * cos(az2) + cy * sin(az2), bz * cos(az2) + cz * sin(az2)
        local nx, ny, nz = ax * cos(tilt) + px * sin(tilt), ay * cos(tilt) + py * sin(tilt), az * cos(tilt) + pz * sin(tilt)
        local ux, uy, uz, vx, vy, vz = FR.Perp(nx, ny, nz)
        local inner = j % 3 == 0
        local rr = rb * (inner and 0.5 or (0.82 + 0.22 * H(j, g + 2)))
        local a0 = H(j, g + 3) * TAU + t * (o.om or 6) * (0.8 + 0.4 * H(j, g + 4))
        local span = 1.5 + 1.3 * H(j, g + 5)
        local w = rb * (inner and 0.5 or 0.4) * (0.8 + 0.4 * H(j, g + 6))
        local pts = {}
        for i = 0, 10 do
            local an = a0 + span * i / 10
            local c, sn = cos(an), sin(an)
            pts[#pts + 1] = { x + (ux * c + vx * sn) * rr, y + (uy * c + vy * sn) * rr, z + (uz * c + vz * sn) * rr, w * sin(pi * i / 10) ^ 0.6 + 0.4, 1 }
        end
        local sombre = not inner and H(j, g + 7) < 0.14
        FR.Ruban(G, pts, (inner and 2.3 or 1.15) * kk * (0.85 + 0.3 * H(j, g + 8)), sombre, H(j, g + 9))
    end
    FR.Lueur(G, x, y, z, rb * 3.4, 0.85 * kk)
end
-- ECLAT EN TOURBILLON (27/11 apercu 7, Toshi : « L explosion du katon j aime pas ») : explosion faite de la MEME matiere que la tornade :
-- une bouffee de traits-pinceau qui jaillit de la cible en TOURBILLONNANT (mini-tornade qui eclate vers l'exterieur : arcs autour de
-- l'axe vertical dont le rayon grandit vite et qui montent), coeur qui flashe, tourbillon au sol ; ni rayons ni pointes. ~0,9 s.
-- o = { x, y, z, R, t, g, n, k, sol }
function FR.Eclat(G, o)
    local t, g, k, R = o.t, o.g or 1, o.k or 1, o.R or 120
    if t < 0 or t > 1.4 then return end
    local sol = o.sol or (o.z - 40)
    local n = o.n or 60
    for j = 1, n do
        local tt = t - 0.05 * H(j, g)
        if tt > 0 then
            local q = tt / (0.75 + 0.35 * H(j, g + 1))
            if q < 1 then
                local rr = R * (0.12 + (0.8 + 0.5 * H(j, g + 2)) * (1 - exp(-tt * 9)))
                local h0 = (o.z - sol) + R * (H(j, g + 3) - 0.5) * (0.3 + 0.8 * (1 - exp(-tt * 7))) + R * 0.3 * (1 - exp(-tt * 3)) * H(j, g + 4)
                local sg = H(j, g + 5) < 0.75 and 1 or -1                       -- presque tous dans le meme sens : tourbillon
                local a0 = H(j, g + 6) * TAU + sg * (5 + 4 * H(j, g + 7)) * tt
                local span = 1.3 + 1.6 * H(j, g + 8)
                local dh = R * (0.25 + 0.4 * H(j, g + 9)) * (H(j, g + 14) < 0.5 and 1 or -0.7)
                local w = (o.W or R * 0.12) * (0.6 + 0.9 * H(j, g + 10)) * (1 - 0.4 * q)
                local pts = {}
                for i = 0, 12 do
                    local u = i / 12
                    local an = a0 - sg * span * u                                  -- la queue suit la tete
                    local r = rr * (0.8 + 0.2 * u)
                    pts[#pts + 1] = { o.x + cos(an) * r, o.y + sin(an) * r, sol + h0 + dh * u, w * sin(pi * u) ^ 0.7 + 0.3, 1 }
                end
                local sombre = H(j, g + 11) < 0.2
                FR.Ruban(G, pts, (1.1 + 0.7 * H(j, g + 12)) * k * Lis(0, 0.06, q) * (1 - Lis(0.3, 1, q)), sombre, H(j, g + 13))
            end
        end
    end
    -- coeur qui flashe : quelques arcs tres chauds serres au centre + grande lueur
    if t < 0.4 then
        for j = 1, 10 do
            local a0 = H(j, g + 30) * TAU + 9 * t
            local rr = R * 0.18 * (0.5 + H(j, g + 31)) * (0.5 + t / 0.4)
            local zc = o.z + R * 0.25 * (H(j, g + 32) - 0.5)
            local pts = {}
            for i = 0, 10 do
                local an = a0 + 2.2 * i / 10
                pts[#pts + 1] = { o.x + cos(an) * rr, o.y + sin(an) * rr, zc + 6 * sin(an * 2), (o.W or R * 0.12) * 1.2 * sin(pi * i / 10) ^ 0.7 + 0.4, 1 }
            end
            FR.Ruban(G, pts, 2.6 * k * (1 - Lis(0.1, 0.4, t)), false, H(j, g + 33))
        end
        FR.Lueur(G, o.x, o.y, o.z, R * 3.4 * (0.5 + t), 1.0 * k * (1 - Lis(0.1, 0.45, t)))
    end
    -- tourbillon au sol qui s'elargit
    local rs = R * 1.5 * (1 - exp(-t * 4))
    for j = 1, 14 do
        local a0 = j / 14 * TAU + 4 * t
        local pts = {}
        for i = 0, 10 do
            local an = a0 + 0.9 * i / 10
            local r = rs * (0.85 + 0.25 * i / 10)
            pts[#pts + 1] = { o.x + cos(an) * r, o.y + sin(an) * r, sol + 3 + 3 * H(j, g + 40), 7 * sin(pi * i / 10) ^ 0.7 + 0.3, 1 }
        end
        FR.Ruban(G, pts, 0.9 * k * Lis(0, 0.06, t) * (1 - Lis(0.4, 1.0, t)), H(j, g + 41) < 0.15, H(j, g + 42))
    end
    for j = 1, 40 do                                                             -- braises
        local an, el = H(j, g + 50) * TAU, 0.2 + H(j, g + 51) * 1.1
        local v = R * (1.5 + 2.5 * H(j, g + 52))
        local tt = t - 0.06
        if tt > 0 and tt < 1.2 then
            local z = o.z + sin(el) * v * tt - 300 * tt * tt
            if z > sol then FR.Braise(G, o.x + cos(an + 2 * tt) * cos(el) * v * tt, o.y + sin(an + 2 * tt) * cos(el) * v * tt, z, 1.3 + H(j, g + 53), (1 - tt / 1.2) * min(1, tt / 0.04)) end
        end
    end
    FR.LueurSol(G, o.x, o.y, sol, R * 4, 0.7 * k * (1 - Lis(0.2, 1.0, t)))
end
local AXX, AXY, AXZ = {}, {}, {}
function FR.Explosion(G, o)
    local t, g, k, R = o.t, o.g or 1, o.k or 1, o.R or 120
    if t < 0 or t > 2.0 then return end
    local n, W = o.n or 46, o.W or 7
    local sol = o.sol or (o.z - 40)
    -- 1. boule de feu qui gonfle
    local rb = R * 0.5 * (1 - exp(-t * 8)) + 6
    if t < 0.8 then
        local eb = k * (1 - Lis(0.3, 0.8, t))
        for j = 1, o.nb or 30 do
            local th, ph = H(j, g + 60) * TAU, math.acos(2 * H(j, g + 61) - 1)
            local ax, ay, az = sin(ph) * cos(th), sin(ph) * sin(th), cos(ph)
            local bx, by, bz, cx, cy, cz = FR.Perp(ax, ay, az)
            local a0 = H(j, g + 62) * TAU + t * (5 + 4 * H(j, g + 63)) * (H(j, g + 64) < 0.5 and -1 or 1)
            local span = 1.2 + 1.2 * H(j, g + 65)
            local rr = rb * (0.75 + 0.35 * H(j, g + 66))
            local wj = W * (0.9 + 0.8 * H(j, g + 67))
            local pts = {}
            for i = 0, 10 do
                local an = a0 + span * i / 10
                local c, s = cos(an), sin(an)
                pts[#pts + 1] = { o.x + (bx * c + cx * s) * rr, o.y + (by * c + cy * s) * rr, o.z + (bz * c + cz * s) * rr, wj * sin(pi * i / 10) ^ 0.7 + 0.3, 1 }
            end
            FR.Ruban(G, pts, (1.6 + 1.0 * H(j, g + 68)) * eb, H(j, g + 69) < 0.18, H(j, g + 70))
        end
        -- coeur : rubans courts tres chauds qui saturent (blanc-jaune)
        for j = 1, o.nc or 14 do
            local an, el = H(j, g + 20) * TAU, (H(j, g + 21) - 0.5) * 2.6
            local dx, dy, dz = cos(an) * cos(el), sin(an) * cos(el), sin(el)
            local r1 = rb * (0.55 + 0.35 * H(j, g + 22))
            local qx, qy, qz = FR.Perp(dx, dy, dz)
            local sp = o.arc and (1.6 + 1.2 * H(j, g + 24)) * (H(j, g + 25) < 0.5 and -1 or 1) or 0     -- o.arc : spirales, plus de rayons droits
            local pts = {}
            for i = 0, 6 do
                local r = r1 * i / 6
                local ph = sp * (i / 6) ^ 1.3
                local c, sn = cos(ph), sin(ph)
                pts[#pts + 1] = { o.x + (dx * c + qx * sn) * r, o.y + (dy * c + qy * sn) * r, o.z + (dz * c + qz * sn) * r, W * 1.6 * (1 - i / 7) + 0.4, 1 }
            end
            FR.Ruban(G, pts, 2.8 * k * (1 - Lis(0.15, 0.5, t)), false, H(j, g + 23))
        end
        FR.Lueur(G, o.x, o.y, o.z, R * 3.6 * (0.5 + t), 1.0 * k * (1 - Lis(0.2, 0.75, t)))
    end
    -- 2. gerbe en etoile : part de la surface de la boule, jaillit, se recourbe et retombe un peu
    local r0 = R * 0.22
    for j = 1, n do
        local cz = math.Clamp(-0.2 + 1.15 * H(j, g), -0.25, 0.95)
        local an = H(j, g + 1) * TAU
        local hz = sqrt(max(0, 1 - cz * cz))
        local dx, dy = cos(an) * hz, sin(an) * hz
        local bx, by, bz = FR.Perp(dx, dy, cz)
        local cu = (H(j, g + 2) - 0.5) * 2.2
        local Rm = R * (0.7 + 0.7 * H(j, g + 3))
        local tt = t - 0.1 - 0.06 * H(j, g + 4)
        if tt > 0 then
            local rh = r0 + (Rm - r0) * (1 - exp(-tt * 6))
            local rt = r0 + (rh - r0) * Lis(0.12, 0.95, tt)
            if rh - rt > 1 then
                local pts = {}
                local thm = o.arc and o.arc * (1.3 + 1.5 * H(j, g + 9)) * (H(j, g + 2) < 0.5 and -1 or 1)
                if thm then                                  -- o.arc : ARC qui se recourbe (courbure qui croit le long du ruban)
                    local px, py, pz, ds = 0, 0, 0, rh / 24
                    AXX[1], AXY[1], AXZ[1] = 0, 0, 0
                    for m = 1, 24 do
                        local th = thm * ((m - 0.5) * ds / Rm) ^ 1.4
                        local c, sn = cos(th), sin(th)
                        px, py, pz = px + (dx * c + bx * sn) * ds, py + (dy * c + by * sn) * ds, pz + (cz * c + bz * sn) * ds
                        AXX[m + 1], AXY[m + 1], AXZ[m + 1] = px, py, pz
                    end
                end
                for i = 0, 12 do
                    local r = rt + (rh - rt) * i / 12
                    local q = r / Rm
                    local cb = cu * q * q * Rm * 0.55                -- le ruban se recourbe
                    local tomb = -0.3 * Rm * Lis(0.3, 1.1, tt) * q * q
                    local w = W * (0.7 + 0.9 * H(j, g + 5)) * sin(pi * i / 12) ^ 0.7 * (1 - 0.45 * Lis(0.3, 0.95, tt)) * min(1, (rh - rt) / (R * 0.45))   -- court = fin (trait, pas feuille)
                    if thm then
                        local fi = r / rh * 24
                        local i0 = min(23, floor(fi))
                        local wv = fi - i0
                        pts[#pts + 1] = { o.x + AXX[i0 + 1] + (AXX[i0 + 2] - AXX[i0 + 1]) * wv, o.y + AXY[i0 + 1] + (AXY[i0 + 2] - AXY[i0 + 1]) * wv,
                            o.z + AXZ[i0 + 1] + (AXZ[i0 + 2] - AXZ[i0 + 1]) * wv + tomb, w + 0.2, 1 }
                    else
                        pts[#pts + 1] = { o.x + dx * r + bx * cb, o.y + dy * r + by * cb, o.z + cz * r + bz * cb + tomb, w + 0.2, 1 }
                    end
                end
                FR.Ruban(G, pts, (1.15 + 0.7 * H(j, g + 6)) * k * (1 - Lis(0.5, 1.0, tt)), H(j, g + 7) < 0.34, H(j, g + 8))
            end
        end
    end
    -- 3. onde au sol : 2 anneaux de rubans qui s'elargissent (le 2e plus tard, plus large)
    for a = 1, o.anneaux or 2 do
        local ta2 = t - (a - 1) * 0.12
        if ta2 > 0 then
            local rr = R * (a == 1 and 1.6 or 2.3) * (1 - exp(-ta2 * 4.2))
            local m = a == 1 and 16 or 20
            for j = 1, m do
                local gg = g + 30 + a * 7
                local th0 = j / m * TAU + H(j, gg) * 0.4
                local span = 0.5 + 0.3 * H(j, gg + 1)
                local r = rr * (0.92 + 0.12 * H(j, gg + 2))
                local zz = sol + 3 + 4 * H(j, gg + 3)
                local pts = {}
                for i = 0, 10 do
                    local th = th0 + span * i / 10
                    pts[#pts + 1] = { o.x + cos(th) * r, o.y + sin(th) * r, zz, (a == 1 and 8 or 6) * sin(pi * i / 10) ^ 0.7 + 0.3, 1 }
                end
                FR.Ruban(G, pts, (a == 1 and 1.05 or 0.8) * k * Lis(0, 0.06, ta2) * (1 - Lis(0.4, 1.0, ta2)), H(j, gg + 4) < 0.3, H(j, gg + 5))
            end
        end
    end
    -- 4. braises nombreuses projetees
    for j = 1, 70 do
        local an, el = H(j, g + 40) * TAU, -0.1 + H(j, g + 41) * 1.3
        local v = R * (1.8 + 3.0 * H(j, g + 42))
        local tt = t - 0.08 - 0.1 * H(j, g + 44)
        local vie = 0.9 + 0.7 * H(j, g + 45)
        if tt > 0 and tt < vie then
            local x = o.x + cos(an) * cos(el) * v * tt
            local y = o.y + sin(an) * cos(el) * v * tt
            local z = o.z + sin(el) * v * tt - 320 * tt * tt
            if z > sol then FR.Braise(G, x, y, z, 1.3 + 1.4 * H(j, g + 43), (1 - tt / vie) * min(1, tt / 0.04)) end
        end
    end
    -- 5. tres peu de fumee : petites volutes gris-brun chaud semi-transparentes qui se dissipent vite (texture rub_fumee)
    FR.Fumee(G, { x = o.x, y = o.y, z = o.z + R * 0.3, R = R * 0.3, Hb = R * 0.8, taille = R * 0.2, t = t, g = g + 50, debit = 9, t0 = 0.3, t1 = 0.6, vie = 0.7, k = 0.55, pf = 1.6 })
    FR.LueurSol(G, o.x, o.y, sol, R * 5, 0.7 * k * (1 - Lis(0.25, 1.1, t)))
end
function FR.Dessiner(G, cam)
    cam = cam or EyePos()
    CX, CY, CZ = cam.x, cam.y, cam.z
    if G.rb and #G.rb > 0 then
        RubansQuads(G.rb, 3)                                    -- cendre : directement dans la scene
        DessinerRubans(G)
        FR.FUMEE_MAT = M_FUM2
        Fumees(G.fu or {})
        FR.FUMEE_MAT = nil
        G.fu = {}
    end
    local L = G.b
    local n = #L
    if FR.MODE == "flipbook" then
        if n > 0 then Flipbook(G, L, n) end
        FR.FUMEE_MAT = M_F3F
        Fumees(G.fu or {})
        FR.FUMEE_MAT = nil
    end
    if FR.MODE == "stylise" then
        if n > 0 then Stylise(G, L, n) end
        Fumees(G.fu or {})
    elseif FR.MODE == "stylise2" and n > 0 then
        local now = CurTime()
        for _, s in ipairs(L) do
            local rx, ry, rz, ux, uy, uz = Base(s[1], s[2], s[3])
            s[10], s[11], s[12], s[13], s[14], s[15] = rx, ry, rz, ux, uy, uz
            local D = s[18] or UP
            local hs = s[1] * 0.031 + s[2] * 0.047 + s[3] * 0.013
            s[5] = math.atan2(-(D[1] * rx + D[2] * ry + D[3] * rz), D[1] * ux + D[2] * uy + D[3] * uz) + 0.35 * sin(now * 6 + hs * 7) + 0.2 * sin(hs * 13)
            local fr = floor(now * 8 + hs * 3)
            s[6] = (s[6] + fr) % 4
            s[21] = (fr + floor(hs)) % 2 == 1
            s[4] = s[4] * FR.STY2.taille * (0.4 + 0.6 * s[8])
            s[8] = min(1, s[8] * 2.5)
            local dc = (G.dc or 0) * s[4]
            if dc > 0 and not s[9] then
                local dx, dy, dz = s[1] - CX, s[2] - CY, s[3] - CZ
                local l = sqrt(dx * dx + dy * dy + dz * dz) + 1e-6
                s[1], s[2], s[3] = s[1] - dx / l * dc, s[2] - dy / l * dc, s[3] - dz / l * dc
            end
        end
        for _, s in ipairs(G.br) do
            local rx, ry, rz, ux, uy, uz = Base(s[1], s[2], s[3])
            n = n + 1
            L[n] = { s[1], s[2], s[3], s[4] * 0.55, 0, 1, 0.9, s[8], nil, rx, ry, rz, ux, uy, uz, [20] = true }
        end
        G.br = {}
        -- halo orange chaud SOUS le feu (dans la scene) : la flamme est entouree de lumiere meme de jour
        local LU = G.lu
        for j = 1, n, 2 do
            local s = L[j]
            if s[7] > 0.3 and not s[20] then LU[#LU + 1] = { s[1], s[2], s[3], s[4] * 2.6, 0.32 * s[7] * s[8] * (G.k or 1) } end
        end
        local m = 0
        for j = 1, n, 2 do if L[j][7] > 0.3 and not L[j][9] and not L[j][20] then m = m + 1 end end
        if m > 0 then
            render.SetMaterial(M_D)
            mesh.Begin(MATERIAL_QUADS, m)
            for j = 1, n, 2 do
                local s = L[j]
                if s[7] > 0.3 and not s[9] and not s[20] then
                    local o = TMP[1] or {}
                    TMP[1] = o
                    for q = 1, 15 do o[q] = s[q] end
                    o[4], o[5] = s[4] * 0.95, 0
                    o[16], o[17], o[21] = s[8], nil, nil
                    Quads(TMP, 1, 255, 176, 64, 255 * 0.3 * (G.k or 1))
                end
            end
            mesh.End()
        end
        ChampHDR(L, n, G.k)
        Fumees(G.fu or {})
    end
    if FR.MODE == "stylise" or FR.MODE == "stylise2" or FR.MODE == "flipbook" then
        -- (deja dessine plus haut)
    elseif n > 0 and FR.MODE == "hdr" then
        for _, s in ipairs(L) do
            local rx, ry, rz, ux, uy, uz, fx, fy, fz = Base(s[1], s[2], s[3])
            s[10], s[11], s[12], s[13], s[14], s[15] = rx, ry, rz, ux, uy, uz
            local D = s[18]
            if D then s[5] = math.atan2(-(D[1] * rx + D[2] * ry + D[3] * rz), D[1] * ux + D[2] * uy + D[3] * uz) + s[5] end
            local dc = (G.dc or 0) * s[4]
            if dc > 0 and not s[9] then s[1], s[2], s[3] = s[1] - fx * dc, s[2] - fy * dc, s[3] - fz * dc end
        end
        for _, s in ipairs(G.br) do
            local rx, ry, rz, ux, uy, uz = Base(s[1], s[2], s[3])
            n = n + 1
            L[n] = { s[1], s[2], s[3], s[4] * 0.5, 0, 1, 0.9, s[8], nil, rx, ry, rz, ux, uy, uz, [20] = true }
        end
        G.br = {}
        -- HALO orange clair autour de la masse (dessine dans la scene, sous le feu) : la frange se fond dans une lueur, jamais plus sombre
        local m = 0
        for j = 1, n, 3 do if L[j][7] > 0.25 and not L[j][9] then m = m + 1 end end
        if m > 0 and (FR.HALO or 1) > 0 then
            render.SetMaterial(M_D)
            mesh.Begin(MATERIAL_QUADS, m)
            for j = 1, n, 3 do
                local s = L[j]
                if s[7] > 0.25 and not s[9] then
                    local o = TMP[1] or {}
                    TMP[1] = o
                    for q = 1, 15 do o[q] = s[q] end
                    o[4] = s[4] * 1.3
                    o[16], o[17] = s[8], nil
                    Quads(TMP, 1, 255, 176, 60, 255 * 0.18 * (FR.HALO or 1) * (G.k or 1))
                end
            end
            mesh.End()
        end
        ChampHDR(L, n, G.k)
    elseif n > 0 and FR.MODE == "champ" then
        for _, s in ipairs(L) do
            local rx, ry, rz, ux, uy, uz, fx, fy, fz = Base(s[1], s[2], s[3])
            s[10], s[11], s[12], s[13], s[14], s[15] = rx, ry, rz, ux, uy, uz
            local dc = (G.dc or 0) * s[4]
            if dc > 0 and not s[9] then s[1], s[2], s[3] = s[1] - fx * dc, s[2] - fy * dc, s[3] - fz * dc end
        end
        for _, s in ipairs(G.br) do
            local rx, ry, rz, ux, uy, uz = Base(s[1], s[2], s[3])
            n = n + 1
            L[n] = { s[1], s[2], s[3], s[4] * 0.7, 0, 1, 0.8 + 0.2 * s[8], s[8] * 2.6, nil, rx, ry, rz, ux, uy, uz }
        end
        -- HALO diffus orange-rouge AU-DELA de la silhouette : bouffees douces translucides posees sur le fond AVANT le feu (dedans, le feu
        -- les recouvre ; au bord, la frange rouge se fond dedans au lieu de virer au rose sur le ciel)
        local m = 0
        for j = 1, n, 3 do if L[j][7] > 0.15 and not L[j][9] then m = m + 1 end end
        if m > 0 and (FR.HALO or 1) > 0 then
            render.SetMaterial(M_D)
            mesh.Begin(MATERIAL_QUADS, m)
            for j = 1, n, 3 do
                local s = L[j]
                if s[7] > 0.15 and not s[9] then
                    local o = TMP[1] or {}
                    TMP[1] = o
                    for q = 1, 15 do o[q] = s[q] end
                    o[4] = s[4] * 1.75
                    o[16], o[17] = s[8], s[17]
                    Quads(TMP, 1, 255, 142, 40, 255 * 0.26 * (FR.HALO or 1))
                end
            end
            mesh.End()
        end
        Champ(L, n)
        G.br = {}
    elseif n > 0 then
        -- du plus loin au plus proche ; base face camera ; decalage vers la camera (dc x rayon : la masse passe devant le corps qu'elle enveloppe)
        for _, s in ipairs(L) do
            local dx, dy, dz = s[1] - CX, s[2] - CY, s[3] - CZ
            s.d2 = dx * dx + dy * dy + dz * dz
            local rx, ry, rz, ux, uy, uz, fx, fy, fz = Base(s[1], s[2], s[3])
            s[10], s[11], s[12], s[13], s[14], s[15] = rx, ry, rz, ux, uy, uz
            local dc = (G.dc or 0) * s[4]
            if dc > 0 and not s[9] then s[1], s[2], s[3] = s[1] - fx * dc, s[2] - fy * dc, s[3] - fz * dc end
        end
        table.sort(L, function(a, b) return a.d2 > b.d2 end)
        for _, C in ipairs(FR.COUCHES) do
            local m = 0
            for q0, s in ipairs(L) do
                local k = (s[7] - C.h) / (1 - C.h)
                if k > 0 and (not C.une_sur or q0 % C.une_sur == 0) then
                    local w = s[4] * C.e * (k >= 1 and 1 or k ^ 0.6)
                    if w > 0.25 then
                        m = m + 1
                        local o = TMP[m] or {}
                        TMP[m] = o
                        for j = 1, 15 do o[j] = s[j] end
                        o[17] = s[17]
                        if C.marbre then o[5] = -s[5] * 1.7 + 1.3 end          -- les marbrures tournent autrement que la bouffee
                        o[4] = w
                        o[16] = s[8]
                    end
                end
            end
            if m > 0 then
                render.SetMaterial(C.marbre and M_M or C.doux and (C.add and M_DA or M_D) or (C.add and M_BA or M_B))
                local i0 = 0
                while i0 < m do
                    local nb = min(4000, m - i0)
                    mesh.Begin(MATERIAL_QUADS, nb)
                    if i0 == 0 then Quads(TMP, nb, C.c[1], C.c[2], C.c[3], 255 * C.a)
                    else
                        local T2 = {}
                        for j = 1, nb do T2[j] = TMP[i0 + j] end
                        Quads(T2, nb, C.c[1], C.c[2], C.c[3], 255 * C.a)
                    end
                    mesh.End()
                    i0 = i0 + nb
                end
            end
        end
    end
    -- braises : points PLEINS orange-jaune (bouffee douce, translucide) + petit coeur clair additif
    local BR = G.br
    if #BR > 0 then
        for _, s in ipairs(BR) do
            local rx, ry, rz, ux, uy, uz = Base(s[1], s[2], s[3])
            s[10], s[11], s[12], s[13], s[14], s[15] = rx, ry, rz, ux, uy, uz
            s[16] = s[8]
        end
        render.SetMaterial(M_D)
        mesh.Begin(MATERIAL_QUADS, #BR)
        Quads(BR, #BR, 255, 150, 26, 255)
        mesh.End()
        for _, s in ipairs(BR) do s[4] = s[4] * 0.6 end
        render.SetMaterial(M_DA)
        mesh.Begin(MATERIAL_QUADS, #BR)
        Quads(BR, #BR, 255, 230, 140, 255)
        mesh.End()
    end
    -- lueurs douces (additif)
    local LU = G.lu
    if #LU > 0 then
        render.SetMaterial(M_L)
        mesh.Begin(MATERIAL_QUADS, #LU)
        for _, s in ipairs(LU) do
            local rx, ry, rz, ux, uy, uz = Base(s[1], s[2], s[3])
            if s[6] then rx, ry, rz, ux, uy, uz = 1, 0, 0, 0, 1, 0 end
            local w, k = s[4] * 0.5, s[5]
            local c = FR.LUEUR
            for j = 0, 3 do
                local a, b = (j == 0 or j == 3) and -w or w, j < 2 and w or -w
                V1:SetUnpacked(s[1] + rx * a + ux * b, s[2] + ry * a + uy * b, s[3] + rz * a + uz * b)
                mesh.Position(V1) mesh.TexCoord(0, (j == 0 or j == 3) and 0 or 1, j < 2 and 0 or 1) mesh.Color(c[1] * k, c[2] * k, c[3] * k, 255) mesh.AdvanceVertex()
            end
        end
        mesh.End()
    end
end
function FR.Lueur(G, x, y, z, w, k) if k > 0.005 then G.lu[#G.lu + 1] = { x, y, z, w, min(k, 1) } end end
function FR.Braise(G, x, y, z, r, a) if a > 0.02 then G.br[#G.br + 1] = { x, y, z, r * (FR.MODE == "stylise" and 2.6 or 1.6), 0, 1, 1, a } end end

-- ================================================================== formes
-- base perpendiculaire a un axe
local function Perp(ax, ay, az)
    local bx, by, bz
    if abs(az) < 0.9 then bx, by, bz = -ay, ax, 0 else bx, by, bz = 1, 0, 0 end
    local l = sqrt(bx * bx + by * by + bz * bz) + 1e-9
    bx, by, bz = bx / l, by / l, bz / l
    return bx, by, bz, ay * bz - az * by, az * bx - ax * bz, ax * by - ay * bx
end
FR.Perp = Perp

-- VOLUTES : o = { x, y, z (sommet de la masse), R (taille), t, g, debit, Lx, Ly (etendue horizontale ou elles naissent), k }
-- chaque volute = 6 bouffees le long d'un CROCHET qui monte, se recourbe sur le cote et se detache (langue courbe dans le champ)
function FR.Volutes(G, o)
    local t, g, R = o.t, o.g or 1, o.R
    local vie = o.vie or 0.55
    Naissances(t, o.debit or 6, vie, o.t0 or -1e9, o.t1 or 1e9, function(i, age, tb)
        local q = age / vie
        local sens = H(i, g) < 0.5 and -1 or 1
        local a1 = H(i, g + 1) * TAU
        local bx, by = o.x + cos(a1) * (o.Lx or R * 0.6) * H(i, g + 2), o.y + sin(a1) * (o.Ly or R * 0.6) * H(i, g + 2)
        local ex, ey = EyePos().y - by, -(EyePos().x - bx)              -- cote a l'ecran
        local le = sqrt(ex * ex + ey * ey) + 1e-6
        ex, ey = ex / le * sens, ey / le * sens
        local mont = R * (0.4 + 1.6 * q)
        for j = 0, 8 do
            local u = j / 8
            local an = u * 2.2 * (0.5 + q)                                  -- le crochet se referme en montant
            local px = R * 0.55 * (1 - cos(an))
            local pz = R * 0.55 * sin(an) * 1.3
            local r = R * 0.36 * (1 - 0.5 * u) * (1 - 0.4 * q) * (o.k or 1)
            B(G, bx + ex * px, by + ey * px, o.z + mont + pz, r, 0, i + j, (1.0 - 0.3 * u) * (1 - 0.35 * q), 1)
        end
    end)
end

-- BOULE : o = { x, y, z, R, t, g, k (intensite 0..1), Pos = function(tb) -> x, y, z (position passee : trainee), trainee (s) }
function FR.Boule(G, o)
    local R, t, g, k = o.R, o.t, o.g or 1, o.k or 1
    Naissances(t, 70, 0.42, -1e9, 1e9, function(i, age, tb)
        local q = age / 0.42
        local a1, a2 = H(i, g) * TAU, (H(i, g + 1) - 0.5) * pi
        local dx, dy, dz = cos(a1) * cos(a2), sin(a1) * cos(a2), sin(a2)
        local d = R * (0.12 + 0.42 * q) * (0.5 + 0.5 * H(i, g + 2))
        local x, y, z = o.x, o.y, o.z
        local D = UP
        if o.Pos then
            x, y, z = o.Pos(tb + age * 0.15)                                   -- nee pres de la boule, elle reste un peu en arriere
            local x0, y0, z0 = o.Pos(t)
            local x1, y1, z1 = o.Pos(t - 0.03)
            D = { x1 - x0, y1 - y0, z1 - z0 + 1.0 * sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2 + 1e-6) }
        end
        local r = R * (0.5 + 0.2 * H(i, g + 3)) * (0.75 + 0.35 * sin(pi * min(1, q * 1.3))) * k
        B(G, x + dx * d, y + dy * d, z + dz * d + R * 0.15 * q, r, 0.35 * sin(age * 6 + i), i, 1.05 - 0.55 * q ^ 1.6, 1, nil, nil, D)
    end)
    if o.Pos and (o.trainee or 0) > 0 then
        local tr = o.trainee
        Naissances(t, 70, tr, -1e9, 1e9, function(i, age, tb)
            local q = age / tr
            local x, y, z = o.Pos(tb)
            local a1 = H(i, g + 7) * TAU
            local w = R * 0.25 * q
            local r = R * (0.4 - 0.25 * q) * (0.8 + 0.3 * H(i, g + 8)) * k
            local x2, y2, z2 = o.Pos(tb - 0.02)
            B(G, x + cos(a1) * w, y + sin(a1) * w, z + R * 0.5 * q * q, r, 0.3 * sin(age * 7 + i), i + 1, 0.95 - 0.95 * q ^ 0.8, 1, nil, nil, { x2 - x, y2 - y, z2 - z + 2 })
        end)
    end
    FR.Lueur(G, o.x, o.y, o.z, R * 5, 0.3 * k)
end

-- JET : flux continu et plein le long d'un chemin. o = { P = function(s) -> x, y, z (s de 0 a 1), Lg (longueur), t (age), v (vitesse u/s),
--   te (duree d'emission), r0, r1 (rayon au depart / a l'arrivee), g, debit, etal (etalement a l'arrivee : u), chute (gouttes qui tombent 0..1),
--   sol (z du sol pour les gouttes) }
function FR.Jet(G, o)
    local t, v, Lg, g = o.t, o.v, max(o.Lg, 1), o.g or 1
    local debit = o.debit or max(70, v / 6)
    local tv = Lg / v
    local etal = o.etal or 26
    Naissances(t, debit, tv + 0.22, 0, o.te or 0.3, function(i, age, tb)
        local s = age * v / Lg
        local r0, r1 = o.r0 or 7, o.r1 or 15
        local fin = 1 - Lis(0.75, 1, (tb - (o.te or 0.3) + 0.12) / 0.12)    -- queue du jet : la derniere matiere est plus fine
        local fq = 0.55 + 0.45 * Lis(0, 0.08, tb)                             -- tete qui se forme a la sortie
        if s <= 1 then
            local x, y, z = o.P(s)
            local x2, y2, z2 = o.P(min(1, s + 0.02))
            local ax, ay, az = x2 - x, y2 - y, z2 - z
            local l = sqrt(ax * ax + ay * ay + az * az) + 1e-6
            local bx, by, bz, cx, cy, cz = Perp(ax / l, ay / l, az / l)
            local r = (r0 + (r1 - r0) * s) * (0.78 + 0.36 * H(i, g)) * (0.85 + 0.2 * sin(age * 18 + i)) * fin * fq
            local an = H(i, g + 1) * TAU + age * 9
            local w = r * 0.6 * sqrt(H(i, g + 2))
            -- goutte qui se detache et tombe (liquide)
            local dz = 0
            if o.chute and H(i, g + 6) < o.chute and s > 0.25 then
                local ta = (s - 0.25) * Lg / v
                dz = -0.5 * 620 * ta * ta
                r = r * 0.55
            end
            if not (o.sol and z + dz < o.sol + r * 0.3) then
                B(G, x + (bx * cos(an) + cx * sin(an)) * w, y + (by * cos(an) + cy * sin(an)) * w, z + (bz * cos(an) + cz * sin(an)) * w + dz,
                    r * 0.85, 0.35 * sin(age * 9 + i), i, 1.02 - 0.22 * s, 1, nil, nil, { -ax / l, -ay / l, -az / l + 0.3 })
            end
        else
            -- arrivee : la matiere s'etale autour du point d'arrivee (sur la surface touchee) et se refroidit
            local q = (age - tv) / 0.22
            local x, y, z = o.P(1)
            local a1, a2 = H(i, g + 4) * TAU, (H(i, g + 5) - 0.35) * 1.6
            local d = etal * (0.3 + 0.7 * q) * (0.5 + 0.5 * H(i, g + 2))
            local r = r1 * (0.9 + 0.3 * H(i, g)) * (1 - 0.35 * q) * fin
            local nx, ny, nz = o.nx or 0, o.ny or 0, o.nz or 0                 -- normale de la surface touchee (vers l'exterieur)
            B(G, x + cos(a1) * cos(a2) * d + nx * d * 0.5, y + sin(a1) * cos(a2) * d + ny * d * 0.5, z + sin(a2) * d + nz * d * 0.5 + 10 * q,
                r * 0.85, 0.35 * sin(age * 7 + i), i, 1.0 - 0.6 * q, 1, nil, nil, UP)
        end
    end)
end

-- COLONNE : o = { x, y, z (base), R (rayon de base), Hc (hauteur), t, g, k (intensite), debit, vie }
function FR.Colonne(G, o)
    local R, Hc, t, g, k = o.R, o.Hc, o.t, o.g or 1, o.k or 1
    local vie = o.vie or 0.7
    Naissances(t, o.debit or 44, vie, o.t0 or -1e9, o.t1 or 1e9, function(i, age, tb)
        local q = age / vie
        local a1 = H(i, g) * TAU
        local d = R * 0.45 * sqrt(H(i, g + 1)) * (1 - 0.4 * q)
        local sw = R * 0.18 * sin(age * 6 + i * 1.3)
        local r = R * (0.5 + 0.7 * H(i, g + 2) ^ 1.5) * (0.32 + 0.85 * sin(pi * min(1, q * 1.25))) * (1 - 0.35 * q) * k
        local cu = Lis(0.45, 1, q)                                                  -- volute qui s'enroule en se detachant
        sw = sw + cu * R * 0.5 * sin(i * 2.3 + q * 5)
        local et = 1 + 1.5 * Lis(0.5, 1, q)
        local rot = et > 1.05 and 0.6 * cos(i * 2.3 + q * 5) or H(i, g + 3) * TAU + age * 2.5 * (H(i, g + 4) - 0.5)
        B(G, o.x + cos(a1) * d + sw, o.y + sin(a1) * d, max(o.z + R * 0.35 + Hc * (q ^ 0.85), o.z + r * 0.8), r, 0.3 * sin(age * 5 + i), i, (1.05 - q ^ 1.25) * (1 - 0.2 * Lis(0.5, 1, q)), 1, nil, nil, UP)
    end)
    FR.Fumee(G, { x = o.x, y = o.y, z = o.z + Hc * 0.95, R = R * 0.5, Hb = Hc * 0.9, taille = R * 1.1, t = t, g = g + 40, debit = 6, k = k, t0 = o.t0, t1 = o.t1 })
    FR.LueurSol(G, o.x, o.y, o.z, R * 6, 0.35 * k)
    FR.Lueur(G, o.x, o.y, o.z + Hc * 0.4, (R + Hc) * 2.2, 0.3 * k)
end

-- MUR (nappe dressee) : o = { ax, ay, az, bx, by, bz (segment de base), Hm (hauteur), t, g, k, ep (epaisseur) }
function FR.Mur(G, o)
    local t, g, k, Hm = o.t, o.g or 1, o.k or 1, o.Hm
    local dx, dy, dz = o.bx - o.ax, o.by - o.ay, o.bz - o.az
    local lg = sqrt(dx * dx + dy * dy + dz * dz) + 1e-6
    local px, py = -dy / lg, dx / lg
    local rr = Hm * 0.3
    local vie = 0.75
    Naissances(t, o.debit or max(40, lg / rr * 14), vie, o.t0 or -1e9, o.t1 or 1e9, function(i, age, tb)
        local q = age / vie
        local u = H(i, g)
        local e = ((o.ep or rr * 0.5)) * (H(i, g + 1) - 0.5)
        local r = rr * (0.7 + 0.35 * H(i, g + 2)) * (0.9 + 0.2 * sin(pi * min(1, q * 1.5))) * (1 - 0.4 * q) * k
        B(G, o.ax + dx * u + px * e + 6 * sin(age * 7 + i), o.ay + dy * u + py * e, o.az + dz * u + max(rr * 0.4 + Hm * q ^ 0.9, r * 0.8), r,
            0.3 * sin(age * 5 + i), i, (1.05 - q ^ 1.3) * (1 - 0.2 * Lis(0.5, 1, q)), 1, nil, nil, UP)
    end)
end

-- VAGUE qui deferle : crete le long du segment (ax..bx) qui avance de av (u/s) dans la direction (dx, dy) ; o = { ax, ay, bx, by, z (sol),
--   dx, dy, Hv (hauteur), t, g, k }
function FR.Vague(G, o)
    local t, g, k, Hv = o.t, o.g or 1, o.k or 1, o.Hv
    local sx, sy = o.bx - o.ax, o.by - o.ay
    local lg = sqrt(sx * sx + sy * sy) + 1e-6
    local av = o.av or 0
    local rr = Hv * 0.18
    local vie = 0.6
    Naissances(t, o.debit or max(90, lg / rr * 26), vie, -1e9, 1e9, function(i, age, tb)
        local q = age / vie
        local u = H(i, g)
        local x0, y0 = o.ax + sx * u + o.dx * av * t, o.ay + sy * u + o.dy * av * t
        local r, x, y, z, h, dir
        if H(i, g + 5) < 0.6 then
            -- CORPS de la vague : remplit le profil (pente douce a l'arriere, face raide a l'avant), la matiere monte vers la crete
            local u = H(i, g + 6) ^ 0.6
            local zt = Hv * 0.85 * sin(u * pi * 0.5) ^ 1.3
            x, y = x0 - o.dx * Hv * 0.95 * (1 - u), y0 - o.dy * Hv * 0.95 * (1 - u)
            z = o.z + rr * 0.45 + zt * (0.3 + 0.7 * q)
            r = rr * (0.85 + 0.3 * H(i, g + 2)) * (0.75 + 0.45 * u) * k
            h = 1.05 - 0.3 * q
            dir = { o.dx * 0.6, o.dy * 0.6, 1 }
        else
            -- levre : part de la crete, s'enroule vers l'avant et retombe a mi-hauteur
            local fi = 2.5 * q
            local Rc = Hv * 0.32
            x, y = x0 + o.dx * Rc * sin(fi), y0 + o.dy * Rc * sin(fi)
            z = o.z + rr * 0.45 + Hv * 0.82 - Rc * (1 - cos(fi))
            r = rr * (0.85 + 0.3 * H(i, g + 2)) * (1 - 0.4 * q) * k
            h = 1.05 - q ^ 1.1
            dir = { o.dx, o.dy, 0.8 }
        end
        B(G, x, y, z, r, dir and 0.3 * sin(age * 6 + i) or H(i, g + 3) * TAU + age * 3 * (H(i, g + 4) - 0.5), i, h, 1, nil, nil, dir)
    end)
end

-- PERSONNE : feu pose sur une personne (l'enveloppe, monte en flammes au-dessus des epaules) ; o = { x, y, z (pieds), yaw (radians, ou nil),
--   vx, vy (direction du lanceur : on degage un peu le visage), t, g, k (intensite 0..1), h0 (hauteur du point touche) }
local PROF = { { 0, 8, 9 }, { 8, 8.5, 7 }, { 22, 8.5, 6.5 }, { 34, 10.5, 7.5 }, { 44, 12.5, 8.5 }, { 52, 14, 8.5 }, { 57, 13, 8 }, { 60, 6, 6 }, { 72, 6.5, 7.5 } }
local function Prof(h)
    if h <= PROF[1][1] then return PROF[1][2], PROF[1][3] end
    for i = 1, #PROF - 1 do
        local a, b = PROF[i], PROF[i + 1]
        if h <= b[1] then local q = (h - a[1]) / (b[1] - a[1]) return a[2] + (b[2] - a[2]) * q, a[3] + (b[3] - a[3]) * q end
    end
    return PROF[#PROF][2], PROF[#PROF][3]
end
FR.Prof = Prof
function FR.Personne(G, o)
    local t, g, k = o.t, o.g or 1, o.k or 1
    if k <= 0.01 then return end
    local yaw = o.yaw or 0
    local fx, fy = cos(yaw), sin(yaw)
    local sx, sy = fy, -fx
    local th0 = o.vx and math.atan2(o.vx * fx + o.vy * fy, o.vx * sx + o.vy * sy) or pi * 0.5
    local vie = 0.55
    local h0 = o.h0 or 42
    local ep = EyePos()
    local ex, ey = ep.x - o.x, ep.y - o.y
    local thc = math.atan2(ex * fx + ey * fy, ex * sx + ey * sy)          -- cote camera (repere du corps)
    Naissances(t, 120, vie, o.t0 or -1e9, o.t1 or 1e9, function(i, age, tb)
        local q = age / vie
        local th = H(i, g + 11) < 0.55 and thc + (H(i, g) - 0.5) * pi * 1.1 or H(i, g) * TAU
        local dth = (th - th0 + pi) % TAU - pi
        local hn = 4 + 56 * H(i, g + 1) ^ 0.75                          -- plus de feu sur le haut du corps
        local pa, pb = Prof(hn)
        local dtc = (th - thc + pi) % TAU - pi
        local mont = (40 + 50 * H(i, g + 2)) * age                          -- le feu monte le long du corps puis au-dessus
        local hh = hn + mont
        local face = 1 - 0.85 * exp(-(dtc / 0.75) ^ 2) * Lis(46, 56, hh) * (1 - Lis(76, 88, hh))    -- visage degage cote camera (cible lisible)
        local pa2, pb2 = Prof(min(hh, 70))
        local ec = 1 + 5 * q + 3 * H(i, g + 3)
        if hh > 60 then pa2, pb2 = pa2 * (1 - Lis(60, 90, hh) * 0.6), pb2 * (1 - Lis(60, 90, hh) * 0.6) end
        local c, sn = cos(th), sin(th)
        local x = o.x + sx * c * (pa2 + ec) + fx * sn * (pb2 + ec)
        local y = o.y + sy * c * (pa2 + ec) + fy * sn * (pb2 + ec)
        local r = (6 + 9 * H(i, g + 4) ^ 1.4) * (0.8 + 0.35 * sin(pi * min(1, q * 1.4))) * (1 - 0.4 * q) * face * k
        local et = 1 + 1.4 * Lis(0.5, 1, q)
        B(G, x, y, max(o.z + hh, o.z + r * 0.8), r, 0.3 * sin(age * 5 + i), i,
            (1.06 - q ^ 1.15) * (0.7 + 0.3 * k) * (1 - 0.2 * Lis(0.5, 1, q)), 1, nil, nil, UP)
    end)
    FR.Fumee(G, { x = o.x, y = o.y, z = o.z + 80, R = 12, Hb = 80, taille = 24, t = t, g = g + 40, debit = 6 * k, k = k, t0 = o.t0, t1 = o.t1 })
    FR.LueurSol(G, o.x, o.y, o.z, 150, 0.4 * k)
    FR.Lueur(G, o.x, o.y, o.z + 40, 190, 0.28 * k)
end

-- FLAQUE de feu au sol : bouffees POSEES A PLAT (meme matiere, meme couches) + petites flammes qui montent ; o = { x, y, z (sol), R, t, g, k }
function FR.Flaque(G, o)
    local R, t, g, k = o.R, o.t, o.g or 1, o.k or 1
    if R < 1 or k <= 0.01 then return end
    for j = 1, 9 do
        local a1 = H(j, g) * TAU + t * 0.25 * (H(j, g + 1) - 0.5)
        local d = (j == 1 and 0 or R * (0.35 + 0.3 * H(j, g + 2)))
        local r = R * (j == 1 and 0.7 or 0.42 + 0.12 * H(j, g + 3)) * (0.95 + 0.05 * sin(t * 3 + j))
        B(G, o.x + cos(a1) * d, o.y + sin(a1) * d, o.z + 0.6 + 0.05 * j, r, H(j, g + 4) * TAU + t * 0.4 * (H(j, g + 5) - 0.5), j, 0.86 * k + 0.1, 1, true)
    end
    local vie = 0.5
    Naissances(t, 26 * k, vie, -1e9, 1e9, function(i, age, tb)
        local q = age / vie
        local a1 = H(i, g + 7) * TAU
        local d = R * 0.7 * sqrt(H(i, g + 8))
        local r = R * (0.2 + 0.1 * H(i, g + 9)) * (1 - 0.4 * q) * (0.6 + 0.4 * k)
        B(G, o.x + cos(a1) * d, o.y + sin(a1) * d, o.z + r * 0.5 + 34 * age, r, 0.3 * sin(age * 5 + i), i, 0.95 - q ^ 1.2, 1, nil, nil, UP)
    end)
end

-- BRAISES qui s'echappent : o = { x, y, z, R (rayon de naissance), Hb (montee), t, g, debit, k }
function FR.Braises(G, o)
    local t, g = o.t, o.g or 1
    FR.NAIS_BRUT = true
    Naissances(t, o.debit or 22, 1.0, o.t0 or -1e9, o.t1 or 1e9, function(i, age, tb)
        local q = age / (0.7 + 0.3 * H(i, g))
        if q < 1 then
            local a1 = H(i, g + 1) * TAU
            local d = (o.R or 20) * (0.4 + 0.6 * H(i, g + 2)) * (1 + 0.6 * q)
            FR.Braise(G, o.x + cos(a1 + q * 2) * d, o.y + sin(a1 + q * 2) * d, o.z + (o.Hb or 80) * q + 10 * H(i, g + 3), 1.6 + 1.2 * H(i, g + 4),
                (o.k or 1) * min(1, age / 0.06) * (1 - q))
        end
    end)
end

