-- oink.industries
-- lua source: addons/ark_catalyseurs/lua/ark_catalyseurs/cl_rendu.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────
--
-- CATALYSEURS ET EMPREINTES : le rendu en jeu.
--
-- LAME. Les armes de kenjutsu marquent le modèle qu'elles dessinent
-- (SWEP:ArkMarquerDessin : _arkDrawnEnt, _arkDrawnFrame). On ajuste UNE fois
-- par modèle la ligne de la lame sur ses vrais sommets (garde -> pointe, comme
-- au studio des vidéos de la boutique), dans le repère de l'os qui porte la
-- lame ; chaque image, la matrice de cet os la pose dans le monde. Un modèle
-- qui n'a pas une lame nette (éventail, griffes, flûte) ne reçoit rien.
-- DEUX LAMES (12/12/2026, report « le catalyseur ne se met que sur une seule lame
-- des kenjutsuka ») : la lame de la main gauche a sa propre marque
-- (SWEP:ArkMarquerDessinGauche : _arkDrawnEntL, _arkDrawnFrameL ; style à deux
-- lames, Kiba, Kabutowari, griffes, lame de chakra) et son propre état (st.lameG),
-- même effet, même niveau que la droite ; son sens se lit depuis la main gauche.
-- Elle compte pour une lame dans MAX_LAMES et pour une place de pleine qualité.
--
-- PAS. Appui détecté sur l'os du pied : presque immobile dans le monde et près
-- du sol, une fois par appui (même règle qu'au studio).
--
-- COÛT. Ensemble actif relevé à 4 Hz (porteurs, distance, budget) : sans
-- porteur, les hooks sortent à la première ligne. Au plus MAX_LAMES lames et
-- MAX_PAS marcheurs, les plus proches ; rien au-delà de DIST_MAX ; débits
-- divisés par deux au-delà de DIST_LOIN. Le joueur peut tout couper chez lui
-- (ark_catalyseurs 0), le staff pour tous (ark_catalyseurs_actif 0).
-- 08/12/2026 : rien de dessiné hors du champ, pleine qualité pour les N_PLEIN plus
-- proches dans le champ, niveau léger pour les autres (détail plus bas, « FPS »).
--
-- AURA DE RECHARGE (16/11/2026). Pendant une recharge de chakra où l'aura portée
-- remplace la lueur commune (le serveur lève Ark_AuraRecharge), l'aura est jouée
-- sur les os du joueur : segments du corps, sol, haut de la tête, mains, comme au
-- studio des vidéos. Montée douce sur 0,8 s ; à l'arrêt, plus d'émission et les
-- dernières lueurs s'éteignent. Première personne : os recalculés, et ce qui
-- frôle l'œil s'efface (rien ne bouche l'écran). Au plus MAX_AURAS, les plus proches.

if SERVER then return end

local C = ARK_CATALYSEURS
local O = ARK_CATALYSEURS_OBJETS
local R = {}
ARK_CATALYSEURS_RENDU = R

local CV_JOUEUR = CreateClientConVar("ark_catalyseurs", "1", true, false,
    "Afficher les catalyseurs de lame et les empreintes de pas des joueurs (0 = rien)", 0, 1)
local CV_LUMIERE = CreateClientConVar("ark_catalyseurs_lumiere", "1", true, false,
    "Lumière colorée des catalyseurs sur les modèles proches (0 = sans)", 0, 1)

local DIST_MAX   = 1500
local DIST_LOIN  = 700
local DIST_LUM   = 600
local MAX_LAMES  = 8
local MAX_PAS    = 10
local MAX_LUM    = 4
local MAX_AURAS  = 8
local DIST_MAX2, DIST_LOIN2, DIST_LUM2 = DIST_MAX * DIST_MAX, DIST_LOIN * DIST_LOIN, DIST_LUM * DIST_LUM
-- Plafonds de sprites vivants par état (16/11/2026, retour « l'Essaim fait crash les gens ») : le sien,
-- celui des autres ; divisés par deux au loin. Multipliés par le garde-fou de temps : si les catalyseurs
-- coûtent plus de COUT_HAUT ms par image chez ce joueur, tous les plafonds baissent (jusqu'à x0,2),
-- et remontent sous COUT_BAS. Aucun effet ne peut donc ralentir un PC, quel qu'il soit.
local BUDGET = {lame = {450, 180}, aura = {400, 160}, pas = {140, 80}}
-- 3,5 et 1,8 ms jusqu'au 08/12/2026 soir : trop haut, une guerre à 79 joueurs restait sous le seuil à 2 ms par image.
local COUT_HAUT, COUT_BAS = 2.0, 1.0
-- Mode léger (hélices moins fines, éclairs et filets sur une couche) : lames au loin, ou garde-fou sous 0,6.
local LEGER_SOUS = 0.6
local gouverneur, coutMoyen = 1, 0
-- 08/12/2026 (FPS ; profil en direct pendant la guerre, 74 joueurs : ce crochet était le plus cher chez 2 joueurs sur 3,
-- 1,6 à 2 ms par image). Trois leviers, rien ne change de près :
--   1. HORS CHAMP. Chaque état a une sphère prudente (l'axe de l'effet et son enveloppe, ses sprites relevés toutes les
--      RAYON_TOUS s, + RAYON_MARGE + le chemin fait depuis le relevé). Une sphère entièrement hors du champ prudent
--      (ARK_NV2_VUE, règle du Futon validée en jeu : cône et pyramide élargis, vues de l'eau comprises ; sans elle, rien
--      n'est rejeté) n'est pas dessinée. Hors de l'écran, une aura ou des pas ne sont simulés que toutes les HORS_DT s, le
--      temps passé rattrapé d'un coup (rien ne fige ni ne saute au retour). Une lame hors de l'écran n'est déjà plus
--      simulée : le jeu ne dessine pas le katana, la marque de dessin manque.
--   2. PLEINE QUALITÉ, comme avant, pour les siens et les N_PLEIN plus proches DANS LE CHAMP (par sorte : lames, auras,
--      pas ; un état hors champ ne prend pas de place). Les autres en niveau léger : moitié des débits et du plafond de
--      sprites (quart au-delà de DIST_TRES_LOIN), mode léger.
--   3. GARDE-FOU À DEUX ÉTAGES. La pleine qualité baisse au-dessus de COUT_HAUT (2 ms) ; le niveau léger dès
--      COUT_HAUT_SEC. Le coût compté est celui de l'IMAGE, toutes passes comprises (reflet et réfraction de l'eau, écran),
--      simulation comprise. R.Cout() rend aussi la part de la simulation seule (R.Image), pour la lire en direct.
--   Dans le reflet de l'eau, seuls les effets en pleine qualité sont dessinés.
local N_PLEIN = 4
local DIST_TRES_LOIN = 1100
local DIST_TRES_LOIN2 = DIST_TRES_LOIN * DIST_TRES_LOIN
local COUT_HAUT_SEC, COUT_BAS_SEC = 1.2, 0.6
-- Durée de vie des sprites nés d'un pas, au niveau léger (09/12/2026, C.Pas) : la traînée d'empreintes raccourcit.
local VIE_PAS_LEGER, VIE_PAS_TRES_LOIN = 0.6, 0.4
local HORS_DT = 0.06
local RAYON_TOUS, RAYON_MARGE = 0.1, 60
local gouvSec = 1
-- coutSim : moyenne glissante, en ms par image, du temps passé dans R.Image (simulation de tous les états).
-- Le reste de coutMoyen est le dessin.
local coutSim = 0
R.Cout = function() return coutMoyen, gouverneur, gouvSec, coutSim end

-- [ply] = { lameId, lame (état moteur), lameVu, lameOk, lameG (lame gauche), lameGVu, lameGOk, pasId, pas, pasOk,
--          appui = {}, ... }
local etats = {}
R.Etats = etats

local function Actif()
    return CV_JOUEUR:GetBool() and (not O.CV_ACTIF or O.CV_ACTIF:GetBool())
end

------------------------------------------------------------------------
-- La ligne de la lame, par modèle (v2, 15/11/2026)
------------------------------------------------------------------------
-- La v1 (14/11) supposait une lame posée le long d'un axe du modèle, droite, et
-- la pointe au bout le plus loin de l'origine. Retour de Slayn en jeu : sur
-- certains skins le catalyseur se plaçait mal. Les skins ont des lames en biais
-- dans leur repère, des lames courbes, des origines au milieu de la lame. Donc :
--   - l'axe de la lame = l'axe principal des sommets (pas un axe du modèle) ;
--   - le centre de la lame est ajusté par une COURBE (2e degré), le moteur la
--     suit (base, pointe et flèche : C.courbe) ;
--   - les deux sens sont calculés ; en jeu, la garde est le bout le plus proche
--     de la main qui tient l'arme (décidé une fois par modèle).
-- [clé] = géométrie ou false (pas une lame). Clé = modèle, ou « modèle#n » pour
-- un skin dessiné en morceau de maillage brut (DessinerPlace, sh_katana_skins).
local geos, fileGeo, enFile = {}, {}, {}
R.Geos = geos

local NB = 60

-- Axe principal d'une covariance 3x3 symétrique { xx, xy, xz, yy, yz, zz }
-- (puissance itérée), en retirant l'axe déjà trouvé s'il y en a un.
local function axePrincipal(c, exclu)
    local v = Vector(0.577, 0.577, 0.577)
    if exclu then v = v - exclu * v:Dot(exclu); if v:Length() < 1e-3 then v = Vector(0.8, -0.6, 0) - exclu * (0.8 * exclu.x - 0.6 * exclu.y) end; v:Normalize() end
    for _ = 1, 60 do
        local n = Vector(c[1] * v.x + c[2] * v.y + c[3] * v.z,
                         c[2] * v.x + c[4] * v.y + c[5] * v.z,
                         c[3] * v.x + c[5] * v.y + c[6] * v.z)
        if exclu then n = n - exclu * n:Dot(exclu) end
        local l = n:Length()
        if l < 1e-12 then break end
        v = n / l
    end
    return v
end

-- Moindres carrés du 2e degré : y = a + b t + c t² (Cramer sur les équations normales).
local function quadratique(ts, ys)
    local n = #ts
    if n < 3 then return nil end
    local s0, s1, s2, s3, s4, y0, y1, y2 = n, 0, 0, 0, 0, 0, 0, 0
    for i = 1, n do
        local t, y = ts[i], ys[i]
        local t2 = t * t
        s1 = s1 + t; s2 = s2 + t2; s3 = s3 + t2 * t; s4 = s4 + t2 * t2
        y0 = y0 + y; y1 = y1 + y * t; y2 = y2 + y * t2
    end
    local function det(a, b, c, d, e, f, g, h, i) return a * (e * i - f * h) - b * (d * i - f * g) + c * (d * h - e * g) end
    local D = det(s0, s1, s2, s1, s2, s3, s2, s3, s4)
    if math.abs(D) < 1e-12 then return nil end
    return det(y0, s1, s2, y1, s2, s3, y2, s3, s4) / D,
           det(s0, y0, s2, s1, y1, s3, s2, y2, s4) / D,
           det(s0, s1, y0, s1, s2, y1, s2, s3, y2) / D
end

-- Moindres carrés du 1er degré : y = a + b t (c = 0).
local function lineaire(ts, ys)
    local n = #ts
    if n < 2 then return nil end
    local sx, sy, sxx, sxy = 0, 0, 0, 0
    for i = 1, n do
        local t, y = ts[i], ys[i]
        sx = sx + t; sy = sy + y; sxx = sxx + t * t; sxy = sxy + t * y
    end
    local den = n * sxx - sx * sx
    if math.abs(den) < 1e-12 then return nil end
    local b = (n * sxy - sx * sy) / den
    return (sy - b * sx) / n, b, 0
end

-- Un sens de la lame : tranches `tr` (indice 1 = bout du talon), garde, courbe.
-- L = longueur en unités. Le centre de la lame est ajusté sur les tranches de
-- la LAME seule : ni la garde et ses ornements (tranches trop larges), ni la
-- pointe effilée (dernier 7 %), qui tiraient la courbe hors de la lame. Une
-- courbe (2e degré) n'est gardée que si elle repose sur assez de tranches et
-- ne s'écarte pas de la droite de plus de 12 % de la longueur ; sinon, droite.
local function unSens(tr, pointA, L)
    local function ext(t) return t and math.max(t.amax - t.amin, t.bmax - t.bmin) or 0 end
    local kg, eg = nil, 0
    for k = math.floor(NB * 0.08), math.floor(NB * 0.5) do if ext(tr[k]) > eg then kg, eg = k, ext(tr[k]) end end
    local lames = {}
    for k = math.floor(NB * 0.55), math.floor(NB * 0.9) do if tr[k] then lames[#lames + 1] = ext(tr[k]) end end
    table.sort(lames)
    local mediane = lames[math.max(1, math.floor(#lames / 2))] or 0
    local nette = kg ~= nil and eg > mediane * 1.6
    local tG = nette and (kg / NB + 0.01) or 0.3
    local cand = {}
    for k = 1, NB do
        local t = tr[k]
        local s = (k - 0.5) / NB
        if t and s > tG + 0.06 and s < 0.93 then cand[#cand + 1] = { s = s, t = t, w = ext(t) } end
    end
    if #cand < 2 then
        cand = {}
        for k = 1, NB do
            local t = tr[k]
            local s = (k - 0.5) / NB
            if t and s > tG and s < 0.995 then cand[#cand + 1] = { s = s, t = t, w = ext(t) } end
        end
    end
    local ws = {}
    for i, c in ipairs(cand) do ws[i] = c.w end
    table.sort(ws)
    local wm = ws[math.max(1, math.ceil(#ws / 2))] or 0
    local ts, us, vs, lu, lv = {}, {}, {}, {}, {}
    for _, c in ipairs(cand) do
        lu[#lu + 1] = c.t.amax - c.t.amin
        lv[#lv + 1] = c.t.bmax - c.t.bmin
        if c.w <= wm * 1.5 + 0.3 then
            ts[#ts + 1] = c.s; us[#us + 1] = (c.t.amin + c.t.amax) * 0.5; vs[#vs + 1] = (c.t.bmin + c.t.bmax) * 0.5
        end
    end
    -- Largeur de la lame (du tranchant au dos) : 3e quartile des tranches après
    -- la garde, TOUTES comprises (les larges ne sont écartées que pour la ligne) :
    -- un couperet a une lame large et une longue poignée fine. Règle la taille de
    -- l'effet et son étalement.
    table.sort(lu)
    local largeur = lu[math.max(1, math.ceil(#lu * 0.75))] or 0
    table.sort(lv)
    local epaisseur = lv[math.max(1, math.ceil(#lv * 0.75))] or 0
    local ua, ub, uc = lineaire(ts, us)
    local va, vb, vc = lineaire(ts, vs)
    if not ua or not va then return nil end
    if #ts >= 8 and ts[#ts] - ts[1] >= 0.4 then
        local qa, qb, qc = quadratique(ts, us)
        local ra, rb, rc = quadratique(ts, vs)
        if qa and ra then
            local solide = true
            for _, t in ipairs({ tG, (tG + 0.985) * 0.5, 0.985 }) do
                local du = (qa + qb * t + qc * t * t) - (ua + ub * t)
                local dv = (ra + rb * t + rc * t * t) - (va + vb * t)
                if math.sqrt(du * du + dv * dv) > 0.12 * L then solide = false end
            end
            if solide then ua, ub, uc, va, vb, vc = qa, qb, qc, ra, rb, rc end
        end
    end
    local ecart = 0
    for i = 1, #ts do
        local t = ts[i]
        ecart = math.max(ecart, math.abs(us[i] - (ua + ub * t + uc * t * t)), math.abs(vs[i] - (va + vb * t + vc * t * t)))
    end
    local tP = 0.985
    return {
        point = function(t) return pointA(t, ua + ub * t + uc * t * t, va + vb * t + vc * t * t) end,
        tG = tG, tP = tP, garde = nette and eg / math.max(mediane, 1e-3) or 0, ecart = ecart, largeur = largeur, epaisseur = epaisseur,
    }
end

-- LE CALCUL EST ÉTALÉ (16/12/2026) : d'un seul coup, il figeait le jeu 90 à 390 ms quand un effet de lame apparaissait
-- sur une arme pas encore calée. La file (Think, plus bas) le lance par tranches ; Souffler rend la main quand la
-- tranche est finie. Appelé d'ailleurs (banc, studio), Calculer reste d'une traite.
local TRANCHE = 0.0015            -- secondes de calcul par image
local parTranches, finTranche = false, 0
local function Souffler()
    if parTranches and SysTime() > finTranche then coroutine.yield() end
end

-- Covariance et axes principaux d'un nuage de points (centre, a1 le long, a2, a3).
local function axes(pts)
    local c = Vector(0, 0, 0)
    for i, p in ipairs(pts) do
        c = c + p
        if i % 128 == 0 then Souffler() end
    end
    c = c / #pts
    local cov = { 0, 0, 0, 0, 0, 0 }
    for i, p in ipairs(pts) do
        if i % 128 == 0 then Souffler() end
        local x, y, z = p.x - c.x, p.y - c.y, p.z - c.z
        cov[1] = cov[1] + x * x; cov[2] = cov[2] + x * y; cov[3] = cov[3] + x * z
        cov[4] = cov[4] + y * y; cov[5] = cov[5] + y * z; cov[6] = cov[6] + z * z
    end
    local a1 = axePrincipal(cov)
    local a2 = axePrincipal(cov, a1)
    local a3 = a1:Cross(a2); a3:Normalize()
    return c, a1, a2, a3
end

-- LE REPÈRE DES SOMMETS (vérifié en images sur 12 skins le 15/11/2026) :
-- util.GetModelMeshes rend les sommets dans le repère du MODÈLE ; le moteur les
-- pose par `matrice de l'os × pose de liaison (bind[os].matrix) × sommet`. La v1
-- prenait « matrice de l'os × sommet » : juste pour les modèles à un seul os
-- (les épées « bane »), faux pour les skins à plusieurs os (katana de base,
-- lames web) : la ligne tombait à côté du modèle, ou le modèle « n'était pas
-- une lame ». On calcule donc dans le repère du modèle, puis on exprime la
-- lame dans le repère de l'os qui la porte : en jeu, `matrice de l'os × point`.
-- `meshIndex` : ce morceau seul, posé par la matrice de l'ENTITÉ (os = nil),
-- comme DessinerPlace le trace (sommets bruts = repère du modèle).
local function Calculer(mdl, meshIndex)
    local maillages, liaison = util.GetModelMeshes(mdl, 0)
    if not istable(maillages) then return false end
    -- Les sommets seuls ne suffisent pas : une lame peu détaillée n'en a qu'aux
    -- deux bouts, et le milieu restait vide (courbe partie à l'infini, vu sur
    -- bane_3). On ajoute des points le long des arêtes, tous les 0,75 u.
    local pts, osDe = {}, {}
    -- (au plus ~30 000 points ajoutés : un modèle très détaillé ne fige pas le jeu)
    local PAS = 0.75
    local function osDu(v)
        local os, meilleur = 0, -1
        local w = v.weights
        if istable(w) then
            for _, x in ipairs(w) do
                if (x.weight or 0) > meilleur then meilleur, os = x.weight or 0, x.bone or 0 end
            end
        end
        return os
    end
    local function arete(p, q, os)
        local l = p:Distance(q)
        if l <= PAS * 1.5 or #pts > 30000 then return end
        local n = math.min(60, math.floor(l / PAS))
        for j = 1, n - 1 do
            pts[#pts + 1] = p + (q - p) * (j / n)
            osDe[#osDe + 1] = os
        end
    end
    for im, m in ipairs(maillages) do
        if not meshIndex or im == meshIndex then
            local tri = m.triangles
            if istable(tri) and #tri >= 3 then
                for i = 1, #tri - 2, 3 do
                    Souffler()
                    local a, b, c = tri[i], tri[i + 1], tri[i + 2]
                    local oa, ob, oc = osDu(a), osDu(b), osDu(c)
                    pts[#pts + 1] = a.pos; osDe[#osDe + 1] = oa
                    pts[#pts + 1] = b.pos; osDe[#osDe + 1] = ob
                    pts[#pts + 1] = c.pos; osDe[#osDe + 1] = oc
                    arete(a.pos, b.pos, oa); arete(b.pos, c.pos, ob); arete(c.pos, a.pos, oc)
                    -- Grandes faces (lame-plaque, couperet) : des points À L'INTÉRIEUR
                    -- aussi, sinon une plaque n'a que son contour et sa largeur se lit mal.
                    local ab, ac = b.pos - a.pos, c.pos - a.pos
                    local nn = math.min(25, math.floor(math.max(ab:Length(), ac:Length()) / (PAS * 2)))
                    if nn >= 2 and #pts < 30000 then
                        for i = 1, nn - 1 do
                            for j = 1, nn - 1 - i do
                                pts[#pts + 1] = a.pos + ab * (i / nn) + ac * (j / nn)
                                osDe[#osDe + 1] = oa
                            end
                        end
                    end
                end
            else
                for i, v in ipairs(m.verticies or {}) do
                    if i % 128 == 0 then Souffler() end
                    pts[#pts + 1] = v.pos; osDe[#osDe + 1] = osDu(v)
                end
            end
        end
    end
    if #pts < 12 then return false end
    -- Au plus 12 000 points (un tirage régulier) : assez pour 60 tranches.
    if #pts > 12000 then
        local pas = #pts / 12000
        local p2, o2 = {}, {}
        for k = 0, 11999 do
            local i = math.floor(k * pas) + 1
            p2[#p2 + 1] = pts[i]; o2[#o2 + 1] = osDe[i]
        end
        pts, osDe = p2, o2
    end
    -- UNE LAME. Un modèle peut en porter plusieurs (deux sabres croisés, une
    -- paire de katanas, des griffes, deux objets en V) : l'axe de l'ensemble
    -- passait entre elles. On note chaque droite candidate par les points
    -- qu'elle réunit et par la longueur qu'ils COUVRENT (30 cases : une droite
    -- qui relie deux lames voisines par leurs poignées traverse du vide).
    -- Candidates : l'axe d'ensemble et 160 droites tirées (tirages déterministes).
    local c, a1 = axes(pts)
    local function distAxe(p, o, d)
        local x = p - o
        return (x - d * x:Dot(d)):Length()
    end
    local smin0, smax0 = math.huge, -math.huge
    for i, p in ipairs(pts) do
        if i % 128 == 0 then Souffler() end
        local s = (p - c):Dot(a1)
        if s < smin0 then smin0 = s end; if s > smax0 then smax0 = s end
    end
    local L0 = smax0 - smin0
    local r0 = math.max(2.5, 0.06 * L0)
    -- tolérance du vote, plus serrée : une droite doit suivre UNE pièce, pas deux qui se croisent
    local rNote = math.max(1.5, 0.035 * L0)
    local ech = {}
    local pasE = math.max(1, math.floor(#pts / 1500))
    for i = 1, #pts, pasE do ech[#ech + 1] = pts[i] end
    local function note(p, d)
        local n, lo, hi = 0, math.huge, -math.huge
        local ss = {}
        for i, x in ipairs(ech) do
            if i % 128 == 0 then Souffler() end
            if distAxe(x, p, d) <= rNote then
                n = n + 1
                local s = (x - p):Dot(d)
                ss[n] = s
                if s < lo then lo = s end; if s > hi then hi = s end
            end
        end
        if n < 2 then return 0, 0 end
        local cases, pleines = {}, 0
        local e = math.max(hi - lo, 1e-3)
        for _, s in ipairs(ss) do
            local k = math.min(30, math.floor((s - lo) / e * 30) + 1)
            if not cases[k] then cases[k] = true; pleines = pleines + 1 end
        end
        return n * e * (pleines / 30) ^ 2, pleines / 30
    end
    -- On ne quitte l'axe d'ensemble que s'il y a vraiment PLUSIEURS pièces :
    -- une droite en biais par rapport à lui (sabres croisés, V), ou un axe
    -- d'ensemble qui passe dans le vide (deux lames parallèles côte à côte).
    -- Une grande lame plate (plaque, couperet) a des bords denses parallèles à
    -- son axe : les suivre la rognait.
    local axe0 = a1
    local meilleur, couverture0 = note(c, a1)
    local plusieurs = false
    local graine = 12345
    local function hasard(n) graine = (graine * 1103515245 + 12345) % 2147483648; return graine % n + 1 end
    for _ = 1, 160 do
        local p, q = ech[hasard(#ech)], ech[hasard(#ech)]
        local d = q - p
        local l = d:Length()
        if l > 0.3 * L0 then
            d = d / l
            local enBiais = math.abs(d:Dot(axe0)) < 0.978      -- plus de 12°
            if enBiais or couverture0 < 0.5 then
                local score = note(p, d)
                -- 10 % de mieux pour quitter l'axe d'ensemble : une lame seule garde le sien.
                if score > meilleur * 1.1 then meilleur, c, a1, plusieurs = score, p, d, true end
            end
        end
    end
    -- Plusieurs pièces : on ne garde que le voisinage de l'axe retenu. Sinon le
    -- modèle est UNE pièce et on la garde entière (seuls les points isolés
    -- partent) : un rayon serré rognait les grandes lames (couperet de 17 u de
    -- haut mesuré à 4 u ; retour de Slayn : « la lame est plus grande et grosse »).
    local dist = {}
    for i, p in ipairs(pts) do
        if i % 128 == 0 then Souffler() end
        dist[i] = distAxe(p, c, a1)
    end
    local tri = {}
    for i = 1, #dist do tri[i] = dist[i] end
    table.sort(tri)
    local rayon = math.max(4, 1.3 * tri[math.max(1, math.floor(#tri * 0.95))])
    if plusieurs then rayon = math.max(r0, 2 * tri[math.max(1, math.floor(#tri * 0.25))]) end
    local garde, osGarde = {}, {}
    for i, p in ipairs(pts) do
        if dist[i] <= rayon then garde[#garde + 1] = p; osGarde[#osGarde + 1] = osDe[i] end
    end
    if #garde < 12 then return false end
    local G = { pts = garde }
    G.c, G.a1, G.a2, G.a3 = axes(garde)
    local smin, smax, umin, umax = math.huge, -math.huge, math.huge, -math.huge
    for i, p in ipairs(garde) do
        if i % 128 == 0 then Souffler() end
        local d = p - G.c
        local s, u = d:Dot(G.a1), d:Dot(G.a2)
        if s < smin then smin = s end; if s > smax then smax = s end
        if u < umin then umin = u end; if u > umax then umax = u end
    end
    G.smin, G.smax, G.L, G.W = smin, smax, smax - smin, umax - umin
    -- Tous les modèles de la liste des skins sont des lames ; on n'écarte que
    -- ce qui n'en a pas du tout la forme (éventail, griffes, flûte des armes uniques).
    if G.L < 12 or G.L < G.W * 1.2 then return false end
    -- L'os de référence : celui qui porte le plus de sommets de la LAME
    -- (la moitié côté pointe, quel que soit le sens).
    local compte, osRef, nRef = {}, 0, -1
    for i, p in ipairs(garde) do
        if i % 128 == 0 then Souffler() end
        local t = ((p - G.c):Dot(G.a1) - smin) / G.L
        if t > 0.1 and t < 0.9 then
            local o = osGarde[i]
            compte[o] = (compte[o] or 0) + 1
            if compte[o] > nRef then osRef, nRef = o, compte[o] end
        end
    end
    -- tranches dans les deux sens (1 : talon en smin ; 2 : talon en smax)
    local tr1, tr2 = {}, {}
    for i, p in ipairs(garde) do
        if i % 128 == 0 then Souffler() end
        local d = p - G.c
        local t = (d:Dot(G.a1) - G.smin) / G.L
        local u, v = d:Dot(G.a2), d:Dot(G.a3)
        for sens = 1, 2 do
            local tt = sens == 1 and t or 1 - t
            local k = math.Clamp(math.floor(tt * NB) + 1, 1, NB)
            local tr = sens == 1 and tr1 or tr2
            local x = tr[k]
            if not x then x = { amin = math.huge, amax = -math.huge, bmin = math.huge, bmax = -math.huge }; tr[k] = x end
            if u < x.amin then x.amin = u end; if u > x.amax then x.amax = u end
            if v < x.bmin then x.bmin = v end; if v > x.bmax then x.bmax = v end
        end
    end
    local function pointA(sens)
        return function(t, u, v)
            local s = sens == 1 and (G.smin + t * G.L) or (G.smax - t * G.L)
            return G.c + G.a1 * s + G.a2 * u + G.a3 * v
        end
    end
    -- Du repère du modèle au repère de l'os de référence (pose de liaison).
    local versOs = (not meshIndex and istable(liaison) and liaison[osRef] and liaison[osRef].matrix) or nil
    local function local_(p) return versOs and (versOs * p) or p end
    local geo = { os = not meshIndex and osRef or nil, sens = {}, longueur = G.L }
    for sens = 1, 2 do
        local x = unSens(sens == 1 and tr1 or tr2, pointA(sens), G.L)
        if x then
            local base = x.point(x.tG)
            geo.sens[sens] = {
                base = local_(base), pointe = local_(x.point(x.tP)),
                milieu = local_(x.point((x.tG + x.tP) * 0.5)),
                trPt = local_(base + G.a2),
                garde = x.garde, ecart = x.ecart, largeur = x.largeur, epaisseur = x.epaisseur,
            }
        end
    end
    if not geo.sens[1] and not geo.sens[2] then return false end
    -- Sens par défaut (aperçu, ou avant de voir une main) : celui où une garde
    -- nette sépare la poignée de la lame ; à défaut, la pointe au bout le plus
    -- loin de l'origine du modèle (souvent près de la poignée).
    local g1, g2 = geo.sens[1] and geo.sens[1].garde or -1, geo.sens[2] and geo.sens[2].garde or -1
    if g1 > 0 or g2 > 0 then
        geo.defaut = g1 >= g2 and 1 or 2
    else
        local ca = G.c:Dot(G.a1)
        geo.defaut = math.abs(ca + G.smax) >= math.abs(ca + G.smin) and 1 or 2
    end
    if not geo.sens[geo.defaut] then geo.defaut = geo.sens[1] and 1 or 2 end
    return geo
end
R.Calculer = Calculer

-- ARTEFACTS (02/12/2026, demande de Slayn : les catalyseurs sur la Chastiefol, Rita et le Miroir du Souverain).
-- Ce ne sont pas des lames : une lance qui flotte, une hache, un bouclier rond. Le calcul automatique y trouverait
-- l'axe du manche ou rien. La « lame » que suit l'effet est donc posée à la main, dans le repère du MODÈLE (celui
-- de util.GetModelMeshes, X du jeu = -Y des SMD sources), mesurée sur les sources des labos :
--   Chastiefol : le fer de la lance, de 30 à 70 u (pointe à 70,1), 13 u de large au plus, le long de X.
--   Rita       : le croissant du fer (X 47 à 101), tranchant côté -Y jusqu'à -35 ; la ligne suit le milieu du
--                croissant en courbe, la largeur couvre le fer jusqu'au tranchant.
--   Miroir     : la face du bouclier (Z -21 à 14, Y ±12, normale X), après le $scale 0,72 de son QC.
-- garde/pointe/milieu (courbe), larg = direction de la largeur, largeur et épaisseur en unités du modèle.
-- ATTENTION : ces trois modèles sont aussi dans cl_lames_calees.lua, lu AVANT cette table. Pour déplacer leur effet en
-- jeu, changer la ligne là-bas (ou la retirer) : une retouche faite seulement ici ne se verrait pas.
local ARTEFACTS = {
    ["models/slayn/arkaia/arkaia_chastiefol/arkaia_chastiefol.mdl"] = {
        base = Vector(31, 0, 0), pointe = Vector(69, 0, 0), milieu = Vector(50, 0, 0), larg = Vector(0, 1, 0), largeur = 10, epaisseur = 1.6 },
    ["models/slayn/arkaia/arkaia_rita/arkaia_rita.mdl"] = {
        base = Vector(48, -16, 0), pointe = Vector(98, -12, 0), milieu = Vector(72, -28, 0), larg = Vector(0, -1, 0), largeur = 14, epaisseur = 4.5 },
    ["models/slayn/arkaia/arkaia_miroir_souverain/arkaia_miroir_souverain.mdl"] = {
        base = Vector(-0.8, 0, -21), pointe = Vector(-0.8, 0, 14), milieu = Vector(-0.8, 0, -3.5), larg = Vector(0, 1, 0), largeur = 24, epaisseur = 5 },
}
R.Artefacts = ARTEFACTS
-- Du repère du modèle à celui de l'os 0 (pose de liaison), comme Calculer ; un seul sens, déjà choisi.
local function DepuisArtefact(mdl, a)
    local _, liaison = util.GetModelMeshes(mdl, 0)
    local versOs = istable(liaison) and liaison[0] and liaison[0].matrix or nil
    local function local_(p) return versOs and (versOs * p) or Vector(p) end
    local s = { base = local_(a.base), pointe = local_(a.pointe), milieu = local_(a.milieu), trPt = local_(a.base + a.larg),
                garde = 1, largeur = a.largeur, epaisseur = a.epaisseur }
    return { os = 0, defaut = 1, choix = 1, sens = { s } }
end

-- Rend la géométrie si elle est prête ; sinon met le modèle en file (calcul
-- hors du chemin de rendu, par tranches, un modèle à la fois) et rend nil.
-- Les skins de katana connus sont CALÉS d'avance (cl_lames_calees.lua, produit et
-- vérifié en planches sur le banc) : aucun calcul en jeu pour eux. Le calcul en
-- direct reste pour les autres : modèles ambigus, armes et skins ajoutés depuis.
local function DepuisTable(t)
    if t == false then return false end
    local function sens(v)
        if not v then return nil end
        return { base = Vector(v[1], v[2], v[3]), pointe = Vector(v[4], v[5], v[6]), milieu = Vector(v[7], v[8], v[9]),
                 trPt = Vector(v[10], v[11], v[12]), garde = v[13], largeur = v[14] or 0, epaisseur = v[15] or 0 }
    end
    return { os = t[1] or nil, defaut = t[2], sens = { sens(t[3]), sens(t[4]) } }
end

local function Geometrie(mdl, meshIndex)
    local cle = meshIndex and (mdl .. "#" .. meshIndex) or mdl
    local g = geos[cle]
    if g ~= nil then return g or nil end
    local calees = ARK_CATALYSEURS_CALAGE
    local t = calees and calees[string.lower(cle)]
    if t ~= nil then
        g = DepuisTable(t)
        geos[cle] = g
        return g or nil
    end
    if not enFile[cle] then enFile[cle] = true; fileGeo[#fileGeo + 1] = { cle, mdl, meshIndex } end
    return nil
end
R.Geometrie = Geometrie

hook.Add("Think", "ARK_Catalyseurs_Geometrie", function()
    local q = fileGeo[1]
    if not q then return end
    local a = not q[3] and ARTEFACTS[string.lower(q[2])] or nil
    if not q.co then q.co = coroutine.create(a and DepuisArtefact or Calculer) end
    parTranches, finTranche = true, SysTime() + TRANCHE
    local ok, g = coroutine.resume(q.co, q[2], a or q[3])
    parTranches = false
    if ok and coroutine.status(q.co) == "suspended" then return end   -- la suite à l'image suivante
    table.remove(fileGeo, 1)
    enFile[q[1]] = nil
    geos[q[1]] = ok and g or false
end)

-- Le sens retenu pour ce modèle : décidé une fois, par la main qui le tient
-- (la garde est le bout le plus proche de la main).
local function SensDe(g, m, main)
    if g.choix then return g.sens[g.choix] end
    local s1, s2 = g.sens[1], g.sens[2]
    if main and s1 and s2 then
        local b, p = m * s1.base, m * s1.pointe
        g.choix = b:DistToSqr(main) <= p:DistToSqr(main) and 1 or 2
        return g.sens[g.choix]
    end
    return g.sens[g.defaut]
end
R.SensDe = SensDe

-- Pose un état de lame à partir de la géométrie, de la matrice monde du repère
-- (os ou entité) et du sens. Une seule matrice et trois produits par image.
-- TAILLE DE L'EFFET (15/11/2026, retour de Slayn : « la lame est plus grande et
-- grosse, faut adapter la taille »). Les effets ont été réglés au studio sur le
-- katana bane_4 : on les met à l'échelle de la lame tenue (longueur et largeur,
-- moyenne géométrique, de 0,75 à 2,6 fois), et au-delà de la largeur d'un katana
-- l'émission s'étale sur toute la largeur de la lame (couperet, grandes lames).
local LONGUEUR_REF, LARGEUR_REF = 33.2, 1.33   -- bane_4, le katana des vidéos : taille 1
local function PoserLame(e, s, m, dt)
    -- (les quatre vecteurs rendus par la matrice sont neufs : tr et fl se font dans les leurs)
    local base, pointe, tr, fl = m * s.base, m * s.pointe, m * s.trPt, m * s.milieu
    tr:Sub(base)
    local echelle = tr:Length()            -- taille du modèle (SetModelScale, réglage du joueur)
    tr:Normalize()
    -- flèche de la courbe au milieu ; sous un dixième d'unité, ligne droite
    local x, y, z = fl:Unpack()
    local bx, by, bz = base:Unpack()
    local px, py, pz = pointe:Unpack()
    fl:SetUnpacked(x - (bx + px) * 0.5, y - (by + py) * 0.5, z - (bz + pz) * 0.5)
    e.courbe = fl:LengthSqr() > 0.01 and fl or nil
    local L = base:Distance(pointe)
    local larg = (s.largeur or 0) * echelle
    e.taille = math.Clamp(math.sqrt((L / LONGUEUR_REF) * (math.max(larg, LARGEUR_REF) / LARGEUR_REF)), 0.75, 2.6)
    e.largeurLame = larg > LARGEUR_REF * 1.6 and (larg - LARGEUR_REF) or nil
    e.dirLarg = tr
    -- Lame large et plate : l'émission se fait sur ses DEUX faces (sinon la lame
    -- opaque cache ce qui naît dans son plan), et le débit suit la surface.
    if e.largeurLame then
        local nrm = (pointe - base):Cross(tr)
        nrm:Normalize()
        e.dirNorm = nrm
        e.demiEpaisseur = (s.epaisseur or 0) * echelle * 0.5 + 0.4
    else
        e.dirNorm = nil
    end
    e.densite = e.taille
    C.Maj(e, base, pointe, tr, dt)
end
R.PoserLame = PoserLame

------------------------------------------------------------------------
-- L'ensemble actif (4 Hz)
------------------------------------------------------------------------
local candidats = {}

local function Fin(st)
    if st.lame then C.Fin(st.lame) end
    if st.lameG then C.Fin(st.lameG) end
    if st.pas then C.Fin(st.pas) end
    if st.aura then C.Fin(st.aura) end
end

-- Reste-t-il des sprites d'un état à l'écran ?
local function Reste(e)
    if not e then return false end
    for _, l in ipairs(e.spr) do if l[1] then return true end end
    return false
end

-- LUEUR DE SECOURS (09/12/2026, mode ULTRA « extrême » demandé par Slayn). Une aura cosmétique REMPLACE la lueur
-- commune de la recharge de chakra : le serveur ne pose alors pas son porteur (sv_mode_combat.lua) et lève
-- Ark_AuraRecharge. Chez un client qui ne dessine pas les catalyseurs (ULTRA, ou son interrupteur ark_catalyseurs 0),
-- ce joueur ne montrait plus du tout qu'il rechargeait, une info de combat. On lui pose ici la lueur commune
-- compacte, celle de tous les autres joueurs, sur le joueur, ancrée à son origine comme le porteur du serveur. Mêmes
-- règles que le serveur : jamais sur un invisible ; reposée au retour d'un joueur dormant (le système meurt avec lui).
-- Arrêt à la fin de la recharge, au retour des catalyseurs, au départ. Coupe-circuit : ark_catalyseurs_lueur_secours 0.
local LUEUR_SECOURS = "arkaia_1_chakra_add"
local CV_SECOURS = CreateClientConVar("ark_catalyseurs_lueur_secours", "1", true, false,
    "Catalyseurs coupés chez soi : lueur commune de recharge sur les porteurs d'aura (0 = aucune)")
local lueurs = {}
R.Lueurs = lueurs
-- 16/12/2026 : la lueur commune revient aussi quand les catalyseurs sont allumes mais que CETTE aura n'est pas dessinee
-- (au-dela de 1500 u, ou apres les 8 plus proches). Sans elle, une aura achetee cachait une recharge de chakra que tous
-- les autres joueurs montrent, et que l'ULTRA montrait. Une marge et une tenue d'une seconde evitent le clignotement.
local LUEUR_RETOUR2 = 1400 * 1400
local LUEUR_TENUE = 1
local lueursNees = {}

local function EteindreLueur(ply)
    local p = lueurs[ply]
    lueurs[ply], lueursNees[ply] = nil, nil
    if p and p:IsValid() then p:StopEmission() end
end

-- avecAuras : les catalyseurs sont dessines ici, on ne couvre que les auras qui ne le sont pas
local function LueursDeSecours(avecAuras)
    if not CV_SECOURS:GetBool() then
        for ply in pairs(lueurs) do EteindreLueur(ply) end
        return
    end
    for ply in pairs(lueurs) do
        if not IsValid(ply) then EteindreLueur(ply) end
    end
    for _, ply in ipairs(player.GetAll()) do
        local cache = ARK_CorpsCache or ARK_IsPlayerInvisible
        local veut = ply:GetNWBool(O.NW_AURA_ACTIVE, false) and not ply:IsDormant() and not (cache and cache(ply))
        local p = lueurs[ply]
        if veut and avecAuras then
            local st = etats[ply]
            local dessinee = st ~= nil and st.auraOk == true and (p == nil or st.d2 < LUEUR_RETOUR2)
            veut = not dessinee or (p ~= nil and CurTime() < (lueursNees[ply] or 0) + LUEUR_TENUE)
        end
        if veut then
            if not (p and p:IsValid()) then
                p = CreateParticleSystem(ply, LUEUR_SECOURS, PATTACH_ABSORIGIN_FOLLOW, 0)
                if p then p:StartEmission() end
                lueurs[ply] = p or nil
                lueursNees[ply] = p and CurTime() or nil
            end
        elseif p then
            EteindreLueur(ply)
        end
    end
end
R.LueursDeSecours = LueursDeSecours

local function Releve()
    -- Tout couper : on vide, les hooks redeviennent gratuits.
    if not Actif() then
        for ply, st in pairs(etats) do Fin(st); etats[ply] = nil end
        LueursDeSecours()
        return
    end
    local oeil = EyePos()
    for i = #candidats, 1, -1 do candidats[i] = nil end
    local moi = LocalPlayer()
    local tous = player.GetAll()
    -- ULTRA (16/12/2026) : chacun garde les siens, rien sur les autres. Leur recharge reste annoncée par la lueur commune.
    local seul = C.MoiSeul ~= nil and C.MoiSeul()
    if seul then
        for ply, st in pairs(etats) do
            if ply ~= moi then Fin(st); etats[ply] = nil end
        end
        tous = IsValid(moi) and { moi } or {}
    end
    for _, ply in ipairs(tous) do
        local lame = ply:GetNWString(O.NW_LAME, "")
        local pas = ply:GetNWString(O.NW_PAS, "")
        local aura = ply:GetNWString(O.NW_AURA, "")
        -- L'aura ne brûle que pendant une recharge où elle remplace la lueur commune
        -- (décidé par le serveur : O.AuraDeRecharge) et jamais sur un joueur invisible.
        local auraOn = aura ~= "" and ply:GetNWBool(O.NW_AURA_ACTIVE, false)
            and not (ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(ply))
        local st = etats[ply]
        if lame == "" and pas == "" and not auraOn then
            -- Les dernières empreintes (et la fin d'une aura) s'effacent d'elles-mêmes ;
            -- on garde l'état tant qu'il en reste à l'écran (voir R.Image), puis il part.
            if st then
                if st.lame then C.Fin(st.lame); st.lame = nil end
                if st.lameG then C.Fin(st.lameG); st.lameG = nil end
                st.lameId, st.pasId = nil, nil
                st.auraOn = false
                st.lameOk, st.pasOk, st.lumOk, st.auraOk, st.lameGOk = false, false, false, false, false
            end
        else
            if not st then st = { appui = {} }; etats[ply] = st end
            if st.lameId ~= lame then
                if st.lame then C.Fin(st.lame) end
                -- la gauche renaîtra du nouveau catalyseur à sa prochaine marque de dessin
                if st.lameG then C.Fin(st.lameG); st.lameG = nil end
                st.lame = (lame ~= "" and C.Nouveau(O.Cle(lame))) or nil
                st.lameId = lame ~= "" and lame or nil
            end
            if st.pasId ~= pas then
                if st.pas then C.Fin(st.pas) end
                st.pas = (pas ~= "" and C.Nouveau("pas:" .. O.Cle(pas))) or nil
                -- Mode « corps » du moteur (zones « pieds » / « sol ») sans segment
                -- de corps : ni lueur de lame, ni halo, seulement les pieds.
                if st.pas then st.pas.modePas = true; st.pas.segments = {} end
                st.pasId = pas ~= "" and pas or nil
            end
            -- Aura : l'état moteur naît à la recharge (pas d'émetteur pour qui ne recharge pas).
            if auraOn and st.auraId ~= aura then
                if st.aura then C.Fin(st.aura) end
                st.aura = C.Nouveau("aura:" .. O.Cle(aura))
                st.auraId = aura
                st.auraT = 0
            end
            if auraOn and not st.auraOn then st.auraT = 0 end
            st.auraOn = auraOn and st.aura ~= nil
            local d2 = ply:GetPos():DistToSqr(oeil)
            st.d2 = d2
            st.lameOk, st.pasOk, st.lumOk, st.auraOk, st.lameGOk = false, false, false, false, false
            -- un joueur invisible ne laisse ni lame, ni empreintes, ni aura (report du 19/11/2026 : le
            -- catalyseur de lame restait visible pendant l'Invisibilite Ninja) ; pareil pour un corps cache autrement
            -- (taupe, brume, liquefaction, essaim : ARK_CorpsCache, 16/12/2026)
            if d2 < DIST_MAX2 and not ply:IsDormant() and ply:Alive()
                and not (ARK_CorpsCache and ARK_CorpsCache(ply)) then
                candidats[#candidats + 1] = ply
            end
        end
    end
    -- Garde-fous de temps (coût d'une image mesuré dans le hook de dessin, moyenne glissante) : pleine qualité
    -- (seuils d'avant), niveau léger (plus tôt).
    if coutMoyen > COUT_HAUT then gouverneur = math.max(0.2, gouverneur * 0.75)
    elseif coutMoyen < COUT_BAS then gouverneur = math.min(1, gouverneur * 1.15) end
    if coutMoyen > COUT_HAUT_SEC then gouvSec = math.max(0.2, gouvSec * 0.75)
    elseif coutMoyen < COUT_BAS_SEC then gouvSec = math.min(1, gouvSec * 1.15) end
    -- Budget : les plus proches d'abord.
    table.sort(candidats, function(a, b) return (etats[a].d2 or 0) < (etats[b].d2 or 0) end)
    local nl, np, na, nlum = 0, 0, 0, 0
    local vl, vp, va = 0, 0, 0          -- places de pleine qualité prises DANS LE CHAMP, par sorte
    local nPlein, maxLum = seul and 0 or N_PLEIN, seul and 0 or MAX_LUM   -- ULTRA : niveau léger, sans lumière portée
    -- Niveau d'un état : pleine qualité = exactement les réglages d'avant ; sinon niveau léger.
    -- Pas au niveau léger (C.Pas, cl_moteur.lua, 09/12/2026) : rafales x charge x garde-fou, sprites des pas qui vivent
    -- VIE_PAS_LEGER (très loin : VIE_PAS_TRES_LOIN) fois moins longtemps. Relu à chaque relevé (secours répliqué).
    local pasLeger = O.CV_PAS_LEGER == nil or O.CV_PAS_LEGER:GetBool()
    local function Niveau(e, base, prio, loin, tresLoin, avecLeger)
        if prio then
            e.charge = loin and 0.5 or 1
            e.budget = base * gouverneur * (loin and 0.5 or 1)
            if avecLeger then e.leger = loin or gouverneur < LEGER_SOUS end
            e.rafale, e.vieK = nil, nil
        else
            local k = tresLoin and 0.25 or 0.5
            e.charge = k
            e.budget = base * k * math.min(gouverneur, gouvSec)
            if avecLeger then e.leger = true end
            if pasLeger then
                e.rafale = k * math.min(gouverneur, gouvSec)
                e.vieK = tresLoin and VIE_PAS_TRES_LOIN or VIE_PAS_LEGER
            else
                e.rafale, e.vieK = nil, nil
            end
        end
    end
    for _, ply in ipairs(candidats) do
        local st = etats[ply]
        local loin = st.d2 > DIST_LOIN2
        local tresLoin = st.d2 > DIST_TRES_LOIN2
        local rang = ply == moi and 1 or 2
        local aMoi = rang == 1 and not seul
        if st.lame and nl < MAX_LAMES then
            nl = nl + 1
            st.lameOk = true
            st.prioL = aMoi or (not loin and vl < nPlein)
            -- (une lame que le jeu ne dessine pas, hors champ ou rangée, ne prend pas de place)
            if st.prioL and rang ~= 1 and st.lameVisible and not st.horsL then vl = vl + 1 end
            Niveau(st.lame, BUDGET.lame[rang], st.prioL, loin, tresLoin, true)
            -- La lame gauche (deux lames) : même niveau que la droite ; une lame de plus dans MAX_LAMES, et vue dans le
            -- champ, une place de pleine qualité de plus.
            if st.lameG and nl < MAX_LAMES then
                nl = nl + 1
                st.lameGOk = true
                if st.prioL and rang ~= 1 and st.lameGVisible and not st.horsLG then vl = vl + 1 end
                Niveau(st.lameG, BUDGET.lame[rang], st.prioL, loin, tresLoin, true)
            end
            if nlum < maxLum and st.d2 < DIST_LUM2 then nlum = nlum + 1; st.lumOk = true end
        end
        if st.pas and np < MAX_PAS then
            np = np + 1
            st.pasOk = true
            st.prioP = aMoi or (not loin and vp < nPlein)
            if st.prioP and rang ~= 1 and not st.horsP then vp = vp + 1 end
            Niveau(st.pas, BUDGET.pas[rang], st.prioP, loin, tresLoin, false)
        end
        if st.aura and st.auraOn and na < MAX_AURAS then
            na = na + 1
            st.auraOk = true
            st.prioA = aMoi or (not loin and va < nPlein)
            if st.prioA and rang ~= 1 and not st.horsA then va = va + 1 end
            Niveau(st.aura, BUDGET.aura[rang], st.prioA, loin, tresLoin, true)
            if not st.lumOk and nlum < maxLum and st.d2 < DIST_LUM2 then nlum = nlum + 1; st.lumOk = true end
        end
    end
end
timer.Create("ARK_Catalyseurs_Releve", 0.25, 0, function()
    Releve()
    if Actif() then LueursDeSecours(true) end
end)

hook.Add("EntityRemoved", "ARK_Catalyseurs_Depart", function(ent)
    local st = etats[ent]
    if st then Fin(st); etats[ent] = nil end
    if lueurs[ent] then EteindreLueur(ent) end
end)

------------------------------------------------------------------------
-- Chaque image
------------------------------------------------------------------------
local HAUT = Vector(0, 0, 1)
local AXE_X = Vector(1, 0, 0)
local derniereImage = -1

-- Os des pieds, par (joueur, modèle) ; false = absent (jamais re-chercher).
local OS_PIEDS = { "ValveBiped.Bip01_L_Foot", "ValveBiped.Bip01_R_Foot", "ValveBiped.Bip01_L_Toe0", "ValveBiped.Bip01_R_Toe0" }
local function OsPieds(ply, st)
    local mdl = ply:GetModel()
    if st.osModele ~= mdl then
        st.osModele = mdl
        st.os = {}
        for i, nom in ipairs(OS_PIEDS) do st.os[i] = ply:LookupBone(nom) or false end
    end
    return st.os
end

local function PosOs(ply, i)
    if not i then return nil end
    local m = ply:GetBoneMatrix(i)
    return m and m:GetTranslation() or nil
end

-- Main droite du porteur (os mis en cache par modèle de corps ; false = absent).
local function MainDroite(ply, st)
    local mdl = ply:GetModel()
    if st.mainModele ~= mdl then
        st.mainModele = mdl
        st.mainOs = ply:LookupBone("ValveBiped.Bip01_R_Hand") or false
    end
    if not st.mainOs then return nil end
    local mm = ply:GetBoneMatrix(st.mainOs)
    return mm and mm:GetTranslation() or nil
end

-- Main gauche, pour la lame gauche des porteurs de deux lames (même cache, par modèle de corps).
local function MainGauche(ply, st)
    local mdl = ply:GetModel()
    if st.mainGModele ~= mdl then
        st.mainGModele = mdl
        st.mainGOs = ply:LookupBone("ValveBiped.Bip01_L_Hand") or false
    end
    if not st.mainGOs then return nil end
    local mm = ply:GetBoneMatrix(st.mainGOs)
    return mm and mm:GetTranslation() or nil
end

-- Le skin de katana est-il tracé en morceau de maillage (profil « unitaire »
-- avec meshIndex) ? Rend le modèle acheté et le n° du morceau, ou nil.
-- place : « hand » (lame droite) ou « hand2 » (lame gauche, cl_expert_style.lua) : chaque place a son profil.
local function MaillageDessine(wep, ent, ply, place)
    if not (wep.GetSkinData and ArkKatanaSkins and ArkKatanaSkins.GeometrieDePlace) then return nil end
    local skin = wep:GetSkinData()
    if not skin or not ArkBladeUnitGeometry then return nil end
    local u = ArkBladeUnitGeometry[skin.model]
    if not u or not u.meshIndex then return nil end
    local profil = ArkKatanaSkins:GeometrieDePlace(skin, place, ply)
    if not profil or not profil.meshIndex then return nil end
    return skin.model, profil.meshIndex
end

-- Matrice de l'entité telle que DessinerPlace la pose (position, angles, taille).
local matEntite, echEntite = Matrix(), Vector()
local function MatriceEntite(ent)
    local t = ent:GetModelScale()
    echEntite:SetUnpacked(t, t, t)
    matEntite:Identity()
    matEntite:SetTranslation(ent:GetPos())
    matEntite:SetAngles(ent:GetAngles())
    matEntite:SetScale(echEntite)
    return matEntite
end

local matEch, vecEch = Matrix(), Vector()
-- gauche : la lame de la main gauche (marque _arkDrawnEntL, état st.lameG, place « hand2 », main gauche).
local function MajLame(ply, st, f, dt, wep, gauche)
    if not IsValid(wep) then return false end
    local e, ent, image
    if gauche then e, ent, image = st.lameG, wep._arkDrawnEntL, wep._arkDrawnFrameL
    else e, ent, image = st.lame, wep._arkDrawnEnt, wep._arkDrawnFrame end
    -- La marque doit être de CETTE image : une lame rangée n'est plus dessinée.
    if not e or not IsValid(ent) or f - (image or -100) > 1 then return false end
    -- Skin tracé en morceau de maillage brut (DessinerPlace) : ce morceau seul,
    -- posé par la seule matrice de l'entité, comme le jeu le dessine.
    local g, m
    local mdlBrut, morceau = MaillageDessine(wep, ent, ply, gauche and "hand2" or "hand")
    if mdlBrut then
        g = Geometrie(mdlBrut, morceau)
        if g then m = MatriceEntite(ent) end
    else
        g = Geometrie(ent:GetModel())
        if g then m = ent:GetBoneMatrix(g.os) end
        -- Taille posée par une matrice de rendu (Miroir du Souverain : Taille() de cl_miroir.lua, « RenderMultiply ») :
        -- la matrice de l'os ne la contient pas, le dessinateur la donne dans ArkCatalyseurEchelle.
        local k = m and ent.ArkCatalyseurEchelle
        if k and k ~= 1 then
            vecEch:SetUnpacked(k, k, k)
            matEch:Identity()
            matEch:SetScale(vecEch)
            m = m * matEch
        end
    end
    if not g or not m then return false end
    -- Le sens est décidé une fois par modèle : la main n'est lue que tant qu'il ne l'est pas.
    local s = g.choix and g.sens[g.choix] or SensDe(g, m, gauche and MainGauche(ply, st) or MainDroite(ply, st))
    if not s then return false end
    -- Lame revenue après une absence : on repart propre (sinon traînée de plusieurs mètres).
    local vu = gauche and "lameGVu" or "lameVu"
    if (st[vu] or -100) < f - 3 then C.Vider(e) end
    PoserLame(e, s, m, dt)
    st[vu] = f
    return true
end

-- La lame gauche est-elle dessinée à cette image ? Son état moteur naît à sa première marque (une fois par porteur et
-- par catalyseur), au niveau de la droite ; il ne joue qu'une fois compté par le relevé (au plus 0,25 s après) : jamais
-- plus de MAX_LAMES lames, même un instant.
local function LameGauche(st, wep, f)
    if not (IsValid(wep) and IsValid(wep._arkDrawnEntL) and f - (wep._arkDrawnFrameL or -100) <= 1) then return false end
    if not st.lameG then
        local e = st.lameId and C.Nouveau(O.Cle(st.lameId))
        if not e then return false end
        local d = st.lame
        e.charge, e.budget, e.leger, e.rafale, e.vieK = d.charge, d.budget, d.leger, d.rafale, d.vieK
        st.lameG, st.lameGOk = e, false
    end
    return st.lameGOk == true
end

-- Pose l'empreinte du pied k (1 = gauche) sous sa cheville, au niveau du sol.
local function PoserPied(ply, st, e, os, sol, k, pied)
    st.appui[k] = false
    st.parcouru = 0
    local orteil = PosOs(ply, os[k + 2])
    local centre = orteil and (pied + orteil) * 0.5 or pied
    centre.z = sol.z + 0.25
    C.Pas(e, centre, ply:GetAngles().y, k == 1)
end

-- vitesse : vitesse au sol du porteur, 0 s'il est en l'air ou hors des MAX_PAS plus proches (déjà lue par R.Image).
-- À l'arrêt, aucun pied ne se pose et rien ne brûle aux pieds (intensité nulle) : ses os ne sont pas lus (17/12/2026).
local function MajPas(ply, st, dt, vitesse)
    local e = st.pas
    local sol = ply:GetPos()
    local marche = vitesse > 30
    if marche and ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then
        -- Première personne : le corps n'est pas dessiné, ses os ne sont pas à jour.
        ply:SetupBones()
    end
    local os = marche and OsPieds(ply, st) or nil
    local lf, rf = os and PosOs(ply, os[1]), os and PosOs(ply, os[2])
    -- Os périmés (joueur hors champ) : ses pieds sont loin de lui, on n'y pose rien.
    if lf and lf:DistToSqr(sol) > 4900 then lf, rf = nil, nil end
    e.pieds = e.pieds or {}
    e.pieds[1], e.pieds[2] = lf or sol, rf or sol
    e.sol = sol
    -- Ce qui brûle en continu aux pieds suit la marche ; immobile, plus rien.
    e.intensite = marche and math.Clamp(vitesse / 120, 0.35, 1) or 0
    C.Maj(e, sol, sol + HAUT * 64, AXE_X, dt)
    if not (marche and lf and rf) then
        st.appui[1], st.appui[2] = nil, nil
        st.parcouru = 0
        return
    end
    -- APPUI = LE PIED SE LÈVE PUIS RETOMBE. Au studio on prenait « pied presque
    -- immobile » (vitesse < 22 u/s) : en jeu, à bas FPS (10 images/s mesurées
    -- sur le banc), la vitesse estimée d'une image à l'autre ne descend jamais
    -- assez et aucune empreinte ne se posait. La hauteur, elle, ne dépend pas
    -- des FPS. Plancher par pied qui suit le plus bas vu (remonte lentement) :
    -- les modèles n'ont pas tous la cheville à la même hauteur.
    -- Filet : à très bas FPS, la retombée peut tomber entre deux images. Passé une
    -- foulée sans appui, on pose sous le pied le plus bas (celui qui est au sol).
    st.plancher = st.plancher or {}
    st.parcouru = (st.parcouru or 0) + vitesse * dt
    for k = 1, 2 do
        local pied = k == 1 and lf or rf
        local h = pied.z - sol.z
        local plancher = math.min((st.plancher[k] or h) + dt * 1.5, h)
        st.plancher[k] = plancher
        if h > plancher + 2.2 then
            st.appui[k] = true            -- pied levé : le prochain contact pose une empreinte
        elseif st.appui[k] and h < plancher + 1.4 then
            PoserPied(ply, st, e, os, sol, k, pied)
        end
    end
    if st.parcouru > math.Clamp(vitesse * 0.55, 40, 90) then
        if lf.z <= rf.z then PoserPied(ply, st, e, os, sol, 1, lf) else PoserPied(ply, st, e, os, sol, 2, rf) end
    end
end

-- Segments du corps (comme au studio) : { os a, os b, rayon, tronc }.
local OS_SEG = {
    { "Pelvis", "Spine2", 7, true }, { "Spine2", "Neck1", 7.5, true }, { "Neck1", "Head1", 3, true },
    { "L_UpperArm", "L_Forearm", 2.4 }, { "L_Forearm", "L_Hand", 2 }, { "R_UpperArm", "R_Forearm", 2.4 }, { "R_Forearm", "R_Hand", 2 },
    { "L_Thigh", "L_Calf", 3.6 }, { "L_Calf", "L_Foot", 2.6 }, { "R_Thigh", "R_Calf", 3.6 }, { "R_Calf", "R_Foot", 2.6 },
    { "L_Foot", "L_Toe0", 1.8 }, { "R_Foot", "R_Toe0", 1.8 },
}
R.OS_SEG = OS_SEG
local OS_NOMS = {}
for _, sg in ipairs(OS_SEG) do OS_NOMS[sg[1]] = true; OS_NOMS[sg[2]] = true end
OS_NOMS.Head1, OS_NOMS.L_Hand, OS_NOMS.R_Hand = true, true, true
local HAUT_TETE = Vector(0, 0, 8)
local HAUT_CRANE = Vector(0, 0, 7)
local SOL_DECALE = Vector(0, 0, 1.5)   -- 02/12 : au-dessus d'une couche de neige ou d'un décalque de sol

-- Os du corps par (joueur, modèle) ; false = absent.
local function OsCorps(ply, st)
    local mdl = ply:GetModel()
    if st.corpsModele ~= mdl then
        st.corpsModele = mdl
        st.corpsOs = {}
        for nom in pairs(OS_NOMS) do st.corpsOs[nom] = ply:LookupBone("ValveBiped.Bip01_" .. nom) or false end
        st.segs = {}
    end
    return st.corpsOs
end

-- Os lus une seule fois par aura et par image (08/12/2026 soir : la lecture des os était l'essentiel de la simulation
-- d'une aura ; 29 lectures pour 18 os, les segments se partagent leurs bouts). Mêmes positions qu'avant : aucun vecteur
-- rendu n'est modifié en place.
local osLus = {}
local function OsLu(ply, i)
    if not i then return nil end
    local v = osLus[i]
    if v == nil then v = PosOs(ply, i) or false; osLus[i] = v end
    return v or nil
end

local function MajAura(ply, st, f, dt, voir)
    local e = st.aura
    if voir then
        local local1 = ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer()
        -- Première personne : le corps n'est pas dessiné, ses os ne sont pas à jour.
        if local1 then ply:SetupBones() end
        e.oeilFondu = local1 and 24 or nil
        local os = OsCorps(ply, st)
        local sol = ply:GetPos() + SOL_DECALE
        local n = 0
        for k in pairs(osLus) do osLus[k] = nil end
        for _, sg in ipairs(OS_SEG) do
            local a, b = OsLu(ply, os[sg[1]]), OsLu(ply, os[sg[2]])
            -- Os périmés (joueur hors champ) : loin de lui, on n'en tient pas compte.
            if a and b and a:DistToSqr(sol) < 14400 then
                n = n + 1
                local seg = st.segs[n] or {}
                seg.a, seg.b, seg.r, seg.tronc = a, b, sg[3], sg[4]
                st.segs[n] = seg
            end
        end
        local tete = OsLu(ply, os.Head1)
        if not tete or tete:DistToSqr(sol) > 14400 then tete = sol + Vector(0, 0, 64) end
        n = n + 1
        local seg = st.segs[n] or {}
        seg.a, seg.b, seg.r, seg.tronc = tete, tete + HAUT_CRANE, 4.5, true
        st.segs[n] = seg
        for i = #st.segs, n + 1, -1 do st.segs[i] = nil end
        st.mains = st.mains or {}
        st.mains[1] = OsLu(ply, os.L_Hand) or tete
        st.mains[2] = OsLu(ply, os.R_Hand) or tete
        st.auraSol, st.auraTete = sol, tete + HAUT_TETE
    end
    if not st.auraSol then return end
    if voir and st.auraOn then
        st.auraT = (st.auraT or 0) + dt
        local t = st.auraT
        e.intensite = math.min(1, t / 0.8) * (1 + 0.06 * math.sin(t * 2.1))
    else
        e.intensite = 0
    end
    C.MajAura(e, st.segs, st.auraSol, st.auraTete, st.mains, dt)
end

local function Lumiere(ply, st, e)
    local d = e.def
    if not d.lumiere or not d.c1 then return end
    -- Aura toute neuve d'un porteur hors du champ : DtSim n'a pas encore laisse MajAura tourner, elle n'a ni base ni
    -- pointe (et n'est pas dessinee). Pas de lueur tant qu'elle n'a pas de place (erreur client du 09/12, l. 1075).
    if not e.base or not e.pointe then return end
    local dl = DynamicLight(ply:EntIndex() + 8192, true)   -- elight : les modèles seulement
    if not dl then return end
    local f = math.Clamp(d.lumiere.force * e.intensite * 0.5 + (e.flash or 0) * 0.3, 0, 3)
    dl.pos = (e.base + e.pointe) * 0.5
    dl.r, dl.g, dl.b = d.c1.r, d.c1.g, d.c1.b
    dl.brightness = f
    dl.decay = 2000
    dl.size = 110
    dl.dietime = CurTime() + 0.1
end

-- Enveloppe d'une définition, en unités à la taille 1 (gardée dans la définition) : jusqu'où ses traits, hélices,
-- orbes, décharges et vrais modèles s'écartent de l'axe (env), et la plus grande taille de sprite, passes comprises (spr).
local function Enveloppe(d)
    if d._arkEnv then return d._arkEnv, d._arkSpr end
    local function haut(x) if istable(x) and not IsColor(x) then return math.max(tonumber(x[1]) or 0, tonumber(x[2]) or 0) end return tonumber(x) or 0 end
    local env = 40 + haut(d.lueur and d.lueur.largeur) * 1.5
    local hz = d.helice
    if hz then env = math.max(env, haut(hz.rayon) + haut(hz.texLargeur or hz.largeur) * 4 + 10) end
    local o = d.orbes
    if o then env = math.max(env, haut(o.rayon) * 1.1 + haut(o.taille) * 2.2 + 10) end
    local z = d.eclairs
    if z and z.decharge then env = math.max(env, haut(z.decharge.portee) + 24) end
    for _, m in ipairs(d.modeles or {}) do
        env = math.max(env, haut(m.rayon or 18) + haut(m.taille or 8) + haut(m.ondule) + (m.zone == "tete" and haut(m.decale or 10) or 0) + 10)
    end
    local spr = 0
    for _, s in ipairs(d.sprites or {}) do
        local t = math.max(haut(s.taille), haut(s.tailleFin)) * math.max(1, haut(s.aspect))
        local ech = 1
        for _, pass in ipairs(s.passes or {}) do ech = math.max(ech, haut(pass.echelle)) end
        spr = math.max(spr, t * ech)
    end
    d._arkEnv, d._arkSpr = env, spr
    return env, spr
end

-- Sphère prudente d'un état (scx, scy, scz, sr), sur l'axe que le moteur vient de poser (lame : garde -> pointe ;
-- aura : pieds -> tête ; pas : le porteur). Rayon : demi-axe + enveloppe, ou le sprite (copie de modèle, point de
-- traînée) le plus loin du centre + la plus grande taille de sprite, relevé toutes les RAYON_TOUS s ; entre deux
-- relevés, + le chemin fait par le centre + RAYON_MARGE (ce qu'un sprite parcourt entre deux relevés). Pas d'axe : pas de
-- sphère, l'état n'est jamais rejeté.
local function MajSphere(e, now)
    local b, p = e.base, e.pointe
    if not (b and p) then e.sr = nil; return end
    local bx, by, bz = b:Unpack()
    local px, py, pz = p:Unpack()
    local cx, cy, cz = (bx + px) * 0.5, (by + py) * 0.5, (bz + pz) * 0.5
    e.scx, e.scy, e.scz = cx, cy, cz
    if not e.sr0 or now - (e.srT or 0) >= RAYON_TOUS or now < (e.srT or 0) then
        e.srT = now
        e.smx, e.smy, e.smz = cx, cy, cz
        local K = e.taille or 1
        local env, spr = Enveloppe(e.def)
        local ax, ay, az = px - bx, py - by, pz - bz
        local r2 = 0
        local function pt(q)
            local x, y, z = q:Unpack()
            x, y, z = x - cx, y - cy, z - cz
            local d2 = x * x + y * y + z * z
            if d2 > r2 then r2 = d2 end
        end
        for _, liste in pairs(e.spr) do
            for i = 1, #liste do pt(liste[i].pos) end
        end
        for _, h in ipairs(e.hist) do pt(h.b); pt(h.p) end
        local rm = 0
        if e.mpas then
            for _, q in ipairs(e.mpas) do pt(q.pos); local m = q.m; rm = math.max(rm, (m.monte or 12) + (m.taille or 4) + 10) end
        end
        e.sr0 = math.max(math.sqrt(r2) + spr * K + rm, math.sqrt(ax * ax + ay * ay + az * az) * 0.5 + env * K)
    end
    local x, y, z = cx - e.smx, cy - e.smy, cz - e.smz
    e.sr = e.sr0 + math.sqrt(x * x + y * y + z * z) + RAYON_MARGE
end
R.MajSphere = MajSphere

-- Temps à simuler pour un état : dans le champ, toutes les images (avec le temps sauté avant) ; hors de l'écran,
-- seulement quand HORS_DT s se sont accumulées. nil = image sautée.
local function DtSim(st, cle, hors, dt)
    local a = (st[cle] or 0) + dt
    if hors and a < HORS_DT then st[cle] = a; return nil end
    st[cle] = 0
    return math.min(a, 0.25)
end

-- Nombre d'états qui ont peut-être quelque chose à dessiner à cette image (les autres : porteurs au loin, rangés, immobiles)
local aDessiner = 0

function R.Image()
    local f = FrameNumber()
    if f == derniereImage then return end
    derniereImage = f
    local dt = math.min(FrameTime(), 0.1)
    local lum = CV_LUMIERE:GetBool()
    local now = RealTime()
    aDessiner = 0
    for ply, st in pairs(etats) do
        if not IsValid(ply) then
            Fin(st); etats[ply] = nil
        else
            -- une lame hors des MAX_LAMES plus proches (st.lameOk faux) ne coûte rien : l'arme du porteur n'est pas lue
            if st.lame and st.lameOk then
                local wep = ply:GetActiveWeapon()
                st.lameVisible = MajLame(ply, st, f, dt, wep, false) or false
                if st.lameVisible then MajSphere(st.lame, now) end
                -- la lame de la main gauche (porteurs de deux lames)
                st.lameGVisible = LameGauche(st, wep, f) and MajLame(ply, st, f, dt, wep, true) or false
                if st.lameGVisible then MajSphere(st.lameG, now) end
                -- une seule lumière par porteur : la droite, sinon la gauche
                if lum and st.lumOk then
                    if st.lameVisible then Lumiere(ply, st, st.lame)
                    elseif st.lameGVisible then Lumiere(ply, st, st.lameG) end
                end
            elseif st.lame then
                st.lameVisible, st.lameGVisible = false, false
            end
            -- EN SOMMEIL (08/12/2026 soir, mesure du relais à 79 joueurs : 25 états suivis, le coût venait des pas et
            -- des auras, pas des lames). Des pas qui n'ont rien à poser (joueur immobile ou en l'air, hors des MAX_PAS
            -- plus proches, au-delà de DIST_MAX) et plus rien en vol, une aura éteinte sans sprite : ni simulation ni
            -- dessin. Le crochet ne les dessinait déjà pas (pas sans empreinte, aura d'intensité nulle) : rien ne
            -- disparaît de l'écran. Au réveil, le moteur repart propre (C.Reprendre : pas de vitesse ni de traînée
            -- d'avant le sommeil) et les appuis des pieds repartent de zéro, comme à l'arrêt.
            if st.pas then
                local e = st.pas
                local vitesse = st.pasOk and st.pasId ~= nil and ply:OnGround() and ply:GetVelocity():Length2D() or 0
                -- (endormis, ils n'ont plus rien en vol : seule la marche les réveille)
                if vitesse > 30 or (not st.pasDort and (Reste(e) or (e.mpas and e.mpas[1]))) then
                    if st.pasDort then C.Reprendre(e); e.sr = nil; st.horsP = false; st.pasDort = nil end
                    local dts = DtSim(st, "dtP", st.horsP, dt)
                    if dts then
                        MajPas(ply, st, dts, vitesse)
                        MajSphere(e, now)
                    end
                elseif not st.pasDort then
                    st.pasDort = true
                    st.appui[1], st.appui[2] = nil, nil
                    st.parcouru = 0
                end
            end
            if st.aura then
                local e = st.aura
                if st.auraOk or Reste(e) or ((e.intensite or 0) > 0 and e.base) then
                    if st.auraDort then C.Reprendre(e); e.sr = nil; st.horsA = false; st.auraDort = nil end
                    local dts = DtSim(st, "dtA", st.horsA, dt)
                    if dts then
                        MajAura(ply, st, f, dts, st.auraOk)
                        MajSphere(e, now)
                    end
                else
                    st.auraDort = true
                end
                if st.auraOk and st.auraOn and lum and st.lumOk and not st.lameVisible and not st.lameGVisible then Lumiere(ply, st, st.aura) end
                -- Recharge finie et plus rien à l'écran : l'émetteur part (il renaîtra à la prochaine).
                if not st.auraOn and not Reste(st.aura) then C.Fin(st.aura); st.aura, st.auraId, st.auraDort = nil, nil, nil end
            end
            -- Plus rien de porté et plus rien à l'écran : l'état part.
            if not st.lameId and not st.pasId and not st.aura then
                if not Reste(st.pas) then Fin(st); etats[ply] = nil end
            end
            if st.lameVisible or st.lameGVisible or (st.pas and not st.pasDort) or (st.aura and not st.auraDort) then
                aDessiner = aDessiner + 1
            end
        end
    end
end

-- Coût d'une IMAGE : toutes les passes où le crochet dessine (reflet et réfraction de l'eau, écran) sont additionnées,
-- la moyenne glissante avance d'une image à la suivante.
local coutImage, imageCout = 0, -1

-- Un état est-il entièrement hors du champ prudent de cette passe ? (false sans vue connue ou sans sphère)
local function Hors(V, e)
    local r = e.sr
    return r ~= nil and V.Hors(e.scx, e.scy, e.scz, r) == true
end

hook.Add("PostDrawTranslucentRenderables", "ARK_Catalyseurs", function(profondeur, ciel, ciel3d)
    if profondeur or ciel or ciel3d then return end
    if not next(etats) then coutMoyen, coutSim = coutMoyen * 0.9, coutSim * 0.9; return end
    local t0 = SysTime()
    local f = FrameNumber()
    if f ~= imageCout then
        if imageCout >= 0 then coutMoyen = coutMoyen * 0.9 + coutImage * 0.1 end
        coutImage, imageCout = 0, f
        R.Image()
        coutSim = coutSim * 0.9 + (SysTime() - t0) * 100
    end
    if aDessiner == 0 then coutImage = coutImage + (SysTime() - t0) * 1000; return end
    -- Vue de cette passe (ARK_NV2_VUE, natures V2) : écran, reflet ou réfraction de l'eau. Autre cible de rendu, ou
    -- module absent : rien n'est rejeté, comme avant.
    local V = ARK_NV2_VUE
    local vue = V and V.Maj and V.Hors and V.Maj() == true or false
    local rt = render.GetRenderTarget()
    local ecran = rt == nil
    local reflet = not ecran and string.lower(rt:GetName() or "") == "_rt_waterreflection"
    -- Réfraction de l'eau (16/12/2026, FPS) : ce passage ne montre que ce qui est SOUS la surface. La lame et l'aura d'un
    -- joueur qui ne touche pas l'eau n'y ont rien (règle déjà appliquée aux corps, cl_ark_refraction_legere.lua). Pas
    -- les empreintes : elles restent là où il est passé.
    local refraction = ARK_VueRefraction ~= nil and ARK_VueRefraction() or false
    C.Passe(true)   -- une seule caméra pour toute la passe
    for ply, st in pairs(etats) do
        -- (le niveau d'eau ne se lit que pour qui a une lame ou une aura à dessiner : les pas n'en tiennent pas compte)
        local auSec = refraction and (st.lameVisible or st.lameGVisible or (st.aura and not st.auraDort))
            and IsValid(ply) and ply:WaterLevel() == 0
        local e = not auSec and st.lame
        if e and st.lameVisible then
            local hors = vue and Hors(V, e)
            if ecran then st.horsL = hors end
            if not hors and not (reflet and not st.prioL) then C.Dessiner(e) end
        end
        e = not auSec and st.lameG
        if e and st.lameGVisible then
            local hors = vue and Hors(V, e)
            if ecran then st.horsLG = hors end
            if not hors and not (reflet and not st.prioL) then C.Dessiner(e) end
        end
        -- Des pas sans empreinte ni copie de modèle en vol n'ont rien à dessiner (les empreintes n'ont que des sprites).
        e = not st.pasDort and st.pas
        if e then
            local hors = vue and Hors(V, e)
            if ecran then st.horsP = hors end
            if not hors and not (reflet and not st.prioP) and (Reste(e) or (e.mpas and e.mpas[1])) then C.Dessiner(e) end
        end
        -- Une aura éteinte (intensité nulle : au-delà des MAX_AURAS plus proches, hors de portée) et sans sprite en vol
        -- n'est plus dessinée : il n'en restait que des halos à alpha nul, et ses orbes et éclairs sans l'aura.
        e = not auSec and not st.auraDort and st.aura
        if e then
            local hors = vue and Hors(V, e)
            if ecran then st.horsA = hors end
            if not hors and not (reflet and not st.prioA) and ((e.intensite or 1) > 0 or Reste(e)) then C.Dessiner(e) end
        end
    end
    C.Passe(false)
    if vue and V.Fin then V.Fin() end
    coutImage = coutImage + (SysTime() - t0) * 1000
end)

