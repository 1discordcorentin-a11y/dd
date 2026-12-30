-- oink.industries
-- lua source: addons/ark_convoi/lua/ark_convoi/sh_convoi.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- LE CONVOI : partagé serveur / client.
--
-- Une ROUTE est une suite de points posés au sol par le staff avec le traceur
-- (arme « Traceur de convoi »). Le convoi ne suit pas les points en ligne
-- brisée : il suit une courbe lissée (Catmull-Rom) qui passe par chacun
-- d'eux. Serveur et client calculent la MÊME courbe à partir des mêmes points :
-- le serveur n'a qu'à diffuser la distance parcourue, chaque client place le
-- convoi lui-même, sans saccade et presque sans réseau.
--
-- Ici : uniquement des nombres (x, y, z), aucun Vector, pour que la géométrie
-- se teste hors du jeu.

ARK_CONVOI = ARK_CONVOI or {}
local C = ARK_CONVOI

C.PAS_COURBE     = 24     -- unités entre deux échantillons de la courbe
C.PENTE_MAX      = 35     -- degrés : au-delà, le tronçon est signalé au traceur
C.ECART_MAX      = 1800   -- unités : deux points plus éloignés sont signalés
C.POINTS_MAX     = 4000   -- pas enregistrés par partie (garde-fou)
C.SIMPLIF_TOL    = 20     -- unités : tolérance de la simplification à la sauvegarde
C.ECHANT_PAS     = 32     -- unités entre deux pas enregistrés en marchant
C.LISSAGE        = 120    -- unités : rayon du lissage du tracé marché
C.RACCORD_MAX    = 300    -- unités : on reprend un tracé à moins de cette distance de sa fin
C.DEMI_ESSIEUX   = 70     -- unités : le chariot s'oriente entre un point devant et un derrière
C.ESSAI_VITESSE  = 4      -- un essai du staff va 4 fois plus vite (convoi_essai_vitesse pour changer)

C.NET_ACTION     = "ARK_Convoi_TraceAction"   -- client -> serveur (menu)
C.NET_BROUILLON  = "ARK_Convoi_Brouillon"     -- serveur -> traceur (gros envoi) : sa partie en cours
C.NET_ROUTES     = "ARK_Convoi_Routes"        -- serveur -> traceur : routes sauvées
C.NET_MENU       = "ARK_Convoi_Menu"          -- serveur -> traceur : ouvrir le menu
C.NET_CONTEXTE   = "ARK_Convoi_Contexte"      -- serveur -> traceur (gros envoi) : les autres parties
C.NET_ETAT       = "ARK_Convoi_Etat"          -- serveur -> tous : où en est le convoi
C.NET_ROUTE      = "ARK_Convoi_Route"         -- serveur -> tous (gros envoi) : la route suivie
C.NET_EVT        = "ARK_Convoi_Evt"           -- serveur -> tous : une grande annonce
C.NET_TOP        = "ARK_Convoi_Top"           -- serveur -> tous : les meilleurs escorteurs
C.NET_FIN        = "ARK_Convoi_Fin"           -- serveur -> participant : son bilan
C.NET_TOMBE      = "ARK_Convoi_Tombe"         -- serveur -> joueur : à terre jusqu'à (0 = relevé)

-- Actions du menu du traceur (client -> serveur), sur 3 bits.
C.ACTION = { SAUVER = 1, CHARGER = 2, SUPPRIMER = 3, NOUVEAU = 4, EFFACER = 5, PARTIE = 6, CONTROLE = 7 }

-- ── Le réseau d'un convoi : un tronc, puis deux branches ────────────────────
-- Le convoi part d'un lieu neutre par le TRONC COMMUN. Au bout du tronc,
-- l'EMBRANCHEMENT : le village qui escorte à ce moment-là l'engage sur SA
-- branche, vers son bastion. L'autre village peut le repousser jusqu'à
-- l'embranchement, et s'il le fait repasser, le convoi part sur l'autre branche.
-- Une branche commence toujours à la fin du tronc : le traceur y pose son
-- premier point tout seul.
C.PARTIES = { "tronc", "konoha", "kiri" }
C.PARTIE_ID = { tronc = 1, konoha = 2, kiri = 3 }
C.PARTIE_NOM = { tronc = "Tronc commun", konoha = "Vers Konoha", kiri = "Vers Kiri" }
C.PARTIE_VILLAGE = { konoha = "Konoha", kiri = "Kiri" }
C.VILLAGE_PARTIE = { Konoha = "konoha", Kiri = "kiri" }
C.VILLAGES = { "Konoha", "Kiri" }
C.VILLAGE_ID = { Konoha = 1, Kiri = 2 }
C.AUTRE = { Konoha = "Kiri", Kiri = "Konoha" }

-- Ce que fait le convoi en ce moment (diffusé sur 3 bits).
C.MOUV = { ARRET = 0, AVANCE = 1, CONTESTE = 2, RECUL = 3, RECUL_VIDE = 4 }

-- Issue d'un convoi.
C.ISSUE = { VICTOIRE = 1, AUX_POINTS = 2, NUL = 3, ANNULE = 4 }

-- Le chariot (item Workshop des sons). Séquences : « roll » (roues, drapeau
-- et lanterne en mouvement) et « idle » (à l'arrêt). Skins : 0 blanc (tronc
-- commun), 1 Konoha, 2 Kiri. Son axe long est Y, timon vers +Y : on le tourne
-- d'un quart de tour pour qu'il regarde la route.
C.MODELE = "models/arkaia/convoi/cart_banner.mdl"
C.MODELE_YAW = -90
C.SKIN = { tronc = 0, konoha = 1, kiri = 2 }
-- Si l'item n'est pas encore à jour chez le joueur : la charrette du jeu de base.
C.MODELE_SECOURS = "models/props_junk/pushcart01a.mdl"
C.MODELE_SECOURS_YAW = 0

-- Les sons : ceux de l'item Workshop des sons s'il est à jour chez le joueur,
-- sinon ceux du jeu de base (toujours présents).
C.SONS = {
    demarrage = { "slayn/arkaia/arkaia_convoi/convoi_demarrage.wav", "physics/wood/wood_strain2.wav" },
    roulement = { "slayn/arkaia/arkaia_convoi/convoi_roulement.wav", "physics/wood/wood_crate_scrape_rough_loop1.wav" },
    arret     = { "slayn/arkaia/arkaia_convoi/convoi_arret.wav", "physics/wood/wood_strain3.wav" },
}

-- ── Réglages (panel d'équilibrage, onglet « Convoi ») ───────────────────────
-- { défaut, libellé, min, max, pas }
C.REGLAGES = {
    convoi_duree              = { 3600,  "Convoi — durée maximale de l'événement (s)", 300, 10800, 60 },
    convoi_rayon              = { 400,   "Convoi — rayon d'escorte autour du chariot (unités)", 150, 1500, 10 },
    convoi_vitesse            = { 60,    "Convoi — vitesse avec un ninja (unités/s)", 10, 300, 5 },
    convoi_inertie            = { 50,    "Convoi — prise et perte de vitesse (unités/s², plus bas = plus lourd)", 5, 500, 5 },
    convoi_bonus_2            = { 1.3,   "Convoi — multiplicateur de vitesse à deux ninjas", 1, 3, 0.05 },
    convoi_bonus_3            = { 1.6,   "Convoi — multiplicateur de vitesse à trois ninjas ou plus", 1, 3, 0.05 },
    convoi_recul_delai        = { 20,    "Convoi — délai sans escorte avant qu'il recule seul (s)", 0, 300, 5 },
    convoi_recul_vitesse      = { 0.5,   "Convoi — vitesse du recul à vide (x vitesse)", 0, 2, 0.05 },
    convoi_temps_cp           = { 120,   "Convoi — temps ajouté à chaque point de contrôle (s)", 0, 900, 10 },
    convoi_points_escorte     = { 1,     "Convoi — points par seconde à escorter", 0, 20, 1 },
    convoi_points_defense     = { 1,     "Convoi — points par seconde à bloquer ou repousser", 0, 20, 1 },
    convoi_points_elimination = { 10,    "Convoi — points par ennemi éliminé près du convoi", 0, 200, 1 },
    convoi_points_cp          = { 15,    "Convoi — points par point de contrôle franchi", 0, 200, 1 },
    convoi_points_min         = { 30,    "Convoi — points minimum pour être récompensé", 0, 1000, 5 },
    convoi_ryos_victoire      = { 3000,  "Convoi — ryos de victoire, par ninja du vainqueur", 0, 100000, 100 },
    convoi_ryos_point         = { 20,    "Convoi — ryos par point", 0, 1000, 1 },
    convoi_perdant            = { 0.5,   "Convoi — ryos par point du perdant (x)", 0, 1, 0.05 },
    convoi_ryos_max           = { 15000, "Convoi — plafond de ryos par ninja", 0, 200000, 500 },
    convoi_ryos_village       = { 20000, "Convoi — ryos livrés au coffre du Kage du vainqueur", 0, 1000000, 1000 },
    convoi_sans_blessures     = { 1,     "Convoi — pas de blessures pendant l'événement (1 = oui, 0 = non)", 0, 1, 1 },
    convoi_reapparition       = { 120,   "Convoi — temps à terre avant de se relever, sur place (s)", 5, 300, 5 },
    convoi_zone               = { 3000,  "Convoi — zone du convoi : y tomber = se relever au lieu de mourir (unités)", 500, 15000, 100 },
    convoi_protection         = { 3,     "Convoi — invulnérabilité en se relevant (s)", 0, 15, 1 },
    convoi_butin_ryos         = { 200000, "Convoi — butin du meilleur escorteur du vainqueur : ryos", 0, 2000000, 5000 },
    convoi_butin_objets       = { 5,     "Convoi — butin : nombre d'équipements tirés", 0, 20, 1 },
    convoi_butin_ressources   = { 6,     "Convoi — butin : nombre de ressources différentes", 0, 15, 1 },
    convoi_butin_qte_min      = { 10,    "Convoi — butin : quantité minimale de chaque ressource", 1, 200, 1 },
    convoi_butin_qte_max      = { 25,    "Convoi — butin : quantité maximale de chaque ressource", 1, 200, 1 },
    convoi_butin_res_commun   = { 10,    "Convoi — butin : chance d'une ressource commune (poids)", 0, 1000, 1 },
    convoi_butin_res_rare     = { 4,     "Convoi — butin : chance d'une ressource rare (poids)", 0, 1000, 1 },
    convoi_butin_res_epique   = { 2,     "Convoi — butin : chance d'une ressource épique (poids)", 0, 1000, 1 },
    convoi_butin_t1           = { 50,    "Convoi — butin : chance d'un équipement T1 (poids)", 0, 1000, 1 },
    convoi_butin_t2           = { 30,    "Convoi — butin : chance d'un équipement T2 (poids)", 0, 1000, 1 },
    convoi_butin_t3           = { 15,    "Convoi — butin : chance d'un équipement T3 (poids)", 0, 1000, 1 },
    convoi_butin_t4           = { 5,     "Convoi — butin : chance d'un équipement T4 (poids)", 0, 1000, 1 },
    convoi_grace              = { 120,   "Convoi — protections gardées après la fin (s)", 0, 1800, 10 },
    convoi_auto               = { 1,     "Convoi — départ automatique mardi, jeudi et samedi à 21h30, heure de Paris (1 = oui, 0 = non)", 0, 1, 1 },
}

--- Valeur d'un réglage (panel, sinon défaut).
function C.R(cle)
    local v = tonumber(ARK_E and ARK_E(cle))
    if v == nil then
        local d = C.REGLAGES[cle]
        v = d and d[1] or 0
    end
    return v
end

--- Multiplicateur de vitesse selon le nombre d'escorteurs.
function C.Mult(n)
    if n >= 3 then return C.R("convoi_bonus_3") end
    if n == 2 then return C.R("convoi_bonus_2") end
    return 1
end

--- Les points d'une branche, raccordés à l'embranchement : si le premier point
--- n'est pas déjà la fin du tronc, on l'y ajoute.
function C.Raccorder(tronc, branche)
    local fourche = tronc and tronc[#tronc]
    if not fourche or not branche or #branche == 0 then return branche end
    local p1 = branche[1]
    local dx, dy, dz = p1.x - fourche.x, p1.y - fourche.y, p1.z - fourche.z
    if dx * dx + dy * dy + dz * dz <= 1 then return branche end
    local t = { { x = fourche.x, y = fourche.y, z = fourche.z } }
    for i, p in ipairs(branche) do t[i + 1] = p end
    return t
end

--- Distances, le long de la courbe, des points de contrôle d'une partie.
function C.DistancesCP(pts, ech)
    local out = {}
    for _, p in ipairs(pts) do
        if p.cp then
            local meilleur, dm = 0, math.huge
            for _, e in ipairs(ech) do
                local dx, dy, dz = e.x - p.x, e.y - p.y, e.z - p.z
                local d = dx * dx + dy * dy + dz * dz
                if d < dm then dm, meilleur = d, e.d end
            end
            out[#out + 1] = meilleur
        end
    end
    table.sort(out)
    return out
end

--- Une route complète, prête à suivre : chaque partie échantillonnée, avec sa
--- longueur et ses contrôles. `parties` : { tronc = pts, konoha = pts, kiri = pts }.
--- Rend nil et la raison si une partie manque.
function C.Compiler(parties)
    if not (parties and parties.tronc and #parties.tronc >= 2) then return nil, "le tronc commun manque" end
    local out = {}
    for _, nom in ipairs(C.PARTIES) do
        local pts = parties[nom]
        if nom ~= "tronc" then pts = C.Raccorder(parties.tronc, pts) end
        if not pts or #pts < 2 then return nil, "la branche « " .. C.PARTIE_NOM[nom] .. " » manque" end
        local ech, L = C.Echantillonner(pts)
        out[nom] = { pts = pts, ech = ech, L = L, cps = C.DistancesCP(pts, ech) }
    end
    return out
end

local sqrt, max, min, ceil, atan, deg, abs = math.sqrt, math.max, math.min, math.ceil, math.atan, math.deg, math.abs

local function Dist(a, b)
    local dx, dy, dz = b.x - a.x, b.y - a.y, b.z - a.z
    return sqrt(dx * dx + dy * dy + dz * dz)
end
C.Dist = Dist

-- Catmull-Rom CENTRIPÈTE (alpha = 0,5) : la courbe passe par p1 et p2 sans
-- boucle ni pointe, et colle au tracé même quand les points sont espacés
-- inégalement. La version uniforme débordait de plus d'un mètre avant un
-- virage serré : un convoi qui coupe dans le décor.
local EPS = 1e-3
local function Noeud(a, b)
    local dx, dy, dz = b.x - a.x, b.y - a.y, b.z - a.z
    return math.max(EPS, (dx * dx + dy * dy + dz * dz) ^ 0.25)
end

local function Lerp3(ta, tb, t, a, b)
    local u = (tb - t) / (tb - ta)
    local v = (t - ta) / (tb - ta)
    return u * a.x + v * b.x, u * a.y + v * b.y, u * a.z + v * b.z
end

local A1, A2, A3, B1, B2 = {}, {}, {}, {}, {}
--- Le point de la courbe entre p1 (s = 0) et p2 (s = 1).
local function CRC(p0, p1, p2, p3, s)
    local t0 = 0
    local t1 = t0 + Noeud(p0, p1)
    local t2 = t1 + Noeud(p1, p2)
    local t3 = t2 + Noeud(p2, p3)
    local t = t1 + (t2 - t1) * s
    A1.x, A1.y, A1.z = Lerp3(t0, t1, t, p0, p1)
    A2.x, A2.y, A2.z = Lerp3(t1, t2, t, p1, p2)
    A3.x, A3.y, A3.z = Lerp3(t2, t3, t, p2, p3)
    B1.x, B1.y, B1.z = Lerp3(t0, t2, t, A1, A2)
    B2.x, B2.y, B2.z = Lerp3(t1, t3, t, A2, A3)
    return Lerp3(t1, t2, t, B1, B2)
end

-- Aux deux bouts, il manque un voisin : on le prolonge en miroir.
local function Miroir(a, b) return { x = 2 * a.x - b.x, y = 2 * a.y - b.y, z = 2 * a.z - b.z } end

--- La courbe lissée d'une route, échantillonnée tous les ~`pas` unités.
--- `pts` : { {x, y, z}, ... }. Rend la liste { {x, y, z, d, i}, ... } (d =
--- distance parcourue depuis le départ, i = tronçon i -> i+1 d'où vient
--- l'échantillon) et la longueur totale.
function C.Echantillonner(pts, pas)
    pas = pas or C.PAS_COURBE
    local n, out = #pts, {}
    if n == 0 then return out, 0 end
    if n == 1 then
        out[1] = { x = pts[1].x, y = pts[1].y, z = pts[1].z, d = 0, i = 1 }
        return out, 0
    end
    local total, px, py, pz = 0, nil, nil, nil
    for i = 1, n - 1 do
        local p1, p2 = pts[i], pts[i + 1]
        local p0 = i > 1 and pts[i - 1] or Miroir(p1, p2)
        local p3 = i + 2 <= n and pts[i + 2] or Miroir(p2, p1)
        local k = max(1, ceil(Dist(p1, p2) / pas))
        for s = (i == 1) and 0 or 1, k do
            local x, y, z = CRC(p0, p1, p2, p3, s / k)
            if px then
                local dx, dy, dz = x - px, y - py, z - pz
                total = total + sqrt(dx * dx + dy * dy + dz * dz)
            end
            out[#out + 1] = { x = x, y = y, z = z, d = total, i = i }
            px, py, pz = x, y, z
        end
    end
    return out, total
end

--- Position sur la courbe échantillonnée à la distance `d` (bornée). Rend x, y,
--- z et l'index de l'échantillon de départ (pour l'orientation).
function C.PositionA(ech, d)
    local n = #ech
    if n == 0 then return 0, 0, 0, 1 end
    if d <= 0 or n == 1 then return ech[1].x, ech[1].y, ech[1].z, 1 end
    if d >= ech[n].d then return ech[n].x, ech[n].y, ech[n].z, max(1, n - 1) end
    -- recherche dichotomique de l'échantillon qui précède d
    local lo, hi = 1, n
    while hi - lo > 1 do
        local mid = math.floor((lo + hi) / 2)
        if ech[mid].d <= d then lo = mid else hi = mid end
    end
    local a, b = ech[lo], ech[hi]
    local seg = b.d - a.d
    local t = seg > 0 and (d - a.d) / seg or 0
    return a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t, a.z + (b.z - a.z) * t, lo
end

--- Les tronçons trop raides pour un chariot. Rend { [i] = "pente" } (i =
--- tronçon i -> i+1). Un long tronçon droit n'est plus signalé : depuis le
--- tracé en marchant, il veut seulement dire qu'on a marché droit.
function C.Alertes(pts)
    local t = {}
    for i = 1, #pts - 1 do
        local a, b = pts[i], pts[i + 1]
        local dxy = sqrt((b.x - a.x) ^ 2 + (b.y - a.y) ^ 2)
        if dxy > 1 and deg(atan(abs(b.z - a.z) / dxy)) > C.PENTE_MAX then
            t[i] = "pente"
        end
    end
    return t
end

-- ── Les bastions ────────────────────────────────────────────────────────────
-- Une branche n'a pas à être déclarée « de Konoha » ou « de Kiri » : c'est le
-- bastion où elle ARRIVE qui le dit. Les bastions sont des repères de la carte
-- (ARK_COORDS.FlagPoints, « Bastion Konoha » et « Bastion Kiri »).
C.BASTION_LOIN = 3000   -- unités : une branche qui s'arrête plus loin est signalée

--- { Konoha = {x, y, z}, Kiri = {x, y, z} }, ou nil si la carte n'en a pas.
function C.Bastions()
    local pts = ARK_COORDS and ARK_COORDS.FlagPoints and ARK_COORDS.FlagPoints[game.GetMap()]
    if not pts then return nil end
    local t
    for _, fp in pairs(pts) do
        for _, v in ipairs(C.VILLAGES) do
            if fp.name == "Bastion " .. v and fp.pos then
                t = t or {}
                t[v] = { x = fp.pos.x, y = fp.pos.y, z = fp.pos.z }
            end
        end
    end
    return t
end

--- Le village dont le bastion est le plus proche de `pt`, et la distance.
function C.BastionLePlusProche(pt)
    local b = C.Bastions()
    if not (b and pt) then return nil end
    local meilleur, dm
    for v, q in pairs(b) do
        local d = Dist(pt, q)
        if not dm or d < dm then meilleur, dm = v, d end
    end
    return meilleur, dm
end

-- Distance d'un point au segment [a, b] (3D).
local function DistSegment(p, a, b)
    local abx, aby, abz = b.x - a.x, b.y - a.y, b.z - a.z
    local l2 = abx * abx + aby * aby + abz * abz
    if l2 <= 0 then return Dist(p, a) end
    local t = ((p.x - a.x) * abx + (p.y - a.y) * aby + (p.z - a.z) * abz) / l2
    t = max(0, min(1, t))
    local q = { x = a.x + abx * t, y = a.y + aby * t, z = a.z + abz * t }
    return Dist(p, q)
end

--- Simplifie une route (Ramer-Douglas-Peucker) : retire les points qui ne
--- changent presque rien au tracé (le tracé automatique en pose beaucoup).
--- Les extrémités et les points de contrôle (`cp`) sont toujours gardés.
function C.Simplifier(pts, tol)
    tol = tol or C.SIMPLIF_TOL
    local n = #pts
    if n <= 2 then return pts end
    local garder = { [1] = true, [n] = true }
    for i = 1, n do if pts[i].cp then garder[i] = true end end
    -- on simplifie chaque tronçon entre deux points imposés, séparément
    local bornes = {}
    for i = 1, n do if garder[i] then bornes[#bornes + 1] = i end end
    for b = 1, #bornes - 1 do
        local pile = { { bornes[b], bornes[b + 1] } }
        while #pile > 0 do
            local seg = table.remove(pile)
            local i0, i1 = seg[1], seg[2]
            local pire, idx = 0, nil
            for i = i0 + 1, i1 - 1 do
                local dd = DistSegment(pts[i], pts[i0], pts[i1])
                if dd > pire then pire, idx = dd, i end
            end
            if idx and pire > tol then
                garder[idx] = true
                pile[#pile + 1] = { i0, idx }
                pile[#pile + 1] = { idx, i1 }
            end
        end
    end
    local out = {}
    for i = 1, n do
        if garder[i] then out[#out + 1] = pts[i] end
    end
    return out
end

--- Lisse un tracé enregistré en marchant : chaque pas devient la moyenne des
--- pas situés à moins de `rayon` unités de lui le long du chemin. La fenêtre
--- est symétrique et rétrécit près des bouts, qui ne bougent pas. Deux passes
--- valent un flou gaussien : les zigzags de la marche disparaissent, les
--- virages deviennent des courbes. Le nombre de pas et les points de contrôle
--- sont conservés.
function C.Lisser(pts, rayon, passes)
    rayon = rayon or C.LISSAGE
    local n = #pts
    if n < 3 or rayon <= 0 then return pts end
    local cur = pts
    for _ = 1, passes or 2 do
        local s = { 0 }
        for i = 2, n do s[i] = s[i - 1] + Dist(cur[i - 1], cur[i]) end
        local out, lo, hi = {}, 1, 1
        for i = 1, n do
            local r = min(rayon, s[i] - s[1], s[n] - s[i])
            while s[lo] < s[i] - r do lo = lo + 1 end
            if hi < i then hi = i end
            while hi < n and s[hi + 1] <= s[i] + r do hi = hi + 1 end
            local sx, sy, sz, k = 0, 0, 0, 0
            for j = lo, hi do
                local p = cur[j]
                sx, sy, sz, k = sx + p.x, sy + p.y, sz + p.z, k + 1
            end
            out[i] = { x = sx / k, y = sy / k, z = sz / k, cp = pts[i].cp }
        end
        cur = out
    end
    return cur
end

--- Du tracé marché au chemin du convoi : lissé, puis allégé. C'est ce que
--- montre l'aperçu du traceur et ce qui est sauvé, à l'identique.
function C.Preparer(brut)
    if #brut < 3 then return brut end
    return C.Simplifier(C.Lisser(brut), C.SIMPLIF_TOL)
end

--- Le mouvement du convoi, calculé de la même façon par le serveur et par
--- chaque client : la vitesse `v0` rejoint la vitesse visée `vc` à `a`
--- unités/s², sans à-coup. Rend la distance et la vitesse au bout de `t` s.
function C.Cinematique(d0, v0, vc, t, a)
    if t <= 0 then return d0, v0 end
    local ecart = vc - v0
    if not a or a <= 0 or ecart == 0 then return d0 + vc * t, vc end
    local t1 = abs(ecart) / a
    local s = ecart > 0 and a or -a
    if t < t1 then return d0 + v0 * t + 0.5 * s * t * t, v0 + s * t end
    return d0 + v0 * t1 + 0.5 * s * t1 * t1 + vc * (t - t1), vc
end

-- ── Posé au sol ─────────────────────────────────────────────────────────────
-- Le chariot repose sur ses deux essieux, chacun calé sur le VRAI sol (relief,
-- props, surface de l'eau) : la courbe de la route passe entre ses points sans
-- voir les bosses, et un chariot long de quatre mètres plantait ses roues dans
-- les pentes. Même calcul pour le chariot affiché (client) et pour son corps
-- solide (serveur). Structure de trace réutilisée : rien n'est alloué.
local TR_SOL
local function PasUnSol(e)
    return not (e:IsPlayer() or e:IsNPC())
end

--- La hauteur du sol sous (x, y), cherchée près de la hauteur de la route.
function C.HauteurSol(x, y, z)
    if not TR_SOL then
        TR_SOL = { start = Vector(0, 0, 0), endpos = Vector(0, 0, 0), mask = bit.bor(MASK_SOLID, MASK_WATER),
            filter = PasUnSol, output = {} }
    end
    TR_SOL.start.x, TR_SOL.start.y, TR_SOL.start.z = x, y, z + 64
    TR_SOL.endpos.x, TR_SOL.endpos.y, TR_SOL.endpos.z = x, y, z - 160
    util.TraceLine(TR_SOL)
    local r = TR_SOL.output
    if r.Hit and not r.StartSolid then return r.HitPos.z end
    return z
end

--- Où se tient le chariot à la distance `d` d'une partie : position, cap (nil
--- si indéfini) et pente, en degrés. `auSol` : essieux calés sur le terrain.
function C.Pose(part, d, auSol)
    local ech, L, demi = part.ech, part.L, C.DEMI_ESSIEUX
    local x, y, z = C.PositionA(ech, d)
    local ax, ay, az = C.PositionA(ech, max(0, d - demi))
    local bx, by, bz = C.PositionA(ech, min(L, d + demi))
    if auSol then
        az = C.HauteurSol(ax, ay, az)
        bz = C.HauteurSol(bx, by, bz)
        z = (az + bz) * 0.5
    end
    local dx, dy = bx - ax, by - ay
    local h = sqrt(dx * dx + dy * dy)
    if h <= 0.01 then return x, y, z, nil, 0 end
    return x, y, z, deg(math.atan2(dy, dx)), deg(math.atan2(bz - az, h))
end

--- Un nom de route sûr : lettres, chiffres, tiret et souligné, 32 au plus.
function C.NomValide(nom)
    if type(nom) ~= "string" then return nil end
    nom = string.lower(nom):gsub("[^%w_%-]", "_"):sub(1, 32)
    if nom == "" or nom:match("^_+$") then return nil end
    return nom
end

-- Mètres affichés (1 unité ≈ 1,905 cm).
function C.Metres(u) return math.floor((u or 0) * 0.01905 + 0.5) end

